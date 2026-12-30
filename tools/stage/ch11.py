"""The great moments of chapter 11 with hands and things, as patterns for its level."""
from stage import *

CHEST = "DEF-spine.003"

s = Stage("ch11_his_name", "Chapter 11, 'His name', from the moment Rama comes down from the throne. A flat floor, 4 m round [0, 0]; Rama comes from +z.", {
    "rama": (None, 0, 2.6, "angada"), "angada": (None, 0, 0, "rama"), "one": ("thing:armlet_green", 0, 0, {"hidden": True}), "other": ("thing:armlet_green", 0, 0, {"hidden": True})})
s.shot(4.0, raw([2.6, 1.8, -0.7], [0, 1.65, 1.0]), do={"rama": {"walk": (0, 0.62), "speed": 0.8, "face": "angada"}, "one": {"show": True, "in_hands": ["rama", "R"]}})
s.shot(4.6, over("angada", "rama", 1), ("rama", "Do you know what your name means?"), {"rama": {"clip": "Talk_1"}})
s.shot(6.0, over("rama", "angada", -1), ("angada", "An armlet. My father told me he'd wanted something he could always wear."), {"angada": {"clip": "Talk_1"}, "rama": {"clip": "Idle"}})
s.shot(5.6, raw([1.7, 1.75, -0.75], [0.1, 1.6, 0.25], to=[1.55, 1.73, -0.68]), None, {"rama": {"clip": "Fasten_Out", "hands": "fasten:angada"}, "angada": {"eyes": "rama"}},
       [(2.6, "one", {"in_hands": None, "on": ["angada", "L", 0.5]}), (3.6, "rama", {"clip": "Fasten_Back", "hands": {}})])
s.shot(6.0, over("angada", "rama", 1), ("rama", "He asked me to be good to you. I have thought of that every day."), {"rama": {"clip": "Talk_3"}, "other": {"show": True, "on": ["angada", "R", 0.5]}})
s.shot(5.0, over("rama", "angada", -1), ("angada", "You were. Even when I didn't want you to be."), {"angada": {"clip": "Talk_2"}, "rama": {"clip": "Idle"}})
s.shot(7.6, two("rama", "angada", -1, 3.0), [(3.4, "rama", "Live long, my son.")], {"angada": {"clip": "Knees_Down"}}, [(1.7, "angada", {"clip": "Knees_Low"}), (1.6, "rama", {"clip": "Bless_Out", "hands": "bless:angada"})])
s.save()

s = Stage("ch11_pearls", "Chapter 11, 'Pearls', at the last pillar. Flat floor; Sita comes from +z.", {
    "sita": (None, 0, 3.0, "hanuman"), "hanuman": (None, 0, 0, "sita"), "loop": "thing:pearls_held", "worn": "thing:pearls", "laghu_lame": (None, 1.5, 1.7, "sita")})
s.shot(4.6, raw([2.4, 1.6, -1.1], [0.0, 1.5, 1.2]), None, {"sita": {"walk": (0, 0.95), "speed": 0.85, "then": "Garland_Hold", "clip": "Walk"}, "loop": {"show": True, "in_hands": ["sita", "both"]}, "hanuman": {"clip": "Idle"}})
s.shot(8.0, over("hanuman", "sita", 1), ("sita", "You offered to carry me home, and I said that I would rather walk. So you went and fetched somebody who built me a road."), {"sita": {"clip": "Garland_Hold"}})
s.shot(7.4, two("sita", "hanuman", 1, 3.0), None, {"hanuman": {"clip": "Knees_Down"}}, [(1.4, "hanuman", {"clip": "Knees_Low"}), (1.9, "sita", {"clip": "Garland_On_Low"}), (4.1, "loop", {"show": False, "in_hands": None}), (4.1, "worn", {"show": True, "worn": ["hanuman", CHEST, 0, 0.21, 0]}), (6.0, "hanuman", {"clip": "Knees_Pray"})])
s.shot(4.2, on("hanuman", -40, 2.0), None, {"sita": {"at": (0.9, 1.4)}})
s.save()

s = Stage("ch11_two_sandals", "Chapter 11, 'Two sandals'. A meadow, flat for 4 m; Bharata comes from -z. Lakshmana's body stands in for Bharata.", {
    "rama": (None, 0, 0, "bharata"), "bharata": ("prince", 0, -1.6, "rama", {"who": "lakshmana"}), "left": ("thing:sandal_l", 0, 0, {"hidden": True}), "right": ("thing:sandal_r", 0, 0, {"hidden": True})})
