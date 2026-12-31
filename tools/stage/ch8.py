"""The scenes of chapter 8, Rama and the Ocean. The sea lies at +z in all of them.  python3 tools/stage/ch8.py"""
from stage import *

SEA = (0, 60)

# ---------------------------------------------------------------- the end of the land
s = Stage("ch8_end_of_land", "Chapter 8, 'The end of the land': the water's edge, the sea at +z.", {
    "rama": (None, 0, -7.5, SEA, {"bow": True, "unarmed": True}), "lakshmana": (None, 2.6, -9.6, SEA), "sugriva": (None, -1.7, -9.4, SEA), "angada": (None, -3.4, -10.0, SEA)})
s.shot(6.4, raw([3.6, 1.5, -13.2], [-0.3, 1.5, 0.0], to=[3.4, 1.7, -12.6]), None, {"rama": {"walk": (0, -0.6), "over": 6.4, "soft": [0, 0.6]}, "lakshmana": {"walk": (2.4, -4.4), "over": 5.0, "soft": [0, 0.5]}, "sugriva": {"walk": (-1.6, -4.2), "over": 5.0, "soft": [0, 0.5]}, "angada": {"walk": (-3.2, -4.8), "over": 5.0, "soft": [0, 0.5]}}, fov=48)
s.shot(5.4, on("sugriva", 28, 2.1), ("sugriva", "Hanuman can jump that. I've got a hundred thousand who can't."), {"sugriva": {"clip": "Talk_2", "eyes": [0, 1, 60]}, "angada": {"eyes": "sugriva"}}, heads=["sugriva"])
s.shot(4.6, raw([-2.0, 1.75, 2.9], [0.0, 1.75, -0.6], to=[-1.6, 1.75, 2.3]), None, {"rama": {"clip": "Idle", "eyes": [0, 3, 60]}, "sugriva": {"clip": "Idle"}}, fov=34, fx=[[0.2, "sound:wind", 0.0, 0.6]], heads=["rama"])
s.shot(7.0, on("rama", -24, 1.7), [(0.6, "rama", "This wind has come from there."), (3.4, "rama", "Perhaps it touched her this morning.")], {"rama": {"clip": "Idle", "eyes": [0, 2, 60]}}, heads=["rama"])
s.shot(6.4, raw([-0.6, 1.9, -7.6], [0.4, 1.35, 4.0], to=[-0.7, 2.2, -8.6]), None, {"lakshmana": {"walk": (1.15, -0.8), "over": 3.8, "soft": [0.4, 0.5], "face": SEA}}, [(4.0, "lakshmana", {"eyes": "rama"})], fov=46)
s.save()

# ---------------------------------------------------------------- the man in the sky
FOUR = {"f1": (-2.6, 15.0, 9.4), "f2": (4.6, 15.6, 9.0), "f3": (-0.6, 17.4, 10.2), "f4": (2.8, 18.0, 10.6)}
s = Stage("ch8_man_in_the_sky", "Chapter 8, 'The man in the sky': the beach, flat 7 m, the sea at +z.", {
    "rama": (None, 0, 0, SEA, {"bow": True, "unarmed": True}), "lakshmana": (None, 1.6, -0.9, SEA, {"bow": True}), "sugriva": (None, -1.7, 0.7, SEA), "angada": (None, -3.0, -0.4, SEA), "jambavan": (None, 3.2, -0.3, SEA), "hanuman": (None, 2.7, 1.1, SEA),
    "vibhishana": ("prince", 0.8, 12.0, "rama"), "shell": "thing:shell",
    **{k: ("rakshasa", v[0], v[1], (0, 0)) for k, v in FOUR.items()}})
for k, v in FOUR.items():
    s.d["cast"][k]["at"] = [v[0], v[2], v[1]]
