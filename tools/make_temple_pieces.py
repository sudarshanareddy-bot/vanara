"""Builds the temple pieces nobody offers as a free download: Hampi-style granite
halls, shrines, wells, steps and walls, and the gilded city of Lanka.

python3 -I tools/make_temple_pieces.py <out folder> [name ...]

Needs Blender's Python module (pip install bpy). Every piece is written as
<name>.glb with <name>.blocks.json beside it, as tools/prepare_props.py does:
solid blocks [x, z, half width, half depth, bottom, top] in model metres.
The stone itself is laid on in the game (SliceBuildings.SCANS, "wall"). The
corner colours carry red = shade in corners, green = gold leaf.
"""
import bpy  # must come first: it brings mathutils along
import json
import math
import random
import sys

from mathutils import Matrix, Vector, noise
from mathutils.bvhtree import BVHTree

PER = 2.6  # metres of stone in one picture of it


class Stone:
    """Faces of one piece, z up, y to the back."""

    def __init__(self, seed=1):
        self.v, self.f, self.gold, self.soft, self.blocks = [], [], [], [], []
        self.dark, self.glow = {}, set()  # faces of wood in the shade (how dark), and panes with a lamp behind them
        self.wash = {}  # house walls under lime (.5), red earth (.22) or its painted border (.32): their stone does not show
        self.paint = {}  # faces with a colour of their own (mud, lime, straw), instead of stone
        self.r = random.Random(seed)

    def add(self, vs, fs, gold=0.0, soft=False, at=None):
        n = len(self.v)
        self.v += [tuple(at @ Vector(p)) if at else tuple(p) for p in vs]
        self.f += [tuple(i + n for i in f) for f in fs]
        self.gold += [gold] * len(fs)
        self.soft += [soft] * len(fs)

    def solid(self, x, y, hx, hy, lo, hi):
        self.blocks.append([x, -y, hx, hy, lo, hi])

    def box(self, x, y, z, w, d, h, gold=0.0, rough=0.0, at=None, bevel=0.035):
        """A dressed block, standing on z, its edges taken off."""
        b = min(bevel, w * .2, d * .2, h * .2)
        rings = [(0, b), (b, 0), (h - b, 0), (h, b)]
        vs = []
        for up, cut in rings:
            for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                vs.append([x + sx * (w / 2 - cut), y + sy * (d / 2 - cut), z + up])
        if rough:
            for p in vs:
                for k in range(3):
                    p[k] += self.r.uniform(-rough, rough)
        fs = [(3, 2, 1, 0), (12, 13, 14, 15)]
        for k in range(3):
            for i in range(4):
                j = (i + 1) % 4
                fs.append((k * 4 + i, k * 4 + j, k * 4 + 4 + j, k * 4 + 4 + i))
        self.add(vs, fs, gold, False, at)

    def turned(self, x, y, rings, n, gold=0.0, soft=False, phase=0.0, sy=1.0, at=None):
        """Rings of (radius, height, corners or gold) going up: square, eight-sided or round."""
        vs, fs = [], []
        for r, z in rings:
            for i in range(n):
                a = phase + math.tau * i / n
                vs.append((x + r * math.cos(a), y + r * math.sin(a) * sy, z))
        for k in range(len(rings) - 1):
            for i in range(n):
                j = (i + 1) % n
                fs.append((k * n + i, k * n + j, k * n + n + j, k * n + n + i))
        fs.append(tuple(reversed(range(n))))
        fs.append(tuple(range((len(rings) - 1) * n, len(rings) * n)))
        self.add(vs, fs, gold, soft, at)

    def slabs(self, x, y, steps, gold=0.0, at=None):
        """Mouldings of a plan with straight sides: rings of (width, depth, height)."""
        vs, fs = [], []
        for w, d, z in steps:
            vs += [(x - w / 2, y - d / 2, z), (x + w / 2, y - d / 2, z), (x + w / 2, y + d / 2, z), (x - w / 2, y + d / 2, z)]
        for k in range(len(steps) - 1):
            for i in range(4):
                j = (i + 1) % 4
                fs.append((k * 4 + i, k * 4 + j, k * 4 + 4 + j, k * 4 + 4 + i))
        fs.append((3, 2, 1, 0))
        fs.append(tuple(range(len(steps) * 4 - 4, len(steps) * 4)))
        self.add(vs, fs, gold, False, at)


# ---------------------------------------------------------------- the parts they share
def plinth(s, x, y, w, d, h, gold=0.0):
    """Adhishthana: foot, slope, neck, rounded band, neck, top slab."""
    k = h / 1.0
    s.slabs(x, y, [(w + .5, d + .5, -1.5), (w + .5, d + .5, .16 * k), (w + .36, d + .36, .18 * k), (w + .3, d + .3, .34 * k), (w + .02, d + .02, .42 * k),
                   (w + .02, d + .02, .5 * k)])
    s.slabs(x, y, [(w + .02, d + .02, .5 * k), (w + .22, d + .22, .54 * k), (w + .3, d + .3, .61 * k), (w + .22, d + .22, .68 * k), (w + .02, d + .02, .72 * k)], gold)
    s.slabs(x, y, [(w + .02, d + .02, .72 * k), (w + .02, d + .02, .8 * k), (w + .28, d + .28, .84 * k), (w + .28, d + .28, h)])


def pillar(s, x, y, z, h, r=.3, gold=0.0, upto=1.0, lean=None):
    """Square blocks and eight-sided shafts by turns, as at Hampi, under a bracket."""
    at = lean or Matrix()
    q, p = math.sqrt(2) * r, math.pi / 4
    parts = [(0, .1, 1.18, 4), (.1, .3, 1.0, 4), (.3, .44, .86, 8), (.44, .56, 1.0, 4), (.56, .7, .84, 16), (.7, .8, 1.0, 4)]
    for a, b, k, n in parts:
        if a >= upto:
            break
        b = min(b, upto)
        rr = q * k if n == 4 else r * k * 1.08
        e = min(.03, (b - a) * h * .25)
        jag = 0.0 if b < upto or upto == 1.0 else .16
        ph = p if n == 4 else math.pi / n
        rings = [(rr - e, z + a * h), (rr, z + a * h + e), (rr, z + b * h - e), (rr - e, z + b * h)]
        n0 = len(s.v)
        s.turned(x, y, rings, n, 0.0, n == 16, ph, at=at)
        if jag:  # a broken top
            for i in range(len(s.v) - n, len(s.v)):
                v = s.v[i]
                s.v[i] = (v[0], v[1], v[2] - s.r.uniform(0, jag * 3) * r * 3)
        del n0
    if upto < 1.0:
        return
    for a, b in ((.3, .315), (.425, .44), (.56, .575), (.685, .7)):  # bands between the parts
        s.turned(x, y, [(r * 1.0, z + a * h), (r * 1.12, z + (a + b) / 2 * h), (r * 1.0, z + b * h)], 16, gold, False, at=at)
    c = z + .8 * h
    s.turned(x, y, [(r * .8, c), (r * 1.25, c + .04 * h), (r * 1.35, c + .07 * h), (r * .9, c + .09 * h)], 16, gold, True, at=at)
    s.slabs(x, y, [(r * 1.9, r * 1.9, c + .09 * h), (r * 2.5, r * 2.5, c + .11 * h), (r * 2.5, r * 2.5, c + .13 * h)], at=at)
    for w, d in ((r * 6.2, r * 1.5), (r * 1.5, r * 6.2)):  # brackets that curl under the beam
        s.slabs(x, y, [(min(w, r * 1.6), min(d, r * 1.6), c + .125 * h), (min(w, w * .62 + r), min(d, d * .62 + r), c + .15 * h), (w, d, c + .175 * h), (w, d, c + .2 * h)], at=at)


def eaves(s, x, y, w, d, z, out=.7, gold=0.0, windows=True):
    """Kapota: the curved stone eave, and little arched windows along it."""
    s.slabs(x, y, [(w - .1, d - .1, z), (w + out * 1.9, d + out * 1.9, z - out * .28), (w + out * 2, d + out * 2, z - out * .2), (w + out * 1.75, d + out * 1.75, z + out * .06),
                   (w + out * 1.1, d + out * 1.1, z + out * .3), (w + .1, d + .1, z + out * .42)])
    for along, across, turn in ((w, d, 0), (d, w, 1)) if windows else ():
        n = max(2, int(along / 1.5))
        for i in range(n):
            t = (i + .5) / n * along - along / 2
            for side in (-1, 1):
                o = side * (across / 2 + out * .78)
                px, py = (x + t, y + o) if not turn else (x + o, y + t)
                m = Matrix.Translation((px, py, z + out * .02)) @ Matrix.Rotation(math.pi / 2 * turn, 4, "Z") @ Matrix.Rotation(math.pi / 2, 4, "X")
                s.turned(0, 0, [(.2, -.12), (.2, .1), (.12, .13), (.12, .06)], 10, gold, False, math.pi / 10, at=m)


def kalasha(s, x, y, z, k=1.0, gold=1.0):
    """The pot that crowns a tower."""
    pr = [(.2, 0), (.34, .06), (.2, .14), (.14, .2), (.36, .34), (.44, .5), (.36, .66), (.14, .76), (.24, .84), (.12, .92), (.13, 1.02), (.06, 1.25), (.01, 1.5)]
    s.turned(x, y, [(r * k, z + h * k) for r, h in pr], 14, gold, True)


def kuta(s, x, y, z, r, h, gold=0.0, tip=1.0):
    """The small domed shrine that stands on the corner of a storey."""
    s.slabs(x, y, [(r * 1.7, r * 1.7, z), (r * 1.7, r * 1.7, z + h * .4), (r * 2.1, r * 2.1, z + h * .42), (r * 2.0, r * 2.0, z + h * .5), (r * 1.3, r * 1.3, z + h * .54)])
    s.turned(x, y, [(r * .8, z + h * .5), (r * .8, z + h * .56), (r * 1.12, z + h * .6), (r * 1.1, z + h * .72), (r * .8, z + h * .88), (r * .2, z + h)], 8, gold, False, math.pi / 8)
    if tip:
        kalasha(s, x, y, z + h * .97, r * .55, 1.0 if gold else 0.0)


def shala(s, x, y, z, w, r, h, turn, gold=0.0):
    """The barrel-roofed one between the corners."""
    m = Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.pi / 2 * turn, 4, "Z")
    s.slabs(0, 0, [(w, r * 1.6, 0), (w, r * 1.6, h * .42), (w * 1.1, r * 2.1, h * .44), (w * 1.1, r * 2.0, h * .52), (w * .95, r * 1.4, h * .55)], at=m)
    s.box(0, 0, h * .04, w * .34, r * 1.9, h * .32, 0, at=m)
    b = m @ Matrix.Translation((0, 0, h * .62)) @ Matrix.Rotation(math.pi / 2, 4, "Y")
    s.turned(0, 0, [(r * .95, -w * .5), (r * 1.08, -w * .46), (r * 1.0, -w * .42), (r * 1.0, w * .42), (r * 1.08, w * .46), (r * .95, w * .5)], 12, gold, False, math.pi / 12, at=b)


def storey(s, x, y, w, d, z, h, gold=0.0, little=True):
    """One storey of a tower: wall with flat pillars and niches, eave, small shrines."""
    s.slabs(x, y, [(w, d, z), (w, d, z + h * .62)])
    for along, across, turn in ((w, d, 0), (d, w, 1)):
        n = max(3, int(along / .95))
        for i in range(n):
            t = (i + .5) / n * along - along / 2
            for side in (-1, 1):
                px, py = (x + t, y + side * across / 2) if not turn else (x + side * across / 2, y + t)
                if n % 2 and i == n // 2:  # a niche in the middle
                    s.box(px, py, z + h * .06, .3 if turn else .62, .62 if turn else .3, h * .46, gold)
                else:
                    s.box(px, py, z, .2, .2, h * .6)
    eaves(s, x, y, w, d, z + h * .66, min(.42, h * .2), gold)
    if not little:
        return
    top, r = z + h * .72, min(w, d) * .085 + .1
    for sx in (-1, 1):
        for sy in (-1, 1):
            kuta(s, x + sx * (w / 2 - r * .6), y + sy * (d / 2 - r * .6), top, r, h * .5, gold)
    for sy in (-1, 1):
        shala(s, x, y + sy * (d / 2 - r * .5), top, w * .34, r * .8, h * .46, 0, gold)
        shala(s, x + sy * (w / 2 - r * .5), y, top, d * .34, r * .8, h * .46, 1, gold)


