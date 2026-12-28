#!/usr/bin/env python3
"""Carves the stone frame round the chapter map, after the bands on the walls of Hampi: a
row of beads, a creeper that winds between lotus flowers, a row of petals towards the map.
  python3 tools/india_map/frame.py      -> slice/assets/ui/maps/frame.png, frame_gold.png
frame_gold.png: where the gold is let in (ui/india_frame.gd fills it as lands are freed).
"""
import math, os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "slice", "assets", "ui", "maps")
W, H, B = 1920, 1080, 76 # how wide the band is
S = 2 # drawn twice as large


def sheet():
    im = Image.new("L", (W * S, H * S))
    return im, ImageDraw.Draw(im)


def dome(im, wide, tall):
    """A drawn shape becomes a rounded relief."""
    a = np.asarray(im, np.float32) / 255
    d = nd.distance_transform_edt(a > 0.5) / S
    t = np.clip(d / wide, 0, 1)
    return np.sqrt(1 - (1 - t) ** 2) * tall


def petal(d, x, y, turn, long, wide, fill=255):
    pts = []
    for side in (1, -1):
        for i in range(12):
            k = i / 12 if side > 0 else 1 - i / 12
            w = math.sin(math.pi * k ** 0.72) ** 0.9 * wide / 2
            px, py = side * w, -k * long
            pts.append(((x + px * math.cos(turn) - py * math.sin(turn)) * S, (y + px * math.sin(turn) + py * math.cos(turn)) * S))
    d.polygon(pts, fill=fill)


def disc(d, x, y, r, fill=255):
    d.ellipse([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], fill=fill)


yy, xx = np.mgrid[0:H * S, 0:W * S].astype(np.float32) / S
edge = np.minimum(np.minimum(xx, W - xx), np.minimum(yy, H - yy)) # how far from the outer edge
high = np.zeros((H * S, W * S), np.float32)


def band(a, b, tall, soft=2.0):
    return np.clip(np.minimum(edge - a, b - edge) / soft, 0, 1) * tall


high += band(0, 9, 7) + band(17, 21, 5, 1.5) + band(56, 60, 5, 1.5) + band(0, B, 3, 3)


def along(step, at):
    """Places round the frame, `at` from the outer edge: x, y, direction, count."""
    out = []
    for side in range(4):
        long = (W if side % 2 == 0 else H) - 2 * B
        n = round(long / step)
        for i in range(n):
            u = B + (i + 0.5) * long / n
            x, y, t = [(u, at, 0.0), (W - at, u, math.pi / 2), (W - u, H - at, math.pi), (at, H - u, -math.pi / 2)][side]
            out.append((x, y, t, i, n))
    return out


beads, d = sheet()
for x, y, t, i, n in along(9.4, 13):
    disc(d, x, y, 3.7)
high += dome(beads, 3.4, 5)
leaves, d = sheet()
for x, y, t, i, n in along(15, 74): # petals hang towards the map
    petal(d, x + math.sin(t) * 13, y - math.cos(t) * 13, t + math.pi, 15, 13.5)
high += dome(leaves, 5.0, 7)

vine, d = sheet()
gold, g = sheet()
flowers, f = sheet()
hearts, q = sheet()
for x, y, t, i, n in along(74, 38.5):
    c, s = math.cos(t), math.sin(t)
    at = lambda u, v: ((x + u * c - v * s), (y + u * s + v * c))
    if i % 2 == 0:
        for k in range(10):
            petal(f, x, y, k * math.tau / 10, 16, 8.6)
        for k in range(10):
            petal(g, x, y, (k + 0.5) * math.tau / 10, 12.5, 3.0)
        disc(q, x, y, 5.2)
        disc(g, x, y, 3.4)
    else: # a turn of the creeper, with three leaves
        for m in (1, -1):
            pts = []
            for j in range(40):
                a = j / 39
                r = 15 * (1 - a * 0.72)
                w = math.pi * (0.5 + 2.3 * a) * m
                pts.append(at(math.cos(w) * r * 0.95 + m * 0, math.sin(w) * r * 0.9))
            line = [(p[0] * S, p[1] * S) for p in pts]
            if m == 1:
                d.line(line, fill=255, width=int(4.4 * S), joint="curve")
                g.line(line, fill=255, width=int(1.5 * S), joint="curve")
        for u, v, turn in [(-24, -9, -1.9), (-24, 9, -1.2), (24, -9, 1.9), (24, 9, 1.2), (0, 0, 0.6)]:
            p = at(u * 0.62, v * 0.9)
            petal(d, p[0], p[1], turn + t, 14, 8)
        for m in (-1, 1): # stems to the flowers on both sides
            line = [tuple(z * S for z in at(m * (16 + j * 1.6), math.sin(j / 9 * math.pi) * 6 * m)) for j in range(16)]
            d.line(line, fill=255, width=int(3.8 * S), joint="curve")
            g.line(line, fill=255, width=int(1.3 * S), joint="curve")
