"""The House of the Sun, new from scratch (30 December). One idea: light wants to go on; somebody has turned it to the wall.
The way is a ring: from the black spring in the lowest hall up a broken stair, through court, aisle, shaft and turning hall,
and out again high above the place where it began. Laghu waits below at the last mirror.
Plan: docs/plans/chapters-5-6.md, 5."""
from math import cos, pi, sin
from kit6 import *

rooms, ways, pits, rows, items, extras = [], [], [], [], [], []
DARK_U = 270  # a mirror that shows the light its back, for light that comes along u

# 0. the lowest hall (y 10), the gallery (17) and the upper gallery (22) behind it
rooms += [room(0, 0, 16, 9, 10), room(-25, -9, 6.5, 4.5, 10), room(-18, 1.5, 2.2, 3, 12.8), room(-22.6, 1.5, 2.5, 3, 15.6),
          room(-36, 12, 11, 9, 20), room(-27.6, 1.5, 2.9, 3, 18.4), room(0, 20, 16, 4, 22), room(0, 12.5, 14, 3.5, 17)]
ways += [way((36, -10, 12, 2.8), (25, -9, 11, 2.6), (14, -6, 10, 2.8)), way((-14, -7.6, 10, 2.4), (-21, -8.8, 10, 2.4))]


def edge(u0, v0, u1, v1, down, wide=1.1, high=0.10, carve=None):
    items.append({"k": "kerb", "at": p(u0, v0), "to": p(u1, v1), "high": high, "wide": wide, "down": down})


edge(-13.8, 9.65, 13.8, 9.65, 7.0)
edge(-15.8, 16.65, 15.8, 16.65, 5.0)
edge(-16.4, -1.2, -16.4, 4.2, 2.8)
edge(-20.75, -1.2, -20.75, 4.2, 2.8)
edge(-25.3, -1.2, -25.3, 4.2, 2.8)
edge(-30.4, 5.1, -25.4, 5.1, 1.6)
for u in (-12.6, -4.2, 4.2):
    items += [item("pillar", u, 7.7, tall=7.0, thick=0.62)]
items += [item("pillar", u, 7.5, tall=14.5, thick=0.95) for u in (-14.3, 15.4)] + [item("panel", u, 12.6, RIGHT, up=-7.2, size=[7.0, 12.8, 0.8], carve="lotus") for u in (-13.9, 13.9)]
for u in (-14.6, 14.6):
    items += [item("pillar", u, 22.6, tall=7.2, thick=0.6)]
for u, v in ((-14.6, 6.6), (6.5, -8.0)):
    items += [item("bowl", u, v, 0, big=0.8)]
items += [item("lotus_floor", 0, 2.6, 0, r=2.6), item("panel", -13.4, 23.6, size=[4.2, 4.6, 0.7], carve="sun")]

# 1. the court of the black pool
items += [item("pillar", u, 19.4, tall=7.0) for u in (-46, -34.6)] + [item("pillar", -26.0, 19.6, tall=7.0), item("pillar", -46, 4.4, tall=4.6)]
items += [item("panel", -44.9, 20.6, size=[0.8, 5, 0.8], carve="vine"), item("spires", -26.4, 15, many=3, tall=1.4, r=1.0)]
# 2. the aisle of false walls
ways += [way((-38, 20, 20, 1.9), (-38, 28, 22, 1.9))]
rooms += [room(-34, 33, 16, 6, 22)]
for u in (-41, -22):
    items += [item("panel", u, 39.0, size=[5.0, 6.6, 0.7], carve="courses", gold=0.0), item("spires", u - 0.4, 36.9, many=4, tall=0.7, r=1.1)]