s.shot(5.0, two("rama", "bharata", 1, up=-0.35), None, {"bharata": {"walk": (0, -0.95), "speed": 0.8, "then": "Hold"}, "left": {"show": True, "in_hands": ["bharata", "L", 0, 0.03, 0.03]}, "right": {"show": True, "in_hands": ["bharata", "R", 0, 0.03, 0.03]}},
       [(1.4, "bharata", {"clip": "Feet_Down"}), (3.6, "left", {"in_hands": None, "from": [0.13, 0, -0.17], "face": [0.13, -9]}), (4.1, "right", {"in_hands": None, "from": [-0.13, 0, -0.17], "face": [-0.13, -9]})])
s.shot(6.4, raw([1.1, 0.5, -1.0], [0, 0.22, 0.0]), None, {"rama": {"clip": "Step_In"}, "bharata": {"clip": "Knees_Low", "blend": 0}, "left": {"from": [0.13, 0, -0.17]}, "right": {"from": [-0.13, 0, -0.17]}}, fov=38)
s.shot(7.0, two("rama", "bharata", 1), None, {"rama": {"clip": "Lift"}, "bharata": {"clip": "Knees"}}, [(1.4, "bharata", {"clip": "Knees_Up"}), (3.6, "rama", {"clip": "Shoulders_Out", "hands": "shoulders:bharata"})])
s.save()

s = Stage("ch11_needed_at_home", "Chapter 11, 'You are needed at home': Rama's own garland. The road at the gate, flat for 3 m.", {
    "rama": (None, 0, 0.75, "angada"), "angada": (None, 0, 0, "rama"), "his": ("thing:flowers", 0, 0), "loop": "thing:flowers_held", "worn": "thing:flowers"})
s.shot(6.4, over("angada", "rama", 1), ("rama", "You will always have a door here."), {"his": {"worn": ["rama", CHEST, 0, 0.21, 0]}, "rama": {"clip": "Idle"}})
s.shot(8.8, two("rama", "angada", 1), None, {"rama": {"clip": "Garland_Off"}, "angada": {"clip": "Idle"}}, [(1.3, "his", {"worn": None, "show": False}), (1.3, "loop", {"show": True, "in_hands": ["rama", "both"], "within": 0.01}), (4.0, "rama", {"clip": "Garland_On"}), (4.6, "angada", {"clip": "Bow_Head"}),
       (6.3, "loop", {"show": False}), (6.3, "worn", {"show": True, "worn": ["angada", CHEST, 0, 0.21, 0]})])
s.shot(4.0, on("angada", 35, 2.0), None, {"angada": {"clip": "Idle"}})
s.save()

s = Stage("ch11_smallest_mace", "Chapter 11, 'The smallest mace', by the rock with the scratches (the rock at -z of Sugriva in the last pictures). Then Tara's instrument, for 'Dinner'.", {
    "sugriva": (None, 0, 0, "angada"), "angada": (None, 0, 1.15, "sugriva"), "wrap": "thing:wrap", "open": "thing:wrap_open", "toy": "thing:small_mace", "tara": (None, 6, 0, (6, 9))})
s.shot(6.6, two("sugriva", "angada", 1, 2.6), None, {"sugriva": {"clip": "Unwrap"}, "wrap": {"show": True, "in_hands": ["sugriva", "L", 0, 0.05, 0, 90]}},
       [(2.6, "wrap", {"show": False}), (2.6, "open", {"show": True, "in_hands": ["sugriva", "L", 0, 0.03, 0]}), (2.6, "toy", {"show": True, "in_hands": ["sugriva", "L", 0.02, 0.06, -0.08, 60, 90]}), (4.8, "sugriva", {"clip": "Give_Out"})])
s.shot(6.4, over("sugriva", "angada", 1), ("angada", "It's good. It's a bit heavy at the front."), {"angada": {"clip": "Weigh", "blend": 0}, "sugriva": {"clip": "Idle", "blend": 0}, "open": {"show": False}, "toy": {"in_hands": None, "fist": ["angada", "R"]}}, [(3.7, "angada", {"clip": "Stroke"})])
s.shot(5.0, two("sugriva", "angada", 1, 2.6), None, {"toy": {"show": False}, "angada": {"at": (0, 0.82), "clip": "Measure_Out", "hands": "bless:sugriva"}}, [(3.0, "angada", {"clip": "Scratch", "hands": {}})])
s.shot(5.0, on("tara", 30, 2.4, up=-0.25), None, {"tara": {"clip": "Veena"}})
s.shot(4.0, on("sugriva", 40, 2.4), None, {"sugriva": {"clip": "Strap"}})
s.save()
