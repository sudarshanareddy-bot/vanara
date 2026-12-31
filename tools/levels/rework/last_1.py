"""Rama and Ravana, first of its parts: the evening before, the last gate, Laghu, the walk back.

    tools/try.sh last_1        plan: page 4 of plans-ch10-11.md; scenes: tools/stage/ch10.py"""
import re, json, os
from base import Level, kit, shot, r1

kit.FAR[10] = kit.FAR[5]
SCENES = os.path.join(kit.ROOT, "stories", "scenes")

L = Level("last_1", 5, "Rama and Ravana", [(0, 0, 9), (7, 22, 0), (3, 44, 9), (-3, 60, 0), (0, 82, 14)], number=187, realm="field", sky=("night", "clear"),
          source="Valmiki's Ramayana, Yuddha Kanda 98, and a side story", intro="Tomorrow Rama goes to the last gate of Lanka.", goal="Take the last gate", wide=4.2)
L.d["kicker"], L.d["chapter"], L.kick = "CHAPTER TEN", 10, "CHAPTER TEN"
L.d["mix"] = False
L.d["sky"]["changes"] = [{"after": "promise", "time": "morning", "weather": "clouds"}, {"after": "stood", "time": "evening", "weather": "clouds"}, {"after": "arm", "time": "dusk", "weather": "clear"}]


def scene(id, title, at, goal, file, turn=0, r=6, **k):
    d = json.load(open(os.path.join(SCENES, file + ".json")))
    return L.step("scene", id, title, 0, goal, cast=d["cast"], shots=d["shots"], turn=turn, at=list(at), area=[at[0], at[1], r], entry=list(at), clear=[], **k)


# ------------------------------------------------------------------ the land: a broken causeway that rises in three steps to the gate
HILL = (27, 58)
L.d["hills"].append([HILL[0], HILL[1], 13, 6.5])
L.keep.append([HILL[0], HILL[1], 9])
L.rise(1, 1.0, 15, 0.45)
L.rise(2, 2.2, 17, 0.5)
L.rise(4, 3.4, 42, 0.68)
L.build("lanka_gate", 4, 0, 22, 3.14)
for x in (-13.6, 13.6, 23.4, -23.4):
    L.build("lanka_wall", 4, x, 22, 3.14)
L.lamp("camp", "The Last Camp", 0, -5.5, 3.5)
L.lamp("gate", "Before the Last Gate", 2, 6.5, -3)
L.lamp("won", "The Last Gate", 4, 9.5, -4)

scene("promise", "No Promise", (0, 0), "Sit down by the fire", "ch10_no_promise", after=None)

# the hill with the two cloths; he sees it before he needs it
L.extra("signal_hill", "hill", HILL, fight="gate_fight", few=4, gone=["done:gate_fight"])
L.bark("laghu", "I can see everything from up here! Go on!", when=["done:promise", "!done:gate_fight"])

L.fight("steps", "The Broken Causeway", 2, "warrior shield warrior", "Clear the causeway", more=[[1, [["scout", 0, 56], ["warrior", 6, 56], ["archer", 3, 58]], "More of them come down from the gate. Parry them, one after the other"]])
L.extra("breath", "after_steps", L.at(2), when=["done:steps"])
# twelve in all, never more than six at once: each group asks for another answer
G4 = lambda x, z: L.at(4, x, z)
L.step("fight", "gate_fight", "The Last Gate", 4, "Win the last gate", late=True,
       guards=[{"kind": k, "at": G4(x, z)} for k, x, z in [("shield", -3, 4), ("shield", 3, 4), ("captain", 0, 7), ("scout", -8, 3)]],
       more=[[1, [["sorcerer", *G4(0, 12)], ["warrior", *G4(-6, 9)], ["warrior", *G4(6, 9)], ["scout", *G4(9, 3)]], "A sorcerer guards them with his thread of light. Strike him first", 0.25],
             [1, [["archer", *G4(-9, 11)], ["archer", *G4(9, 11)], ["warrior", *G4(-4, 10)], ["warrior", *G4(4, 10)]], "The last of them! Turn the arrows back", 0.25]])