items += [item("pillar", u, 38.4, tall=7.2, thick=0.62) for u in (-45.4, -36.5, -26.6, -19)]
# 3. the shaft
ways += [way((-31.5, 37, 22, 2.4), (-31.5, 46, 26.5, 2.4)), way((-26, 51, 26.5, 8), (-4, 51, 26.5, 8))]
rooms += [room(-30, 51, 6, 8, 26.5), room(0, 51, 6.5, 8, 26.5)]
pits += [room(-15, 51, 9.2, 14, 11)]
rows += [{**row(-22.7, 51, -7.3, 51, 26.5, 15, 2.55), "strong": True}]
items += kerbs(-15, 51, 9.2, 8)
items += [item("pillar", u, 57.6, tall=7.4) for u in (-34.6, -5.0, 5.2)] + [item("panel", 0.2, 58.6, size=[5.2, 5.0, 0.7], carve="sun"), item("spires", -35, 44.5, many=4, tall=2.4, r=1.2)]
# 4. the turning hall
ways += [way((5, 51, 26.5, 2.8), (14, 51, 25.5, 2.8))]
rooms += [room(21.5, 51, 10.5, 9, 25.5)]
items += [item("pillar", u, 59.0, tall=7.0) for u in (17.5, 25.5)] + [item("pillar", 30.6, 48.5, tall=5.0), item("pillar", 12.6, 44, tall=4.6), item("bowl", 30, 43.6, 0, big=0.8)]
items += [item("lotus_floor", 22, 50, 0, r=2.1)]
items += [item("tree", 23.0, 22.9, big=0.85), item("tree", 31.0, 22.7, big=0.7)]  # they stand in the hidden garden
# carved walls where the eye rests
items += [item("panel", u, v, size=[w, h, 0.7], carve=c) for u, v, w, h, c in (
    (21.5, 60.0, 5.6, 5.6, "sun"), (-30.4, 21.0, 5.0, 5.2, "lotus"), (-29.6, 59.0, 5.4, 5.4, "lotus"), (-5.0, 24.0, 4.6, 4.8, "vine"), (-27, -4.6, 4.2, 4.2, "lotus"))]
# 5. down to the upper gallery, and the garden nobody looks for
ways += [way((16, 44, 25.5, 2.7), (16, 36, 24.4, 2.6), (10, 30, 23.2, 2.6), (6, 23, 22, 2.7)), way((15, 19, 22, 2.3), (21, 19.5, 22.2, 2.3))]
rooms += [room(26.5, 20, 6.2, 5, 22.4)]

for w in [[(33, -9.8), (25, -9), (14, -6), (3, -5.4)], [(-14, -7.6), (-20.5, -8.7)], [(-38, 20.4), (-38, 29)], [(-31.5, 39.8), (-31.5, 45), (-30.6, 48)], [(-5.4, 51), (0, 51)], [(4, 51), (13, 51)],
          [(16, 43), (16, 36), (10, 30), (6, 23.4)]]:
    items.append({"k": "paving", "at": p(*w[0]), "way": [p(*q) for q in w]})
for x in pits:
    items.append({"k": "deep_water", "up": 8, "at": x[:2], "turn": 45, "size": [x[2] * 2 + 2, x[3] * 2 + 2]})


def at3(u, v, y):
    return [*p(u, v), y]


H = 1.85
M5, M3, M6, M7 = at3(0, 17.7, 22 + H), at3(0, -5, 10 + H), at3(-11, 12.5, 17 + H), at3(11, 12.5, 17 + H)
WL, WR, SPRING, CAGE = at3(-4.6, 15.4, 19.5), at3(4.6, 15.4, 19.5), at3(-27, -9.4, 10 + H), at3(9, -1.6, 11.3)


def from_to(a, b):
    return {"from": a, "to": b}


hands = [{"id": "h_court", "at": p(-44, 8), "yaw": RIGHT}, {"id": "h_aisle", "at": p(-47, 31), "yaw": RIGHT}, {"id": "h_near", "at": p(-29, 57), "yaw": FACE, "lock": "home_again"},
         {"id": "h_far", "at": p(2, 45), "yaw": AWAY}, {"id": "h_turn", "at": p(13.4, 57), "yaw": RIGHT}, {"id": "h_top", "at": p(-13, 17.7), "yaw": RIGHT}]