s.d["cast"]["vibhishana"]["at"] = [0.8, 7.4, 12.0]
UP = [0.8, 9.2, 12]
s.shot(4.6, raw([-1.4, 1.3, -4.6], [0.4, 5.2, 9.0], to=[-1.2, 1.4, -4.2]), ("sugriva", "Rakshasas! Get your bows!"), {"sugriva": {"clip": "Point_Up", "eyes": UP}, "rama": {"eyes": UP}, "lakshmana": {"eyes": UP}, "angada": {"eyes": UP}, "jambavan": {"eyes": UP}, "hanuman": {"eyes": UP}, "vibhishana": {"eyes": "rama"}}, fov=56, heads=[])
s.shot(6.2, raw([-0.6, 7.6, 8.6], [0.8, 8.9, 12.0], to=[-0.3, 7.7, 9.0]), ("vibhishana", "I'm Ravana's brother. I told him to give Sita back, and he drove me out."), {"vibhishana": {"clip": "Give_Out"}}, fov=36, heads=["vibhishana"])
s.shot(7.4, raw([2.6, 8.4, 8.9], [0.8, 9.0, 12.0], to=[2.3, 8.4, 9.2]), [(0.2, "vibhishana", "I've left my home and my children behind."), (3.5, "vibhishana", "I've come to Rama. I've got nowhere else to go.")], None, fov=34, heads=["vibhishana"])
s.shot(5.0, on("sugriva", 40, 2.0), ("sugriva", "He's lying. Ravana sent him. Let me kill him now, while he's in reach."), {"sugriva": {"face": "rama", "clip": "Talk_Loud", "eyes": "rama"}, "rama": {"eyes": "sugriva"}}, heads=["sugriva"])
s.shot(3.8, raw([-2.2, 1.7, 2.7], [-0.1, 1.72, 0.0], to=[-2.0, 1.7, 2.4]), ("rama", "What do you think, Angada?"), {"rama": {"face": "angada", "clip": "Talk_Ask", "eyes": "angada"}, "sugriva": {"at": (-1.9, -1.5), "face": "rama", "clip": "Idle"}}, heads=["rama"])
s.shot(8.4, on("angada", -24, 2.1), [(0.1, "angada", "I wouldn't trust him. He's just walked out on his own brother, in the middle of a war."), (5.2, "angada", "Maybe he's honest. But we ought to find out first.")], {"angada": {"face": "rama", "clip": "Talk_2", "eyes": "rama"}}, [(5.2, "angada", {"clip": "Talk_1"})], heads=["angada"])
s.shot(6.6, on("jambavan", 26, 2.2), ("jambavan", "I don't like it either. A man who comes over from the enemy on the night before a war? It's a strange time to come."), {"jambavan": {"face": "rama", "clip": "Talk_1", "eyes": "rama"}, "rama": {"face": "jambavan", "eyes": "jambavan", "clip": "Idle"}, "hanuman": {"at": (2.4, 2.0), "face": "rama"}}, heads=["jambavan"])
s.shot(8.6, on("hanuman", 20, 2.0), [(0.1, "hanuman", "I have seen him, my lord. When Ravana wanted to have me killed, there was one man in that hall who stood up."), (6.2, "hanuman", "It was this one.")], {"hanuman": {"clip": "Talk_3", "eyes": "rama"}, "rama": {"face": "hanuman", "eyes": "hanuman"}, "jambavan": {"at": (3.7, -0.6)}}, heads=["hanuman"])
s.shot(5.0, on("rama", -22, 1.9), ("rama", "You have all spoken well, and you are right to be careful."), {"rama": {"clip": "Talk_1", "face": (0.6, 9), "eyes": "sugriva"}}, heads=["rama"])
s.shot(8.8, raw([-1.3, 1.45, 2.0], [0.0, 1.78, 0.0], to=[-1.1, 1.45, 1.7]), [(0.4, "rama", "But when somebody comes to me and says: I am yours, protect me, I protect him."), (5.4, "rama", "I have promised that. It does not matter who he is.")], {"rama": {"clip": "Talk_2", "eyes": UP}}, [(5.4, "rama", {"clip": "Talk_3"})], heads=["rama"])
s.shot(3.6, on("sugriva", 30, 1.9), ("sugriva", "And if it were Ravana himself?"), {"sugriva": {"at": (-1.7, 0.7), "face": "rama", "clip": "Talk_Ask", "eyes": "rama"}}, heads=["sugriva"])
s.shot(5.8, over("sugriva", "rama", 1), ("rama", "Then I would protect Ravana. Go and bring him down, my friend."), {"rama": {"face": "sugriva", "clip": "Talk_1", "eyes": "sugriva"}, "sugriva": {"clip": "Idle"}})
s.shot(6.4, raw([-3.2, 1.0, -1.6], [-0.2, 3.0, 6.0], to=[-3.0, 1.1, -1.9]), None, {"sugriva": {"walk": (-0.6, 3.0), "over": 2.6, "soft": [0.4, 0.4], "face": (0.8, 12), "eyes": UP}, "rama": {"face": (0.6, 9), "clip": "Idle", "eyes": UP}, "angada": {"at": (-3.6, -2.6), "face": (0, 9)}, "vibhishana": {"clip": "Idle", "face": "rama"}}, [(2.8, "sugriva", {"clip": "Give_Out"}), (3.0, "vibhishana", {"go": [0.8, 0, 4.4], "over": 3.2})], fov=52, heads=[])
s.shot(6.0, raw([3.3, 1.35, 1.2], [0.2, 0.85, 1.0], to=[3.1, 1.3, 1.2]), None, {"vibhishana": {"at": (0.0, 1.05), "face": "rama", "clip": "Feet_Down", "blend": 0, "eyes": None}, "sugriva": {"at": (-1.7, 1.9), "face": "rama", "clip": "Idle"}, "rama": {"face": "vibhishana", "eyes": "vibhishana"}, "hanuman": {"at": (-0.2, 4.2), "face": "rama"}, "jambavan": {"at": (-2.9, 3.6), "face": "rama"}, **{k: {"show": False} for k in FOUR}}, [(3.0, "vibhishana", {"clip": "Feet_Up"}), (3.0, "rama", {"clip": "Lift"})], fov=42, heads=[])
s.shot(6.4, raw([2.7, 1.75, 2.3], [0.1, 1.55, 0.5], to=[2.5, 1.75, 2.1]), None, {"rama": {"clip": "Give_Out", "in_hands": None}, "shell": {"show": True, "in_hands": ["rama", "both", 0, 0.05, 0.03, 0, 0]}, "vibhishana": {"at": (0.0, 1.0), "clip": "Bow_Head", "blend": 0}, "lakshmana": {"at": (1.3, -0.5), "face": "vibhishana"}}, [(1.0, "rama", {"hands": {"L": ["vibhishana", 0.14, 1.98, 0.02], "R": ["vibhishana", -0.14, 1.98, 0.02]}})], fov=36, fx=[[2.2, "water", [0.0, 1.9, 0.95], 0.35], [3.0, "water", [0.0, 1.9, 0.95], 0.35], [3.8, "water", [0.0, 1.85, 0.95], 0.3]], heads=[])
s.shot(7.6, over("vibhishana", "rama", -1), [(0.3, "rama", "From today you are the king of Lanka."), (3.4, "rama", "When this is over, somebody must be good to your people.")], {"shell": {"show": False, "in_hands": None}, "rama": {"clip": "Talk_1", "hands": {}, "eyes": "vibhishana"}, "vibhishana": {"clip": "Idle", "eyes": "rama"}})
s.shot(4.6, raw([1.0, 1.7, -0.9], [0.0, 1.62, 1.0], to=[0.9, 1.7, -0.8]), None, {"vibhishana": {"clip": "Bow_Head", "eyes": None}, "rama": {"clip": "Shoulders_Out", "hands": "shoulders:vibhishana"}, "lakshmana": {"at": (3.2, -1.4)}}, fov=36, heads=["vibhishana"])
s.shot(5.0, on("angada", 14, 1.8), None, {"angada": {"face": "rama", "clip": "Idle", "eyes": "rama"}}, heads=["angada"])
s.save()

