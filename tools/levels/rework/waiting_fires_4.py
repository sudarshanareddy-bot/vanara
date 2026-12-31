"""The Waiting Fires, last part: midnight on the shore, Lanka burns beyond the sea. False fires on the reef, the
fishermen's huts, three beacons at once. Script: /mnt/project-files/script/new/chapter-7.md, "Two fires".
The coast runs along +z as in part 1, the sea lies towards +x. He goes from the cliff through the cove to the high rock."""
from kit import *
from stage import *

WAY = [[7, 40, 7, 7], [12, 58, 7, 7], [14, 68, 7, 6], [12, 84, 3.4, 4], [14, 100, 1.4, 9], [12, 116, 3.6, 4], [10, 134, 9, 4.5], [13, 152, 10, 8], [12, 172, 10, 8], [12, 190, 13, 7]]
REEF = [[[17, 100, 2.6, 5], [27, 100, 0.8, 5], [35, 95, 0.55, 5.5], [42, 88, 0.6, 4.5]], [[30, 100, 0.7, 5], [38, 106, 0.55, 5], [43, 112, 0.6, 4]]]
stacks, bowls, lines = [], [], []


def far_bowl(id_, x, z, up, r=3.4):
    stacks.append([x, z, r, up])
    bowls.append({"id": id_, "at": [x, z], "look": "beacon", "secs": 20})


far_bowl("a", 76, 140, 7.0)   # the long rope: 16 s
far_bowl("b", 74, 172, 6.0)   # the shorter one, wet: 14 s
far_bowl("c", 46, 200, 7.0)   # its rope is cut
lines.append({"id": "la", "to": "a", "way": [[11, 141, 1.0], [18, 140, 1.1], [25, 140, 1.7], [48, 140, 10.5], [76, 140, 0]]})
lines.append({"id": "lb", "to": "b", "way": [[14, 176, 1.0], [20, 175, 1.1], [26, 174, 1.6], [48, 173, 10.0], [74, 172, 0]], "wet": [4.0, 16]})
lines.append({"id": "lc", "to": "", "way": [[16, 196, 1.0], [21, 197, 1.1], [24.5, 197.6, 0.12]]})
bowls.append({"id": "heap", "at": [19.5, 179], "look": "brush", "secs": 20, "dries": ["lb"]})
pyres = [{"id": i, "at": at, "look": "pyre", "secs": 0, "lit": True} for i, at in (("p1", [31, 97]), ("p2", [41, 89.5]), ("p3", [42, 111]))]

SHORE = {"angada": {"look": "runner", "double": True, "at": [-0.6, -1.0], "face": [30, 2, 0]}, "laghu": {"look": "runner", "poly": "laghu", "at": [0.4, 0.5], "face": [30, 2, 2]}, "nila": {"look": "chapala", "poly": "nila", "at": [-1.4, 1.9], "face": [30, 2, 2]}}
sun = [
    sh([-6.5, 2.6, -2.6], [6, 2.2, 1.5], to=[-5.6, 2.5, -2.2], fov=52, secs=5.0),
    sh([2.9, 1.5, 1.9], [0.4, 1.32, 0.5], "Laghu: Is that the sun?", fov=36, secs=3.6),
    sh([1.9, 1.75, -2.3], [-0.6, 1.55, -1.0], "Angada: At midnight? No. That's Lanka.", to=[1.75, 1.74, -2.2], fov=34, secs=5.0),
    sh([1.0, 1.7, 3.3], [-1.4, 1.5, 1.9], "Nila: Somebody over there knows how to make a fire.", fov=36),
    sh([10.0, 9.0, 16.0], [24, -3.0, 42], to=[12.0, 9.0, 18.0], fov=44, secs=5.0),
    sh([2.4, 1.7, -0.4], [-0.6, 1.5, -0.6], "Angada: He's coming home. Quick, all three of them, now!", to=[2.1, 1.7, -0.5], fov=38, secs=5.6, do={"angada": {"face": [30, 2, 0], "eyes": [30, 2, 0]}}, cues=[[1.5, "angada", {"face": "nila", "eyes": "nila", "turns": 3.0}]]),
]
# ------------------------------------------------------------------ the fishermen's huts: the fire goes round them
FIRES = [-7.0, -4.6, -2.3, 0.0, 2.3, 4.6, 7.0]
bow_cast = {"angada": {"look": "runner", "double": True, "at": [0, 0], "face": [9, 0, 0]}, "laghu": {"look": "runner", "poly": "laghu", "at": [-3.4, 1.6], "face": [9, 0, 0]}}
come, low, past, up_, near_ = {}, {}, {}, {}, {}
for i, z in enumerate(FIRES):
    k = "f%d" % i
    s = -1 if z <= 0 else 1
    bow_cast[k] = {"look": "thing:wild_fire", "at": [9.0 + abs(z) * 0.25, z]}
    come[k] = {"go": [4.4 + abs(z) * 0.2, 0, z], "over": 5.0}
    near_[k] = {"from": [4.4 + abs(z) * 0.2, 0, z], "go": [3.0 + abs(z) * 0.2, 0, z], "over": 4.5}
    low[k] = {"grow": 0.34, "over": 2.6}
    past[k] = {"from": [3.0 + abs(z) * 0.1, 0, z], "go": [-1.5, 0, s * (9.6 + (i % 3) * 0.9)], "over": 4.2}
    up_[k] = {"from": [-3.0 - i % 3, 0, s * (10.5 + (i % 3) * 0.9)], "go": [-13.0 - (i % 4) * 2.0, 0, s * (14.0 + (i % 3) * 2.0)], "grow": 1.0, "over": 5.0}
