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
    "rama": (None, 0, 0.75, "angada", {"who": "rama_king"}), "angada": (None, 0, 0, "rama"), "his": ("thing:flowers", 0, 0), "loop": "thing:flowers_held", "worn": "thing:flowers",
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

# The rock with the scratches is at -z of Sugriva (its face 0.75 m behind his back); the rows are 0.24 m left and right of its middle
s = Stage("ch11_smallest_mace", "Chapter 11, 'The smallest mace', before the rock with the scratches in rw_home_5; the rock stands at -z.", {
    "sugriva": (None, 0, 0, "angada"), "angada": (None, 0.1, 3.4, "sugriva"), "wrap": "thing:wrap", "open": "thing:wrap_open", "toy": "thing:small_mace"})
IN_CLOTH = {"show": True, "in_hands": ["sugriva", "L", 0, 0.05, 0, 90]}
s.shot(5.0, raw([2.6, 1.7, 3.9], [0.0, 1.35, 0.6], to=[2.3, 1.68, 3.5]), None, {"wrap": IN_CLOTH, "sugriva": {"clip": "Unwrap_Stay"}, "angada": {"walk": (0, 1.15), "speed": 0.95, "face": "sugriva"}}, fov=40)
s.shot(6.6, over("angada", "sugriva", 1), ("sugriva", "I've been up on the hill, to fetch something. I should have brought it to you a long time ago."), {"sugriva": {"clip": "Talk_1"}, "wrap": {"show": False}})
s.shot(6.6, two("sugriva", "angada", 1, 2.6), None, {"sugriva": {"clip": "Unwrap", "blend": 0}, "wrap": IN_CLOTH},
       [(2.6, "wrap", {"show": False}), (2.6, "open", {"show": True, "in_hands": ["sugriva", "L", 0, 0.03, 0]}), (2.6, "toy", {"show": True, "in_hands": ["sugriva", "L", 0.02, 0.06, -0.08, 60, 90]}), (4.8, "sugriva", {"clip": "Give_Out"})])
s.shot(6.4, over("sugriva", "angada", -1), ("angada", "I've seen it. It was in a cave up there. I thought it belonged to somebody who lived there."), {"angada": {"clip": "Talk_1"}})
s.shot(9.4, over("angada", "sugriva", 1), ("sugriva", "It did, in a way. I made it for your fifth birthday. Then I couldn't come down. I made one every year. That's the only one that turned out well."), {"sugriva": {"clip": "Give"}, "angada": {"clip": "Idle"}})
s.shot(6.4, over("sugriva", "angada", 1), ("angada", "It's good. It's a bit heavy at the front."), {"angada": {"clip": "Weigh", "blend": 0}, "sugriva": {"clip": "Idle", "blend": 0}, "open": {"show": False}, "toy": {"in_hands": None, "fist": ["angada", "R"]}}, [(3.7, "angada", {"clip": "Stroke"})])
s.shot(4.8, on("sugriva", 24, 1.8), ("sugriva", "That's what your father said about everything I ever made."), {"sugriva": {"clip": "Talk_2"}})
s.shot(5.6, raw([-1.3, 1.6, 1.1], [0.1, 1.35, -1.2], to=[-1.1, 1.55, 0.7]), None, {"toy": {"show": False}, "sugriva": {"at": (0.95, -0.1), "face": (0, -1.2), "clip": "Idle", "blend": 0}, "angada": {"at": (0.55, 0.95), "face": (0, -1.2), "clip": "Idle", "blend": 0}}, fov=40)
s.shot(3.0, on("angada", 30, 1.8), ("angada", "Stand over there."), {"angada": {"face": "sugriva", "clip": "Talk_1"}, "sugriva": {"face": "angada"}})
s.shot(4.0, on("sugriva", -24, 1.8), ("sugriva", "What for? I'm not growing any more."), {"sugriva": {"clip": "Talk_1"}, "angada": {"clip": "Idle"}})
s.shot(3.2, on("angada", 30, 1.7), ("angada", "Stand over there, uncle."), {"angada": {"clip": "Talk_2"}, "sugriva": {"clip": "Idle"}})
s.shot(6.4, two("sugriva", "angada", 1, 2.7), None, {"sugriva": {"at": (0, -0.35), "face": (0, 9), "clip": "Idle", "blend": 0}, "angada": {"at": (0, 0.47), "face": "sugriva", "clip": "Measure_Out", "hands": "bless:sugriva", "blend": 0}}, [(3.4, "angada", {"clip": "Scratch", "hands": {}})])
s.shot(6.4, two("angada", "sugriva", -1, 2.7), None, {"angada": {"at": (0, -0.35), "face": (0, 9), "clip": "Idle", "blend": 0}, "sugriva": {"at": (0, 0.47), "face": "angada", "clip": "Measure_Out", "hands": "bless:angada", "blend": 0}}, [(3.4, "sugriva", {"clip": "Scratch", "hands": {}})])
s.shot(6.0, raw([0.9, 1.6, 3.6], [0.0, 1.45, -1.2], to=[0.8, 1.6, 2.9]), None, {"sugriva": {"at": (0.85, 0.6), "face": (0, -1.2), "clip": "Idle", "blend": 0, "hands": {}}, "angada": {"at": (-0.85, 0.55), "face": (0, -1.2), "clip": "Idle", "blend": 0, "hands": {}}}, fov=38)
s.save()

