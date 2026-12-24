"""Paints the little pictures the map is put together from, in the manner of
old Indian miniatures: round trees with rows of leaves, pink hills like heaps
of cushions, all with a fine dark outline.

python3 -I tools/paint_map_stamps.py slice/assets/ui/map_stamps.png

Eight in a row, 192 dots each. Their names stand in slice/ui/painting.gd.
"""
import math
import random
import sys

from PIL import Image, ImageDraw, ImageFilter

S = 192
K = 4  # painted larger, then made small
INK = (52, 34, 30, 255)


def new():
    im = Image.new("RGBA", (S * K, S * K), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def blob(r, cx, cy, rx, ry, rough=.05, n=60, seed=0):
    rnd = random.Random(seed)
    ph = [rnd.random() * 6.28 for _ in range(5)]
    out = []
    for i in range(n):
        a = 2 * math.pi * i / n
        k = 1 + rough * sum(math.sin(a * (j + 2) + ph[j]) for j in range(5)) / 2
        out.append(((cx + math.cos(a) * rx * k) * K, (cy + math.sin(a) * ry * k) * K))
    return out


def mix(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3)) + (255,)


def crown(d, cx, cy, rx, ry, dark, light, seed, leaf=5.0, gap=8.0):
    """A dark ball with rows of leaves laid on it like scales, lit from the upper left."""
    r = random.Random(seed)
    d.polygon(blob(r, cx, cy, rx + 2.2, ry + 2.2, .06, seed=seed), fill=INK)
    d.polygon(blob(r, cx, cy, rx, ry, .06, seed=seed), fill=dark + (255,))
    y = -ry + gap * .6
    row = 0
    while y < ry:
        w = rx * math.sqrt(max(0, 1 - (y / ry) ** 2)) - 2
        x = -w + (row % 2) * gap / 2
        while x <= w:
            t = max(0, min(1, .5 - (x / rx) * .35 - (y / ry) * .45 + r.uniform(-.12, .12)))
            c = mix(dark, light, t)
            px, py = cx + x + r.uniform(-1, 1), cy + y + r.uniform(-1, 1)
            for k in (-1, 0, 1):
                a = math.pi / 2 + k * .7 + r.uniform(-.1, .1)
                ex, ey = px + math.cos(a) * leaf, py + math.sin(a) * leaf
                d.line([(px * K, py * K), (ex * K, ey * K)], fill=c, width=int(2.3 * K))
            x += gap
        y += gap * .62
        row += 1


def trunk(d, cx, top, bottom, w, col=(122, 84, 58)):
    for g, c in ((1.6, INK), (0, col + (255,))):
        d.polygon([((cx - w * .6 - g) * K, top * K), ((cx + w * .6 + g) * K, top * K), ((cx + w + g) * K, bottom * K), ((cx + w * 1.7 + g) * K, (bottom + 4) * K), ((cx - w * 1.7 - g) * K, (bottom + 4) * K), ((cx - w - g) * K, bottom * K)], fill=c)


def round_tree():
    im, d = new()
    trunk(d, 96, 110, 176, 7)
    crown(d, 96, 78, 60, 56, (30, 74, 44), (120, 158, 70), 1)
    return im


def mango():
    im, d = new()
    trunk(d, 96, 110, 176, 8)
    crown(d, 96, 84, 66, 48, (24, 62, 50), (92, 142, 78), 2)
    r = random.Random(4)
    for _ in range(16):
        a, q = r.random() * 6.28, r.random() ** .5
        x, y = 96 + math.cos(a) * 54 * q, 86 + math.sin(a) * 38 * q
        d.ellipse([(x - 4.4) * K, (y - 5.4) * K, (x + 4.4) * K, (y + 5.4) * K], fill=INK)
        d.ellipse([(x - 3.2) * K, (y - 4.2) * K, (x + 3.2) * K, (y + 4.2) * K], fill=(230, 160, 56, 255))
    return im