mirrors = [
    {"id": "m_court", "at": p(-30, 8), "sets": [0, 90, 180, 270], "now": 3},
    {"id": "m_aisle", "rail": [p(-43, 31), p(-22, 31)], "stops": [0.095, 0.548, 1.0], "place": 0.095, "sets": [DARK_U, 180, 90, 0], "now": 0},
    {"id": "m_near", "at": p(-29, 51), "sets": [180, 270, 0, 90], "now": 0},
    {"id": "m_far", "at": p(2, 51), "sets": [0, 90, 180, 270], "now": 0},
    {"id": "m_turn", "rail": [p(16.6, 57), p(28, 57)], "stops": [0.0, 0.474, 1.0], "place": 1.0, "sets": [DARK_U, 180, 90, 0], "now": 0, "dark": 0},
    {"id": "m_top", "rail": [p(0, 17.7), p(0, 21.6)], "stops": [0.0, 1.0], "place": 0.0, "aim_at": 0.0, "now": 0,
     "sets": [DARK_U, from_to(at3(-13, 17.7, 22 + H), CAGE), from_to(at3(-13, 17.7, 22 + H), M3)]},
    {"id": "m3", "at": p(0, -5), "who": "laghu", "now": 0,
     "sets": [FACE, from_to(M5, M6), from_to(M5, M7), from_to(M5, at3(-15.6, 1.5, 11.6)), from_to(M5, at3(15.6, 0.5, 11.6)), from_to(M5, at3(-3, 8.4, 11.6)), from_to(M5, SPRING)]},
    {"id": "m6", "at": p(-11, 12.5), "sets": [AWAY, from_to(M3, at3(-2, 9.4, 17.6)), from_to(M3, WL)], "now": 0},
    {"id": "m7", "rail": [p(4.6, 12.5), p(11, 12.5)], "stops": [0.0, 1.0], "place": 0.0, "aim_at": 1.0, "sets": [AWAY, from_to(M3, at3(2, 9.4, 17.6)), from_to(M3, WR)], "now": 0},
]
wheels = [{"id": "w_court", "at": p(-30, 19.6), "yaw": FACE, "r": 1.3, "y": 20 + H + 0.1, "post": True, "opens": "w1"},
          {"id": "w_left", "at": p(-4.6, 15.4), "yaw": FACE, "r": 1.45, "y": 19.5, "stay": 40, "opens": "wl"},
          {"id": "w_right", "at": p(4.6, 15.4), "yaw": FACE, "r": 1.45, "y": 19.5, "stay": 40, "opens": "wr"}]
walls = [{"id": "f_aisle", "at": p(-31.5, 39.0), "yaw": FACE, "size": [5.0, 6.6, 0.7], "carve": "lotus", "opens": "behind"},
         {"id": "f_garden", "at": p(16.6, 19), "yaw": LEFT, "size": [5.0, 4.6, 0.6], "carve": "lotus", "opens": "garden"}]
pools = [{"id": "p_court", "at": p(-31.6, 14), "r": 2.7}, {"id": "p_spring", "at": p(-27, -9.4), "r": 2.7, "opens": "spring"}, {"id": "p_hall", "at": p(-9.4, 2.2), "r": 2.9}]
for q, (u, v) in zip(pools, ((-31.6, 14), (-27, -9.4), (-9.4, 2.2))):  # each water lies in a worn ring of carved stone
    ring = [(u + (q["r"] + 0.3) * cos(pi * k / 8), v + (q["r"] + 0.3) * sin(pi * k / 8)) for k in range(16)]
    for a, b in zip(ring, ring[1:] + ring[:1]):
        items.append({"k": "kerb", "at": p(*a), "to": p(*b), "high": 0.12, "wide": 0.8, "down": 0.4})


def flag(id_, **more):
    return {"do": "flag", "id": id_, **more}


