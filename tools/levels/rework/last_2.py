"""Rama and Ravana, second of its parts: the field, the Ten-Faced Guard, the tenth face.

    tools/try.sh last_2        plan: page 4 of plans-ch10-11.md; scenes: tools/stage/ch10.py
The fight: slice/boss/ten.gd, numbers in tools/levels/bosses.py. Rama and Ravana fight far behind it ("duel")."""
import json, os
from base import Level, kit, shot, r1

kit.FAR[10] = kit.FAR[5]
SCENES = os.path.join(kit.ROOT, "stories", "scenes")
GIFTS = ["ashvins", "indra", "vayu", "varuna", "surya", "agni", "ocean", "garuda", "vishvakarma"]

L = Level("last_2", 5, "Rama and Ravana", [(0, 0, 10), (4, 22, 0), (2, 58, 17), (-6, 98, 16), (0, 138, 22)], number=188, realm="field", sky=("morning", "clear"),
          source="Valmiki's Ramayana, Yuddha Kanda 100 to 108, and a side story", intro="The next morning, on the field before Lanka.", goal="Stand at Rama's back", wide=5.0,
          grown={g: 3 for g in GIFTS})
L.d["kicker"], L.d["chapter"], L.kick = "CHAPTER TEN", 10, "CHAPTER TEN"
L.d["mix"] = False
L.d["gift"] = "vishvakarma"  # until the Ten-Faced Guard: there all nine come one after the other (slice/boss/tenfaced.json)
L.d["sky"]["changes"] = [{"after": "stand", "time": "dusk", "weather": "clouds"}, {"after": "boss", "time": "dusk", "weather": "clear"}]
L.d["sky"]["own"] = {"warm": 0.35, "wither": 0.75, "mist": 0.18}  # smoke and dust over everything


def scene(id, title, at, goal, file, turn=0, r=6, **k):
    d = json.load(open(os.path.join(SCENES, file + ".json")))
    return L.step("scene", id, title, 0, goal, cast=d["cast"], shots=d["shots"], turn=turn, at=list(at), area=[at[0], at[1], r], entry=list(at), clear=[], **k)


MID = (0, 138)
UP = lambda far, side: (r1(MID[0] + (far - side) * 0.7071), r1(MID[1] + (far + side) * 0.7071))  # away from the usual camera, and across its picture

L.lamp("tents", "The Tents", 0, -5.5, 2.5)
L.lamp("line", "The Broken Line", 2, 8, -15)
L.lamp("back", "At Rama's Back", 4, 9, -23)
scene("spear", "Lakshmana", (0, 0), "Go to Lakshmana", "ch10_lakshmana", after=None, r=7)
scene("gold", "The Chariot of the Gods", (2, 21), "Follow Rama to the field", "ch10_chariot_of_the_gods", r=6)
# ------------------------------------------------------------------ the way of the golden chariot: two battles, and one off the road
L.step("line", "front", "The Way for the Chariot", 2, "Push their line back and open the way for Rama", area=[2, 50, 14], entry=[2, 44], **{"from": [2, 42], "to": [0, 74], "wide": 13, "kinds": ["warrior", "shield", "scout", "captain", "warrior", "archer", "shield", "scout"], "most": 4, "need": 14, "begin": 0.25,
       "cries": ["Make way for the chariot!", "Hold the line!", "For Rama!"]})
L.extra("breath", "after_front", (0, 74), when=["done:front"])
L.step("fight", "black", "The Black Standards", 3, "Break Ravana's own guard", guards=[{"kind": k, "at": L.at(3, x, z)} for k, x, z in [("captain", 0, 5), ("shield", -4, 1), ("shield", 4, 1), ("sorcerer", 0, 11)]],
        more=[[1, [["stalker", *L.at(3, -9, 8)], ["stalker", *L.at(3, 9, 8)], ["archer", *L.at(3, 0, 14)]], "Stalkers! Step out of the ring, then strike while they are stuck", 0.25],
              [1, [["brute", *L.at(3, 0, 13)], ["scout", *L.at(3, -8, 6)], ["scout", *L.at(3, 8, 6)]], "A giant with two at his side. Turn his swing aside, and it hits his own men", 0.25]])
