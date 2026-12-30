"""Lanka in white stone and gold (Yuddha Kanda 39: gates like white clouds, golden ramparts, a palace of a thousand
pillars that touches the sky). Built from the parts of make_temple_pieces.py.

python3 -I tools/make_lanka_pieces.py <out folder> [name ...]        Needs: pip install bpy

Front of every piece: -y here, +z in the game at turn 0. Lines for the game: slice/buildings.gd, WHITE.
"""
import bpy  # first, as in make_temple_pieces.py
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mathutils import Matrix
import make_temple_pieces as T
from make_temple_pieces import Stone, bay_wall, eaves, finish, garland, kalasha, kuta, merlons, pane, pillar, plinth, rail, ribbed_dome, shala


def dome(s, x, y, z, r, h):
    """A gilded dome on a drum, with its pot."""
    s.turned(x, y, [(r * .86, z - .1), (r * .86, z + h * .16), (r * 1.08, z + h * .2), (r * 1.08, z + h * .26)], 24, 0)
    ribbed_dome(s, x, y, z + h * .24, r, h * .8)
    kalasha(s, x, y, z + h * 1.0, r * .36)


def kiosk(s, x, y, z, r, h, solid=True):
    """Chhatri: six slim pillars under a golden dome."""
    s.turned(x, y, [(r * 1.15, z), (r * 1.15, z + .18), (r, z + .24)], 6, 0)
    for i in range(6):
        a = math.tau * i / 6
        pillar(s, x + r * .84 * math.cos(a), y + r * .84 * math.sin(a), z + .2, h, .1 + r * .03, 1)
    s.turned(x, y, [(r * .95, z + h + .16), (r * 1.4, z + h + .02), (r * 1.42, z + h + .12), (r * .95, z + h + .42)], 12, 1)
    ribbed_dome(s, x, y, z + h + .36, r * .92, r * 1.1)
    kalasha(s, x, y, z + h + .3 + r * 1.1, r * .32)
    if solid:
        s.solid(x, y, r * .9, r * .9, z + h + .1, z + h + .4)
        s.solid(x, y, r * .6, r * .6, z + h + .4, z + h + r * 1.0)


def band(s, w, d, z, out=.14, y=0):
    s.slabs(0, y, [(w, d, z - .14), (w + out * 2, d + out * 2, z), (w, d, z + .14)], 1)


def wl_wall(s):
    """Twelve metres of the rampart: thirteen high, with a walk behind its merlons."""
    w, h = 12.0, 12.0
    s.slabs(0, 0, [(w, 5.2, -2), (w, 5.0, .9), (w, 4.4, 1.3), (w, 4.0, h - .8), (w, 4.0, h - .7)])
    bay_wall(s, w, 4.2, 1.4, 4.4)
    band(s, w - .01, 4.3, 6.4)
    n = 8
    for i in range(n):  # a row of golden lotus shields
        for sy in (-1, 1):
            m = Matrix.Translation(((i + .5) / n * w - w / 2, sy * 2.04, 8.4)) @ Matrix.Rotation(math.pi / 2, 4, "X")
            s.turned(0, 0, [(.52, -.1), (.52, .1)], 16, 0, at=m)
            s.turned(0, 0, [(.36, -.18), (.42, 0), (.36, .18)], 12, 1, True, at=m)
    band(s, w - .01, 4.1, 10.2, .1)
    s.slabs(0, 0, [(w, 4.0, h - .8), (w, 5.0, h - .35), (w, 5.0, h)])
    for sy in (-1, 1):
        merlons(s, -w / 2, w / 2, sy * 2.3, h)
        s.solid(0, sy * 2.3, w / 2, .2, h, h + .8)
    s.solid(0, 0, w / 2, 2.2, -2, h - .5)
    s.solid(0, 0, w / 2, 2.5, h - .5, h)


