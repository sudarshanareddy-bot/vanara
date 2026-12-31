"""The scenes of "Rama and Ravana", first part: script/new/chapter-10.md. Places in metres, +z is the way to the gate."""
from stage import *

NAMES.update({"laghu_lame": "Laghu"})
CORD = [0.0, 0.02, 0.05]

# ------------------------------------------------------------------ No promise: a camp fire, late
s = Stage("ch10_no_promise", "Chapter 10, 'No promise'. A camp fire at [0, 0] at night; flat for 4 m.", {
    "fire": ("thing:campfire", 0, 0), "log": ("thing:seat_log", 0, -1.75, (0, 0)),
    "chapala": (None, 0.62, -1.75, (0.2, 2), {"clip": "Bench"}), "angada": (None, -0.72, -1.75, (-0.2, 2), {"clip": "Bench"}),
    "laghu_lame": (None, -2.25, 0.5, (-2.25, 4), {"fallen": 1, "bed": 0.03}), "over": ("thing:blanket_over", -2.25, 0.0, (-2.25, 4)), "pack": ("thing:pack", -2.25, -1.12, (-4, -1.1))})
s.shot(6.0, raw([-3.6, 0.75, 1.9], [-0.5, 0.75, -1.0], to=[-3.2, 0.85, 1.75]), None, {"chapala": {"eyes": "laghu_lame"}, "angada": {"eyes": [0, 0.3, 0]}}, fov=40)
s.shot(4.2, on("chapala", -24, 1.7), ("chapala", "He's to stay on his hill tomorrow."), {"chapala": {"clip": "Bench_Talk", "eyes": "laghu_lame"}})
s.shot(2.8, on("angada", -30, 1.8), ("angada", "Yes."), {"chapala": {"clip": "Bench"}, "angada": {"eyes": "laghu_lame"}})
s.shot(4.4, on("chapala", -24, 1.6), ("chapala", "You promised me something once."), {"chapala": {"clip": "Bench_Talk", "eyes": "angada"}})
s.shot(5.6, on("angada", -30, 1.7), ("angada", "I know. I won't promise you anything tomorrow."), {"chapala": {"clip": "Bench"}, "angada": {"clip": "Bench_Talk", "eyes": "chapala"}})
s.shot(4.0, raw([0.0, 1.35, -4.6], [0, 0.9, 0.0], to=[0.0, 1.32, -4.3]), None, {"angada": {"clip": "Bench", "eyes": [0, 0.3, 0]}, "chapala": {"eyes": [0, 0.3, 0]}})
s.shot(3.4, raw([-3.3, 0.7, 1.3], [-2.25, 0.25, 0.0], to=[-3.15, 0.68, 1.2]), None, {"chapala": {"at": (0.12, -1.75), "clip": "Bench"}}, heads=[])
s.shot(5.4, raw([0.0, 1.35, -4.6], [0, 0.9, 0.0], to=[0.0, 1.32, -4.3]), [(1.4, "chapala", "Good. Then just come back. You as well.")], {"chapala": {"clip": "Bench_Talk"}}, heads=[])
s.save()

# ------------------------------------------------------------------ I stood
s = Stage("ch10_i_stood", "Chapter 10, 'I stood', to the blow. The ground before the gate, flat for 8 m; Laghu's hill lies behind, towards +x -z.", {
    "angada": (None, 0, 0, (0, 9), {"holds": "mace", "clip": "Sword_Idle"}), "one": ("rakshasa", -0.9, 2.3, "angada", {"clip": "Sword_Idle"}), "two": ("rakshasa", 1.2, 2.6, "angada", {"clip": "Sword_Idle"}),
    "laghu_lame": (None, 4.2, -5.2, "angada"), "mahaparshva": ("general", 0, -5.4, "angada", {"who": "r_mahaparshva", "holds": "parashu", "hidden": True})})
s.h["mahaparshva"] = 3.4
s.shot(3.6, raw([3.0, 1.5, 1.6], [0.1, 1.45, 0.9], to=[2.7, 1.5, 1.2], till=[0, 1.5, 0.3]), None, {"angada": {"act": "Sword_Regular_A"}}, [(1.2, "one", {"act": "Hit_Chest"})], fov=44)
s.shot(4.2, raw([-3.8, 0.8, 1.6], [0, 1.2, -5.0], to=[-3.6, 0.7, 1.2], till=[0, 2.2, -5.4]), None, {"mahaparshva": {"show": True, "from": [0, -3.9, -5.4], "go": [0, 0, -5.4], "over": 2.6, "clip": "Idle"}},
       fov=52, fx=[[0.1, "quake", [0, 0, -5.4], 1.0], [0.15, "dust", [0, 0.2, -5.4], 2.0], [0.9, "dust", [0.8, 0.2, -5.0], 1.6], [1.7, "dust", [-0.8, 0.2, -5.2], 1.6]])
s.shot(3.6, on("laghu_lame", 24, 2.2), ("laghu_lame", "Angada! Behind you!"), {"laghu_lame": {"clip": "Talk_Loud", "eyes": "angada"}}, fov=36)
s.shot(3.0, raw([1.2, 1.7, 1.9], [-0.1, 1.6, -0.3], to=[1.0, 1.7, 1.8]), None, {"angada": {"act": "Sword_Regular_B"}, "mahaparshva": {"at": (0, -4.6)}}, fov=46)
s.shot(4.2, raw([5.4, 1.0, -2.2], ["laghu_lame", 0, 0.8, 0], to=[3.6, 0.95, -0.6]), None, {"laghu_lame": {"at": (6.6, -6.2), "walk": (0.55, -2.1), "speed": 2.1, "clip": "Jog_Fwd", "soft": [0, 0.3], "then": "Idle"}}, fov=44)
s.shot(3.6, raw([0.9, 1.05, -0.4], [0.1, 1.9, -4.6], to=[0.7, 0.95, -0.55], till=[0.1, 2.3, -4.6]), None, {"laghu_lame": {"at": (0.1, -1.6), "face": "mahaparshva", "eyes": "mahaparshva", "clip": "Sword_Idle"}, "mahaparshva": {"at": (0, -4.4), "pose": ["Boss_Hew", 0.0, 0.55]}}, fov=50, heads=[])
s.shot(3.0, on("laghu_lame", 20, 1.5, high=0.12), None, {"laghu_lame": {"mood": 0.4}}, fov=32)
s.shot(1.1, raw([1.4, 1.5, 2.2], [0, 1.6, -0.2]), None, {"mahaparshva": {"pose": ["Boss_Hew", 0.55, 0.95]}}, [(0.85, "angada", {"act": "Hit_Head"})], fov=40, fx=[[0.8, "flash", [0, 0, 0], 1.0], [0.82, "quake", [0, 0, -1.6], 1.6], [0.84, "dust", [0, 0.3, -1.2], 3.0]])
s.shot(6.4, raw([1.7, 0.35, 1.7], [0.1, 0.75, -1.7], to=[1.55, 0.38, 1.55]), None, {"angada": {"at": (-0.9, 1.3), "clip": "Knees_Sunk", "eyes": "laghu_lame", "face": "laghu_lame"}, "mahaparshva": {"pose": [], "clip": "Idle", "at": (0, -5.0)}, "one": {"show": False}, "two": {"show": False}},
       [(3.4, "laghu_lame", {"clip": "Knees_Sink"})], fov=44, heads=[], fx=[[0.02, "dust", [0.6, 0.2, -1.4], 1.6], [0.05, "dust", [-0.7, 0.2, -1.8], 1.4]])