GATE = L.at(4, 0, -1)
scene("stood", "I Stood", GATE, "Go on", "ch10_i_stood", r=16)
L.boss("mahaparshva", 4, "Defeat Mahaparshva", lamp="won", ring=14.5, when=["done:stood"], hush=True,
       own={"hp": 2100, "intro": "", "last": ""})
s = scene("arm", "Did You See That", GATE, "Go to Laghu", "ch10_he_didnt_move_me", r=16)
s["after"] = "boss"

TENT = (-1, 5)
BY = []
way = [(0, 70), (-3, 60), (3, 44), (7, 22), (2, 12)]
looks = ["runner", "chapala", "runner", "runner", "chapala", "runner", "runner", "chapala", "runner", "runner", "runner", "chapala"]
tints = ["c0a070", "", "b8a0c8", "f0d890", "", "a0b090", "c0a070", "", "b8a0c8", "f0d890", "a0b090", ""]
arms = ["club", "spear", "gada", "", "spear", "club", "gada", "spear", "", "club", "spear", ""]
import math
for i in range(12):
    t = (i + 0.5) / 12 * (len(way) - 1)
    a, b = way[int(t)], way[int(t) + 1]
    f = t - int(t)
    n = math.dist(a, b)
    side = 4.2 if i % 2 else -4.2
    BY.append([looks[i], tints[i], r1(a[0] + (b[0] - a[0]) * f + (b[1] - a[1]) / n * side), r1(a[1] + (b[1] - a[1]) * f - (b[0] - a[0]) / n * side), arms[i]])
    L.keep.append([BY[-1][2], BY[-1][3], 2])
L.extra("carry_home", "home", GATE, when=["done:arm"], to=[TENT[0], TENT[1] + 8.5, 3.5], pace=1.3, by=BY, opens=["walk"])
L.step("solve", "walk", "The Long Way Back", 0, "Carry him home", area=[TENT[0], TENT[1] + 8.5, 4], entry=[TENT[0], TENT[1] + 8.5], after="arm")
L.d["limits"] = [{"off": ["jump", "double", "dash", "climb", "trees", "power"], "why": "Laghu is in your arms", "when": ["done:arm"], "until": ["done:walk"]}]
for a, b in zip([(0, 82)] + way, way):  # low behind him, all the way
    n = math.dist(a, b)
    L.view("behind", ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), [9.0, n / 2 + 2.5], yaw=round(math.degrees(math.atan2(b[0] - a[0], b[1] - a[1])), 1), when=["done:arm", "!done:walk"], tilt=9, shows=11)

d = json.load(open(os.path.join(SCENES, "ch10_what_he_tells.json")))
L.d["epilogue"] = {"at": [TENT[0], TENT[1]], "turn": 0, "cast": d["cast"], "shots": d["shots"]}
L.ending("Bring It to an End", "", quiet=True)
L.temples((1, "hero_stone", 1.1), (2, "terrace_ruin", 0.9))
L.extra("breath", "after_twelve", GATE, when=["done:gate_fight"])  # twelve, and then the general at once
L.extra("battlefield", "war", (1, 52), far=46.0, tall=12, low=64, bare=[[0, 0, 11], [HILL[0], HILL[1], 12], [0, 82, 15], [0, 104, 8]] + [[x, z, 4.6] for x, z in [(0, 70), (-1.5, 65), (-3, 60), (0, 52), (3, 44), (5, 33), (7, 22), (3.5, 11)]])
L.done()
path = os.path.join(SCENES, "../../levels/rw_last_1.json")  # one burnt cart by the start lay over a dip and hung 0.25 m in the air
text = open(path).read()
one = re.search(r'\[\s*"wreck",\s*-4\.4,\s*-7\.4,\s*270\s*\],?\s*', text)
assert one, "the cart by the start is no longer there: take these lines out"
open(path, "w").write(text[:one.start()] + text[one.end():])
