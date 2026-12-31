"""Chapter 9, The Stealer of Faces: its scenes as in script/new/chapter-9.md. Run: python3 tools/stage/ch9_faces.py, then the level's recipe."""
import stage
from stage import Stage, on, over, two, raw

stage.NAMES.update({"laghu2": "Laghu", "vajra": "Vajradamshtra", "false_nila": "Nila"})
stage.NAMES["bird"] = "Shuka"
stage.TALL.update({"laghu2": 1.21, "vajra": 2.9, "false_nila": 1.85, "vibhishana": 1.95, "garuda": 2.9, "bird": 0.4})
stage.LOOK.update({"vibhishana": "prince", "nila": "chapala", "nala": "runner", "false_nila": "chapala", "laghu2": "chapala"})
VIB = {"tint": "6a86a0"}
FALSE = {"who": "nila"}
TWO = {"who": "laghu"}

# ---------------------------------------------------------------- the camp by the trench; +z is the front
s = Stage("ch9_order", "The Stealer of Faces, 'Somebody gave an order': flat 6 m.", {
    "nila": (None, -1.5, 1.6, "chapala"), "chapala": (None, 1.3, 1.9, "nila"), "nala": (None, 2.3, 0.2, "nila"), "vibhishana": (None, -2.5, -0.1, "nila", VIB), "angada": (None, 0.2, -1.5, "nila")})
s.shot(4.2, raw([4.4, 2.3, -4.2], [-0.4, 1.4, 1.2], to=[3.9, 2.1, -3.7]), ("nila", "Who told the left wing to go back?"), {"nila": {"clip": "Idle_Talking"}}, fov=48)
s.shot(3.6, on("chapala", 24, 1.9), ("chapala", "You did. I was standing beside you."), {"chapala": {"eyes": "nila"}, "nila": {"clip": "Idle"}})
s.shot(3.8, on("nila", -24, 2.0), ("nila", "I've been in the trench since this morning!"), {"nila": {"eyes": "chapala"}})
s.shot(5.0, raw([0.3, 4.4, -5.4], [0, 0.9, 0.6], to=[0.3, 4.8, -5.8]), None, {
    "nila": {"walk": (-2.2, 2.7), "face": "chapala", "speed": 0.7, "clip": "Walk"}, "chapala": {"walk": (2.4, 2.9), "face": "nila", "speed": 0.7}, "nala": {"walk": (3.6, -0.1), "face": "nila", "speed": 0.7}, "vibhishana": {"walk": (-3.4, -0.7), "face": "angada", "speed": 0.6}, "angada": {"walk": (0.2, -2.3), "face": (0, 2), "speed": 0.6}}, fov=50)
s.shot(4.8, on("vibhishana", 22, 2.1), ("vibhishana", "Vajradamshtra. He can take any face that he has seen."), {"vibhishana": {"face": "angada", "eyes": "angada"}})
s.shot(3.8, on("angada", -20, 2.1), ("angada", "I know that name. How do we recognise him?"), {"angada": {"face": "vibhishana", "eyes": "vibhishana"}})
s.shot(6.0, over("angada", "vibhishana", 1), ("vibhishana", "He takes the face, and the voice. He can't take what you know about each other."))
s.shot(4.6, on("nala", 20, 2.1), ("nala", "We need a secret word. Something that nobody can guess."), {"nala": {"face": (0, 1), "clip": "Idle_Talking"}})
s.shot(3.6, raw([0.2, 1.8, -5.2], [0.4, 1.35, 1.4]), None, {"nala": {"clip": "Idle"}, "nila": {"face": "nala", "eyes": "nala"}, "chapala": {"face": "nala", "eyes": "nala"}, "vibhishana": {"face": "nala", "eyes": "nala"}, "angada": {"face": "nala", "eyes": "nala"}}, fov=52)
s.shot(3.6, on("nala", 14, 1.8), ("nala", "I can't think of one."), {"nala": {"eyes": "angada"}})
s.shot(2.8, on("chapala", 20, 1.9), ("chapala", "That's Nala."))
s.save()