s.shot(2.6, on("angada", -18, 1.7), None, {"angada": {"clip": "Idle", "at": (-0.9, 1.3), "eyes": "mahaparshva", "face": "mahaparshva", "mood": 1.0}, "laghu_lame": {"clip": "Knees_Sunk", "blend": 0}}, fov=34)
s.save()

# ------------------------------------------------------------------ his head is on his arm
s = Stage("ch10_he_didnt_move_me", "Chapter 10, 'I stood', after the fight. Dust before the gate; flat for 3 m.", {
    "angada": (None, 0.0, -0.42, (0, 9), {"clip": "Knees_Sunk"}), "laghu_lame": (None, 0, 0, (0, 9), {"clip": "Wounded"}), "cord": "thing:cord"})
s.shot(5.0, raw([2.6, 1.0, 3.0], [0, 0.6, -0.1], to=[2.2, 0.9, 2.5]), None, {"cord": {"show": True, "in_hands": ["laghu_lame", "L"]}, "angada": {"hands": "arm:laghu_lame", "eyes": "laghu_lame"}}, fov=36)
s.shot(4.6, raw([0.95, 0.75, 1.35], [0, 0.66, -0.1], to=[0.88, 0.74, 1.25]), [(0.9, "laghu_lame", "I stood. Did you see that?")], {"laghu_lame": {"clip": "Wounded_Talk", "eyes": "angada"}})
s.shot(3.0, raw([-0.75, 0.95, 1.25], [0, 0.9, -0.3], to=[-0.7, 0.94, 1.18]), ("angada", "I saw it."), {"laghu_lame": {"clip": "Wounded"}})
s.shot(3.4, raw([0.9, 0.75, 1.3], [0, 0.66, -0.1]), ("laghu_lame", "He didn't move me."), {"laghu_lame": {"clip": "Wounded_Talk"}})
s.shot(4.4, raw([-0.75, 0.95, 1.25], [0, 0.9, -0.3], to=[-0.66, 0.93, 1.12]), ("angada", "No. Nobody could have."), {"laghu_lame": {"clip": "Wounded"}})
s.shot(5.0, raw([1.05, 0.5, 0.95], [0.22, 0.3, 0.15], to=[0.95, 0.46, 0.88]), None, {"laghu_lame": {"clip": "Wounded_Talk"}}, [(1.5, "laghu_lame", {"clip": "Wounded_Gone"}), (2.4, "cord", {"in_hands": None, "from": [0.34, 0.06, 0.2]})], heads=[])
s.shot(7.0, raw([-1.2, 1.5, -2.6], [0, 0.75, 0.2], to=[-2.4, 3.2, -5.6]), None, {"laghu_lame": {"clip": "Wounded_Gone"}, "angada": {"clip": "Knees_Sunk", "bend": 0.35}}, fov=38, heads=[])
s.save()

# ------------------------------------------------------------------ what he tells Chapala
s = Stage("ch10_what_he_tells", "Chapter 10, 'What he tells Chapala'. Before a tent at dusk; flat for 6 m. Angada comes from +z.", {
    "chapala": (None, 0, -2.6, (0, 9)), "angada": (None, 0, 7.0, (0, 0), {"clip": "Bear"}), "laghu_lame": (None, 0, 7.0, (0, 0), {"clip": "Borne"}), "bed": ("thing:blankets", 1.3, -0.9), "cord": "thing:cord"})
s.shot(6.4, raw([1.5, 1.6, -4.4], [0, 1.35, 3.0], to=[1.3, 1.6, -4.0]), None, {"angada": {"walk": (0, 1.9), "speed": 0.9, "clip": "Bear_Walk", "then": "Bear", "soft": [0, 0.6], "bears": "laghu_lame"}, "chapala": {"eyes": "laghu_lame"}, "bed": {"show": False}}, fov=40)
s.shot(4.0, on("chapala", 16, 1.8), None, {"chapala": {"mood": 0.6}})
LIES = {"laghu_lame": {"at": (0, 0.0), "clip": "Idle", "face": (0, 9)}}
s.d["cast"]["still"] = {"look": "chapala", "who": "laghu_lame", "at": [0.0, -0.35], "face": [6.0, -0.35], "fallen": 1, "bed": 0.03, "hidden": True}
s.p["still"], s.h["still"], s.clip["still"] = (0.0, -0.35), 0.3, "Idle"
s.shot(4.6, raw([2.6, 1.7, 1.9], [0.0, 0.9, -0.7], to=[2.45, 1.65, 1.75]), [(1.3, "chapala", "He was supposed to stay on the hill.")],
       {"angada": {"at": (0.0, 0.75), "face": (0, -9), "bears": None, "clip": "Knees_Sunk", "blend": 0, "eyes": "still"}, "laghu_lame": {"show": False}, "still": {"show": True}, "chapala": {"at": (0, -1.75), "clip": "Idle", "eyes": "still"}}, fov=36, heads=[])