def wl_bastion(s):
    """A round bastion, a gallery of archers under its golden dome."""
    s.turned(0, 0, [(5.6, -2), (5.6, .8), (5.2, 1.2), (4.7, 12.4), (5.7, 13.2), (5.7, 14.0)], 28, 0, False)
    for z, r in ((3.2, 5.12), (7.6, 4.94), (11.4, 4.76)):
        s.turned(0, 0, [(r, z - .2), (r + .2, z), (r, z + .2)], 28, 1)
    for i in range(14):  # flat pillars and lit windows by turns
        a = math.tau * i / 14
        m = Matrix.Rotation(a, 4, "Z")
        if i % 2:
            s.box(0, -4.96, 3.5, .5, .5, 7.7, at=m)
        else:
            k = Matrix.Rotation(a, 4, "Z") @ Matrix.Translation((0, -4.86, 8.4))
            for q in (-1, 1):
                s.box(q * .52, -.1, 0, .2, .3, 1.7, at=k)
            s.slabs(0, -.1, [(1.5, .4, 1.7), (1.2, .34, 1.95), (.2, .3, 2.4)], 1, at=k)
    for i in range(16):
        m = Matrix.Rotation(math.tau * (i + .5) / 16, 4, "Z") @ Matrix.Translation((0, -5.35, 14.0))
        s.box(0, 0, 0, 1.3, .4, .9, at=m)
        s.turned(0, 0, [(.42, .9), (.3, 1.2), (.02, 1.5)], 8, 1, at=m)
    kiosk(s, 0, 0, 14.0, 2.7, 3.4)
    s.solid(0, 0, 4.9, 3.4, -2, 13.4)
    s.solid(0, 0, 3.4, 4.9, -2, 13.4)
    s.solid(0, 0, 5.2, 4.2, 13.2, 14.0)
    s.solid(0, 0, 4.2, 5.2, 13.2, 14.0)


def wl_gate(s):
    """The golden gate: twenty-six metres, a way through it six wide and eight high."""
    w, d = 21.0, 7.0
    for sx in (-1, 1):
        x = sx * 6.75
        plinth(s, x, 0, 7.4, d, 1.4, 1)
        s.slabs(x, 0, [(7.4, d, 1.2), (7.4, d, 9.2)])
        s.solid(x, 0, 3.75, d / 2 + .1, -2, 9.2)
        for q in (-1, 1):
            pillar(s, sx * 3.05, q * (d / 2 + .3), 0, 8.0, .42, 1)
            s.solid(sx * 3.05, q * (d / 2 + .3), .45, .45, 0, 8.0)
            for k, zz in enumerate((2.0, 5.4)):  # niches with a lamp in them
                for t in (-1.6, 1.6):
                    pane(s, x + t, q * d / 2 * 1.0 if q < 0 else d / 2, zz, 1.2, 2.3, 0 if q < 0 else 2)
    bay_wall(s, w - .2, d, 1.4, 7.6, gap=3.4)
    s.box(0, 0, 8.0, 6.2, d + .2, 1.4)
    for q in (-1, 1):  # the golden arch over the way
        arch = [(3.0 * math.cos(a), 6.2 + 1.9 * math.sin(a)) for a in [math.pi * k / 14 for k in range(15)]]
        for (x0, z0), (x1, z1) in zip(arch, arch[1:]):
            y = q * (d / 2 + .16)
            s.add([(x0, y - .2, z0), (x1, y - .2, z1), (x1 * .9, y - .2, z1 - .35), (x0 * .9, y - .2, z0 - .35), (x0, y + .2, z0), (x1, y + .2, z1), (x1 * .9, y + .2, z1 - .35), (x0 * .9, y + .2, z0 - .35)],
                  [(0, 1, 2, 3)[::-1], (4, 5, 6, 7), (0, 4, 5, 1), (3, 2, 6, 7)], 1)
        o = Matrix.Translation((0, q * (d / 2 + .1), 8.75)) @ Matrix.Rotation(math.pi / 2 * -q, 4, "X")
        s.turned(0, 0, [(.7, -.05), (.7, .14), (.45, .26), (.2, .3)], 20, 1, at=o)
    s.solid(0, 0, 3.4, d / 2, 8.0, 9.2)
    eaves(s, 0, 0, w, d, 9.2, .9, 1)
    s.slabs(0, 0, [(w + .4, d + .4, 9.4), (w + .4, d + .4, 9.9)])
    s.solid(0, 0, w / 2 + .2, d / 2 + .2, 9.2, 9.9)
    garland(s, w + .3, d + .3, 9.9, 1.9)
    z, ww, dd = 9.9, 17.4, 5.6
    for h in (4.2, 3.8, 3.4):
        s.slabs(0, 0, [(ww, dd, z - .3), (ww, dd, z + h)])
        bay_wall(s, ww, dd, z, h * .62)
        eaves(s, 0, 0, ww, dd, z + h * .66, .6, 1)
        s.slabs(0, 0, [(ww + .3, dd + .3, z + h * .72), (ww + .3, dd + .3, z + h * .82)])
        s.solid(0, 0, ww / 2 + .1, dd / 2 + .1, z, z + h * .82)
        garland(s, ww + .1, dd + .1, z + h * .82, h * .46)
        z += h * .82
        ww, dd = ww * .82, dd * .82
    shala(s, 0, 0, z, ww, dd * .56, 5.4, 0, 1)
    s.solid(0, 0, ww / 2, dd * .5, z, z + 4.4)
    for i in range(5):
        kalasha(s, (i - 2) * ww * .22, 0, z + 5.1, 1.0)
    for sx in (-1, 1):
        kiosk(s, sx * 9.2, 0, 9.9, 1.5, 2.6)


