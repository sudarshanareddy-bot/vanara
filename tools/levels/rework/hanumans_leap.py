"""Hanuman's Leap, chapter 7: the shore at the end of the road, Sampati's cliff, the stones in the surf, Mount Mahendra,
and the leap over the sea. Writes slice/levels/rw_hanumans_leap.json and its story.
Words: /mnt/project-files/script/new/chapter-7.md. Run: python3 tools/levels/rework/hanumans_leap.py"""
import math
from base import *
import leap_scenes as say

CAMP, CLIFF, WATER_, SURF, LEDGE, TOP = (12, 0, 9), (4, 30, 4), (25, 20, 6), (28, 6, 5), (-14, 95, 6), (14, 167, 8)
L = Level("hanumans_leap", 7, "Hanuman's Leap", [CAMP, CLIFF, WATER_, SURF, LEDGE, TOP], number=22, realm="shore", sky=("evening", "clear"),
          source="Valmiki's Ramayana, Kishkindha Kanda 53 to 67 and Sundara Kanda 1", intro="The month is over, and Sita is not found. Here the land ends.",
          goal="Go to the others by the sea")
d = L.d
L.no_life = [(-1.2, 160.7, 4)]  # the brink of a cliff: a peacock hung in the air there
d["trail"] = []
d["land"] = {"middle": [-6, 70], "half": [40, 118]}
d["land_look"] = {"water": "sea", "level": -1.9, "bed": -7.0, "deep": [0.01, 0.055, 0.085], "shallow": [0.05, 0.2, 0.2], "side": "x", "sand": 0.35}
d["country"] = {"hills": 1.0, "places": []}
CAST = ("chapter seven",)


def lerp(a, b, k): return a + (b - a) * k


def on(a, b, k): return (round(lerp(a[0], b[0], k), 2), round(lerp(a[1], b[1], k), 2))


def heading(a, b): return round(math.degrees(math.atan2(b[0] - a[0], b[1] - a[1])), 2)


# ------------------------------------------------ the land: a cliff that faces the camera, and Mahendra behind it
L.mount((-8, 98), 46, 25, to=(8, 100), flat=15, step=6.2, rough=0.7)
L.mount((14, 168), 62, 60, flat=9, step=7.5)
L.mount((-44, 60), 34, 22, to=(-46, 160), flat=5, step=6.5)
# the way up, from the beach to the ledge. Read from above it is the way down with Sampati.
A0, A1 = (7, 33), (-21, 45)          # lowest leg: two clefts, one slab
B0, B1 = (-20, 60), (8, 66)          # middle leg: the stone stands on the far side
C0, C1 = (10, 80), (-14, 84)         # upper leg: the stone stands on the near side
L.climb((14, 14, 0.2, 7), (12, 25, 0.9, 5), A0 + (2.6, 3.4), A1 + (2.6, 3.4), (-29, 49, 4.6, 3.4), (-29, 57, 7.4, 3.2), B0 + (9.2, 3.2), B1 + (9.2, 3.2),
        (15, 69, 11.2, 3.2), (17, 76, 14.2, 3.2), C0 + (16.4, 3.2), C1 + (16.4, 3.2), (-20, 87, 18.2, 3.2), (-18, 94, 20.6, 4.5), LEDGE[:2] + (21, 6), bank=1.6)
U0, U1 = (-4, 101), (24, 113)        # over the ledge: the hermit's place, with a cleft on each side
L.climb(LEDGE[:2] + (21, 6), U0 + (23.5, 3.6), U1 + (23.5, 3.6), (29, 118, 25.5, 4), (28.5, 128, 31, 3.2), (21, 136, 36, 3.2), (12, 143, 42, 3.2), (17, 151, 48, 3.2), (24, 158, 54, 3.4), (14, 167, 60, 8), bank=1.8)
hx, hz = on(U0, U1, 0.5)
L.climb((hx, hz, 23.5, 4.5), (hx - 3, hz + 6, 23.8, 5), path=False)


def cleft(a, b, k, wide, floor, half=6.5): return {"at": list(on(a, b, k)), "yaw": heading(a, b), "wide": wide, "half": half, "floor": floor}


la, lb, lc, lu = (math.dist(*q) for q in ((A0, A1), (B0, B1), (C0, C1), (U0, U1)))
GAP, SLAB = 5.4, 7.6
b_mid, c_mid = 0.5, 0.5
low, high = 6.5 / la, 21.5 / la      # lowest leg, counted from the beach
ulow, uhigh = 6.0 / lu, 22.5 / lu


def standing(id, a, b, k, level, frm):
    """A stone at the edge of a cleft; frm: +1 it stands on the side of b, and falls towards a."""
    y = heading(b, a) if frm > 0 else heading(a, b)
    m, n = on(a, b, k), (GAP / 2 + 0.75) * frm
    u = ((b[0] - a[0]) / math.dist(a, b), (b[1] - a[1]) / math.dist(a, b))
    return {"id": id, "at": [round(m[0] + u[0] * n, 2), round(m[1] + u[1] * n, 2)], "yaw": y, "long": SLAB, "wide": 2.8, "thick": 0.6, "level": level + 0.12}


L.extra("clefts", "way_down", clefts=[cleft(C0, C1, c_mid, GAP, 9.5), cleft(B0, B1, b_mid, GAP, 3.0), cleft(A0, A1, low, GAP, -0.8), cleft(A0, A1, high, GAP, -0.8)],
        slabs=[standing("first", C0, C1, c_mid, 16.4, 1),   # he comes from C1: it stands before the cleft
               standing("second", B0, B1, b_mid, 9.2, -1),  # he comes from B1: it stands behind the cleft
               {"id": "third", "kind": "slide", "at": list(on(A0, A1, high)), "yaw": heading(A1, A0), "long": SLAB, "wide": 2.8, "thick": 0.6, "level": 2.72, "way": round((high - low) * la, 2)}])
long_cleft = cleft(U0, U1, ulow, GAP, 13, 16.5)  # farther out than in: else one walks round its end over the shoulder of the cliff
long_cleft["at"] = [round(long_cleft["at"][0] + 6 * (U1[1] - U0[1]) / lu, 2), round(long_cleft["at"][1] - 6 * (U1[0] - U0[0]) / lu, 2)]
L.extra("clefts", "hermitage", rim={"x": 30, "z": [96, 187], "fall": 0.55}, clefts=[long_cleft, cleft(U0, U1, uhigh, GAP - 1.6, 15, 10.5)],
        slabs=[{"id": "fourth", "kind": "slide", "at": list(on(U0, U1, uhigh)), "yaw": heading(U1, U0), "long": SLAB, "wide": 2.8, "thick": 0.6, "level": 23.62, "way": round((uhigh - ulow) * lu, 2)}])
STONES = [[40, 10, 2.2, 1.2], [46.5, 13.5, 2.0, 1.6], [53, 10, 1.9, 2.2], [59.5, 14, 1.8, 2.7], [66, 10.5, 1.8, 3.2], [72.5, 14.5, 2.4, 3.8]]
d["stacks"] = [[58, -14, 3.2, 4], [82, 34, 5, 8], [70, 44, 3.4, 5], [96, -10, 4, 6], [52, 40, 2.6, 2.2]]
L.extra("undertow", "sea", until=["done:farewell"])
say.write(L, globals())
L.done()