# ---------------------------------------------------------------- the trench after the fight; the false one behind him
s = Stage("ch9_polite", "The Stealer of Faces, 'The polite Nila': 6 m of trench.", {"angada": (None, 0, 0, (0, 40)), "false_nila": (None, 0.4, -2.2, "angada", FALSE)})
s.shot(5.8, on("false_nila", 22, 2.1), ("false_nila", "Well done, Angada! You fight magnificently. Your father would be proud of you."), {"false_nila": {"eyes": "angada"}, "angada": {"face": "false_nila", "eyes": "false_nila"}})
s.shot(2.6, on("angada", -20, 2.0), ("angada", "Thank you."))
s.shot(3.8, raw([1.7, 1.7, 5.4], [0, 1.35, 0.6], to=[1.6, 1.7, 5.2]), None, {"angada": {"face": (0, 40), "eyes": None, "walk": (0, 1.7), "speed": 0.8}, "false_nila": {"clip": "Idle"}}, fov=36, heads=["angada"])
s.shot(6.0, raw([0.9, 1.65, 3.9], [-0.05, 1.5, 1.7], to=[0.8, 1.65, 3.7]), ("angada", "Nila's known me since I could walk. He's never said \"well done\" to me."), {"angada": {"clip": "Idle"}}, fov=34, heads=["angada"])
s.shot(4.0, raw([1.9, 1.7, 4.4], [0.1, 1.3, -1.0]), None, {"angada": {"face": (0, 40)}}, [(1.2, "false_nila", {"show": False}), (2.2, "angada", {"face": (0, -20)})], fov=42, heads=["angada"], fx=[[1.0, "smoke", [0.4, 1.1, -2.2], 1.8], [0.5, "sound:growl1", [0.4, 1, -2.2], 1.0], [2.4, "smoke", [-2.6, 0.8, 0.4], 2.0], [2.8, "smoke", [2.6, 0.8, 1.4], 2.0]])
s.save()

# ---------------------------------------------------------------- the shelter; the real one sits bound against the back wall
s = Stage("ch9_tied", "The Stealer of Faces, the real Nila, tied up in a shelter: flat 5 m.", {"nila": (None, 0, 1.6, "angada", {"clip": "Sit"}), "angada": (None, 0, -1.6, "nila"), "bonds": ("prop:bonds", 0, 1.3)})
s.shot(4.4, raw([1.7, 1.6, -3.0], [0, 0.8, 1.4], to=[1.5, 1.5, -2.5]), None, {"angada": {"at": (0, -2.4), "walk": (0, 0.5), "then": "Kneel"}, "nila": {"eyes": "angada"}}, fov=42, heads=["nila"])
s.shot(5.0, raw([2.0, 0.95, 0.75], [0, 0.68, 1.35]), ("nila", "He's been walking about with my face? What did he say?"), {"bonds": {"show": False}, "nila": {"clip": "Sit_Talk"}}, fov=38, heads=["nila"])
s.shot(3.0, raw([-1.3, 1.1, 1.7], [0, 1.0, 0.5]), ("angada", "That I fight magnificently."), {"nila": {"clip": "Sit"}}, fov=38, heads=["angada"])
s.shot(5.0, raw([1.7, 0.95, 0.75], [0, 0.70, 1.4]), ("nila", "And it took you until now to notice?"), {"nila": {"clip": "Sit_Talk", "eyes": "angada"}}, fov=36, heads=["nila"])
s.save()

# ---------------------------------------------------------------- mud, a cord with knots; +z is down the trench
s = Stage("ch9_cord", "The Stealer of Faces, 'The cord': 5 m of trench.", {"angada": (None, 0, -1.2, (0, 0)), "cord": ("thing:knot_cord", 0, -0.35), "chapala": (None, 4.2, -4.0, "angada")})
s.shot(3.6, raw([0.8, 0.7, 0.9], [0, 0.25, -0.4], to=[0.7, 0.6, 0.7]), None, {"angada": {"at": (0, -2.2), "walk": (0, -0.95), "then": "Kneel"}}, fov=40, heads=[])
s.shot(3.8, raw([1.4, 1.3, 1.1], [0, 1.0, -0.9], to=[1.2, 1.3, 0.9]), None, {"angada": {"clip": "Kneel"}, "cord": {"in_hands": ["angada", "both"], "within": 0.5}}, fov=38, heads=["angada"])
s.shot(4.4, on("chapala", 22, 2.0), ("chapala", "He never takes that off."), {"angada": {"clip": "Hold", "face": "chapala"}, "chapala": {"at": (2.9, -2.6), "walk": (1.5, -1.5), "face": "angada", "eyes": "cord"}})
s.shot(3.8, on("angada", -22, 2.0), ("angada", "Then he left it here for us."), {"angada": {"eyes": "chapala"}, "chapala": {"clip": "Idle"}})
s.shot(3.6, raw([0.4, 2.3, -4.6], [-0.4, 1.1, 5.0], to=[0.3, 2.2, -4.2]), None, {"angada": {"face": (-1.5, 9), "eyes": None}, "chapala": {"face": (-1.5, 9), "eyes": None}}, fov=48, heads=[])
s.save()