PALM = {"R": [0.72, 1.32, 0.18]}  # flat, before him
bow = [
    sh([-3.2, 2.9, -4.2], [5, 0.6, 1.5], to=[-2.8, 2.7, -3.8], fov=54, secs=5.0, do=come),
    sh([2.5, 1.55, -1.5], [0, 1.4, 0], to=[2.3, 1.52, -1.35], fov=38, secs=4.5, do={"angada": {"clip": "Bless", "hands": PALM, "eyes": [6, 0.6, 0]}, **near_}),
    sh([-1.0, 1.3, -6.6], [2.4, 0.8, 1.0], to=[-0.8, 1.2, -6.2], fov=50, secs=5.0, do={"angada": {"clip": "Bless", "hands": {"R": [0.70, 1.12, 0.18]}}, **low}),
    sh([-4.5, 9.5, -15.0], [-3.0, 0.5, 1.0], to=[-5.5, 10.0, -14.5], fov=56, secs=5.0, do=past),
    sh([9.0, 3.4, 2.0], [-9.0, 3.0, -1.0], to=[9.8, 3.6, 2.2], fov=58, secs=5.0, do={"angada": {"clip": "Idle", "hands": {}, "face": [-9, 0, -4], "turns": 1.6, "eyes": None}, **up_}),
    sh([2.0, 1.6, -1.2], [0, 1.45, 0], "Agni: That fire is mine too, whoever lit it. Call it, and it will come home to you.", to=[1.85, 1.58, -1.1], fov=34, off="angada", do={"angada": {"face": [9, 0, -2], "eyes": [9, 1.0, -2], "clip": "Idle"}}),
]
# ------------------------------------------------------------------ far out over the sea somebody sees them
seen = [
    sh([-7.5, 3.0, 1.5], [40, 2.5, -7], to=[-9.0, 3.6, 1.8], fov=66, secs=6.0),
    sh([178, 24, -6], [50, 8, -6], to=[150, 19, -6], fov=34, secs=8.0),
]


def look(at, half, **k):
    return {"look": "behind", "at": at, "half": half, "yaw": 45, "lies": 90, "shows": 27, "tilt": 22, "high": 2.8, "secs": 1.6, **k}


