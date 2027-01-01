"""Chapter 9, The Stealer of Faces: a day of fighting in the smoke beside somebody who is not who he seems.
Words: script/new/chapter-9.md. Scenes: tools/stage/ch9_faces.py (run it first). Boss: "face_thief" in tools/levels/bosses.py.
Map: the camp at z 0, the long trench to z 82, the shelter at (42, 104), the open field to (14, 152), the muddy trench to the
right, the flooded shrine round SHRINE, the cliff above the sea at z 262. One camera direction for all of it.
Fights lead: every one asks for the parry in another way (captains, shields, sorcerers behind, men from both ends)."""
import math
from lib import *
from kit import *  # noqa

SC = os.path.join(HERE, "../../../slice/stories/scenes")
SHRINE = (-10, 214)
CLIFF = (-6, 262)
L = Level("rw_stealer_of_faces", 71, 5, "The Stealer of Faces",
          [(0, -34, 5), (0, -14, 9), (0, 4, 7), (2, 34, 0), (0, 60, 0), (4, 84, 0), (36, 102, 10), (30, 128, 10), (14, 152, 9), (6, 166, 0), (-10, 188, 0), (-10, 200, 0), (-10, 232, 0), CLIFF + (6,)],
          realm="field", sky=("day", "clouds"), wide=4.0,
          source="Valmiki's Ramayana, Yuddha Kanda 53 and 54, and later tradition. The false friends and Laghu's cord are ours", intro="The left wing has gone back, and nobody knows who gave the order.", goal="Hold the left wing")
L.d["land"] = {"middle": [6, 116], "half": [64, 164]}
L.d["scatter_hills"] = False
L.d["mix"] = False
L.d["land_look"] = {"dry": 0.3, "parched": False, "thin": 0.94, "dead": 0.8, "earth": [0.70, 0.60, 0.54]}  # trodden down, no flowers and no green ferns
L.d["country"] = {"hills": 0.5, "places": [{**LANKA, "at": [20, 500]}]}
L.d["start"] = [0, -34]
L.d["gift"], L.d["grown"] = "garuda", {"garuda": 3}  # his wings go back only in the last scene
L.d["mounts"] = [
    {"at": [2, 20], "to": [2, 94], "wide": 6.2, "high": -2.2, "flat": 4.4, "step": 0, "rough": 0.15},      # the long trench
    {"at": [8, 163], "to": [-10, 187], "wide": 5.4, "high": -2.0, "flat": 3.7, "step": 0, "rough": 0.15},  # the muddy one
    {"at": [CLIFF[0], CLIFF[1] - 4], "wide": 24, "high": 9, "flat": 8, "step": 0, "rough": 0.3}]
L.d["climbs"] = [{"way": [[-10, 231, 0, 3], [-10, 238, 2, 3], [-8, 247, 6, 3], [-6, 254, 9, 3.6]], "bank": 2.5}]
B = L.d["buildings"]
extra(L, "stakes", "stakes", at=[0, 0], rows=[[[8.4, 22], [8.8, 80], 1.5], [[-4.6, 24], [-5.2, 78], 0.8], [[13.6, 168.5], [-1.0, 189], 1.4]], gaps=[[-4.9, 34, 3.5], [8.0, 47, 3], [-5, 62, 2.5], [7.8, 70, 2.5]])


def staged_step(name, id, title, at, goal, r=7, turn=0, **k):
    s = json.load(open(os.path.join(SC, name + ".json")))
    s = {a: b for a, b in s.items() if a not in ("about", "at", "turn")}
    return L.step("scene", id, title, 0, goal, at=list(at), area=[at[0], at[1], r], entry=[at[0], at[1] - 3], clear=[], turn=turn, **{**s, **k})


def men(*rows):
    return [{"kind": k, "at": [x, z]} for k, x, z in rows]


