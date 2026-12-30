"""The great moments of chapter 11 with hands and things, as patterns for its level."""
from stage import *

CHEST = "DEF-spine.003"
BHARATA = "bharata" if os.path.exists(os.path.join(OUT, "../../characters/bharata.json")) else "lakshmana"  # until his own body has come

HALL = ["laghu_lame", "chapala", "jambavan", "nila"]


def row(cast, who, x, z0, step, face):
    """A row of people who look on."""
    for k, w in enumerate(who):
        cast[w] = (None if w in LOOK else "runner", x, z0 + step * k, face)
    return cast


# The hall of Ayodhya: pillars 4 m apart at x -2 and 2, z -2, 2, 6; the throne's step begins at z 3.4 and is 0.16 high, its seat at 4.65
cast = {"rama": (None, 0.5, 4.2, (0.5, 0), {"clip": "Bench", "who": "rama_king"}), "sita": (None, -0.5, 4.2, (-0.5, 0), {"clip": "Bench"}), "angada": (None, 0, 0, (0, 9)),
        "priest": ("runner", 1.15, 3.95, (0.5, 4.4), {"who": "hermit"}), "jar": "thing:cup", "lakshmana": (None, 2.6, 4.9, (0, 0)), "bharata": ("prince", -2.6, 4.9, (0, 0), {"who": BHARATA}),
        "sugriva": (None, -1.5, 0.1, (0, 4)), "gold": "thing:garland_slim", "one": ("thing:armlet_green", 0, 0, {"hidden": True}), "other": ("thing:armlet_green", 0, 0, {"hidden": True})}
for i in ("rama", "sita"):
    cast[i][4]["at"] = [cast[i][1], 0.16, cast[i][2]]
row(cast, ["hanuman", "nila", "nala"], -3.6, -1.0, 1.1, (0, 1.5)); row(cast, ["jambavan", "chapala", "laghu_lame"], 3.6, -1.0, 1.1, (0, 1.5))
s = Stage("ch11_his_name", "Chapter 11, 'His name': the coronation, and what Rama gives to Angada. The hall of rw_home_4.", cast)
s.shot(6.0, raw([0.3, 2.3, -7.2], [0, 1.5, 3.4], to=[0.2, 2.1, -5.4]), None, {"gold": {"worn": ["sugriva", CHEST, 0, 0.21, 0]}, "rama": {"clip": "Bench"}, "sita": {"clip": "Bench"}, "jar": {"show": True, "size": 2.6, "in_hands": ["priest", "both"]}, "priest": {"clip": "Hold"}}, fov=44)
s.shot(6.6, raw([-0.9, 1.65, 1.7], [0.1, 1.28, 4.5], to=[-0.75, 1.6, 2.1]), None, {"rama": {"clip": "Bench"}, "sita": {"clip": "Bench"}, "priest": {"clip": "Hold", "hands": {"L": ["rama", "DEF-head", 0.10, 0.36, 0.05], "R": ["rama", "DEF-head", -0.10, 0.36, 0.05]}}}, [(2.6, "rama", {"hands": {"L": ["sita", "DEF-hand.R", 0, 0.02, 0]}})], fx=[[0.3, "petals", [0, 3.6, 4.2], 1.0]])
s.shot(5.4, raw([2.5, 1.8, -0.9], [0.1, 1.5, 1.7]), None, {"priest": {"clip": "Hold", "hands": {}}, "sita": {"clip": "Bench"}, "rama": {"at": (0.3, 2.9), "blend": 0, "hands": {}, "walk": (0, 0.72), "speed": 0.8, "face": "angada"}, "one": {"show": True, "in_hands": ["rama", "R"]}})
s.shot(4.6, over("angada", "rama", 1, apart=27), ("rama", "Do you know what your name means?"), {"rama": {"clip": "Talk_1"}})
s.shot(6.0, over("rama", "angada", -1), ("angada", "An armlet. My father told me he'd wanted something he could always wear."), {"angada": {"clip": "Talk_1"}, "rama": {"clip": "Idle"}})
s.shot(5.6, raw([1.7, 1.75, -0.75], [0.1, 1.6, 0.25], to=[1.55, 1.73, -0.68]), None, {"rama": {"clip": "Fasten_Out", "hands": "fasten:angada"}, "angada": {"eyes": "rama"}},
       [(2.6, "one", {"in_hands": None, "on": ["angada", "L", 0.5]}), (3.6, "rama", {"clip": "Fasten_Back", "hands": {}})])