# The flying chariot (rw_home_2, slice/extras/sky_deck.gd): the deck is 9 m wide, 14 m long, it flies towards +z; the rail in front at z 6.8, the world 60 m below
ON_DECK = {"rama": (None, 0.5, 6.2, (0.5, 99), {"clip": "Rail"}), "sita": (None, -0.5, 6.2, (-0.5, 99), {"clip": "Rail"}), "lakshmana": (None, 2.0, 5.5, (2.0, 99)), "nala": (None, -2.1, 5.9, (-2.0, 99)), "hanuman": (None, 3.3, 5.6, (3.3, 99)),
           "sugriva": (None, -3.5, 4.4, (-9, 9)), "vibhishana": (None, 3.6, 1.6, (9, 1.6)), "laghu_lame": (None, -3.3, 1.0, (-9, 1.0)), "angada": (None, -1.0, 3.2, (0, 20))}
DOWN = raw([4.6, 3.4, 5.0], [6.0, -60, 92], to=[4.6, 3.4, 5.6])
def rail(who, side=1, dist=2.0):
    """From the air before the rail, a little to one side, at somebody's face."""
    return on(who, 26 * side, dist, up=0.02, high=0.1)
s = Stage("ch11_above_bridge", "Chapter 11, 'From above', first part: the bridge. On the deck of rw_home_2.", ON_DECK)
s.shot(6.4, raw([1.9, 2.5, 0.4], [-0.1, 1.0, 9.0], to=[1.6, 2.4, 1.0]), None, {}, fov=46)
s.shot(5.4, rail("rama"), ("rama", "That is the bridge. Nala built it for you, in five days."), {"rama": {"face": "sita", "clip": "Talk_1"}, "sita": {"clip": "Rail"}})
s.shot(6.0, DOWN, None, {"rama": {"clip": "Rail", "face": (0.5, 99)}}, fov=42)
s.shot(4.0, rail("sita", -1), ("sita", "There is writing on the stones."), {"sita": {"clip": "Rail"}})
s.shot(4.8, rail("nala", -1), ("nala", "It's his name. It kept my hand steady."), {"nala": {"clip": "Talk_1", "face": "sita"}})
s.shot(5.0, raw([-0.4, 1.95, 9.4], [0.0, 1.5, 6.2], to=[-0.3, 1.95, 9.0]), None, {"nala": {"clip": "Idle"}, "sita": {"face": "rama", "clip": "Idle"}, "rama": {"face": "sita", "clip": "Idle"}}, fov=36)
s.save()
s = Stage("ch11_above_cave", "Chapter 11, 'From above', second part: the cave of the rains.", ON_DECK)
s.shot(5.6, DOWN, None, {}, fov=42)
s.shot(7.8, rail("rama"), ("rama", "I waited there while it rained. I used to listen to it at night, and wonder whether you had a roof."), {"rama": {"face": "sita", "clip": "Idle"}})
s.shot(6.4, rail("sita", -1), ("sita", "I had a tree. When it rained, I wondered the same about you."), {"sita": {"face": "rama", "clip": "Idle"}})
s.shot(5.0, raw([-0.4, 1.95, 9.2], [0.0, 1.5, 6.2], to=[-0.3, 1.95, 8.8]), None, {}, fov=36)
s.shot(5.4, rail("hanuman"), None, {"hanuman": {"clip": "Rail", "at": (3.3, 6.2)}})
s.save()
s = Stage("ch11_above_home", "Chapter 11, 'From above', last part: Kishkindha.", ON_DECK)
s.shot(5.4, raw([4.6, 3.2, 5.0], [5.5, -27.0, 92], to=[4.6, 3.2, 5.6]), ("sita", "What is the city down there?"), {}, fov=42)
s.shot(4.8, on("sugriva", 30, 2.0), ("sugriva", "That's Kishkindha. That's home."), {"sugriva": {"clip": "Talk_1", "face": "sita"}})
s.shot(8.8, rail("sita", 1), ("sita", "Then let us stop. I would like to take your wives with us, and Tara. Nobody should be left behind today."), {"sita": {"clip": "Talk_1", "face": "sugriva"}, "sugriva": {"clip": "Idle"}})
s.shot(4.6, on("angada", 26, 1.9), None, {"angada": {"clip": "Idle"}})
s.save()