# ------------------------------------------------------------------ the gap in the left wing
L.lamp("camp", "The Left Wing", 2, 6.4, 2)
L.step("fight", "gap", "The Gap", 1, "Lanka's men stand in our own camp. Throw them out", area=[0, -14, 12], entry=[0, -23],
       guards=men(("warrior", -2, -13), ("scout", 3, -14), ("shield", 0, -9)), more=[[1, [["captain", 0, -2], ["scout", -5, -3]], "Their captain! Three blows. Parry them all"], [1, [["warrior", 4, -3], ["shield", -4, -1], ["scout", 6, -9]], "The last of them, out of our own tents"]],
       done=("The camp is ours again", ""))
staged_step("ch9_order", "order", "Somebody Gave an Order", (0, 4), "Go to Nila", r=7)
L.d["folk"] += [{"at": [-3.2, 7.4], "yaw": 160, "look": "runner", "who": "nala", "clip": "Idle", "when": ["done:order", "!done:polite"]},
                {"at": [-5.0, 3.0], "yaw": 100, "look": "prince", "tint": "6a86a0", "who": "vibhishana", "clip": "Idle", "when": ["done:order", "!done:polite"]}]
for i, (x, z, look) in enumerate([(7.5, -2.5, "runner"), (9.0, 6.0, "elder"), (-8.5, -2.0, "runner"), (-9.0, 8.5, "runner"), (4.6, 10.4, "runner")]):
    L.d["folk"].append({"at": [x, z], "yaw": 40 * i, "look": look, "clip": "Idle", "when": ["done:gap"]})

# ------------------------------------------------------------------ the long trench, beside "Nila"
L.d["allies"] = [{"who": "false_nila", "when": ["done:order"], "until": ["done:polite"]}, {"who": "nila", "when": ["done:tied"], "until": ["done:cord"]}, {"who": "chapala", "when": ["done:cord"], "until": ["done:two"]}]
L.step("fight", "trench", "Both Ends of the Trench", 3, "Take back the trench", area=[2, 36, 13], entry=[2, 25], late=True,
       guards=men(("warrior", 0, 34), ("shield", 3, 36), ("scout", 1, 40), ("archer", 3, 46)),
       more=[[1, [["scout", 1, 21], ["warrior", 3, 20], ["captain", 0, 48]], "From behind as well! Nila keeps your back free"], [1, [["stalker", -2, 46], ["shield", 4, 47], ["warrior", 1, 50], ["archer", 1, 22]], "And from the front again"]], done=("Nobody stands in the first trench", ""))
L.step("fight", "works", "The Barricade", 4, "Break through the barricade", area=[1, 62, 13], entry=[1, 52], late=True,
       guards=men(("shield", -1, 62), ("shield", 3, 62), ("sorcerer", 1, 71), ("archer", -2, 69), ("archer", 4, 69)),
       more=[[2, [["brute", 1, 76], ["warrior", 4, 75], ["scout", -2, 75]], "Something heavy is coming down the trench"], [1, [["captain", -1, 76], ["captain", 4, 74], ["scout", 1, 52]], "Two captains, side by side. Parry one, and strike the other"]], done=("The barricade is down", ""))
L.lamp("lamp_works", "The Broken Barricade", 4, 2.2, 14)
staged_step("ch9_polite", "polite", "The Polite Nila", (3, 84), "Go on down the trench with Nila", r=6)
L.step("fight", "smoke", "Out of the Smoke", 5, "He has led you into an ambush. Fight your way out", area=[4, 86, 15], entry=[3, 84], late=True, awake=True,
       guards=men(("stalker", -4, 90), ("stalker", 11, 84), ("warrior", 5, 95), ("shield", 0, 95)),
       more=[[2, [["captain", 9, 95], ["scout", -5, 84], ["scout", 12, 90]], "Their captain! Parry all three of his blows"], [1, [["stalker", -5, 88], ["stalker", 12, 87], ["brute", 5, 97], ["sorcerer", 9, 98]], "The smoke is still full of them"]], done=("The smoke lifts", "Then where is the real Nila?"))

