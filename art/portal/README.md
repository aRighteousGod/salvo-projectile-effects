# Magazine thumbnail

The steel magazine is an original vector drawing. Eight frames from SALVO’s exotic flight definitions supply the bodies, glow and visible wake particles. Their native proportions and registration are preserved. The compositor lists the family IDs, tick numbers and slot coordinates.

The checked-in PNG renders the SVG at 1536 × 1536. To regenerate it after editing the SVG, run the first command with the Node package sharp available. The second command composites the shipping sprites with Pillow and Lua. Run both from the repository root.

```text
node -e "require('sharp')('art/portal/magazine.svg',{density:144}).png().toFile('art/portal/magazine-vector.png')"
python scripts/art/magazine_thumbnail.py --mod salvo-projectile-effects --backplate art/portal/magazine-vector.png --lua lua --output portal/images/thumbnail.png
```

Copy the generated 144-pixel companion to `salvo-projectile-effects/thumbnail.png` before building the mod.
