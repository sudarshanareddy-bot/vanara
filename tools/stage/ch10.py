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
