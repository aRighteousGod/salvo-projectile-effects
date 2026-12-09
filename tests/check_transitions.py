"""Check the old-save upgrade, standalone inventory removal and live turret hits."""
import argparse
import tempfile
from pathlib import Path
from check_standalone import profile

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--factorio",required=True,type=Path)
    parser.add_argument("--previous",required=True,type=Path)
    parser.add_argument("--output",required=True,type=Path)
    args=parser.parse_args()
    root=Path(tempfile.mkdtemp(prefix="transitions-",dir=args.output)).resolve()
    print(root,flush=True)
    engine=args.factorio.resolve()
    for before,after,marker in [
        (dict(name="old",old=True),dict(name="upgrade",upgrade=True),"SALVO_UPGRADE_PASS"),
        (dict(name="stock",stock=True),dict(name="remove",disable=True,remove=True),"SALVO_STOCK_REMOVAL_PASS"),
        (dict(name="armed",combat=True,ballistics="needle-oath"),dict(name="fire",combat=True,ballistics="needle-oath"),"SALVO_COMBAT_PASS")
    ]:
        kw={"archive":args.previous.resolve()} if before.get("old") else {}
        save=profile(engine,root,before,**kw)/"save.zip"
        run=profile(engine,root,after,source_save=save)
        assert marker in (run/"run.log").read_text(encoding="utf-8"),marker
        print(marker,flush=True)

if __name__=="__main__":
    main()