extras = [
    {"do": "halls", "id": "halls", "rooms": rooms, "ways": ways, "pits": pits, "wall": 15},
    {"do": "small_sun", "id": "sun", "rows": rows, "given": ["start"]},
    {"do": "long_ray", "id": "ray", "hands": hands, "mirrors": mirrors, "wheels": wheels, "walls": walls, "pools": pools, "gold": 0.45},
    flag("w1", opens=["s_court"]), flag("behind", opens=["s_aisle"]), flag("home_again", opens=["s_shaft"]), flag("held", opens=[]), flag("past4", near=[*p(16, 37), 3.2], opens=["s_turning"]),
    flag("up_here", near=[*p(-36, 10), 9.5], opens=["s_climb"]), flag("at_top", near=[*p(4, 21), 4.5], opens=["s_out"]), flag("caged", opens=["s_cage"]), flag("wl"), flag("wr"),
    flag("both", when=["extra:wl", "extra:wr"], opens=["s_wheels"]), flag("spring", opens=["s_spring"]), flag("garden"),
    {"do": "temple_door", "id": "d1", "at": p(-38, 22.6), "yaw": AWAY, "when": ["extra:w1"]},
    {"do": "temple_door", "id": "d3", "at": p(8.4, 51), "yaw": RIGHT, "when": ["extra:home_again"]},
    {"do": "temple_door", "id": "d4", "at": p(16, 40.6), "yaw": FACE, "when": ["extra:held"], "falls": True, "wide": 3.6, "gold": 0.7},
    {"do": "temple_door", "id": "d5", "at": p(-17.6, -8.2), "yaw": LEFT, "when": ["extra:both"], "falls": True, "wide": 3.8, "gold": 0.8},
    {"do": "dark_ones", "id": "dark", "walkers": [
        {"id": "breaker", "at": p(28, 50), "loop": [p(28.4, 50), p(14.6, 50), p(14.6, 45), p(28.4, 45)], "pace": 1.9, "plate": [*p(22, 50), 2.0], "opens": "held", "turns": ["m_turn"], "big": 1.6},
        {"id": "aisle", "at": p(13, 5), "loop": [p(13, 5.4), p(13, -2.2), p(5, -1.0), p(5, 5.0)], "pace": 1.5, "when": ["extra:at_top"], "big": 1.6}]},
    {"do": "shades", "id": "shades", "groups": ["two_shades", "shadows"]},
    {"do": "great_hall", "id": "hall", "after": ["done:t_black"], "mirror": "m3", "home": p(-1.7, -5.6), "hide": p(-6.6, -7.6), "lever": p(3.6, -7.2), "cage": p(9, -1.6), "lift": p(12.6, 7.65), "rise": 7.0,
     "sets": {"left": 1, "right": 2, "sweeps": [3, 4, 5], "spring": 6}},
    {"do": "ray_given", "id": "given", "when": ["done:t_clear"], "title": "The Long Ray", "says": "The small sun can go out as a ray now, and mirrors carry it on."},
    {"do": "bench", "id": "bench", "at": p(27, 22.4), "yaw": FACE},
    {"do": "ornaments", "id": "deco", "items": items, "gold": 0.42, "tint": [0.60, 0.52, 0.42], "worms": 260, "roots": 30},
]


def dem(kind, u, v, **more):
    return {"kind": kind, "at": p(u, v), **more}


def solve(id_, goal, u, v, r=9, after="", **more):
    return {"type": "solve", "id": id_, "title": "", "goal": goal, "area": [*p(u, v), r], "entry": p(u, v), "main": True, "after": after, **more}


def film(id_, name, u, v, r, after, goal):
    s = json.load(open(os.path.join(ROOT, "stories", "scenes", name + ".json")))
    return {"type": "scene", "id": id_, "title": "", "goal": goal, "area": [*p(u, v), r], "entry": p(u, v), "main": True, "after": after, "at": p(*s["uv"]), "turn": s["turn"], "cast": s["cast"], "shots": s["shots"]}