# ---------------------------------------------------------------- Kishkindha
def hall(s, ruined):
    """An open hall of granite pillars: whole, or half fallen in."""
    nx, ny, gap, h = 5, 4, 2.7, 3.5
    w, d = (nx - 1) * gap + 1.4, (ny - 1) * gap + 1.4
    plinth(s, 0, 0, w, d, .9)
    s.solid(0, 0, w / 2 + .15, d / 2 + .15, -2, .9)
    for i in range(3):  # steps in front
        s.box(0, -d / 2 - .35 - i * .42, -.6, 3.0, .5, .6 + .9 - (i + 1) * .24)
        s.solid(0, -d / 2 - .35 - i * .42, 1.5, .25, -2, .9 - (i + 1) * .24)
    gone = lambda i, j: ruined and i + j * .8 > 3.7
    for i in range(nx):
        for j in range(ny):
            x, y = (i - (nx - 1) / 2) * gap, (j - (ny - 1) / 2) * gap
            up = 1.0 if not gone(i, j) else s.r.choice([.2, .36, .52, .62])
            pillar(s, x, y, .9, h, .27, upto=up)
            s.solid(x, y, .33, .33, .9, .9 + h * up)
    top = .9 + h
    for i in range(nx - 1):
        for j in range(ny):
            if not (gone(i, j) or gone(i + 1, j)):
                s.box((i - (nx - 2) / 2) * gap, (j - (ny - 1) / 2) * gap, top, gap - .02, .5, .4, rough=.01)
    for i in range(nx - 1):
        for j in range(ny - 1):
            if gone(i, j) or gone(i + 1, j) or gone(i, j + 1) or gone(i + 1, j + 1):
                continue
            x, y = (i - (nx - 2) / 2) * gap, (j - (ny - 2) / 2) * gap
            for k in range(3):  # roof slabs
                s.box(x + (k - 1) * gap / 3, y, top + .4, gap / 3 - .02, gap + (.02 if ruined else 0), .3, rough=.015)
            s.solid(x, y, gap / 2, gap / 2, top, top + .7)
    if not ruined:
        eaves(s, 0, 0, w - 1.0, d - 1.0, top + .34, .85)
        s.slabs(0, 0, [(w - .6, d - .6, top + .66), (w - .6, d - .6, top + 1.0), (w - .4, d - .4, top + 1.04), (w - .4, d - .4, top + 1.2)])
        s.solid(0, 0, w / 2 + .3, d / 2 + .3, top + .1, top + 1.2)
        for sx in (-1, 0, 1):
            shala(s, sx * w * .3, -d / 2 + .7, top + 1.2, 2.0, .42, 1.2, 0)
    else:  # what fell
        for k in range(7):
            x, y = s.r.uniform(1.5, w / 2 + 2.4), s.r.uniform(.5, d / 2 + 2.0)
            z = .85 if x < w / 2 and y < d / 2 else -.15
            at = Matrix.Translation((x, y, z)) @ Matrix.Rotation(s.r.uniform(0, 3), 4, "Z") @ Matrix.Rotation(s.r.uniform(-.3, .3), 4, "X")
            s.box(0, 0, 0, s.r.uniform(1.2, 2.5), .55, .42, rough=.05, at=at)
        for x, y, a in ((4.2, 6.6, .4), (7.9, 1.6, 1.9)):
            m = Matrix.Translation((x, y, .22)) @ Matrix.Rotation(a, 4, "Z") @ Matrix.Rotation(math.pi / 2, 4, "Y")
            pillar(s, 0, 0, -1.3, 3.4, .27, upto=.78, lean=m)


def hill_shrine(s):
    """The stepped granite shrines of Hemakuta hill."""
    plinth(s, 0, .9, 4.4, 4.4, .9)
    s.solid(0, .9, 2.35, 2.35, -2, .9)
    s.box(0, 2.75, .9, 3.9, .5, 2.7)
    for sx in (-1, 1):
        s.box(sx * 1.7, .95, .9, .5, 3.4, 2.7)
        s.box(sx * 1.25, -.75, .9, .8, .5, 2.7)
        s.solid(sx * 1.7, .95, .28, 1.95, .9, 3.6)
        for y in (-.4, .6, 1.6, 2.6):
            s.box(sx * 1.97, y, .9, .14, .26, 2.6)
    s.solid(0, 2.75, 1.95, .28, .9, 3.6)
    s.solid(-1.25, -.75, .42, .27, .9, 3.6)
    s.solid(1.25, -.75, .42, .27, .9, 3.6)
    s.box(0, -.75, 3.1, 1.8, .56, .5)
    s.box(0, -1.03, 3.0, .5, .08, .4)
    for sx in (-1, 1):  # door frame
        s.box(sx * .8, -.98, .9, .16, .14, 2.2)
    eaves(s, 0, .95, 3.9, 4.0, 3.62, .55)
    z, w = 3.8, 4.0
    s.solid(0, .95, 2.4, 2.45, 3.5, 3.95)
    for k in range(7):  # the pyramid
        s.slabs(0, .95, [(w, w, z), (w + .12, w + .12, z + .1), (w + .12, w + .12, z + .2), (w - .22, w - .22, z + .27), (w - .22, w - .22, z + .4)])
        s.solid(0, .95, w / 2, w / 2, z, z + .4)
        z += .4
        w -= .46
    s.turned(0, .95, [(.5, z), (.5, z + .15), (.78, z + .28), (.74, z + .5), (.5, z + .78), (.12, z + .95)], 8, 0, False, math.pi / 8)
    kalasha(s, 0, .95, z + .92, .55, 0)
    s.solid(0, .95, .6, .6, z, z + .95)
    for sx in (-1, 1):  # porch
        pillar(s, sx * 1.35, -2.3, .5, 3.0, .22)
        s.solid(sx * 1.35, -2.3, .27, .27, .5, 3.5)
    s.box(0, -2.05, -.8, 3.6, 1.9, 1.3)
    s.solid(0, -2.05, 1.8, .95, -2, .5)
    s.box(0, -3.25, -.8, 2.0, .55, 1.05)
    s.solid(0, -3.25, 1.0, .28, -2, .25)
    s.box(0, -2.0, 3.5, 3.7, 2.1, .35)
    s.solid(0, -2.0, 1.85, 1.05, 3.5, 3.85)


def lamp_tower(s):
    """Deepastambha: brackets for lamps all the way up."""
    for k, w in enumerate((3.4, 2.7, 2.0)):
        s.box(0, 0, -1.0 if k == 0 else k * .4, w, w, 1.4 if k == 0 else .4)
        s.solid(0, 0, w / 2, w / 2, -2 if k == 0 else k * .4, (k + 1) * .4)
    s.slabs(0, 0, [(1.3, 1.3, 1.2), (1.3, 1.3, 1.9), (1.5, 1.5, 1.96), (1.5, 1.5, 2.1), (1.1, 1.1, 2.2)])
    s.turned(0, 0, [(.52, 2.1), (.36, 9.0)], 8, 0, False, math.pi / 8)
    for k in range(8):
        z = 2.75 + k * .78
        r = .5 - (z - 2.1) * .023
        s.turned(0, 0, [(r, z - .08), (r + .13, z), (r + .13, z + .07), (r, z + .14)], 16)
        for i in range(4):
            a = math.pi / 4 + math.pi / 2 * i
            l = r + .42
            m = Matrix.Rotation(a, 4, "Z")
            s.box(l / 2, 0, z, l, .15, .13, at=m)
            s.turned(l, 0, [(.08, z + .08), (.21, z + .17), (.23, z + .25), (.15, z + .22)], 10, 0, True, at=m)
    s.slabs(0, 0, [(.6, .6, 8.9), (1.1, 1.1, 9.1), (1.1, 1.1, 9.25), (.5, .5, 9.35)])
    kalasha(s, 0, 0, 9.3, .8, 0)
    s.solid(0, 0, .75, .75, 1.2, 2.1)
    s.solid(0, 0, .45, .45, 2.1, 9.2)


def lamp_shrine(s):
    """The great diya of a village: worn round steps, a carved foot, three rings of
    lamps on arms, and on its head a lotus that holds the flame."""
    for k, r in enumerate((2.1, 1.62, 1.18)):
        z = k * .22
        s.turned(0, 0, [(r - .3, -1.2 if k == 0 else z - .02), (r - .3, z + .205)], 24)
        n = (13, 11, 9)[k]
        for i in range(n):  # each ring laid of curved stones, worn and a little out of line
            a0, a1 = math.tau * (i + .025) / n, math.tau * (i + .975) / n
            out, up = r + s.r.uniform(-.03, .03), z + .22 + s.r.uniform(-.015, .012)
            vs, fs = [], []
            for q in range(5):
                a = a0 + (a1 - a0) * q / 4
                for rr, zz in ((out + .03, -1.2 if k == 0 else z - .02), (out + .03, up - .07), (out - .02, up), (r - .5, up), (r - .5, -1.2 if k == 0 else z - .02)):
                    vs.append((rr * math.cos(a), rr * math.sin(a), zz))
            for q in range(4):
                for e in range(5):
                    fs.append((q * 5 + e, q * 5 + 5 + e, q * 5 + 5 + (e + 1) % 5, q * 5 + (e + 1) % 5))
            fs += [(4, 3, 2, 1, 0), (20, 21, 22, 23, 24)]
            s.add(vs, fs)
        s.solid(0, 0, r * .78, r * .78, -2 if k == 0 else z, z + .22)
        s.solid(0, 0, r * .97, r * .4, -2 if k == 0 else z, z + .22)
        s.solid(0, 0, r * .4, r * .97, -2 if k == 0 else z, z + .22)
    for i in range(16):  # a lotus lies open round the foot
        m = Matrix.Rotation(math.tau * i / 16, 4, "Z") @ Matrix.Translation((.72, 0, .7)) @ Matrix.Rotation(1.15, 4, "Y")
        s.turned(0, 0, [(.02, -.2), (.13, -.06), (.15, .06), (.02, .24)], 8, sy=.9, at=m @ Matrix.Diagonal((.4, 1, 1, 1)))
    s.slabs(0, 0, [(.98, .98, .66), (.98, .98, .74), (.8, .8, .8), (.8, .8, 1.26), (.98, .98, 1.32), (.98, .98, 1.4), (.7, .7, 1.46)])
    for k in range(4):
        panel(s, Matrix.Translation((0, 0, 1.03)), .62, .42, k, .4)
    s.turned(0, 0, [(.29, 1.44), (.29, 1.56), (.25, 1.6), (.19, 3.05)], 8, phase=math.pi / 8)
    for k in range(3):
        z = 1.6 + k * .55
        r = .25 - (z - 1.6) * .04
        s.turned(0, 0, [(r, z - .1), (r + .1, z - .03), (r + .1, z + .03), (r, z + .1)], 16)
        arm = .70 - k * .05
        for i in range(4):
            m = Matrix.Rotation(math.pi / 4 + math.pi / 2 * i, 4, "Z")
            s.box(arm / 2, 0, z - .05, arm, .1, .1, at=m, bevel=.02)
            s.turned(arm, 0, [(.04, z), (.1, z + .05), (.125, z + .11), (.08, z + .09)], 10, .6, True, at=m)
    c = 3.05
    s.turned(0, 0, [(.19, c), (.3, c + .05), (.3, c + .1), (.2, c + .15), (.46, c + .36), (.52, c + .5), (.44, c + .5), (.3, c + .4)], 20)
    for i in range(12):  # petals under the bowl
        m = Matrix.Rotation(math.tau * i / 12, 4, "Z") @ Matrix.Translation((.4, 0, c + .28)) @ Matrix.Rotation(.75, 4, "Y")
        s.turned(0, 0, [(.02, -.2), (.1, -.07), (.12, .05), (.02, .22)], 8, sy=.9, at=m @ Matrix.Diagonal((.35, 1, 1, 1)))
    s.turned(0, 0, [(.53, c + .46), (.56, c + .49), (.53, c + .53)], 20, 1)
    s.solid(0, 0, .5, .5, .66, 1.44)
    s.solid(0, 0, .26, .26, 1.44, c + .2)
    s.solid(0, 0, .46, .46, c + .2, c + .5)


def well(s):
    """A round village well: carved curb, two posts and the beam for the rope."""
    n = 14
    for ring, (z, r) in enumerate(((-.8, 1.5), (.28, 1.46), (.62, 1.5))):
        h = 1.06 if ring == 0 else .33
        for i in range(n):
            a = math.tau * (i + .5 * (ring % 2)) / n
            m = Matrix.Rotation(a, 4, "Z")
            s.box(r, 0, z, .42, math.tau * r / n - .02, h, rough=.012, at=m)
    s.turned(0, 0, [(1.32, -.75), (1.32, -.7)], 14)  # the dark water
    for k in range(8):
        a = math.tau * k / 8 + .2
        s.box(2.3, 0, -.5, 1.25, 1.75, .62 + s.r.uniform(-.02, .02), rough=.02, at=Matrix.Rotation(a, 4, "Z"))
    s.solid(0, 0, 2.7, 2.7, -2, .1)
    for x, y, hx, hy in ((0, 1.45, 1.45, .3), (0, -1.45, 1.45, .3), (1.45, 0, .3, 1.15), (-1.45, 0, .3, 1.15)):
        s.solid(x, y, hx, hy, .1, .95)
    for sx in (-1, 1):
        pillar(s, sx * 2.0, 0, .05, 3.0, .19)
        s.solid(sx * 2.0, 0, .23, .23, .1, 3.05)
    s.box(0, 0, 3.05, 5.0, .4, .36)
    s.solid(0, 0, 2.5, .22, 3.05, 3.41)
    m = Matrix.Translation((0, 0, 2.72)) @ Matrix.Rotation(math.pi / 2, 4, "X")
    s.turned(0, 0, [(.3, -.1), (.3, -.06), (.22, -.03), (.22, .03), (.3, .06), (.3, .1)], 14, 0, True, at=m)
    s.box(0, 0, 2.7, .1, .34, .4)


