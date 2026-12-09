"""Check preset locking against a real native settings file with conflicting saved choices."""
import argparse,struct,tempfile
from pathlib import Path
from check_standalone import profile

def string(value):
    raw=value.encode("utf-8")
    assert len(raw)<255
    return bytes([0,len(raw)])+raw

def prop(value):
    if isinstance(value,bool): return bytes([1,0,int(value)])
    if isinstance(value,str): return bytes([3,0])+string(value)
    return bytes([5,0])+struct.pack("<I",len(value))+b"".join(string(k)+prop(v) for k,v in value.items())

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--factorio",required=True,type=Path)
    ap.add_argument("--output",required=True,type=Path)
    args=ap.parse_args()
    root=Path(tempfile.mkdtemp(prefix="saved-settings-",dir=args.output)).resolve()
    print(root,flush=True)
    settings=root/"user.dat"
    settings.write_bytes(struct.pack("<4HB",2,1,25,0,0)+prop({"startup":{"salvo-ballistics":{"value":False},
        "salvo-ballistics-preset":{"value":"saturation"}},"runtime-global":{},"runtime-per-user":{}}))
    for case in [dict(name="unlocked"),dict(name="locked",ballistics="needle-oath",ballistics_on=True),dict(name="preset-only",ballistics="tempered")]:
        profile(args.factorio.resolve(),root,dict(manual=True,**case),settings_file=settings)
if __name__=="__main__": main()
