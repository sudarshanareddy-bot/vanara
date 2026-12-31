"""The River of Sails, chapter 4, made anew: one wind, and two things that need it.
Writes slice/levels/rw_river_sails.json and its story. Plan: /mnt/project-files/rework/plans-ch3-4.md, 5.
Everything on the river is placed by s (metres down it) and l (metres right of its middle): river_way.py."""
from kit import *
from river_way import River

WAY = [[-14, -46], [-6, -4], [0, 34], [20, 66], [52, 88], [78, 114, 120], [80, 152, 190], [60, 186, 150], [62, 224], [92, 254], [118, 286], [114, 326], [104, 354], [116, 394], [130, 440], [138, 480]]
WIDE = 23
R = River(WAY, WIDE)
S0, S_WIND, S_A, S_ISLE, S_C, S_E, S_F, S_END = 44, 62, 160, 238, 318, 466, 520, 556
FOG = [[336, 400]]
RAPIDS = [[408, 440, 5.6]]
ROCKS = [[350, 5.2, 2.3], [366, -4.6, 2.4], [382, 4.4, 2.4], [396, -6.4, 2.2], [416, -7.0, 2.0], [430, 6.6, 2.1]]
at = R.at
S = lambda who, *words: [[who, w, max(2.6, 1.2 + len(w) * 0.058)] for w in words]
B, A = (lambda *w: S("boatwoman", *w)), (lambda *w: S("angada", *w))


def cliff(side, a, b, out, wide, high, **k):
    """A ridge beside the river from s = a to b, its middle `out` metres from the water's edge."""
    p = [at(s, side * (R.half(s) + out)) for s in (a, b)]
    return {"at": p[0], "to": p[1], "wide": wide, "high": high, "flat": k.pop("flat", 4), "step": k.pop("step", 6), "slick": True, **k}


L, RT = -1, 1  # left and right bank
mounts = []
for side, rows in ((L, [(0, 34, 26, 20, 16), (34, 74, 24, 19, 22), (74, 112, 26, 20, 15), (112, 146, 27, 20, 24), (146, 186, 27, 21, 18), (186, 226, 26, 20, 22), (226, 262, 24, 18, 27), (262, 300, 26, 20, 17),
                          (300, 340, 29, 20, 24), (340, 378, 21, 18, 20), (378, 416, 20, 17, 26), (416, 452, 23, 19, 22), (452, 482, 27, 20, 28), (482, 512, 24, 17, 34), (512, 538, 18, 17, 38), (538, 575, 25, 20, 24)]),
                   (RT, [(0, 26, 40, 20, 14), (26, 66, 44, 20, 17), (66, 104, 27, 20, 20), (104, 142, 24, 19, 15), (142, 182, 27, 20, 23), (182, 214, 25, 19, 17), (214, 250, 23, 18, 21), (250, 290, 25, 19, 25),
                         (290, 336, 29, 20, 18), (336, 374, 20, 17, 25), (374, 412, 21, 17, 19), (412, 450, 22, 18, 27), (450, 484, 27, 20, 22), (484, 514, 19, 17, 36), (514, 536, 18, 16, 38), (536, 578, 44, 20, 20)])):
    for a, b, out, wide, high in rows:
        mounts.append(cliff(side, a, b, out, wide, high, step=[6, 0, 7, 5][len(mounts) % 4], rough=[0.9, 1.2, 0.7][len(mounts) % 3]))
        if out < 32:  # a second row behind, higher: the river runs in a valley, not between two walls
            mounts.append({**cliff(side, a - 4, b + 4, out + 27, 26, high * 1.25 + 8, step=0), "rough": 1.3})


def weir(s, gap, far, half, y=0.0, posts=False):
    h = R.half(s)
    return [{"s": s, "l": [-h - far, -gap], "half": half, "y": y, "posts": posts}, {"s": s, "l": [gap, h + far], "half": half, "y": y, "posts": posts}]