def balance_gate(s):
    """The tall stone gate where a king is weighed: open to walk through."""
    for sx in (-1, 1):
        x = sx * 2.1
        plinth(s, x, 0, 1.3, 1.3, .8)
        s.solid(x, 0, .8, .8, -2, .8)
        pillar(s, x, 0, .8, 5.2, .38)
        s.solid(x, 0, .45, .45, .8, 6.0)
    s.box(0, 0, 6.0, 6.6, .95, .5)
    s.box(0, 0, 6.5, 6.0, .7, .25)
    eaves(s, 0, 0, 6.2, .7, 6.85, .45)
    s.solid(0, 0, 3.4, .6, 6.0, 7.0)
    for i, x in enumerate((-1.9, 0, 1.9)):
        (kuta if i != 1 else kuta)(s, x, 0, 7.0, .42 if i != 1 else .56, 1.3 if i != 1 else 1.8)
        s.solid(x, 0, .45, .45, 7.0, 8.0 if i != 1 else 8.5)
    for x in (-.9, 0, .9):  # the rings the scales hang from
        m = Matrix.Translation((x, 0, 5.86)) @ Matrix.Rotation(math.pi / 2, 4, "X")
        ring(s, m, .2, .055)


def ring(s, m, big, small, n=14, k=6, gold=0.0):
    vs, fs = [], []
    for i in range(n):
        for j in range(k):
            a, b = math.tau * i / n, math.tau * j / k
            r = big + small * math.cos(b)
            vs.append((r * math.cos(a), r * math.sin(a), small * math.sin(b)))
            fs.append((i * k + j, (i + 1) % n * k + j, (i + 1) % n * k + (j + 1) % k, i * k + (j + 1) % k))
    s.add(vs, fs, gold, True, m)


def ghat(s):
    """A broad flight of steps with side walls: for river banks and hillsides."""
    n, rise, tread, w = 9, .32, .62, 9.0
    for k in range(n):
        y, top = (k - (n - 1) / 2) * tread, (k + 1) * rise
        x = -w / 2
        while x < w / 2 - .3:
            l = min(s.r.uniform(1.3, 2.4), w / 2 - x)
            if w / 2 - x - l < .5:
                l = w / 2 - x
            s.box(x + l / 2, y + .02, -1.4, l - .015, tread + .06, top + 1.4 + s.r.uniform(-.025, .015), rough=.012)
            x += l
        s.solid(0, y, w / 2, tread / 2, -2, top)
    top = n * rise
    s.box(0, n * tread / 2 + .9, -1.4, w, 1.8, top + 1.4)
    s.solid(0, n * tread / 2 + .9, w / 2, .9, -2, top)
    for sx in (-1, 1):
        x = sx * (w / 2 + .4)
        for y, h, l in ((-1.9, 1.5, 2.0), (0, 2.45, 1.8), (2.6, 3.4, 3.4)):
            s.box(x, y, -1.4, .8, l, h + 1.4)
            s.box(x, y, h, 1.0, l + .1, .18)
            s.solid(x, y, .45, l / 2, -2, h + .18)
        kuta(s, x, -2.4, 1.68, .36, 1.2)


def court_wall(s, broken):
    """The outer wall of a great temple: long granite courses that fit without mortar."""
    w, n, ch = 10.0, 7, .62
    tops = []
    for k in range(n):
        x = -w / 2
        while x < w / 2 - .05:
            l = min(s.r.uniform(.9, 2.3), w / 2 - x)
            if w / 2 - x - l < .5:
                l = w / 2 - x
            mid = x + l / 2
            most = 7 if not broken else 1.0 + 5.4 * max(0, noise.noise(Vector((mid * .33 + 7.3, 2.2, 0))) * 1.3 + .52) * (1 - .35 * (mid / w + .5))
            if k < most:
                s.box(mid, 0, k * ch - (1.2 if k == 0 else 0), l - .018, 1.15 - k * .035, ch + (1.2 if k == 0 else 0) - .012, rough=.022, bevel=.05)
                tops.append((mid, l, (k + 1) * ch))
            elif s.r.random() < .3 and k < 5:
                m = Matrix.Translation((mid, s.r.choice([-1, 1]) * s.r.uniform(1.0, 2.2), -.12)) @ Matrix.Rotation(s.r.uniform(0, 3), 4, "Z") @ Matrix.Rotation(s.r.uniform(-.25, .25), 4, "Y")
                s.box(0, 0, 0, min(l, 1.6), .9, .56, rough=.05, at=m)
            x += l
    if not broken:
        z = n * ch
        s.slabs(0, 0, [(w, 1.0, z), (w, 1.5, z + .08), (w, 1.55, z + .2), (w, 1.1, z + .42)])
        for i in range(9):
            s.turned((i - 4) * 1.1, 0, [(.3, z + .4), (.42, z + .55), (.36, z + .8), (.05, z + 1.1)], 8, 0, False, math.pi / 8)
        s.solid(0, 0, w / 2, .62, -2, z + .42)
        return
    cells = 10
    for i in range(cells):
        a = (i + .5) / cells * w - w / 2
        hs = [t for m, l, t in tops if abs(m - a) <= l / 2 + .02]
        s.solid(a, 0, w / cells / 2, .57, -2, max(hs))


def rock(s, x, y, z, rx, ry, rz, seed, dent=None):
    """A great boulder; dent(p) may push a point about."""
    n, m = 40, 22
    vs, fs = [], []
    for j in range(m + 1):
        for i in range(n):
            a, b = math.tau * i / n, math.pi * j / m
            p = Vector((math.sin(b) * math.cos(a), math.sin(b) * math.sin(a), math.cos(b)))
            p = Vector([math.copysign(abs(c) ** .72, c) for c in p])
            k = 1 + .16 * noise.noise(p * 1.3 + Vector((seed, 0, 0))) + .07 * noise.noise(p * 3.7 + Vector((0, seed, 0))) + .025 * noise.noise(p * 9)
            q = Vector((x + p.x * rx * k, y + p.y * ry * k, z + p.z * rz * k))
            vs.append(dent(q) if dent else q)
    for j in range(m):
        for i in range(n):
            fs.append((j * n + i, (j + 1) * n + i, (j + 1) * n + (i + 1) % n, j * n + (i + 1) % n))
    s.add(vs, fs, 0, True)


def cave(s):
    """A cave shrine cut into the rock, deep enough to go in."""
    # the hill is built round the chamber: sides, back, and the great stone above
    rock(s, -6.3, .8, 2.2, 3.7, 5.0, 4.6, 1.0)
    rock(s, 6.4, 1.0, 2.4, 3.8, 5.0, 5.2, 5.0)
    rock(s, 0, 6.0, 2.4, 6.5, 2.9, 5.0, 9.0)
    rock(s, -.4, 1.9, 6.6, 7.4, 5.4, 2.5, 13.0, lambda p: Vector((p.x, p.y, max(p.z, 4.3 + .1 * noise.noise(p)))))
    rock(s, 4.6, -4.6, .3, 1.5, 1.2, 1.2, 21.0)
    s.box(0, .3, -1.4, 7.6, 7.2, 1.8)  # floor
    s.box(0, -3.6, -1.4, 6.6, .7, 1.6)
    s.box(0, .3, 4.0, 7.8, 7.0, .5)  # ceiling
    s.box(0, 3.7, .4, 7.4, .5, 3.8)
    for sx in (-1, 1):
        s.box(sx * 3.7, .3, .4, .5, 7.0, 3.8)
    for x in (-2.7, -.95, .95, 2.7):
        pillar(s, x, -2.7, .4, 3.6, .3 if abs(x) < 2 else .26)
        s.solid(x, -2.7, .34, .34, .4, 4.0)
    eaves(s, 0, -1.4, 6.6, 3.2, 4.25, .55)
    s.box(0, 3.3, .4, 2.0, .5, 2.9)  # inner door
    s.box(0, 3.08, .4, 1.3, .3, 2.4)
    s.box(0, 2.4, .4, 1.4, 1.2, .5)
    s.turned(0, 2.4, [(.34, .9), (.34, 1.4), (.26, 1.6), (.08, 1.7)], 14, 0, True)
    s.solid(0, .3, 3.8, 3.6, -2, .4)
    s.solid(0, -3.6, 3.3, .35, -2, .2)
    s.solid(0, 5.6, 6.0, 2.0, -2, 6.2)
    s.solid(-6.3, .8, 2.75, 3.8, -2, 6.0)
    s.solid(6.4, 1.0, 2.75, 3.9, -2, 6.6)
    s.solid(-.4, 1.9, 5.6, 4.2, 4.0, 8.3)
    s.solid(4.6, -4.6, 1.1, .9, -2, 1.2)


def tank(s):
    """A raised temple tank: steps up the outside, steps down to the water inside."""
    for k in range(5):  # outside going up
        o = 6.2 - k * .5
        top = (k + 1) * .32
        frame(s, o, .56, top)
    for k in range(4):  # inside going down
        o = 3.7 - k * .5
        frame(s, o, .56, 1.6 - (k + 1) * .34)
    s.box(0, 0, -1.0, 4.4, 4.4, 1.12)
    s.solid(0, 0, 2.2, 2.2, -2, .1)
    for sx in (-1, 1):
        for sy in (-1, 1):
            kuta(s, sx * 3.95, sy * 3.95, 1.6, .5, 1.7)
            s.solid(sx * 3.95, sy * 3.95, .5, .5, 1.6, 3.0)
    plinth(s, 0, 0, 1.2, 1.2, 1.0)  # the small shrine in the middle of the water
    for sx in (-1, 1):
        for sy in (-1, 1):
            pillar(s, sx * .5, sy * .5, 1.0, 1.7, .11)
    eaves(s, 0, 0, 1.2, 1.2, 2.75, .3)
    kuta(s, 0, 0, 2.85, .5, 1.3)
    s.solid(0, 0, .75, .75, .1, 3.6)


def frame(s, o, t, top):
    """Four long blocks round a square, outer half width o."""
    for sy in (-1, 1):
        for i in range(4):
            s.box((i - 1.5) * o / 2, sy * (o - t / 2), -1.0, o / 2 - .015, t, top + 1.0, rough=.012)
            s.box(sy * (o - t / 2), (i - 1.5) * (o - t) / 2, -1.0, t, (o - t) / 2 - .015, top + 1.0, rough=.012)
        s.solid(0, sy * (o - t / 2), o, t / 2, -2, top)
        s.solid(sy * (o - t / 2), 0, t / 2, o - t, -2, top)


# ---------------------------------------------------------------- Lanka: dark stone and gold
def merlons(s, x0, x1, y, z, turn=0):
    n = max(1, round((x1 - x0) / 1.25))
    for i in range(n):
        t = x0 + (i + .5) * (x1 - x0) / n
        x, yy = (t, y) if not turn else (y, t)
        m = Matrix.Translation((x, yy, z)) @ Matrix.Rotation(math.pi / 2 * turn, 4, "Z")
        pts = [(-.48, 0), (.48, 0), (.52, .62), (.34, 1.0), (.0, 1.4), (-.34, 1.0), (-.52, .62)]
        s.add([(a, -.2, b) for a, b in pts] + [(a, .2, b) for a, b in pts],
              [tuple(range(7)), tuple(reversed(range(7, 14)))] + [((i + 1) % 7, i, i + 7, (i + 1) % 7 + 7) for i in range(7)], 0, False, m)
        s.add([(a * .55, -.24, .25 + b * .55) for a, b in pts] + [(a * .55, .24, .25 + b * .55) for a, b in pts],
              [tuple(range(7)), tuple(reversed(range(7, 14)))] + [((i + 1) % 7, i, i + 7, (i + 1) % 7 + 7) for i in range(7)], 1, False, m)


def lanka_wall(s):
    """Ten metres of the city wall."""
    w, h = 10.0, 9.0
    for k in range(9):
        x = -w / 2
        while x < w / 2 - .05:
            l = min(s.r.uniform(1.2, 2.6), w / 2 - x)
            if w / 2 - x - l < .6:
                l = w / 2 - x
            s.box(x + l / 2, 0, k - (1.5 if k == 0 else 0), l - .02, 3.4 - k * .11, 1.0 + (1.5 if k == 0 else 0) - .015, rough=.015)
            x += l
    for z in (3.0, 7.0):
        s.slabs(0, 0, [(w, 3.42 - z * .11, z - .16), (w, 3.72 - z * .11, z), (w, 3.42 - z * .11, z + .16)], 1)
    for i in range(4):
        for sy in (-1, 1):  # sun faces of gold
            m = Matrix.Translation(((i - 1.5) * 2.5, sy * 1.42, 5.1)) @ Matrix.Rotation(math.pi / 2, 4, "X")
            s.turned(0, 0, [(.62, -.16), (.62, .16)], 12, 0, at=m)
            s.turned(0, 0, [(.44, -.24), (.5, 0), (.44, .24)], 12, 1, True, at=m)
    s.slabs(0, 0, [(w, 2.5, h), (w, 3.4, h + .25), (w, 3.4, h + .5)])
    merlons(s, -w / 2, w / 2, -1.45, h + .5)
    merlons(s, -w / 2, w / 2, 1.45, h + .5)
    s.solid(0, 0, w / 2, 1.6, -2, h + .5)
    s.solid(0, -1.45, w / 2, .2, h + .5, h + 1.3)
    s.solid(0, 1.45, w / 2, .2, h + .5, h + 1.3)


