"""Four Months of Rain (chapter 3): slice/levels/rw_four_months.json. A valley that floods in four stages, the gift of the
lightning on the old gate, islands whose dead trees fall the way they lean, and the walk to Rama's cave.
    python3 tools/levels/rework/four_months.py"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import ch3_scenes as S
from kit import Level, shot, PRASRAVANA, KISHKINDHA

YAW = 220.6  # where the cave looks: down the path
L = Level("rw_four_months", 11, 3, "Four Months of Rain",
          [(0, 0, 6), (14, 10, 0), (26, 26, 5), (40, 34, 9), (44, 56, 0), (62, 58, 8), (80.4, 76.4, 0), (96, 92, 0), (124, 120, 9), (138, 129, 0), (150, 142, 5)],
          realm="hills", sky=("evening", "monsoon"), source="Valmiki's Ramayana, Kishkindha Kanda 27 and 28, and a side story",
          intro="For four months the rain falls, and no army can march. Rama waits in a cave on Prasravana hill.", goal="Go up to Rama's cave")
d = L.d
d["scatter_hills"] = False
d["silt"] = True
d["land"] = {"middle": [70, 70], "half": [104, 104]}
d["country"] = {"hills": 1, "places": [PRASRAVANA, KISHKINDHA]}
d["land_look"] = {"water": "none", "level": -0.4}
d["mounts"] = [{"at": [22, -58], "to": [184, 104], "wide": 17, "high": 30, "flat": 2, "step": 6, "rough": 1.0, "slick": True},
               {"at": [-58, 22], "to": [104, 184], "wide": 17, "high": 34, "flat": 2, "step": 6, "rough": 1.0, "slick": True}]
d["mounts"] += [{"at": [-66, 26], "to": [26, -66], "wide": 15, "high": 26, "flat": 2, "step": 6, "rough": 1.0, "slick": True}]
d["trail"] = [[0, 0, 14, 10, 2.2], [14, 10, 26, 26, 2.0], [26, 26, 34, 30, 2.0], [34, 30, 46, 40, 2.4], [40, 34, 44, 56, 1.8], [46, 40, 50, 48, 2.0], [50, 48, 56, 54, 2.0], [56, 54, 62, 58, 2.2],
              [124, 120, 138, 129, 2.0], [138, 129, 150, 142, 1.8]]
L.meadows = [[0, 0, 6], [40, 34, 10], [62, 58, 9], [124, 120, 11], [150, 142, 6]]

HOMES = [{"id": "mill", "at": [30, 76], "turn": 25, "deck": 0.7, "way": 0.1, "raft": [35.7, 73.3, 51.0, 69.7], "seat": [0, 0, 0]},
         {"id": "weaver", "at": [60, 100], "turn": -10, "deck": 2.2, "way": 1.7, "raft": [61.0, 93.9, 54.4, 75.0]},
         {"id": "shy", "at": [98, 53], "turn": 80, "deck": 4.6, "way": 4.0, "raft": [], "told": "You must be the shy one. That's all right. You don't have to talk. Just hold on tight."}]
del HOMES[0]["seat"]
d["extras"] = [
    {"do": "rain_valley", "id": "children", "at": [62, 58], "opens": ["children_done"], "lake": [33, 33, 138, 138, 41], "bed": -2.7, "levels": [-0.4, 1.2, 2.8, 4.4],
     "ways": [
         {"way": [[0, 0, 7], [14, 10, 7], [26, 26, 6], [31, 29, 3.2], [36, 31, 0.6]], "half": 5, "bank": 7},
         {"way": [[38, 33, 0.5], [44, 44, 0.4], [45, 56, 0.2]], "half": 9, "bank": 6},
         {"way": [[45, 39, 0.6], [49, 47, 4], [56, 54, 9]], "half": 3.4, "bank": 4, "ramp": True},
         {"way": [[62, 58, 9]], "half": 9.5, "bank": 5, "rough": 1.4},
         {"way": [[60, 60, 9], [54.5, 63, 7], [53, 70, 4.2], [55, 77, 1.7]], "half": 3.2, "bank": 4, "ramp": True},
         {"way": [[45.5, 69.8, 0.6], [53, 70, 4.2]], "half": 2.4, "bank": 3, "ramp": True},
         {"way": [[66, 55, 9], [72, 51.5, 6.4], [77.5, 52, 4]], "half": 3.0, "bank": 4, "ramp": True},
         {"way": [[80.4, 76.4, 6.2]], "half": 5, "bank": 3.5, "rough": 1.2},
         {"way": [[96, 92, 6.2]], "half": 5, "bank": 3.5, "rough": 1.2},
         {"way": [[111.5, 107.5, 6.4], [124, 120, 7.5]], "half": 5, "bank": 4, "rough": 1.2},
         {"way": [[124, 120, 7.5]], "half": 12, "bank": 6},
         {"way": [[124, 120, 7.5], [138, 129, 11.5], [150, 142, 16]], "half": 3.2, "bank": 6},
         {"way": [[152, 144.4, 16]], "half": 14, "bank": 7}],
     "homes": HOMES,
     "bridges": [{"a": [45, 63.5], "b": [33.6, 72.2], "y": 0.1, "half": 1.0},
                 {"a": [55, 76.5], "b": [58.2, 96], "y": 1.7, "half": 1.3, "stone": True},
                 {"a": [77, 52], "b": [94.2, 53], "y": 4.0, "half": 1.2, "stone": True}],
     "safe": [61, 57, 8], "low": 8.0, "puller": [57, 61],
     "rapids": [[66, 62, 112, 108, 14], [57, 138, 138, 57, 16]],
     "says": [["Old man", "One! Put him down by the fire, sir. The other two are still out there."], ["Old man", "Two! Only the little one now. She's in the house beyond the old water channel."], ["Old man", "One, two, three. That's all of them!"]]},
    {"do": "leaning_tree", "id": "alone", "at": [12.5, 5.0], "to": [19.5, 17.5], "alone": [4, 4, 5.5], "thick": 0.5},
    {"do": "leaning_tree", "id": "t_a", "at": [68.4, 64.4], "to": [79.4, 75.4], "thick": 0.55},
    {"do": "leaning_tree", "id": "t_b1", "at": [83.6, 79.2], "to": [94.6, 90.6], "thick": 0.55},
    {"do": "leaning_tree", "id": "t_b2", "at": [80.0, 80.4], "to": [73, 93], "lost": True, "thick": 0.5},
    {"do": "leaning_tree", "id": "t_c1", "at": [92.8, 88.9], "to": [84.5, 74.0], "lost": True, "thick": 0.5},
    {"do": "leaning_tree", "id": "t_c2", "at": [109.2, 105.0], "to": [98.0, 94.0], "thick": 0.55},
    {"do": "raised_mace", "id": "raised", "at": [138, 129], "area": [140, 133, 24], "from": ["done:puddles"], "to": ["done:the_cave"]},
    {"do": "rama_cave", "id": "cave", "at": [152, 144.4], "yaw": YAW},
]
PALACE = [160, -20]  # a roof terrace of the palace, only for the scene "The blankets": behind the hills, he never gets there
px, pz = PALACE
d["extras"].append({"do": "fort_ground", "id": "palace_roof", "bank": 1.0, "floors": [[px - 11, pz - 9, px + 9, pz + 9, 16]], "slabs": [[px - 10.6, pz - 8.6, px + 8.6, pz + 8.6]],
                    "fronts": [[px - 11, pz - 9, px - 11, pz + 9, 4, 16], [px + 9, pz - 9, px + 9, pz + 9, 4, 16], [px - 11, pz - 9, px + 9, pz - 9, 4, 16], [px - 11, pz + 9, px + 9, pz + 9, 4, 16]],
                    "rails": [[px + 8.6, pz - 8.6, px + 8.6, pz + 8.6, 16], [px - 10.6, pz - 8.6, px + 8.6, pz - 8.6, 16], [px - 10.6, pz + 8.6, px + 8.6, pz + 8.6, 16]]})
d["limits"] = [{"at": [89, 85], "half": [32, 14], "yaw": 45, "off": ["double", "trees"], "why": "The storm presses you down here", "when": ["extra:children"], "until": ["done:across"]}]
d["keeps"] = [{"id": "island1", "at": [80.4, 76.4]}, {"id": "island2", "at": [96, 92]}, {"id": "ridge", "at": [124, 120]}, {"id": "gift", "at": [150, 142]}]
d["buildings"] = [["balance_gate_worn", 62, 58, 0.78, 1.3], ["hill_shrine", 37, 25, 0.6, 0.7], ["pillared_hall", px - 5.5, pz + 0.5, 90, 1, {"bays": [2, 1], "high": 4.0}]]
d["ponds"] = [[120, 118, 3.4, 0.35], [126, 123, 3.6, 0.35], [125, 114, 3.0, 0.35], [119, 124.5, 2.6, 0.3]]
for i, (x, z) in enumerate(((0, 0), (62, 58), (124, 120))):
    L.lamp(("road", "high", "ridge")[i], ("The Rain Road", "High Ground", "The Ridge")[i], (0, 5, 8)[i], (-3, 3, 7)[i], (3, 7, -5)[i])

cast, shots = S.grass()
L.scene("grass", "The blade of grass", 0, cast, shots, goal="Lanka", r=30, set="ashoka_grove:day")
cast, shots = S.blankets()
L.scene("blankets", "The blankets", 0, cast, shots, goal="The palace of Kishkindha", r=30, back=[0, 0])
d["tasks"][-1]["at"] = PALACE
L.step("reach", "way_up", "The Rain Road", 2, "Go up to Rama's cave", r=5)
L.stand("elder", 2, 3.5, 1.5)
L.talk("help", "elder", 2, [
    ("elder", "Is anybody there? Please! The river's in the houses!"),
    ("elder", "The children were in the far houses, and I can't get to them. I can't swim."),
    ("angada", "How many are there?"),
    ("elder", "Three. The little one won't answer when you call her. She's shy."),
], title="The water rises", place=False, calls="Is anybody there? Please!", stay=False, goal="Hear what the old man wants")
L.fight("looters", "Thieves in the rain", 3, "warrior scout warrior", "Drive the looters out of the village")
L.step("solve", "children_done", "The far houses", 5, "Bring the three children to the high ground", r=60)
L.stand("elder", 5, -1.2, 1.0, face=(44, 56))
L.talk("three", "elder", 5, [
    ("elder", "One, two, three. That's all of them. That's all of them! Where were you going in this weather, sir?"),
    ("angada", "Up to the cave."),
    ("elder", "To Rama? Then you'll be in good hands. I met him on the hill last week, and he carried my wood for me."),
    ("elder", "But there are men with axes up on the ridge. They've been asking everybody where his cave is, and they wouldn't say who's paying them."),
    ("angada", "Then I'll go over the ridge. Is there still a road?"),
    ("elder", "It's under water. Climb the old gate, you can see from up there what's still dry."),
], title="One, two, three", place=False, goal="Speak with the old man")
L.step("reach", "roof", "Alone in the rain", 5, "Climb the old gate and look for a dry way", up=6.0, area=[62, 58, 7], entry=[56, 54])
cast, shots = S.grandfather(9.1)
L.scene("grandfather", "His grandfather", 5, cast, shots, turn=45, r=9, goal="Call out to the sky", gives="indra")
L.step("reach", "across", "The islands", 8, "Get across to the ridge", area=[113, 109, 5], entry=[62, 66])
L.fight("puddles", "Storm on the ridge", 8, "warrior scout warrior warrior archer warrior brute", "Drive the outlaws off the ridge")
L.step("reach", "path", "The path to the cave", 9, "Go up to the cave", r=5)
cast, shots = S.cave()
L.scene("the_cave", "The cave", 10, cast, shots, turn=YAW, goal="Go up to the cave", area=[142.5, 133.4, 4.5])
d["tasks"][-1]["at"] = [152, 144.4]
L.ending("The Rain Hill", "That night he sleeps in the cave of the man he came to kill.", kicker="Four Months of Rain")
L.write()
