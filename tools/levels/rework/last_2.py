"""Rama and Ravana, second of its parts: the field, the Ten-Faced Guard, the tenth face.

    tools/try.sh last_2        plan: page 4 of plans-ch10-11.md; scenes: tools/stage/ch10.py
The fight: slice/boss/ten.gd, numbers in tools/levels/bosses.py. Rama and Ravana fight far behind it ("duel")."""
import json, os
from base import Level, kit, shot, r1

kit.FAR[10] = kit.FAR[5]
SCENES = os.path.join(kit.ROOT, "stories", "scenes")
GIFTS = ["ashvins", "indra", "vayu", "varuna", "surya", "agni", "ocean", "garuda", "vishvakarma"]

L = Level("last_2", 5, "Rama and Ravana", [(0, 0, 10), (4, 20, 0), (0, 46, 19)], number=188, realm="field", sky=("morning", "clear"),
          source="Valmiki's Ramayana, Yuddha Kanda 100 to 108, and a side story", intro="The next morning, on the field before Lanka.", goal="Stand at Rama's back", wide=5.0,
          grown={g: 3 for g in GIFTS})
L.d["kicker"], L.d["chapter"] = "CHAPTER TEN", 10
L.d["mix"] = False
L.d["sky"]["changes"] = [{"after": "stand", "time": "dusk", "weather": "clouds"}, {"after": "boss", "time": "dusk", "weather": "clear"}]
L.d["sky"]["own"] = {"warm": 0.35, "wither": 0.75, "mist": 0.18}  # smoke and dust over everything


def scene(id, title, at, goal, file, turn=0, r=6, **k):
    d = json.load(open(os.path.join(SCENES, file + ".json")))
    return L.step("scene", id, title, 0, goal, cast=d["cast"], shots=d["shots"], turn=turn, at=list(at), area=[at[0], at[1], r], entry=list(at), clear=[], **k)


MID = (0, 46)
UP = lambda far, side: (r1(MID[0] + (far - side) * 0.7071), r1(MID[1] + (far + side) * 0.7071))  # away from the usual camera, and across its picture

L.lamp("tents", "The Tents", 0, -5.5, 2.5)
L.lamp("back", "At Rama's Back", 1, 3, 9)
scene("spear", "Lakshmana", (0, 0), "Go to Lakshmana", "ch10_lakshmana", after=None, r=7)
scene("gold", "The Chariot of the Gods", (2, 21), "Follow Rama to the field", "ch10_chariot_of_the_gods", r=6)
L.step("reach", "stand", "At Rama's Back", 1, "Go to your place at Rama's back", area=[2, 31, 5], entry=[2, 31], clear=[])
scene("fathers", "Nine Fathers", (0, 42), "Wait for the ten guards", "ch10_nine_fathers", turn=225, r=8)
L.boss("tenfaced", 2, "Hold off the ten guards at Rama's back", lamp="back", ring=16.0, when=["done:fathers"])
s = scene("face", "The Tenth Face", MID, "Go to him", "ch10_the_tenth_face", turn=225, r=16)
s["after"] = "boss"
L.meadows += [[*UP(27, t), 9] for t in range(-14, 15, 4)]  # nothing grows on the ridge: the two chariots must be seen
RIDGE = UP(27, -4)  # 4 m towards Rama's end: a hill closes the other end, and Ravana needs room to fall; the arrow is played up on the ridge; Angada turns round where he stands
d_ = json.load(open(os.path.join(SCENES, "ch10_the_arrow.json")))
a_ = L.step("scene", "arrow", "The Arrow", 2, "Turn round", cast=d_["cast"], shots=d_["shots"], turn=315, at=list(RIDGE), area=[MID[0], MID[1], 16], entry=list(MID), clear=[])
a_["after"] = "face"
L.lamp("after", "Where the Mask Lies", 2, -9, -9)

# Rama and Ravana drive on a long ridge behind the ring, where the usual camera sees both of them over the guard's shoulder
L.d["duel"] = list(MID)
L.mount(UP(27, -13), 15, 5.0, to=UP(27, 13), flat=8.5, step=0)

# ------------------------------------------------------------------ the field: what a night and a day of war have left of it
for far, side, kind, yaw, size in [(10, 28, "terrace_ruin", 2.36, 1.0), (-4, -28, "terrace_ruin", 0.6, 0.8)]:
    x, z = UP(far, side)
    L.d["buildings"].append([kind, x, z, yaw, size])
    L.keep.append([x, z, 6])
L.extra("breath", "after_ten", MID, when=["done:face"])
L.extra("battlefield", "war", (2, 34), far=44.0, tall=20, low=70, bare=[[0, 0, 7], [2, 10, 4], [4, 20, 8], [2, 31, 4], [0, 38, 5], [MID[0], MID[1], 17.5]] + [[*UP(27, t), 9] for t in (-12, -4, 4, 12)])
L.ending("Bring It to an End", "", quiet=True)
L.done()