# The river steps of Kishkindha (rw_home_3): the scene's +z goes down to the water, the top of the steps at z 3; level ground round the middle
s = Stage("ch11_truth", "Chapter 11, 'What he didn't tell his mother', at the top of the river steps of rw_home_3; the water lies at +z.", {
    "tara": (None, 0, 1.0, "angada"), "angada": (None, 0, -5.2, "tara")})
s.shot(5.4, raw([1.7, 1.7, 3.2], [0.0, 1.35, -1.6], to=[1.5, 1.66, 2.9]), None, {"angada": {"walk": (0, -0.75), "speed": 1.05, "face": "tara"}}, fov=40)
s.shot(4.0, over("angada", "tara", 1), None, {"tara": {"clip": "Idle"}, "angada": {"clip": "Idle"}})
s.shot(6.8, over("tara", "angada", -1), ("angada", "You asked me something, that night at the gate. Whether there was anything I hadn't told him."), {"angada": {"clip": "Talk_1"}})
s.shot(2.8, over("angada", "tara", 1), ("tara", "Yes."), {"angada": {"clip": "Idle"}})
s.shot(8.8, on("angada", -20, 1.7), ("angada", "I said no. That wasn't true. I'd seen it, Mother. One arrow through seven trees. He asked me whether the man was any good, and I said: yes, he's good."), {"angada": {"clip": "Talk_2"}})
s.shot(4.6, on("tara", 34, 1.8), None, {"tara": {"face": (6, 9), "clip": "Idle"}, "angada": {"clip": "Idle"}})
s.shot(3.0, on("tara", 30, 1.7), ("tara", "I know."), {})
s.shot(3.0, on("angada", -22, 1.8), ("angada", "Who told you?"), {"angada": {"clip": "Talk_Ask"}})
s.shot(7.4, over("angada", "tara", 1), ("tara", "Nobody. You haven't been able to lie to me since you were two. I waited for you to come and tell me yourself."), {"tara": {"face": "angada", "clip": "Talk_1"}, "angada": {"clip": "Idle"}})
s.shot(5.0, raw([0.5, 1.9, -4.4], [0.0, 1.1, 5.0], to=[0.4, 1.9, -4.0]), None, {"angada": {"at": (-0.42, 0.6), "face": (0, 20), "clip": "Idle", "blend": 0}, "tara": {"at": (0.42, 0.6), "face": (0, 20), "clip": "Idle", "blend": 0}}, fov=40)
s.shot(8.4, on("tara", -24, 1.8), ("tara", "I told him that your uncle wasn't alone, and I told him who was with him. He said he'd be back before dinner gets cold."), {"tara": {"clip": "Talk_2"}})
s.shot(3.6, on("angada", 26, 1.7), None, {"angada": {"face": "tara"}, "tara": {"clip": "Idle"}})
s.shot(8.6, over("angada", "tara", -1), ("tara", "He didn't listen to me either, Angada. It was never as heavy as you thought. But I'm glad you've put it down here."), {"tara": {"face": "angada", "clip": "Talk_1"}})
s.shot(6.4, raw([0.0, 1.6, 4.7], [0.0, 1.42, 0.6], to=[0.0, 1.6, 4.3]), None, {"tara": {"face": (0, 20), "clip": "Idle", "hands": "hand:angada", "blend": 0}, "angada": {"face": (0, 20), "clip": "Idle", "blend": 0}}, fov=38)
s.save()

