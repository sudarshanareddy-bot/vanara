"""Two small test grounds for chapter 7: the fire's three steps on a cliff, and a 60 m mountain by the open sea.
   python3 tools/levels/rework/tests_ch7.py      (not in the journey: chapter -1)"""
import json, os
OUT = os.path.join(os.path.dirname(__file__), "../../../slice/levels")


def write(d):
    with open(os.path.join(OUT, d["id"] + ".json"), "w") as f:
        json.dump(d, f, indent=1)


SEA = {"water": "sea", "level": -1.9, "bed": -7.0, "deep": [0.01, 0.055, 0.085], "shallow": [0.05, 0.2, 0.2], "side": "x"}
EDGE = 30  # the water begins near this x

bowls, lines, stacks, views, watch = [], [], [], [], []


def far_bowl(id_, x, z, **k):
    stacks.append([x, z, 3.2, 5.0])
    bowls.append({"id": id_, "at": [x, z], "look": "beacon", **k})


def look(z, half=13):
    views.append({"look": "behind", "at": [15, z], "half": [half, 9], "yaw": 90, "shows": 26, "tilt": 24, "high": 2.6, "secs": 1.6})


# a: one line, one bowl
far_bowl("a", 60, 20)
lines.append({"id": "la", "to": "a", "way": [[21, 20, 1.1], [30, 20, 2.2], [42, 21, 4.4], [60, 20, 0]]})
look(20)
# b: a wet stretch, and a heap of driftwood beside it
far_bowl("b", 60, 60)
bowls.append({"id": "heap", "at": [22, 57], "look": "brush", "secs": 20, "dries": ["lb"]})
lines.append({"id": "lb", "to": "b", "way": [[17, 62, 1.1], [23, 59, 1.4], [31, 60, 2.2], [43, 60, 4.4], [60, 60, 0]], "wet": [4, 9]})
look(60)
# c: a long one and a short one
far_bowl("c1", 62, 92)
far_bowl("c2", 50, 108)
lines.append({"id": "lc1", "to": "c1", "way": [[15, 114, 1.1], [15, 100, 1.1], [20, 92, 1.1], [31, 91, 2.2], [45, 92, 4.4], [62, 92, 0]]})
lines.append({"id": "lc2", "to": "c2", "way": [[21, 108, 1.1], [33, 108, 2.4], [50, 108, 0]]})
look(103, 17)
# d, second step: one bowl has a line, the other has none
far_bowl("d1", 48, 144)
far_bowl("d2", 58, 156)
lines.append({"id": "ld", "to": "d1", "way": [[21, 144, 1.1], [33, 144, 2.4], [48, 144, 0]]})
look(150, 15)
# e, third step: watchmen on the sand
for i, z in enumerate((186, 190, 194)):
    watch.append({"id": "w%d" % i, "at": [24, z], "yaw": 90, "look": ("runner", "chapala", "runner")[i]})
bowls.append({"id": "land", "at": [15, 190], "look": "hearth", "secs": 0, "lit": True})
look(190, 14)

D = {
    "format": 1, "id": "test_fires", "name": "Test: fire", "intro": "", "chapter": -1, "seed": 11, "realm": "shore", "gift": "agni", "powers": ["agni"],
    "land": {"middle": [-6, 100], "half": [EDGE + 6, 125]}, "land_look": SEA, "sky": {"time": "dusk", "weather": "clear"},
    "start": [12, 4], "trail": [[14, 0, 14, 205, 4.5]],
    "mounts": [{"at": [8, -30], "to": [8, 160], "wide": 24, "high": 7, "flat": 15, "step": 0, "rough": 0.6}],
    "stacks": stacks, "views": views, "country": {"hills": 1.0},
    "extras": [
        {"do": "fires", "id": "f1", "at": [0, 0], "bowls": bowls, "lines": lines, "all": ["c1", "c2"]},
        {"do": "shadows", "id": "sh", "at": [0, 0], "watch": watch, "dusk": 90, "long": 9},
        {"do": "undertow", "id": "u", "at": [0, 0]}],
    "tasks": [{"type": "reach", "id": "end", "title": "The end", "goal": "Go on", "area": [14, 204, 4], "main": True}],
}
write(D)

# ---------------------------------------------------------------- Mahendra beside the open sea
way = [[4, 0, 0.6, 4], [10, 18, 3, 3.2], [2, 34, 9, 3], [14, 46, 15, 3], [4, 60, 21, 3], [16, 72, 27, 5], [6, 88, 34, 3], [18, 100, 41, 3], [10, 114, 48, 3], [22, 124, 54, 3], [26, 136, 60, 7]]
write({
    "format": 1, "id": "test_mahendra", "name": "Test: Mahendra", "intro": "", "chapter": -1, "seed": 5, "realm": "shore",
    "land": {"middle": [6, 80], "half": [64, 110]}, "land_look": SEA, "sky": {"time": "morning", "weather": "clear"},
    "start": [4, 0], "trail": [[a[0], a[1], b[0], b[1], 2.4] for a, b in zip(way, way[1:])],
    "mounts": [{"at": [26, 136], "wide": 56, "high": 60, "flat": 8, "step": 6.5}, {"at": [12, 60], "to": [20, 110], "wide": 44, "high": 34, "flat": 5, "step": 6.5}, {"at": [-34, 90], "to": [-40, 150], "wide": 30, "high": 24, "flat": 3, "step": 6}],
    "climbs": [{"way": way, "bank": 2.0}],
    "views": [{"look": "behind", "at": [26, 136], "half": [9, 9], "yaw": 90, "shows": 20, "tilt": 12, "high": 2.6, "secs": 1.6}],
    "stacks": [[92, 60, 5, 6], [104, 84, 4, 9], [96, 30, 3, 3]],
    "tasks": [{"type": "reach", "id": "top", "title": "The top", "goal": "Climb to the top", "area": [26, 136, 5], "main": True}], "extras": [{"do": "undertow", "id": "u", "at": [0, 0]}]})
