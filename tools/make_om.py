#!/usr/bin/env python3
"""Draws the golden Om that floats over Angada while he meditates.
The letter is the one in the game's own font, Eczar (OFL), so it is written
correctly; here it becomes carved gold: a raised ridge, light from the upper
left, a dark rim. Writes slice/assets/om/om.png (gold with its own alpha) and
om_halo.png (the soft light round it).   python3 tools/make_om.py"""
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy import ndimage as nd

S, BIG = 512, 2048
font = ImageFont.truetype("slice/assets/fonts/Eczar.ttf", 1500)
im = Image.new("L", (BIG, BIG), 0)
d = ImageDraw.Draw(im)
box = d.textbbox((0, 0), "\u0950", font=font)
d.text(((BIG - box[2] - box[0]) / 2, (BIG - box[3] - box[1]) / 2), "\u0950", font=font, fill=255)
mask = np.asarray(im, np.float32) / 255.0
mask = nd.gaussian_filter((nd.distance_transform_edt(mask < 0.5) < 25).astype(np.float32), 2)  # heavier strokes: it is read from the play camera, far away
inside = nd.distance_transform_edt(mask > 0.5)
h = np.clip(inside / 62.0, 0, 1)  # a bevel that rises from the edge
h = np.sin(h * np.pi / 2) ** 0.8
h = nd.gaussian_filter(h, 5)
# fine chisel marks along the ridge
rng = np.random.default_rng(7)
h += nd.gaussian_filter(rng.normal(size=h.shape), 9) * 0.035 * (mask > 0.5)
gy, gx = np.gradient(h * 60.0)
n = np.dstack([-gx, -gy, np.ones_like(h)])
n /= np.linalg.norm(n, axis=2, keepdims=True)
L = np.array([-0.5, -0.62, 0.6]); L /= np.linalg.norm(L)
lit = np.clip((n * L).sum(2), 0, 1)
half = L + np.array([0, 0, 1.0]); half /= np.linalg.norm(half)
spec = np.clip((n * half).sum(2), 0, 1) ** 40
deep, gold, pale = np.array([0.42, 0.20, 0.03]), np.array([1.0, 0.70, 0.16]), np.array([1.0, 0.96, 0.72])
k = (lit[..., None] - 0.25) / 0.75
rgb = np.where(k < 0.5, deep + (gold - deep) * np.clip(k * 2, 0, 1), gold + (pale - gold) * np.clip(k * 2 - 1, 0, 1) * 0.55)
rgb = np.clip(rgb + spec[..., None] * pale * 0.8, 0, 1)
rim = np.clip(inside / 20.0, 0, 1)[..., None] ** 1.5  # the dark rim that keeps it readable against a bright sky
rgb = rgb * (0.16 + 0.84 * rim)
out = np.dstack([rgb, nd.gaussian_filter(mask, 1.2)])
Image.fromarray((out * 255).astype(np.uint8), "RGBA").resize((S, S), Image.LANCZOS).save("slice/assets/om/om.png")
halo = nd.gaussian_filter(mask, 60) * 0.9 + nd.gaussian_filter(mask, 190) * 1.1
halo = np.clip(halo, 0, 1)
Image.fromarray((halo * 255).astype(np.uint8), "L").resize((S // 2, S // 2), Image.LANCZOS).save("slice/assets/om/om_halo.png")