# ---------------------------------------------------------------- the green bird
s = Stage("ch8_green_bird", "Chapter 8, 'The green bird': the camp, flat 4 m; the bird sits on the mast at +z.", {
    "sugriva": (None, 0, 0, (0, 9)), "angada": (None, -1.6, -0.5, (0, 9)), "bird": ("parrot", 1.2, 4.2, "sugriva"), "nila": (None, 2.4, -1.4, (0, 9)), "chapala": (None, -3.0, -1.6, (0, 9))})
s.d["cast"]["bird"]["at"] = [1.2, 3.3, 4.2]
B = [1.2, 3.3, 4.2]
eyes = {k: {"eyes": B} for k in ("sugriva", "angada", "nila", "chapala")}
s.shot(4.6, raw([-2.6, 1.3, -3.6], [0.6, 2.4, 3.0], to=[-2.4, 1.3, -3.2]), [(0.5, "shuka", "Sugriva! Ravana calls you his brother!")], {**eyes, "bird": {"clip": "flap", "from": [6.0, 6.0, 9.0], "go": B, "over": 2.4}}, fov=50, heads=[])
s.shot(4.6, raw([0.1, 3.0, 1.7], [1.2, 3.45, 4.2], to=[0.2, 3.0, 1.9]), ("shuka", "What is Rama's wife to you? Go home!"), {"bird": {"clip": "Idle"}}, fov=30, heads=[])
s.shot(5.4, on("sugriva", -24, 2.0), ("sugriva", "Tell him that I had a brother. It wasn't him."), {"sugriva": {"clip": "Talk_2", "eyes": B}}, heads=["sugriva"])
s.shot(6.6, over("sugriva", "angada", -1, apart=26), ("angada", "That's no messenger. I know that voice. He's counting our tents."), {"angada": {"face": "sugriva", "clip": "Talk_1", "eyes": "sugriva"}, "sugriva": {"face": "angada", "clip": "Idle", "eyes": "angada"}})
s.shot(3.2, raw([-0.4, 1.5, -2.8], [1.6, 3.6, 5.0]), None, {"bird": {"clip": "flap", "go": [9, 6.5, 12], "over": 3.0, "face": [20, 5, 25]}, **eyes}, fov=50, heads=[])
s.save()

