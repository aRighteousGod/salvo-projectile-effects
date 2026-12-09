"""Verify every shipping image against the approved SALVO artwork manifest."""
from hashlib import sha256
import json
from pathlib import Path

project = Path(__file__).resolve().parents[2]
mod = project / "salvo-projectile-effects"
expected = json.loads((project / "docs/verification/art-sha256.json").read_text())
actual = {p.relative_to(mod).as_posix():sha256(p.read_bytes()).hexdigest()
          for p in sorted(mod.rglob("*.png"))}
if actual != expected:
    differences = [name for name in sorted(set(actual) | set(expected))
                   if actual.get(name) != expected.get(name)]
    raise SystemExit("Art inventory differs: " + ", ".join(differences))
print(f"Verified {len(actual)} shipping images.")