def lanka_gate(s):
    """A gate of Lanka: two drum towers and a gilded storeyed roof over the way in."""
    for sx in (-1, 1):
        x = sx * 6.0
        s.turned(x, 0, [(3.3, -1.5), (3.3, .6), (3.0, .9), (2.75, 9.6), (3.3, 10.3), (3.3, 11.0)], 20, 0, False, math.pi / 20)
        for z, r in ((3.2, 2.97), (6.6, 2.87)):
            s.turned(x, 0, [(r, z - .2), (r + .22, z), (r, z + .2)], 20, 1)
        for i in range(10):
            a = math.tau * (i + .5) / 10
            m = Matrix.Translation((x + 3.0 * math.cos(a), 3.0 * math.sin(a), 11.0)) @ Matrix.Rotation(a + math.pi / 2, 4, "Z")
            s.box(0, 0, 0, 1.1, .4, 1.0, at=m)
            s.turned(0, 0, [(.45, 1.0), (.3, 1.25), (.02, 1.5)], 8, 1, at=m)
        s.turned(x, 0, [(1.9, 11.0), (1.9, 12.6), (2.5, 12.7), (2.4, 13.0)], 12)
        s.turned(x, 0, [(2.0, 13.0), (2.2, 13.5), (2.0, 14.3), (1.3, 15.1), (.3, 15.6)], 16, 1, True)
        kalasha(s, x, 0, 15.5, 1.1)
        s.solid(x, 0, 2.75, 2.75, -2, 11.0)
        s.solid(x, 0, 1.8, 1.8, 11.0, 13.0)
        s.solid(x, 0, 1.4, 1.4, 13.0, 15.0)
        s.box(sx * 2.7, 0, -1.5, 1.6, 4.4, 8.5)
        s.solid(sx * 2.7, 0, .8, 2.2, -2, 7.0)
        for y in (-2.3, 2.3):
            pillar(s, sx * 2.25, y, 0, 6.2, .34, 1)
    s.box(0, 0, 6.2, 5.4, 5.0, .9)
    s.box(0, -2.55, 6.35, 5.0, .2, .6, 1)
    s.box(0, 2.55, 6.35, 5.0, .2, .6, 1)
    s.solid(0, 0, 3.4, 2.5, 6.2, 7.1)
    z, w, d = 7.1, 7.2, 4.6
    for h in (3.2, 2.7, 2.2):
        storey(s, 0, 0, w, d, z, h, 1)
        s.solid(0, 0, w / 2, d / 2, z, z + h * .74)
        z += h * .74
        w *= .74
        d *= .74
    shala(s, 0, 0, z, w * 1.0, d * .5, 3.0, 0, 1)
    s.solid(0, 0, w / 2, d * .45, z, z + 2.4)
    for x in (-1, 0, 1):
        kalasha(s, x * w * .32, 0, z + 2.75, .8)


def lanka_tower(s):
    """A palace of seven storeys, each roof edge leafed with gold."""
    plinth(s, 0, 0, 9.6, 9.6, 1.6, 1)
    s.solid(0, 0, 4.95, 4.95, -2, 1.6)
    for k in range(5):
        for turn in range(4):
            m = Matrix.Rotation(math.pi / 2 * turn, 4, "Z")
            s.box(0, -5.0 - k * .42, -1.0, 3.2, .5, 1.0 + 1.6 - (k + 1) * .28, at=m)
        for x, y, hx, hy in ((0, -1, 1.6, .25), (0, 1, 1.6, .25), (1, 0, .25, 1.6), (-1, 0, .25, 1.6)):
            q = 5.0 + k * .42
            s.solid(x * q, y * q, hx, hy, -2, 1.6 - (k + 1) * .28)
    z, w = 1.6, 8.0
    for k in range(7):
        h = 3.8 * .9 ** k
        storey(s, 0, 0, w, w, z, h, 1, k < 6)
        s.solid(0, 0, w / 2, w / 2, z, z + h * .74)
        if k == 0:
            for sx in (-1, 1):
                for sy in (-1, 1):
                    pillar(s, sx * 4.3, sy * 4.3, z, h * .66, .24, 1)
                    s.solid(sx * 4.3, sy * 4.3, .3, .3, z, z + h * .66)
        z += h * .74
        w *= .82
    s.turned(0, 0, [(w * .42, z), (w * .42, z + .5), (w * .66, z + .7), (w * .68, z + 1.2), (w * .5, z + 2.1), (w * .1, z + 2.8)], 16, 1, True)
    s.solid(0, 0, w * .4, w * .4, z, z + 2.4)
    kalasha(s, 0, 0, z + 2.7, 1.5)


def lanka_hall(s):
    """An open pillared hall with a gilded roof: groves, courts, drinking halls."""
    plinth(s, 0, 0, 10.4, 7.6, 1.0, 1)
    s.solid(0, 0, 5.35, 3.95, -2, 1.0)
    for k in range(3):
        s.box(0, -4.25 - k * .42, -1.0, 3.6, .5, 2.0 - (k + 1) * .26)
        s.solid(0, -4.25 - k * .42, 1.8, .25, -2, 1.0 - (k + 1) * .26)
    for i in range(5):
        for j in range(3):
            if j == 1 and 0 < i < 4:
                continue
            x, y = (i - 2) * 2.35, (j - 1) * 3.2
            pillar(s, x, y, 1.0, 3.8, .26, 1)
            s.solid(x, y, .32, .32, 1.0, 4.8)
    s.box(0, 0, 4.8, 10.2, 7.2, .4)
    eaves(s, 0, 0, 10.0, 7.0, 5.3, .8, 1)
    s.solid(0, 0, 5.6, 4.1, 4.8, 5.6)
    s.slabs(0, 0, [(9.4, 6.4, 5.5), (9.4, 6.4, 6.0), (9.7, 6.7, 6.05), (9.7, 6.7, 6.2)])
    s.solid(0, 0, 4.8, 3.3, 5.6, 6.2)
    for sx in (-1, 1):
        for sy in (-1, 1):
            kuta(s, sx * 4.1, sy * 2.6, 6.2, .55, 1.8, 1)
    storey(s, 0, 0, 4.6, 3.6, 6.2, 2.4, 1, False)
    s.solid(0, 0, 2.3, 1.8, 6.2, 7.95)
    s.turned(0, 0, [(1.5, 7.9), (1.5, 8.2), (2.1, 8.5), (2.1, 9.0), (1.6, 9.9), (.4, 10.6)], 16, 1, True, sy=.8)
    s.solid(0, 0, 1.2, 1.0, 7.95, 10.0)
    kalasha(s, 0, 0, 10.5, 1.0)


def pane(s, x, y, z, w, h, side, deep=.16, gold=1):
    """A window with a pointed head in a raised frame, a lamp behind its lattice.
    side: 0 looks to the front (-y), 1 to the right, 3 to the left. x, y: the middle of its sill on the wall."""
    m = Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.pi / 2 * side, 4, "Z")
    for sx in (-1, 1):
        s.box(sx * (w / 2 + .07), -deep / 2, -.02, .14, deep, h * .74, at=m)
    s.box(0, -deep / 2 - .05, -.14, w + .46, deep + .1, .13, gold, at=m)
    arch = [(w / 2 * math.cos(a), h * .72 + h * .28 * math.sin(a) ** .8) for a in [math.pi * k / 8 for k in range(9)]]
    for (x0, z0), (x1, z1) in zip(arch, arch[1:]):  # the frame over it
        s.add([(x0, 0, z0), (x1, 0, z1), (x1 * 1.28, 0, z1 + .15), (x0 * 1.28, 0, z0 + .15), (x0, -deep, z0), (x1, -deep, z1), (x1 * 1.28, -deep, z1 + .15), (x0 * 1.28, -deep, z0 + .15)],
              [(4, 5, 6, 7), (1, 0, 4, 5)[::-1], (2, 3, 7, 6)[::-1]], at=m)
    n = len(s.f)
    s.add([(-w / 2, -.03, 0), (w / 2, -.03, 0)] + [(p[0], -.03, p[1]) for p in arch], [tuple(range(len(arch) + 2))], at=m)
    s.glow.add(n)
    n = len(s.f)
    for i in range(1, 4):  # the lattice
        s.box(-w / 2 + w * i / 4, -.06, 0, .035, .05, h * (.94 if i == 2 else .86), at=m, bevel=.004)
    for i in range(1, 5):
        s.box(0, -.06, h * .17 * i, w, .05, .035, at=m, bevel=.004)
    for i in range(n, len(s.f)):
        s.dark[i] = .4


def rail(s, x0, x1, y, z, turn=0, h=.75, gold=1):
    """Turned balusters under a hand rail, along x (or y with turn)."""
    m = Matrix.Rotation(math.pi / 2 * turn, 4, "Z")
    n = max(2, round((x1 - x0) / .3))
    for i in range(n + 1):
        x = x0 + (x1 - x0) * i / n
        s.turned(x, y, [(.045, z), (.045, z + h * .16), (.085, z + h * .36), (.04, z + h * .62), (.055, z + h * .9)], 6, 0, False, at=m)
    s.box((x0 + x1) / 2, y, z + h * .88, x1 - x0 + .16, .16, .11, gold, at=m)


TRIM = .5  # carved timber in Kishkindha and Ayodhya, gold leaf in Lanka (slice/temple.gdshader, "leaf")


def limed(s, x, y, w, d, z, h, dado=.8):
    """A wall under limewash, its foot and a line under the ceiling in red earth, a border of rice paste over the foot."""
    rings = [(z, .22), (z + dado * .5, .22), (z + dado - .15, .32), (z + dado, .5), (z + h * .5, .5), (z + h * .74, .5), (z + h - .34, .22), (z + h - .22, .5), (z + h, 0)]
    for (z0, k), (z1, _) in zip(rings, rings[1:]):
        n = len(s.f)
        nx, ny = max(2, round(w / 1.3)), max(2, round(d / 1.3))  # short faces, so that the shade under an eave stays there
        ring = [(x - w / 2 + w * i / nx, y - d / 2) for i in range(nx)] + [(x + w / 2, y - d / 2 + d * i / ny) for i in range(ny)]
        ring += [(x + w / 2 - w * i / nx, y + d / 2) for i in range(nx)] + [(x - w / 2, y + d / 2 - d * i / ny) for i in range(ny)]
        m = len(ring)
        s.add([(*q, z0) for q in ring] + [(*q, z1) for q in ring], [(i, (i + 1) % m, m + (i + 1) % m, m + i) for i in range(m)])
        for i in range(n, len(s.f)):
            s.wash[i] = k
    s.add([(x - w / 2, y - d / 2, z + h), (x + w / 2, y - d / 2, z + h), (x + w / 2, y + d / 2, z + h), (x - w / 2, y + d / 2, z + h)], [(0, 1, 2, 3)])


def bracket(s, x, y, z, out, tall, turn, wide=.13):
    """A curled bracket of timber that carries an eave: z is its top, turn the side as in pane()."""
    m = Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.pi / 2 * turn, 4, "Z")
    side = [(0, 0), (-out, 0), (-out, -tall * .13), (-out * .8, -tall * .3), (-out * .55, -tall * .34), (-out * .42, -tall * .55), (-out * .36, -tall * .78), (-out * .2, -tall), (0, -tall)]
    n = len(side)
    vs = [(sx * wide / 2, u, v) for sx in (-1, 1) for u, v in side]
    fs = [tuple(range(n)), tuple(reversed(range(n, n * 2)))] + [(i + n, (i + 1) % n + n, (i + 1) % n, i) for i in range(n - 1)]
    s.add(vs, fs, TRIM, at=m)


def ribbed_dome(s, x, y, z, r, h):
    """A gilded dome with twelve ribs on a lotus collar."""
    n = 48
    prof = [(.80, .0), (.98, .08), (1.0, .2), (.95, .4), (.80, .62), (.55, .82), (.24, .96), (.1, 1.0)]
    vs = []
    for k, (q, up) in enumerate(prof):
        for i in range(n):
            a = math.tau * i / n
            rib = 1 - .075 * (1 - abs(math.sin(a * 6)) ** .6) * (1 if 0 < k < 7 else 0)
            vs.append((x + r * q * rib * math.cos(a), y + r * q * rib * math.sin(a), z + h * up))
    fs = [(k * n + i, k * n + (i + 1) % n, k * n + n + (i + 1) % n, k * n + n + i) for k in range(len(prof) - 1) for i in range(n)]
    s.add(vs, fs + [tuple(range(n * 7, n * 8))], 1, True)
    for i in range(12):
        m = Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.tau * i / 12, 4, "Z") @ Matrix.Translation((r * .9, 0, -.02)) @ Matrix.Rotation(-.5, 4, "Y")
        s.turned(0, 0, [(.02, -.12 * r), (.22 * r, 0), (.02, .16 * r)], 6, TRIM, sy=1, at=m @ Matrix.Diagonal((.3, 1, 1, 1)))