# ---------------------------------------------------------------- these ropes are too tight
CROWD = [(-3.0, 0.3), (-2.6, 1.7), (-1.5, 2.8), (1.6, 2.8), (2.7, 1.7), (3.1, 0.3), (-3.9, 1.4), (3.9, 1.5), (-2.4, 3.6), (2.6, 3.6)]
s = Stage("ch8_ropes", "Chapter 8, 'The green bird', its end: Shuka kneels in the sand, the crowd round him; Rama comes from +z. Flat 5 m.", {
    "shuka": (None, 0, 0, (0, 9), {"clip": "Knees_Sunk"}), "ropes": "thing:arm_ropes", "angada": (None, -1.25, -0.5, "shuka"), "sugriva": (None, 1.9, -1.2, "shuka"), "rama": (None, 0.2, 9.0, (0, 0), {"bow": True, "unarmed": True}),
    **{"v%d" % i: ("runner", x, z, (0, 0), {"tint": ("b89060", "c8a878", "a87850", "d0b890")[i % 4]}) for i, (x, z) in enumerate(CROWD)}})
s.shot(5.6, raw([2.6, 2.6, -4.6], [0.0, 1.0, 0.8], to=[2.3, 2.5, -4.2]), ("voices", "He burned the grove! Kill him! Kill the spy!"), {"ropes": {"show": True, "worn": ["shuka", "DEF-spine.003", 0, 0, 0, 0, 0]}, "shuka": {"eyes": [0, 0, 3]}, **{"v%d" % i: {"clip": ("Talk_Loud", "Point", "Idle")[i % 3], "eyes": "shuka"} for i in range(10)}}, fov=48, heads=[])
s.shot(6.2, raw([0.75, 1.6, -2.3], [0.1, 1.4, 3.4], to=[0.7, 1.6, -2.1]), None, {"rama": {"walk": (0.15, 1.6), "over": 5.2, "soft": [0, 0.6]}, "v2": {"walk": (-2.5, 2.9), "over": 1.8, "face": "rama"}, "v3": {"walk": (2.6, 2.9), "over": 1.8, "face": "rama"}, "v8": {"walk": (-3.2, 3.9), "over": 1.8, "face": "rama"}, "v9": {"walk": (3.4, 3.9), "over": 1.8, "face": "rama"}, **{"v%d" % i: {"clip": "Idle", "eyes": "rama"} for i in (0, 1, 4, 5, 6, 7)}}, fov=44, heads=[])
s.shot(4.8, raw([-1.2, 1.2, 0.2], [0.15, 1.6, 1.5], to=[-1.1, 1.2, 0.25]), ("rama", "These ropes are too tight."), {"rama": {"clip": "Idle", "face": "shuka", "eyes": ["shuka", 0, 0.9, 0]}, "shuka": {"eyes": "rama"}}, heads=["rama"])
s.shot(4.6, on("angada", 20, 1.9), ("angada", "He's the one who told them where our forest was."), {"angada": {"face": "rama", "clip": "Talk_2", "eyes": "rama"}}, heads=["angada"])
s.shot(9.4, over("angada", "rama", 1, apart=26), [(0.2, "rama", "I know what he has done. Today he was sent with a message, and a messenger is not killed."), (6.2, "rama", "Untie him, and give him something to eat.")], {"rama": {"face": "angada", "clip": "Talk_1", "eyes": "angada"}, "angada": {"clip": "Idle"}}, [(6.2, "rama", {"clip": "Talk_3"})])
s.shot(4.4, raw([-0.3, 1.5, 1.0], [-1.0, 1.55, -0.5]), None, {"angada": {"face": "shuka", "clip": "Bow_Head", "eyes": "shuka"}, "rama": {"clip": "Idle"}}, heads=["angada"])
s.shot(5.4, raw([1.9, 1.2, 1.9], [-0.2, 0.9, 0.0], to=[1.8, 1.2, 1.8]), None, {"angada": {"at": (-0.62, -0.25), "face": "shuka", "clip": "Kneel_Down", "blend": 0, "hands": {"R": ["shuka", "DEF-upper_arm.R", 0, -0.08, -0.06]}}, "rama": {"at": (0.3, 2.4), "eyes": "shuka"}}, [(2.6, "ropes", {"show": False, "worn": None}), (2.8, "shuka", {"clip": "Knees_Low"}), (3.0, "angada", {"hands": {}}), (4.0, "shuka", {"eyes": "rama"})], fov=40, heads=[])
s.save()

# ---------------------------------------------------------------- what Shuka was
s = Stage("ch8_what_shuka_was", "Chapter 8, 'What Shuka was': night, a small fire in front of a tent, flat 3 m. The fire burns between them.", {
    "fire": ("thing:campfire", 0, 0.9), "shuka": (None, -1.0, 0, (0.3, 2.2), {"clip": "Sit"}), "angada": (None, 1.05, 0, (-0.3, 2.2), {"clip": "Sit"}), "bowl": ("thing:dish", -0.8, 0.52)})