s.shot(6.0, over("angada", "rama", 1, apart=27), ("rama", "He asked me to be good to you. I have thought of that every day."), {"rama": {"clip": "Talk_3"}, "other": {"show": True, "on": ["angada", "R", 0.5]}})
s.shot(5.0, over("rama", "angada", -1), ("angada", "You were. Even when I didn't want you to be."), {"angada": {"clip": "Talk_2"}, "rama": {"clip": "Idle"}})
s.shot(8.6, two("rama", "angada", -1, 3.0), [(3.4, "rama", "Live long, my son.")], {"angada": {"clip": "Knees_Down"}}, [(1.7, "angada", {"clip": "Knees_Low"}), (1.6, "rama", {"clip": "Bless_Out", "hands": "bless:angada"})])
s.save()

s = Stage("ch11_pearls", "Chapter 11, 'Pearls', at the last pillar of the hall (pillars at x -2 and 2, z 2.8). Sita comes from +z.", {
    "sita": (None, 0, 3.0, "hanuman"), "hanuman": (None, 0, 0, "sita"), "loop": "thing:pearls_held", "worn": "thing:pearls", "laghu_lame": (None, 1.5, 1.7, "sita"), "angada": (None, 2.4, 1.0, "sita"), "rama": (None, 0.5, 8.2, (0, 0), {"who": "rama_king"})})
s.shot(4.4, on("rama", 24, 2.4), ("rama", "Give them to whomever you like."), {"rama": {"clip": "Talk_1"}, "sita": {"at": (-0.6, 7.4), "face": "rama"}, "loop": {"show": True, "in_hands": ["sita", "both"]}})
s.shot(5.4, raw([1.9, 1.6, -1.5], [0.0, 1.5, 1.6]), None, {"sita": {"at": (0, 4.0), "walk": (0, 0.95), "speed": 0.85, "then": "Garland_Hold", "clip": "Walk", "face": "hanuman"}, "hanuman": {"clip": "Idle"}}, [(1.4, "hanuman", {"face": (-3.0, 0.6)}), (3.2, "hanuman", {"face": "sita"})])
s.shot(8.4, over("hanuman", "sita", 1), ("sita", "You offered to carry me home, and I said that I would rather walk. So you went and fetched somebody who built me a road."), {"sita": {"clip": "Garland_Hold"}})
s.shot(7.4, two("sita", "hanuman", 1, 3.0), None, {"hanuman": {"clip": "Knees_Down"}}, [(1.4, "hanuman", {"clip": "Knees_Low"}), (1.9, "sita", {"clip": "Garland_On_Low"}), (4.1, "loop", {"show": False, "in_hands": None}), (4.1, "worn", {"show": True, "worn": ["hanuman", CHEST, 0, 0.21, 0]})])
s.shot(4.2, on("hanuman", -40, 2.0), None, {"sita": {"at": (0.75, 2.5), "face": "laghu_lame", "clip": "Idle"}})
s.shot(3.8, over("laghu_lame", "sita", 1), ("sita", "And you were in the tree."), {"laghu_lame": {"face": "sita"}, "sita": {"clip": "Talk_1"}, "hanuman": {"clip": "Knees_Up"}})
s.shot(4.8, over("sita", "laghu_lame", -1), ("laghu_lame", "Yes. I didn't do anything. I just told somebody."), {"laghu_lame": {"clip": "Talk_1"}, "sita": {"clip": "Idle"}})
s.shot(4.4, over("laghu_lame", "sita", 1), ("sita", "That was how it began. All this."), {"sita": {"clip": "Talk_2"}, "laghu_lame": {"clip": "Idle"}})
s.shot(5.0, raw([-0.2, 1.25, 1.55], [1.5, 1.05, 1.7]), None, {"laghu_lame": {"clip": "Look_Up"}})
s.save()