high += dome(vine, 2.8, 6) + dome(flowers, 4.4, 8) + dome(hearts, 5, 6)

corner, d = sheet()
top, e = sheet()
for x, y in [(B / 2 + 2, B / 2 + 2), (W - B / 2 - 2, B / 2 + 2), (B / 2 + 2, H - B / 2 - 2), (W - B / 2 - 2, H - B / 2 - 2)]:
    mask = np.hypot(xx - x, yy - y)
    high = np.where(mask < 41, 4 + np.clip((41 - mask) / 3, 0, 1) * 5, high)
    for k in range(16):
        petal(d, x, y, k * math.tau / 16, 35, 12.5)
        petal(g, x, y, (k + 0.5) * math.tau / 16, 31, 2.6)
    for k in range(8):
        petal(e, x, y, (k + 0.5) * math.tau / 8, 20, 12)
        petal(g, x, y, k * math.tau / 8, 16, 3)
    disc(e, x, y, 6)
    disc(g, x, y, 4)
high += dome(corner, 5, 7) + dome(top, 5, 7)

rng = np.random.default_rng(4)
def noise(size):
    a = nd.gaussian_filter(rng.random((int(H * S / size) + 3, int(W * S / size) + 3)).astype(np.float32), 0.8)
    a = (a - a.mean()) / a.std()
    return np.asarray(Image.fromarray(a).resize((W * S, H * S), Image.BICUBIC))