# Dinner on the roof (rw_home_5, home_things "long_table"): the table along z, its top 0.74 high, benches at x -1.02 and 1.02 (they sit on their edge); 1.25 m from place to place; the empty place at x 1.02, z 0.62
SIDE = {"tara": (1.02, 1.88), "sugriva": (1.02, -0.62), "woman": (1.02, -1.88), "hanuman": (1.02, 3.12), "angada": (-1.02, 0.62), "laghu_lame": (-1.02, 1.88), "chapala": (-1.02, 3.12), "dadhimukha": (-1.02, -0.62), "nila": (-1.02, -1.88), "nala": (-1.02, -3.12)}
s = Stage("ch11_dinner", "Chapter 11, 'Dinner', at the long table of rw_home_5.", {
    **{i: (None if i in LOOK else "runner", x, z, (0, z), {"clip": "Bench"}) for i, (x, z) in SIDE.items()}, "jambavan": (None, 0.1, -4.8, (0, 0)), "fruit": ("thing:jackfruit", 0, 0.0), "piece": ("thing:dish", 0.55, 0.62, {"hidden": True}), "wrap": "thing:wrap", "veena": "thing:veena"})
for i, w in {"woman": "woman", "dadhimukha": "dadhimukha", "nila": "nila", "nala": "nala"}.items():
    s.d["cast"][i]["who"] = w
s.d["cast"]["fruit"].update({"hidden": False, "at": [0, 0.98, 0.0]})
s.d["cast"]["piece"]["at"] = [0.62, 0.74, 0.62]
low = {"angada": 0.42, "jambavan": 0.40, "sugriva": 0.04, "laghu_lame": 0.02}
face = lambda who, side=1, dist=1.7: on(who, 24 * side, dist, high=0.12 - low.get(who, 0.24) * 0.8, up=-low.get(who, 0.24))
s.shot(6.6, raw([-4.3, 3.3, -6.7], [0.2, 0.7, 0.2], to=[-3.9, 3.0, -6.2]), None, {"nala": {"clip": "Bench_Pass"}, "chapala": {"clip": "Bench_Taste"}}, fov=42)
s.shot(3.8, face("dadhimukha"), ("dadhimukha", "Where did you get that?"), {"dadhimukha": {"clip": "Bench_Talk", "eyes": "fruit"}})
s.shot(3.8, face("angada", -1), ("angada", "From somebody's mother."), {"angada": {"clip": "Bench_Talk", "eyes": "fruit"}, "dadhimukha": {"clip": "Bench"}})
s.shot(6.0, raw([-0.9, 1.8, 2.75], [0.45, 0.85, 0.5], to=[-0.8, 1.75, 2.55]), None, {"angada": {"clip": "Bench_Pass"}, "fruit": {"show": False}, "laghu_lame": {"clip": "Bench"}, "hanuman": {"clip": "Bench"}}, [(2.6, "piece", {"show": True})], fov=40)
s.shot(4.6, face("jambavan", -1), ("jambavan", "Who made this rice?"), {"jambavan": {"clip": "Talk_1"}, "angada": {"clip": "Bench"}})
s.shot(3.8, face("sugriva"), None, {"sugriva": {"clip": "Bench", "eyes": [0.5, 0.74, -0.62]}, "jambavan": {"clip": "Idle"}})
s.shot(3.0, face("angada"), ("angada", "I like it."), {"angada": {"clip": "Bench_Taste"}})
s.shot(4.0, face("laghu_lame", -1), ("laghu_lame", "You said you weren't going to lie any more."), {"laghu_lame": {"clip": "Bench_Talk", "eyes": "angada"}, "angada": {"clip": "Bench"}})
s.shot(5.4, raw([-2.7, 1.95, -3.9], [0.8, 1.05, 0.0], to=[-2.5, 1.9, -3.6]), None, {"sugriva": {"clip": "Bench_Talk", "rate": 1.3, "eyes": "angada"}, "laghu_lame": {"clip": "Bench"}, "nala": {"clip": "Clap"} if False else {"clip": "Bench_Talk"}}, fov=38)
s.shot(5.6, raw([1.1, 1.65, 5.7], [2.6, 1.3, 3.9], to=[1.1, 1.6, 5.5]), None, {"tara": {"at": (2.6, 3.9), "face": (1.4, 7.0), "clip": "Uncover", "blend": 0}, "sugriva": {"clip": "Bench"}, "nala": {"clip": "Bench"}}, fov=38)
s.shot(5.0, on("tara", 26, 2.3, up=-0.2), ("tara", "I've forgotten most of it."), {"tara": {"clip": "Veena", "blend": 0}})
s.shot(9.0, raw([0.8, 1.3, 7.1], [2.6, 0.75, 3.9], to=[1.3, 1.25, 6.5]), None, {"tara": {"clip": "Veena"}}, fov=36)
s.shot(6.0, face("sugriva", -1), None, {"sugriva": {"clip": "Bench", "eyes": [0.6, 0.6, -0.62]}})
s.shot(7.0, raw([-0.75, 1.35, 1.42], [0.85, 0.85, 0.62], to=[-0.55, 1.3, 1.32]), None, {"angada": {"clip": "Bench"}, "laghu_lame": {"show": False}}, fov=34)
s.save()