def wl_tower(s):
    """A tower of the sky, forty-four metres: five round storeys, each with a gallery wide enough to land on."""
    s.turned(0, 0, [(9.4, -3), (9.4, 1.0), (8.6, 1.4), (8.6, 2.0)], 32, 0)
    s.turned(0, 0, [(8.6, 1.3), (8.95, 1.6), (8.6, 1.9)], 32, 1)
    s.solid(0, 0, 8.6, 6.2, -3, 2.0)
    s.solid(0, 0, 6.2, 8.6, -3, 2.0)
    z, r = 2.0, 6.4
    for k in range(5):
        h = 7.4 - k * .35
        s.turned(0, 0, [(r, z - .3), (r, z + h)], 32, 0)
        n = 14 - k * 2
        for i in range(n):
            m = Matrix.Rotation(math.tau * i / n, 4, "Z") @ Matrix.Translation((0, -r, z))
            s.slabs(0, -.05, [(.55, .5, 0), (.55, .5, .4), (.34, .34, .5), (.34, .34, h * .74), (.8, .7, h * .82), (.8, .7, h * .86)], at=m)
            q = Matrix.Rotation(math.tau * (i + .5) / n, 4, "Z") @ Matrix.Translation((0, -r * math.cos(math.pi / n) - .02, z + .9))
            pane(_At(s, q), 0, 0, 0, min(1.5, r * 3.6 / n), h * .52, 0)
        s.turned(0, 0, [(r + .02, z + h * .84), (r + .2, z + h * .87), (r + .02, z + h * .9)], 32, 1)
        out = r + 2.1
        s.turned(0, 0, [(r, z + h - .7), (out - .5, z + h - .3), (out, z + h - .12), (out, z + h)], 32, 0)
        s.turned(0, 0, [(out, z + h - .2), (out + .12, z + h - .08), (out, z + h + .02)], 32, 1)
        s.solid(0, 0, r * .93, r * .72, z, z + h - .4)
        s.solid(0, 0, r * .72, r * .93, z, z + h - .4)
        s.solid(0, 0, out * .94, out * .7, z + h - .4, z + h)
        s.solid(0, 0, out * .7, out * .94, z + h - .4, z + h)
        for i in range(8):  # little golden kiosks on the edge, room to walk between them
            a = math.tau * (i + .5) / 8
            kuta(s, (out - .45) * math.cos(a), (out - .45) * math.sin(a), z + h, .34, 1.5, 1)
        z += h
        r *= .84
    kiosk(s, 0, 0, z, r * .95, 3.4)
    return z


class _At:
    """Lets the parts that take no matrix be laid round a curve."""

    def __init__(self, s, m):
        self.s, self.m = s, m

    def __getattr__(self, k):
        return getattr(self.s, k)

    def add(self, vs, fs, gold=0.0, soft=False, at=None):
        self.s.add(vs, fs, gold, soft, self.m @ at if at else self.m)

    def box(self, *a, at=None, **k):
        self.s.box(*a, at=self.m @ at if at else self.m, **k)