d = {
    "id": "rw_waiting_fires_4", "name": "The Waiting Fires", "kicker": "CHAPTER SEVEN", "chapter": 7, "number": 0,
    "intro": "On the other side of the sea it is midnight, and the sky turns red.",
    "source": "A side story, on the night of Sundara Kanda 54 of Valmiki's Ramayana", "goal": "Show Hanuman the way home",
    "seed": 74, "realm": "shore", "land_look": {"water": "sea", "side": "x", "cliff": True, "level": -1.9, "bed": -7.0},
    "land": {"middle": [-7, 122], "half": [31, 96]}, "start": [10, 56],
    "sky": {"time": "red_night", "weather": "mist"},
    "trail": trail(WAY, half=1.7), "climbs": [{"way": WAY, "bank": 3.0}],
    "mounts": [{"at": [2, 20], "to": [4, 70], "wide": 30, "high": 7.4, "flat": 18, "step": 0, "rough": 0.6},
               {"at": [0, 132], "to": [2, 215], "wide": 30, "high": 10.5, "flat": 18, "step": 0, "rough": 0.8},
               {"at": [-34, 60], "to": [-34, 150], "wide": 30, "high": 20, "flat": 6, "step": 7, "rough": 1.0}],
    "stacks": stacks + [[70, 60, 4.5, 11], [88, 84, 3, 7], [92, 158, 5, 13], [47, 97, 1.5, 1.6], [48, 118, 1.8, 2.2], [33, 86, 1.3, 1.2], [80, 206, 4, 9]],
    "country": {"hills": 1.0},
    "views": [look([17, 125], [90, 40], climb=True)],
    "gift": "agni", "powers": ["agni"],
    "extras": [
        {"do": "reef", "id": "reef", "ways": REEF},
        {"do": "widow_hut", "id": "hut1", "at": [4, 93], "turn": -90, "gives": False}, {"do": "widow_hut", "id": "hut2", "at": [3, 106], "turn": -100, "gives": False},
        {"do": "fires", "id": "false_fires", "at": [0, 0], "bowls": pyres, "out": ["p1", "p2", "p3"], "opens": ["dark"], "grows": {"to": 2, "when": ["done:bow"]}},
        {"do": "fires", "id": "three", "at": [0, 0], "bowls": bowls, "lines": lines, "all": ["a", "b", "c"], "opens": ["beacons"], "grows": {"to": 2, "when": ["done:bow"]}},
        {"do": "undertow", "id": "sea", "at": [0, 0]}],
    "lamps": [{"id": "cliff", "name": "The Cliff", "at": [6, 54], "wake": [8, 55]}, {"id": "cove", "name": "The Cove", "at": [8, 87], "wake": [10, 88]}, {"id": "rock", "name": "The High Rock", "at": [5, 146], "wake": [7, 146]}],
    "allies": [{"who": "laghu", "when": ["done:sun"]}],
    "tasks": [
        scene("sun", "Two Fires", "Look out over the sea", [18, 60], SHORE, sun, r=9),
        {"type": "fight", "id": "huts", "title": "False Fires", "goal": "Drive the rakshasas away from the huts", "area": [14, 100, 13], "entry": [12, 86], "after": "sun", "main": True,
         "guards": [{"kind": "warrior", "at": [16, 96]}, {"kind": "warrior", "at": [17, 104]}, {"kind": "scout", "at": [12, 101]}, {"kind": "archer", "at": [21, 101]}]},
        scene("bow", "The Same Fire", "Stand before the huts", [11, 99.5], bow_cast, bow, after="huts", r=6),
        {"type": "fight", "id": "reef", "title": "The Reef", "goal": "Drive the wreckers off the reef", "area": [37, 99, 15], "entry": [24, 100], "after": "bow", "main": True,
         "guards": [{"kind": "shield", "at": [33, 99]}, {"kind": "captain", "at": [38, 92]}, {"kind": "archer", "at": [40, 107]}]},
        {"type": "solve", "id": "dark", "title": "Come Home", "goal": "Call the false fires home, until the reef is dark", "area": [36, 99, 15], "entry": [28, 100], "after": "reef", "main": True},
        {"type": "solve", "id": "beacons", "title": "All Three", "goal": "Let the three beacons burn at the same time", "area": [14, 165, 28], "entry": [11, 146], "after": "dark", "main": True},
        scene("seen", "Three Fires", "", [18, 176], {"angada": {"look": "runner", "double": True, "at": [0, -1.0], "face": [30, 2, -8]}, "laghu": {"look": "runner", "poly": "laghu", "at": [0.6, 0.6], "face": [30, 2, -8]}, "nila": {"look": "chapala", "poly": "nila", "at": [-0.8, 1.8], "face": [30, 2, -8]}}, seen, after="beacons", r=60)],
    "mix": False, "ending": {"after": "seen", "title": "THE WAITING FIRES", "page": "The Waiting Fires", "text": "Three fires burn on the cliffs, so that Hanuman can find his way home.", "says": "Three fires burn on the cliffs, so that Hanuman can find his way home."},
    "plants": [{"mix": "open", "all": True, "thick": 80}],
    "trees": [["k_palm", 0, 48, 8.5], ["k_palm", -4, 62, 9.5], ["k_palm", 2, 76, 9], ["k_palm", -2, 88, 8.5], ["k_palm", -3, 99, 9.5], ["k_palm", -1, 113, 9.5], ["k_palm", 2, 120, 8], ["k_palm", -8, 156, 9], ["k_palm", -9, 186, 8.5]],
}
story = {
    "about": "The Waiting Fires, midnight on the shore",
    "cast": {"nila": [{"when": ["!done:sun"], "at": [16.6, 61.9], "yaw": 90}, {"when": ["done:dark"], "at": [10, 171], "yaw": 90}], "laghu": [{"when": ["!done:sun"], "at": [18.4, 60.5], "yaw": 90}]},
    "talks": [],
    "barks": [
        {"id": "wreck", "who": "laghu", "when": ["done:sun", "entered:huts"], "says": "Those aren't our fires! He'll fly straight onto the rocks!"},
        {"id": "cut", "who": "laghu", "when": ["entered:beacons", "done:dark"], "says": "They've cut the third rope! How do we get a fire out there now?"}],
    "earned": [{"card": "threefires", "when": ["done:beacons"]}],
}
write(d, story)
