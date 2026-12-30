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
LOW["Spear"] = 0.73
s = Stage("ch10_lakshmana", "Chapter 10, 'Lakshmana'. The field in the morning, flat for 7 m; the enemy stands towards +z, the tents towards -z.", {
    "lakshmana": (None, 0, 1.0, (0, 9), {"fallen": 1, "bed": 0.03}), "rama": (None, -0.50, -0.30, (9, -0.30), {"clip": "Spear_Grip"}),
    "sushena": (None, 1.5, -2.9, (0, 0)), "angada": (None, 2.7, 3.2, (9, 14), {"holds": "mace"}), "hanuman": (None, 0.8, 3.2, (0, 0)), "vibhishana": (None, -1.7, 2.1, (0, 0)),
    "spear": ("thing:spear_of_ravana", 0, -0.32, (0, 9)), "held": "thing:spear_held", "head_": "thing:spear_head", "butt": "thing:spear_butt", "peak": ("peak", -13.0, -15.0, (0, 0), {"hidden": True}),})
s.h["lakshmana"] = 0.30
HOLDS = {"R": ["lakshmana", "DEF-hand.R", 0.0, 0.05, 0.0], "L": ["lakshmana", "DEF-hand.R", 0.02, 0.09, 0.05]}
ARROWS = lambda ts: [[t, "clash", [x + 2.0, 7.0, 16.0], 0.6, [x, 1.0, z]] for t, x, z in ts]
s.shot(5.2, raw([4.3, 1.5, -0.9], [-0.1, 0.72, 0.3], to=[3.6, 1.3, -0.7]), None, {"lakshmana": {"shut": True}, "rama": {"eyes": "lakshmana"}, "sushena": {"eyes": "lakshmana"}, "hanuman": {"eyes": "lakshmana"}, "vibhishana": {"eyes": "lakshmana", "clip": "Bow_Head"}}, fov=44, heads=[],
       fx=[[0.6, "sound:swing1", -10.0, 1.4], [1.2, "dust", [-2.6, 0.1, 3.4], 0.8], [2.4, "dust", [3.4, 0.1, 2.6], 0.8], [4.0, "dust", [-3.0, 0.1, -0.6], 0.8]])
s.shot(4.6, raw([1.9, 1.05, 0.9], [-0.30, 0.92, -0.32], to=[1.7, 1.05, 0.75]), None, {"spear": {"show": False}, "held": {"show": True, "fist": ["rama", "R"]}, "rama": {"clip": "Spear_Draw", "eyes": None}}, fov=36, heads=["rama"],
       fx=[[1.0, "sparks", ["rama", -0.22, 1.12, -0.10], 0.5], [1.02, "sound:hit1", -8.0, 1.3], [2.7, "sparks", ["rama", 0.18, 1.15, -0.14], 0.5], [2.72, "sound:hit1", -8.0, 1.2]])
s.shot(2.6, raw([1.5, 1.15, -1.5], [-0.35, 0.98, -0.30], to=[1.4, 1.15, -1.4]), None, {"rama": {"clip": "Spear_Break", "blend": 0}}, [(0.60, "held", {"show": False}), (0.60, "head_", {"show": True, "fist": ["rama", "R"]}), (0.60, "butt", {"show": True, "fist": ["rama", "L"]})], fov=36, heads=["rama"], fx=[[0.60, "sound:wood", -2.0, 0.8], [0.62, "dust", [-0.05, 0.95, -0.3], 0.3]])
s.shot(5.6, raw([0.75, 1.15, 0.95], [-0.45, 1.24, -0.30], to=[0.65, 1.15, 0.85]), ("rama", "Stay with him, all of you. Sushena. Tell me."), {"head_": {"show": False}, "butt": {"show": False}, "rama": {"clip": "Knees", "eyes": "sushena"}, "sushena": {"at": (0.72, -0.62), "face": (-0.1, -0.35), "clip": "Knees", "eyes": "lakshmana"}}, fov=34,
       fx=[[1.6, "sparks", ["rama", 0.20, 1.10, -0.12], 0.5], [1.62, "sound:hit1", -8.0, 1.3]])
