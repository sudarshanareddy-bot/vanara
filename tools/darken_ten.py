"""The Ten-Faced Guard must frighten: his skin like ash, his cloth dark as old blood, his gold like bronze, no bright green or crimson.

    python3 tools/darken_ten.py      run again when a new model of him (slice/characters/r_ten.glb) has brought its own colours
Works on the small sheet of flat colours only; run twice it changes nothing more (it knows the colours it made)."""
from PIL import Image

F = "slice/characters/r_ten_r_ten_colour.png"
TO = {(13, 121, 82): (46, 58, 52), (28, 85, 55): (27, 35, 31), (36, 104, 68): (36, 46, 41), (169, 13, 62): (38, 7, 10),
      (132, 127, 105): (74, 64, 52), (179, 169, 146): (98, 86, 70), (185, 183, 177): (106, 96, 82), (189, 185, 173): (110, 98, 82),
      (155, 98, 13): (92, 56, 16), (164, 105, 21): (100, 62, 20), (170, 116, 14): (104, 68, 18), (201, 154, 13): (126, 86, 24), (205, 171, 83): (134, 102, 52)}
im = Image.open(F).convert("RGB")
im.putdata([TO.get(p, p) for p in im.getdata()])
im.save(F)