s.shot(7.0, on("angada", 26, 1.7), ("angada", "He saw somebody behind me. He came down to warn me, and I didn't hear him."), {"angada": {"clip": "Knees_Talk", "eyes": "chapala"}}, fov=32)
s.shot(3.0, on("chapala", -20, 1.7), None, {"angada": {"clip": "Knees_Sunk"}, "chapala": {"eyes": "angada"}})
s.shot(7.4, on("angada", 22, 1.55), [(1.2, "angada", "He stood in front of me. He couldn't jump aside. Because of his leg.")], {"angada": {"clip": "Knees_Talk", "eyes": [0.0, 1.1, -1.6]}}, fov=32)
s.shot(4.6, on("chapala", -18, 1.5), None, {"angada": {"clip": "Knees_Sunk", "eyes": "still"}, "chapala": {"eyes": "angada", "mood": 0.8}})
s.shot(7.0, raw([2.0, 1.35, 0.7], [0.0, 0.78, -0.85], to=[1.75, 1.3, 0.5]), None, {"chapala": {"at": (0, -1.05), "clip": "Knees_Down", "eyes": "still"}, "cord": {"show": True, "in_hands": ["chapala", "both"]}}, [(1.6, "chapala", {"clip": "Knees_Hold"}), (5.0, "chapala", {"clip": "Knees_Heart"})], fov=36, heads=[])
s.shot(4.0, raw([-1.9, 1.25, 0.1], [0.0, 0.92, -0.7], to=[-1.75, 1.22, 0.05]), None, {"chapala": {"clip": "Knees_Heart_Stay", "blend": 0}, "angada": {"clip": "Knees_Low"}}, fov=38, heads=[])
s.shot(6.6, over("angada", "chapala", 1), ("chapala", "Go. Bring it to an end. And then come back here and sit down with me."), {"chapala": {"clip": "Knees_Talk", "eyes": "angada"}, "angada": {"clip": "Knees_Sunk", "eyes": "chapala"}}, fov=36)
s.shot(5.6, raw([2.8, 1.5, -3.6], [0.0, 0.8, 0.4], to=[3.8, 2.6, -5.2]), None, {"chapala": {"clip": "Knees_Hold"}, "angada": {"clip": "Knees_Up"}}, [(1.7, "angada", {"go": [0, 0, 5.4], "over": 3.8, "steps": True, "clip": "Walk", "then": "Idle", "face": [0, 20]})], fov=42, heads=[])
s.save()

# ================================================================== part 2, the field
RED = {"look": "runner"}
# ------------------------------------------------------------------ Lakshmana: +z is where the enemy stands
# Restaged 31 Dec: 11 pictures, each with one thing to see. The blow; the stillness round him; the spear drawn
# and broken; Rama and Sushena across him; Hanuman goes; Rama's grief; Angada's question; the mountain comes;
# the peak by the tents; the herb and his eyes; Rama gets up. Nobody stands while he lies there, but Hanuman.
LOW["Spear"] = 0.73
FACE = (0.0, -0.66)   # where Lakshmana's face is when he lies
FAR = (-10.0, -70.0)  # the way to the mountain
s = Stage("ch10_lakshmana", "Chapter 10, 'Lakshmana'. The field in the morning, flat for 7 m; the enemy stands towards +z, the tents towards -z.", {
    "lakshmana": (None, 0, 1.0, (0, 9), {"fallen": 1, "bed": 0.03, "hidden": True}), "lak_up": ("prince", -1.9, 0.3, (0, 1.0), {"who": "lakshmana", "bow": True}),
    "rama": (None, -0.50, -0.30, (9, -0.30), {"clip": "Spear_Grip", "hidden": True}),
    "sushena": (None, 0.15, -1.60, (0.1, 9), {"clip": "Knees", "hidden": True}), "angada": (None, -0.2, 3.2, FACE, {"holds": "mace", "armed": False, "clip": "Kneel", "hidden": True}),
    "hanuman": (None, -1.0, -2.6, FACE, {"clip": "Kneel", "hidden": True}), "vibhishana": (None, 0.0, -0.7, (0, 9)),
    "spear": ("thing:spear_of_ravana", 0, -0.32, (0, 9), {"hidden": True}), "flies": ("thing:spear_of_ravana", 0, 30, (0, -90), {"hidden": True}),
    "held": "thing:spear_held", "head_": "thing:spear_head", "butt": "thing:spear_butt",
    "peak": ("mountain", -12.5, -14.5, (0, 0), {"hidden": True, "size": 1.3}), "peak_air": ("mountain", -30, -200, (0, 0), {"hidden": True, "size": 0.55}),
    "han_air": ("hanuman", -30, -200, (0, 0), {"who": "hanuman", "hidden": True, "size": 1.0}), "herb": ("thing:herb_sprig", 0.30, -0.66, (0, 0), {"hidden": True}),})
s.h["lakshmana"] = 0.30
HOLDS = {"R": ["lakshmana", "DEF-hand.R", 0.0, 0.05, 0.0], "L": ["lakshmana", "DEF-hand.R", 0.02, 0.09, 0.05]}
DOWN = {i: {"show": True, "eyes": "lakshmana"} for i in ("rama", "sushena", "angada", "hanuman")}
# 0 the blow: he steps in front of Vibhishana, and the cut falls on the stroke
s.shot(3.7, raw([5.0, 1.55, 1.6], [0.0, 1.45, 0.4], to=[4.8, 1.55, 1.5]), None, {"lak_up": {"walk": (0, 1.0), "speed": 1.7, "soft": [0.2, 0.3], "eyes": [0, 2, 40]}, "vibhishana": {"eyes": [0, 3, 40]}},
       [(1.9, "lak_up", {"face": (0, 9), "turns": 6}), (2.75, "flies", {"show": True, "from": [0, 4.2, 34], "go": [0, 1.42, 1.25], "over": 0.85, "ease": False, "tip": 85})], fov=40, heads=["lak_up", "vibhishana"], sky=["morning", "clear", 0.0],
       fx=[[2.75, "sound:swing1", -8.0, 0.7], [3.6, "flash", [0, 1.4, 1.2], 1.0], [3.6, "sound:hit1", -2.0, 0.7], [3.62, "quake", [0, 0, 1.0], 0.4]])
# 1 stillness: he lies across the picture, Rama behind him with his face to us, the others on their knees at his head and feet
s.shot(6.0, raw([5.4, 3.3, 0.9], [-0.3, 0.6, 0.45], to=[5.1, 3.1, 0.85]), None, {"lak_up": {"show": False}, "flies": {"show": False}, "lakshmana": {"show": True, "shut": True}, "spear": {"show": True}, **DOWN,
       "vibhishana": {"at": (-1.1, 4.4), "face": FACE, "clip": "Bow_Head", "eyes": None}}, fov=42, heads=[],
       fx=[[1.2, "dust", [-3.2, 0.1, 2.8], 0.7], [3.4, "dust", [-3.6, 0.1, -2.0], 0.7]])
