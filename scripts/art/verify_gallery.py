from pathlib import Path
from html.parser import HTMLParser
import json
import sys
from PIL import Image


class Gallery(HTMLParser):
    def __init__(self):
        super().__init__()
        self.rows = []
        self.links = []
        self.images = []

    def handle_starttag(self, tag, attrs):
        attr = dict(attrs)
        if tag == "tr":
            self.rows.append([])
        elif tag == "td":
            self.rows[-1].append(attr)
        elif tag == "a":
            self.links.append(attr["href"])
        elif tag == "img":
            assert attr.get("alt") and attr["width"]=="720" and attr["height"]=="480"
            self.images.append(attr["src"])


def verify(portal):
    table = Gallery()
    table.feed((portal/"gallery.html").read_text(encoding="utf-8"))
    assert list(map(len,table.rows)) == [0]+[3]*11
    assert len(set(table.images))==len(set(table.links))==30
    md = (portal/"gallery.md").read_text(encoding="utf-8")
    info = json.loads((portal/"images/index.json").read_bytes())["clips"]
    peak = 0
    frames = 0
    for img, link in zip(table.images,table.links):
        assert img.replace("/grid/","/detail/")==link and img in md and link in md
        duration = []
        for relative in (img,link):
            file=portal/relative
            size=file.stat().st_size
            record=info[file.name][file.parent.name]
            assert size==record["bytes"] and size<10_000_000
            peak=max(peak,size)
            with Image.open(file) as animation:
                assert animation.size==(720,480) and animation.n_frames>1 and animation.info["loop"]==0
                total=0
                for n in range(animation.n_frames):
                    animation.seek(n)
                    animation.load()
                    total+=animation.info["duration"]
                assert abs(total-record["source_ticks"]*1000/60)<=1
                duration.append(total)
                frames+=animation.n_frames
        assert duration[0]==duration[1]
    print(f"11 rows, 30 linked pairs, 60 looping animations, {frames} decoded frames, largest {peak:,} bytes.")


if __name__=="__main__":
    verify(Path(sys.argv[1]))