def wl_front(s):
    """The palace front, thirty metres long: an arcade below, a long gallery, a roof with domes. The ledges are ways."""
    w = 30.0
    s.slabs(0, 2.5, [(w, 7.0, -2), (w, 7.0, 15.0)])
    s.solid(0, 2.5, w / 2, 3.5, -2, 15.0)
    s.slabs(0, -.6, [(w, 3.4, -2), (w, 3.4, .7), (w - .1, 3.2, .9)])
    s.solid(0, -.6, w / 2, 1.7, -2, .9)
    for floor, (z, h) in enumerate(((.9, 5.2), (7.0, 4.6))):
        n = 10
        for i in range(n + 1):
            x = (i / n - .5) * (w - .8)
            pillar(s, x, -1.9, z, h - .5, .3, 1)
            if floor == 0 or i % 2 == 0:
                s.solid(x, -1.9, .34, .34, z, z + h - .4)
        for i in range(n):
            x = ((i + .5) / n - .5) * (w - .8)
            pane(s, x, -1.0, z + .5, 1.5, h * .62, 0)
            arch = [(1.15 * math.cos(a), h - 1.1 + .75 * math.sin(a)) for a in [math.pi * k / 8 for k in range(9)]]
            for (x0, z0), (x1, z1) in zip(arch, arch[1:]):
                s.add([(x + x0, -2.05, z + z0), (x + x1, -2.05, z + z1), (x + x1, -2.05, z + h), (x + x0, -2.05, z + h), (x + x0, -1.75, z + z0), (x + x1, -1.75, z + z1), (x + x1, -1.75, z + h), (x + x0, -1.75, z + h)],
                      [(0, 1, 2, 3)[::-1], (4, 5, 6, 7), (0, 1, 5, 4)])
        s.slabs(0, -1.2, [(w, 2.2, z + h - .5), (w, 2.2, z + h), (w, 3.4, z + h + .3), (w, 3.4, z + h + .9)])
        s.slabs(0, -1.2, [(w + .02, 3.44, z + h + .42), (w + .1, 3.62, z + h + .56), (w + .02, 3.44, z + h + .7)], 1)
        s.solid(0, -1.2, w / 2, 1.7, z + h - .5, z + h + .9)
        rail(s, -w / 2 + .2, w / 2 - .2, -2.72, z + h + .9, h=.6)
    band(s, w - .01, 7.1, 14.2, .12, 2.5)
    s.slabs(0, 2.5, [(w, 7.0, 14.6), (w, 8.0, 14.9), (w, 8.0, 15.3)])
    s.solid(0, 2.5, w / 2, 4.0, 14.9, 15.3)
    merlons(s, -w / 2, w / 2, -1.3, 15.3)
    for x in (-11.5, 0, 11.5):
        dome(s, x, 3.0, 15.3, 3.0 if x == 0 else 2.2, 4.6 if x == 0 else 3.4)
        r = 2.2 if x == 0 else 1.6
        s.solid(x, 3.0, r, r, 15.3, 18.2 if x == 0 else 17.4)
    for x in (-5.8, 5.8):
        kiosk(s, x, .6, 15.3, 1.2, 2.3)


def wl_bell(s):
    """A bell tower: twelve metres of white stone, an open room on top. The bell itself is the level's."""
    plinth(s, 0, 0, 5.4, 5.4, 1.2, 1)
    s.slabs(0, 0, [(4.8, 4.8, 1.0), (4.5, 4.5, 11.0)])
    s.solid(0, 0, 2.9, 2.9, -2, 1.2)
    s.solid(0, 0, 2.35, 2.35, 1.2, 11.0)
    bay_wall(s, 4.7, 4.7, 1.2, 3.6)
    for side in range(4):
        m = Matrix.Rotation(math.pi / 2 * side, 4, "Z") @ Matrix.Translation((0, -2.3, 0))
        pane(_At(s, m), 0, 0, 6.6, 1.3, 2.7, 0)
    band(s, 4.7, 4.7, 5.6)
    s.slabs(0, 0, [(4.5, 4.5, 10.6), (6.4, 6.4, 11.3), (6.4, 6.4, 11.8)])
    band(s, 6.4, 6.4, 11.55, .1)
    s.solid(0, 0, 3.2, 3.2, 11.0, 11.8)
    for sx in (-1, 1):
        for sy in (-1, 1):
            pillar(s, sx * 2.5, sy * 2.5, 11.8, 4.2, .28, 1)
            s.solid(sx * 2.5, sy * 2.5, .3, .3, 11.8, 16.0)
    s.box(0, 0, 16.0, 6.0, 6.0, .4)
    eaves(s, 0, 0, 6.0, 6.0, 16.5, .8, 1)
    s.solid(0, 0, 3.5, 3.5, 16.0, 16.8)
    for sx in (-1, 1):
        for sy in (-1, 1):
            kuta(s, sx * 2.4, sy * 2.4, 16.8, .5, 1.6, 1)
    dome(s, 0, 0, 16.8, 1.9, 3.2)
    s.solid(0, 0, 1.4, 1.4, 16.8, 19.4)


