"""Compose eight shipping projectile frames inside the vector magazine."""
import argparse
from collections import defaultdict
from pathlib import Path
import subprocess
from PIL import Image, ImageChops

LANCZOS=Image.Resampling.LANCZOS
# Each center belongs to a projectile body. Alternating seats follow the magazine curve.
SLOTS=(
    ("cryo",22,314,148), ("oxyfluoride",15,558,178),
    ("morphium",17,285,277), ("arc",31,532,307),
    ("hexafluoride",11,260,408), ("neutron",7,507,438),
    ("corrosive",22,224,539), ("compound",5,470,569),
)

def catalogue(mod,lua):
    families=defaultdict(list)
    result=subprocess.check_output([lua,Path(__file__).with_name("portal_flight.lua"),mod],text=True)
    for line in result.splitlines():
        key,name,w,h,cols,frames,scale,dx,dy=line.split("\t")
        families[key].append((name,int(w),int(h),int(cols),int(frames),float(scale),float(dx),float(dy)))
    return families

def frame(mod,layers,tick):
    body=Image.new("RGBA",(768,768))
    wake=Image.new("RGBA",body.size)
    for name,w,h,cols,frames,scale,dx,dy in layers:
        idx=tick%frames
        x=idx%cols*w
        y=idx//cols*h
        with Image.open(mod/"graphics/bullet-visuals"/name) as sheet:
            cell=sheet.convert("RGBA").crop((x,y,x+w,y+h))
        cell=cell.resize((round(w*scale*6),round(h*scale*6)),LANCZOS)
        layer=body if "-body-" in name else wake
        layer.alpha_composite(cell,(round(384+dx*192-cell.width/2),round(384+dy*192-cell.height/2)))
    return tuple(i.transpose(Image.Transpose.ROTATE_270) for i in (body,wake))

def compose(mod,lua,plate,out,show_wake=True):
    # All placements are in SVG viewBox units. Work at 2x for the small portal export.
    with Image.open(plate) as src:
        canvas=src.convert("RGBA").resize((1536,1536),LANCZOS)
    catalogue_by_key=catalogue(mod,lua)
    for key,tick,cx,cy in SLOTS:
        body,wake=frame(mod,catalogue_by_key[key],tick)
        left,top,right,bottom=body.getchannel("A").point(lambda a:255 if a>=80 else 0).getbbox()
        zoom=min(310/(right-left),184/(bottom-top))
        center=((left+right)/2,(top+bottom)/2)
        # Window the native wake to the visible portion behind each seated round.
        # This preserves registration between layers and the complete opaque body.
        half_w,half_h=227,123
        box=(center[0]-half_w/zoom,center[1]-half_h/zoom,
             center[0]+half_w/zoom,center[1]+half_h/zoom)
        box=tuple(round(i) for i in box)
        painted=Image.new("RGBA",(2*half_w,2*half_h))
        if show_wake:
            tail=wake.crop(box).resize(painted.size,LANCZOS)
            # Feather all four cut edges of the flight envelope. Some authored
            # wakes contain detached particles above and below the projectile.
            w,h=painted.size
            edge_x=Image.new("L",(w,1))
            edge_x.putdata([round(255*min(1,x/86,(w-1-x)/30)) for x in range(w)])
            edge_y=Image.new("L",(1,h))
            edge_y.putdata([round(255*min(1,y/54,(h-1-y)/54)) for y in range(h)])
            fade=ImageChops.multiply(edge_x.resize((w,h)),edge_y.resize((w,h)))
            tail.putalpha(ImageChops.multiply(tail.getchannel("A"),fade))
            painted.alpha_composite(tail)
        painted.alpha_composite(body.crop(box).resize(painted.size,LANCZOS))
        canvas.alpha_composite(painted,(2*cx-half_w,2*cy-half_h))
    rgb=canvas.convert("RGB")
    rgb.save(out,compress_level=9)
    rgb.resize((144,144),LANCZOS).save(out.with_name(out.stem+"-144.png"))

if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--mod",type=Path,required=True)
    p.add_argument("--lua",required=True)
    p.add_argument("--backplate",type=Path,required=True)
    p.add_argument("--output",type=Path,required=True)
    p.add_argument("--bodies-only",action="store_true")
    args=p.parse_args()
    compose(args.mod,args.lua,args.backplate,args.output,not args.bodies_only)