write({
    "id": "rw_c2_26_sun", "name": "The House of the Sun",
    "intro": "They have found water, and it is black. People live from this spring.",
    "goal": "Bring the light back into the House of the Sun", "source": "Ours: the House of the Sun, the black spring and the old woman",
    "seed": 126, "mix": False, "realm": "cave", "start": p(32, -9.8),
    "land": land([(-52, -15), (39, -15), (39, 61), (-52, 61)], 6),
    "trail": [[*p(33, -9.8), *p(0, -5), 4], [*p(0, 0), *p(-28, 1.5), 4], [*p(-28, 2), *p(-38, 14), 6], [*p(-38, 14), *p(-38, 30), 3], [*p(-46, 32), *p(-20, 32), 5], [*p(-31.5, 38), *p(-31.5, 50), 3], [*p(-30, 51), *p(20, 51), 6], [*p(16, 44), *p(16, 36), 3], [*p(16, 36), *p(4, 21), 3], [*p(-14, 20), *p(14, 20), 4]],
    "paved": 2.0, "slab": [0.34, 0.30, 0.26], "loose": [["pot", *p(-4.6, 4.6)], ["pot", *p(-5.6, 5.4)]],
    "sky": {"time": "sun_house", "weather": "clear", "changes": [{"after": "s_spring", "time": "glow"}]},
    "grown": {"surya": 1}, "extras": extras,
    "lamps": [{"id": "rs_hall", "name": "The Black Spring", "at": p(20, -5.6), "wake": p(17, -6.6)}, {"id": "rs_aisle", "name": "The Aisle of Walls", "at": p(-38.6, 36.6), "wake": p(-38, 34)},
              {"id": "rs_shaft", "name": "The Turning Hall", "at": p(5.4, 46), "wake": p(4, 48)}, {"id": "rs_top", "name": "Above the Great Hall", "at": p(11.6, 22.8), "wake": p(9, 21)}],
    "views": [{"look": "behind", "at": p(12, -6.4), "half": [4, 9], "yaw": LEFT, "shows": 15, "tilt": 17, "high": 2.0, "line": False, "follow": True, "cut": False, "when": ["!done:t_black"]}],
    "limits": [{"off": ["climb"], "why": "The stone is polished smooth here"}],
    "keeps": [{"id": "d1", "at": p(-38, 27)}, {"id": "f_aisle", "at": p(-31.5, 44)}, {"id": "row", "at": p(-3, 47)}, {"id": "d3", "at": p(13, 51)}, {"id": "d4", "at": p(16, 36)}, {"id": "gallery", "at": p(-6, 12)}, {"id": "top", "at": p(-6, 21)}],
    "tasks": [
        film("t_black", "black_water", -5, -2.0, 7.5, "", "See what the old woman wants"),
        solve("s_climb", "Climb to the House of the Sun", -36, 10, 11, "t_black"),
        solve("s_court", "Open the door of the court", -36, 11, 11, "s_climb"),
        {"type": "fight", "id": "two_shades", "title": "", "goal": "Drive the shadows off", "area": [*p(-24, 34), 9], "entry": p(-38, 30), "main": False, "after": "s_court", "late": True, "guards": [dem("warrior", -23, 35), dem("scout", -21, 31.5)]},
        solve("s_aisle", "Find the way on", -34, 33, 16, "s_court"),
        solve("s_shaft", "Cross the shaft and open the gate", -14, 51, 23, "s_aisle"),
        solve("s_turning", "Get through the stone gate", 21, 51, 13, "s_shaft"),
        solve("s_out", "Go on through the hill", 6, 23, 14, "s_turning"),
        solve("s_cage", "Make it safe for Laghu down there", 0, 19, 17, "s_out"),
        solve("s_wheels", "Light both wheels of the sun", 0, 14, 17, "s_cage"),
        {"type": "fight", "id": "shadows", "title": "The Shadows", "goal": "Drive the shadows out of the hall", "area": [*p(0, 0), 17], "entry": p(-4, 11.6), "main": True, "after": "s_wheels", "late": True,
         "guards": [dem("warrior", -12, -3), dem("warrior", 12, 3), dem("scout", -8, 6), dem("shield", 7, 6), dem("captain", 2, 5), dem("scout", 13, -6)]},
        solve("s_spring", "Let the light into the spring", 0, 0, 20, "shadows"),
        film("t_clear", "clear_water", -25, -8, 12, "s_spring", "Go to the spring"),
    ],
    "ending": {"title": "CLEAR WATER", "text": "The village has its spring again.", "page": "Clear Water", "kicker": "The House of the Sun", "says": "The village has its spring again."},
    "places": [{"id": "start", "name": "The black spring", "what": "There is water at last, and nobody can drink it."}],
})