# 2 the spear: drawn, held, broken, in one picture; arrows strike his armour and he does not look up
s.shot(8.2, raw([1.9, 1.40, -1.5], [-0.35, 1.05, -0.32], to=[1.7, 1.36, -1.4]), None, {"sushena": {"show": False}, "spear": {"show": False}, "held": {"show": True, "fist": ["rama", "R"]}, "rama": {"clip": "Spear_Draw", "eyes": None}},
       [(5.0, "rama", {"clip": "Spear_Break"}), (5.6, "held", {"show": False}), (5.6, "head_", {"show": True, "fist": ["rama", "R"]}), (5.6, "butt", {"show": True, "fist": ["rama", "L"]})], fov=36, heads=["rama"],
       fx=[[1.4, "sparks", ["rama", -0.22, 1.12, -0.10], 0.5], [1.42, "sound:hit1", -8.0, 1.3], [3.6, "sparks", ["rama", 0.18, 1.15, -0.14], 0.5], [3.62, "sound:hit1", -8.0, 1.2], [5.6, "sound:hit0", -2.0, 0.8], [5.62, "dust", [-0.05, 0.95, -0.3], 0.3]])
# 3 three faces: Rama asks, Sushena at his head answers, and his calm face lies between them
s.shot(11.6, raw([1.7, 1.15, 1.2], [-0.15, 0.72, -0.95], to=[1.6, 1.12, 1.05]), [(0.5, "rama", "Stay with him, all of you. Sushena. Tell me."), (5.4, "sushena", "He's breathing. His face hasn't changed. Hanuman, you know the way.")],
       {"head_": {"show": False}, "butt": {"show": False}, "rama": {"clip": "Knees", "eyes": "angada"}, "sushena": {"show": True, "clip": "Knees", "eyes": "lakshmana"}},
       [(3.0, "rama", {"eyes": "sushena", "gaze": 1.5}), (5.4, "sushena", {"clip": "Knees_Talk", "eyes": "rama"}), (5.6, "rama", {"eyes": "lakshmana", "gaze": 1.5}), (9.0, "sushena", {"clip": "Knees", "eyes": "hanuman", "gaze": 1.5}), (9.6, "hanuman", {"clip": "Kneel_Up"})], fov=40, heads=["rama", "sushena"])
# 4 Hanuman is already in the air: he comes up over us, large, the others small behind him
s.shot(2.5, raw([-0.2, 0.6, -6.8], ["hanuman", 0, 1.0, 0]), None, {"hanuman": {"from": [-1.0, 1.0, -2.6], "go": [-22.0, 31.0, -36.0], "over": 3.6, "clip": "Leap_Fly", "blend": 0, "face": FAR, "eyes": None}}, fov=50, heads=[], fx=[[0.02, "dust", [-1.0, 0.1, -2.6], 2.2], [0.03, "quake", [-1.0, 0, -2.6], 0.4]])
# 5 Rama's grief: his brother's hand in his, his face whole, hardly a movement
s.shot(8.4, raw([0.95, 0.85, -1.15], [-0.47, 1.22, -0.30], to=[0.85, 0.85, -1.05]), ("rama", "I would give Lanka and everything in it for him. What is a victory to me, if he does not see it?"),
       {"hanuman": {"show": False}, "sushena": {"show": False}, "rama": {"at": (-0.52, -0.38), "face": (9, -0.38), "clip": "Knees_Hold", "eyes": "lakshmana", "hands": HOLDS}}, fov=30, heads=["rama"])
# 6 Angada beside Sushena: the question, the long time, the answer, and what it does to him
s.shot(14.0, raw([0.75, 1.2, 1.3], [0.65, 1.12, -1.7], to=[0.74, 1.18, 1.1]), [(1.0, "angada", "Grandfather. When the herbs come. Is there one for Laghu?"), (9.2, "sushena", "They only wake somebody who's still breathing, my boy.")],
       {"angada": {"at": (1.15, -1.75), "face": (0.9, 9), "eyes": "lakshmana", "clip": "Kneel"}, "sushena": {"show": True, "clip": "Knees", "eyes": "lakshmana"}},
       [(3.6, "angada", {"eyes": "sushena", "gaze": 1.2}), (6.6, "sushena", {"eyes": "angada", "gaze": 0.8}), (9.2, "sushena", {"clip": "Knees_Talk"}), (11.6, "sushena", {"clip": "Knees"}), (12.2, "angada", {"eyes": [1.1, 0.1, -0.6], "mood": 0.7, "gaze": 0.8})], fov=30, heads=["angada", "sushena"])
# 7 the mountain comes: first his face, calm, the wind in his fur and the broken root on his palm; then the picture draws back, and it is a whole mountain
s.shot(8.0, raw(["han_air", 1.2, 1.55, 2.5], ["han_air", -0.1, 1.80, 0], to=["han_air", 4.8, 3.0, 15.0], till=["han_air", -0.3, 3.95, 0]), None,
       {"han_air": {"show": True, "from": [26.0, 36.0, 52.0], "go": [6.0, 30.0, 6.0], "over": 8.0, "ease": False, "clip": "Mountain_Palm", "blend": 0, "face": (-20, -60), "eyes": None, "tip": 14},
        "peak_air": {"show": True, "in_hands": ["han_air", "R", 0, 1.27, 0, 340], "within": 0.01}}, fov=42, heads=[], sky=["morning", "clear", 0.0])
# 8 later: the peak stands beside the tents, and they are small before it
s.shot(5.6, raw([4.4, 1.2, 7.0], [-6.0, 4.0, -7.0], to=[4.2, 1.2, 6.6]), None, {"han_air": {"show": False}, "peak_air": {"show": False, "in_hands": None}, "peak": {"show": True},
       "hanuman": {"show": True, "from": [-3.2, 0, -3.6], "at": (-3.2, -3.6), "face": (0, 0), "clip": "Idle", "eyes": "lakshmana"}, "angada": {"at": (-0.2, 3.2), "face": FACE, "eyes": "lakshmana", "mood": 0.0},
       "sushena": {"clip": "Knees", "face": (0.1, 9), "eyes": "lakshmana"}, "rama": {"at": (-0.80, -0.38), "eyes": "lakshmana"}}, fov=50, heads=[], sky=["evening", "clear", 0.0])