def wheel(id, s, l, to, **k):
    """A wheel on its own small pier; it looks at the place `to` (s, l) from which it is to be blown."""
    p, q = at(s, l), at(*to)
    return {"do": "wind_wheel", "id": id, "at": p, "yaw": round(math.degrees(math.atan2(q[0] - p[0], q[1] - p[1])), 1), **k}


piers = [(147, -13.2), (303, -13.6), (300, 13.6), (464.2, -9.6), (495, -13.0)]
quays = weir(S_A, 5.0, 5, 2.6) + weir(S_C, 5.0, 8, 4.6) + weir(S_E, 5.0, 8, 4.4) + weir(S_F, 5.0, 4, 2.6) + [
    {"s": S0, "l": [8.0, 17], "half": 9, "y": 0.0, "posts": True}, {"s": S_END, "l": [8.0, 17], "half": 9, "y": 0.0, "posts": True},
    {"s": S_ISLE, "l": [-11.6, -9.3], "half": 3.2, "y": -0.1}] + [{"s": s, "l": [l - 1.9, l + 1.9], "half": 1.9, "y": 0.1} for s, l in piers]
isle = (S_ISLE + 1, -16.6)


def foe(kind, s, l, **k):
    return {"kind": kind, "at": at(s, l), **k}


def shore(s, side, out):
    """A place on the bank, `out` metres from the water."""
    return at(s, side * (R.half(s) + out))


folk = []
tribes = [("runner", "e8c070"), ("runner", "b0563c"), ("chapala", "8a7060"), ("runner", "f0e6d6"), ("chapala", "c87850"), ("runner", "5c4a40")]
for i in range(12):  # the camp at the end of the river
    p = shore(S_END + 7 - (i * 5 % 17), RT, 8.5 + (i * 7 % 6) * 1.5)
    q = at(S_END - 4, 0)
    folk.append({"at": p, "yaw": round(math.degrees(math.atan2(q[0] - p[0], q[1] - p[1]))) % 360, "look": tribes[i % 6][0], "tint": tribes[i % 6][1], "clip": ["Idle", "Idle_Talking", "Sitting_Idle"][i % 3]})

def by(kind, s, l, turn=0):
    return [kind, *at(s, l), turn]


# the camp of the river tribes at the landing, and a few things on both quays
litter = [by("fire", S_END - 5, 23.5), by("fire", S_END + 8, 26, 70), by("meal", S_END - 6.6, 22.6, 40), by("meal", S_END + 9.6, 24.8, 200), by("drum", S_END + 6, 24.6, 30),
          by("sack", S_END - 7.5, 16.6, 20), by("sack", S_END - 6.9, 17.4, 80), by("jar", S_END - 7.9, 17.8), by("rope", S_END + 3, 9.4), by("rope", S_END - 4.5, 9.2, 50), by("sack", S_END + 7.6, 17.5), by("jar", S_END + 8.1, 16.7), by("jar", S_END + 7.3, 16.6),
          by("post", S_END + 6.8, 8.7), by("post", S_END - 6.8, 8.7), by("rope", S0 - 5, 9.3), by("sack", S0 + 6.8, 16.6, 30), by("sack", S0 + 7.2, 15.8, 100), by("jar", S0 + 6.3, 17.0)]
huts = []
for s, l, size in ((S_END - 10, 29, 0.9), (S_END + 1, 32, 0.95), (S_END + 12, 31, 0.85)):  # their doors look at the river
    p, q = at(s, l), at(S_END, 6)
    huts.append(["hut", *p, round(math.atan2(q[0] - p[0], q[1] - p[1]), 2), size])