# The hill of the great lamp (rw_home_5): the lamp stands in the middle, 2.4 m high; the crowd at -z, the valley at +z
s = Stage("ch11_both_hills", "Chapter 11, 'On both hills', by the great lamp of rw_home_5 (its bowl 1.15 m high); the valley at +z, the rim 9 m off.", {
    "angada": (None, 0.55, -1.75, "child"), "child": ("runner", -0.55, -1.75, "angada", {"who": "child"}), "dadhimukha": ("runner", 1.75, -1.7, "angada", {"who": "dadhimukha"}), "chapala": (None, -2.6, -2.6, (0, 0)), "laghu_lame": (None, -3.4, -2.4, (0, 0)),
    "jambavan": (None, 3.9, -1.6, (0, 0)), "tara": (None, 3.1, -0.4, (0, 0)), "splinter": "thing:splinter", "toy": "thing:small_mace"})
s.shot(5.4, raw([-1.3, 1.75, -5.4], [0.7, 1.25, -1.5], to=[-1.1, 1.7, -4.9]), None, {"dadhimukha": {"clip": "Give_Out"}, "splinter": {"show": True, "in_hands": ["dadhimukha", "R"]}, "toy": {"show": True, "fist": ["child", "L"]}}, [(2.4, "angada", {"face": "dadhimukha", "clip": "Take_Out"}), (3.6, "splinter", {"in_hands": ["angada", "R"]})], fov=42)
s.shot(4.0, raw([-1.5, 1.35, -3.1], [0.45, 1.55, -1.75], to=[-1.4, 1.35, -3.0]), ("angada", "Here. You do it this year."), {"angada": {"face": "child", "clip": "Give_Low"}}, fov=38)
s.shot(3.6, raw([0.25, 1.05, -3.2], [-0.5, 0.92, -1.75], to=[0.2, 1.05, -3.1]), ("child", "What if I drop it?"), {"child": {"clip": "Look_Up"}}, fov=34)
s.shot(7.0, raw([-1.5, 1.35, -3.1], [0.45, 1.55, -1.75], to=[-1.35, 1.35, -2.95]), ("angada", "Then we'll light it again. Put your feet apart. Bend your knees a bit. That's right."), {"angada": {"clip": "Talk_1"}, "child": {"clip": "Idle"}}, fov=38)
s.shot(6.0, raw([-2.9, 1.25, -2.3], [-0.1, 1.15, -0.75], to=[-2.7, 1.25, -2.1]), None, {"child": {"at": (-0.3, -1.22), "face": (0, 0), "clip": "Look_Up", "blend": 0, "hands": {"R": [-0.12, 1.24, -0.88]}}, "splinter": {"in_hands": ["child", "R"]}, "angada": {"at": (0.55, -1.75), "face": (0, 0), "clip": "Idle", "blend": 0}, "dadhimukha": {"clip": "Idle"}},
       fx=[[2.6, "extra:great_lamp:light", [0, 1.1, 0], 1.0]], fov=40)