s.shot(5.0, raw([2.7, 1.5, 3.3], [-0.1, 0.65, 0.2], to=[2.5, 1.4, 3.1]), None, {"shuka": {"clip": "Sit_Low", "eyes": ["shuka", 0, 0.2, 0.6]}, "angada": {"eyes": "shuka"}}, fov=40, sky=["night", "clear"], heads=[])
s.shot(3.8, raw([-2.1, 0.95, 1.7], [0.95, 0.95, 0.0]), ("angada", "That was a prayer."), {"angada": {"face": "shuka", "clip": "Sit_Talk", "eyes": "shuka"}}, heads=["angada"], fov=30)
s.shot(3.6, raw([0.7, 0.95, 1.5], [-1.0, 0.92, 0.0]), ("shuka", "An old habit."), {"shuka": {"clip": "Sit_Talk", "eyes": [0, 0.3, 1]}, "angada": {"clip": "Sit_Hear"}}, heads=["shuka"], fov=32)
s.shot(4.6, raw([-2.1, 0.95, 1.5], [0.95, 0.95, 0.0]), ("angada", "You said you did something terrible without knowing it."), {"angada": {"clip": "Sit_Talk"}, "shuka": {"clip": "Sit_Low"}}, heads=["angada"], fov=30)
s.shot(9.0, raw([0.5, 1.0, 1.7], [-1.0, 0.92, 0.0], to=[0.3, 1.0, 1.55]), [(0.4, "shuka", "A holy man came to my house to eat. Agastya, the greatest of them all."), (5.8, "shuka", "My wife cooked for him.")], {"shuka": {"clip": "Sit_Talk"}, "angada": {"clip": "Sit_Hear"}}, heads=["shuka"], fov=32)
s.shot(11.4, raw([0.2, 0.95, 1.3], [-1.0, 0.95, 0.0], to=[0.0, 0.95, 1.15]), [(0.3, "shuka", "Only it wasn't my wife. It was a rakshasa with her face, and he'd put human flesh into the food."), (6.8, "shuka", "Vajradamshtra was his name. He has teeth like diamonds.")], {"shuka": {"clip": "Sit_Hear", "eyes": [0, 0.4, 1]}}, [(6.8, "shuka", {"clip": "Sit_Talk"})], heads=["shuka"], fov=32)
s.shot(4.0, raw([-2.1, 0.95, 1.5], [0.95, 0.95, 0.0]), ("angada", "And the holy man thought it was you."), {"angada": {"clip": "Sit_Talk"}, "shuka": {"clip": "Sit_Low"}}, heads=["angada"], fov=30)
s.shot(8.0, raw([0.9, 0.8, 2.4], [-0.9, 0.85, 0.0], to=[0.8, 0.8, 2.2]), [(0.2, "shuka", "He cursed me before I could open my mouth."), (3.6, "shuka", "If you serve that to a guest, he said, then become one of those who eat it.")], {"shuka": {"clip": "Sit_Talk", "eyes": "angada"}, "angada": {"clip": "Sit_Hear"}}, heads=["shuka"], fov=32)
s.shot(4.0, raw([0.0, 0.7, 3.4], [0.0, 0.75, 0.0], to=[0.0, 0.75, 3.1]), None, {"shuka": {"clip": "Sit_Low", "eyes": [0, 0.4, 1]}, "angada": {"eyes": [0, 0.4, 1]}}, fov=40, heads=[])
s.shot(8.4, raw([0.5, 1.0, 1.7], [-1.0, 0.92, 0.0], to=[0.35, 1.0, 1.6]), [(0.2, "shuka", "When he found out, he was sorry, but he couldn't take it back."), (4.6, "shuka", "He only said it would end one day, when I'd seen Rama.")], {"shuka": {"clip": "Sit_Talk"}}, heads=["shuka"], fov=32)
s.shot(3.2, raw([-2.1, 0.95, 1.5], [0.95, 0.95, 0.0]), ("angada", "You saw him today."), {"angada": {"clip": "Sit_Talk"}, "shuka": {"clip": "Sit_Low"}}, heads=["angada"], fov=30)
s.shot(6.0, raw([0.2, 0.95, 1.3], [-1.0, 0.92, 0.0]), [(1.0, "shuka", "Yes. He told somebody that my ropes were too tight.")], {"shuka": {"clip": "Sit_Low", "eyes": ["shuka", 0, 0.5, 0.6]}}, [(1.0, "shuka", {"clip": "Sit_Talk"})], heads=["shuka"], fov=32)
s.shot(9.6, raw([0.9, 0.85, 2.2], [-0.95, 0.88, 0.0], to=[0.7, 0.85, 2.0]), [(0.4, "shuka", "I'll be let go tomorrow. I'll fly back to Ravana, and I'll tell him what he wants to hear, as I always do."), (7.0, "shuka", "I'm not brave, Angada.")], {"shuka": {"clip": "Sit_Talk", "eyes": "angada"}}, [(7.0, "shuka", {"clip": "Sit_Low"})], heads=["shuka"], fov=32)
s.shot(5.6, raw([-2.4, 1.3, 2.9], [0.4, 0.9, 0.4], to=[-2.3, 1.25, 2.7]), [(3.0, "angada", "I wasn't either.")], {"angada": {"at": (0.75, 0.15), "face": (0, 0.9), "clip": "Kneel_Down", "blend": 0, "hands": {"R": [0.12, 0.35, 0.8]}, "eyes": "fire"}}, [(2.6, "angada", {"hands": {}, "eyes": "shuka"})], fx=[[1.9, "embers", [0, 0.4, 0.9], 0.6]], fov=40, heads=[])
s.save()

