"""Exercise turret packs together against a library-only control with the same mods."""
import argparse
from pathlib import Path
import re,tempfile
from check_standalone import profile
from check_compatibility import packages

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    for name in ["factorio","mods","output"]: ap.add_argument("--"+name,type=Path,required=True)
    ap.add_argument("--extra-mods",type=Path,help="Directory with additional released archives.")
    a=ap.parse_args()
    root=Path(tempfile.mkdtemp(prefix="turrets-",dir=a.output)).resolve()
    print(root,flush=True)
    chosen={}
    names="Additional-Turret-revived minigun-turret-HD minigun-turret-HD-graphics snouz_long_electric_gun_turret boblibrary bobenemies bobwarfare scattergun_turret RampantArsenalFork ammo-turret-tweaks".split()
    for name in names:
        for folder in [a.extra_mods,a.mods]:
            if folder:
                try: chosen.update(packages(folder,[name]));break
                except FileNotFoundError: pass
        else: raise FileNotFoundError(name)
    digests=[]
    sizes=[]
    for disable in [True,False]:
        case=dict(name="library" if disable else "standalone",space=True,turrets=True,disable=disable)
        run=profile(a.factorio.resolve(),root,case,chosen)
        log=(run/"run.log").read_text(encoding="utf-8")
        digests.append(re.search(r"SALVO_SPECIALIST_DIGEST (\d+ \d+)",log).group(1))
        sizes.append(dict(re.findall(r"SALVO_CAPACITY ([\w-]+) (\d+)",log)))
        if not disable: print(re.search(r"SALVO_TURRETS_PASS [^\n]+",log).group(0),flush=True)
    assert digests[0]==digests[1],digests
    assert len(sizes[0])==3 and all(int(sizes[1][k]) >= int(v) for k,v in sizes[0].items()),sizes
    print("SALVO_TURRET_COMPAT_PASS specialist digest",digests[0],flush=True)
    combat=dict(combat=True,turrets=True,space=True,ballistics="needle-oath")
    setup=profile(a.factorio.resolve(),root,dict(name="armed",**combat),chosen)
    fired=profile(a.factorio.resolve(),root,dict(name="fire",**combat),chosen,source_save=setup/"save.zip")
    log=(fired/"run.log").read_text(encoding="utf-8")
    print(re.search(r"SALVO_COMBAT_PASS [^\n]+",log).group(0),flush=True)
if __name__=="__main__": main()