def banyan():
    im, d = new()
    for x in (54, 70, 122, 138):
        d.line([(x * K, 100 * K), (x * K, 178 * K)], fill=INK, width=int(4.5 * K))
        d.line([(x * K, 100 * K), (x * K, 177 * K)], fill=(140, 104, 74, 255), width=int(2.4 * K))
    trunk(d, 96, 100, 176, 12, (134, 98, 70))
    crown(d, 96, 74, 80, 46, (38, 82, 40), (142, 168, 74), 3, 5.5, 9)
    return im


def palm():
    im, d = new()
    pts = [(96 + 12 * math.sin(t * 1.5), 178 - 104 * t) for t in [i / 12 for i in range(13)]]
    for w, c in ((9.5, INK), (6, (164, 128, 88, 255))):
        d.line([(x * K, y * K) for x, y in pts], fill=c, width=int(w * K), joint="curve")
    cx, cy = pts[-1]
    for g, c in ((1, INK), (0, None)):
        for i in range(11):
            a = math.pi * (1.36 * i / 10 - 1.18)
            line = [(cx + math.cos(a) * 58 * t, cy + math.sin(a) * 46 * t + 46 * t * t) for t in [k / 9 for k in range(10)]]
            col = c or mix((36, 84, 52), (124, 160, 74), .8 if i < 6 else .3)
            for k in range(1, 10):
                x, y = line[k]
                q = 13 * math.sin(math.pi * k / 10) + 3
                for side in (-1, 1):
                    d.line([(x * K, y * K), ((x + side * q * .45) * K, (y + q) * K)], fill=col, width=int((3.6 + g * 2.4) * K))
            d.line([(x * K, y * K) for x, y in line], fill=col, width=int((3 + g * 2.4) * K))
    return im


def bamboo():
    im, d = new()
    r = random.Random(9)
    for i in range(7):
        x0 = 66 + i * 10
        lean = (i - 3) * 9
        for w, c in ((6.5, INK), (4, (150, 164, 84, 255))):
            d.line([(x0 * K, 178 * K), ((x0 + lean * .3) * K, 110 * K), ((x0 + lean) * K, 40 * K)], fill=c, width=int(w * K), joint="curve")
    for g in (1, 0):
        r.seed(9)
        for i in range(95):
            x, y = 96 + r.gauss(0, 30), 78 + r.uniform(-52, 42)
            a = r.uniform(.3, 2.8)
            t = r.random()
            c = INK if g else mix((44, 96, 50), (156, 178, 82), t)
            d.line([(x * K, y * K), ((x + math.cos(a) * 13) * K, (y + math.sin(a) * 13) * K)], fill=c, width=int((3.4 + g * 2.2) * K))
    return im


def cushion(d, cx, cy, rx, ry, base, seed):
    """One rounded rock: outline, body, a light brow, strokes of shade."""
    r = random.Random(seed)
    shape = blob(r, cx, cy, rx, ry, .07, seed=seed)
    big = blob(r, cx, cy, rx + 1.8, ry + 1.8, .07, seed=seed)
    d.polygon(big, fill=INK)
    d.polygon(shape, fill=base + (255,))
    light, dark = mix(base, (252, 232, 210), .55), mix(base, (92, 58, 74), .5)
    for i in range(int(rx * 1.4)):
        a = r.uniform(-2.9, -1.3)
        q = r.uniform(.45, .85)
        x, y = cx + math.cos(a) * rx * q, cy + math.sin(a) * ry * q
        d.line([(x * K, y * K), ((x + rx * .16) * K, (y - ry * .05) * K)], fill=light, width=int(1.7 * K))
    for i in range(int(rx * 1.3)):
        a = r.uniform(-.35, 1.5)
        q = r.uniform(.5, .9)
        x, y = cx + math.cos(a) * rx * q, cy + math.sin(a) * ry * q
        d.line([(x * K, y * K), ((x - rx * .05) * K, (y + ry * .14) * K)], fill=dark, width=int(1.5 * K))


PINK = [(206, 158, 142), (196, 146, 140), (216, 174, 146), (182, 140, 146), (202, 164, 158)]


