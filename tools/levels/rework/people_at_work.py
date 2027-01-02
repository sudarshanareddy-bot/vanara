"""People with something to do, and hunters and robbers busy with their own work until they notice Angada, in
Fire in the Sacred Grove and The Hall of Two Doors (Reddy, 2 January). Runs over the finished level files, any number of times.
Run: python3 tools/levels/rework/people_at_work.py"""
import json, math, os
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../..")


def to(a, b): return round(math.degrees(math.atan2(b[0] - a[0], b[1] - a[1])), 0)  # the yaw with which one at a looks at b


def dump(v, deep=0):
    """Small things on one line, as the file was written by hand."""
    flat, pad = json.dumps(v, ensure_ascii=False), "\t" * (deep + 1)
    if isinstance(v, dict) and v and (deep < 1 or len(flat) > 240):
        return "{\n" + ",\n".join(pad + json.dumps(k) + ": " + dump(x, deep + 1) for k, x in v.items()) + "\n" + "\t" * deep + "}"
    if isinstance(v, list) and any(isinstance(x, (dict, list)) for x in v):
        return "[\n" + ",\n".join(pad + dump(x, deep + 1) for x in v) + "\n" + "\t" * deep + "]"
    return flat


def change(level, people, busy):
    path = os.path.join(ROOT, "slice/levels", level + ".json")
    was = open(path).read()
    d = json.loads(was)
    d["extras"] = [e for e in d["extras"] if e.get("id") != "people"] + [{"do": "doings", "id": "people", "people": people}]
    for t in d["tasks"]:
        for i, how in busy.get(t["id"], {}).items():
            t["guards"][i].update(how)
    text = dump(d) if was.startswith("{\n\t") else json.dumps(d, ensure_ascii=False, indent=1)
    open(path, "w").write(text + ("\n" if was.endswith("\n") else ""))
    print(level, len(people), "people,", sum(len(b) for b in busy.values()), "busy foes")


KNEEL, CHOP = "Fixing_Kneeling", "TreeChopping"
hurt, nurse = (-6.4, 9.2), (-5.2, 9.9)
change("rw_fire_grove", [
    # who got away from the hunters: a hurt forester, and a woman who binds his arm
    {"who": "hillman1", "at": hurt, "yaw": 70, "when": ["done:tree", "!done:rows"], "sees": "", "does": [{"clip": "Wounded", "secs": [20, 30]}]},
    {"who": "mother", "at": nurse, "yaw": to(nurse, hurt), "when": ["done:tree", "!done:rows"], "does": [{"clip": KNEEL, "secs": [7, 11], "yaw": to(nurse, hurt), "rate": 0.7}, {"clip": "Knees_Hold", "secs": [3, 5]}]},
    # the road is free: two foresters beat out what still glows in the grass
    {"who": "hillman2", "at": [-6.2, 42.5], "has": "sapling", "when": ["done:road", "!done:rows"], "does": [{"clip": CHOP, "secs": [4, 6], "yaw": 300, "bits": "dust", "sound": ["step", 1.3, 0.7]}, {"go": [-8.2, 46.0]}, {"clip": CHOP, "secs": [4, 6], "yaw": 40, "bits": "dust"}, {"clip": "Idle", "secs": [2, 4]}, {"home": True}]},
    {"who": "scout", "at": [6.4, 41.5], "has": "sapling", "when": ["done:road", "!done:rows"], "does": [{"clip": CHOP, "secs": [5, 7], "yaw": 80, "bits": "dust"}, {"go": [7.6, 45.5], "run": True}, {"clip": CHOP, "secs": [5, 7], "yaw": 20, "bits": "dust"}, {"home": True}]},
    # the fire is out: they plant the grove again
    {"who": "maid1", "at": [-8.0, 61.5], "when": ["done:rows"], "does": [{"clip": "Farm_PlantSeed", "secs": [6, 9], "yaw": 270}, {"go": [-10.5, 64.0]}, {"clip": "Farm_PlantSeed", "secs": [6, 9], "yaw": 250}, {"clip": "Idle", "secs": [2, 4]}, {"home": True}]},
    {"who": "hillman2", "at": [-6.0, 65.0], "has": "oil_jug", "when": ["done:rows"], "does": [{"clip": "Farm_Watering", "secs": [5, 8], "yaw": 200, "bits": "water"}, {"go": [-8.5, 75.5]}, {"clip": "Farm_Watering", "secs": [5, 8], "yaw": 250, "bits": "water"}, {"home": True}]},
    {"who": "child", "at": [-5.0, 74.0], "when": ["done:rows"], "sees": "Talk", "does": [{"clip": "Idle", "secs": [2, 3]}, {"go": [-8.0, 63.5], "run": True}, {"clip": KNEEL, "secs": [4, 6], "yaw": 280}, {"home": True, "run": True}]},
    # thanks at the old shrine
    {"who": "maid2", "at": [7.0, 103.6], "yaw": to((7.0, 103.6), (4, 107)), "when": ["lamp:shrine"], "sees": "", "does": [{"clip": "Knees_Pray", "secs": [12, 18], "yaw": to((7.0, 103.6), (4, 107))}]},
    # the freed scouts catch their breath
    {"who": "scout", "at": [-23.5, 101.0], "yaw": 60, "when": ["done:watchers", "!done:gate"], "sees": "", "does": [{"clip": "Sit", "secs": [20, 30]}]},
    {"who": "messenger", "at": [-22.0, 99.6], "yaw": 330, "when": ["done:watchers", "!done:gate"], "does": [{"clip": KNEEL, "secs": [6, 9], "yaw": 320, "rate": 0.7}, {"clip": "Idle", "secs": [4, 6]}]},
], {
    "road": {0: {"at": [-5.4, 32.2], "does": CHOP, "looks": [to((-5.4, 32.2), (-7, 33))]}, 1: {"does": KNEEL, "looks": [200]}},
    "torches": {1: {"does": KNEEL, "looks": [180]}},
    "lane_post": {1: {"does": KNEEL, "looks": [230]}},
    "gate": {0: {"does": KNEEL, "looks": [300]}, 4: {"at": [-8.0, 162.0], "does": CHOP, "looks": [to((-8.0, 162.0), (-10, 163))]}},
})

