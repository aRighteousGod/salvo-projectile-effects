"""Build SALVO's equal-size portal animations from the uncaptioned UHD takes and shipping artwork."""
import argparse
from concurrent.futures import ProcessPoolExecutor
from io import BytesIO
import json
from pathlib import Path
import subprocess
from zipfile import ZipFile

import numpy as np
from PIL import Image, ImageDraw, ImageFont

FAMILIES = ("firearm", "piercing", "uranium", "arc", "compound", "corrosive", "cryo",
            "hexafluoride", "morphium", "neutron", "oxyfluoride")
ACCENTS = dict(zip(FAMILIES, ("#edc781", "#ff9467", "#a8e865", "#99adff", "#72eaed", "#cff670",
                              "#b6f4ff", "#64f2b5", "#f0a1ff", "#d7edf5", "#ffb558")))
SIZE = (720, 480)
PICTURE = (720, 426)
LIMIT = 10_000_000


def catalogue(mod, lua):
    result = subprocess.check_output([lua, Path(__file__).with_name("portal_layers.lua"), mod], text=True)
    rows = {}
    for line in result.splitlines():
        kind, key, *values = line.split("\t")
        if kind == "family":
            rows[key] = {"duration": int(values[0]), "variants": {}}
        else:
            index, name, *shape = values
            rows[key]["variants"].setdefault(index, []).append((name, *map(int, shape)))
    return rows


def footer(family, role, font):
    band = Image.new("RGB", (SIZE[0], SIZE[1] - PICTURE[1]), "#15191b")
    draw = ImageDraw.Draw(band)
    draw.rectangle((0, 0, SIZE[0], 1), fill="#465051")
    draw.rectangle((0, 0, 88, 2), fill=ACCENTS[family])
    draw.text((21, 28), family.title(), fill="#f6f4ef", anchor="lm", font=ImageFont.truetype(font, 33))
    draw.text((SIZE[0]-19, 28), role.upper(), fill=ACCENTS[family], anchor="rm", font=ImageFont.truetype(font, 25))
    return band


def card(picture, band):
    frame = Image.new("RGB", SIZE)
    frame.paste(picture, (0, 0))
    frame.paste(band, (0, PICTURE[1]))
    return frame