# ---------------------------------------------------------------- the flooded shrine; the two stand ten steps apart at z 3
PAIR = {"laghu2": (None, -4, 3.0, "angada", TWO), "laghu": (None, 4, 3.0, "angada")}
s = Stage("ch9_two", "The Stealer of Faces, 'Two Laghus': the yard, 9 m.", {**PAIR, "angada": (None, 0, -2.0, (0, 4)), "chapala": (None, -1.6, -3.3, (0, 4))})
s.shot(4.8, raw([0.4, 2.9, -7.2], [0, 1.0, 2.6], to=[0.3, 2.6, -6.4]), None, {"angada": {"at": (0, -3.6), "walk": (0, -2.0)}, "chapala": {"at": (-1.6, -4.9), "walk": (-1.6, -3.3)}}, fov=50, heads=[])
s.shot(4.2, on("laghu2", 18, 2.0), ("laghu2", "Angada! At last! That one's the rakshasa!"), {"laghu2": {"eyes": "angada"}})
s.shot(3.8, on("laghu", -18, 2.0), ("laghu", "I'm not. He is. Oh, this is stupid."), {"laghu": {"eyes": "angada"}})
s.shot(4.0, on("angada", 16, 2.0), None, {"angada": {"face": "laghu2", "eyes": "laghu2"}}, [(2.0, "angada", {"face": "laghu", "eyes": "laghu"})], heads=["angada"])
s.shot(2.8, on("angada", 16, 1.9), ("angada", "How's your leg?"), {"angada": {"face": "laghu2", "eyes": "laghu2"}})
s.shot(7.4, on("laghu2", 18, 1.8), ("laghu2", "Good! It doesn't hurt any more at all. I forgave you for that long ago, Angada. You mustn't think about it any more."), {"laghu2": {"clip": "Idle_Talking"}})
s.shot(4.2, on("angada", 12, 1.6), None, {"angada": {"clip": "Bow_Head_Stay", "eyes": "laghu2"}, "laghu2": {"clip": "Idle"}})
s.shot(2.6, on("angada", -14, 1.8), ("angada", "And yours?"), {"angada": {"clip": "Idle", "face": "laghu", "eyes": "laghu"}})
s.shot(4.8, on("laghu", -18, 1.8), ("laghu", "It hurts. It's damp in here. Can you hurry up?"))
s.save()

s = Stage("ch9_limps", "The Stealer of Faces, he gives Laghu his cord back; the other stands behind him.", {**PAIR, "angada": (None, 3.1, 1.9, "laghu", {"clip": "Kneel"}), "cord": "thing:knot_cord", "chapala": (None, 1.4, -1.6, "laghu")})
s.shot(4.6, raw([1.5, 1.2, 3.9], [3.6, 0.85, 2.4], to=[1.7, 1.15, 3.8]), None, {"cord": {"show": True, "in_hands": ["angada", "both"]}, "laghu": {"eyes": "angada"}}, [(2.6, "cord", {"in_hands": ["laghu", "both"], "within": 0.6})], fov=38, heads=["laghu"])
s.shot(5.6, raw([5.0, 1.15, 1.0], [2.2, 0.95, 2.2], to=[4.8, 1.15, 1.0]), ("angada", "And he limps with the left. I know that better than you do."), {"cord": {"in_hands": ["laghu", "both"]}, "laghu2": {"eyes": "angada"}}, fov=40, heads=["angada"])
s.save()

