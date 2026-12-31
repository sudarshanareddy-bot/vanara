"""The Palace of Maya, new from scratch (31 December) as a cave temple: a front cut into the rock under the earth, halls
and tunnels behind it, a court with a temple cut from one rock. One idea: light wakes the carvings, and the carvings
show the way. Reddy's rule of 31 December: every wall with a puzzle runs along z on the +x side of the way (from west
to north in the picture) and looks to -x, at the camera; nothing tall on the camera's side. So places are written in the
level's own x, z here, not in kit6's u, v. Plan: docs/plans/chapters-5-6.md, 6; words: script chapter 6.
BUILT SO FAR: the front, the first hall (The Sower). LEFT: see memory /chapter-6-build.md."""
from kit6 import write

Y = 10.0
BACK = 270.0  # a thing on the +x wall looks to -x
rooms, ways, pits, items = [], [], [], []


def room(x, z, hx, hz, y=Y):
    return [x, z, hx, hz, 0, y]


def item(k, x, z, turn=BACK, **more):
    return {"k": k, "at": [x, z], "turn": turn, **more}


def kerb(x0, z0, x1, z1, down=14.0):
    items.append({"k": "kerb", "at": [x0, z0], "to": [x1, z1], "high": 0.12, "wide": 1.8, "down": down})


def flag(id_, **more):
    return {"do": "flag", "id": id_, **more}


def solve(id_, goal, x, z, r, after=""):
    return {"type": "solve", "id": id_, "title": "", "goal": goal, "area": [x, z, r], "entry": [x, z], "main": True, "after": after}


# 0. Before the front: a cavern whose roof rests on five great pillars; the door stands between two sleeping keepers
rooms += [room(0, 0, 8, 17)]
ways += [[[-30, 2, Y, 3.2], [-7, 2, Y, 3.2]], [[7, 2, Y, 2.1], [18, 2, Y, 2.1]]]
items += [item("pillar", 5.5, z, tall=13.0, thick=1.2) for z in (-14, -9, -4.5, 8.5, 13)]
items += [item("panel", 7.7, z, size=[w, 6.6, 0.7], carve=c) for z, w, c in ((-11.5, 3.4, "lotus"), (-6.8, 3.0, "vine"), (10.8, 3.0, "vine"), (15.0, 2.6, "lotus"))]
items += [item("panel", 7.9, 2, up=5.3, size=[4.6, 4.6, 0.6], carve="sun"), item("lotus_floor", 2.2, 2, 0, r=2.5), item("spires", -6.2, 14.6, many=4, tall=2.2, r=1.2), item("spires", -6.6, -3, many=3, tall=1.2, r=1.0)]
items += [{"k": "paving", "at": [-28, 2], "way": [[-28, 2], [-8, 2], [5, 2], [17, 2]]}]

# 1. The hall of the sower: a shaft right across it, the carved wall on +x
rooms += [room(26, 2, 9, 6), room(26, 25, 9, 5)]
ways += [[[26, 6, Y, 9], [26, 22, Y, 9]], [[24, 29, Y, 2.2], [24, 41, Y, 2.2]]]
pits += [[26, 14, 11.5, 6, 0, -4]]
kerb(17.4, 7.12, 34.6, 7.12)
kerb(17.4, 20.88, 34.6, 20.88)
items += [{"k": "deep_water", "up": 8, "at": [26, 14], "turn": 0, "size": [25, 14]}]
items += [item("pillar", 33.5, z, tall=7.4, thick=0.7) for z in (-2.6, 28.6)] + [item("pillar", x, 28.9, 180, tall=7.0, thick=0.62) for x in (19.6, 28.6)]
items += [item("panel", 34.7, -0.2, size=[2.2, 5.6, 0.7], carve="vine"), item("panel", 24, 30.2, 180, up=5.2, size=[4.2, 4.2, 0.6], carve="sun"), item("lotus_floor", 24, 25, 0, r=2.0)]
items += [{"k": "paving", "at": [17, 2], "way": [[17, 2], [22, 4], [22, 7]]}, {"k": "paving", "at": [22, 21], "way": [[22, 21], [24, 26], [24, 40]]}]
# what comes after it, for now only a room to arrive in
rooms += [room(24, 47, 7, 6)]

