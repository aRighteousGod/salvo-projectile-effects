"""Craft each locked magazine on its native progression branch from a fresh save."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re
import tempfile
from zipfile import ZipFile
from check_standalone import ARCHIVE, profile
from check_overhauls import overhaul_packages
from hashlib import sha256

FAMILIES = ["compound","corrosive","oxyfluoride","arc","morphium","cryo","hexafluoride","neutron"]

def required_packages(mod, folder):
    archives={}
    for p in folder.glob("*.zip"):
        with ZipFile(p) as z:
            filename=next(n for n in z.namelist() if n.count("/")==1 and n.endswith("/info.json"))
            info=json.loads(z.read(filename).decode("utf-8-sig"))
        if info["factorio_version"]=="2.1":
            archives.setdefault(info["name"],[]).append((tuple(map(int,info["version"].split("."))),p,info))
    selected={}
    def include(name):
        if name in selected or name in ("base","core","quality","space-age","recycler","elevated-rails"):return
        _,file,info=max(archives[name])
        selected[name]=file
        for d in info.get("dependencies",["base"]):
            if not d.strip().startswith(("?","(?)","!")):include(re.split(r"[\s<>=]",d.strip().lstrip("+~ "))[0])
    include(mod)
    return selected

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--factorio",type=Path,required=True)
    ap.add_argument("--mods",type=Path,help="Directory of the overhaul and its dependency ZIPs")
    ap.add_argument("--output",type=Path,required=True)
    ap.add_argument("--profile",choices=["base","space-age","k2","spaced","bobs","py","space-exploration","nullius","Ultracube"],required=True)
    ap.add_argument("--realistic",action="store_true",help="Use Krastorio rifle magazines")
    ap.add_argument("--family",action="append",choices=FAMILIES,help="Test only the indicated families")
    ap.add_argument("--jobs",type=int,default=2)
    a=ap.parse_args();root=Path(tempfile.mkdtemp(dir=a.output,prefix="craft-")).resolve()
    print(root,flush=True)
    name=a.profile
    if a.realistic and name not in ("k2","spaced"):ap.error("--realistic requires a Krastorio profile")
    if name not in ("base","space-age") and not a.mods:ap.error("--mods is required for overhaul profiles")
    selected={}
    if name in ("k2","spaced","bobs","py"):selected=overhaul_packages(a.mods,name)
    elif a.mods and name not in ("base","space-age"):selected=required_packages(name,a.mods)
    if name=="Ultracube":
        profile(a.factorio.resolve(),root,dict(name="peaceful",cube=True,lighting="tempered",ballistics="tempered"),selected)
        return
    case=dict(name="setup",progression=True,space=name in ("space-age","spaced"))
    if name in ("k2","spaced"):case.update(kr_real=a.realistic,auto_aim=False)
    archive_hash=sha256(ARCHIVE.read_bytes()).hexdigest()
    setup=profile(a.factorio.resolve(),root,case,selected)
    def batch(family):
        run=profile(a.factorio.resolve(),root,dict(case,name=family,family=family),selected,source_save=setup/"save.zip")
        text=(run/"run.log").read_text(encoding="utf-8")
        results=re.findall(r"SALVO_CRAFT_PASS [^\r\n]+",text)
        assert len(results)==1 and "SALVO_ALL_BATCHES_PASS" in text, text[-1500:]
        print(results[0],flush=True)
        return results[0]
    families=a.family or FAMILIES
    from concurrent.futures import as_completed
    results={}
    errors={}
    with ThreadPoolExecutor(max_workers=a.jobs) as pool:
        futures={pool.submit(batch,f):f for f in families}
        for future in as_completed(futures):
            family=futures[future]
            try:
                results[family]=future.result()
            except Exception as exc:
                errors[family]=str(exc)
                print("FAIL",family,flush=True)
    assert archive_hash==sha256(ARCHIVE.read_bytes()).hexdigest(),"ZIP changed during testing"
    receipt=dict(profile=name,realistic_weapons=a.realistic,sha256=archive_hash,packages=sorted(p.name for p in selected.values()),batches=results,errors=errors)
    (root/"craft.json").write_text(json.dumps(receipt,indent=2,sort_keys=True)+"\n",encoding="utf8")
    if errors:raise SystemExit(1)
if __name__=="__main__":main()