def native(takes, family, role, duration, band):
    events = json.loads((takes / "events" / (family + ".json")).read_bytes())
    hit = next(t for t, event, _, mode, _ in events if event == "hit" and mode == "projectile")
    if role == "projectile":
        # The native tracking camera is fully on the projectile across this interval.
        first, last, width, cx, cy = hit-37, hit-7, 1140, 1940, 1010
    else:
        # The camera settles on the attached reaction after the initial contact cut.
        first, last, width, cx, cy = hit+45, min(hit+duration, 358), 1530, 1920, 1090
    h = round(width*PICTURE[1]/PICTURE[0])
    crop = (cx-width//2, cy-h//2, cx+(width+1)//2, cy+(h+1)//2)
    frames = []
    for tick in range(first, last):
        with Image.open(takes / "film" / family / f"{tick:04}.jpg") as source:
            if source.size != (3840, 2160):
                raise ValueError(f"Expected native UHD source for {family} frame {tick}")
            picture = source.resize(PICTURE, Image.Resampling.LANCZOS, box=crop)
        frames.append(card(picture, band))
    return frames


def burst_frames(archive, family, variants, band):
    # Two registered Standard variants in sequence on a steady dark inspection field.
    # Crop every layer and every frame to a single common envelope to retain motion.
    sequences = []
    with ZipFile(archive) as z:
        prefix = z.namelist()[0].split("/")[0] + "/graphics/bullet-impacts/"
        for index in ("1", "2"):
            output = []
            for name, w, h, cols, count in variants[index]:
                with Image.open(BytesIO(z.read(prefix+name))) as source:
                    sheet = source.convert("RGBA")
                if not output:
                    output = [Image.new("RGBA", (w, h)) for _ in range(count)]
                for t, frame in enumerate(output):
                    x, y = t % cols*w, t//cols*h
                    frame.alpha_composite(sheet.crop((x, y, x+w, y+h)))
            sequences.append(output)
    # Variants may have differently trimmed rectangles. Keep each centre pinned.
    skin = Image.new("L", (401, 401))
    for sequence in sequences:
        for frame in sequence:
            a = frame.getchannel("A").point(lambda p: 255 if p>=5 else 0)
            pos = (200-frame.width//2, 200-frame.height//2)
            skin.paste(255, pos, a)
    box = skin.getbbox()
    radius = max(200-box[0], box[2]-200, 200-box[1], box[3]-200)
    zoom = min(9.5, 172/max(1, radius))
    xx, yy = np.meshgrid(np.arange(PICTURE[0]), np.arange(PICTURE[1]))
    falloff = np.exp(-((xx-360)**2/150000 + (yy-213)**2/60000))
    bg = Image.fromarray(np.uint8(np.array([16,21,25])+falloff[...,None]*np.array([15,16,17])))
    frames = []
    for sequence in sequences:
        for frame in sequence:
            sprite = frame.resize((round(frame.width*zoom), round(frame.height*zoom)), Image.Resampling.LANCZOS)
            field = bg.copy()
            field.paste(sprite, ((field.width-sprite.width)//2, (field.height-sprite.height)//2), sprite)
            frames.append(card(field, band))
        frames.extend([card(bg, band)]*9)
    return frames


def encode(frames, path, detail):
    # Keep both tiers on the same pixel canvas. Test the actual encoded payload
    # before choosing whether to spend fewer bits or sample alternate ticks.
    choices = [(1, 96), (1, 90), (1, 83), (2, 92), (2, 84), (2, 82), (2, 80),
               (2, 78), (3, 84), (4, 78)] if detail else [
        (2, 83), (2, 77), (3, 78), (4, 74), (5, 70)]
    for stride, quality in choices:
        selected = frames[::stride]
        durations = [round(min(t+stride, len(frames))*1000/60)-round(t*1000/60)
                     for t in range(0, len(frames), stride)]
        buf = BytesIO()
        selected[0].save(buf, "WEBP", save_all=True, append_images=selected[1:], duration=durations,
                         loop=0, quality=quality, method=4 if detail else 3, minimize_size=False)
        if len(buf.getbuffer()) >= LIMIT:
            continue
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(buf.getvalue())
        with Image.open(path) as webp:
            assert webp.size==SIZE and webp.n_frames>1 and webp.info["loop"]==0
        return {"bytes": path.stat().st_size, "source_ticks":len(frames), "stride":stride, "quality":quality}
    raise ValueError(f"Exceeded byte limit: {path.name}")


def render(job):
    takes, archive, folder, font, family, role, spec = job
    band = footer(family, role, font)
    if role == "hit":
        frames = burst_frames(archive, family, spec["variants"], band)
    else:
        frames = native(takes, family, role, spec["duration"], band)
    name = f"{family}-{role}.webp"
    result = {tier:encode(frames,folder/tier/name,tier=="detail") for tier in ("grid","detail")}
    print(name, result["grid"]["bytes"], result["detail"]["bytes"], flush=True)
    return name, result


def pages(portal):
    from html import escape
    remote = "https://raw.githubusercontent.com/aRighteousGod/salvo-projectile-effects/main/portal/images"
    introduction = ("Select an animation for the higher-quality version. Projectiles and stickers are native Factorio captures. "
                    "The hit column plays both Standard impact bursts in isolation. "
                    "The three conventional rounds have no lingering sticker.")
    md = ["# SALVO effects", "", introduction, "", "| Projectile | Hit effect | Sticker |", "|:---:|:---:|:---:|"]
    html_rows = []
    for family in FAMILIES:
        links, cells = [], []
        for role in ("projectile", "hit", "sticker"):
            filename = f"{family}-{role}.webp"
            if family in FAMILIES[:3] and role=="sticker":
                links.append("None")
                cells.append('<td class="empty">None</td>')
                continue
            label = f"{family.title()} {role}"
            links.append(f"[![{label}]({remote}/grid/{filename})]({remote}/detail/{filename})")
            cells.append(f'<td><a href="images/detail/{filename}" aria-label="Open {label} in higher quality">'
                         f'<img width="720" height="480" loading="lazy" src="images/grid/{filename}" alt="{label}"></a></td>')
        md.append("| "+" | ".join(links)+" |")
        html_rows.append("<tr>"+"".join(cells)+"</tr>")
    (portal/"gallery.md").write_text("\n".join(md)+"\n",encoding="utf-8")
    page = """<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>SALVO effects</title><style>
*{box-sizing:border-box}body{margin:0;background:#121719;color:#eeeae0;font:16px/1.5 system-ui,sans-serif}
main{width:min(100% - 32px,1260px);margin:40px auto}h1{font-size:clamp(32px,6vw,60px);line-height:1;margin:0}
p{max-width:860px;color:#bbc7c8;margin:16px 0 26px}table{width:100%;table-layout:fixed;border-collapse:separate;border-spacing:5px 8px}
th{text-align:left;font-size:clamp(12px,2vw,18px);padding:0 0 4px;border-bottom:1px solid #526164}
td{padding:0;vertical-align:middle}td.empty{text-align:center;background:#1b2326;color:#aab8b8;font-size:clamp(10px,1.7vw,16px)}
a,img{display:block;width:100%;height:auto}a:focus-visible{outline:3px solid #e9bf76;outline-offset:2px}
@media(max-width:540px){main{width:calc(100% - 10px);margin:20px auto}p{font-size:14px}table{border-spacing:2px 5px}}
</style><main><h1>SALVO effects</h1><p>INTRO</p><table aria-label="Ammunition families">
<thead><tr><th scope="col">Projectile</th><th scope="col">Hit effect</th><th scope="col">Sticker</th></tr></thead>
<tbody>ROWS</tbody></table></main></html>"""
    (portal/"gallery.html").write_text(page.replace("INTRO",escape(introduction)).replace("ROWS","\n".join(html_rows)),encoding="utf-8")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, required=True)
    parser.add_argument("--takes", type=Path, required=True, help="Native family take's script-output directory")
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--lua", required=True)
    parser.add_argument("--font", required=True)
    parser.add_argument("--jobs", type=int, default=2)
    args = parser.parse_args()
    mod=args.repo/"salvo-projectile-effects"
    spec=catalogue(mod, args.lua)
    info=json.loads((mod/"info.json").read_bytes())
    archive=args.repo/"releases"/f"{info['name']}_{info['version']}.zip"
    jobs=[(args.takes,archive,args.output,args.font,family,role,spec[family])
          for family in FAMILIES for role in ("projectile","hit","sticker")
          if role!="sticker" or spec[family]["duration"]]
    with ProcessPoolExecutor(max_workers=args.jobs) as pool:
        records=dict(pool.map(render,jobs))
    (args.output/"index.json").write_text(json.dumps({"width":SIZE[0],"height":SIZE[1],"clips":records},indent=2)+"\n")
    pages(args.output.parent)

if __name__=="__main__":
    main()