s.shot(6.0, raw([-0.15, 1.05, 0.75], [0.70, 1.02, -0.62], to=[-0.08, 1.05, 0.68]), ("sushena", "He's breathing. His face hasn't changed. Hanuman, you know the way."), {"sushena": {"clip": "Knees_Talk"}, "rama": {"eyes": "lakshmana"}}, [(3.4, "sushena", {"clip": "Knees", "eyes": "hanuman"})], fov=34)
s.shot(3.2, raw([-0.4, 0.7, -2.4], ["hanuman", 0, 1.0, 0]), None, {"hanuman": {"from": [0.8, 1.4, 3.2], "go": [-6.0, 22.0, -16.0], "over": 3.1, "clip": "Leap_Fly", "blend": 0, "face": (-20, -90)}}, fov=54, heads=[], fx=[[0.02, "dust", [0.8, 0.1, 3.2], 2.4], [0.03, "quake", [0.8, 0, 3.2], 0.5]])
s.shot(7.6, raw([1.15, 1.05, 0.55], [-0.42, 1.10, -0.30], to=[1.0, 1.05, 0.45]), ("rama", "I would give Lanka and everything in it for him. What is a victory to me, if he does not see it?"), {"hanuman": {"show": False}, "rama": {"clip": "Knees_Low", "eyes": "lakshmana"}}, fov=34)
s.shot(6.4, raw([1.35, 1.45, 2.1], [1.5, 1.15, -0.75], to=[1.3, 1.4, 1.9]), [(1.3, "angada", "Grandfather. When the herbs come. Is there one for Laghu?")],
       {"angada": {"at": (1.95, -0.95), "face": "sushena", "eyes": "sushena", "clip": "Kneel", "armed": False}, "sushena": {"clip": "Knees", "eyes": "lakshmana"}}, fov=36, heads=["angada", "sushena"])
s.shot(3.8, raw([-0.35, 0.95, 0.35], [0.74, 1.14, -0.62], to=[-0.28, 0.95, 0.30]), None, {}, [(1.7, "sushena", {"eyes": "angada", "face": (3.0, -1.2), "turns": 2.0})], fov=30, heads=["sushena"])
s.shot(5.0, over("angada", "sushena", 1), ("sushena", "They only wake somebody who's still breathing, my boy."), {}, fov=34)
s.shot(4.0, raw([1.0, 1.35, 0.35], [1.9, 1.20, -0.95], to=[1.05, 1.34, 0.25]), None, {}, [(1.5, "angada", {"clip": "Kneel", "eyes": [1.6, 0.1, -0.3], "mood": 0.7})], fov=30, heads=["angada"])
s.shot(4.6, raw([5.0, 1.5, 6.4], [-2.5, 2.6, -5.0], to=[4.6, 1.5, 5.9]), None, {"peak": {"show": True}, "hanuman": {"show": True, "from": [-4.4, 0, -5.6], "at": (-4.4, -5.6), "face": (0, 0), "clip": "Idle", "eyes": "lakshmana"}, "vibhishana": {"clip": "Idle"}, "angada": {"at": (2.3, 0.3), "clip": "Idle", "face": "lakshmana", "eyes": "lakshmana", "mood": 0.0},
       "rama": {"at": (-0.52, -0.38), "clip": "Knees_Hold", "eyes": "lakshmana", "hands": HOLDS}, "sushena": {"clip": "Knees_Hold", "face": (-0.1, -0.35), "eyes": "lakshmana"}}, fov=46, heads=[], sky=["evening", "clear", 0.0])