worn = noise(60) * 0.5 + noise(16) * 0.35 + noise(5) * 0.25
high = nd.gaussian_filter(high * (0.86 + 0.09 * np.clip(noise(120), -1.6, 1.2)), 1.5) + worn * 0.62 # six hundred years of rain
high -= np.clip(noise(26) - 2.0, 0, 1) * 5 # chips
gy, gx = np.gradient(high * S * 0.62)
n = 1 / np.sqrt(gx * gx + gy * gy + 1)
light = np.clip((gx * 0.52 + gy * 0.62 + 0.62) * n, 0, 1.5)
hollow = np.clip((nd.gaussian_filter(high, 7) - high) / 5.5, 0, 1)
rock = Image.open(os.path.join(HERE, "..", "..", "slice/assets/env/granite/rock_boulder_dry_diff_1k.jpg")).convert("RGB")
rock = np.asarray(rock, np.float32) / 255
rock = np.tile(rock, (H * S // 1024 + 1, W * S // 1024 + 1, 1))[:H * S, :W * S]
grey = rock.mean(2, keepdims=True)
stone = np.array([0.60, 0.50, 0.41], np.float32) * (0.45 + 1.15 * grey / grey.mean() * 0.55)
stone = stone * (1 + 0.10 * np.clip(noise(200), -1, 1))[..., None]
moss = np.clip(hollow * 1.5 * np.clip(noise(90) + 0.2, 0, 1), 0, 1)[..., None]
stone = stone * (1 - moss * 0.45) + np.array([0.24, 0.28, 0.16]) * moss * 0.45
c = stone * (0.24 + 1.10 * light)[..., None] * (1 - 0.70 * hollow)[..., None]
alpha = np.clip(B - edge + 2, 0, 1) if False else np.clip((B - edge) * 1.0, 0, 1)
inner = np.clip((edge - (B - 17)) / 1.0, 0, 1) * (np.asarray(leaves, np.float32) < 128) * (edge > 61) # open between the petals
alpha = alpha * (1 - inner)
c = np.dstack([np.clip(c, 0, 1), alpha])
Image.fromarray((c * 255).astype(np.uint8)).resize((W, H), Image.LANCZOS).save(os.path.join(OUT, "frame.png"))
m = nd.gaussian_filter(np.asarray(gold, np.float32) / 255, 0.8) * (0.72 + 0.28 * np.clip(noise(9) + 0.9, 0, 1))
gl = np.clip(0.25 + 0.95 * light, 0, 1.3) / 1.3
g = np.dstack([gl, gl, gl, m * alpha])
Image.fromarray((np.clip(g, 0, 1) * 255).astype(np.uint8)).resize((W, H), Image.LANCZOS).save(os.path.join(OUT, "frame_gold.png"))

# ---------------------------------------------------------------- the seals of the chapters and levels
S = 3
D = 192


def seal(petals, gilt):
    """A round boss of stone, its rim a lotus; gilt: the metal has been let in."""
    yy, xx = np.mgrid[0:D * S, 0:D * S].astype(np.float32) / S - D / 2
    r = np.hypot(xx, yy)
    def shape(draw):
        im = Image.new("L", (D * S, D * S))
        draw(ImageDraw.Draw(im))
        return im
    rim = shape(lambda d: [petal(d, D / 2, D / 2, k * math.tau / petals, 88, 680 / petals) for k in range(petals)])
    high = dome(rim, 8, 12) * (r > 50)
    high += np.clip((66 - r) / 3, 0, 1) * 8 - np.clip((56 - r) / 4, 0, 1) * 9
    high += np.exp(-((r - 61) / 2.4) ** 2) * 5
    body = np.maximum(np.asarray(rim, np.float32) / 255, r < 66)
    n1 = nd.gaussian_filter(np.random.default_rng(2).random((D * S, D * S)).astype(np.float32), 5)
    n1 = (n1 - n1.mean()) / n1.std()
    high = nd.gaussian_filter(high, 2) + n1 * 0.45
    gy, gx = np.gradient(high * S * 0.55)
    light = np.clip((gx * 0.52 + gy * 0.62 + 0.62) / np.sqrt(gx * gx + gy * gy + 1), 0, 1.5)
    hollow = np.clip((nd.gaussian_filter(high, 12) - high) / 6, 0, 1)
    base = np.array([0.80, 0.54, 0.20] if gilt else [0.47, 0.42, 0.37], np.float32)
    shine = np.clip(light - 0.85, 0, 1) * (0.9 if gilt else 0.15)
    c = base * (0.25 + 1.0 * light)[..., None] * (1 - 0.65 * hollow)[..., None] * (1 + 0.06 * n1)[..., None] + shine[..., None]
    bowl = np.clip((55 - r) / 2, 0, 1)[..., None]
    c = c * (1 - bowl) + (np.array([0.20, 0.06, 0.04] if gilt else [0.13, 0.12, 0.12]) * (0.75 + 0.5 * light)[..., None]) * bowl
    a = nd.gaussian_filter(body, 1.2)
    shade = nd.gaussian_filter(np.roll(body, (5 * S, 3 * S), (0, 1)), 5 * S) * 0.6
    whole = a + shade * (1 - a)
    c = np.clip(c, 0, 1) * a[..., None] / np.maximum(whole, 1e-3)[..., None]
    return Image.fromarray((np.dstack([c, whole]) * 255).astype(np.uint8)).resize((D, D), Image.LANCZOS)


s = Image.new("RGBA", (D * 4, D))
for i, (p, g) in enumerate([(16, True), (16, False), (8, True), (8, False)]):
    s.paste(seal(p, g), (i * D, 0))
s.save(os.path.join(OUT, "seals.png"))