# 9 the herb, and his eyes: Sushena's hand holds it to his face; he sees whose hand holds his
s.shot(9.4, raw([0.14, 1.85, -0.22], [0.06, 0.27, -0.74], to=[0.13, 1.75, -0.23]), [(4.2, "lakshmana", "Why are you sitting here? You've got a promise to keep.")],
       {"herb": {"show": True, "in_hands": ["sushena", "R"]}, "sushena": {"at": (0.42, -1.32), "face": (0.1, -0.5), "clip": "Knees", "hands": {"R": [0.27, 0.42, -0.84]}, "reach": 0.01}, "hanuman": {"show": False}}, [(2.4, "lakshmana", {"shut": False, "eyes": "rama"})], fov=28, heads=[])
# 10 Rama gets up: slowly, his face to us, then to the field
s.shot(7.6, raw([1.5, 1.25, 1.3], [-0.78, 1.22, -0.36], to=[1.6, 1.4, 1.5], till=[-0.78, 1.86, -0.36]), [(4.6, "rama", "Yes. I have.")], {"rama": {"clip": "Knees_Hold"}, "hanuman": {"show": True}, "sushena": {"show": False}, "herb": {"show": False}},
       [(1.6, "rama", {"clip": "Knees_Up", "hands": {}, "blend": 0.6}), (5.4, "rama", {"eyes": [6, 2, 30], "gaze": 1.2})], fov=34, heads=["rama"])
s.save()