carvings = [
    {"id": "k_left", "at": [7.6, -1.9], "yaw": BACK, "size": [2.5, 4.4], "who": "soldier", "by": "sun", "stays": True, "opens": "kl"},
    {"id": "k_right", "at": [7.6, 5.9], "yaw": BACK, "size": [2.5, 4.4], "who": "soldier", "by": "sun", "stays": True, "opens": "kr"},
    {"id": "sower", "at": [34.6, 3], "yaw": BACK, "size": [3.0, 5.0], "who": "tara", "opens": "sown",
     "rows": [{"from": [22, 9.5], "to": [22, 18.5], "high": Y, "deep": 13, "gap": 2.25}]},
    {"id": "porter", "at": [34.6, 24], "yaw": BACK, "size": [3.0, 5.0], "who": "jambavan", "stays": True, "opens": "gate"},
]
hands = [{"id": "h_sower", "at": [30, -1.6], "yaw": 0}]
mirrors = [{"id": "m_push", "rail": [[26.4, 3], [30, 3]], "stops": [0.0, 1.0], "place": 1.0, "sets": [135, 315], "now": 0},
           {"id": "m_far", "at": [30, 24], "sets": [315, 135], "now": 0}]

extras = [
    {"do": "halls", "id": "halls", "rooms": rooms, "ways": ways, "pits": pits, "wall": 15},
    {"do": "small_sun", "id": "sun", "rows": [], "given": ["start"]},
    {"do": "long_ray", "id": "ray", "hands": hands, "mirrors": mirrors, "wheels": [], "walls": [], "pools": [], "gold": 0.5},
    {"do": "waking_carvings", "id": "carvings", "carvings": carvings, "gold": 0.5},
    flag("kl"), flag("kr"), flag("keepers", when=["extra:kl", "extra:kr"], opens=["s_front"]), flag("sown", opens=["s_sower"]), flag("gate", opens=["s_gate"]), flag("on", near=[24, 45, 4.5], opens=["s_on"]),
    {"do": "temple_door", "id": "d_front", "at": [8.8, 2], "yaw": 90, "when": ["extra:keepers"], "wide": 3.6, "gold": 0.6},
    {"do": "temple_door", "id": "d_gate", "at": [24, 30.8], "yaw": 0, "when": ["extra:gate"], "wide": 3.6, "gold": 0.7},
    {"do": "ornaments", "id": "deco", "items": items, "gold": 0.5, "tint": [0.60, 0.52, 0.42], "worms": 160, "roots": 16},
]

write({
    "id": "rw_c2_27_maya", "name": "The Palace of Maya",
    "intro": "Behind the House of the Sun the hill goes on, and somebody has cut a door into it.",
    "goal": "Find the way through the palace under the earth", "source": "Valmiki's Ramayana, Kishkindha Kanda 50 to 53; the carvings that wake are ours",
    "seed": 127, "mix": False, "realm": "cave", "start": [-24, 2],
    "land": {"middle": [15, 13], "half": [38, 50]},
    "trail": [[-28, 2, -8, 2, 3], [-8, 2, 6, 2, 4], [6, 2, 18, 2, 3], [18, 2, 22, 8, 4], [22, 8, 22, 20, 3], [22, 20, 24, 30, 4], [24, 30, 24, 46, 3]],
    "paved": 2.0, "slab": [0.34, 0.30, 0.26], "loose": [["pot", -5.6, -11.5], ["pot", -6.2, -10.4]],
    "sky": {"time": "sun_house", "weather": "clear"},
    "grown": {"surya": 2}, "extras": extras,
    "lamps": [{"id": "rm_front", "name": "The Sleeping Door", "at": [-19, 4.4], "wake": [-19, 2.6]}, {"id": "rm_sower", "name": "The Hall of the Sower", "at": [19.4, -1.6], "wake": [20.5, 0]}],
    "views": [{"look": "behind", "at": [-15, 2], "half": [4.5, 11], "yaw": 90, "shows": 17, "tilt": 13, "high": 2.2, "line": False, "follow": True, "cut": False}],
    "limits": [{"off": ["climb"], "why": "The stone is polished smooth here"}],
    "tasks": [
        solve("s_front", "Wake the keepers of the door", 4, 2, 9),
        solve("s_sower", "Find a way over the shaft", 26, 2, 10, "s_front"),
        solve("s_gate", "Open the gate on the other side", 26, 24, 10, "s_sower"),
        solve("s_on", "Go on into the palace", 24, 45, 6, "s_gate"),
    ],
    "ending": {"title": "THE PALACE OF MAYA", "text": "The first hall is open.", "page": "The Palace of Maya", "kicker": "The Golden Cave", "says": "The first hall is open."},
    "places": [{"id": "start", "name": "Before the door", "what": "A door as high as a tree, cut into the rock, deep under the earth."}],
})