s.shot(5.4, raw([0.42, 0.85, 0.10], [0.0, 0.22, -0.66], to=[0.38, 0.80, 0.05]), None, {}, [(1.9, "lakshmana", {"shut": False, "eyes": "rama"})], fov=34, heads=[])
s.shot(5.0, raw([0.55, 0.62, 0.20], [0.0, 0.26, -0.62], to=[0.50, 0.60, 0.16]), ("lakshmana", "Why are you sitting here? You've got a promise to keep."), {}, fov=34, heads=[])
s.shot(4.0, raw([0.75, 0.92, 0.35], [-0.46, 1.18, -0.36], to=[0.66, 0.92, 0.28]), None, {"rama": {"clip": "Knees_Hold"}}, fov=30, heads=["rama"])
s.shot(5.0, raw([2.6, 1.3, 2.6], [-0.35, 1.25, -0.35], to=[2.5, 1.35, 2.4]), [(2.4, "rama", "Yes. I have.")], {"rama": {"clip": "Knees_Up", "hands": {}}, "angada": {"at": (3.4, 0.0)}}, [(2.3, "rama", {"clip": "Idle", "eyes": [6, 2, 30]})], fov=40, heads=["rama"])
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
s.shot(5.8, raw([0.9, 1.7, 3.9], ["matali", 0, 1.62, 0], to=[1.1, 1.75, 3.8]), ("matali", "Indra sends you this. You have been fighting on foot for long enough."), {"matali": {"eyes": "rama", "clip": "Idle"}}, fov=38, heads=["matali"])
FOLD = {"L": ["rama", 0.035, 1.30, 0.30], "R": ["rama", -0.035, 1.30, 0.30]}
s.shot(4.6, raw([1.6, 1.5, -3.2], ["rama", 0, 1.35, 0], to=[2.6, 1.5, -3.4]), None, {"rama": {"at": (0.7, -0.5), "walk": (5.2, -0.5), "speed": 1.0, "armed": False, "hands": FOLD, "eyes": "gold"}, "lakshmana": {"at": (-2.0, 0.6), "face": "rama", "eyes": "rama"}, "angada": {"at": (-3.0, 0.2), "face": "rama", "eyes": "rama"}}, fov=42, heads=["rama"])
s.shot(4.2, raw([4.6, 1.5, 9.9], ["rama", 0, 1.3, 0], to=[3.2, 1.5, 9.9]), None, {"rama": {"at": (4.4, 8.3), "walk": (0.7, 8.3), "speed": 1.0, "soft": [0, 0.4], "hands": FOLD}}, fov=44, heads=["rama"])
s.shot(3.8, raw([-0.7, 1.5, 3.4], ["rama", 0, 1.4, 0], to=[-0.5, 1.5, 3.2]), None, {"rama": {"at": (0.8, 0.6), "face": (3.0, 0.9), "hands": {}, "clip": "Namaste", "blend": 0.4, "eyes": "gold"}}, fov=36, heads=["rama"])
s.shot(6.8, over("angada", "rama", -1), ("rama", "When I face him, ten of his guards will come from behind. I would like you to stand there."), {"rama": {"clip": "Talk_1", "face": "angada", "eyes": "angada"}, "angada": {"at": (-1.0, -0.3), "face": "rama", "eyes": "rama"}, "lakshmana": {"at": (-3.4, 1.6)}}, fov=34)
s.shot(2.6, on("angada", -22, 1.7), ("angada", "At your back?"), {"rama": {"clip": "Idle"}})
s.shot(2.2, on("rama", 22, 1.7), ("rama", "Yes."), {})
s.shot(4.0, on("angada", -26, 1.6), ("angada", "I came to your cave with this in my hand."), {}, [(0.6, "angada", {"eyes": ["angada", -0.4, 0.9, 0.5]}), (2.6, "angada", {"eyes": "rama"})])
s.shot(5.0, over("angada", "rama", 1), ("rama", "Yes. And you put it down, and sat beside me."), {"rama": {"clip": "Shoulder", "at": (-0.35, -0.02)}}, fov=34)
s.shot(3.0, raw([0.7, 2.0, 3.9], [CAR[0], 2.2, CAR[1] - 0.5], to=[0.9, 2.1, 3.8]), None, {"rama": {"from": [CAR[0], 0.35, CAR[1] - 2.0], "go": [CAR[0] + 0.35, 1.0, CAR[1] - 0.30], "over": 1.5, "clip": "Walk", "then": "Idle", "face": (CAR[0], 60), "armed": True, "eyes": None}}, fov=36, heads=["rama"])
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
    **{"g%d" % i: ("general", N9(i)[0], 24.0, (N9(i)[0], 0), {"who": "r_ten", "mask": i, "size": 1.35, "holds": "khadga"}) for i in range(10)},
    "one": ("general", 0, 11.0, (0, 0), {"who": "r_ten", "mask": -1, "size": 1.6, "holds": "khadga", "hidden": True})})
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
s.shot(3.6, raw([-1.0, 2.35, -0.75], [0.05, 1.45, 0.90], to=[-0.85, 2.45, -0.55]), None, {"armour": {"show": True}, "angada": {"clip": "Mask_Hold", "eyes": [0, 1.75, 0.98]}}, fov=40, heads=[])
s.shot(4.4, raw([4.3, 1.1, -0.7], [0, 1.05, 0.6], to=[4.0, 1.0, -0.6]), None, {}, [(1.5, "armour", {"falls": True})], fov=42, heads=[], fx=[[2.05, "dust", [0, 0.1, 1.0], 1.4], [2.02, "sound:hit2", -6.0, 0.6], [2.2, "sound:step", 0.0, 0.7]])
s.shot(4.0, on("angada", -22, 1.6), None, {"angada": {"eyes": "face", "mood": 0.7}}, fov=32, heads=["angada"])
s.shot(5.4, raw([1.9, 1.05, 1.5], [0.0, 0.75, 0.2], to=[1.75, 1.0, 1.35]), None, {"angada": {"clip": "Kneel_Keep"}}, [(0.7, "angada", {"clip": "Kneel_Set"}), (2.8, "face", {"in_hands": None, "from": [0.0, 0.07, 0.74], "tip": -90})], fov=36, heads=["angada"])
s.shot(4.2, raw([0.30, 0.95, 1.45], [0.0, 0.06, 0.76], to=[0.26, 1.15, 1.40]), None, {"face": {"in_hands": None, "from": [0.0, 0.07, 0.74], "tip": -90}, "angada": {"clip": "Kneel"}}, fov=34, heads=[], fx=[[0.3, "dust", [0.8, 0.02, 1.4], 0.4]])
s.shot(5.0, raw([0.9, 1.0, 2.9], [0.3, 2.0, -6.0], to=[1.0, 1.2, 3.4], till=[0.2, 3.4, -14.0]), None, {"angada": {"clip": "Kneel", "eyes": None}}, fov=46, heads=[])
s.save()
