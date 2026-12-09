"""Build a deterministic release and verify source-to-archive parity."""
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import json
import os
import tempfile

root = Path(__file__).resolve().parents[1]
mod = root / "salvo-projectile-effects"
info = json.loads((mod / "info.json").read_text())
identity = f"{info['name']}_{info['version']}"
archive = root / "releases" / (identity + ".zip")
archive.parent.mkdir(exist_ok=True)
files = sorted(path for path in mod.rglob("*") if path.is_file())
assert all(path.suffix != ".png" or path == mod/"thumbnail.png" or path.is_relative_to(mod/"graphics") for path in files)
with tempfile.NamedTemporaryFile(dir=archive.parent, delete=False) as temp:
    stage = Path(temp.name)
try:
    with ZipFile(stage, "w") as out:
        for path in files:
            entry = ZipInfo(identity + "/" + path.relative_to(mod).as_posix(), (2026,1,1,0,0,0))
            entry.external_attr = 0o100644 << 16
            out.writestr(entry, path.read_bytes(), compress_type=ZIP_DEFLATED, compresslevel=9)
    with ZipFile(stage) as out:
        for path in files:
            assert out.read(identity + "/" + path.relative_to(mod).as_posix()) == path.read_bytes()
    os.replace(stage, archive)
finally:
    stage.unlink(missing_ok=True)
print(archive, sha256(archive.read_bytes()).hexdigest())