banks = [[at(s, side * (R.half(s) + 5)) for s in range(4, 574, 12)] for side in (L, RT)]
d = {
    "id": "rw_river_sails", "name": "The River of Sails", "kicker": "CHAPTER FOUR", "chapter": 4, "number": 13,
    "intro": "The river tribes come down to the camp by boat. The oldest of the boats has no wind.",
    "source": "Side story", "goal": "Bring the boat down the river",
    "seed": 405, "mix": False, "realm": "jungle", "land_look": {"water": "none", "level": -1.2, "bed": -4.6}, "start": at(S0 - 3, 24),
    "land": {"middle": [57, 212], "half": [100, 256]},
    "sky": {"time": "morning", "weather": "clear", "own": {"mist": 0.12, "warm": 0.12}, "changes": [{"after": "fight_c", "time": "day", "weather": "clear"}, {"after": "narrows", "time": "evening", "weather": "clear"}]},
    "lines": [{"do": "river", "wide": WIDE, "deep": 3.4, "way": WAY}],
    "mounts": mounts,
    "trail": [[*at(S0 - 3, 25), *at(S0, 12), 2.4], [*at(S_END, 12), *at(S_END + 2, 28), 2.6]],
    "boulders": [[*at(s, l), r * 1.9] for s, l, r in ROCKS],
    "plants": [{"mix": "jungle", "all": True, "thick": 80}] + [{"mix": "river", "wide": 9, "thick": 85, "way": w} for w in banks]
        + [{"mix": "open", "wide": 15, "thick": 60, "way": [at(S0 - 10, 22), at(S0 + 8, 22)]}, {"mix": "open", "wide": 16, "thick": 60, "way": [at(S_END - 10, 23), at(S_END + 10, 23)]}],
    "trees": [["k_banyan", *at(S0 + 16, 27), 11], ["k_peepal", *at(isle[0] + 3, isle[1] - 3.4), 8.5], ["k_palm", *at(isle[0] - 4.6, isle[1] - 1.0), 8]],
    "gift": "vayu", "grown": {"vayu": 1}, 
    "extras": [
        {"do": "wind", "id": "wind"},
        {"do": "river_quay", "id": "quays", "quays": quays, "isles": [{"s": isle[0], "l": isle[1], "r": 7.4, "y": 0.1}]},
        wheel("wheel_a", *piers[0], (150, 0)), wheel("wheel_c1", *piers[1], (308, 0)), wheel("wheel_c2", *piers[2], (308, 0)),
        wheel("wheel_e", *piers[3], (451, 0), heavy=True), wheel("wheel_f", *piers[4], (501, 0), heavy=True, r=3.2, up=6.2),
        {"do": "river_gate", "id": "gate_a", "s": S_A, "by": ["wheel_a"], "hold": 5.0, "opens": ["first_chain"]},
        {"do": "river_gate", "id": "gate_c", "s": S_C, "by": ["wheel_c1", "wheel_c2"], "hold": 4.0, "needs": ["done:fight_c"], "opens": ["two_mills"]},
        {"do": "river_gate", "id": "gate_e", "s": S_E, "by": ["wheel_e"], "hold": 0.3, "sink": 1.4, "rise": 1.0, "eddy": 7.0, "needs": ["done:fight_e"], "opens": ["one_line"]},
        {"do": "river_gate", "id": "gate_f", "s": S_F, "by": ["wheel_f"], "hold": 0.2, "sink": 3.6, "rise": 1.0, "eddy": 9.0, "back": 1.2, "opens": ["narrows"]},
        {"do": "river_fog", "id": "fog", "banks": FOG},
        {"do": "river_boat", "id": "boat", "s": S0, "l": 4.6, "ends": S_END, "end_l": 4.6, "sets_out": ["said:grandmother"], "rocks": ROCKS + [[isle[0], isle[1], 7.6]], "berths": [{"s": S_ISLE, "l": -6.1}], "fast": RAPIDS,
         "speaks": "vayu", "moored": [[S_END + 1, -7.6, 1], [S_END + 19, 4.4, -1]], "oars_at": S_F, "oars_by": "wheel_f", "opens": ["landing"],
         "call": A("Everybody who can hold an oar, please! I can't do this one alone!")},
        {"do": "wind_speaks", "id": "vayu", "at": at(S0, 4.6), "r": 14, "when": ["extra:open_water"], "gives": False, "step": 2, "opens": ["wind_given"], "lines": [["hand", "", 0]] + S("vayu", "Gently. There are people in it.")},
        {"do": "river_mark", "id": "aboard", "s": S0 + 1.5, "opens": ["get_in"]}, {"do": "river_mark", "id": "open_water", "s": S_WIND}, {"do": "river_mark", "id": "past_fog", "s": FOG[0][1] + 6, "opens": ["fog_"]},
        {"do": "old_oar", "id": "oar", "at": at(isle[0] - 1.8, isle[1] + 3.6), "yaw": 60, "lines": B("He'd have liked you. He didn't talk much either.")},
        {"do": "overheard", "id": "small", "says": [
            {"when": ["extra:gate_a"], "lines": B("You're good. You're also the only one on this boat who's sweating. Have you noticed?") + A("It has to be done.") + B("There are eleven people behind you who know how to row. You haven't asked one of them.")},
            {"at": at(isle[0], isle[1]), "r": 8.5, "lines": B("That's my husband's. He rowed this river for fifty years, and he always stopped here to eat.")},
            {"when": ["extra:open_water", "!extra:gate_a"], "at": at(S_A - 9, 0), "r": 14, "stuck": 45, "lines": B("It won't wait for us, and we're slow.")},
            {"when": ["done:fight_c", "!extra:gate_c"], "at": at(S_C - 9, 0), "r": 14, "stuck": 60, "lines": B("It won't wait for us, and we're slow.")},
            {"when": ["extra:gate_c", "!extra:past_fog"], "at": at(FOG[0][0] + 4, 0), "r": 12, "stuck": 4, "lines": B("I know there are rocks here. I'd just like to see them.")},
            {"when": ["done:fight_e", "!extra:gate_e"], "at": at(S_E - 13, 0), "r": 14, "stuck": 40, "lines": B("Look at that. The mill's standing right behind our sail.")}]},
    ],
    "views": [],
    "lamps": [{"id": "stage", "name": "The Landing", "at": at(S0 - 6, 14.5), "wake": at(S0 - 4, 13)}, {"id": "weir", "name": "The Old Weir", "at": at(S_C + 1, 16.0), "wake": at(S_C, 13)},
              {"id": "camp", "name": "The Camp on the River", "at": at(S_END + 6, 14.5), "wake": at(S_END + 4, 13)}],
    "folk": folk, "litter": litter,
    "animals": [{"kind": "elephant", "at": shore(104, L, 7)}, {"kind": "kite", "at": at(130, 0), "up": -1}, {"kind": "kite", "at": at(470, 6), "up": -1}, {"kind": "peacock", "at": shore(208, L, 7)}, {"kind": "chital", "at": shore(262, RT, 8)},
                {"kind": "chital", "at": shore(266, RT, 9.5)}, {"kind": "macaque", "at": shore(88, RT, 7)}],
    "buildings": huts + [["hill_shrine", *at(isle[0] + 0.6, isle[1] - 0.6), 1.2, 0.55], ["mandapa_ruin", *shore(122, RT, 12), 2.6, 0.7], ["lamp_tower", *shore(S0 + 16, RT, 9), 0.6, 0.9], ["shrine_carved", *shore(206, RT, 11), 2.0, 0.9],
                  ["pillar_carved", *shore(284, L, 6), 0.4, 1.0], ["pillar_carved", *shore(291, L, 7), 0.4, 0.8], ["elephant_stone", *shore(452, RT, 8), 4.0, 0.9], ["lamp_tower", *shore(S_END - 14, RT, 9), 0.6, 1.0]],
    "tasks": [
        {"type": "talk", "id": "t_boat", "title": "The Grandmother's Boat", "goal": "Speak with the boatwoman", "area": [*at(S0, 11), 7], "main": True, "say": "grandmother"},
        {"type": "solve", "id": "get_in", "title": "The Grandmother's Boat", "goal": "Get in the boat", "area": [*at(S0, 5), 6], "entry": at(S0, 12), "main": True, "after": "t_boat"},
        {"type": "solve", "id": "wind_given", "title": "Vayu", "goal": "Hold out your hand to the wind", "area": [*at(S_WIND, 0), 9], "entry": at(S0, 12), "main": True, "after": "get_in"},
        {"type": "solve", "id": "first_chain", "title": "The Chain", "goal": "Get the boat past the chain", "area": [*at(S_A, 0), 12], "entry": at(S_A, 8), "main": True, "after": "wind_given"},
        {"type": "fight", "id": "fight_c", "title": "The Old Weir", "goal": "Drive the outlaws off the old weir", "area": [*at(S_C - 2, 0), 18], "entry": at(S_C, 9), "main": True, "after": "first_chain", "guards": [
            foe("archer", S_C + 1, -12), foe("shield", S_C - 1.5, 12.5), foe("warrior", S_C + 1.5, 16.5), foe("scout", S_C - 1.5, 8.5), foe("warrior", S_C + 0.5, 10.5), foe("shield", S_C, 14.5)]},
        {"type": "solve", "id": "two_mills", "title": "Two Mills", "goal": "Get the boat past the old weir", "area": [*at(S_C, 0), 12], "entry": at(S_C, 9), "main": True, "after": "fight_c"},
        {"type": "solve", "id": "fog_", "title": "The Fog", "goal": "Find a way through the fog", "area": [*at(FOG[0][0] + 8, 0), 12], "entry": at(S_C, 9), "main": True, "after": "two_mills"},
        {"type": "fight", "id": "fight_e", "title": "The Lower Weir", "goal": "Drive the outlaws off the lower weir", "area": [*at(S_E - 2, 0), 18], "entry": at(S_E, 9), "main": True, "after": "fog_", "guards": [
            foe("captain", S_E, 9, health=1.5), foe("warrior", S_E - 0.5, 12.5), foe("shield", S_E - 1.5, 7), foe("archer", S_E + 2, -13), foe("stalker", S_E + 1.5, 14), foe("warrior", S_E + 2, 11), foe("shield", S_E - 1, -12.5)]},
        {"type": "solve", "id": "one_line", "title": "One Wind", "goal": "Get the boat past the lower weir", "area": [*at(S_E, 0), 12], "entry": at(S_E, 9), "main": True, "after": "fight_e"},
        {"type": "solve", "id": "narrows", "title": "The Last Narrows", "goal": "Get the boat through the last narrows", "area": [*at(S_F, 0), 14], "entry": at(S_F, 8.6), "main": True, "after": "one_line"},
        {"type": "solve", "id": "landing", "title": "The Camp", "goal": "Bring the boat to the landing", "area": [*at(S_END, 4), 12], "entry": at(S_END, 12), "main": True, "after": "narrows"},
        {"type": "talk", "id": "t_end", "title": "The Camp", "goal": "Speak with the boatwoman", "area": [*at(S_END, 6), 12], "main": True, "after": "landing", "say": "landed"},
    ],
    "ending": {"title": "THE RIVER OF SAILS", "text": "All the tribes are in the camp now. Then the hill people send for help.", "page": "The River of Sails", "says": "All the tribes are in the camp now. Then the hill people send for help."},
}
story = {
    "about": d["name"], "cast": {},
    "talks": [
        {"id": "grandmother", "who": "boatwoman", "when": ["!said:grandmother"], "near": 13, "lines": [
            ["boatwoman", "Are you the one they've sent? I asked for wind."], ["angada", "I've brought some."], ["boatwoman", "Have you now? Then get in, and mind the baby."],
            ["angada", "Why don't you stay here, where it's safe? We only need people who can fight."],
            ["boatwoman", "The king asked for all the tribes. We've got forty people who can't fight, and every one of them has a pair of eyes. You're looking for somebody, aren't you?"]]},
        {"id": "landed", "who": "boatwoman", "when": ["done:landing", "!said:landed"], "near": 16, "lines": [
            ["boatwoman", "There. That's what it feels like. Your father never got the knack of it, by the way. He once carried this boat over the rapids by himself. We were all still sitting in it."]]},
    ],
}
if __name__ == "__main__":
    write(d, story)