# ---------------------------------------------------------------- he takes the face off
VAJ = {"vajra": ("general", -4, 3.0, "angada", {"who": "r_vajra", "size": 1.5, "hidden": True})}
s = Stage("ch9_teeth", "The Stealer of Faces, 'Teeth like diamonds': the yard, 9 m.", {"laghu2": PAIR["laghu2"], "laghu": PAIR["laghu"], **VAJ, "angada": (None, 2.6, 1.2, "laghu2"), "chapala": (None, 3.4, -0.2, "laghu")})
s.h["vajra"] = 2.85
s.shot(4.4, raw([-0.4, 1.5, 0.6], [-4, 1.6, 3.0], to=[-0.7, 1.4, 0.8]), None, {"laghu2": {"eyes": "angada"}, "laghu": {"walk": (4.6, -0.6)}}, [(1.4, "laghu2", {"show": False}), (1.4, "vajra", {"show": True})], fov=54, heads=[], fx=[[1.1, "smoke", [-4, 1.0, 3.0], 1.8]])
s.shot(4.0, on("vajra", 20, 2.6), ("vajra", "Pity. You liked what I said. I saw it."), {"vajra": {"eyes": "angada"}, "laghu": {"show": False}, "chapala": {"show": False}})
s.shot(2.8, on("angada", -20, 2.0), ("angada", "Yes. I did."), {"angada": {"eyes": "vajra"}})
s.shot(3.8, on("vajra", 12, 2.3), ("vajra", "I can be anybody for you, you know."))
s.shot(5.8, on("angada", 18, 2.0), ("angada", "You were somebody's wife once. You put something into the food of a holy man."))
s.shot(3.4, on("vajra", 6, 2.9, up=0.32), None, {"vajra": {"clip": "Idle"}})
s.shot(3.4, on("vajra", 18, 2.3), ("vajra", "Shuka! Did he send you?"))
s.shot(4.8, raw([4.4, 1.7, -0.6], [-0.6, 1.6, 2.2], to=[4.1, 1.7, -0.4]), ("angada", "No. He's too ashamed. That's why I've come."), fov=44, heads=["angada"])
s.save()

# ---------------------------------------------------------------- the broken wall is at x = 7.4, 1.5 m high at z 1
s = Stage("ch9_bird", "The Stealer of Faces, the green bird on the broken wall (x 7.4, 1.75 m high, z 1).", {"angada": (None, 0.4, -1.4, (3, 2)), "vajra": ("general", 2.6, 1.6, (2.6, -9), {"who": "r_vajra", "size": 1.5, "fallen": 1}), "bird": ("parrot", 5.0, 1.0, "angada", {"even": 1})})
STONE = [5.0, 1.0]
s.d["cast"]["bird"]["at"] = [5.0, 1.14, 1.0]
s.d["cast"]["seat"] = {"look": "thing:hiding_rock", "at": [5.2, 1.1], "face": [5.2, 60]}
s.shot(5.0, raw([-1.6, 1.9, -4.4], [3.4, 0.9, 1.6], to=[-1.2, 1.8, -3.9]), None, fov=46, heads=[])
s.shot(5.0, raw([3.4, 1.35, -0.9], [5.0, 1.45, 1.0], to=[3.6, 1.35, -0.7]), None, fov=36, heads=[])
s.shot(3.4, on("angada", 18, 2.0), ("angada", "It's over, Shuka."), {"angada": {"face": (5, 1), "eyes": [5.0, 1.45, 1.0]}})
s.shot(4.6, raw([3.7, 1.4, -0.4], [5.0, 1.45, 1.0]), ("bird", "I thought I'd be glad."), fov=30, heads=[])
s.shot(5.0, raw([-1.4, 1.5, -3.4], [3.6, 2.2, 1.4], till=[10, 6, 14]), None, {"bird": {"go": [16, 9, 26], "over": 4.6, "face": (16, 26), "clip": "flap"}}, fov=50, heads=[])
s.save()

# ---------------------------------------------------------------- the edge of the cliff is at z 2; Lanka lies towards +z
s = Stage("ch9_brothers", "The Stealer of Faces, 'Brothers': the cliff at night; they sit on its edge looking at +z.", {"vibhishana": (None, -0.75, 0.8, (-0.75, 60), {**VIB, "clip": "Sit"}), "angada": (None, 0.75, 0.8, (0.75, 60), {"clip": "Sit"})})
BACK = raw([0.2, 1.75, -4.6], [0, 1.35, 6.0], to=[0.15, 1.65, -4.1])
s.shot(5.6, BACK, None, fov=46, heads=[])
s.shot(7.2, raw([1.2, 1.0, 3.0], [-0.65, 0.85, 0.8], to=[1.1, 1.0, 2.9]), ("vibhishana", "They tell me what you said to my brother in the hall. That you loved your father, and that he was wrong."), {"vibhishana": {"clip": "Sit_Talk"}}, fov=36, heads=["vibhishana"])
s.shot(2.6, raw([-1.1, 1.0, 2.9], [0.7, 0.85, 0.8]), ("angada", "Yes."), {"vibhishana": {"clip": "Sit"}}, fov=36, heads=["angada"])
s.shot(6.2, raw([1.0, 1.0, 2.7], [-0.7, 0.88, 0.8], to=[0.9, 1.0, 2.6]), ("vibhishana", "Ravana taught me to read. He was never patient with anybody, but he was with me."), {"vibhishana": {"clip": "Sit_Talk"}}, fov=34, heads=["vibhishana"])
s.shot(4.4, BACK, None, {"vibhishana": {"clip": "Sit_Low_Stay"}}, fov=40, heads=[])
s.shot(6.4, raw([1.0, 1.0, 2.7], [-0.7, 0.84, 0.8], to=[0.9, 1.0, 2.6]), ("vibhishana", "I've tried to do without one of the two. Either he's wicked, or I love him. It doesn't work."), {"vibhishana": {"clip": "Sit"}}, fov=34, heads=["vibhishana"])
s.shot(3.8, raw([-1.0, 1.0, 2.7], [0.7, 0.86, 0.8]), ("angada", "No. You have to carry both."), {"angada": {"clip": "Sit_Talk"}}, fov=34, heads=["angada"])
s.shot(3.2, raw([1.0, 1.0, 2.7], [-0.7, 0.86, 0.8]), ("vibhishana", "Does it get lighter?"), {"angada": {"clip": "Sit"}, "vibhishana": {"eyes": "angada"}}, fov=34, heads=["vibhishana"])
s.shot(4.0, raw([-1.0, 1.0, 2.7], [0.7, 0.86, 0.8]), ("angada", "You get used to the weight."), fov=32, heads=["angada"])
s.shot(8.0, BACK, None, {"vibhishana": {"clip": "Sit", "eyes": None}}, [(3.6, "vibhishana", {"clip": "Sit_Up"}), (5.2, "vibhishana", {"walk": (-3.6, -3.4), "speed": 1.2})], fov=44, heads=[])
s.save()

