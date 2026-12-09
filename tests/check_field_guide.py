"""Render the native guide contents and compare the same six rounds at dusk with lighting on/off."""
import argparse
import os
from pathlib import Path
import subprocess
import tempfile
import time
from PIL import Image, ImageChops, ImageDraw
from check_standalone import profile

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--factorio",type=Path,required=True)
    ap.add_argument("--informatron",type=Path,required=True)
    ap.add_argument("--output",type=Path,required=True)
    args=ap.parse_args()
    engine=args.factorio.resolve()
    root=Path(tempfile.mkdtemp(prefix="dusk-",dir=args.output)).resolve()
    print(root,flush=True)
    frames=[]
    for on in [False,True]:
        case=dict(name="lights-"+str(on),visual=True,lighting="apotheosis",lighting_on=on)
        run=profile(engine,root,case,{"informatron":args.informatron})
        cfg=run/"config.ini"
        with cfg.open("a") as f: f.write("[other]\ncheck-updates=false\n[graphics]\nfull-screen=false\nhalt-rendering-when-minimized=false\nmax-sprite-loading-threads=2\ncache-sprite-atlas=false\ntexture-streaming=true\nvideo-memory-usage=medium\n")
        photo=run/"script-output/salvo-dusk.png"
        startup=None
        if os.name=="nt":
            startup=subprocess.STARTUPINFO()
            startup.dwFlags|=subprocess.STARTF_USESHOWWINDOW
        with (run/"client.log").open("w") as log:
            proc=subprocess.Popen([str(engine),"-c",str(cfg),"--mod-directory",str(run/"mods"),"--disable-audio","--disable-migration-window","--window-size","960x840","--load-game",str(run/"save.zip")],stdout=log,stderr=subprocess.STDOUT,startupinfo=startup,env=dict(os.environ,SteamAppId="427520",SteamGameId="427520"))
            try:
                until=time.monotonic()+150
                while time.monotonic()<until:
                    tail=(run/"client.log").read_text(errors="replace")
                    if "non-recoverable error" in tail or "Error while" in tail or proc.poll() is not None: raise RuntimeError(tail[-2700:])
                    if photo.exists():
                        try:
                            frame=Image.open(photo).convert("RGB")
                            break
                        except OSError: pass
                    time.sleep(0.5)
                else: raise TimeoutError(tail[-2200:])
            finally:
                if proc.poll() is None: proc.terminate()
                proc.wait(timeout=15)
        assert "SALVO_GUIDE_CONTENT_PASS" in tail
        frames.append(frame)
    box=ImageChops.difference(*frames).getbbox()
    assert box and box[2]-box[0]>25 and box[3]-box[1]>50,box
    contact=Image.new("RGB",(1000,465),(22,27,31))
    for i,img in enumerate(frames):
        contact.paste(img.resize((500,437)),(500*i,28))
    draw=ImageDraw.Draw(contact)
    draw.text((12,9),"Pyric Radiance off",fill="white")
    draw.text((512,9),"Pyric Radiance on / Apotheosis",fill="white")
    contact.save(root/"dusk-comparison.png")
    print("SALVO_GRAPHICAL_PASS",box,flush=True)
if __name__=="__main__":
    main()
