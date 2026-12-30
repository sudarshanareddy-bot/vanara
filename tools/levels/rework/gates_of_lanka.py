"""Chapter 9, The Gates of Lanka: light against the archers, the battle at the great gate, Indrajit's chariot, and one long night.
Plan: rework/plans-ch9.md, words: script/new/chapter-9.md. Scenes: tools/stage/ch9.py (run it first).
Map: ridge z -66, camp z -40, field -30..36 with three bastions at z 28, moat 40..54, wall z 57. The night ring lies at RING."""
import math
from lib import *
from kit import *  # noqa

SC = os.path.join(HERE, "../../../slice/stories/scenes")
RING = (0, -12)
L = Level("rw_gates_of_lanka", 67, 5, "The Gates of Lanka", [(0, -66, 8), (0, -40, 6), (0, -12, 12), (0, 14, 8), (0, 28, 6)], realm="lanka", sky=("morning", "clear"), wide=5.0,
          source="Valmiki's Ramayana, Yuddha Kanda 37 and 42 to 49. Laghu's cloths, the healer and Angada's watch are ours", intro="Four gates, and an army in front of each. The south gate is Angada's.", goal="Break open the south gate")
L.d["land"] = {"middle": [0, 6], "half": [74, 92]}
L.d["scatter_hills"] = False
L.d["country"] = {"hills": 0.4, "places": []}
L.d["town"] = True
L.d["mix"] = False
L.d["land_look"] = {"paved": 0.0, "grass": 0.8, "low_a": [0.10, 0.17, 0.05], "low_b": [0.20, 0.30, 0.09], "earth": [0.86, 0.88, 0.66], "slab": [0.66, 0.61, 0.52]}  # the green plain before the city
L.d["mounts"] = [{"at": [-12, -68], "to": [12, -68], "wide": 26, "high": 13, "flat": 11, "step": 0, "rough": 0.5}]
L.d["climbs"] = [{"way": [[0, -58, 13, 3], [0, -50, 8, 3.2], [0, -42, 3, 3.4], [0, -34, 0, 4]], "bank": 2.5}]
L.d["start"] = [0, -70]
L.d["plants"] = [{"mix": "open", "way": [[-60, -10], [60, -10]], "wide": 80}, {"mix": "clear", "way": [[-70, 40], [70, 40]], "wide": 10}, {"mix": "clear", "way": [[-70, 70], [70, 70]], "wide": 40}]
B = L.d["buildings"]
W = {"stone": "lanka"}


def staged_step(name, id, title, at, goal, r=7, turn=0, **k):
    s = json.load(open(os.path.join(SC, name + ".json")))
    s = {a: b for a, b in s.items() if a not in ("about", "at", "turn")}
    return L.step("scene", id, title, 0, goal, at=list(at), area=[at[0], at[1], r], entry=[at[0], at[1] - 3], clear=[], turn=turn, **{**s, **k})


# ------------------------------------------------------------------ Lanka: the wall behind the moat and the white city above it
B.append(["tower_front", 0, 57, 0, 0.8, {"stone": "lanka", "floors": 5, "door": 5.4, "gaps": False, "solid": False}])
for s in (-1, 1):
    for i in range(6):
        B.append(["carved_wall", s * (13.5 + 11.6 * i), 57.5, 0, 1.0, {"stone": "lanka", "long": 11.6, "high": 11.5, "up": -0.5}])
    for i, x in enumerate((19, 42, 64)):
        B.append(["tower_front", s * x, 72 + 3 * (i % 2), 0, 0.62, {"stone": "lanka", "floors": 5 + i % 2, "door": 5.0, "gaps": False, "solid": False}])
    for i, x in enumerate((9, 30, 53)):
        B.append(["town_house", s * x, 68, 0, 1.6, {"stone": "lanka", "wide": 10.0, "deep": 8.0, "floors": 3, "seed": i + 1 + (s > 0) * 3}])
B.append(["palace_front", 0, 84, 0, 1.5, W])
L.keep += [[x, 28, 14] for x in (-38, 13, 43)] + [[0, z, 14] for z in range(-34, 40, 10)]

# ------------------------------------------------------------------ before it begins
staged_step("ch9_before", "before", "Before It Begins", (0, -66), "Go to Rama")
LAGHU = [-9.0, 0, -62.0]
L.d["folk"] += [{"at": [LAGHU[0], LAGHU[2]], "yaw": 0, "look": "chapala", "who": "laghu", "clip": "Idle", "when": ["done:before"]}]
L.lamp("ridge", "The Ridge", 0, 6.5, -2)
L.lamp("camp", "The Southern Camp", 1, 6, 4)
for i, (x, z, look) in enumerate([(-8, -38, "runner"), (-10, -35, "elder"), (8, -44, "runner"), (10, -34, "runner"), (-6, -31, "runner"), (12, -38, "runner")]):
    L.d["folk"].append({"at": [x, z], "yaw": 10 * i - 20, "look": look, "clip": "Idle", "when": ["done:before", "!done:nowhere"]})