s = Stage("ch9_wings_go", "The Stealer of Faces, Garuda takes his feather back: the same cliff.", {"angada": (None, 0.6, 0.0, (0.6, 60)), "garuda": ("garuda", 0, 40, "angada", {"clip": "flap"}), "feather": "prop:feather"})
s.d["cast"]["garuda"]["at"] = [6, 26, 60]
s.shot(4.6, raw([0.0, 1.0, -5.0], [1.0, 4.0, 12], till=[0.8, 7.0, 20]), None, {"garuda": {"go": [0.6, 7.0, 18], "over": 4.6, "clip": "flap"}, "angada": {"eyes": [0.6, 9, 20]}}, fov=54, heads=[])
s.shot(4.4, raw([-2.8, 1.5, -2.6], [0.6, 1.7, 1.6]), None, {"garuda": {"from": [0.6, 5.0, 9.0], "go": [0.6, 0, 3.2], "over": 2.8}, "angada": {"eyes": "garuda"}}, [(2.8, "garuda", {"clip": "Idle"})], fov=52, heads=["angada"], fx=[[2.6, "dust", [0.6, 0.2, 3.0], 1.4]])
s.shot(5.2, raw([2.1, 1.5, 2.0], [0.55, 1.12, 0.0], to=[1.9, 1.5, 1.8]), None, {"garuda": {"clip": "Idle", "at": (0.6, 3.2)}, "angada": {"clip": "Hold"}}, [(1.8, "feather", {"show": True, "in_hands": ["angada", "both"]})], fov=38, heads=["angada"], fx=[[0.6, "gold", [0.6, 1.4, 0.2], 1.0], [1.7, "gold", [0.6, 1.2, 0.5], 0.8]])
s.shot(4.8, on("garuda", 24, 4.4), ("garuda", "The rest of this war will be fought on the ground."), {"feather": {"in_hands": ["angada", "both"]}})
s.shot(3.6, on("angada", -20, 1.9), ("angada", "I'd have liked to keep them."), {"angada": {"clip": "Hold", "eyes": "garuda"}})
s.shot(7.8, over("angada", "garuda", 1), ("garuda", "You do not need them. You stood on your own feet in Ravana's hall, son of Vali, and nobody could move you."))
s.shot(4.8, raw([5.0, 1.8, -1.2], [0.6, 1.7, 1.5], to=[5.2, 1.8, -1.3]), None, {"garuda": {"clip": "bow"}, "angada": {"clip": "Idle"}}, [(1.0, "feather", {"show": False})], fov=46, heads=["angada"], fx=[[1.0, "gold", [0.6, 1.3, 0.7], 0.8]])
s.shot(5.4, raw([-0.4, 1.3, -4.4], [0.7, 2.6, 6], till=[1.4, 9.0, 24]), None, {"garuda": {"clip": "flap", "go": [6, 24, 50], "over": 5.0, "face": (6, 50)}, "angada": {"eyes": [4, 14, 30]}}, fov=52, heads=[], fx=[[0.2, "dust", [0.6, 0.2, 3.0], 1.6]])
s.save()
