"""Kishkindha in its gorge, the city gate with the crag above it, and the field outside: the same land for Brother Against
Brother (evening, the brothers fight) and Farewell to Vali (the morning after). z runs from the palace down to the gate and out."""
from base import *

GATE = 160  # the city gate
FIELD = (0, 200)  # where Vali falls: 16 m level round it, the gate behind it
CRAG = (-19, 170)  # the brothers' rock
ISLE = (-45, 224)  # the sandy isle with the pyre
STEPS = (-17, 218)  # the top of the river steps
BANK = -4.6  # how high the steps begin; the water stands at -8


def houses(L, side, zs, seed, skip=(), off=11.4):
    """A row of town houses, their fronts on the street. side: -1 left, 1 right."""
    for i, z in enumerate(zs):
        if z in skip:
            continue
        floors = [2, 3, 2, 3, 2][(seed + i) % 5]
        L.d["buildings"].append(["town_house", side * (off + (seed + i) % 2 * 0.5), z, side * math.pi / 2, 1.0, {"wide": 8.4, "deep": 8.0, "floors": floors, "seed": 1 + (seed + i) % 5, "stone": ["pale", "sandstone", "sandstone", "pale", "red"][(seed + i) % 5]}])  # five houses, over and over: each is cut once
        L.keep.append([side * off, z, 7])


def streets(L):
    """The street from the palace down to the city gate; four side lanes open at z 41 and 108."""
    for side in (-1, 1):
        houses(L, side, [-15, -6, 3], 3 + side)
        houses(L, side, [36.5, 45.5, 103.5, 112.5], 2, off=18.5)  # the back of the side lanes
    houses(L, -1, [12, 21, 30, 52, 61, 70, 79, 88, 97, 119, 128, 137, 146], 1)
    houses(L, 1, [12, 21, 30, 52, 61, 70, 79, 88, 97, 119, 128], 6)
    houses(L, 1, [137], 4, off=17)
    L.d["buildings"].append(["pillared_hall", 13, 147, math.pi / 2, 1.0, {"bays": [2, 2], "high": 4.4, "stone": "granite"}])
    L.keep.append([13, 147, 7])


def land(L, slick=False, gaps=False):
    more = {"slick": True} if slick else {}  # loose rock: nobody gets round the gate
    L.d["land"] = {"middle": [0, 102], "half": [66, 148]}
    # the gorge: walls left and right, the ridge that the gate stands in, the crag above it
    L.mount((-45, -34), 27, 25, to=(-45, 168), flat=6, step=8, **more)
    L.mount((45, -34), 27, 27, to=(45, 168), flat=6, step=8, **more)
    L.mount((-30, 170), 17, 20, to=(-60, 170), flat=4, step=7, **more)
    L.mount((22, 170), 15, 19, to=(60, 170), flat=4, step=7, **more)
    L.mount(CRAG, 17, 31, flat=7.5, step=9, **more)
    L.mount((-30, -56), 26, 24, to=(30, -56), flat=8, step=8, **more)
    L.climb((0, -32, 6.6, 17), (0, 0, 6.5, 17), (0, 40, 5.4, 16), (0, 96, 2.8, 16), (0, 142, 0.8, 16), (0, 158, 0.4, 8), (0, 172, 0.3, 8), (0, 184, 0.3, 14), trail=5.4, bank=1.5)
    for z, high in ((41, 5.37), (108, 2.3)):  # the side lanes lie as high as the street
        L.climb((-19, z, high, 5.5), (0, z, high, 5.5), (19, z, high, 5.5), path=False, bank=1.5)
    # the field
    L.climb((0, 184, 0.3, 18), FIELD + (0.3, 19), (0, 214, 0.2, 18), path=False, bank=5)
    L.d["trail"] += [[0, 180, 0, 196, 2.6], [0, 200, 0, 200, 5], [0, 204, STEPS[0], STEPS[1] - 2, 2.2], [STEPS[0] - 3, STEPS[1], -26, 219.5, 1.6]]
    # down to the river: the steps, and a sandy isle between two arms of it (Kishkindha 25)
    L.climb((0, 203, 0.3, 6), (-8, 211, -2.2, 5), STEPS + (BANK, 7.5), (-28, 220, -5.4, 5.5), (-35, 222, -7.5, 5), ISLE + (-7.35, 11), path=False, bank=4)
    L.climb(STEPS + (BANK, 7.5), (STEPS[0], STEPS[1] + 3.6, BANK, 7.5), (STEPS[0], STEPS[1] + 5.4, BANK - 0.95, 7.5), (STEPS[0], STEPS[1] + 11.4, BANK - 3.65, 7.5), (STEPS[0], STEPS[1] + 14, BANK - 3.7, 7.5), path=False, bank=3)  # under the steps, half a metre lower
    L.d["lines"] = [{"do": "river", "wide": 22, "deep": 2.2, "way": [[-90, 246, 100], [-62, 243, 90], [-40, 243, 80], [-17, 245.5, 100], [6, 246, 100], [30, 247, 100], [70, 246, 100]]},
                     {"do": "river", "wide": 6, "deep": 0.55, "way": [[-29, 236, 100], [-32.5, 226, 100], [-33, 216, 100], [-42, 209, 100], [-56, 212, 100], [-66, 232, 120]]}]
    L.extra("ghat_bed", "steps", (STEPS[0], STEPS[1] + 6.2), long=14, steps=11, top=BANK)
    L.d["buildings"].append(["ghat", STEPS[0], STEPS[1] + 6.2, math.pi, 1.0, {"long": 14, "steps": 11, "y": BANK}])
    L.keep += [[0, 200, 17], STEPS + (9,), ISLE + (12,)]
    L.d["land_look"] = {"paved": 1.0, "grass": 0.8, "sand": -6.6, "sand_col": [0.98, 0.84, 0.60]}
    L.d["country"] = {"hills": 1, "places": kit.FAR[1]}
    L.d["buildings"] += [["palace_front", 0, -30, math.pi, 1.0, {"wide": 30}], ["tower_front", 0, GATE + 4, 0, 1.0, {"wide": 22, "door": 6, "floors": 2 if gaps else 4, "gaps": gaps}]]
    L.keep += [[0, -30, 18], [0, GATE + 4, 11]]
