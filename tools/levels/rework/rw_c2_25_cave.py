"""The Lightless Cave, new from scratch (30 December). One idea: one light, and more than one who needs it.
The way: a ledge before sunrise, then down, hall under hall, always towards the camera or across the picture.
Plan: docs/plans/chapters-5-6.md, 4."""
from kit6 import *

rooms, ways, pits, rows, items, deco = [], [], [], [], [], []

# 0. the ledge before the cave, open towards the camera
rooms += [room(-60, 17, 10, 9, 40)]
pits += [room(-60, 9.5, 14, 3.5, 24)]
items += kerbs(-60, 9.5, 10, 3.5, 0.18, "f")
items += [item("arch", -48.6, 20, RIGHT, wide=4.2, tall=4.4), item("bowl", -51, 24.6, 0, big=0.75), item("bowl", -51, 15.6, 0, big=0.75),
          item("spires", -68, 23, many=6, tall=3.2, r=1.8)]
# 1. the first dark: a small gap, everybody can follow the light he carries
ways += [way((-51, 20, 40, 3), (-46, 20, 40, 2.8), (-37, 20, 37, 3.2))]
rooms += [room(-27, 20, 11, 8, 37)]
pits += [room(-26, 20, 3.4, 13, 22)]
rows += [row(-28.3, 20, -23.7, 20, 37.0, 14, 2.3)]
items += kerbs(-26, 20, 3.4, 8)
items += [item("spires", -34, 26, many=5, tall=3.6, r=1.6), item("spires", -19, 13.6, many=5, tall=2.6, r=1.4), item("pillar", -32.2, 24.6, tall=6.2),
          item("pillar", -19.9, 24.6, tall=6.2)]
# 2. the wide gap: the light has to stay in the middle
ways += [way((-18, 20, 37), (-9, 15, 33, 3))]
rooms += [room(4, 14, 14, 9, 33)]
pits += [room(4, 14, 6.6, 14, 17)]
rows += [row(-1.0, 14, 9.0, 14, 33.0, 15, 2.5)]
items += kerbs(4, 14, 6.6, 9)
items += [item("pillar", -5.4, 19.0, tall=6.6), item("pillar", 13.3, 19.0, tall=6.6),
          item("spires", -7, 8, many=4, tall=2.2, r=1.3), item("spires", 15, 20.5, many=5, tall=3.4, r=1.5)]
# 3. the shaft of eyes
ways += [way((17, 14, 33, 3), (21, 14, 32, 2.6), (27, 13, 30, 3))]
rooms += [room(35, 12, 9.5, 10, 30), room(37, 26.6, 5.0, 3.6, 37)]
items += [item("spires", 28, 19.5, many=5, tall=4.2, r=1.5), item("spires", 41.6, 4.2, many=5, tall=2.4, r=1.6),
          item("pillar", 31.4, 21.0, tall=7.2), item("pillar", 42.6, 21.0, tall=7.2),
          item("figure", 40.6, 28.2, who="jambavan", clip="Idle", big=1.35, bronze=False)]
items += kerbs(37, 26.6, 5.0, 3.6, 0.2, "n", 8.0)
# 4. down and round, towards the camera
ways += [way((44, 11, 30, 3), (50, 9, 29), (52, 1, 26.5), (50, -7, 23), (44, -13, 19.5), (38, -14, 18, 3))]
rooms += [room(25, -14, 13.5, 10, 18), room(33, -2.6, 4.2, 2.6, 18)]
items += [item("hands", 33, -0.6, size=[7.6, 2.8]), item("lotus_floor", 18, -14, 0, r=2.7),
          item("spires", 36, -21, many=5, tall=2.4, r=1.6), item("spires", 23, -5.6, many=6, tall=3.8, r=1.5), item("pillar", 14.6, -9.0, tall=6.4),
          item("pillar", 21.6, -8.0, tall=6.4)]