s.shot(4.4, raw([-2.0, 1.25, 0.75], [-0.25, 1.2, -1.4], to=[-1.9, 1.25, 0.65]), None, {"child": {"clip": "Clap", "hands": {}}, "splinter": {"show": False}}, fov=46)
s.shot(11.5, raw([0.6, 2.8, 6.4], [0.4, 2.3, 12.4], to=[0.3, 6.4, 9.0], till=[0.3, 5.6, 15.0]), None, {"child": {"clip": "Idle"}}, fx=[[1.0, "extra:answer:go", [0, 0, 0], 1.0]], fov=50)
s.shot(5.4, raw([-1.7, 1.2, -3.9], [-0.1, 1.05, -1.4], to=[-1.6, 1.2, -3.7]), [(1.6, "angada", "Live long.")], {"angada": {"at": (0.25, -1.45), "face": "child", "clip": "Bless_Out", "hands": "bless:child", "blend": 0}, "child": {"at": (-0.42, -1.45), "face": "angada", "blend": 0}}, fov=38)
s.shot(11.0, raw([1.5, 2.2, 2.9], [0.1, 1.95, 8.4], to=[1.3, 3.3, 1.6], till=[0.1, 2.5, 8.4]), None, {"child": {"at": (-1.6, 1.0), "walk": (-7, -6), "speed": 2.4, "clip": "Jog_Fwd", "blend": 0}, "angada": {"at": (0.0, 7.6), "face": (0, 60), "clip": "Idle", "hands": {}, "blend": 0}, "chapala": {"at": (-2.8, 4.6), "walk": (-1.0, 7.6), "speed": 0.95, "face": (0, 60), "blend": 0}, "laghu_lame": {"at": (2.8, 4.8), "walk": (1.0, 7.5), "speed": 0.8, "face": (0, 60), "blend": 0}}, fov=48)
s.save()

# The lane in Lanka (rw_home_1): the house at +z, its step's edge at z 0.25, 0.45 m high; the jackfruit tree stands at -3.3, 0.3
LETTER, FRUIT = [0, 0.03, 0.03], [0, 0.02, 0.10]
s = Stage("ch11_jackfruit", "Chapter 11, 'The jackfruit', before the small house of rw_home_1: the step is behind her (+z), the tree with the fruit at [-3.3, 0.3].", {
    "r_mother": ("runner", 0, 0, (0, -9), {"clip": "Bench_Shell"}), "angada": (None, 0.5, -6.2, "r_mother"), "folded": "thing:leaf_folded", "leaf": "thing:leaf_letter", "fruit": "thing:jackfruit", "beans": ("thing:bean_bowl", 0.62, 0.42)})