L.extra("breath", "after_black", L.at(3), when=["done:black"])
# on the way, not aside: whoever passed them by had their archer at his back during the next fights
DRUM = L.step("fight", "drummers", "The Drummers in the Hollow", 2, "Get the drummers out", area=[-23, 68, 8], entry=[-23, 68], clear=[[-23, 68, 8]], late=True, after="front", intro="The drums have gone quiet on the left. Somebody has cut the drummers off.",
       guards=[{"kind": "captain", "at": [-25, 71]}, {"kind": "warrior", "at": [-21, 72]}, {"kind": "scout", "at": [-27, 66]}, {"kind": "archer", "at": [-28, 72]}],
       more=[[1, [["shield", -25, 74], ["brute", -22, 75], ["scout", -29, 69]], "More of them run up to the hollow!", 0.3]], done=("The drums are beating again", ""))
L.d["tasks"].remove(DRUM)
BLACK = next(t for t in L.d["tasks"] if t["id"] == "black")
BLACK["after"] = "drummers"
L.d["tasks"].insert(L.d["tasks"].index(BLACK), DRUM)
L.last = "black"
L.extra("find", "cup", (-10, -8), what="jar", tip="Look", near=2.4, says="Laghu's cup. He carried water to Rama in it every evening, down by the sea.", tells="He fills it, and sets it back where it stood", gives={"petals": 1})
L.extra("find", "shield_", (30, 100), what="mace", tip="Look", near=2.4, says="One of ours held this place alone. Nobody saw it. I see it now.", tells="He sets the mace upright, so that they will find him", gives={"mend": 0.2})
L.step("reach", "stand", "At Rama's Back", 4, "Go to your place at Rama's back", area=[2, 120, 5], entry=[2, 116], clear=[])
scene("fathers", "Nine Fathers", (0, MID[1] - 4), "Wait for the ten guards", "ch10_nine_fathers", turn=225, r=8)
L.boss("tenfaced", 4, "Hold off the ten guards at Rama's back", lamp="back", ring=19.0, when=["done:fathers"])
s = scene("face", "The Tenth Face", MID, "Go to him", "ch10_the_tenth_face", turn=225, r=16)
s["after"] = "boss"
L.meadows += [[*UP(27, t), 9] for t in range(-14, 15, 4)]  # nothing grows on the ridge: the two chariots must be seen
L.meadows += [[0, 0, 15], [3, 22, 16]]  # no tree over Lakshmana, none in which the chariot of the gods comes down
RIDGE = UP(27, -4)  # 4 m towards Rama's end: a hill closes the other end, and Ravana needs room to fall; the arrow is played up on the ridge; Angada turns round where he stands
d_ = json.load(open(os.path.join(SCENES, "ch10_the_arrow.json")))
a_ = L.step("scene", "arrow", "The Arrow", 4, "Turn round", cast=d_["cast"], shots=d_["shots"], turn=315, at=list(RIDGE), area=[MID[0], MID[1], 16], entry=list(MID), clear=[])
a_["after"] = "face"
L.lamp("after", "Where the Mask Lies", 4, -11, -11)

# Rama and Ravana drive on a long ridge behind the ring, where the usual camera sees both of them over the guard's shoulder
L.d["duel"] = list(MID)
L.mount(UP(27, -13), 15, 5.0, to=UP(27, 13), flat=8.5, step=0)

# ------------------------------------------------------------------ the field: what a night and a day of war have left of it
L.extra("breath", "after_ten", MID, when=["done:face"])
# the field takes part: stray arrows of Ravana from the second face on, and halfway the ground splits and burns
L.extra("torn_field", "torn", MID, cracks=[[[-15, 3], [-7, 5], [1, 2], [9, 5], [16, 2]], [[-12, -10], [-4, -6], [3, -8], [12, -12]], [[5, 15], [3, 8], [6, -1], [2, -14]]], strays=1, tears=5, still=9)
L.extra("battlefield", "war", (0, 70), far=92.0, tall=44, low=150, bare=[[0, 0, 7], [2, 10, 4], [4, 22, 8], [2, 34, 5], [2, 44, 9], [2, 58, 14], [0, 72, 12], [-6, 98, 14], [-3, 84, 5], [-23, 68, 9], [2, 118, 6], [0, 128, 6], [MID[0], MID[1], 20.5]] + [[*UP(27, t), 9] for t in (-12, -4, 4, 12)])
L.extra("battlefield", "edge", MID, far=33.0, tall=16, low=20, seed=9, bare=[[MID[0], MID[1], 20.5], [0, MID[1] - 24, 7]] + [[*UP(27, t), 9] for t in (-12, -4, 4, 12)])
L.ending("Ravana Has Fallen", "", quiet=True)
L.done()