# ---------------------------------------------------------------- three nights: the first evening. Rama himself lies there (extras/grass_bed.gd), at [2.4, 2.6].
R = [2.4, 0.25, 2.6]
s = Stage("ch8_first_evening", "Chapter 8, 'Three nights': behind Rama's bed of grass, the sea at +z.", {
    "lakshmana": (None, 0, 0, (2.4, 2.6), {"clip": "Sit"}), "angada": (None, -1.3, -2.4, (0.5, 3))})
s.shot(5.2, raw([-1.9, 2.0, -4.4], [1.3, 0.6, 2.2], to=[-1.7, 1.9, -4.0]), None, {"angada": {"walk": (-1.05, -0.35), "over": 2.6, "soft": [0, 0.5], "eyes": R}, "lakshmana": {"eyes": R}}, fov=46, heads=[])
s.shot(3.6, raw([1.0, 1.1, 1.7], [-1.0, 1.0, -0.2]), ("angada", "What's he doing?"), {"angada": {"clip": "Sit", "blend": 0, "at": (-1.05, 0.0), "face": (2.4, 2.6), "eyes": "lakshmana"}}, heads=["angada"], fov=36)
s.shot(4.8, raw([1.35, 1.05, 1.0], [0.0, 0.98, 0.0], to=[1.25, 1.05, 0.95]), ("lakshmana", "He's asking the Ocean to let us through."), {"lakshmana": {"clip": "Sit_Talk"}, "angada": {"clip": "Sit_Hear"}}, heads=["lakshmana"], fov=34)
s.shot(6.2, raw([0.9, 1.1, 1.7], [-1.0, 0.98, -0.1]), ("angada", "For three days? He could dry it up with one arrow. I've seen what he can do."), {"angada": {"clip": "Sit_Talk", "eyes": "lakshmana"}, "lakshmana": {"clip": "Sit"}}, heads=["angada"], fov=36)
s.shot(5.4, raw([1.35, 1.05, 1.0], [0.0, 0.98, 0.0], to=[1.2, 1.05, 0.9]), ("lakshmana", "Yes, he could. That's why he asks."), {"lakshmana": {"clip": "Sit_Talk", "eyes": "angada"}, "angada": {"clip": "Sit_Hear"}}, [(3.0, "lakshmana", {"clip": "Sit", "eyes": R})], heads=["lakshmana"], fov=34)
s.shot(5.6, raw([0.2, 1.25, -2.0], [1.7, 0.6, 4.0], to=[0.1, 1.5, -2.6]), None, {"angada": {"clip": "Sit", "eyes": R}, "lakshmana": {"clip": "Sit"}}, fov=48, heads=[])
s.save()

# ---------------------------------------------------------------- the bow
KIDS = {"k%d" % i: ("runner", x, z, SEA, {"size": 0.62, "tint": t}) for i, (x, z, t) in enumerate([(-5.2, 17, "e0c8a8"), (-3.9, 18, "c8a080"), (4.6, 19, "ffffff")])}
s = Stage("ch8_the_bow", "Chapter 8, 'The bow', first part: the fourth morning on the rise above the beach; Rama's bed at [0, 0.9]; the low sand lies from z 14 on.", {
    "bed": ("thing:grass_bed", 0, 0.9), "rama": (None, 0, 0.55, SEA, {"bow": True, "unarmed": True, "clip": "Sit"}), "lakshmana": (None, 1.9, -1.0, SEA), "angada": (None, -2.2, -1.4, SEA), **KIDS})
