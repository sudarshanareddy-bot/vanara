"""The Lamps of Ayodhya, part 3: Kishkindha at noon. The chariot stands on the field before the gate. Flowers from the mango hill,
then down to the river steps, where Tara waits: what he didn't tell his mother. The place is that of Farewell to Vali."""
import os
from kishkindha import *
import json


def staged(name, id, title, goal, area, at, turn, **more):
    """As in rework/kit.py; that name belongs to tools/levels/kit.py here."""
    q = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../slice/stories/scenes", name + ".json")))
    return {"type": "scene", "id": id, "title": title, "goal": goal, "area": area, "main": True, **{k: v for k, v in q.items() if k != "about"}, "at": at, "turn": turn, **more}


HILL = (31, 211)
FLOWERS = (HILL[0] + 2, HILL[1] + 1)
L = Level("home_3", 11, "The Lamps of Ayodhya", [(0, 2, 7), (0, 196, 5), HILL + (8,), STEPS + (8,)], number=35, realm="garden", sky=("day", "clear"),
          source="Valmiki's Ramayana, Yuddha Kanda 123; the talk is a side story", intro="Kishkindha, at noon. The chariot has come down on the field.", goal="Bring flowers to the river steps")
land(L, gaps=True)
streets(L)
L.d["buildings"] = [b for b in L.d["buildings"] if b[2] > 96]  # only what one sees from the field: the street behind the gate
L.mount(HILL, 13, 8.5, flat=7, step=5)
L.climb((10, 200, 0.3, 4), (19, 203, 2.2, 2.6), (24, 207, 5.5, 2.6), HILL + (8.4, 7), trail=1.4, bank=2)
L.d.update({"start": [-1.5, 203], "at_rest": True, "chapter": -1, "kicker": "CHAPTER ELEVEN", "number": 101})
L.lamp("field", "The Field", 0, 6.5, 206)
L.view("behind", HILL, (7, 7), yaw=-72, shows=15, tilt=15, high=2.8, climb=True)
L.extra("home_things", "things", things=[["chariot", 6.5, 193, 0, 1.0]])
L.extra("flower_place", "hill", FLOWERS, kind="mango", opens=["flowers"], lines=[
    ["Angada", "He used to fall asleep under this tree.", 3.6],
    ["Angada", "It's flowering again. It looks just as it did last year.", 4.2]])
SEAT = (STEPS[0], STEPS[1] + 1.2)
def who(w, x, z, face, clip="Idle", when=(), **k):
    return {"who": w, "at": [x, z], "face": face, "clip": clip, "when": list(when), **k}
GONE = ["!done:flowers"]
people = [who("sita", 3.6, 201.2, [6.4, 203.6]), who("rama", 2.2, 201.0, [6, 203]), who("lakshmana", 1.2, 199.6, [6, 203]), who("hanuman", -5.0, 197.5, [0, 204]),
          who("woman1", 6.4, 203.8, [3.6, 201.2], "Namaste"), who("woman2", 7.8, 203.0, [3.6, 201.2]), who("sugriva", 8.6, 204.6, [6.4, 203.8], "Talk"),
          who("nila", -7.5, 201, [-3, 190], "Idle"), who("child", -6.0, 203.5, [6.5, 193], "Look_Up"), who("mother", -6.9, 204.2, [6.5, 193], "Idle"), who("soldier", 5.0, 178, 180), who("soldier", -5.0, 178, 180),
          who("tara", STEPS[0], STEPS[1] - 0.2, 180, "Idle", ["!done:truth"]), who("tara", SEAT[0] + 0.75, SEAT[1] + 0.35, 0, "Sit", ["done:truth"])]
for p in people:  # nobody here wears a city dweller's body from the north: vanaras all
    p["who"] = {"woman1": "maid1", "woman2": "maid2"}.get(p["who"], p["who"])
L.extra("street_life", "life", people=people, chats=[
    {"at": [2.5, 202], "near": 7.0, "when": [], "lines": [["sita", "Come with us, all of you. There is room, and I would like you to see my home.", 4.8], ["sugriva", "They've been packing since they saw us in the sky.", 3.6]]}],
    rest={"at": [SEAT[0], SEAT[1], 4.5], "yaw": 0, "when": ["done:truth"], "tip": "Sit down beside her", "ends": True, "up": "Go back to the chariot together"}, opens=["stay"])
L.view("behind", (SEAT[0], SEAT[1] + 0.5), (6, 5), yaw=0, shows=9, tilt=9, high=2.1, climb=True, when=["done:truth"], secs=4.5)  # over their heads at the river
L.step("solve", "flowers", "Flowers for the river", 1, "Pick flowers on the mango hill", area=[HILL[0], HILL[1], 9], entry=list(FLOWERS))
L.d["tasks"].append(staged("ch11_truth", "truth", "What he didn't tell his mother", "Go down to the river steps, to your mother", [STEPS[0], STEPS[1] - 3.2, 3.0], [STEPS[0], STEPS[1] - 1.0], 0, after="flowers", room=9.0))
L.d["tasks"].append({"type": "solve", "id": "stay", "title": "By the river", "goal": "Sit down beside her", "area": [SEAT[0], SEAT[1], 5], "entry": list(SEAT), "main": True, "after": "truth"})
L.ending("By the River", "This time he did not go.", quiet=True)
L.done()