# ------------------------------------------------------------------ the shelter
B.append(["pillared_hall", 48, 104, math.pi / 2, 0.8, {"stone": "wood", "bays": [3, 1], "high": 3.6, "roof": True}])
L.keep.append([48, 104, 8])
L.d["trees"] += [["k_neem", 24, 97, 9], ["k_neem", 30.5, 106, 9.5], ["k_neem", 40.5, 91.5, 9.5], ["k_neem", 42, 113, 9]]
L.lamp("lamp_shelter", "Before the Shelter", 6, -14, -6)
L.step("fight", "shelter", "The Shelter", 6, "They are guarding something in that shelter. Get past them", area=[36, 103, 13], entry=[26, 97], late=True,
       guards=[{"kind": "warrior", "at": [30, 101], "beat": [[29, 98], [31, 109]]}, {"kind": "scout", "at": [37, 98], "beat": [[36, 97], [41, 99]]}, {"kind": "archer", "at": [42, 110], "looks": [200, 260]},
               {"kind": "shield", "at": [42, 101]}, {"kind": "captain", "at": [42, 105], "strolls": False}],
       more=[[1, [["captain", 28, 112], ["scout", 25, 110], ["warrior", 30, 113], ["shield", 26, 94]], "They have heard it in the field. More of them!"]], done=("The guards are gone", "Somebody is cursing inside."))
staged_step("ch9_tied", "tied", "The Real Nila", (43, 104), "Look into the shelter", r=4.5, turn=90)

# ------------------------------------------------------------------ the open field, with real fires at his side
L.step("line", "field", "Nila's Own Fires", 7, "Drive them off the field, with the real Nila beside you", area=[28, 128, 16], entry=[32, 116], **{"from": [31, 116], "to": [16, 150]}, wide=14,
       kinds=["warrior", "shield", "scout", "captain", "warrior", "archer", "scout", "brute", "warrior", "captain", "scout"], most=4, need=11, done=("The field is ours", "This time the fires at his side burn as they always do."))
L.lamp("lamp_field", "The Edge of the Field", 8, 5.5, 1)
staged_step("ch9_cord", "cord", "The Cord", (4, 168.4), "Something red lies in the mud of the next trench", r=3.4, turn=-37)

# ------------------------------------------------------------------ the shrine
sx, sz = SHRINE
L.step("fight", "steps", "Before the Shrine", 10, "Two captains hold the way to the shrine. Turn their blades aside", area=[-9, 187, 12], entry=[-2, 178], late=True,
       guards=men(("captain", -11, 190), ("captain", -7, 191), ("archer", -12, 195), ("scout", -6, 186)), more=[[1, [["shield", -12, 196], ["stalker", -7, 196]], "Two more, out of the shrine"], [1, [["captain", -10, 197], ["sorcerer", -7, 198], ["warrior", -4, 186]], "And their own captain"]], done=("The way to the shrine is open", ""))
L.lamp("shrine", "The Broken Steps", 11, 5.0, -4)
POOLS = [[-5.5, -8.5, 3.0, 2.6], [5.6, -4.6, 2.6, 3.0], [-5.8, 9.0, 2.6, 3.0], [3.6, 9.6, 3.4, 2.6], [-6.4, 0.6, 2.2, 2.4]]
extra(L, "mirror_shrine", "mirror", at=[sx, sz], half=[11, 15], pools=POOLS, spring=[10.6, 1.0])
for z, long, high in ((-11.4, 7.0, 5.2), (-4.4, 7.0, 3.4), (5.2, 6.0, 2.6), (12.0, 7.0, 6.0)):  # the wall that still stands, from the west to the north; its face to the camera
    B.append(["carved_wall", sx + 12.2, round(sz + z, 1), round(math.pi / 2, 3), 1.0, {"stone": "granite", "long": long, "high": high, "up": -0.4}])