# ------------------------------------------------------------------ the three bastions
FORTS = [("b_east", 43, "east", "The Eastern Bastion", "Sun and Cloud", "The sun is in their eyes until a cloud comes. Run when they are blind", "clouds", 205),
         ("b_mid", 13, "middle", "The Middle Bastion", "The Glare of the Gate", "The golden gate throws the light down on the field. Turn it back at them", "gate", 180),
         ("b_west", -38, "west", "The Western Bastion", "The Low Sun", "The sun stands low behind you. Hand its light on from shield to shield", "low", 165)]
forts = []
before = "before"
for id, x, step, title, done_, goal, light, sun in FORTS:
    flag(L, id, [step], at=(x, 28), up=10)
    L.step("solve", step, title, 0, goal, area=[x, 6, 24], entry=[x * 0.9, -5], clear=[], after=before, done=(done_, ""))
    forts.append({"id": id, "at": [x, 28], "after": ["done:" + before], "light": light, "sun": sun, "men": ["archer", "warrior", "captain"] if light != "clouds" else ["archer", "warrior", "scout"]})
    before = step
forts[2]["from"] = "w1"
shields = [{"id": "m1", "at": [-13, 0], "of": "b_mid", "aims": [[-22, 16], "b_mid", [4, -14]], "first": 0}, {"id": "m2", "at": [21, 3], "of": "b_mid", "aims": [[34, 14], [6, -10], "b_mid"], "first": 0},
           {"id": "w1", "at": [-14, -8], "of": "b_west", "aims": [[-10, 14], "w2", [-30, -20]], "first": 0}, {"id": "w2", "at": [-45, 5], "of": "b_west", "aims": [[-60, 16], [-30, 14], "b_west"], "first": 0}]
covers = [[40, 0, 8], [46, 9, -10], [40, 15, 6], [5, 5, -14], [13, 11, 10], [8, 17, -8], [-33, 2, 0], [-41, 6, 8], [-46, 9, 25], [-35, 14, -8]]
extra(L, "sun_bastions", "light", at=[0, 0], bastions=forts, shields=shields, spots=["m1", "m2", [4, 2]], covers=covers, falls=["done:west"], laghu=LAGHU, moat=[40, 53], gate=55.0, bank=39.0)
L.d["keeps"] = [{"id": "gate", "at": [0, 60]}]
L.lamp("field", "The Middle of the Field", 2, -9, 0)
for x, z in ((40, -8), (-24, -2)):  # stragglers between the bastions
    L.d["camps"].append({"id": "c%d" % (x + 40), "at": [x, z], "burnt": 0, "guards": [{"kind": k, "at": [x + 3 * i - 3, z + (i % 2) * 2]} for i, k in enumerate(["warrior", "scout"] if x > 0 else ["shield", "warrior", "scout"])]})

# the healer: a find under the ruined house beside the eastern bastion
B.append(["pillared_hall", 61, 20, -math.pi / 2, 0.9, {"stone": "lanka", "bays": [2, 2], "high": 4, "roof": False}])
B.append(["stair", 61, 20, 0, 1.0, {"stone": "lanka", "wide": 2, "high": 0.6}])
staged_step("ch9_healer", "healer", "Somebody Is Scolding", (57, 20), "Somebody is scolding under the ruined house", r=3.5, main=False, after="east")

# ------------------------------------------------------------------ the gate opens the wrong way
L.step("line", "gate", "The Gate Opens", 3, "They are coming out. Drive them back to their gate", after="west", area=[0, 10, 16], entry=[0, -8], **{"from": [0, -4], "to": [0, 30]}, wide=14, kinds=["warrior", "shield", "scout", "archer", "warrior", "captain", "brute", "sorcerer"], most=5, need=18,
       done=("They run for the gate", "Rama said: whoever runs away, let him run. Nobody follows them."))
L.d["gifts_left"] = L.d.get("gifts_left", [])
L.lamp("bank", "Before the Great Gate", 3, 11, -8)
L.d["boss"] = {"file": "indrajit_gate", "at": list(RING), "ring": 15.0, "burnt": 0, "lamp": "field", "goal": "Break Indrajit's chariot", "when": ["done:gate"]}
staged_step("ch9_chariot", "chariot", "The Chariot", RING, "Indrajit stands on the ground", after="boss", r=16)
staged_step("ch9_nowhere", "nowhere", "Out of Nowhere", RING, "Run to Rama", after="chariot", r=9)