# 5. two gaps and an island where something lives
ways += [way((13, -14, 18, 2.8), (6, -16, 15.5, 3), (1, -17, 14, 3.4))]
rooms += [room(-13, -18, 17, 9, 14)]
pits += [room(-3.2, -18, 6.0, 15, -2), room(-22.8, -18, 6.0, 15, -2)]
rows += [row(1.3, -18, -7.7, -18, 14.0, 15, 2.25), row(-18.3, -18, -27.3, -18, 14.0, 15, 2.25)]
items += kerbs(-3.2, -18, 6.0, 9) + kerbs(-22.8, -18, 6.0, 9)
items += [item("pillar", -11.8, -11.8, tall=6.4), item("pillar", -14.2, -11.8, tall=6.4), item("spires", -13, -24.6, many=5, tall=2.0, r=1.3)]
# 6. the narrow way (low camera), then the long hall and a golden light
ways += [way((-29, -18, 14, 2.6), (-35, -18, 13.2, 1.9), (-46, -18, 9, 1.9), (-50, -18, 8, 3))]
rooms += [room(-65, -18, 16, 10.5, 8)]
for u in (-53, -61, -69, -77):
    items += [item("pillar", u, -9.6, tall=7.0, thick=0.62)]
for u in (-57, -73):
    items += [item("panel", u, -7.8, size=[5.4, 4.6, 0.7], carve="sun")]
items += [item("bowl", -53.5, -26, 0, big=0.8), item("spires", -66, -27, many=5, tall=1.8, r=1.6), item("lotus_floor", -65, -18, 0, r=3.4)]
ways += [way((-80, -18, 8, 3.2), (-86, -18, 7, 3), (-93, -18, 6, 3.4))]
items += [item("arch", -82.4, -18, LEFT, wide=4.4, tall=4.6, gold=1.0, real=1.0)]


for w in [  # the old processional way of the temple, worn, from hall to hall
        [(-54, 20), (-47, 20), (-37.5, 20), (-31.6, 20)], [(-20.4, 20), (-17.5, 19.8), (-9, 15), (-4.8, 14)], [(12.8, 14), (19.8, 14)], [(22.2, 13.9), (27, 13), (31, 11.6), (43, 11)],
        [(46, 10.6), (50, 9), (52, 1), (50, -7), (44, -13), (38, -14), (21.6, -14)], [(10.4, -14.6), (6, -16), (4.8, -17.6)], [(-29.4, -18), (-61, -18)], [(-69, -18), (-81, -18)], [(-84, -18), (-94, -18)]]:
    items.append({"k": "paving", "at": p(*w[0]), "way": [p(*q) for q in w]})

for x in pits:
    items.append({"k": "deep_water", "up": 8, "at": x[:2], "turn": 45, "size": [x[2] * 2 + 2, x[3] * 2 + 2]})


def dem(kind, u, v, **more):
    return {"kind": kind, "at": p(u, v), **more}


def solve(id_, goal, u, v, r=9, after="", **more):
    return {"type": "solve", "id": id_, "title": "", "goal": goal, "area": [*p(u, v), r], "entry": p(u, v), "main": True, "after": after, **more}


def walk_talk(id_, u, v, lines, after, goal, r=7, main=True):
    return {"type": "talk", "id": id_, "title": "", "goal": goal, "area": [*p(u, v), r], "entry": p(u, v), "main": main, "after": after, "lines": lines}