cast = {"rama": (None, 0, 0, "bharata"), "bharata": ("prince", 0, -9.0, "rama", {"who": BHARATA}), "left": ("thing:sandal_l", 0, 0, {"hidden": True}), "right": ("thing:sandal_r", 0, 0, {"hidden": True}),
        "sita": (None, -1.9, 0.35, (0, -9)), "lakshmana": (None, 1.15, 0.85, (0, -9)), "sugriva": (None, 3.0, 0.2, "rama"), "angada": (None, 3.75, 0.55, "rama"), "hanuman": (None, -2.6, 1.5, "rama")}
s = Stage("ch11_two_sandals", "Chapter 11, 'Two sandals'. A meadow, flat for 9 m; Bharata comes from -z.", cast)
on_head = lambda side: {"show": True, "worn": ["bharata", "DEF-head", side * 0.055, 0.215, 0.0, 0]}
s.shot(4.6, raw([1.5, 1.75, 2.3], [0.0, 1.2, -5.0], to=[1.35, 1.72, 2.0]), None, {"bharata": {"walk": (0, -2.1), "speed": 2.6, "clip": "Jog_Fwd", "then": "Idle", "soft": [0, 1.3]}, "left": on_head(1), "right": on_head(-1)}, fov=40)
s.shot(4.0, on("bharata", 16, 2.3), None, {"left": on_head(1), "right": on_head(-1)})
s.shot(8.4, over("rama", "bharata", -1), ("bharata", "They wanted me to be king. I put your sandals on the throne, and slept on the floor beside it. For fourteen years."),
       {"bharata": {"at": (0, -1.6), "clip": "Hold"}, "left": {"worn": None, "in_hands": ["bharata", "L", 0, 0.03, 0.03]}, "right": {"worn": None, "in_hands": ["bharata", "R", 0, 0.03, 0.03]}})
s.shot(5.0, two("rama", "bharata", 1, up=-0.35), None, {"bharata": {"walk": (0, -0.95), "speed": 0.8, "then": "Hold", "face": "rama"}},
       [(1.4, "bharata", {"clip": "Feet_Down"}), (3.6, "left", {"in_hands": None, "from": [0.13, 0, -0.17], "face": [0.13, -9]}), (4.1, "right", {"in_hands": None, "from": [-0.13, 0, -0.17], "face": [-0.13, -9]})])
s.shot(6.4, raw([1.1, 0.5, -1.0], [0, 0.22, 0.0]), None, {"rama": {"clip": "Step_In"}, "bharata": {"clip": "Knees_Low", "blend": 0}, "left": {"from": [0.13, 0, -0.17]}, "right": {"from": [-0.13, 0, -0.17]}}, fov=38)
s.shot(3.6, raw([-0.75, 1.95, 1.75], [0, 1.25, -0.9]), None, {"rama": {"clip": "Lift"}, "bharata": {"clip": "Knees"}}, [(1.4, "bharata", {"clip": "Knees_Up"})])
s.shot(6.6, over("rama", "bharata", -1), ("bharata", "It's all still there. I've only looked after it. You can have it back now."), {"bharata": {"clip": "Talk_1"}, "rama": {"clip": "Idle"}})
s.shot(5.6, two("rama", "bharata", 1, 2.6), None, {"rama": {"clip": "Shoulders_Out", "hands": "shoulders:bharata"}, "bharata": {"clip": "Idle"}})
s.shot(4.8, over("angada", "sugriva", 1), ("angada", "What is it, uncle?"), {"sugriva": {"clip": "Bow_Head"}, "angada": {"face": "sugriva", "clip": "Talk_1"}, "rama": {"hands": {}, "clip": "Shoulders_Back"}})
s.shot(9.0, on("sugriva", 24, 1.9), ("sugriva", "He never asked me for the throne. Vali. When he came out of that cave, I should've got up from it at once. Before I said one word."), {"sugriva": {"clip": "Idle"}, "angada": {"clip": "Idle"}, "rama": {"clip": "Idle"}})
s.shot(4.0, raw([3.7, 1.7, -2.7], [2.1, 1.4, -0.1]), None, {"bharata": {"at": (1.1, -0.95), "walk": (2.35, -0.45), "speed": 0.9, "then": "Idle", "face": "sugriva"}, "sugriva": {"face": "bharata"}})
s.shot(6.0, over("sugriva", "bharata", 1), ("bharata", "You're Sugriva. We were four brothers. Now we're five."), {"bharata": {"clip": "Talk_2"}})
s.shot(3.6, over("bharata", "sugriva", -1), None, {"sugriva": {"clip": "Idle"}, "bharata": {"clip": "Idle"}})
s.save()