# ------------------------------------------------------------------ The chariot of the gods
rows = {}
for i in range(12):
    x = (i % 6 - 2.5) * 1.9 + (0.5 if i > 5 else 0)
    rows["r%d" % i] = (["runner", "chapala", "runner"][i % 3], x, -5.0 - 2.0 * (i // 6), (x * 0.6, 30), {"tint": ["c0a070", "a0b090", "b8a0c8", "f0d890"][i % 4]})
CAR = (3.0, 2.6)
s = Stage("ch10_chariot_of_the_gods", "Chapter 10, 'The chariot of the gods'. The field, flat for 9 m; the enemy stands towards +z.", {
    "rama": (None, 0, 0, (0, 30), {"bow": True}), "lakshmana": (None, -1.5, -1.1, (0, 30), {"bow": True}), "angada": (None, -2.6, -2.2, (0, 30), {"holds": "mace"}), **rows,
    "gold": ("chariot:indra", CAR[0], CAR[1], (CAR[0], 90), {"hidden": True})})
s.d["cast"]["matali"] = {"look": "prince", "who": "matali", "rides": "gold", "at": [-0.45, 0.42]}
s.p["matali"], s.h["matali"], s.clip["matali"] = (CAR[0] - 0.45, CAR[1] + 0.42), 2.9, "Idle"
UP = [2.0, 5.5, 40.0]
s.shot(4.0, raw([1.2, 1.1, 5.2], [-0.5, 1.75, -1.5], to=[1.1, 1.1, 4.9], till=[-0.3, 2.0, -1.5]), None, {"gold": {"show": False}, "matali": {"show": False}}, [(1.4, i, {"eyes": [2.6, 14, 8]}) for i in ("rama", "lakshmana", "angada")], fov=42, heads=[], fx=[[1.2, "shaft", [CAR[0], 0, CAR[1]], 1.6, None]])
s.shot(5.4, raw([-3.4, 1.0, 8.6], [2.0, 8.0, -9.0], to=[-3.1, 1.1, 8.2], till=[2.2, 1.6, 1.4]), None, {"gold": {"show": True, "from": [CAR[0], 13.0, -21.0], "go": [CAR[0], 0, CAR[1]], "over": 4.4, "ease": True}, "matali": {"show": True}, **{i: {"eyes": "matali"} for i in ("rama", "lakshmana", "angada")}}, fov=52, heads=[],
       fx=[[0.1, "shaft", [CAR[0], 0, CAR[1]], 3.0, None], [4.1, "dust", [CAR[0], 0.1, CAR[1] + 1.0], 1.6], [4.2, "dust", [CAR[0], 0.1, CAR[1] - 1.2], 1.6]])
s.shot(5.8, raw([1.6, 1.7, 4.4], ["matali", 0, 1.62, 0], to=[1.8, 1.75, 4.3]), ("matali", "Indra sends you this. You have been fighting on foot for long enough."), {"matali": {"eyes": "rama", "clip": "Idle"}}, fov=38, heads=["matali"])
FOLD = {"L": ["rama", 0.035, 1.30, 0.30], "R": ["rama", -0.035, 1.30, 0.30]}
s.shot(4.6, raw([1.6, 1.5, -3.2], ["rama", 0, 1.35, 0], to=[2.6, 1.5, -3.4]), None, {"rama": {"at": (0.7, -0.5), "walk": (5.2, -0.5), "speed": 1.0, "armed": False, "hands": FOLD, "eyes": "gold"}, "lakshmana": {"at": (-2.0, 0.6), "face": "rama", "eyes": "rama"}, "angada": {"at": (-3.0, 0.2), "face": "rama", "eyes": "rama"}}, fov=42, heads=["rama"])
s.shot(4.2, raw([4.6, 1.5, 9.9], ["rama", 0, 1.3, 0], to=[3.2, 1.5, 9.9]), None, {"rama": {"at": (4.4, 8.3), "walk": (0.7, 8.3), "speed": 1.0, "soft": [0, 0.4], "hands": FOLD}}, fov=44, heads=["rama"])
s.shot(3.8, raw([-0.7, 1.5, 3.4], ["rama", 0, 1.4, 0], to=[-0.5, 1.5, 3.2]), None, {"rama": {"at": (0.8, 0.6), "face": (3.0, 0.9), "hands": {}, "clip": "Namaste", "blend": 0.4, "eyes": "gold"}}, fov=36, heads=["rama"])
s.shot(6.8, over("angada", "rama", -1), ("rama", "When I face him, ten of his guards will come from behind. I would like you to stand there."), {"rama": {"clip": "Talk_1", "face": "angada", "eyes": "angada"}, "angada": {"at": (-1.0, -0.3), "face": "rama", "eyes": "rama"}, "lakshmana": {"at": (-3.4, 1.6)}}, fov=34)
s.shot(2.6, on("angada", -22, 1.7), ("angada", "At your back?"), {"rama": {"clip": "Idle"}})
s.shot(2.2, on("rama", 22, 1.7), ("rama", "Yes."), {})
s.shot(4.0, on("angada", -26, 1.6), ("angada", "I came to your cave with this in my hand."), {}, [(0.6, "angada", {"eyes": ["angada", -0.4, 0.9, 0.5]}), (2.6, "angada", {"eyes": "rama"})])
s.shot(5.0, over("angada", "rama", 1), ("rama", "Yes. And you put it down, and sat beside me."), {"rama": {"clip": "Shoulder", "at": (-0.35, -0.02)}}, fov=34)
s.shot(3.0, raw([6.0, 2.1, 4.2], [CAR[0] + 0.3, 2.2, CAR[1] - 0.8], to=[5.8, 2.2, 4.0]), None, {"rama": {"from": [CAR[0], 0.35, CAR[1] - 2.0], "go": [CAR[0] + 0.35, 1.0, CAR[1] - 0.30], "over": 1.5, "clip": "Walk", "then": "Idle", "face": (CAR[0], 60), "armed": True, "eyes": None}}, fov=36, heads=["rama"])
s.p["rama"] = (CAR[0] + 0.35, CAR[1] - 0.30)
s.shot(9.4, raw([1.5, 2.15, 0.35], [CAR[0] + 0.3, 2.72, CAR[1] - 0.3], to=[1.6, 2.2, 0.5]), ("rama", "When I sat by the sea, Laghu brought me a cup of water every evening. He thought that I did not notice. We will think of him today, you and I."), {"rama": {"clip": "Idle", "face": (0.2, -0.6), "eyes": "angada"}, "angada": {"at": (0.4, -0.9), "face": "gold", "eyes": "rama"}}, fov=36, heads=["rama"])
s.shot(3.6, raw([1.35, 2.0, 0.6], [0.4, 1.86, -0.9], to=[1.25, 1.98, 0.45]), None, {"angada": {"mood": 0.6}}, fov=30, heads=["angada"])
s.shot(7.0, raw([-0.4, 2.15, -2.9], [CAR[0], 2.3, CAR[1]], to=[-0.5, 2.25, -3.4], till=[CAR[0], 2.0, CAR[1] + 14]), None, {"rama": {"face": (CAR[0], 90), "eyes": None, "turns": 3.0}},
       [(1.8, "gold", {"go": [CAR[0], 0, CAR[1] + 26], "over": 5.6, "ease": True}), (1.8, "rama", {"go": [CAR[0] + 0.35, 1.0, CAR[1] + 25.7], "over": 5.6, "ease": True})], fov=42, heads=[], fx=[[2.2, "dust", [CAR[0], 0.1, CAR[1] - 1], 1.4], [2.9, "dust", [CAR[0], 0.1, CAR[1]], 1.4]])
s.save()

# ------------------------------------------------------------------ Nine fathers: the guards come from +z
N9 = lambda i: ((i - 4.5) * 2.7, 12.0 + 0.10 * (i - 4.5) ** 2)
s = Stage("ch10_nine_fathers", "Chapter 10, 'Nine fathers'. The field behind Rama's chariot, flat for 16 m towards +z, from where the guards come.", {
    "angada": (None, 0, 0, (0, 30), {"holds": "mace"}), "lines": ("thing:nine_lines", -0.10, 0.12, (-0.10, 40), {"hidden": True}),
    **{"g%d" % i: ("general", N9(i)[0], 24.0, (N9(i)[0], 0), {"who": "r_ten", "mask": i, "size": 0.86, "holds": "khadga"}) for i in range(10)},
    "one": ("general", 0, 11.0, (0, 0), {"who": "r_ten", "mask": -1, "holds": "khadga", "hidden": True})})
for i in range(10):
    s.h["g%d" % i] = 3.0
haze = lambda ts: [[t, "dust", [x, 0.6, z], 3.0] for t, x, z in ts]
s.shot(6.4, raw([1.7, 1.5, -3.4], [0.0, 1.7, 6.0], to=[1.2, 1.35, -2.6]), None, {**{"g%d" % i: {"walk": N9(i), "speed": 1.7, "clip": "Walk", "soft": [0, 0.5], "face": (N9(i)[0] * 0.2, -20)} for i in range(10)}, "angada": {"clip": "Sword_Idle"}}, fov=50, heads=[],
       fx=haze([(0.1, -9, 19), (0.2, 0, 20), (0.3, 8, 19), (1.2, -5, 17), (1.3, 5, 17), (2.4, -10, 15), (2.5, 1, 15), (2.6, 10, 15)]) + [[0.8, "quake", [0, 0, 16], 0.5], [2.0, "quake", [0, 0, 15], 0.6], [3.2, "quake", [0, 0, 14], 0.7]])
s.shot(3.8, raw([-7.5, 1.1, 8.0], [0.5, 2.7, 13.0], to=[-5.2, 1.1, 8.0]), None, {**{"g%d" % i: {"at": N9(i), "clip": "Idle", "face": (0, 0)} for i in range(10)}}, fov=44, heads=[], fx=haze([(0.1, -4, 15), (0.8, 4, 15)]))
s.shot(3.6, on("angada", -20, 1.9), None, {"angada": {"clip": "Idle", "eyes": [0, 2.8, 12]}}, [(2.0, "angada", {"eyes": ["angada", 0.0, 0.3, 0.8]})], fov=34)
s.shot(4.2, raw([2.3, 1.0, 2.4], [0.0, 0.75, 0.2], to=[2.1, 0.95, 2.1]), None, {"angada": {"clip": "Kneel_Down"}}, [(1.6, "angada", {"clip": "Kneel_Lay"}), (3.0, "angada", {"armed": False}), (3.0, "lines", {"show": True})], fov=38, heads=[])
s.shot(8.6, raw([-0.95, 1.05, 1.9], [0.0, 1.22, 0.0], to=[-0.85, 1.04, 1.75]), ("angada", "Your sons are lying behind me. They're tired, and so am I. Once more. Please."), {"angada": {"clip": "Kneel", "eyes": [0.0, 0.1, 0.9]}, "lines": {"show": True}}, fov=32)
s.shot(3.2, raw([0.30, 0.98, 1.62], [-0.10, 0.22, 0.80], to=[0.24, 0.92, 1.54]), None, {}, fov=36, heads=[])
s.shot(7.2, raw([0.10, 0.78, 1.34], [-0.10, 0.24, 0.81], to=[0.02, 0.70, 1.24]), None, {}, [(0.8, "lines", {"lines": 9, "every": 0.62})], fov=34, heads=[])
s.shot(3.4, raw([-0.8, 1.0, 1.6], [0.0, 1.22, 0.0], to=[-0.74, 1.0, 1.5]), None, {}, [(1.2, "angada", {"eyes": [0, 2.8, 12]})], fov=32, heads=["angada"])
s.shot(5.0, raw([1.5, 1.0, -2.8], [0.0, 2.0, 8.0], to=[1.7, 1.2, -3.1]), None, {"lines": {"show": False}, "angada": {"clip": "Kneel_Up", "armed": True}, **{"g%d" % i: {"go": [N9(i)[0] * 0.12, 0, 11.4], "over": 2.4, "steps": True, "clip": "Walk", "then": "Idle", "soft": [0.3, 0.3]} for i in range(10)}},
       [(2.3, "g%d" % i, {"show": False}) for i in range(10)] + [(2.3, "one", {"show": True})] + [(1.6, "angada", {"clip": "Sword_Idle"})], fov=48, heads=[], fx=[[t, "dust", [x, y, 10.2], 4.0] for t in (1.5, 1.8, 2.1, 2.3) for x in (-2.4, 0, 2.4) for y in (0.8, 2.6)] + [[2.3, "quake", [0, 0, 11], 1.2]])
s.shot(3.8, raw([-1.4, 0.8, 6.6], [0.0, 3.0, 11.0], to=[-1.2, 0.8, 7.0]), None, {**{"g%d" % i: {"show": False} for i in range(10)}, "one": {"show": True, "clip": "Idle"}}, fov=44, heads=[], fx=haze([(0.05, -2, 13), (0.1, 2, 13)]))
s.save()

# ------------------------------------------------------------------ The tenth face: he has become as tall as Vali was
s = Stage("ch10_the_tenth_face", "Chapter 10, 'The tenth face', from 'I loved you'. Dust and silence; flat for 4 m.", {
    "angada": (None, 0, 0, (0, 9)), "tenth": ("king", 0, 0.98, (0, -9), {"who": "vali", "gilded": True}), "armour": ("thing:empty_armour", 0, 0.98, (0, -9), {"hidden": True, "size": 1.02}), "face": ("thing:father_mask", 0, 0.5, (0, -9), {"hidden": True})})
s.h["tenth"] = 2.05
s.shot(3.6, raw([3.6, 1.4, 0.5], [0, 1.5, 0.5], to=[3.2, 1.4, 0.5]), None, {"angada": {"eyes": "tenth"}, "tenth": {"eyes": "angada"}}, fov=36, heads=["angada", "tenth"])
s.shot(3.6, over("tenth", "angada", 1), ("angada", "I loved you."), {}, fov=32)
s.shot(3.0, over("angada", "tenth", 1), None, {}, fov=32, heads=["tenth"])
s.shot(6.0, on("angada", 20, 1.55), [(0.3, "angada", "You were wrong. And I was wrong too."), (4.0, "angada", "That's all.")], {"tenth": {"show": False}}, fov=32)
s.shot(3.4, raw([-1.5, 1.95, -0.35], [0.0, 1.90, 0.62], to=[-1.35, 1.95, -0.25]), None, {"tenth": {"show": True}, "angada": {"clip": "Mask_Take"}}, fov=36, heads=["tenth"])
s.shot(3.2, raw([0.30, 1.95, 1.75], [0.0, 1.92, 0.0], to=[0.34, 1.97, 1.62]), None, {"tenth": {"show": False}, "face": {"show": True, "in_hands": ["angada", "both", 0, 0.0, 0.05, 180, 0], "within": 0.0}, "angada": {"clip": "Mask_Off", "blend": 0, "eyes": None}}, fov=34, heads=["angada"])
s.shot(3.6, raw([-2.6, 1.35, -1.5], [0.05, 1.2, 0.75], to=[-2.4, 1.3, -1.45]), None, {"armour": {"show": True}, "angada": {"clip": "Mask_Hold", "eyes": [0, 1.75, 0.98]}}, fov=40, heads=[])
s.shot(4.4, raw([4.3, 1.1, -0.7], [0, 1.05, 0.6], to=[4.0, 1.0, -0.6]), None, {}, [(1.5, "armour", {"falls": True})], fov=42, heads=[], fx=[[2.05, "dust", [0, 0.1, 1.0], 1.4], [2.02, "sound:hit2", -6.0, 0.6], [2.2, "sound:step", 0.0, 0.7]])
s.shot(4.0, on("angada", -22, 1.6), None, {"angada": {"eyes": "face", "mood": 0.7}}, fov=32, heads=["angada"])
s.shot(5.4, raw([1.9, 1.05, 1.5], [0.0, 0.75, 0.2], to=[1.75, 1.0, 1.35]), None, {"angada": {"clip": "Kneel_Keep"}}, [(0.7, "angada", {"clip": "Kneel_Set"}), (2.8, "face", {"in_hands": None, "from": [0.0, 0.07, 0.74], "tip": -90})], fov=36, heads=["angada"])
s.shot(4.2, raw([0.75, 1.0, 1.35], [0.0, 0.10, 0.70], to=[0.70, 1.1, 1.30]), None, {"armour": {"show": False}, "face": {"in_hands": None, "from": [0.0, 0.07, 0.74], "tip": -90}, "angada": {"clip": "Kneel"}}, fov=34, heads=[], fx=[[0.3, "dust", [0.8, 0.02, 1.4], 0.4]])
s.shot(5.0, raw([0.9, 1.0, 2.9], [0.3, 1.6, -6.0], to=[1.0, 1.2, 3.4], till=[0.2, 3.0, -14.0]), None, {"armour": {"show": False}, "angada": {"clip": "Kneel", "eyes": None}}, fov=46, heads=[])
s.save()

# ================================================================== part 2 ends: the arrow
# ------------------------------------------------------------------ The arrow: on the ridge; +z runs along it, from Rama's chariot to Ravana's; the field lies towards -x, 5 m lower
# 9 pictures. Angada turns round; Matali's word; Rama alone with the arrow at his brow (the stillness); Ravana knows, looks
# past him at the garden, and lifts his bow once more; the string let go, slowed; no sound: the bow slides from his hand;
# he falls from the chariot, and the ground shakes once; Rama lowers his bow; the long quiet, and the flowers on the wind.
GOLD, BLACK = (0.0, -6.0), (0.0, 7.5)
RAMA, RAV = [0.35, 1.0, -6.3], [0.0, 1.0, 7.9]
s = Stage("ch10_the_arrow", "Chapter 10, 'The arrow'. A ridge 26 m long and 8 m wide above the field, +z along it; the field lies towards -x.", {
    "gold": ("chariot:indra", GOLD[0], GOLD[1], (0, 90)), "black": ("chariot:ravana", BLACK[0], BLACK[1], (0, -90)),
    "rama": (None, RAMA[0], RAMA[2], (0.35, 90), {"bow": True}), "ravana": ("ravana", RAV[0], RAV[2], (0, -90), {"bow": True, "bow_size": 1.4}),
    "angada": (None, -18.0, 0.0, (-60, 0), {"holds": "mace"}), "arrow": "arrow", "shaft": "arrow"})
s.d["cast"]["rama"]["at"] = RAMA
s.d["cast"]["ravana"]["at"] = RAV
s.d["cast"]["matali"] = {"look": "prince", "who": "matali", "rides": "gold", "at": [-0.45, 0.42]}
s.p["matali"], s.h["matali"], s.clip["matali"] = (GOLD[0] - 0.45, GOLD[1] + 0.42), 2.9, "Idle"
RH, VH = 2.93, 3.55   # where Rama's and Ravana's eyes are, above the ridge
CHEST = {"L": ["rama", 0.17, 1.30, 0.30], "R": ["rama", -0.17, 1.30, 0.30]}
BROW = {"L": ["rama", 0.17, 1.80, 0.22], "R": ["rama", -0.17, 1.80, 0.22]}
# 0 Angada has stood with his back to it; now he turns, and behind him, high up, the two chariots stand still
s.shot(5.6, raw([-20.9, -4.55, -0.6], [-18.0, -4.2, 0.0], to=[-20.75, -4.55, -0.55]), None, {"angada": {"eyes": None}, "rama": {"eyes": "ravana"}, "ravana": {"eyes": "rama"}},
       [(1.2, "angada", {"face": (0, 0), "turns": 2.2}), (2.4, "angada", {"eyes": [0, 3, 0], "gaze": 1.2})], fov=50, heads=[], sky=["evening", "clear", 0.0])
# 1 Matali, his eyes on the enemy, Rama behind him
s.shot(5.4, raw([-1.5, RH, -2.5], [-0.05, RH - 0.05, -6.0], to=[-1.4, RH, -2.7]), ("matali", "You know which arrow it has to be, Rama."), {"matali": {"eyes": [0, 3.4, 7.9]}, "rama": {"eyes": "ravana"}}, [(3.4, "rama", {"eyes": ["rama", 0.3, 1.2, 0.5], "gaze": 0.9})], fov=34, heads=["matali", "rama"])
# 2 the stillness: one arrow, lifted with both hands to his forehead; his eyes close
s.shot(8.4, raw([0.75, RH - 0.28, -4.0], [0.35, RH - 0.10, -6.3], to=[0.70, RH - 0.28, -4.15]), None, {"matali": {"show": False}, "rama": {"armed": False, "eyes": None, "hands": CHEST},
       "shaft": {"show": True, "in_hands": ["rama", "both", -0.6, 0.03, 0, 90, 0]}}, [(1.8, "rama", {"hands": BROW, "reach": 1.5}), (4.6, "rama", {"shut": True})], fov=28, heads=["rama"])
# 3 Ravana sees it, and knows it; he looks past Rama, at the garden behind the city; then he lifts his bow once more
s.shot(10.0, raw([-2.2, 2.5, 3.6], [0.0, VH - 0.5, 7.9], to=[-2.1, 2.5, 3.8]), None, {"ravana": {"eyes": "rama"}},
       [(2.2, "ravana", {"eyes": [-14, 2.5, -90], "gaze": 0.45}), (5.6, "ravana", {"eyes": "rama", "gaze": 0.6}), (6.6, "ravana", {"hands": {"L": ["ravana", 0.40, 1.28, 0.58], "R": ["ravana", 0.0, 1.30, 0.18]}, "reach": 1.6})], fov=40, heads=["ravana"])
# 4 the bow drawn; he lets go of the string
s.shot(4.6, raw([2.5, RH - 0.05, -3.9], [0.3, RH - 0.2, -6.2], to=[2.4, RH - 0.05, -4.0]), None, {"shaft": {"show": False}, "matali": {"show": True}, "rama": {"armed": True, "shut": False, "hands": {}, "pose": ["Bow_Draw", 0.0, 1.03], "eyes": [0, VH, 60]}}, fov=34, heads=["rama"])
s.shot(1.5, raw([1.6, RH + 0.3, -9.0], [0.3, RH - 0.2, 0.0]), None, {"rama": {"pose": ["Bow_Draw", 1.04, 1.40]}, "arrow": {"show": True, "from": [0.3, RH - 0.25, -5.6], "face": (0.0, 90), "go": [0.0, VH - 0.75, 7.6], "over": 1.3, "ease": False}}, fov=44, heads=[], slow=0.6)
# 6 no sound. He stands. The bow slides out of his hand first
s.shot(5.4, raw([-2.0, 2.7, 4.4], [0.0, VH - 0.75, 7.9], to=[-1.95, 2.7, 4.5]), None, {"arrow": {"show": False}, "rama": {"clip": "Idle"}, "ravana": {"eyes": None}}, [(2.6, "ravana", {"drops": 1.3, "drop": 3.0, "hands": {}})], fov=38, heads=["ravana"],
       fx=[[0.02, "flash", [0.0, VH - 0.8, 7.7], 0.6]])
# 7 then he falls from the chariot, and the ground of Lanka shakes once
s.shot(6.0, raw([-5.2, 4.4, 11.5], [0.0, 0.4, 10.4], to=[-5.1, 4.3, 11.4]), None, {"ravana": {"lies": 2.3, "wait": 0.9, "go": [0.0, 0.0, 8.9], "over": 3.2, "ease": True}}, fov=50, heads=[],
       fx=[[3.2, "quake", [0, 0, 10.5], 0.9], [3.2, "dust", [0, 0.2, 11.6], 3.0], [3.22, "sound:slam", -2.0, 0.7]])
# 8 Rama lowers his bow. No joy in his face
s.shot(6.0, raw([-1.2, RH - 0.05, -4.0], [0.35, RH - 0.08, -6.3], to=[-1.1, RH - 0.05, -4.15]), None, {"matali": {"show": False}, "rama": {"clip": "Arms_Bow_Low", "eyes": [0, 0.4, 10.5], "gaze": 0.8}}, fov=30, heads=["rama"])
# 9 it is quiet for a long time; then the wind comes back, and it smells of flowers
s.shot(8.0, raw([-4.6, 2.6, -12.4], [0.0, 1.0, 6.0], to=[-4.4, 2.8, -12.0]), None, {"matali": {"show": True}}, fov=44, heads=[], fx=[[3.0, "petals", [0, 0, 0], 1.0]])
s.save()