pray = (3.4, 22.6)
change("rw_two_doors", [
    # they hide from the robbers, and come out when the road is free
    {"who": "maid1", "at": [-7.4, 11.4], "yaw": 20, "when": ["!done:watch"], "sees": "", "does": [{"clip": "Crouch_Idle", "secs": [20, 30]}]},
    {"who": "child", "at": [-7.9, 10.3], "yaw": 30, "when": ["!done:watch"], "sees": "", "does": [{"clip": "Crouch_Idle", "secs": [20, 30]}]},
    {"who": "maid1", "at": [-7.4, 11.4], "yaw": 20, "once": True, "when": ["done:watch"], "sees": "", "does": [{"clip": "Idle", "secs": [1.5, 2.5]}, {"go": [-3.0, 16.0]}, {"go": list(pray)}, {"clip": "Knees_Pray", "secs": [30, 40], "yaw": to(pray, (0, 27))}]},
    {"who": "child", "at": [-7.9, 10.3], "yaw": 30, "when": ["done:watch"], "sees": "Talk", "does": [{"go": [-3.6, 15.0], "run": True}, {"clip": "Idle", "secs": [2, 4]}, {"go": [3.0, 18.0], "run": True}, {"clip": "Clap", "secs": [2, 3]}, {"go": [-3.0, 19.5], "run": True}, {"clip": "Idle", "secs": [3, 5], "yaw": 20}]},
    # one lays flowers at the first lamp
    {"who": "maid2", "at": [6.0, 3.0], "yaw": 240, "when": ["said:closed"], "does": [{"clip": "Farm_PlantSeed", "secs": [5, 8], "yaw": 235}, {"clip": "Namaste", "secs": [3.8, 4.0]}, {"clip": "Idle", "secs": [2, 4]}]},
    # the temple road is free: pilgrims rest at its lamp and clear away what the robbers broke
    {"who": "pilgrim", "at": [-6.6, 59.0], "yaw": 110, "when": ["done:bar_men"], "sees": "", "does": [{"clip": "Sit", "secs": [20, 30]}]},
    {"who": "hillman1", "at": [-5.6, 66.0], "when": ["done:bar_men"], "does": [{"clip": "Farm_Harvest", "secs": [5, 8], "yaw": 290, "bits": "dust"}, {"go": [-6.6, 61.6]}, {"clip": KNEEL, "secs": [4, 6], "yaw": 200}, {"home": True}]},
    # the door stands open: thanks to the twins
    {"who": "messenger", "at": [4.4, 117.5], "yaw": 0, "when": ["done:door"], "sees": "", "does": [{"clip": "Knees_Pray", "secs": [12, 18], "yaw": 340}]},
], {
    "watch": {0: {"does": CHOP, "looks": [to((2.1, 27.6), (0, 27))]}, 1: {"does": KNEEL, "looks": [90]}},
    "thieves": {0: {"does": CHOP, "looks": [to((-25, 50.5), (-27, 52))]}, 1: {"does": KNEEL, "looks": [200]}},
    "bar_men": {2: {"does": KNEEL, "looks": [60]}},
    "bell_men": {1: {"does": KNEEL, "looks": [90]}},
})