s = Stage("ch11_needed_at_home", "Chapter 11, 'You are needed at home'. The road before the gate, early; the gate is at +z 8. Angada goes to -z.", {
    "rama": (None, 0, 0.75, "angada"), "angada": (None, 0, 0, "rama"), "his": ("thing:flowers", 0, 0), "loop": "thing:flowers_held", "worn": "thing:flowers",
    "sugriva": (None, -3.0, -5.6, (-3.0, -4.6)), "p1": ("thing:pack", -2.5, -4.75), "p2": ("thing:blankets", -3.4, -4.7), "p3": ("thing:pack", -3.9, -5.3), "hanuman": (None, 2.4, -9.5, "rama"), "chapala": (None, 1.6, -10.4, "rama"), "jambavan": (None, -1.2, -11.0, "rama"), "laghu_lame": (None, 0.6, -10.2, "rama")})
s.shot(4.0, raw([3.4, 1.7, -4.6], [0, 1.5, 0.6], to=[3.0, 1.7, -4.0]), None, {"his": {"worn": ["rama", CHEST, 0, 0.21, 0]}, "sugriva": {"clip": "Strap"}}, fov=40)
s.shot(5.4, over("rama", "angada", -1), ("angada", "Let me stay here. I don't need a room. I can guard the door."), {"angada": {"clip": "Talk_1"}})
s.shot(3.2, over("angada", "rama", 1), None, {"rama": {"clip": "Idle"}, "angada": {"clip": "Idle"}})
s.shot(5.4, over("rama", "angada", -1), ("angada", "He put me into your care. I wouldn't know where else to go."), {"angada": {"clip": "Talk_2"}})
s.shot(8.2, over("angada", "rama", 1), ("rama", "You came to me in the rain, and you stood at my back in the last battle. You will always have a door here."), {"rama": {"clip": "Talk_1"}, "angada": {"clip": "Idle"}})
s.shot(8.8, two("rama", "angada", 1), None, {"rama": {"clip": "Garland_Off"}, "angada": {"clip": "Idle"}}, [(1.3, "his", {"worn": None, "show": False}), (1.3, "loop", {"show": True, "in_hands": ["rama", "both"], "within": 0.01}), (4.0, "rama", {"clip": "Garland_On"}),
       (6.3, "loop", {"show": False}), (6.3, "worn", {"show": True, "worn": ["angada", CHEST, 0, 0.21, 0]})])
s.shot(8.8, over("angada", "rama", 1), ("rama", "But I know somebody who has cooked your dinner every evening for a year. He is standing over there, and he does not dare to ask you if you are coming."), {"rama": {"clip": "Talk_3"}})
s.shot(4.6, on("sugriva", 40, 3.2), None, {"sugriva": {"clip": "Strap"}, "angada": {"face": "sugriva"}})
s.shot(5.6, raw([-4.3, 1.5, 1.6], [0, 1.05, 0.3], to=[-4.1, 1.5, 1.55]), None, {"angada": {"face": "rama", "clip": "Feet_Down"}, "rama": {"clip": "Idle"}})
s.shot(8.4, raw([1.1, 1.8, -9.6], [0, 1.5, 0.0], to=[1.0, 1.8, -9.9]), None, {"angada": {"at": (0, -0.6), "blend": 0, "walk": (0, -6.8), "speed": 1.35}}, [(5.5, "angada", {"face": (6, -6.6)}), (6.1, "angada", {"face": "rama"})], fov=36)
s.shot(7.0, raw([2.2, 2.0, -33.5], [0.2, 2.6, 0.0], to=[2.2, 2.2, -36.0]), None, {"angada": {"at": (0.4, -26), "walk": (0.4, -30), "speed": 1.2, "then": "Idle", "blend": 0}, "sugriva": {"at": (-1.0, -30), "face": (-1, -60), "clip": "Idle"}, "hanuman": {"at": (2.4, -31), "face": (2.4, -60)}, "chapala": {"at": (-2.0, -31), "face": (-2, -60)}, "jambavan": {"at": (-2.8, -28), "face": (-3, -60)}, "laghu_lame": {"at": (1.5, -29), "face": (1.5, -60)},
        "p1": {"show": False}, "p2": {"show": False}, "p3": {"show": False}}, [(4.0, "angada", {"face": (9, -30)}), (4.6, "angada", {"face": "rama"})], fov=30)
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