s.shot(6.4, raw([-2.5, 0.75, 2.9], [0.1, 1.0, 0.4], to=[-2.4, 0.9, 2.8]), None, {"rama": {"clip": "Sit", "eyes": [0, 2, 60]}, "lakshmana": {"eyes": "rama"}, "angada": {"eyes": "rama"}}, [(1.8, "rama", {"clip": "Sit_Up"})], fov=46, sky=["morning", "clouds"], heads=[])
s.shot(4.2, raw([1.4, 1.9, -1.3], [0.05, 0.1, 0.9], to=[1.2, 1.8, -1.0]), None, {"rama": {"at": (-0.1, 2.0), "clip": "Idle", "blend": 0}, "lakshmana": {"at": (2.6, -0.6)}}, fov=40, heads=[])
s.shot(10.0, on("rama", -26, 1.8), [(0.2, "rama", "I have asked him for three days and three nights, and he does not answer."), (4.8, "rama", "He believes that somebody who is patient must be weak."), (8.2, "rama", "Lakshmana, my bow.")], {"rama": {"clip": "Idle", "eyes": [0, 1.5, 60]}}, [(8.2, "rama", {"eyes": "lakshmana"})], heads=["rama"])
s.shot(5.4, raw([-2.4, 1.6, 3.6], [0.6, 1.4, 1.9], to=[-2.2, 1.6, 3.4]), None, {"lakshmana": {"at": (1.15, 1.75), "face": "rama", "clip": "Give_Out", "eyes": "rama"}, "rama": {"face": "lakshmana", "eyes": "lakshmana", "clip": "Idle"}}, [(1.8, "lakshmana", {"clip": "Give_Back"}), (1.7, "rama", {"armed": True}), (3.6, "rama", {"face": SEA, "eyes": [0, 1.5, 60]})], fx=[[4.0, "sound:wind", -4.0, 0.6]], fov=42, heads=[])
s.shot(4.0, raw([-1.6, 1.6, -3.8], [-1.2, 1.3, 9.0]), ("angada", "Wait! There are children down there on the sand!"), {"angada": {"at": (-1.7, 1.2), "face": (-3, 17), "clip": "Point", "eyes": "rama"}, "lakshmana": {"at": (2.4, 0.6), "clip": "Idle"}}, fov=44, heads=[])
s.shot(8.4, over("angada", "rama", 1, apart=26), [(0.4, "rama", "Then bring them up. I will not shoot while anybody is in danger."), (5.0, "rama", "Take as long as you need.")], {"rama": {"face": "angada", "clip": "Talk_1", "eyes": "angada"}, "angada": {"face": "rama", "clip": "Idle"}}, [(5.0, "rama", {"clip": "Talk_3"})])
s.save()

# ---------------------------------------------------------------- the Ocean
O = 14.0
HOST = [(-6.5, -4.0), (-5.0, -5.2), (-3.4, -5.0), (3.6, -5.2), (5.2, -4.6), (6.8, -4.0), (0.6, -6.0), (-1.4, -6.4)]
s = Stage("ch8_the_ocean", "Chapter 8, 'The bow', second part: the same rise; the Ocean stands in the water at [0, 14].", {
    "rama": (None, 0, 0, SEA, {"bow": True}), "lakshmana": (None, 2.3, -1.8, SEA), "angada": (None, -2.4, -1.0, SEA), "laghu_lame": (None, -3.5, -1.7, SEA), "nala": (None, 3.6, -2.4, SEA), "nila": (None, 4.7, -2.3, SEA),
    "ocean": ("prince", 0, O, (0, 0), {"hidden": True, "size": 3.4}), "arrow": "arrow", **{"h%d" % i: ("runner", x, z, SEA, {"tint": ("b89060", "c8a878", "a87850", "d0b890")[i % 4]}) for i, (x, z) in enumerate(HOST)}})
