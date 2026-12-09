"""Run SALVO's packaged acceptance matrix with an isolated Factorio binary and mod directory."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
from zipfile import ZipFile

BALLISTICS = "needle-oath measured-volleys breach-doctrine tempered distant-thunder fortress-oath wildfire-doctrine crossfire saturation terminal-barrage".split()
LIGHTING = "ember veiled furnace-vigil iron-benediction signal-threads tempered night-liturgy siege-hymn cataclysm apotheosis".split()
PROJECT = Path(__file__).resolve().parents[1]
ARCHIVE = PROJECT / "releases/salvo-projectile-effects_1.0.1.zip"

def write_case(path, case):
    def lua(value):
        return json.dumps(value, ensure_ascii=False)
    path.write_text("return {"+",".join(f"[{lua(k)}]={lua(v)}" for k,v in case.items())+"}\n",encoding="utf-8")

def link(source,destination):
    try:
        os.link(source,destination)
    except OSError:
        shutil.copyfile(source,destination)

def profile(engine,root,case,extra=None,source_save=None,archive=ARCHIVE,settings_file=None):
    run=root/case["name"]
    mods=run/"mods"
    mods.mkdir(parents=True)
    if settings_file: shutil.copyfile(settings_file,mods/"mod-settings.dat")
    enabled={"base","salvo-projectile-effects","salvo-standalone-test"}
    if case.get("space") or case.get("esir"):
        enabled.update(("space-age","quality","elevated-rails","recycler"))
    fixture=mods/"salvo-standalone-test_1.0.0"
    shutil.copytree(PROJECT/"tests/standalone-fixture",fixture)
    write_case(fixture/"case.lua",case)
    if case.get("consumer"):
        enabled.add("salvo-consumer")
        shutil.copytree(PROJECT/"tests/salvo-consumer",mods/"salvo-consumer_1.0.0")
    if extra:
        for name,file in extra.items():
            dest=mods/(name if file.is_dir() else file.name)
            if file.is_dir():
                if os.name=="nt":
                    subprocess.run(["cmd","/d","/c","mklink","/J",str(dest),str(file.resolve())],check=True,stdout=subprocess.DEVNULL)
                else:
                    dest.symlink_to(file.resolve(),target_is_directory=True)
            else:
                with ZipFile(file) as z:
                    info=json.loads(z.read(next(n for n in z.namelist() if n.count("/")==1 and n.endswith("/info.json"))))
                assert name==info["name"]
                link(file,mods/f"{name}_{info['version']}.zip")
            enabled.add(name)
    with ZipFile(archive) as z:
        info=json.loads(z.read(next(n for n in z.namelist() if n.count("/")==1 and n.endswith("/info.json"))))
    link(archive,mods/f"salvo-projectile-effects_{info['version']}.zip")
    all_mods=enabled|{"quality","elevated-rails","space-age","recycler"}
    (mods/"mod-list.json").write_text(json.dumps({"mods":[{"name":n,"enabled":n in enabled} for n in sorted(all_mods)]}))
    config=run/"config.ini"
    config.write_text("[path]\nread-data="+(engine.parents[2]/"data").as_posix()+"\nwrite-data="+run.as_posix()+"\n")
    cmd=[str(engine),"-c",str(config),"--mod-directory",str(mods)]
    ticks = 18000 if case.get("progression") else 180
    cmd+=["--benchmark",str(source_save),"--benchmark-ticks",str(ticks),"--benchmark-runs","1"] if source_save else ["--create",str(run/"save.zip")]
    result=subprocess.run(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=420,
                          env=dict(os.environ,SteamAppId="427520",SteamGameId="427520"))
    log=result.stdout.decode("utf-8",errors="replace")
    (run/"run.log").write_text(log,encoding="utf-8")
    if case.get("expected_error"):
        assert result.returncode and case["expected_error"] in log,log[-4000:]
    else:
        assert result.returncode==0,log[-4500:]
        if not case.get("old"):
            for marker in ("SALVO_UI_PASS ","SALVO_PROTOTYPES_PASS "):
                assert marker+case["name"] in log,log[-2500:]
    print(case["name"]+" PASS",flush=True)
    return run

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--factorio",required=True,type=Path)
    parser.add_argument("--output",required=True,type=Path)
    parser.add_argument("--bullet-trails",type=Path)
    args=parser.parse_args()
    engine=args.factorio.resolve()
    args.output.mkdir(parents=True,exist_ok=True)
    root=Path(tempfile.mkdtemp(dir=args.output,prefix="salvo-accept-")).resolve()
    print(root,flush=True)
    cases=[{"name":"base"},{"name":"space","space":True},{"name":"consumer","disable":True,"consumer":True},
           {"name":"disable-last","ballistics":"saturation","conflict":True,"disable":True},
           {"name":"disable-first","disable_first":True,"lighting":"apotheosis"},
           {"name":"conflict","ballistics":"tempered","conflict":True,"expected_error":"conflicting ballistics preset"}]
    cases += [dict(name="preset-"+b,ballistics=b,lighting=l) for b,l in zip(BALLISTICS,LIGHTING)]
    cases += [dict(name=f"toggles-{int(b)}-{int(l)}",ballistics="tempered",lighting="tempered",ballistics_on=b,lighting_on=l)
              for b in (False,True) for l in (False,True)]
    for case in cases:
        profile(engine,root,case)
    if args.bullet_trails:
        for on in (False,True):
            c=dict(name="bullet-trails-"+str(on),ballistics="tempered",ballistics_on=on)
            profile(engine,root,c,{"bullet-trails":args.bullet_trails})
            cases.append(c)
    receipt={"zip_sha256":hashlib.sha256(ARCHIVE.read_bytes()).hexdigest(),"profiles":[c["name"] for c in cases]}
    (root/"matrix.json").write_text(json.dumps(receipt,indent=2)+"\n")
if __name__=="__main__":
    main()