def town_house(s, kind):
    """A house of Ayodhya: a porch on the street, a balcony over it, a terrace on the roof."""
    w, d = [(6.4, 5.0), (5.2, 5.0), (7.6, 4.8)][kind]
    plinth(s, 0, 0, w, d + 1.2, .5, 0)
    s.box(0, -d / 2 - 1.05, -1, 2.0, .6, 1.24)
    s.solid(0, 0, w / 2 + .15, d / 2 + .75, -2, .5)
    back = .45  # the wall stands behind the porch
    low, deep = 3.1, d - .9
    limed(s, 0, back, w - .3, deep, .5, low)
    s.solid(0, back, w / 2 - .15, deep / 2, .5, .5 + low)
    face = back - deep / 2
    n = [4, 4, 6][kind]
    for i in range(n):
        x = (i / (n - 1) - .5) * (w - .7)
        pillar(s, x, -d / 2 - .2, .5, low - .05, .15, TRIM)
        s.solid(x, -d / 2 - .2, .2, .2, .5, .5 + low)
    # the door, two leaves of dark wood with gold on them
    s.box(0, face - .06, .5, 1.75, .14, 2.45)
    a = len(s.f)
    s.box(-.36, face - .13, .5, .7, .06, 2.1, TRIM)
    s.box(.36, face - .13, .5, .7, .06, 2.1, TRIM)
    for i in range(a, len(s.f)):
        s.dark[i] = .62
    for x in (-w * .3, 0, w * .3):  # and windows to the garden
        pane(s, x, back + deep / 2, 1.3, .8, 1.35, 2, gold=TRIM)
    for sx in (-1, 1):
        for k in range(3):
            s.box(sx * .36, face - .18, .8 + k * .6, .5, .05, .07, TRIM)
        pane(s, sx * w * .31, face, 1.3, .8, 1.35, 0, gold=TRIM)
    panel(s, Matrix.Translation((0, face, 3.2)), 1.9, .36, 0, .0, False)  # a lotus over the door
    panel(s, Matrix.Translation((0, face, 3.2)), .5, .34, 0, .02)
    for side, sx in ((1, 1), (3, -1)):
        for y in (-deep * .25, deep * .25):
            pane(s, sx * (w / 2 - .15), back + y, 1.3, .8, 1.35, side, gold=TRIM)
    # the balcony and the storey behind it
    z = .5 + low
    s.box(0, -.1, z - .06, w + .5, d + 1.0, .24, bevel=.05)
    eaves(s, 0, -.1, w + .2, d + .7, z - .02, .3, 0, windows=False)
    for i in range(n):  # brackets from the pillars to the edge of the balcony
        bracket(s, (i / (n - 1) - .5) * (w - .7), -d / 2 - .32, z - .06, .34, .55, 0)
    s.solid(0, -.1, w / 2 + .3, d / 2 + .5, z - .06, z + 1.0)
    z += .18
    rail(s, -w / 2 - .05, w / 2 + .05, -d / 2 - .42, z, gold=TRIM)
    for sx in (-1, 1):
        rail(s, face - .42 - (d / 2 + .42 + face) + .42, face - .2, -sx * (w / 2 + .05), z, 1, gold=TRIM)
    tall = 2.75
    limed(s, 0, back, w - .7, deep - .1, z, tall, .5)
    s.solid(0, back, w / 2 - .35, deep / 2 - .05, z, z + tall)
    panes = [3, 3, 5][kind]
    for i in range(panes):
        x = (i - (panes - 1) / 2) * (w - 1.2) / panes
        pane(s, x, face + .05, z + (.05 if i == panes // 2 else .6), .85, 2.1 if i == panes // 2 else 1.4, 0, gold=TRIM)
        if i:
            q = x - (w - 1.2) / panes / 2
            s.box(q, face - .02, z, .16, .16, tall * .8)
            bracket(s, q, face - .08, z + tall - .04, .46, .62, 0)
    for side, sx in ((1, 1), (3, -1)):
        for y in (-deep * .25, deep * .25):
            pane(s, sx * (w / 2 - .35), back + y, z + .6, .85, 1.4, side, gold=TRIM)
        for y in (-deep * .46, 0, deep * .46):
            bracket(s, sx * (w / 2 - .33), back + y, z + tall - .04, .46, .62, side)
        bracket(s, sx * (w / 2 - .45), face + .06, z + tall - .04, .46, .62, 0)
    for x in (-w * .28, 0, w * .28):
        pane(s, x, back + deep / 2 - .05, z + .6, .85, 1.4, 2, gold=TRIM)
    z += tall
    eaves(s, 0, back, w - .7, deep - .1, z, .55, 0, windows=False)
    z += .2
    k = len(s.f)
    s.slabs(0, back, [(w - .9, deep - .3, z - .3), (w - .9, deep - .3, z + .1)])
    s.wash[k + 5] = .75  # the terrace, laid with square tiles
    s.solid(0, back, w / 2 - .3, deep / 2, z - .2, z + .1)
    z += .1
    if kind == 1:  # one more storey, and a dome
        limed(s, 0, back, w - 2.0, deep - 1.2, z, 2.0, .4)
        s.solid(0, back, w / 2 - 1.0, deep / 2 - .6, z, z + 2.0)
        for x in (-.75, .75):
            pane(s, x, back - deep / 2 + .6, z + .45, .7, 1.2, 0, gold=TRIM)
            pane(s, x, back + deep / 2 - .6, z + .45, .7, 1.2, 2, gold=TRIM)
        for side, sx in ((1, 1), (3, -1)):
            pane(s, sx * (w / 2 - 1.0), back, z + .45, .7, 1.2, side, gold=TRIM)
        eaves(s, 0, back, w - 2.0, deep - 1.2, z + 2.0, .4, 0, windows=False)
        s.turned(0, back, [(1.0, z + 2.1), (1.0, z + 2.34), (1.1, z + 2.38), (1.1, z + 2.46)], 16)
        ribbed_dome(s, 0, back, z + 2.44, 1.22, 1.15)
        kalasha(s, 0, back, z + 3.5, .6)
    else:  # a terrace with an open pavilion on it
        for x0, x1, y, t in ((-w / 2 + .5, w / 2 - .5, back - deep / 2 + .2, 0), (-w / 2 + .5, w / 2 - .5, back + deep / 2 - .2, 0),
                             (back - deep / 2 + .2, back + deep / 2 - .2, -w / 2 + .5, 1), (back - deep / 2 + .2, back + deep / 2 - .2, w / 2 - .5, 1)):
            rail(s, x0, x1, y, z, t, .6, TRIM)
        x = (w / 2 - 1.5) * (1 if kind == 0 else 0)
        for sx in (-1, 1):
            for sy in (-1, 1):
                pillar(s, x + sx * .7, back + .3 + sy * .7, z, 1.7, .1, TRIM)
        eaves(s, x, back + .3, 1.6, 1.6, z + 1.72, .3, 0, windows=False)
        s.turned(x, back + .3, [(.8, z + 1.8), (.8, z + 1.92), (.88, z + 1.95), (.88, z + 2.0)], 16)
        ribbed_dome(s, x, back + .3, z + 1.98, .96, .86)
        kalasha(s, x, back + .3, z + 2.75, .45)
        s.solid(x, back + .3, .9, .9, z + 1.7, z + 2.4)


def panel(s, m, w, h, turn, out, flower=True):
    """A carved field on one side of a block: raised frame, and a lotus in it."""
    a = m @ Matrix.Rotation(math.pi / 2 * turn, 4, "Z") @ Matrix.Translation((0, -out, 0)) @ Matrix.Rotation(math.pi / 2, 4, "X")
    e = min(w, h) * .11
    for x, y, bw, bh in ((0, -h / 2 + e / 2, w, e), (0, h / 2 - e / 2, w, e), (-w / 2 + e / 2, 0, e, h - e * 2), (w / 2 - e / 2, 0, e, h - e * 2)):
        s.box(x, y, -.03, bw, bh, .07, at=a, bevel=.012)
    if not flower:
        return
    r = min(w, h) * .27
    s.turned(0, 0, [(r, -.02), (r, .018), (r * .8, .035)], 16, at=a)
    for i in range(8):
        p = a @ Matrix.Rotation(math.tau * i / 8, 4, "Z") @ Matrix.Translation((r * .62, 0, .03))
        s.turned(0, 0, [(r * .3, -.02), (r * .26, .025), (r * .1, .045)], 6, sy=.62, at=p)
    s.turned(0, 0, [(r * .3, .02), (r * .26, .06), (r * .08, .08)], 8, at=a)


def lone_pillar(s):
    """A pillar left standing where a hall once was: carved blocks, eight-sided shaft,
    and brackets that still carry the end of a beam."""
    s.box(0, 0, -1.6, 1.5, 1.5, 1.78, rough=.012)
    s.slabs(0, 0, [(1.2, 1.2, .16), (1.2, 1.2, .3), (1.32, 1.32, .35), (1.32, 1.32, .45), (1.02, 1.02, .55)])
    h, z, r = 4.0, .5, .34
    pillar(s, 0, 0, z, h, r)
    for a, b in ((.1, .3), (.44, .56), (.7, .8)):
        for k in range(4):
            panel(s, Matrix.Translation((0, 0, z + (a + b) / 2 * h)), r * 1.62, (b - a) * h * .8, k, r + .0)
    top = z + h * 1.0
    s.box(.12, 0, top, 2.0, .52, .42, rough=.02, bevel=.05)
    s.solid(0, 0, .75, .75, -2, .2)
    s.solid(0, 0, .6, .6, .2, .55)
    s.solid(0, 0, .4, .4, .55, 3.85)
    s.solid(.1, 0, 1.02, .55, 3.85, top + .42)


def lion_pillar(s):
    """Stambha: a high carved foot, a fluted shaft and a lotus under a stone pot."""
    s.box(0, 0, -1.6, 1.7, 1.7, 1.75, rough=.01)
    s.slabs(0, 0, [(1.4, 1.4, .1), (1.4, 1.4, .26), (1.2, 1.2, .32), (1.2, 1.2, 1.2), (1.42, 1.42, 1.28), (1.42, 1.42, 1.4), (1.0, 1.0, 1.5)])
    for k in range(4):
        panel(s, Matrix.Translation((0, 0, .76)), 1.0, .74, k, .6)
    z, r = 1.45, .36
    s.turned(0, 0, [(r * 1.15, z), (r * 1.15, z + .1), (r, z + .16), (r * .8, z + 2.7)], 16, phase=math.pi / 16)
    for i in range(16):  # flutes stand proud of the shaft
        m = Matrix.Rotation(math.tau * i / 16, 4, "Z") @ Matrix.Translation((r * .9, 0, z + .3)) @ Matrix.Rotation(-.029, 4, "Y")
        s.box(0, 0, 0, .07, .065, 2.25, at=m, bevel=.015)
    for q in (.2, 1.45, 2.6):
        k = r * (1.0 - .2 * q / 2.7)
        s.turned(0, 0, [(k, z + q - .07), (k + .09, z + q - .02), (k + .09, z + q + .03), (k, z + q + .08)], 16)
    c = z + 2.72
    s.turned(0, 0, [(.27, c), (.36, c + .08), (.62, c + .3), (.66, c + .38), (.5, c + .42)], 16)
    for i in range(12):  # petals of the lotus
        m = Matrix.Rotation(math.tau * i / 12, 4, "Z") @ Matrix.Translation((.5, 0, c + .2)) @ Matrix.Rotation(.75, 4, "Y")
        s.turned(0, 0, [(.02, -.24), (.13, -.08), (.15, .06), (.02, .24)], 8, sy=.9, at=m @ Matrix.Diagonal((.35, 1, 1, 1)))
    s.slabs(0, 0, [(.9, .9, c + .4), (1.12, 1.12, c + .5), (1.12, 1.12, c + .62), (.8, .8, c + .68)])
    kalasha(s, 0, 0, c + .64, .62, 0)
    s.solid(0, 0, .85, .85, -2, .15)
    s.solid(0, 0, .7, .7, .15, 1.42)
    s.solid(0, 0, .38, .38, 1.42, c + .1)
    s.solid(0, 0, .58, .58, c + .1, c + .66)


def temple_wall(s):
    """What still stands of a temple's outer wall: pilasters, niches with small roofs,
    the curved eave, and above it the first courses of a tower, broken off."""
    w, d = 8.0, 1.5
    plinth(s, 0, 0, w, d, 1.3)
    s.solid(0, 0, w / 2 + .14, d / 2 + .14, -2, 1.3)
    z, h = 1.3, 3.5
    s.box(0, 0, z - .1, w, d - .3, h + .1, bevel=.02)
    s.solid(0, 0, w / 2, d / 2, 1.3, z + h)
    for side in (-1, 1):
        for i in range(9):
            x = (i / 8 - .5) * (w - .4)
            if i in (2, 6):  # niche: dark field, frame, little roof
                s.box(x, side * (d / 2 - .13), z + .35, 1.0, .1, 2.0)
                for q in (-.5, .5):
                    s.box(x + q, side * (d / 2 - .06), z + .2, .17, .24, 2.1)
                s.box(x, side * (d / 2 - .04), z + .1, 1.4, .34, .16)
                s.box(x, side * (d / 2 - .04), z + 2.3, 1.45, .36, .16)
                shala(s, x, side * (d / 2 - .1), z + 2.46, 1.0, .19, .62, 0)
                m = Matrix.Translation((x, side * (d / 2 - .08), z + 1.3)) @ Matrix.Rotation(math.pi / 2 * side, 4, "X")
                s.turned(0, 0, [(.32, -.02), (.32, .06), (.24, .1)], 16, at=m)
                for k in range(8):
                    p = m @ Matrix.Rotation(math.tau * k / 8, 4, "Z") @ Matrix.Translation((.2, 0, .09))
                    s.turned(0, 0, [(.1, -.02), (.08, .05), (.03, .08)], 6, sy=.6, at=p)
            else:
                s.box(x, side * (d / 2 - .1), z, .34, .24, .3)
                s.box(x, side * (d / 2 - .12), z + .3, .25, .2, 2.4)
                s.slabs(x, side * (d / 2 - .12), [(.25, .2, z + 2.68), (.42, .32, z + 2.82), (.42, .32, z + 2.95), (.62, .3, z + 3.1), (.62, .3, z + 3.3)])
    eaves(s, 0, 0, w - .3, d - .2, z + h - .05, .42)
    s.solid(0, 0, w / 2 + .3, d / 2 + .3, z + h - .1, z + h + .15)
    y0 = z + h + .12
    tops = {}
    for k in range(4):
        x = -w / 2 + .1
        while x < w / 2 - .3:
            l = min(s.r.uniform(.7, 1.5), w / 2 - .1 - x)
            mid = x + l / 2
            if k < 4.4 - abs(mid + 1.2) * .95 + s.r.uniform(-.5, .5):
                s.box(mid, 0, y0 + k * .5, l - .02, d - .25 - k * .1, .49, rough=.03, bevel=.05)
                for c in range(16):
                    if x - .05 <= -w / 2 + (c + .5) * w / 16 <= x + l + .05:
                        tops[c] = y0 + (k + 1) * .5
            x += l
    for c, top in tops.items():
        s.solid(-w / 2 + (c + .5) * w / 16, 0, w / 32, .55, y0, top)
    for x, y, turn in ((3.4, -1.5, .5), (2.3, -1.9, 1.9), (-3.7, 1.6, .9)):
        s.box(0, 0, -.1, .9, .7, .5, rough=.04, at=Matrix.Translation((x, y, -.1)) @ Matrix.Rotation(turn, 4, "Z") @ Matrix.Rotation(.2, 4, "Y"))


def tower_shrine(s, upto=4):
    """A small shrine of the southern kind: one room, and a tower of storeys on it."""
    plinth(s, 0, .3, 3.7, 3.7, .9)
    s.solid(0, .3, 2.0, 2.0, -2, .9)
    for i in range(3):
        s.box(0, -1.85 - i * .34, -.6, 1.5, .4, .6 + .68 - i * .24)
        s.solid(0, -1.85 - i * .34, .75, .2, -2, .68 - i * .24)
    if upto < 2:  # while it is being built: foot, walls, roof, tower
        return
    z = .9
    s.box(0, 1.85, z, 3.2, .4, 2.3)
    s.solid(0, 1.85, 1.6, .22, z, z + 2.3)
    for sx in (-1, 1):
        s.box(sx * 1.4, .3, z, .4, 3.1, 2.3)
        s.solid(sx * 1.4, .3, .22, 1.55, z, z + 2.3)
        s.box(sx * 1.05, -1.1, z, 1.1, .4, 2.3)
        s.solid(sx * 1.05, -1.1, .55, .22, z, z + 2.3)
        s.box(sx * .58, -1.32, z, .14, .12, 1.95)
        for y in (-.9, -.1, .7, 1.5):
            s.box(sx * 1.62, y, z, .1, .2, 2.2)
        s.box(sx * 1.63, .3, z + .4, .1, .55, 1.1)
        for x in (.8, 1.4):
            s.box(sx * x, -1.32, z, .18, .1, 2.2)
    s.box(0, -1.1, z + 1.95, 1.1, .44, .36)
    s.box(0, -1.35, z + 1.9, 1.3, .1, .16)
    for x in (-1.2, 0, 1.2):
        s.box(x, 2.07, z, .2, .1, 2.2)
    s.turned(0, .5, [(.34, z), (.34, z + .16), (.24, z + .2), (.24, z + .5), (.2, z + .62), (.05, z + .68)], 16)
    if upto < 3:
        return
    eaves(s, 0, .3, 3.2, 3.2, z + 2.34, .42)
    s.solid(0, .3, 1.95, 1.95, z + 2.2, z + 2.55)
    if upto < 4:
        s.box(0, .3, z + 2.42, 3.1, 3.1, .12)
        return
    top, w = z + 2.5, 2.75
    for k in range(3):
        hh = 1.0 - k * .1
        storey(s, 0, .3, w, w, top, hh * 1.25, 0.0, k < 2)
        s.solid(0, .3, w / 2, w / 2, top, top + hh * .9)
        top += hh * .9
        w -= .68
    s.turned(0, .3, [(.52, top), (.52, top + .12), (.78, top + .24), (.76, top + .48), (.55, top + .74), (.16, top + .92)], 8, 0, False, math.pi / 8)
    kalasha(s, 0, .3, top + .88, .5, 0)
    s.solid(0, .3, .6, .6, top, top + .9)


def carved_base(s):
    """The foot of a hall that is gone: mouldings, a frieze of lotuses, and stumps."""
    w, d = 9.6, 1.6
    plinth(s, 0, 0, w, d, 1.1)
    s.box(0, 0, 1.0, w - .1, d - .1, .75, bevel=.02)
    for side in (0, 2):
        for i in range(11):
            m = Matrix.Translation(((i - 5) * .86, 0, 1.44))
            panel(s, m, .78, .56, side, d / 2 - .04)
    s.slabs(0, 0, [(w - .1, d - .1, 1.74), (w + .16, d + .16, 1.8), (w + .22, d + .22, 1.94), (w, d, 2.0)])
    s.solid(0, 0, w / 2 + .1, d / 2 + .1, -2, 2.0)
    for x, up in ((-3.9, .4), (-1.3, .22), (1.3, .12), (3.9, .3)):
        pillar(s, x, 0, 2.0, 3.2, .27, upto=up)
        s.solid(x, 0, .3, .3, 2.0, 2.0 + 3.2 * up)


def stone_elephant(s):
    """An elephant cut from one block, saddle cloth and all, on a low moulded base.
    The body is our own animal's, standing still (slice/assets/wildlife/elephant.glb)."""
    import os
    here = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=here + "/slice/assets/wildlife/elephant.glb")
    for o in bpy.data.objects:
        if o.type == "ARMATURE":
            o.data.pose_position = "REST"
    vs, fs = [], []
    deps = bpy.context.evaluated_depsgraph_get()
    for o in bpy.data.objects:
        if o.type != "MESH" or len(o.data.polygons) < 100:
            continue
        me = o.evaluated_get(deps).to_mesh()
        n = len(vs)
        vs += [Matrix.Rotation(-math.pi / 2, 4, "Z") @ o.matrix_world @ v.co for v in me.vertices]
        fs += [tuple(n + i for i in p.vertices) for p in me.polygons]
    lo = [min(v[k] for v in vs) for k in range(3)]
    hi = [max(v[k] for v in vs) for k in range(3)]
    k = 2.5 / (hi[2] - lo[2])
    mid = ((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2)
    w, d = (hi[0] - lo[0]) * k, (hi[1] - lo[1]) * k
    print("elephant", w, d, len(fs))
    s.add([((v.x - mid[0]) * k, (v.y - mid[1]) * k, (v.z - lo[2]) * k + .55) for v in vs], fs, soft=True)
    plinth(s, 0, 0, w + .1, d + .1, .58)
    s.solid(0, 0, w / 2 + .2, d / 2 + .2, -2, .58)
    s.solid(0, 0, w * .36, d * .42, .58, 2.6)


def stone_lion(s):
    """The guardian lion again, in Kishkindha's granite, on a lotus base. The
    figure is the scan of lion_guard; its own photograph is left out."""
    import os
    here = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=here + "/slice/assets/build/lion_guard.glb")
    o = next(o for o in bpy.data.objects if o.type == "MESH")
    bpy.context.view_layer.objects.active = o
    m = o.modifiers.new("weld", "WELD")
    m.merge_threshold = .001
    m = o.modifiers.new("less", "DECIMATE")
    m.ratio = .6
    me = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
    k = 1.9 / 2.9
    s.add([((v.x + .12) * k, (v.y + .15) * k, (v.z - .5) * k + .95) for v in (o.matrix_world @ v.co for v in me.vertices)],
          [tuple(p.vertices) for p in me.polygons], soft=True)
    s.box(0, 0, -1.6, 1.5, 1.7, 1.76, bevel=.05)
    s.slabs(0, 0, [(1.3, 1.5, .1), (1.3, 1.5, .28), (1.1, 1.3, .34), (1.1, 1.3, .72), (1.34, 1.54, .8), (1.34, 1.54, .93), (1.2, 1.4, .97)])
    for t_ in range(4):
        panel(s, Matrix.Translation((0, 0, .53)), .95 if t_ % 2 == 0 else 1.1, .34, t_, .65 if t_ % 2 == 0 else .55)
    s.solid(0, 0, .75, .85, -2, .16)
    s.solid(0, 0, .65, .75, .16, .95)
    s.solid(0, .1, .42, .6, .95, 2.2)
    s.solid(0, -.25, .3, .35, 2.2, 2.85)


def bay_wall(s, w, d, z, h, y=0.0, gap=0.0):
    """Walls of a great tower: pilasters with brackets in pairs, and between them niches
    with a lotus under a small roof. gap: the way through in the middle of the long sides."""

    def bar(x, y, z, bw, bd, bh, m):
        s.slabs(x, y, [(bw, bd, z), (bw, bd, z + bh)], at=m)
    for along, across, turn in ((w, d, 0), (d, w, 1)):
        n = max(3, int(along / 1.5)) | 1
        for side in (-1, 1):
            m = Matrix.Translation((0, y, 0)) @ Matrix.Rotation(math.pi / 2 * turn + (math.pi if side > 0 else 0), 4, "Z") @ Matrix.Translation((0, -across / 2, 0))
            for i in range(n):
                t = (i + .5) / n * along - along / 2
                b = along / n
                if gap and not turn and abs(t) < gap + .3:
                    continue
                for q in (-.4, .4):
                    bar(t + q * b, -.06, z, .3, .26, .24, m)
                    bar(t + q * b, -.05, z + .24, .2, .2, h * .74, m)
                    s.slabs(t + q * b, -.05, [(.2, .2, z + h * .8), (.42, .34, z + h * .87), (.6, .3, z + h * .93), (.6, .3, z + h)], at=m)
                if i % 2 == (n // 2) % 2 and h > 1.6:
                    e = min(.62, b * .3)
                    bar(t, -.06, z + .1, e * 2.1, .4, .16, m)
                    for q in (-1, 1):
                        bar(t + q * e * .8, -.08, z + .24, .15, .26, h * .52, m)
                    bar(t, -.06, z + .24 + h * .52, e * 2.2, .42, .14, m)
                    shala_at = m @ Matrix.Translation((t, -.04, z + .38 + h * .52))
                    s.slabs(0, 0, [(e * 1.9, .4, 0), (e * 1.7, .36, h * .07), (e * .9, .3, h * .15), (e * .2, .2, h * .18)], at=shala_at)
                    r = min(e * .55, h * .15)
                    o = m @ Matrix.Translation((t, -.02, z + .24 + h * .27)) @ Matrix.Rotation(math.pi / 2, 4, "X")
                    s.turned(0, 0, [(r, 0), (r, .07), (r * .7, .11)], 12, at=o)
                    for k in range(6):
                        a = o @ Matrix.Rotation(math.tau * k / 6, 4, "Z") @ Matrix.Translation((r * .62, 0, .1))
                        s.turned(0, 0, [(r * .36, 0), (r * .16, .07)], 5, sy=.7, at=a)


def garland(s, w, d, z, h, y=0.0, lost=0.0):
    """Hara: the row of small shrines round the foot of the next storey, square ones on
    the corners, barrel-roofed ones between. lost: how many of them time has taken."""
    r = min(.62, .1 + min(w, d) * .075)
    for sx in (-1, 1):
        for sy in (-1, 1):
            if s.r.random() >= lost:
                kuta(s, sx * (w / 2 - r), y + sy * (d / 2 - r), z, r, h, 0, 0)
    for along, across, turn in ((w, d, 0), (d, w, 1)):
        room = along - r * 4.4
        n = max(1, int(room / (r * 3.6))) | 1
        for i in range(n):
            t = (i + .5) / n * room - room / 2
            for side in (-1, 1):
                if s.r.random() < lost:
                    continue
                o = side * (across / 2 - r * .8)
                px, py = (t, y + o) if not turn else (o, y + t)
                if i % 2 == (n // 2) % 2:
                    shala(s, px, py, z, room / n * (.86 if i == n // 2 else .72), r * .8, h * (1.02 if i == n // 2 else .9), turn)
                else:
                    kuta(s, px, py, z, r * .66, h * .8, 0, 0)


def rising(s, w, d, z, tiers, y=0.0, lost=0.0):
    """Storeys on storeys, each smaller. tiers: (height, width and depth of the next)."""
    for k, (h, nw, nd) in enumerate(tiers):
        s.slabs(0, y, [(w, d, z - .3), (w, d, z + h)])
        bay_wall(s, w, d, z, h * .62, y)
        eaves(s, 0, y, w, d, z + h * .66, min(.4, h * .2))
        s.slabs(0, y, [(w + .25, d + .25, z + h * .72), (w + .25, d + .25, z + h * .8)])
        s.solid(0, y, w / 2 + .1, d / 2 + .1, z, z + h * .8)
        if k < len(tiers) - 1:
            garland(s, w + .1, d + .1, z + h * .8, h * .52, y, lost)
        z += h * .8
        w, d = nw, nd
    return z, w, d


def great_vault(s, w, d, z, h, y=0.0):
    """The long barrel roof that ends a gate tower, a horned arch at each end, a row of pots."""
    s.slabs(0, y, [(w, d, z - .2), (w, d, z + h * .24)])
    bay_wall(s, w, d, z, h * .22, y)
    s.slabs(0, y, [(w + .1, d + .1, z + h * .24), (w + .7, d + .7, z + h * .26), (w + .6, d + .6, z + h * .32), (w, d, z + h * .36)])
    m = Matrix.Translation((0, y, z + h * .36)) @ Matrix.Rotation(math.pi / 2, 4, "Z") @ Matrix.Rotation(math.pi / 2, 4, "X")
    prof = [(-1.0, 0), (-1.12, .22), (-1.08, .46), (-.84, .72), (-.48, .9), (0, 1.0), (.48, .9), (.84, .72), (1.08, .46), (1.12, .22), (1.0, 0)]
    a, up = d * .5, h * .5

    def loft(x0, x1, k):
        vs = [(p * a * k, q * up * k, x) for x in (x0, x1) for p, q in prof]
        n = len(prof)
        fs = [(i, i + 1, n + i + 1, n + i) for i in range(n - 1)] + [tuple(reversed(range(n))), tuple(range(n, n * 2))]
        s.add(vs, fs, 0, False, m)
    loft(-w * .47, w * .47, 1.0)
    for i in range(7):  # ribs over the roof
        x = (i / 6 - .5) * w * .8
        loft(x - .07, x + .07, 1.04)
    for side in (-1, 1):  # the arch at the end, and the lion face over it
        x = side * w * .48
        loft(x - .12, x + .12, 1.14)
        e = Matrix.Translation((side * (w * .48 + .1), y, z + h * .36 + up * .42)) @ Matrix.Rotation(math.pi / 2 * side, 4, "Y")
        s.turned(0, 0, [(a * .62, 0), (a * .62, .1), (a * .46, .12), (a * .46, .05)], 18, at=e)
        s.turned(0, 0, [(a * .3, 0), (a * .26, .14), (a * .1, .2)], 12, at=e)
    s.solid(0, y, w / 2, d / 2 + .1, z, z + h * .36 + up * .6)
    for i in range(5):
        kalasha(s, (i / 4 - .5) * w * .72, y, z + h * .36 + up * .99, .62)


def gate_tower(s):
    """Gopuram: the way into a temple town, under five storeys and a barrel roof."""
    y, w, d = .54, 7.7, 4.2
    s.solid(0, y, 5.0, 4.2, -2, -.1)  # the ground that is levelled for it
    for sx in (-1, 1):  # two piers with the way between them
        x = sx * 2.5
        plinth(s, x, y, 2.5, d, .95)
        s.box(x, y, .9, 2.7, d, 3.1, bevel=.02)
        s.solid(x, y, 1.4, d / 2 + .05, -2, 3.25)
        for q in (-1, 1):  # door posts, and a river goddess's place beside them
            pillar(s, sx * 1.18, y + q * (d / 2 + .02), .1, 3.2, .16)
    bay_wall(s, w, d, .95, 2.9, y, gap=1.3)
    s.box(0, y, 3.25, 2.9, d + .1, .75, bevel=.03)
    for q in (-1, 1):
        s.box(0, y + q * (d / 2 + .1), 3.3, 2.7, .16, .3)
        o = Matrix.Translation((0, y + q * (d / 2 + .1), 3.78)) @ Matrix.Rotation(math.pi / 2 * -q, 4, "X")
        s.turned(0, 0, [(.24, -.02), (.24, .1), (.14, .16)], 12, at=o)
    eaves(s, 0, y, w, d, 4.0, .5)
    s.slabs(0, y, [(w + .3, d + .3, 4.1), (w + .3, d + .3, 4.35)])
    s.solid(0, y, w / 2 + .15, d / 2 + .15, 3.2, 4.35)
    garland(s, w + .2, d + .2, 4.35, 1.05, y)
    z, w, d = rising(s, 6.5, 3.3, 4.35, [(2.2, 5.6, 2.75), (2.0, 4.8, 2.3), (1.8, 4.1, 1.95), (1.6, 3.6, 1.7)], y)
    great_vault(s, w, d, z, 2.9, y)


def old_temple(s):
    """A great temple tower that the forest has had for a thousand years: whole at the foot,
    gaps in its rows of small shrines, and its crown fallen."""
    plinth(s, 0, 0, 13.2, 12.2, 1.5)
    s.slabs(0, 0, [(13.0, 12.0, 1.2), (13.0, 12.0, 4.0)])
    bay_wall(s, 13.0, 12.0, 1.5, 2.3)
    eaves(s, 0, 0, 13.0, 12.0, 3.95, .5)
    s.slabs(0, 0, [(13.3, 12.3, 4.05), (13.3, 12.3, 4.3)])
    s.solid(0, 0, 6.7, 6.2, -2, 4.3)
    garland(s, 13.1, 12.1, 4.3, 1.5, 0, .2)
    for turn in range(4):  # a door that is only carved, and three steps before it
        m = Matrix.Rotation(math.pi / 2 * turn, 4, "Z")
        o = 6.0 if turn % 2 == 0 else 6.5
        s.box(0, -o - .1, 1.45, 2.6, .5, .2, at=m)
        for q in (-1, 1):
            s.box(q * 1.05, -o - .12, 1.6, .34, .5, 2.0, at=m)
        s.box(0, -o - .14, 3.5, 2.7, .56, .3, at=m)
        s.box(0, -o - .02, 1.6, 1.5, .16, 1.9, at=m)
    z, w, d = rising(s, 11.2, 10.3, 4.3, [(3.4, 9.6, 8.8), (3.1, 8.1, 7.4), (2.8, 6.9, 6.2), (2.5, 6.0, 5.4)], 0, .28)
    top = {}
    for k in range(4):  # what is left of the crown
        q = 0
        for i in range(6):
            for j in range(5):
                x, y = (i - 2.5) * w / 6.2, (j - 2) * d / 5.2
                if (i + j * .6) * .55 + s.r.uniform(-.4, .7) > k * 1.15:
                    s.box(x, y, z + k * .55 - .05, w / 6.3, d / 5.3, .58, rough=.05, bevel=.06)
                    top[(i, j)] = z + (k + 1) * .55
                    q += 1
        if not q:
            break
    for (i, j), t in top.items():
        s.solid((i - 2.5) * w / 6.2, (j - 2) * d / 5.2, w / 12.4, d / 10.4, z, t)


def slim_tower(s):
    """Vimana: the tower over a god's room, square and steep, an eight-sided dome on top."""
    plinth(s, 0, 0, 6.6, 6.4, 1.2)
    s.slabs(0, 0, [(6.1, 5.9, .9), (6.1, 5.9, 4.2)])
    bay_wall(s, 6.1, 5.9, 1.2, 2.7)
    for turn in range(4):
        m = Matrix.Rotation(math.pi / 2 * turn, 4, "Z")
        o = 2.95 if turn % 2 == 0 else 3.05
        for q in (-1, 1):
            s.box(q * .62, -o - .2, 1.2, .24, .5, 2.2, at=m)
        s.box(0, -o - .2, 3.35, 1.7, .56, .24, at=m)
        s.slabs(0, -o - .16, [(1.6, .5, 3.59), (1.3, .44, 3.75), (.4, .36, 4.0)], at=m)
        lotus = m @ Matrix.Translation((0, -o - .02, 2.3)) @ Matrix.Rotation(math.pi / 2, 4, "X")
        s.turned(0, 0, [(.4, -.02), (.4, .1), (.28, .15)], 16, at=lotus)
    eaves(s, 0, 0, 6.1, 5.9, 4.1, .5)
    s.slabs(0, 0, [(6.4, 6.2, 4.2), (6.4, 6.2, 4.45)])
    s.solid(0, 0, 3.3, 3.2, -2, 4.45)
    garland(s, 6.3, 6.1, 4.45, 1.25)
    z, w, d = rising(s, 5.2, 5.0, 4.45, [(2.5, 4.6, 4.4), (2.3, 4.0, 3.85), (2.1, 3.45, 3.35), (1.9, 2.9, 2.85), (1.7, 2.4, 2.4)])
    s.turned(0, 0, [(.95, z - .1), (.95, z + .55), (1.6, z + .75), (1.68, z + 1.05), (1.5, z + 1.6), (1.0, z + 2.15), (.3, z + 2.45)], 8, 0, False, math.pi / 8)
    for k in range(4):  # an arch on each side of the dome
        m = Matrix.Rotation(math.pi / 2 * k, 4, "Z") @ Matrix.Translation((0, -1.35, z + 1.15)) @ Matrix.Rotation(math.pi / 2, 4, "X")
        s.turned(0, 0, [(.52, -.2), (.52, .22), (.36, .28), (.36, .16)], 12, at=m)
    s.solid(0, 0, 1.15, 1.15, z, z + 1.9)
    kalasha(s, 0, 0, z + 2.38, 1.0)


def dripstone(s, big):
    """What water has built in the dark: spires standing in a group, or one column from floor to roof."""
    def spire(x, y, h, r, top=0.0):
        n, rings = 11, []
        for k in range(9):
            t = k / 8
            q = r * ((1 - t) ** .75 * .92 + .08) if not top else r * (.42 + 1.15 * abs(t - .55) ** 1.5 * 2)
            rings.append((q * (1 + .1 * math.sin(k * 2.3 + x * 5)), t * h - .5))
        i0 = len(s.v)
        s.turned(x, y, rings, n, 0, True, s.r.uniform(0, 1))
        for i in range(i0, len(s.v)):  # folds, as the water ran down
            v = s.v[i]
            a = math.atan2(v[1] - y, v[0] - x)
            f = 1 + .13 * math.sin(a * 5 + x * 3 + v[2] * .5) + s.r.uniform(-.05, .05)
            s.v[i] = (x + (v[0] - x) * f, y + (v[1] - y) * f, v[2] + s.r.uniform(-.04, .04))
        s.solid(x, y, r * .62, r * .62, -2, (h - .5) * (.55 if not top else 1))
    if big:
        spire(0, 0, 9.5, 1.35, 1)
        for a, h in ((.6, 2.4), (2.3, 1.5), (3.9, 3.0), (5.2, 1.2)):
            spire(1.5 * math.cos(a), 1.5 * math.sin(a), h, .5)
    else:
        for x, y, h, r in ((0, 0, 3.6, .72), (1.05, .35, 2.2, .5), (-.9, .55, 2.7, .55), (.35, -1.0, 1.4, .42), (-.75, -.75, 1.0, .36), (1.5, -.6, .9, .32), (-1.6, -.1, 1.2, .34)):
            spire(x, y, h, r)


PIECES = {
    "dripstone": (lambda s: dripstone(s, False), 4), "cave_column": (lambda s: dripstone(s, True), 9),
    "gate_tower": (gate_tower, 1), "old_temple": (old_temple, 6), "slim_tower": (slim_tower, 1),
    "lion_seated": (stone_lion, 1), "elephant_stone": (stone_elephant, 1),
    "pillar": (lone_pillar, 2), "pillar_carved": (lion_pillar, 1), "wall": (temple_wall, 5), "shrine_carved": (tower_shrine, 1), "shrine_1": (lambda s: tower_shrine(s, 1), 1), "shrine_2": (lambda s: tower_shrine(s, 2), 1), "shrine_3": (lambda s: tower_shrine(s, 3), 1), "carved_base": (carved_base, 4),
    "mandapa": (lambda s: hall(s, False), 3), "mandapa_ruin": (lambda s: hall(s, True), 8), "hill_shrine": (hill_shrine, 1),
    "lamp_tower": (lamp_tower, 1), "lamp_shrine": (lamp_shrine, 1), "well": (well, 2), "balance_gate": (balance_gate, 1), "steps": (ghat, 4), "tank": (tank, 5),
    "court_wall": (lambda s: court_wall(s, False), 6), "court_wall_broken": (lambda s: court_wall(s, True), 7), "cave": (cave, 1),
    "lanka_wall": (lanka_wall, 9), "lanka_gate": (lanka_gate, 1), "lanka_tower": (lanka_tower, 1), "lanka_hall": (lanka_hall, 1),
    "house_a": (lambda s: town_house(s, 0), 1), "house_b": (lambda s: town_house(s, 1), 2), "house_c": (lambda s: town_house(s, 2), 3),
}


def village_hut(s, high=0.0):
    """A hut of the forest villages: walls of mud washed with lime, a band of red earth round
    their foot with painted teeth on it, posts that carry the eaves, straw in three layers."""
    LIME, RED, MUD, WOOD, ROPE = (.60, .53, .42), (.34, .075, .03), (.27, .13, .065), (.10, .05, .026), (.30, .19, .08)

    def paint(c, vary=.05):
        for i in range(paint.done, len(s.f)):
            k = 1 + s.r.uniform(-vary, vary)
            s.paint[i] = tuple(q * k for q in c)
        paint.done = len(s.f)
    paint.done = 0
    N, R, top = 14, 2.3, 2.15 + high
    turn = math.pi / N  # a wall looks to the front, not a corner
    s.turned(0, 0, [(2.95, -1), (2.95, .16), (2.82, .24)], N, phase=turn)
    paint(MUD)
    s.turned(0, 0, [(R + .03, .24), (R + .03, .78)], N, phase=turn)
    paint(RED)
    s.turned(0, 0, [(R, .76), (R - .03, top)], N, phase=turn)
    paint(LIME)
    flat = R * math.cos(math.pi / N)

    def on_wall(i, x, z, out=.035):  # a point on the i-th face of the wall
        a = turn + math.tau * (i + .5) / N
        return ((flat + out) * math.cos(a) - x * math.sin(a), (flat + out) * math.sin(a) + x * math.cos(a), z)
    door = min(range(N), key=lambda i: math.sin(turn + math.tau * (i + .5) / N))
    for i in range(N):
        if i == door:
            continue
        for k in range(4):  # red teeth over the band, and a line of dots over them
            x = (k - 1.5) * .245
            s.add([on_wall(i, x - .10, .80), on_wall(i, x + .10, .80), on_wall(i, x, 1.0)], [(0, 1, 2)])
            s.add([on_wall(i, x + .1225 + dx, 1.12 + dz) for dx, dz in ((-.03, 0), (0, -.03), (.03, 0), (0, .03))], [(0, 1, 2, 3)])
        paint(RED)
    for i in (door + 4, door - 4, door + 8):  # small windows with a cross of wood
        s.add([on_wall(i % N, x, z, .04) for x, z in ((-.27, 1.28), (.27, 1.28), (.27, 1.8), (-.27, 1.8))], [(0, 1, 2, 3)])
        paint((.018, .012, .010))
        for x0, z0, x1, z1 in ((-.31, 1.23, .31, 1.29), (-.31, 1.79, .31, 1.85), (-.32, 1.23, -.26, 1.85), (.26, 1.23, .32, 1.85), (-.03, 1.25, .03, 1.82)):
            q = [on_wall(i % N, x, z, o) for o in (.0, .09) for x, z in ((x0, z0), (x1, z0), (x1, z1), (x0, z1))]
            s.add(q, [(4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
        paint(WOOD)
    s.box(0, -flat - .02, .24, .92, .10, 1.72)  # the door, half open into the dark
    paint((.016, .011, .009))
    s.box(-.27, -flat - .10, .26, .40, .06, 1.62)
    for sx in (-1, 1):
        s.box(sx * .53, -flat - .06, .20, .14, .2, 1.86)
    s.box(0, -flat - .06, 1.94, 1.3, .22, .15)
    paint(WOOD, .15)
    s.box(0, -flat - .62, -1, 1.5, .7, 1.14)
    paint(MUD)
    for k in range(8):  # posts under the eaves
        a = math.tau * (k + .5) / 8 - math.pi / 2
        x, y = 2.72 * math.cos(a), 2.72 * math.sin(a)
        s.turned(x, y, [(.085, .1), (.07, 1.0), (.08, 2.0 + high)], 6)
    paint(WOOD, .2)
    for k in range(20):  # rafters that look out under the straw
        a = math.tau * k / 20 + .1
        m = Matrix.Rotation(a, 4, "Z") @ Matrix.Translation((2.55, 0, 2.12 + high)) @ Matrix.Rotation(math.radians(38), 4, "Y")
        s.box(0, 0, 0, 1.5, .09, .09, at=m, bevel=.01)
    paint(WOOD, .2)

    def straw(r0, z0, r1, z1, n, long):
        """One layer: narrow bundles side by side, each a little longer or shorter than the next."""
        for i in range(n):
            a, b = math.tau * i / n, math.tau * (i + 1) / n
            c = (a + b) / 2
            out, down = s.r.uniform(-.05, .09), s.r.uniform(0, long)
            hill = s.r.uniform(.03, .08)
            slope = (z1 - z0) / (r0 - r1)
            lo = lambda t, r, up: (r * math.cos(t), r * math.sin(t), z0 + (r0 - r) * slope + up)
            foot = r0 + out + down
            vs = [lo(a, r1, 0), lo(c, r1, hill * .5), lo(b, r1, 0),
                  lo(a - .008, r0 * .98, 0), lo(c, r0, hill), lo(b + .008, r0 * .98, 0),
                  lo(a + .01, foot - .06, -.05), lo(c, foot, hill * .4), lo(b - .01, foot - .04, -.05)]
            under = lo(c, foot - .22, -.20)
            s.add(vs + [under], [(3, 4, 1, 0), (4, 5, 2, 1), (6, 7, 4, 3), (7, 8, 5, 4), (9, 7, 6), (9, 8, 7), (9, 6, 3), (9, 5, 8)])
            tone = s.r.choice([(.30, .195, .070), (.235, .150, .054), (.37, .245, .092), (.185, .112, .040), (.275, .175, .062), (.33, .21, .072)])
            for q in range(paint.done, len(s.f)):
                s.paint[q] = tone
            paint.done = len(s.f)
    # dark within, so that nobody looks through between the bundles
    s.turned(0, 0, [(3.0, 1.98 + high), (2.2, 2.62 + high), (1.1, 3.75 + high), (.1, 4.9 + high)], 16)
    paint((.12, .075, .03))
    straw(3.12, 2.05 + high, 1.85, 3.14 + high, 78, .24)
    straw(2.18, 3.0 + high, 1.05, 4.05 + high, 58, .20)
    straw(1.32, 3.95 + high, .12, 5.2 + high, 36, .17)
    s.turned(0, 0, [(.30, 4.92 + high), (.36, 5.02 + high), (.28, 5.12 + high)], 8)
    paint(ROPE)
    s.turned(0, 0, [(.24, 5.08 + high), (.17, 5.3 + high), (.30, 5.62 + high), (.05, 5.5 + high)], 9)
    paint((.40, .27, .10), .2)
    for b in ([0, 0, 2.85, 2.85, -2, 2.2], [0, 0, 2.3, 2.3, 2.2, 3.2], [0, 0, 1.5, 1.5, 3.2, 4.3], [0, 0, .7, .7, 4.3, 5.3]):
        s.blocks.append(b)


def demon_temple(s):
    """The great temple of Lanka, where Indrajit makes his offerings: a broad foot with stairs,
    four towers on its corners, a steep black tower between them, a trident over all."""
    plinth(s, 0, 0, 18.6, 18.6, 1.3, 1)
    s.slabs(0, 0, [(17.8, 17.8, 1.0), (17.8, 17.8, 2.3)])
    bay_wall(s, 17.8, 17.8, 1.3, 1.0)
    s.slabs(0, 0, [(18.3, 18.3, 2.3), (18.5, 18.5, 2.4), (18.5, 18.5, 2.57)], 0)
    s.solid(0, 0, 9.37, 9.31, -2, 2.57)
    for turn in range(4):  # stairs, with a fire bowl on each cheek
        m = Matrix.Rotation(math.pi / 2 * turn, 4, "Z")
        for k in range(7):
            s.box(0, -9.35 - k * .36, -1.0, 3.4, .42, 1.0 + 2.57 - (k + 1) * .33, at=m)
        for q in (-1, 1):
            s.box(q * 2.05, -10.2, -1.0, .7, 2.2, 3.0, at=m)
            s.turned(q * 2.05, -10.6, [(.2, 1.95), (.16, 2.3), (.5, 2.6), (.56, 2.8), (.4, 2.75)], 10, 1, at=m)
        s.box(0, -9.1, 2.3, 3.8, .5, .34, 1, at=m)
    for k in range(6):
        q, up = 9.35 + k * .36 + .02, 2.57 - (k + 1) * .33
        for x, y, hx, hy in ((0, -q, 1.7, .2), (0, q, 1.7, .2), (q, 0, .2, 1.7), (-q, 0, .2, 1.7)):
            s.solid(x, y, hx, hy, -2, up)
    for sx in (-1, 1):
        for sy in (-1, 1):  # towers on the corners
            x, y = sx * 7.6, sy * 7.6
            s.slabs(x, y, [(2.5, 2.5, 2.5), (2.5, 2.5, 4.3)])
            eaves(s, x, y, 2.5, 2.5, 4.3, .35, 1)
            s.slabs(x, y, [(2.0, 2.0, 4.3), (2.0, 2.0, 5.5)])
            eaves(s, x, y, 2.0, 2.0, 5.5, .3, 1)
            kuta(s, x, y, 5.6, .78, 2.0, 1)
            s.solid(x, y, 1.2, 1.2, 2.57, 5.6)
    w = 12.3
    s.slabs(0, 0, [(w, w, 2.4), (w, w, 5.0)])
    bay_wall(s, w, w, 2.57, 2.1)
    eaves(s, 0, 0, w, w, 4.85, .6, 1)
    s.slabs(0, 0, [(w + .2, w + .2, 4.95), (w + .2, w + .2, 5.15)])
    s.solid(0, 0, 6.23, 6.23, 2.57, 5.15)
    for turn in range(4):  # a door of darkness on every side, under a horned arch
        m = Matrix.Rotation(math.pi / 2 * turn, 4, "Z")
        a = len(s.f)
        s.box(0, -w / 2 - .12, 2.57, 1.7, .2, 2.0, at=m)
        for i in range(a, len(s.f)):
            s.dark[i] = .12
        for q in (-1, 1):
            pillar(s, *(m @ Vector((q * 1.2, -w / 2 - .5, 0)))[:2], 2.57, 2.1, .2, 1)
        s.box(0, -w / 2 - .4, 4.6, 3.2, .9, .28, 1, at=m)
        for q in (-1, 1):
            for k in range(4):
                h = m @ Matrix.Translation((q * (.55 + k * .24), -w / 2 - .5, 4.88 + k * .3 + k * k * .05)) @ Matrix.Rotation(q * (.75 - k * .22), 4, "Y")
                s.box(0, 0, 0, .34 - k * .07, .24 - k * .04, .5, 1, at=h)
    for sx in (-1, 1):
        for sy in (-1, 1):
            kuta(s, sx * 5.4, sy * 5.4, 5.15, .7, 2.1, 1)
    z = 5.15
    for low, high, size in ((5.15, 7.72, 10.2), (7.72, 10.3, 9.1), (10.3, 12.87, 7.8), (12.87, 15.45, 6.4), (15.45, 18.02, 4.9)):
        h = high - low
        s.slabs(0, 0, [(size, size, low - .2), (size - .3, size - .3, high)])
        if low < 12:
            bay_wall(s, size - .1, size - .1, low, h * .66)
        eaves(s, 0, 0, size - .1, size - .1, low + h * .74, .45, 1)
        s.slabs(0, 0, [(size + .1, size + .1, low + h * .82), (size + .1, size + .1, high)])
        for sx in (-1, 1):
            for sy in (-1, 1):
                kuta(s, sx * (size / 2 - .45), sy * (size / 2 - .45), high, .5, 1.5, 1)
        s.solid(0, 0, size / 2, size / 2, low, high)
    s.turned(0, 0, [(1.5, 17.9), (1.5, 18.6), (2.2, 18.9), (2.3, 19.4), (2.0, 20.2), (1.2, 21.0), (.3, 21.4)], 8, 1, False, math.pi / 8)
    s.solid(0, 0, 1.95, 1.95, 18.02, 20.6)
    s.solid(0, 0, .5, .5, 20.6, 23.17)
    s.turned(0, 0, [(.16, 21.2), (.12, 24.2), (.02, 24.9)], 8, 1)  # the trident
    s.box(0, 0, 22.7, 1.7, .16, .18, 1)
    for q in (-1, 1):
        s.turned(q * .8, 0, [(.10, 22.7), (.09, 23.7), (.02, 24.4)], 8, 1)


PIECES["demon_temple"] = (demon_temple, 13)
PIECES["village_hut"] = (village_hut, 7)


def finish(name, s, dest):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    me = bpy.data.meshes.new(name)
    me.from_pydata(s.v, [], s.f)
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    me.polygons.foreach_set("use_smooth", s.soft)
    # what the sky cannot reach is dark: seven rays from every corner
    tree = BVHTree.FromPolygons(s.v, s.f)
    rays = [Vector((math.cos(a) * .8, math.sin(a) * .8, .6)) for a in (0, 1.05, 2.1, 3.14, 4.2, 5.24)] + [Vector((0, 0, 1))]
    uv = me.uv_layers.new().data
    col = me.color_attributes.new("shade", "BYTE_COLOR", "CORNER").data
    seen = {}
    for f in me.polygons:
        n = f.normal
        a = max(range(3), key=lambda k: abs(n[k]))
        u, v = [(1, 2), (0, 2), (0, 1)][a]
        mid = f.center
        shift = (hash((round(mid[u] * .4), a)) % 7) / 7 if len(f.vertices) == 4 else 0
        for li in f.loop_indices:
            i = me.loops[li].vertex_index
            c = me.vertices[i].co
            uv[li].uv = (c[u] / PER + shift * 0, c[v] / PER)
            key = (i, round(n.x, 1), round(n.y, 1), round(n.z, 1))
            if key not in seen:
                p = c.lerp(mid, .06) + n * .03
                hit = 0.0
                for r in rays:
                    d = (r + n * .9).normalized()
                    q = tree.ray_cast(p, d, 3.0)
                    if q[0] is not None:
                        hit += 1 - q[3] / 3.0 * .8
                seen[key] = 1 - .72 * hit / len(rays)
            k = seen[key] * (.62 + .38 * min(1, max(0, (c.z + .4) / 1.2)))
            if s.paint:
                col[li].color = (*[k * q for q in s.paint.get(f.index, (.5, .5, .5))], 1)
                continue
            col[li].color = (k * s.dark.get(f.index, 1), s.gold[f.index], 1.0 if f.index in s.glow else s.wash.get(f.index, 0.0), 1)
    me.materials.append(bpy.data.materials.new("stone"))
    json.dump([[round(float(v), 2) for v in b] for b in s.blocks], open("%s/%s.blocks.json" % (dest, name), "w"))
    bpy.ops.export_scene.gltf(filepath="%s/%s.glb" % (dest, name), export_format="GLB", export_animations=False, export_vertex_color="ACTIVE", export_all_vertex_colors=True)
    print("OK", name, sum(len(f) - 2 for f in s.f), "triangles", len(s.blocks), "blocks")


if __name__ == "__main__":
    args = sys.argv[1:]
    for nm in args[1:] or PIECES:
        build, seed = PIECES[nm]
        st = Stone(seed)
        build(st)
        finish(nm, st, args[0])
