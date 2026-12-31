#!/usr/bin/env python3
"""Draws the golden signs that belong with the Om (slice/devotion/golden_sign.gd):
a lotus petal, a lamp flame, a temple bell, a conch,
the soft light round them, and two pictures that glow on the ground: a kolam
round a lamp and the ring a conch sends out. Carved gold as in tools/make_om.py:
a raised ridge, light from the upper left, a dark rim.
    python3 tools/make_signs.py        writes slice/assets/signs/*.png"""
import math, os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

OUT = "slice/assets/signs/"
W = 1024  # every picture is drawn this large and saved smaller
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(7)


def carve(mask, grooves=None, bevel=46.0, shade=1.0):
    """mask, grooves: 0..1 pictures of W x W. Returns carved gold with alpha."""
    mask = nd.gaussian_filter(mask.astype(np.float32), 2)
    inside = nd.distance_transform_edt(mask > 0.5)
    h = np.sin(np.clip(inside / bevel, 0, 1) * np.pi / 2) ** 0.8
    if grooves is not None:
        h -= nd.gaussian_filter(grooves.astype(np.float32), 3) * 0.55
    h = nd.gaussian_filter(h, 4)
    h += nd.gaussian_filter(rng.normal(size=h.shape), 7) * 0.03 * (mask > 0.5)
    gy, gx = np.gradient(h * 46.0)
    n = np.dstack([-gx, -gy, np.ones_like(h)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    L = np.array([-0.5, -0.62, 0.6]); L /= np.linalg.norm(L)
    lit = np.clip((n * L).sum(2), 0, 1)
    half = L + np.array([0, 0, 1.0]); half /= np.linalg.norm(half)
    spec = np.clip((n * half).sum(2), 0, 1) ** 40
    deep, gold, pale = np.array([0.42, 0.20, 0.03]), np.array([1.0, 0.70, 0.16]), np.array([1.0, 0.96, 0.72])
    k = (lit[..., None] - 0.25) / 0.75
    rgb = np.where(k < 0.5, deep + (gold - deep) * np.clip(k * 2, 0, 1), gold + (pale - gold) * np.clip(k * 2 - 1, 0, 1) * 0.55)
    rgb = np.clip(rgb + spec[..., None] * pale * 0.8, 0, 1) * shade
    rim = np.clip(inside / 14.0, 0, 1)[..., None] ** 1.5
    rgb = rgb * (0.16 + 0.84 * rim)
    return np.dstack([rgb, nd.gaussian_filter(mask, 1.2)])


def save(name, rgba, size):
    Image.fromarray((np.clip(rgba, 0, 1) * 255).astype(np.uint8), "RGBA").resize(size, Image.LANCZOS).save(OUT + name)


def blank():
    im = Image.new("L", (W, W), 0)
    return im, ImageDraw.Draw(im)


def arr(im):
    return np.asarray(im, np.float32) / 255.0


def outline(width, mid=lambda t: 0.0, top=0.04, bottom=0.96, n=200):
    """A shape that stands upright: width(t) is its half width, t 0 at the foot and 1 at the tip; all in parts of W."""
    left, right = [], []
    for i in range(n + 1):
        t = i / n
        y = bottom + (top - bottom) * t
        c = 0.5 + mid(t)
        left.append(((c - width(t)) * W, y * W))
        right.append(((c + width(t)) * W, y * W))
    return left + right[::-1]


# ---- the lotus petal: narrow foot, full belly, a point; one vein up the middle
im, d = blank()
petal = lambda t: max(0.045, 0.27 * math.sin(math.pi / 2 * min(t / 0.5, 1.0)) ** 0.7) if t <= 0.5 else 0.27 * (1 - ((t - 0.5) / 0.5) ** 1.7)
d.polygon(outline(petal), fill=255)
g, gd = blank()
gd.line([(0.5 * W, 0.90 * W), (0.5 * W, 0.20 * W)], fill=255, width=7)
save("petal.png", carve(arr(im), arr(g), bevel=60), (256, 256))

# ---- the lamp flame: a drop that leans a little, a smaller flame cut inside
im, d = blank()
flame = lambda t: 0.25 * (math.sin(math.pi * min(t / 0.56, 1.0) / 2) ** 0.9) * ((1 - t) ** 0.62) * 1.55
lean = lambda t: 0.035 * math.sin(t * math.pi * 1.15) * t
d.polygon(outline(flame, lean, top=0.05, bottom=0.93), fill=255)
g, gd = blank()
inner = lambda t: 0.5 * flame(t)
gd.line(outline(inner, lambda t: lean(t * 0.6), top=0.40, bottom=0.86) + [outline(inner, lambda t: lean(t * 0.6), top=0.40, bottom=0.86)[0]], fill=255, width=8)
save("flame.png", carve(arr(im), arr(g), bevel=64), (256, 256))

# ---- the temple bell: a ring to hang by, the crown, the body that flares, the tongue
im, d = blank()
def bell(t):  # t 0 at the lip, 1 at the crown
    y = 1 - t
    return 0.115 + 0.135 * math.sin(min(y / 0.42, 1.0) * math.pi / 2) + 0.10 * y ** 5
d.polygon(outline(bell, top=0.25, bottom=0.80), fill=255)
d.rounded_rectangle([0.455 * W, 0.17 * W, 0.545 * W, 0.27 * W], radius=14, fill=255)
d.ellipse([0.42 * W, 0.045 * W, 0.58 * W, 0.205 * W], fill=255)
d.ellipse([0.445 * W, 0.80 * W, 0.555 * W, 0.91 * W], fill=255)
hole, hd = blank()
hd.ellipse([0.47 * W, 0.095 * W, 0.53 * W, 0.155 * W], fill=255)
m = np.clip(arr(im) - arr(hole), 0, 1)
g, gd = blank()
for y, wd in ((0.36, 6), (0.585, 7), (0.615, 5), (0.745, 8)):
    gd.line([(0.1 * W, y * W), (0.9 * W, y * W)], fill=255, width=wd)
for i in range(7):  # a row of beads between the bands
    x = 0.5 + (i - 3) * 0.058
    gd.ellipse([(x - 0.016) * W, 0.665 * W, (x + 0.016) * W, 0.697 * W], fill=200)
save("bell.png", carve(m, arr(g), bevel=70), (256, 256))

# ---- the conch (shankha): the turns of the spire, the full body, the long tail, the mouth
im, d = blank()
def conch(t):  # t 0 at the tail, 1 at the top of the spire
    body = 0.262 * (math.sin(math.pi * min(t / 0.60, 1.0) / 2) ** 1.25)
    if t > 0.60:
        u = (t - 0.60) / 0.40
        body = 0.262 * (1 - u) ** 0.8 * (1.0 + 0.09 * math.sin(u * math.pi * 6.5))
    return max(body, 0.012)
d.polygon(outline(conch, lambda t: -0.05 * (1 - t) ** 2, top=0.06, bottom=0.95), fill=255)
g, gd = blank()
for y, half, wd in ((0.405, 0.27, 7), (0.305, 0.19, 6), (0.225, 0.13, 5), (0.155, 0.08, 4)):  # the turns
    gd.arc([(0.5 - half) * W, (y - 0.05) * W, (0.5 + half) * W, (y + 0.05) * W], 0, 180, fill=255, width=wd)
gd.arc([0.36 * W, 0.34 * W, 0.70 * W, 1.02 * W], 268, 62, fill=255, width=20)  # the mouth
for i in range(4):  # ribs that run down the body
    x = 0.31 + i * 0.062
    gd.arc([(x - 0.30) * W, 0.40 * W, (x + 0.10) * W, 1.05 * W], 300, 20, fill=120, width=4)
a = carve(arr(im), arr(g), bevel=74)
a = nd.rotate(a, 24, axes=(1, 0), reshape=False, order=1)  # held as it is blown, the spire up and back
save("conch.png", a, (256, 256))

# ---- the soft light round a sign
y, x = np.mgrid[0:256, 0:256]
r = np.hypot(x - 127.5, y - 127.5) / 127.5
halo = np.clip(np.exp(-(r / 0.42) ** 2) * 0.9 + np.exp(-(r / 0.75) ** 2) * 0.35, 0, 1) * np.clip((1 - r) * 4, 0, 1)
Image.fromarray((halo * 255).astype(np.uint8), "L").save(OUT + "halo.png")

# ---- on the ground: a kolam round the lamp, drawn in one line that crosses itself, with its dots
S = 512
y, x = np.mgrid[0:S, 0:S]
u, v = (x - S / 2 + 0.5) / (S / 2), (y - S / 2 + 0.5) / (S / 2)
r, th = np.hypot(u, v), np.arctan2(v, u)
line = lambda r0, wd: np.exp(-((r - r0) / wd) ** 2)
k = line(0.62 + 0.13 * np.cos(8 * th), 0.016) + line(0.62 - 0.13 * np.cos(8 * th), 0.016)
k += line(0.30 + 0.07 * np.cos(8 * th), 0.014) + line(0.30 - 0.07 * np.cos(8 * th), 0.014)
k += line(0.86, 0.010) * (0.55 + 0.45 * np.cos(16 * th))
for i in range(16):
    a0 = i * math.tau / 16 + math.tau / 32
    for r0 in (0.455, 0.80):
        k += np.exp(-(((u - r0 * np.cos(a0)) ** 2 + (v - r0 * np.sin(a0)) ** 2) / 0.018 ** 2))
k = np.clip(k, 0, 1) * np.clip((0.97 - r) * 12, 0, 1)
k *= 0.82 + 0.18 * nd.gaussian_filter(rng.normal(size=k.shape), 5) * 6  # drawn by hand: not everywhere as strong
gold = np.array([1.0, 0.62, 0.20])
Image.fromarray((np.clip(k, 0, 1)[..., None] * gold * 255).astype(np.uint8), "RGB").save(OUT + "kolam.png")

# ---- on the ground: the ring a conch sends out; uneven, torn, never a smooth hoop
tear = nd.gaussian_filter1d(rng.normal(size=720), 9, mode="wrap") * 9
ti = ((th + math.pi) / math.tau * 719).astype(int)
ring = np.exp(-((r - 0.80 - tear[ti] * 0.012) / (0.030 + 0.016 * np.sin(th * 3 + 1))) ** 2) * np.clip(0.75 + tear[(ti * 3) % 720] * 0.5, 0.1, 1)
ring += 0.35 * np.exp(-((r - 0.66) / 0.09) ** 2) * (r < 0.80)
ring *= np.clip((0.97 - r) * 12, 0, 1)
Image.fromarray((np.clip(ring, 0, 1)[..., None] * gold * 255).astype(np.uint8), "RGB").save(OUT + "ring.png")
print("signs drawn")
