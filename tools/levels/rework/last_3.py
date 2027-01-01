"""Rama and Ravana, third of its parts: after the arrow. No fight any more: he carries wood, walks, and lets the mace sink.

    tools/try.sh last_3        words: script/new/chapter-10.md; scenes: tools/stage/ch10_after.py"""
import json, os
from base import Level, kit, shot, r1

kit.FAR[10] = kit.FAR[5]
SCENES = os.path.join(kit.ROOT, "stories", "scenes")

L = Level("last_3", 5, "Rama and Ravana", [(0, 0, 13), (9, 40, 9), (0, 88, 17), (-9, 130, 9), (2, 172, 11)], number=189, realm="field", sky=("evening", "clear"),
          source="Valmiki's Ramayana, Yuddha Kanda 109 to 120, and a side story", intro="Ravana is dead. It is quiet on the field.", goal="Go to Rama", wide=4.6)
L.d["kicker"], L.d["chapter"], L.kick = "CHAPTER TEN", 10, "CHAPTER TEN"
L.d["mix"] = False
L.d["gift"], L.d["grown"] = "vishvakarma", {"vishvakarma": 3}  # his until the last scene of part 3
L.d["sky"]["changes"] = [{"after": "wood", "time": "dusk", "weather": "clear"}, {"after": "button", "time": "morning", "weather": "clear"}, {"after": "foot", "time": "day", "weather": "clouds"},
                         {"after": "fire", "time": "evening", "weather": "clear"}, {"after": "who", "time": "night", "weather": "clear"}, {"after": "sleep", "time": "morning", "weather": "clear"}]


def scene(id, title, i, goal, file, dx=0, dz=0, turn=0, r=6, **k):
    d = json.load(open(os.path.join(SCENES, file + ".json")))
    at = L.at(i, dx, dz)
    return L.step("scene", id, title, i, goal, cast=d["cast"], shots=d["shots"], turn=turn, at=list(at), area=[at[0], at[1], r], entry=list(at), clear=[[at[0], at[1], 8]], **({"set": d["set"]} if "set" in d else {}), **k)


def walk(id, title, i, goal, dx=0, dz=0, r=3.5):
    at = L.at(i, dx, dz)
    return L.step("reach", id, title, i, goal, area=[at[0], at[1], r], entry=list(at), clear=[])


L.lamp("field", "Where Ravana Lies", 0, -9, 4)
L.lamp("garden", "The Burnt Garden", 1, -7, -4)
L.lamp("host", "Among the Host", 2, 11, -9)
L.lamp("camp3", "The Camp", 3, 6, -5)

scene("brother", "He Is My Brother Too", 0, "Go to Rama", "ch10_my_brother_too", after=None, r=9)
PYRE = L.at(0, 5, 7.4)
L.step("carry", "wood", "The Fire of a King", 0, "Carry wood for Ravana's fire", items=[list(L.at(0, -8, -3)), list(L.at(0, -5, -8)), list(L.at(0, 8, -6))], to=[[PYRE[0], PYRE[1], 0]], what="sandalwood", name="Wood for the fire", pace=0.75, makes="pyre")
scene("kings_fire", "The Fire of a King", 0, "Stand with Vibhishana", "ch10_kings_fire", dx=5, dz=4, r=7)
walk("to_garden", "The Burnt Garden", 1, "Something moves in the smoke behind the palace", dz=-7)
scene("button", "The Same Button", 1, "See who is there", "ch10_same_button", r=6)
scene("sita", "Sita Hears It", 1, "Wait for the morning", "ch10_sita_hears", r=40)
walk("to_host", "The Whole Army Waits", 2, "Go to the others on the field", dx=-2, dz=-12, r=4)
scene("foot", "On Foot", 2, "Stand among your people", "ch10_on_foot", r=11)
scene("fire", "The Fire", 2, "Stay with Rama and Sita", "ch10_the_fire", r=14)
walk("to_edge", "The Evening", 2, "Go to Jambavan at the edge of the field", dx=-6, dz=8, r=3)
scene("who", "Who He Is", 2, "Listen", "ch10_who_he_is", dx=-3, dz=4, r=12)
walk("to_camp", "Come Back and Sit Down With Me", 3, "Go back to Chapala, as she asked you to", dz=-6)
scene("sleep", "As If From Sleep", 3, "Sit down beside Chapala", "ch10_as_from_sleep", r=7)
walk("to_street", "A Street in Lanka", 4, "Go into the city", dz=-9)
L.step("carry", "stones", "Clear the Street", 4, "Help them carry the fallen stones out of the street", items=[list(L.at(4, -4, -3)), list(L.at(4, 4.5, -1)), list(L.at(4, -3, 4))], to=[[*L.at(4, 7.5, -6), 0]], what="block", name="A fallen stone", pace=0.7)
scene("lines", "Nine Lines", 4, "Go to the girl in the doorway", "ch10_nine_lines", dz=4, r=5)

# ------------------------------------------------------------------ places
for dx, dz, yaw, size in [(-9.5, 7, 2.2, 0.9), (3, 9.5, 3.14, 0.8)]:
    x, z = L.at(1, dx, dz)
    L.d["buildings"].append(["terrace_ruin", x, z, yaw, size])
    L.keep.append([x, z, 6])
for i, (dx, dz, yaw) in enumerate([(-13, 2, 1.57), (-13, 13, 1.57), (-2, 19, 3.14), (9, 19, 3.14)]):
    L.build("wl_house_" + "bbbb"[i], 4, dx, dz, yaw)
W = lambda i, dx, dz, r: [*L.at(i, dx, dz), r]
L.extra("stage_things", "door", L.at(4, 0, 6.2), things=[["broken_step", *L.at(4, 0, 6.2), 180, 1.0, 2.6, 1.2, 0.55]])
L.extra("find", "horse_cart", L.at(1, 7, -4), what="jar", tip="Look", near=2.4, says="Somebody watered this garden every day. There is one green shoot by the wall.", tells="He pours the last water from the jar over it", gives={"petals": 1})
L.extra("battlefield", "war", (0, 40), far=70.0, tall=24, low=70, bare=[W(0, 0, 0, 14), W(1, 0, 0, 10), W(2, 0, 0, 20), W(3, 0, 0, 10), W(4, 0, 0, 40), [4, 20, 5], [5, 60, 5], [-5, 110, 5]])
L.ending("The Last Battle", "The war is over. Sita is free, and those who fell for her got up again.")
L.done()