def heap(seed, rows):
    im, d = new()
    r = random.Random(seed)
    for y, xs, size in rows:
        for x in xs:
            s = size * r.uniform(.85, 1.15)
            cushion(d, x + r.uniform(-4, 4), y + r.uniform(-3, 3), s, s * r.uniform(.72, .95), r.choice(PINK), r.randrange(9999))
    return im


def boulder():
    return heap(11, [(140, [74, 122], 27), (158, [100], 24)])


def hill():
    return heap(12, [(84, [96], 26), (112, [66, 122], 30), (140, [46, 94, 142], 33), (162, [70, 118], 24)])


def mountain():
    return heap(13, [(34, [100], 20), (56, [78, 118], 24), (84, [58, 98, 138], 27), (116, [44, 78, 114, 148], 28), (146, [38, 68, 104, 138, 156], 26), (166, [54, 96, 136], 19)])


def tower(d, cx, foot, w, h, base=(226, 206, 170)):
    n = 7
    for i in range(n):
        y1, y0 = foot - h * i / n, foot - h * (i + 1) / n
        a, b = w * (1 - .72 * i / n), w * (1 - .72 * (i + .8) / n)
        d.polygon([((cx - a - 1.7) * K, (y1 + 1) * K), ((cx + a + 1.7) * K, (y1 + 1) * K), ((cx + b + 1.7) * K, (y0 - 1) * K), ((cx - b - 1.7) * K, (y0 - 1) * K)], fill=INK)
        d.polygon([((cx - a) * K, y1 * K), ((cx + a) * K, y1 * K), ((cx + b) * K, y0 * K), ((cx - b) * K, y0 * K)], fill=base + (255,))
        d.polygon([((cx + a * .35) * K, y1 * K), ((cx + a) * K, y1 * K), ((cx + b) * K, y0 * K), ((cx + b * .35) * K, y0 * K)], fill=mix(base, (120, 84, 80), .35))
        for k in range(-2, 3):
            x = cx + a * .4 * k * .9
            d.line([(x * K, (y1 - 3) * K), (x * K, (y0 + 4) * K)], fill=mix(base, (120, 60, 50), .45), width=int(1.6 * K))
        d.line([((cx - a) * K, y1 * K), ((cx + a) * K, y1 * K)], fill=(190, 82, 48, 255), width=int(2.2 * K))
    top = foot - h
    d.rounded_rectangle([(cx - w * .34) * K, (top - 8) * K, (cx + w * .34) * K, (top + 1) * K], 4 * K, fill=(216, 156, 58, 255), outline=INK, width=int(1.6 * K))
    d.polygon([((cx - 2.5) * K, (top - 8) * K), ((cx + 2.5) * K, (top - 8) * K), (cx * K, (top - 20) * K)], fill=(216, 156, 58, 255), outline=INK)
    d.rectangle([(cx - w * .16) * K, (foot - h * .13) * K, (cx + w * .16) * K, foot * K], fill=(74, 44, 44, 255))


def temple():
    im, d = new()
    tower(d, 96, 172, 44, 116)
    return im


def city():
    im = heap(21, [(70, [60, 104, 142], 30), (104, [44, 78, 118, 150], 30), (138, [42, 150], 29)])
    d = ImageDraw.Draw(im)
    d.pieslice([56 * K, 96 * K, 136 * K, 206 * K], 180, 360, fill=INK)
    d.pieslice([60 * K, 100 * K, 132 * K, 204 * K], 180, 360, fill=(86, 44, 40, 255))
    d.pieslice([72 * K, 116 * K, 120 * K, 192 * K], 180, 360, fill=(240, 176, 70, 255))
    tower(d, 36, 168, 18, 74)
    tower(d, 158, 168, 18, 74)
    tower(d, 98, 68, 15, 48)
    for x in range(52, 144, 9):
        d.rectangle([x * K, 152 * K, (x + 8) * K, 168 * K], fill=(214, 186, 150, 255), outline=INK, width=int(1.4 * K))
    return im