extras = [
    {"do": "halls", "id": "halls", "rooms": rooms, "ways": ways, "pits": pits, "wall": 15},
    {"do": "small_sun", "id": "sun", "rows": rows},
    {"do": "last_water", "id": "water", "at": p(-60, 15), "after": ["done:t_wet"], "yaw": AWAY, "opens": ["s_water"], "r": 5},
    {"do": "flag", "id": "sun_up"}, {"do": "flag", "id": "inside", "near": [*p(-43, 20), 4.5]},
    {"do": "flag", "id": "over1", "opens": ["s_over1"]}, {"do": "flag", "id": "over2", "opens": ["s_over2"]},
    {"do": "flag", "id": "up_there", "when": ["piece:chain"], "opens": ["s_up"]},
    {"do": "flag", "id": "stone_down"}, {"do": "flag", "id": "over4", "opens": ["s_over4"]}, {"do": "flag", "id": "over5", "opens": ["s_over5"]},
    {"do": "temple_door", "id": "d2", "at": p(21, 14), "yaw": RIGHT, "push": "over2"},
    {"do": "temple_door", "id": "d3", "at": p(44.4, 11), "yaw": RIGHT, "when": ["extra:up_there"]},
    {"do": "temple_door", "id": "d4", "at": p(11.8, -14), "yaw": LEFT, "when": ["extra:stone_down"], "falls": True, "keep": "over4", "wide": 3.6, "gold": 0.7},
    {"do": "dark_ones", "id": "dark",
     "walls": [{"id": "eyes", "at": p(37, 21.2), "yaw": FACE, "low": 0, "high": 9.2, "zone": [*p(35, 12), 12.5]}],
     "lures": [{"id": "heavy", "at": p(27, -17), "zone": [*p(24, -14), 13], "plate": [*p(18, -14), 2.7], "opens": "stone_down"}]},
    {"do": "party", "id": "party", "when": ["extra:water"], "way": [
        p(-66, 18), p(-60, 19), p(-52, 20), p(-46, 20), p(-37, 20), p(-30.2, 20), {"row": 0, "says": ["nila", "I'm not stepping on that until I can see where it ends."]},
        p(-21.8, 20), p(-20.6, 20), {"flag": "over1"}, p(-18, 20), p(-9, 15), p(-6, 14),
        p(-3.4, 14), {"row": 1, "says": ["jambavan", "It is dark at the far end, Angada. We can't all fit under your arm."]}, p(11.4, 14), p(11.8, 14), {"flag": "over2"}, p(19.4, 14), {"stop": "d2"}, p(23, 13.7), p(27, 13), p(31, 11),
        p(41, 11), {"stop": "d3"}, p(46, 11), p(50, 9), p(52, 1), p(50, -7), p(44, -13), p(38, -14), p(33, -14), p(27, -12), p(22.4, -14), {"stop": "stone_down", "through": "d4"},
        p(15, -14), p(10.2, -14.7), {"flag": "over4"}, p(8.4, -15.3), p(5, -16.4), p(3.6, -18), {"row": 2}, p(-10, -18), p(-16.0, -18), {"row": 3}, p(-29.6, -18), p(-31, -18), {"flag": "over5"},
        p(-35, -18), p(-46, -18), p(-50, -18), p(-53, -18), {"stop": "hall_free"}, p(-80, -18), p(-90, -18)]},
    {"do": "flag", "id": "hall_free", "when": ["done:hall"]},
    {"do": "ornaments", "id": "deco", "items": items, "gold": 0.28, "tint": [0.50, 0.45, 0.40], "worms": 600, "roots": 90},
]
write({
    "id": "rw_c2_25_cave", "name": "The Lightless Cave",
    "intro": "They are dying of thirst again. A bird flew out of the hill this morning, and its wings were wet.",
    "goal": "Find water in the dark", "source": "Valmiki's Ramayana, Kishkindha Kanda 50; Surya's gift and the wall of hands are ours",
    "seed": 125, "mix": False, "realm": "cave", "start": p(-64, 16),
    "land": land([(-94, -29), (54, -29), (54, 31), (-72, 31)], 12),
    "trail": [[*p(-60, 17), *p(-46, 20), 3], [*p(-46, 20), *p(-18, 20), 5], [*p(-18, 20), *p(30, 13), 5], [*p(30, 13), *p(44, 11), 6], [*p(44, 11), *p(52, 1), 3], [*p(52, 1), *p(38, -14), 3], [*p(38, -14), *p(12, -14), 7], [*p(12, -14), *p(-30, -18), 6], [*p(-30, -18), *p(-50, -18), 3], [*p(-50, -18), *p(-80, -18), 8], [*p(-80, -18), *p(-93, -18), 3]],
    "sky": {"time": "before_dawn", "weather": "clear", "changes": [{"after": "sun_up", "time": "sunrise"}, {"after": "s_over1", "time": "lightless"}, {"after": "inside", "time": "lightless"}]},
    "grown": {"surya": 1}, "extras": extras,
    "pieces": [{"kind": "lever", "id": "chain", "at": p(34.6, 27), "yaw": FACE, "stay": 0}],
    "lamps": [{"id": "rw_mouth", "name": "The Mouth of the Cave", "at": p(-55.5, 23.6), "wake": p(-56, 18.5)},
              {"id": "rw_eyes", "name": "The Shaft of Eyes", "at": p(28.6, 8), "wake": p(30, 9)},
              {"id": "rw_stone", "name": "The Hall of the Heavy Stone", "at": p(37.4, -18), "wake": p(36, -16)},
              {"id": "rw_long", "name": "Before the Long Hall", "at": p(-51.6, -14.6), "wake": p(-51.5, -17)}],
    "views": [{"look": "behind", "at": p(-40, -18), "half": [5, 9.5], "yaw": LEFT, "shows": 15, "tilt": 18, "high": 2.0, "line": False, "follow": True, "cut": False}],
    "limits": [{"off": ["climb"], "why": "The rock is wet and smooth here"}],
    "keeps": [{"id": "d2", "at": p(24, 13.5)}, {"id": "ledge", "at": p(37, 27.6)}, {"id": "d3", "at": p(50, 9)}, {"id": "d4", "at": p(8, -15.4)}],
    "tasks": [
        walk_talk("t_wet", -60, 17, [["hanuman", "Look at those birds. Their wings are wet.", 4], ["nila", "Then there's water in there. What are we waiting for?", 4], ["hanuman", "For somebody who can see in the dark.", 4], ["angada", "We'll hold hands. I'll go first.", 4], ["jambavan", "I've got you. Go on.", 3.5]], "", "Look into the hill"),
        solve("s_water", "Offer the last water to the rising sun", -60, 15, after="t_wet"),
        solve("s_over1", "Go down into the dark together", -27, 20, after="s_water"),
        solve("s_over2", "Bring everybody across", 4, 14, 14, after="s_over1"),
        solve("s_up", "Find a way on for the others", 35, 12, after="s_over2"),
        walk_talk("t_who", 51, 0, [["angada", "It was you who brought Rama to my uncle.", 4], ["hanuman", "Yes. I carried him up the hill, and Lakshmana too.", 4.5], ["angada", "If you hadn't, my father would be alive.", 4], ["hanuman", "Yes.", 5], ["angada", "Is that all you've got to say?", 4],
                  ["hanuman", "I had been sent to find out whether they were enemies.", 4.5], ["hanuman", "I met two men who had walked through half the land, looking for a woman.", 6.5],
                  ["hanuman", "They were tired to death, and they still spoke politely to a stranger. I thought: whatever I was born for, it is this.", 7], ["angada", "How could you know that? You'd only just met him.", 4.5], ["hanuman", "I have asked myself that. I do not think that I decided it. I only knew.", 6]], "s_up", "Go on down", 16),
        solve("s_over4", "Bring everybody through the stone gate", 24, -14, 14, after="s_up"),
        solve("s_over5", "Bring everybody across", -13, -18, 18, after="s_over4", guards=[dem("ghoul", -12, -15), dem("ghoul", -14, -21)]),
        {"type": "fight", "id": "hall", "title": "The Long Hall", "goal": "Clear the long hall", "area": [*p(-65, -18), 14], "entry": p(-51.5, -18), "main": True, "after": "s_over5",
         "guards": [dem("ghoul", -60, -13), dem("ghoul", -60, -23), dem("ghoul", -66, -18), dem("ghoul", -70, -12), dem("ghoul", -70, -24), dem("ghoul", -75, -16), dem("ghoul", -76, -21)]},
        {"type": "reach", "id": "gold", "title": "", "goal": "Go towards the golden light", "area": [*p(-90, -18), 3.4], "entry": p(-79, -18), "main": True, "after": "hall"},
    ],
    "ending": {"title": "A GOLDEN LIGHT", "text": "It is not the sun. It comes from trees.", "page": "A Golden Light", "kicker": "The Lightless Cave", "says": "It is not the sun. It comes from trees."},
    "places": [{"id": "start", "name": "Before the cave", "what": "Before sunrise, with one mouthful of water left."}],
})