s.d["cast"]["beans"].update({"hidden": False, "at": [-0.62, 0.45, 0.45]})
SHELL = {"clip": "Bench_Shell"}
s.shot(5.6, raw([-1.75, 1.4, -4.3], [0.15, 1.2, -0.7], to=[-1.6, 1.38, -4.0]), None, {"r_mother": SHELL, "angada": {"walk": (0.25, -1.25), "speed": 1.15, "face": "r_mother"}, "folded": {"show": True, "in_hands": ["angada", "R", 0, 0.03, 0.03]}}, fov=40)
s.shot(4.4, raw([2.5, 1.5, -1.75], [0.1, 1.2, -0.5], to=[2.4, 1.48, -1.65]), None, {"r_mother": SHELL, "angada": {"clip": "Give_Out"}}, [(1.5, "r_mother", {"clip": "Bench", "eyes": "folded"})])
s.shot(6.8, on("r_mother", 24, 1.8), ("r_mother", "I can't read. He knows that. The boy next door always reads them to me. You do it."), {"r_mother": {"clip": "Bench_Talk", "eyes": [0.25, 1.5, -1.25]}})
s.shot(4.8, on("angada", -27, 1.75, high=-0.16), ("angada", "\"Dear mother. The soup here is terrible.\""), {"angada": {"clip": "Hold", "eyes": "leaf"}, "folded": {"show": False}, "leaf": {"show": True, "in_hands": ["angada", "both", *LETTER]}, "r_mother": {"clip": "Bench"}})
s.shot(3.2, on("r_mother", 24, 1.6), None, {"r_mother": {"clip": "Bench", "mood": 0.0, "eyes": "leaf"}}, [(0.5, "r_mother", {"clip": "Bench_Talk", "rate": 1.3})])
s.shot(8.6, on("angada", -27, 1.75, high=-0.16), ("angada", "\"They've sent me to the hill road, where it's quiet. Don't tell father that I've lost his knife. I'll be home when the jackfruit is ripe.\""), {"r_mother": {"clip": "Bench"}})
s.shot(4.4, raw([0.7, 0.95, -1.0], [-3.2, 2.3, 0.2], to=[0.55, 0.95, -0.95]), None, {"r_mother": {"eyes": [-3.2, 2.4, 0.2]}, "leaf": {"show": False}, "folded": {"show": True}, "angada": {"clip": "Idle", "eyes": [-3.2, 2.4, 0.2]}}, fov=42)
s.shot(3.6, on("r_mother", 24, 1.7), ("r_mother", "When did he write that?"), {"r_mother": {"clip": "Bench_Talk", "eyes": [0.25, 1.5, -1.25]}})
s.shot(3.4, on("angada", -27, 1.75, high=-0.16), None, {"angada": {"clip": "Idle", "eyes": "r_mother"}, "r_mother": {"clip": "Bench"}})
s.shot(5.8, raw([0.3, 1.4, -3.4], [0.4, 1.27, 0.0], to=[0.3, 1.37, -3.2]), None, {"angada": {"at": (0.75, -0.9), "blend": 0, "walk": (0.95, -0.02), "speed": 0.8}}, [(1.5, "angada", {"face": (0.95, -9), "turns": 2.5}), (2.8, "angada", {"clip": "Bench_Down"})])
s.shot(8.0, raw([-0.55, 1.22, -1.55], [0.98, 1.22, 0.0], to=[-0.47, 1.22, -1.47]), ("angada", "Before the battle. He isn't coming. I found him afterwards. I closed his eyes."), {"angada": {"at": (0.95, -0.02), "face": (-0.4, -1.6), "clip": "Bench_Talk", "blend": 0, "eyes": "r_mother"}, "r_mother": {"clip": "Bench", "eyes": "angada"}}, fov=32)
s.shot(8.0, raw([-1.1, 1.3, -2.75], [0.35, 1.25, 0.0], to=[-1.0, 1.28, -2.6]), None, {"angada": {"clip": "Bench"}, "r_mother": {"clip": "Bench_Shell", "eyes": None}}, [(5.2, "r_mother", {"clip": "Bench", "blend": 1.2})])
s.shot(3.8, raw([-1.1, 1.3, -2.75], [0.35, 1.25, 0.0], to=[-1.05, 1.28, -2.65]), ("r_mother", "Were you on the other side?"), {"r_mother": {"clip": "Bench", "eyes": "angada"}})
s.shot(3.4, raw([-0.55, 1.22, -1.55], [0.98, 1.22, 0.0], to=[-0.5, 1.22, -1.5]), ("angada", "Yes."), {"angada": {"clip": "Bench"}}, fov=32)
s.shot(4.8, raw([1.9, 1.5, -3.6], [-0.6, 1.0, 0.0], to=[1.7, 1.5, -3.5]), None, {"r_mother": {"clip": "Bench_Up", "eyes": None}}, [(1.9, "r_mother", {"walk": (-2.35, -0.35), "speed": 0.85, "face": (-3.3, 0.3)})], fov=40)
s.shot(4.8, raw([-0.9, 1.45, -2.2], [-2.9, 1.35, 0.1], to=[-1.0, 1.45, -2.05]), None, {"r_mother": {"at": (-2.72, -0.12), "face": (-3.3, 0.3), "clip": "Take_Out", "blend": 0}, "angada": {"at": (-0.6, -0.95), "face": "r_mother", "clip": "Idle", "blend": 0}},
       [(1.8, "fruit", {"show": True, "in_hands": ["r_mother", "both", *FRUIT], "within": 0.01}), (2.2, "r_mother", {"clip": "Take_Home"}), (3.2, "r_mother", {"face": "angada"})], fov=36)
s.shot(6.4, two("r_mother", "angada", -1, 2.5), [(1.2, "r_mother", "Take it with you. Somebody has to eat them.")], {"r_mother": {"at": (-1.55, -0.45), "face": "angada", "clip": "Give_Out", "blend": 0}, "angada": {"at": (-0.85, -0.75), "face": "r_mother", "blend": 0}},
       [(3.6, "angada", {"clip": "Take_Out"}), (4.7, "fruit", {"in_hands": ["angada", "both", *FRUIT]}), (5.0, "r_mother", {"clip": "Give_Back"})])
s.shot(5.2, raw([2.4, 1.6, -3.6], [-1.15, 1.2, -0.5], to=[2.9, 1.7, -4.2]), None, {"angada": {"clip": "Take", "eyes": "r_mother"}, "r_mother": {"clip": "Idle", "eyes": "angada"}}, fov=40)
s.save()
