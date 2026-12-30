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


def scene(id, title, at, goal, file, turn=0, r=6, **k):
    d = json.load(open(os.path.join(SCENES, file + ".json")))
    return L.step("scene", id, title, 0, goal, cast=d["cast"], shots=d["shots"], turn=turn, at=list(at), area=[at[0], at[1], r], entry=list(at), clear=[], **k)


L.lamp("tents", "The Tents", 0, -5.5, 2.5)
L.lamp("back", "At Rama's Back", 1, 0, 6)
# LEFT: the scenes Lakshmana, The chariot of the gods, Nine fathers before the guard, The tenth face after him ("after": "boss")
L.step("reach", "stand", "At Rama's Back", 1, "Go to your place at Rama's back", area=[4, 22, 5], entry=[4, 22], clear=[])
L.boss("tenfaced", 2, "Hold off the ten guards at Rama's back", lamp="back", ring=16.0, when=["done:stand"])
L.d["duel"] = [0.0, 46.0]
L.ending("Bring It to an End", "", quiet=True)
L.done()
