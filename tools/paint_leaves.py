"""Paints the hanging leaf clusters of the trees (slice/assets/env/leaves/*.png). Our own drawing, no photograph.
Run: python3 tools/paint_leaves.py [sheet.png]. One picture: twig at the top middle, leaves hanging from it."""
import math, random, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

S, SS = 512, 3  # size, oversampling
# how wide a leaf is along its length (0 stem, 1 tip), its length and width, colours (dark, light, vein), how it hangs
KINDS = {
    "mango": dict(w=lambda t: math.sin(math.pi * t ** 0.85) ** 0.6, long=0.30, wide=0.13, dark=(38, 84, 30), light=(104, 160, 52), vein=(176, 200, 104), n=40, fan=60, tufts=8),
    "banyan": dict(w=lambda t: math.sin(math.pi * t ** 0.9) ** 0.55, long=0.24, wide=0.15, dark=(30, 88, 34), light=(88, 156, 54), vein=(196, 214, 130), n=44, fan=80, tufts=8),
    "peepal": dict(w=lambda t: (min(t / 0.24, 1.0) ** 0.5) * max(0.0, 1 - max(t - 0.24, 0) / 0.66) ** 0.62 + (0.03 if 0.05 < t < 0.95 else 0), long=0.23, wide=0.20, dark=(46, 98, 38), light=(128, 176, 66), vein=(206, 216, 132), n=44, fan=48, tufts=9),
}


def leaf(big, k, at, turn, size, luck):
    """One leaf, from its stem at `at`, pointing `turn` radians from straight down."""
    n, long, wide = 22, k["long"] * S * SS * size, k["wide"] * S * SS * size * luck.uniform(0.75, 1.05) * 0.5
    bend = luck.uniform(-0.35, 0.35)
    mid, x, y, a = [], at[0], at[1], turn
    for i in range(n + 1):
        mid.append((x, y, a))
        a += bend / n - turn * 0.35 / n  # the tip hangs
        x += math.sin(a) * long / n
        y += math.cos(a) * long / n
    side = {}
    for s in (-1, 1):
        side[s] = [(m[0] + s * math.cos(m[2]) * wide * k["w"](i / n), m[1] - s * math.sin(m[2]) * wide * k["w"](i / n)) for i, m in enumerate(mid)]
    line = [(m[0], m[1]) for m in mid]
    b = luck.uniform(0.0, 1.0)
    base = [k["dark"][c] + (k["light"][c] - k["dark"][c]) * (0.25 + 0.55 * b) for c in range(3)]
    tone = lambda f: tuple(int(max(0, min(255, c * f))) for c in base) + (255,)
    d = ImageDraw.Draw(big)
    d.polygon(side[-1] + side[1][::-1], fill=tone(0.72))  # a darker rim holds the leaves apart
    inner = lambda s, f: [(l[0] + (p[0] - l[0]) * f, l[1] + (p[1] - l[1]) * f) for p, l in zip(side[s], line)]
    d.polygon(inner(-1, 0.9) + line[::-1], fill=tone(1.18))
    d.polygon(inner(1, 0.9) + line[::-1], fill=tone(0.94))
    for i in range(4, n - 3, 4):  # side veins, faint
        for s in (-1, 1):
            q = inner(s, 0.8)[min(i + 3, n)]
            d.line([line[i], q], fill=tone(1.32 if s < 0 else 1.1), width=SS)
    d.line(line[: n - 1], fill=tuple(int((v + c) / 2) for v, c in zip(k["vein"], base)) + (255,), width=int(SS * 1.6))


def paint(name):
    k, luck = KINDS[name], random.Random(name)
    B = S * SS
    big = Image.new("RGBA", (B, B), (0, 0, 0, 0))
    d = ImageDraw.Draw(big)
    # a twig that hangs down the middle, side shoots left and right; at the end of each a whorl of leaves
    tufts = []
    for i in range(k["tufts"]):
        t = i / (k["tufts"] - 1)
        f = (0 if i in (0, k["tufts"] - 1) else (-1) ** i) * math.sin(math.pi * (0.2 + 0.75 * t)) ** 0.7
        tufts.append((B * (0.5 + f * (0.26 if i % 4 in (1, 2) else 0.11)), B * (0.04 + 0.62 * t), f))
    for x, y, f in tufts:
        d.line([(B * 0.5, B * 0.01), (B * 0.5, max(y - B * 0.10, B * 0.01)), (x, y)], fill=(74, 82, 44, 255), width=SS * 3, joint="curve")
    todo = []
    for i in range(k["n"]):
        x, y, f = tufts[i % len(tufts)]
        todo.append((y + luck.uniform(-0.02, 0.06) * B, x + luck.uniform(-0.03, 0.03) * B, math.radians(luck.uniform(-1, 1) * k["fan"] + f * 22)))
    for y, x, a in sorted(todo, reverse=True):  # upper ones lie over lower ones
        leaf(big, k, (x, y), a, luck.uniform(0.8, 1.08), luck)
    im = big.resize((S, S), Image.LANCZOS)
    # colour runs on under the clear parts, or the edges turn dark when seen small
    a = np.asarray(im).astype(float)
    rgb, al = a[..., :3], a[..., 3:] / 255
    out, seen = rgb.copy(), al.copy()
    for r in (2, 5, 12, 40):
        w = np.asarray(im.getchannel("A").filter(ImageFilter.GaussianBlur(r))).astype(float)[..., None] / 255
        c = np.dstack([np.asarray(Image.fromarray((rgb[..., i] * al[..., 0]).astype("uint8")).filter(ImageFilter.GaussianBlur(r))) for i in range(3)]).astype(float)
        fill = c / np.maximum(w, 1e-3)
        ok = (seen < 0.5) & (w > 0.02)
        out = np.where(ok, fill, out)
        seen = np.where(ok, 1, seen)
    out = np.where(seen < 0.5, np.array(k["dark"]), out)
    Image.fromarray(np.dstack([np.clip(out, 0, 255), a[..., 3]]).astype("uint8")).save(f"slice/assets/env/leaves/{name}.png")
    return im


ims = [paint(n) for n in KINDS]
for n, im in zip(KINDS, ims):
    print(n, "covers %.2f of its card" % (np.asarray(im)[..., 3] > 100).mean())
if len(sys.argv) > 1:
    sheet = Image.new("RGB", (300 * len(ims), 300), (110, 60, 140))
    for i, im in enumerate(ims):
        t = im.resize((300, 300), Image.LANCZOS)
        sheet.paste(t, (300 * i, 0), t)
    sheet.save(sys.argv[1])
