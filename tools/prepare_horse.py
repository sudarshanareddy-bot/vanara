"""Narantaka's horse, from the CC0 "Realtime Ranchers" pack
(opengameart.org/content/realtime-ranchers-3d-model-pack, horse.zip).
Stands it on the ground in metres, facing +z, and shrinks its pictures.

    python3 -I tools/prepare_horse.py <unpacked horse folder> slice/assets/wildlife
"""
import sys
from pathlib import Path
from PIL import Image

src, out = Path(sys.argv[1]), Path(sys.argv[2])
S = 0.257 # its back is 1.95 m high: a warhorse for a very tall rider
lines = {"head": [], "coat": [], "hair": [], "eye": []}
part = "coat"
for l in (src / "LD_HorseRtime02.obj").read_text().splitlines():
    w = l.split()
    if not w:
        continue
    if w[0] == "v":
        x, y, z = (float(q) for q in w[1:4])
        lines["head"].append("v %.4f %.4f %.4f" % (x * S, (y + 5.01) * S, z * S))
    elif w[0] == "vt":
        lines["head"].append("vt %.4f %.4f" % (float(w[1]), float(w[2])))
    elif w[0] == "vn":
        lines["head"].append(l)
    elif w[0] == "usemtl":
        part = "eye" if "Eye" in w[1] else ("hair" if "Hair" in w[1] else "coat")
    elif w[0] == "f":
        lines[part].append(l)
body = lines["head"]
for p in ["coat", "hair", "eye"]:
    body += ["usemtl " + p, "s 1"] + lines[p]
(out / "horse.obj").write_text("\n".join(body) + "\n")
Image.open(src / "HorseMain2k00.png").convert("RGB").resize((1024, 1024), Image.LANCZOS).save(out / "horse_coat.jpg", quality=88)
Image.open(src / "Hair12Main2k.png").convert("RGBA").resize((1024, 1024), Image.LANCZOS).save(out / "horse_hair.png")