s.d["cast"]["ocean"]["at"] = [0, -9.0, O]
FACE = [0, 6.0, O]
s.shot(4.6, raw([-4.6, 1.7, 2.4], [-2.4, 1.6, -1.0], to=[-4.4, 1.7, 2.0]), None, {"angada": {"face": "rama", "eyes": "rama", "clip": "Point_Up"}}, fov=40, sky=["morning", "clouds"], heads=["angada"])
s.shot(6.0, raw([2.4, 1.0, 3.2], [0, 1.5, 0], to=[1.9, 1.1, 2.7]), None, {"rama": {"pose": ["Bow_Draw", 0.3, 1.0], "eyes": [0, 1.5, 60]}, "arrow": {"show": True, "draw": "rama", "glow": [0.05, 1.0]}, "angada": {"face": SEA, "clip": "Idle"}}, sky=["dusk", "clouds"], fx=[[0.6, "sound:wind", 0.0, 0.5]], heads=["rama"], fov=40)
s.shot(5.4, raw([1.4, 1.9, -5.4], [0, 1.9, 12.0], to=[1.3, 2.0, -5.0]), None, {"rama": {"pose": ["Bow_Draw", 1.0, 1.03]}}, fx=[[0.6, "quake", [0, 0, 10], 0.4], [1.0, "water", [-7, -1.5, 16], 3.0], [1.8, "water", [6, -1.5, 18], 3.0], [2.6, "quake", [0, 0, 12], 0.5], [3.0, "sound:roar", -8.0, 0.4], [3.4, "water", [0, -1.5, 15], 4.0]], fov=56, heads=[])
s.shot(6.6, raw([-3.8, 1.2, -5.2], [0, 2.6, 9.0], to=[-3.4, 1.2, -4.6], till=[0, 4.0, 12.0]), None, {"ocean": {"show": True, "go": [0, -1.6, O], "over": 5.0, "clip": "Idle", "eyes": "rama"}}, fx=[[0.1, "water", [0, -1, O], 5.0], [0.8, "water", [2.0, -1, O - 1], 4.0], [1.4, "water", [-2.0, -1, O - 1], 4.0], [2.4, "water", [0, 0, O - 1.5], 5.0], [3.6, "water", [1.4, 0, O - 1], 4.0], [0.2, "sound:roar", -6.0, 0.35], [4.6, "sound:conch", -8.0, 0.7]], fov=58, heads=[])
s.shot(9.6, raw([-3.0, 2.6, 4.4], [0, 4.2, O], to=[-2.6, 2.6, 5.0]), [(0.3, "ocean", "Forgive me, Rama. I am deep, and nobody can wade through me."), (5.0, "ocean", "That is how I was made, and I cannot change it for anybody, not even for you.")], {"ocean": {"clip": "Idle", "bend": 0.12, "eyes": "rama", "hands": {"R": ["ocean", -0.03, 1.32, 0.27], "L": ["ocean", 0.03, 1.32, 0.27]}}}, fov=36, heads=[])
s.shot(4.4, on("rama", 22, 1.9), ("rama", "Then tell me what you can do."), {"rama": {"pose": ["Bow_Draw", 0.45, 0.45], "eyes": FACE}}, heads=["rama"])
s.shot(8.0, raw([3.0, 2.4, 4.8], [0, 4.4, O], to=[2.6, 2.4, 5.4]), [(0.3, "ocean", "I can carry. There is a builder among your people, Nala."), (4.6, "ocean", "His father built the cities of the gods.")], {"ocean": {"clip": "Idle", "bend": 0.0, "eyes": "nala", "hands": {}}}, fov=36, heads=[])
s.shot(5.8, raw([1.2, 1.3, -6.0], [1.4, 3.4, 10.0], to=[1.1, 1.3, -5.6]), ("ocean", "Let him build a road, and I will not let one stone of it sink."), {"ocean": {"eyes": "rama"}, "rama": {"eyes": FACE}}, fov=52, heads=[])
s.shot(4.6, raw([3.0, 1.6, 0.4], [3.8, 1.5, -2.4], to=[3.05, 1.6, 0.1]), None, {"lakshmana": {"at": (1.4, -3.4), "face": "nala", "eyes": "nala"}, "nila": {"face": "nala", "eyes": "nala"}, "nala": {"clip": "Bow_Head", "eyes": None}}, fov=36, heads=["nala"])
s.shot(8.0, on("rama", -22, 1.8), [(0.2, "rama", "This arrow is on the string, and it cannot go back."), (4.2, "rama", "Where may it fall without hurting anyone who is good?")], {"rama": {"pose": ["Bow_Draw", 0.45, 0.45], "eyes": FACE}, "lakshmana": {"at": (2.3, -1.8), "face": SEA}}, heads=["rama"])
s.shot(4.0, raw([-3.4, 2.0, 2.4], [0.2, 4.2, O]), None, {"ocean": {"clip": "Point", "face": [6, 0, -40]}}, fov=44, heads=[])
s.shot(5.4, raw([-3.2, 1.3, 2.6], [0.6, 2.0, -2.5], to=[-3.4, 1.4, 2.9]), None, {"rama": {"at": (0, 0), "face": (0, -60), "pose": ["Bow_Draw", 0.6, 1.0], "blend": 0, "eyes": [0, 14, -60]}, "ocean": {"show": False}, **{"h%d" % i: {"at": (x * 1.25 + (3.5 if x > 0 else -3.5), z)} for i, (x, z) in enumerate(HOST)}}, [(2.6, "arrow", {"draw": -1, "from": [0, 1.8, -1.2], "go": [0, 34, -90], "over": 1.4, "face": [0, 60, -160]}), (2.7, "rama", {"pose": []})], fx=[[2.6, "sound:bolt", -4.0, 0.8], [4.2, "flash", [0, 26, -90]]], fov=52, heads=[])
s.shot(4.8, over("nala", "nila", 1), ("nila", "You can build bridges? Why didn't you say so?"), {"arrow": {"show": False}, "nila": {"at": (4.7, -2.3), "face": "nala", "clip": "Talk_Ask", "eyes": "nala"}, "nala": {"face": "nila", "clip": "Idle", "eyes": "nila"}, "lakshmana": {"at": (1.2, -3.6)}, "rama": {"face": SEA, "clip": "Idle", "at": (-0.4, 0.6)}}, sky=["morning", "clear"])
s.shot(4.0, over("nila", "nala", -1), ("nala", "Nobody asked."), {"nala": {"clip": "Talk_1"}, "nila": {"clip": "Idle"}})
s.shot(6.0, raw([0.6, 2.2, -7.6], [0, 1.6, 14.0], to=[0.6, 3.4, -9.6]), None, {"nala": {"at": (3.6, -2.4), "face": SEA, "clip": "Idle"}, "nila": {"face": SEA, "clip": "Idle"}, "lakshmana": {"at": (1.7, -0.6), "face": SEA}, "ocean": {"show": False}}, fx=[[1.0, "petals"], [1.2, "sound:conch", -6.0, 1.0]], fov=52, heads=[])
s.save()
