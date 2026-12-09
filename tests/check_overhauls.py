"""Run the two Krastorio configurations, Factorio+ and 5dim against release ZIPs."""
import argparse,tempfile
from pathlib import Path
from check_standalone import profile
from check_compatibility import packages
def overhaul_packages(folder, key):
    kr = "Krastorio2 Krastorio2Assets Krastorio2MenuSimulations ChangeInserterDropLane flib".split()
    names = {
        "k2": kr,
        "spaced": kr + ["k2so-assets", "Krastorio2-spaced-out"],
        "5dim": ["5dim_core", "5dim_battlefield"],
        "factorio-plus": "factorioplus factorioplus-assets-vehicles factorioplus-assets-turrets birdengineer koboldengineer".split(),
        "bobs": "bobtech boblibrary bobplates bobassembly bobelectronics boblogistics bobpower bobmining bobmodules bobrevamp bobwarfare bobenemies bobores".split(),
    }
    if key == "py":
        names[key] = sorted(path.name.rsplit("_", 1)[0] for path in folder.glob("py*.zip")) + ["enable-all-feature-flags", "cargo-bays-and-unloaders"]
    return packages(folder, names[key])

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    for name in ["factorio","mods","output"]: ap.add_argument("--"+name,type=Path,required=True)
    ap.add_argument("--only",choices=["k2","spaced","factorio-plus","5dim","bobs","py"])
    ap.add_argument("--audit-only",action="store_true")
    a=ap.parse_args()
    root=Path(tempfile.mkdtemp(prefix="overhauls-",dir=a.output)).resolve()
    print(root,flush=True)
    for key in ["k2","spaced","5dim","factorio-plus","bobs","py"]:
        if a.only and key!=a.only: continue
        mods=overhaul_packages(a.mods,key)
        for realistic,aim in ([(False,False),(True,False),(True,True)] if key in ("k2","spaced") else [(None,None)]):
            case=dict(name=key+("-"+str(realistic)+"-"+str(aim) if realistic is not None else ""),overhaul=True,space=key=="spaced")
            if a.audit_only: case["audit_only"]=True
            if realistic is not None: case.update(kr_real=realistic,auto_aim=aim)
            run=profile(a.factorio.resolve(),root,case,mods)
            marker="SALVO_RESEARCH " if a.audit_only else "SALVO_OVERHAUL_PASS"
            assert marker in (run/"run.log").read_text(encoding="utf-8")
if __name__=="__main__": main()