B.append(["mandapa_ruin", sx + 19, sz + 9, -1.57, 1.1])
B.append(["statue", sx + 9.6, sz + 13.2, 2.6, 1.0, {"stone": "granite", "high": 3, "who": "guardian"}])
for x, z in ((8.0, -17.4), (7.0, 17.6)):
    B.append(["rail", sx + x, sz + z, 0.3 * x, 1.0, {"stone": "granite", "long": 3}])
L.keep += [[sx, sz, 19], [sx, sz + 14, 10], [sx - 19, sz - 12, 13], [sx - 20, sz + 2, 13], [sx - 8, sz - 22, 9]]  # the eye stands on the south-west side: nothing in its way
staged_step("ch9_two", "two", "Two Laghus", (sx, sz), "Follow the cord into the shrine", r=9)
T, F = [sx + 4, sz + 3], [sx - 4, sz + 3]
L.d["folk"] += [{"at": F, "yaw": 160, "look": "chapala", "who": "laghu", "clip": "Idle", "when": ["done:two", "!done:laghus"]}, {"at": T, "yaw": 200, "look": "chapala", "who": "laghu", "clip": "Idle", "when": ["done:two", "!done:laghus"]}]
extra(L, "two_laghus", "laghu_choice", at=[sx, sz + 3], opens=["laghus"], when=["done:two"], **{"true": T, "false": F})
L.step("solve", "laghus", "Which One?", 0, "Which of the two is Laghu? Go to him, and give him the cord", area=[sx, sz, 14], entry=[sx, sz - 2], clear=[])
staged_step("ch9_limps", "limps", "He Limps With the Left", (sx, sz), "Give Laghu his cord", r=16)
staged_step("ch9_teeth", "teeth", "Teeth Like Diamonds", (sx, sz), "Face the other one", r=16)
L.d["boss"] = {"takes": 220, "file": "face_thief", "at": [sx, sz], "ring": 15.0, "yard": [11, 15], "wake": 13.5, "burnt": 0, "ground": "face_thief", "lamp": "shrine", "goal": "Take every face from Vajradamshtra", "when": ["done:teeth"]}
staged_step("ch9_bird", "bird", "A Green Bird", (sx, sz), "It is over", r=18, after="boss")

# ------------------------------------------------------------------ the cliff
staged_step("ch9_brothers", "brothers", "Brothers", CLIFF, "Go up to the cliff. Vibhishana is sitting there alone", r=5)
L.step("reach", "edge", "Alone", 0, "Walk a few steps along the cliff", area=[-12, 257, 1.6], entry=[-11, 258], clear=[])
staged_step("ch9_wings_go", "wings", "The Feather", CLIFF, "Stay a little", r=9)
L.d["folk"].append({"at": [CLIFF[0] - 0.75, CLIFF[1] + 0.8], "yaw": 0, "look": "prince", "tint": "6a86a0", "who": "vibhishana", "clip": "Sit", "when": ["done:bird", "!done:brothers"]})
L.d["sky"]["own"] = {"mist": 0.25}
L.d["sky"]["changes"] += [{"after": "field", "time": "evening", "weather": "clouds"}, {"after": "teeth", "time": "dusk", "weather": "clear"}, {"after": "bird", "time": "moon_night", "weather": "clear"}]

# ------------------------------------------------------------------ off the path, on the right of the picture
L.d.setdefault("litter", [])
L.d["litter"] += [["black_banner", -1.8, 58.6, 10], ["wreck", 4.8, 58.5, 80], ["fire", -2.6, 72, 0], ["fire", 4.4, 31, 0], ["arrows", 1, 26, 0], ["banner", -3.2, 24, 200], ["lances", 4.8, 44, 30], ["fire", 40, 96, 0], ["arrows", 8, 90, 0], ["black_banner", 8.6, 80, 40]]
L.d["litter"] += [["wreck", 11.5, 30, 20], ["fire", 12.5, 32, 0], ["wreck", 17, 52, 130], ["fire", 11.4, 66, 0], ["chariot", -9, 50, 60], ["black_banner", 9.4, 40, 30], ["black_banner", 9.2, 62, 12], ["banner", -6.6, 45, 200],
                  ["wreck", 34, 134, 40], ["fire", 33, 137, 0], ["black_banner", 27, 143, 70], ["chariot", 20, 134, 20], ["fire", 9, 145, 0], ["black_banner", 14, 172, 20], ["fire", 3, 184, 0]]