def wl_top(s):
    """A round tower without a roof, forty metres, sixteen across on top: one lands on it. The levels sink it to its height."""
    s.turned(0, 0, [(6.0, -14), (6.0, 33.0)], 32, 0)
    for k in range(5):
        z = 1.0 + k * 6.6
        for i in range(12):
            m = Matrix.Rotation(math.tau * i / 12, 4, "Z") @ Matrix.Translation((0, -6.0, z))
            s.slabs(0, -.05, [(.7, .5, 0), (.7, .5, .4), (.42, .34, .5), (.42, .34, 4.7), (.95, .7, 5.3), (.95, .7, 5.6)], at=m)
            if i % 2 == k % 2:
                q = Matrix.Rotation(math.tau * (i + .5) / 12, 4, "Z") @ Matrix.Translation((0, -5.82, z + .9))
                pane(_At(s, q), 0, 0, 0, 1.4, 3.4, 0)
        s.turned(0, 0, [(6.02, z + 5.6), (6.4, z + 5.9), (6.02, z + 6.2)], 32, 1)
    s.turned(0, 0, [(6.0, 32.6), (6.4, 34.2), (7.6, 36.6), (8.0, 37.4), (8.0, 39.0), (7.8, 39.2), (7.8, 40.0)], 32, 0)
    for z in (37.5, 38.9):
        s.turned(0, 0, [(8.0, z - .15), (8.16, z), (8.0, z + .15)], 32, 1)
    for i in range(16):  # great petals under the edge
        m = Matrix.Rotation(math.tau * i / 16, 4, "Z") @ Matrix.Translation((0, -6.9, 35.0)) @ Matrix.Rotation(-.62, 4, "X")
        s.turned(0, 0, [(.1, -1.7), (.75, -.6), (.85, .3), (.5, 1.2), (.05, 1.7)], 8, 1 if i % 2 else 0, True, sy=.3, at=m)
    for r, w in ((7.3, .3), (4.75, .14), (1.8, .14)):  # inlay: rings and a lotus of gold in the floor
        n = 40
        c = [(math.cos(math.tau * i / n), math.sin(math.tau * i / n)) for i in range(n)]
        s.add([(x * (r - w), y * (r - w), 40.04) for x, y in c] + [(x * r, y * r, 40.04) for x, y in c], [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)], 1)
    for i in range(12):
        a = Matrix.Rotation(math.tau * i / 12, 4, "Z")
        s.add([(0, 1.9, 40.05), (.62, 3.2, 40.05), (0, 4.5, 40.05), (-.62, 3.2, 40.05)], [(0, 1, 2, 3)], 1, at=a)
    for h0, h1, r in ((-14, 35.0, 6.0), (35.0, 40.0, 7.8)):
        s.solid(0, 0, r * .93, r * .70, h0, h1)
        s.solid(0, 0, r * .70, r * .93, h0, h1)


PIECES = {f.__name__: f for f in (wl_wall, wl_bastion, wl_gate, wl_tower, wl_front, wl_bell, wl_top)}

if __name__ == "__main__":
    args = sys.argv[1:]
    for nm in args[1:] or PIECES:
        st = Stone(7)
        PIECES[nm](st)
        finish(nm, st, args[0])