def hut():
    im, d = new()
    d.rectangle([66 * K, 126 * K, 126 * K, 170 * K], fill=(206, 150, 104, 255), outline=INK, width=int(2.4 * K))
    d.rectangle([88 * K, 140 * K, 104 * K, 170 * K], fill=(74, 44, 44, 255))
    d.polygon([(48 * K, 132 * K), (144 * K, 132 * K), (96 * K, 78 * K)], fill=(196, 158, 88, 255), outline=INK)
    for i in range(-6, 7):
        d.line([(96 * K, 80 * K), ((96 + i * 7.4) * K, 131 * K)], fill=(140, 102, 60, 255), width=int(1.5 * K))
    d.line([(48 * K, 132 * K), (144 * K, 132 * K), (96 * K, 78 * K), (48 * K, 132 * K)], fill=INK, width=int(2.4 * K), joint="curve")
    return im


def lotus():
    im, d = new()
    for dx, dy, s in ((0, 0, 1.0),):
        for i, a in enumerate((-78, 78, -52, 52, -26, 26, 0)):
            q = math.radians(a - 90)
            L = 52 * s
            cx, cy = 96 + dx, 130 + dy
            tip = (cx + math.cos(q) * L, cy + math.sin(q) * L)
            n = (-math.sin(q), math.cos(q))
            m = (cx + math.cos(q) * L * .55, cy + math.sin(q) * L * .55)
            w = 13 * s
            poly = [(cx, cy), (m[0] + n[0] * w, m[1] + n[1] * w), tip, (m[0] - n[0] * w, m[1] - n[1] * w)]
            d.polygon([(x * K, y * K) for x, y in poly], fill=mix((214, 92, 120), (250, 206, 204), i / 6))
            d.line([(x * K, y * K) for x, y in poly + poly[:1]], fill=INK, width=int(1.8 * K), joint="curve")
    d.ellipse([46 * K, 124 * K, 146 * K, 146 * K], fill=(60, 116, 74, 255), outline=INK, width=int(2 * K))
    return im


def dead():
    im, d = new()

    def arm(x, y, a, L, w, n):
        ex, ey = x + math.cos(a) * L, y + math.sin(a) * L
        d.line([(x * K, y * K), (ex * K, ey * K)], fill=(60, 40, 40, 255), width=int(w * K))
        if n:
            for q in (-.5, .45):
                arm(ex, ey, a + q, L * .68, w * .65, n - 1)
    arm(96, 176, -1.57, 48, 11, 4)
    return im


def reeds():
    im, d = new()
    r = random.Random(3)
    for i in range(26):
        x = 96 + r.gauss(0, 22)
        a = -1.57 + (x - 96) * .012 + r.uniform(-.15, .15)
        L = r.uniform(24, 50)
        for w, c in ((4, INK), (2.2, mix((70, 112, 54), (176, 184, 92), r.random()))):
            d.line([(x * K, 172 * K), ((x + math.cos(a) * L) * K, (172 + math.sin(a) * L) * K)], fill=c, width=int(w * K))
    return im


ALL = [round_tree, mango, banyan, palm, bamboo, dead, reeds, lotus, boulder, hill, mountain, temple, city, hut]

if __name__ == "__main__":
    sheet = Image.new("RGBA", (S * 8, S * 2), (0, 0, 0, 0))
    for i, f in enumerate(ALL):
        im = f()
        # paint is never even: a little grain, a little wash
        grain = Image.effect_noise(im.size, 38).filter(ImageFilter.GaussianBlur(5))
        dark = Image.merge("RGBA", [grain.point(lambda v: 0)] * 3 + [Image.eval(grain, lambda v: max(0, min(60, (150 - v))))])
        washed = Image.alpha_composite(im, dark)
        washed.putalpha(im.getchannel("A"))
        small = washed.resize((S, S), Image.LANCZOS)
        sheet.paste(small, (i % 8 * S, i // 8 * S))
    sheet.save(sys.argv[1])