# The lane in Lanka (rw_home_1): the house at +z, its step's edge at z 0.25, 0.45 m high; the jackfruit tree stands at -3.3, 0.3
LETTER, FRUIT = [0, 0.03, 0.03], [0, 0.02, 0.10]
s = Stage("ch11_jackfruit", "Chapter 11, 'The jackfruit', before the small house of rw_home_1: the step is behind her (+z), the tree with the fruit at [-3.3, 0.3].", {
    "r_mother": ("runner", 0, 0, (0, -9), {"clip": "Bench_Shell"}), "angada": (None, 0.5, -6.2, "r_mother"), "folded": "thing:leaf_folded", "leaf": "thing:leaf_letter", "fruit": "thing:jackfruit", "beans": ("thing:bean_bowl", 0.62, 0.42)})
s.d["cast"]["beans"].update({"hidden": False, "at": [-0.62, 0.45, 0.45]})
SHELL = {"clip": "Bench_Shell"}
s.shot(5.6, raw([-2.5, 1.25, -2.7], [0.1, 0.95, -0.7], to=[-2.2, 1.22, -2.4]), None, {"r_mother": SHELL, "angada": {"walk": (0.25, -1.25), "speed": 1.15, "face": "r_mother"}, "folded": {"show": True, "in_hands": ["angada", "R", 0, 0.03, 0.03]}}, fov=40)
s.shot(4.4, over("angada", "r_mother", 1), None, {"r_mother": SHELL, "angada": {"clip": "Give_Out"}}, [(1.5, "r_mother", {"clip": "Bench", "eyes": "folded"})])
s.shot(6.8, on("r_mother", 24, 1.8), ("r_mother", "I can't read. He knows that. The boy next door always reads them to me. You do it."), {"r_mother": {"clip": "Bench_Talk", "eyes": "angada"}})
s.shot(4.8, over("r_mother", "angada", -1), ("angada", "\"Dear mother. The soup here is terrible.\""), {"angada": {"clip": "Hold", "eyes": "leaf"}, "folded": {"show": False}, "leaf": {"show": True, "in_hands": ["angada", "both", *LETTER]}, "r_mother": {"clip": "Bench"}})
s.shot(3.2, on("r_mother", 24, 1.6), None, {"r_mother": {"clip": "Bench", "mood": 0.0, "eyes": "leaf"}}, [(0.5, "r_mother", {"clip": "Bench_Talk", "rate": 1.3})])
s.shot(8.6, over("r_mother", "angada", -1, back=1.3), ("angada", "\"They've sent me to the hill road, where it's quiet. Don't tell father that I've lost his knife. I'll be home when the jackfruit is ripe.\""), {"r_mother": {"clip": "Bench"}})
s.shot(4.4, raw([0.7, 0.95, -1.0], [-3.2, 2.3, 0.2], to=[0.55, 0.95, -0.95]), None, {"r_mother": {"eyes": [-3.2, 2.4, 0.2]}, "leaf": {"show": False}, "folded": {"show": True}, "angada": {"clip": "Idle", "eyes": [-3.2, 2.4, 0.2]}}, fov=42)
s.shot(3.6, on("r_mother", 24, 1.7), ("r_mother", "When did he write that?"), {"r_mother": {"clip": "Bench_Talk", "eyes": "angada"}})
s.shot(3.4, over("r_mother", "angada", -1), None, {"angada": {"clip": "Idle", "eyes": "r_mother"}, "r_mother": {"clip": "Bench"}})
s.shot(5.8, raw([0.4, 1.15, -3.0], [0.4, 0.85, 0.0], to=[0.4, 1.12, -2.8]), None, {"angada": {"at": (0.75, -0.9), "blend": 0, "walk": (0.95, -0.02), "speed": 0.8}}, [(1.5, "angada", {"face": (0.95, -9), "turns": 2.5}), (2.8, "angada", {"clip": "Bench_Down"})])
s.shot(8.0, raw([-0.55, 1.22, -1.55], [0.98, 1.22, 0.0], to=[-0.47, 1.22, -1.47]), ("angada", "Before the battle. He isn't coming. I found him afterwards. I closed his eyes."), {"angada": {"at": (0.95, -0.02), "face": (-0.4, -1.6), "clip": "Bench_Talk", "blend": 0, "eyes": "r_mother"}, "r_mother": {"clip": "Bench", "eyes": "angada"}}, fov=32)
s.shot(8.0, raw([-0.95, 1.05, -1.75], [0.12, 0.88, 0.0], to=[-0.85, 1.05, -1.6]), None, {"angada": {"clip": "Bench"}, "r_mother": {"clip": "Bench_Shell", "eyes": None}}, [(5.2, "r_mother", {"clip": "Bench", "blend": 1.2})])
s.shot(3.8, raw([-0.95, 1.05, -1.75], [0.12, 0.98, 0.0], to=[-0.9, 1.05, -1.68]), ("r_mother", "Were you on the other side?"), {"r_mother": {"clip": "Bench", "eyes": "angada"}})
s.shot(3.4, raw([-0.55, 1.22, -1.55], [0.98, 1.22, 0.0], to=[-0.5, 1.22, -1.5]), ("angada", "Yes."), {"angada": {"clip": "Bench"}}, fov=32)
s.shot(4.8, raw([1.9, 1.5, -3.6], [-0.6, 1.0, 0.0], to=[1.7, 1.5, -3.5]), None, {"r_mother": {"clip": "Bench_Up", "eyes": None}}, [(1.9, "r_mother", {"walk": (-2.35, -0.35), "speed": 0.85, "face": (-3.3, 0.3)})], fov=40)
s.shot(4.8, raw([-0.9, 1.45, -2.2], [-2.9, 1.35, 0.1], to=[-1.0, 1.45, -2.05]), None, {"r_mother": {"at": (-2.72, -0.12), "face": (-3.3, 0.3), "clip": "Take_Out", "blend": 0}, "angada": {"at": (-0.6, -0.95), "face": "r_mother", "clip": "Idle", "blend": 0}},
       [(1.8, "fruit", {"show": True, "in_hands": ["r_mother", "both", *FRUIT], "within": 0.01}), (2.2, "r_mother", {"clip": "Take_Home"}), (3.2, "r_mother", {"face": "angada"})], fov=36)
s.shot(6.4, two("r_mother", "angada", -1, 2.5), [(1.2, "r_mother", "Take it with you. Somebody has to eat them.")], {"r_mother": {"at": (-1.55, -0.45), "face": "angada", "clip": "Give_Out", "blend": 0}, "angada": {"at": (-0.85, -0.75), "face": "r_mother", "blend": 0}},
       [(3.6, "angada", {"clip": "Take_Out"}), (4.7, "fruit", {"in_hands": ["angada", "both", *FRUIT]}), (5.0, "r_mother", {"clip": "Give_Back"})])
s.shot(5.2, raw([1.6, 1.7, -4.6], [-1.0, 1.15, -0.2], to=[1.9, 1.85, -5.4]), None, {"angada": {"clip": "Take", "eyes": "r_mother"}, "r_mother": {"clip": "Idle", "eyes": "angada"}}, fov=40)
s.save()
