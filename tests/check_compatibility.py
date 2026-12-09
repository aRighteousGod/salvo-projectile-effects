"""Load real enemy packs and Informatron. Supply a directory of installed Factorio 2.1 mod ZIPs."""
import argparse
from pathlib import Path
import json
import tempfile
from zipfile import ZipFile
from check_standalone import profile

def packages(folder, names):
    resolved={}
    for name in names:
        candidates=[]
        for path in folder.glob(name+"_*.zip"):
            with ZipFile(path) as z:
                info=json.loads(z.read(next(n for n in z.namelist() if n.count("/")==1 and n.endswith("/info.json"))).decode("utf-8-sig"))
            if info["name"]==name and info["factorio_version"]=="2.1":
                candidates.append((tuple(map(int,info["version"].split("."))),path))
        if not candidates: raise FileNotFoundError(name)
        resolved[name]=max(candidates)[1]
    return resolved

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--factorio",type=Path,required=True)
    ap.add_argument("--mods",type=Path,required=True)
    ap.add_argument("--output",type=Path,required=True)
    ap.add_argument("--real-counterparts",type=Path,help="ZIP directory containing the 2.1 Distant Misfires and Fire Lights forks.")
    args=ap.parse_args()
    root=Path(tempfile.mkdtemp(prefix="compat-",dir=args.output)).resolve()
    engine=args.factorio.resolve()
    print(root,flush=True)
    common=packages(args.mods,["informatron","Cold_biters","Explosive_biters","Toxic_biters","Arachnids_enemy","Electric_flying_enemies","mferrari_graphics_pack_1"])
    for armored in ["ArmouredBiters","ArmouredBiters21Compat"]:
        mods=common|packages(args.mods,[armored])
        case=dict(name=armored,space=True,enemies=True)
        run=profile(engine,root,case,mods)
        log=(run/"run.log").read_text(encoding="utf-8")
        assert "SALVO_ENEMY_PASS" in log and "SALVO_GUIDE_MENU_PASS" in log
    profile(engine,root,dict(name="custom-armor",resistance_fixture=True))
    profile(engine,root,dict(name="library-informatron",disable=True),{"informatron":common["informatron"]})
    # Exercise counterpart ownership even on machines with only the 2.0 originals.
    for name,id in [("distant-misfires","ballistics"),("distant-misfires-2_1-fork","ballistics"),("fire-lights","lighting"),("fire-lights-fork","lighting")]:
        stub=root/("fixture-"+name)
        stub.mkdir()
        (stub/"info.json").write_text(json.dumps(dict(name=name,version="1.0.0",factorio_version="2.1",title="Ownership fixture",author="SALVO")))
        profile(engine,root,dict(name=name,counterpart=id,**{id:"tempered"}),{name:stub})
    if args.real_counterparts:
        counterparts=packages(args.real_counterparts,["distant-misfires-2_1-fork","fire-lights-fork"])
        for key,names in [("ballistics",["distant-misfires-2_1-fork"]),("lighting",["fire-lights-fork"]),("both",list(counterparts))]:
            profile(engine,root,dict(name="released-"+key,counterpart=key,real_owner=True,ballistics="tempered",lighting="tempered"),
                    {n:counterparts[n] for n in names})
    print("SALVO_COMPAT_PASS",flush=True)
if __name__=="__main__":
    main()