L.trailed = L.d["trail"]
L.trailed += [[-4, 10, -28, 34, 3.0], [0, 84, -26, 104, 2.6], [10, 150, -18, 142, 2.6]]
side = {"offer": [-9, 14], "asks": "The left wing's standard lies in the mud. Win it back", "reward": "The left wing gathers round it again. Hanuman's petals for you", "gives": {"petals": 1}, "bag": {"balm": 2}, "heals": 1.0}
L.step("fight", "standard", "The Fallen Standard", 0, "Drive the looters away from the standard", main=False, after="order", side=side, area=[-30, 36, 10], entry=[-24, 30], late=True,
       clear=[[-30, 36, 9]], guards=men(("captain", -31, 38), ("shield", -28, 36), ("warrior", -33, 34), ("archer", -36, 41), ("scout", -27, 40)))
L.d["litter"].append(["banner", -30, 40, 20])
extra(L, "find", "charm", at=[-27, 105], what="jewel", tip="Pick it up", says="Chapala's charm. She'll be looking for it.", tells="Whoever only wears her face will not have it", smoke=True, gives={"mend": 0.1})
L.d["camps"].append({"id": "drum", "at": [-20, 141], "burnt": 0, "guards": men(("brute", -20, 143), ("sorcerer", -24, 145), ("warrior", -17, 139), ("shield", -23, 138))})
L.d["litter"].append(["drum", -22, 147, 0])
extra(L, "find", "chest", at=[-25.5, 148], what="chest", tip="Open it", tells="Healing herbs, taken from our own men", gives={"petals": 1})
L.keep += [[-30, 36, 10], [-27, 105, 4], [-20, 142, 9]]

extra(L, "far_lamps", "lanka_lamps", at=[20, 500], r=95, count=420, when=["done:bird"])
L.d["views"] = []
L.card("vajra", "The Diamond Teeth", "Valmiki's Ramayana", "Yuddha Kanda 53 and 54", "Vajradamshtra, \"he with the diamond fangs\", meets Angada in single combat. They fight with rocks and trees, then with their fists, and at last Angada strikes him down with a sword.\n\nThe Adhyatma Ramayana gives the same name to the rakshasa who once ruined the sage Shuka.\n\nThat he takes the faces of friends is our own.", "angada", [0.55, 0.5, 0.5], when=["done:bird"])
L.ending("You Get Used to the Weight", "The wings are gone. A small wing stays drawn in the metal of the mace.", quiet=True)
book = os.path.join(kit.ROOT, "stories", "cards.json")
cards = json.load(open(book))
cards["cards"].update(L.cards)
cards["order"] += [c for c in L.cards if c not in cards["order"]]
kit.dump(book, cards)
done(L)
# what the kit has strewn: none of Lanka's standards in our own camp, nothing big on the edge of the trench
way = os.path.join(kit.ROOT, "levels", "rw_stealer_of_faces.json")
d = json.load(open(way))
d["litter"] = [q for q in d["litter"] if not (q[0] == "wreck" and math.hypot(q[1] - 5, q[2] - 12.4) < 1 or q[0] == "black_banner" and math.hypot(q[1], q[2] - 4) < 17 or  5.0 < abs(q[1] - 1.6) < 9.5 and 15 < q[2] < 100 or 158 < q[2] < 192 and q[0] in ("wreck", "chariot"))]
kit.dump(way, d)