# ------------------------------------------------------------------ the night
rx, rz = RING
L.d["folk"] += [{"at": [rx - 0.95, rz - 0.95], "yaw": 180, "look": "prince", "who": "rama", "bed": 0.03, "bound": True, "when": ["done:chariot", "!entered:wakes"]},
                {"at": [rx + 0.95, rz - 0.95], "yaw": 180, "look": "prince", "who": "lakshmana", "bed": 0.03, "bound": True, "when": ["done:chariot"]}]
for n, r in ((9, 6.2), (13, 8.4)):
    for i in range(n):
        a = 2 * math.pi * (i + (r > 7) * 0.5) / n
        L.d["folk"].append({"at": [round(rx + math.sin(a) * r, 2), round(rz + math.cos(a) * r, 2)], "yaw": round(math.degrees(a)), "look": ["runner", "runner", "chapala"][i % 3], "clip": "Idle", "when": ["done:nowhere"]})
rounds = []
for n, (id, title, goal, af, q) in enumerate([
    ("watch1", "The First Hours", "Keep the fires burning, and let no serpent through", "nowhere", {"secs": 50, "serpents": 6.5, "burn": 34, "low": 1}),
    ("watch2", "The Darkest Hour", "Feed the fires. They are coming from more than one side", "watch1", {"secs": 62, "serpents": 5.5, "burn": 30, "low": 2, "foes": [[10, "scout", 60], [11, "warrior", 80], [34, "scout", 240], [35, "shield", 260]]}),
    ("watch3", "Out of the Dark", "Laughter, and arrows from nowhere. Hold until morning", "flying", {"secs": 64, "serpents": 5.8, "burn": 33, "low": 2, "arrows": 6.0, "foes": [[8, "stalker", 120], [22, "warrior", 300], [23, "captain", 320], [46, "stalker", 30], [47, "scout", 200]]})]):
    flag(L, "f_" + id, [id], at=RING, up=3)
    rounds.append({"flag": "f_" + id, "after": ["done:" + af], **q})
    L.step("solve", id, title, 0, goal, area=[rx, rz, 18], entry=[rx, rz - 11], clear=[], after=af)
    if n == 1:
        staged_step("ch9_pushpaka", "flying", "The Flying Chariot", (rx, rz - 30), "Look up", after="watch2", r=46)
extra(L, "night_ring", "ring", at=list(RING), rounds=rounds, seen=["done:nowhere"], herb=["done:healer"], ring=9.6, r=13.0)
staged_step("ch9_watch", "watch", "The Night Watch", RING, "Sit down beside them", after="watch3", r=16)
staged_step("ch9_wakes", "wakes", "The First to Wake", RING, "It is growing light", after="watch", r=16)
L.d["lamps"][-1]["at"] = [11, 4]
L.d["sky"]["changes"] += [{"after": "east", "time": "day"}, {"after": "middle", "time": "evening"}, {"after": "gate", "time": "dusk"}, {"after": "chariot", "time": "night"},
                          {"at": "flying", "time": "first_light"}, {"at": "watch3", "time": "night"}, {"after": "watch", "time": "sunrise"}]
L.d["limits"] = [{"at": [0, 46.5], "half": [74, 6.5], "off": ["climb", "double"], "why": "The walls of the moat are polished smooth", "yaw": 0}]
L.d["views"] = [{"look": "behind", "at": [0, -46], "half": [14, 13], "yaw": 0, "tilt": 12, "high": 2.6, "shows": 20, "line": False, "cut": False, "follow": True}]
L.d["views"].append({"look": "behind", "at": [0, 4], "half": [72, 34], "yaw": 0, "tilt": 8, "high": 3.0, "shows": 21, "line": False, "cut": False, "follow": True, "when": ["done:before", "!done:west"]})
L.card("fourgates", "The Serpent Arrows", "Valmiki's Ramayana", "Yuddha Kanda 44 to 49", "Angada destroys Indrajit's chariot, and Indrajit makes himself invisible and binds Rama and Lakshmana with arrows that are serpents. Sita is flown over the field in the chariot Pushpaka. Trijata sees that the brothers are alive: the chariot would not carry a widow, and she has never told a lie.\n\nLaghu's cloths, the healer in the cellar and Angada's watch are our own.", "angada", [0.5, 0.5, 0.6], when=["done:wakes"])
L.ending("Nobody Goes Home", "The circle only moves closer together. And high above the clouds, something with great wings has turned towards Lanka.", quiet=True)
book = os.path.join(kit.ROOT, "stories", "cards.json") if os.path.isdir(os.path.join(kit.ROOT, "stories")) else os.path.join(HERE, "../../../slice/stories/cards.json")
cards = json.load(open(book))
cards["cards"].update(L.cards)
cards["order"] += [c for c in L.cards if c not in cards["order"]]
kit.dump(book, cards)
done(L)
