"""The scenes of "Rama and Ravana", third part: after the arrow. Words: script/new/chapter-10.md, unchanged. Level: tools/levels/rework/last_3.py.
Places in metres. Vibhishana has no clips for kneeling: the word "kneel" does it for him."""
from stage import *

NAMES.update({"grey": "Shuka", "laghu_lame": "Laghu", "girl": "Girl"})
TALL.update({"vibhishana": 1.74, "grey": 1.62, "girl": 1.0, "trijata": 1.6, "matali": 1.87})
HOST = ["runner", "chapala", "runner", "runner"]
TINT = ["c0a070", "a0b090", "b8a0c8", "f0d890", "d8c0a0"]
one = lambda i, x, z, face, **k: (HOST[i % 4], x, z, face, {"tint": TINT[i % 5], **k})

# ------------------------------------------------------------------ He is my brother too: he lies along z, his head at z = -1.2
LORD = (0.0, -0.7)
s = Stage("ch10_my_brother_too", "Chapter 10, 'He is my brother too'. The field at evening, flat for 8 m. Ravana lies in the middle.", {
    "ravana": ("ravana", 0, 1.3, (0, 9), {"fallen": 1, "bed": 0.03}), "vibhishana": (None, -1.45, -0.5, LORD, {"kneel": 1}),
    "rama": (None, 3.6, -5.4, LORD, {"bow": True}), "lakshmana": (None, 4.9, -6.0, LORD, {"bow": True, "armed": False}), "angada": (None, -3.3, -4.4, LORD, {"holds": "mace", "armed": False}),
    **{"h%d" % i: one(i, -7.5 + 1.9 * i, -8.0 - 0.6 * (i % 2), LORD) for i in range(8)}})
s.h["ravana"] = 0.4
s.shot(6.0, raw([4.6, 1.9, 4.8], [-0.4, 0.6, -0.8], to=[4.2, 1.8, 4.4]), None, {"vibhishana": {"kneel": 1, "eyes": [0, 0.3, -0.9]}}, fov=42, heads=[], sky=["evening", "clear", 0.0])
s.shot(5.4, raw([0.75, 1.05, 1.0], [-1.4, 1.12, -0.5], to=[0.65, 1.05, 0.9]), ("vibhishana", "I told you. I told you, and you wouldn't listen."), fov=32, heads=["vibhishana"])
s.shot(6.4, raw([-0.9, 1.6, 1.5], [1.8, 1.55, -2.6], to=[-0.8, 1.6, 1.4]), None, {}, [(0.9, "rama", {"armed": False}), (1.8, "rama", {"go": [1.6, 0, -1.5], "over": 3.9, "steps": True, "clip": "Walk", "then": "Idle", "soft": [0.4, 0.6], "eyes": [0, 0.4, -0.7]})], fov=42, heads=["rama"])
s.p["rama"] = (1.6, -1.5)
s.shot(4.0, raw([-0.4, 1.75, 0.5], [1.55, 1.88, -1.5], to=[-0.35, 1.75, 0.42]), ("rama", "Give him the fire of a king."), {"rama": {"at": (1.6, -1.5), "clip": "Idle", "face": "vibhishana", "eyes": "vibhishana"}}, fov=32, heads=["rama"])
s.shot(5.0, raw([0.75, 1.1, 0.9], [-1.4, 1.14, -0.5], to=[0.68, 1.1, 0.8]), ("vibhishana", "I can't honour him. Not after what he did."), {"vibhishana": {"eyes": "rama"}}, fov=30, heads=["vibhishana"])
s.shot(8.0, raw([-0.4, 1.75, 0.5], [1.55, 1.88, -1.5], to=[-0.25, 1.77, 0.25]), ("rama", "Hatred ends with death, Vibhishana. He is as much my brother now as he is yours."), {"rama": {"eyes": "vibhishana"}}, fov=30, heads=["rama"])
s.shot(6.6, raw([1.5, 1.35, 1.9], [-1.6, 1.25, -0.8], to=[1.4, 1.35, 1.75]), None, {"rama": {"at": (-1.75, -1.15), "face": LORD, "eyes": "vibhishana", "bend": 0.22, "hands": {"R": ["vibhishana", 0.14, 1.02, -0.02]}}, "vibhishana": {"eyes": [0, 0.1, 0.4], "bend": 0.25}}, fov=36, heads=["rama"])
s.shot(6.4, raw([-1.0, 1.6, -4.6], [-2.6, 1.75, -2.4], to=[-1.1, 1.62, -4.4]), [(1.4, "angada", "He and my father swore to be brothers. I'd like to help carry the wood.")], {"angada": {"at": (-2.7, -2.6), "face": "vibhishana", "eyes": "vibhishana"}, "rama": {"bend": 0.0, "hands": {}, "at": (-0.2, -2.2), "eyes": "angada", "face": "angada"}, "vibhishana": {"bend": 0.0, "eyes": "angada"}}, fov=36, heads=["angada"])
s.shot(5.0, raw([3.6, 1.7, 2.4], [-1.6, 1.1, -1.2], to=[3.9, 1.8, 2.8]), None, {"vibhishana": {"kneel": 0, "eyes": "angada"}}, fov=42, heads=[])
s.save()

# ------------------------------------------------------------------ the king's fire
s = Stage("ch10_kings_fire", "Chapter 10, the end of 'He is my brother too': the pyre at [0, 3.4] burns; the women of Lanka by the road.", {
    "vibhishana": (None, -0.7, 0.4, (0, 9)), "angada": (None, 0.6, 0.2, (0, 9), {"holds": "mace", "armed": False}), "rama": (None, 2.4, -0.6, (0, 9), {"bow": True, "armed": False}),
    "blaze": ("thing:great_pyre", 0, 3.4), "w1": ("lady", -4.6, 1.2, (0, 3.4), {"who": "woman2"}), "w2": ("lady", -5.4, 2.4, (0, 3.4), {"who": "woman3"}), "w3": ("lady", -5.0, 0.0, (0, 3.4), {"who": "woman1"}),
    "girl": ("chapala", -4.2, 0.3, (0, 3.4), {"who": "maid2", "size": 0.68}), "horse": "thing:toy_horse"})
s.shot(6.0, raw([-3.4, 1.7, -2.6], [0.5, 1.5, 2.6], to=[-3.2, 1.7, -2.3]), None, fov=46, heads=[], sky=["dusk", "clear", 0.0])
s.shot(5.6, raw([-2.2, 1.15, 2.8], [-4.6, 1.15, 0.8], to=[-2.4, 1.15, 2.6]), None, {"horse": {"show": True, "in_hands": ["girl", "both"]}, "girl": {"eyes": "angada"}}, fov=38, heads=[])
s.shot(5.0, raw([0.2, 1.75, 2.5], [0.1, 1.7, 0.2], to=[0.1, 1.75, 2.35]), None, {"angada": {"eyes": "girl"}}, [(3.0, "angada", {"eyes": [0, 1.6, 3.4], "gaze": 1.0})], fov=38, heads=["angada", "vibhishana"])
s.save()

# ------------------------------------------------------------------ The same button
WALL = (0, 9)
s = Stage("ch10_same_button", "Chapter 10, 'The same button'. A burnt garden, evening; a wall at z = 3.1, flat for 5 m. E lets the mace sink; the other button does nothing at all.", {
    "angada": (None, 0, 0, (0, 9), {"holds": "mace"}), "grey": ("runner", 0.1, 5.4, (0, -9), {"who": "r_shuka", "holds": "khadga", "hidden": True}), "shuka": ("runner", 0.0, 1.95, (0, -9), {"who": "hermit", "hidden": True})})
s.shot(2.6, raw([-1.6, 1.7, -2.2], [0.1, 1.5, 2.2], to=[-1.5, 1.7, -2.0]), None, {}, [(0.5, "grey", {"show": True, "from": [1.9, 0, 2.9], "go": [0.35, 0, 1.35], "over": 1.2, "clip": "Jog_Fwd", "then": "Sword_Idle"}), (1.6, "grey", {"act": "Sword_Regular_A"})], fov=50, heads=[], sky=["evening", "clouds", 0.0],
       fx=[[0.35, "smoke", [1.9, 0.9, 2.9], 2.2], [0.5, "smoke", [1.6, 0.6, 2.6], 1.8]])
s.shot(1.8, raw([2.6, 1.5, 0.3], [0.1, 1.3, 0.8], to=[2.5, 1.5, 0.4]), None, {"angada": {"act": "Sword_Regular_B"}}, [(0.45, "grey", {"act": "Hit_Chest", "armed": False})], fov=44, heads=[], fx=[[0.42, "sparks", [0.2, 1.3, 1.0], 1.0], [0.44, "sound:hit1", 0.0, 1.1]])
RAISED = {"angada": {"pose": ["Boss_Hew", 0.0, 0.45], "eyes": "grey"}}
s.shot(9.0, raw([2.4, 0.9, 3.2], [0.0, 1.5, 0.6], to=[2.3, 0.9, 3.05]), None, {"grey": {"at": (0.0, 1.95), "clip": "Idle", "face": (0, -9), "kneel": 1, "eyes": "angada", "armed": False}, "angada": {"at": (0, 0), "clip": "Mace_Up"}}, fov=44, heads=[],
       asks=["s_interact", "Let the mace sink", "s_attack", "Strike"], stays={"angada": {"clip": "Mace_Up", "eyes": "grey"}})
s.shot(5.0, raw([2.5, 0.8, 2.5], [0.05, 1.1, 0.3], to=[2.4, 0.75, 2.4]), None, {"angada": {"clip": "Idle"}}, fov=42, heads=[], fx=[[2.2, "dust", [0.35, 0.05, 0.35], 0.4]])
s.shot(5.4, raw([0.75, 1.35, -0.1], [0.0, 1.10, 1.95], to=[0.7, 1.32, 0.05]), ("grey", "Your grove burned because of me. Why don't you do it?"), fov=34, heads=["grey"])
s.shot(5.4, raw([-0.7, 1.5, 1.7], [0.0, 1.85, 0.0], to=[-0.66, 1.5, 1.6]), ("angada", "I hit somebody once and didn't look who it was."), {"angada": {"eyes": "grey"}}, fov=34, heads=["angada"])
s.shot(8.0, raw([0.75, 1.35, -0.1], [0.0, 1.10, 1.95], to=[0.66, 1.3, 0.15]), ("grey", "I told him the truth in the end. Ravana. That he'd lose, and that he deserved it. He threw a cup at me."), fov=32, heads=["grey"])
s.shot(2.8, raw([-0.7, 1.5, 1.7], [0.0, 1.85, 0.0]), ("angada", "Then you were brave."), fov=34, heads=["angada"])
s.shot(3.0, raw([0.7, 1.3, 0.05], [0.0, 1.10, 1.95]), ("grey", "I was terrified."), fov=32, heads=["grey"])
s.shot(8.0, raw([1.25, 1.3, 0.4], [0.0, 0.95, 1.95], to=[1.05, 1.25, 0.55]), None, {"grey": {"eyes": [0, 0.7, 1.4]}}, [(2.6, "grey", {"show": False}), (2.6, "shuka", {"show": True, "kneel": 1, "eyes": [0, 0.7, 1.4]})], fov=38, heads=[],
       fx=[[1.2, "ash", [0, 1.0, 1.9], 0.8], [2.0, "ash", [0, 1.1, 1.9], 1.4], [2.55, "ash", [0, 1.0, 1.9], 2.2], [2.6, "ash", [0, 0.6, 1.9], 1.8]])
s.shot(3.0, raw([-0.7, 1.5, 1.7], [0.0, 1.85, 0.0]), ("angada", "Where will you go?"), {"angada": {"eyes": "shuka"}}, fov=34, heads=["angada"])
s.shot(7.4, raw([0.75, 1.3, 0.0], [0.0, 1.08, 1.95], to=[0.7, 1.3, 0.1]), ("shuka", "There was a hut in a forest, and a fire that I never let go out. I think I'll light it again."), {"shuka": {"eyes": "angada"}}, fov=32, heads=["shuka"])
s.shot(5.6, raw([3.2, 1.5, -0.9], [0.0, 1.2, 1.0], to=[3.5, 1.6, -1.2]), None, {"shuka": {"kneel": 0}, "angada": {"at": (0, 0.7), "hands": {"R": ["shuka", 0.05, 0.95, 0.42]}}}, fov=40, heads=[])
s.save()

# ------------------------------------------------------------------ Sita hears it, in the grove
SITA = (1.5, -2.2)
s = Stage("ch10_sita_hears", "Chapter 10, 'Sita hears it'. set ashoka_grove:morning.", {
    "sita": (None, SITA[0], SITA[1], (1.0, -20)), "hanuman": (None, 0.2, -12.0, SITA), "trijata": ("lady", 3.6, -2.6, (1.0, -20), {"clip": "Sit_Hear"}),
    "g1": ("lady", 4.6, -5.6, SITA, {}), "g2": ("lady", 5.4, -4.6, SITA), "g3": ("lady", 5.8, -5.9, SITA)}, set="ashoka_grove:day")
s.shot(6.0, raw([2.9, 1.9, 0.3], [0.7, 1.35, -7.0], to=[2.7, 1.85, 0.1]), None, {"hanuman": {"walk": (0.7, -4.6), "over": 5.4, "soft": [0, 0.6]}, "sita": {"eyes": "hanuman"}}, fov=44, heads=[])
s.shot(6.4, raw([2.2, 1.75, -2.6], [0.7, 1.85, -4.6], to=[2.1, 1.75, -2.75]), ("hanuman", "Rama is well. Lakshmana is well. Ravana is dead. You are free."), {"hanuman": {"at": (0.7, -4.6), "clip": "Namaste", "face": "sita", "eyes": "sita"}}, fov=32, heads=["hanuman"])
s.shot(6.2, raw([0.6, 1.55, -4.2], [1.5, 1.5, -2.2], to=[0.68, 1.5, -4.0]), None, {"sita": {"face": "hanuman"}}, [(2.6, "sita", {"clip": "Sit_Down"})], fov=36, heads=[])
s.shot(3.6, raw([2.0, 1.2, -2.7], [0.7, 1.75, -4.6]), ("hanuman", "Will you not say anything?"), {"hanuman": {"clip": "Idle"}, "sita": {"clip": "Sit"}}, fov=34, heads=["hanuman"])
s.shot(7.4, raw([0.75, 1.1, -3.9], [1.5, 0.88, -2.2], to=[0.82, 1.08, -3.75]), ("sita", "I am looking for something that I could give you for that. There is nothing so large."), {"sita": {"clip": "Sit_Talk", "eyes": "hanuman"}}, fov=32, heads=["sita"])
s.shot(7.2, raw([1.7, 1.7, -2.9], [0.7, 1.85, -4.6], to=[1.62, 1.7, -3.0]), [(1.8, "hanuman", "I sat in that tree, and I heard what they said to you. Let me punish them for it.")], {"sita": {"clip": "Sit"}, "hanuman": {"eyes": "g1"}}, fov=36, heads=["hanuman"])
s.shot(4.6, raw([1.6, 1.6, -6.4], [4.9, 1.3, -5.2], to=[1.8, 1.6, -6.3]), None, {"g1": {"at": (4.9, -5.6), "clip": "Bow_Head", "eyes": None}, "sita": {"at": (2.0, -3.4), "walk": (3.6, -5.1), "speed": 0.95, "face": "hanuman"}}, fov=44, heads=[])
s.shot(7.0, raw([1.9, 1.5, -5.2], [3.6, 1.55, -5.1], to=[2.05, 1.5, -5.2]), ("sita", "No. They were servants. They had to do what he ordered. Leave them in peace, Hanuman."), {"sita": {"at": (3.6, -5.1), "clip": "Idle", "face": "hanuman", "eyes": "hanuman"}}, fov=36, heads=["sita"])
s.shot(4.0, raw([2.3, 1.1, -4.4], [3.6, 0.85, -2.6]), None, {"trijata": {"clip": "Sit_Hear", "eyes": "sita"}}, fov=34, heads=[])
s.shot(3.6, raw([2.6, 1.75, -5.5], [0.7, 1.85, -4.6]), ("hanuman", "Then what shall I tell him?"), {"hanuman": {"eyes": "sita", "face": "sita"}}, fov=32, heads=["hanuman"])
s.shot(6.0, raw([2.0, 1.55, -5.4], [3.6, 1.6, -5.1], to=[2.2, 1.55, -5.35]), ("sita", "That I would like to see my husband."), fov=30, heads=["sita"])
s.save()

# ------------------------------------------------------------------ On foot: a lane of people along z; Rama at its end towards -z, behind him the sea
def lane(kneel=False):
    out = {}
    for i in range(14):
        x = (2.15 if i % 2 else -2.15) + (0.35 if i % 4 > 1 else 0.0) * (1 if i % 2 else -1)
        z = 7.4 - 1.75 * (i // 2)
        out["p%d" % i] = one(i, x, z, (0, z))
    return out


R0, S0 = (0.0, -7.6), (0.0, 10.2)
s = Stage("ch10_on_foot", "Chapter 10, 'On foot'. A long field, flat for 12 m; the lane runs along z.", {
    "rama": (None, R0[0], R0[1], (0, 9)), "lakshmana": (None, -1.5, -8.1, (0, 9)), "vibhishana": (None, 1.35, 9.4, (0, -9)), "sita": (None, S0[0], S0[1], (0, -9), {"hidden": True}), "litter": ("thing:litter", 0, 11.6),
    "angada": (None, -2.05, -2.6, (0, -2.4), {"holds": "mace", "armed": False}), "chapala": (None, -2.4, -4.6, (0, -4.4)), "hanuman": (None, 2.1, -6.6, (0, 9)), "m1": ("runner", -1.1, 8.2, (-3, 7.4), {"who": "r_courtier"}), "m2": ("runner", 1.1, 7.4, (3, 6.4), {"who": "r_courtier"}), **lane()})
s.shot(5.4, raw([0.0, 2.7, 0.6], [0.0, 1.4, 10.4], to=[0.0, 2.6, 1.2]), None, {"m1": {"hands": {"R": ["m1", 0.1, 1.25, 0.55], "L": ["m1", -0.1, 1.2, 0.55]}}, "m2": {"hands": {"R": ["m2", 0.1, 1.25, 0.55], "L": ["m2", -0.1, 1.2, 0.55]}}}, [(1.0, "p0", {"from": [-2.15, 0, 7.4], "go": [-2.7, 0, 7.2], "over": 0.7}), (1.5, "p3", {"go": [3.0, 0, 5.6], "over": 0.7})], fov=46, heads=[], sky=["day", "clear", 0.0])
s.shot(7.4, on("rama", 22, 2.3), ("rama", "Stop. Nobody is to be pushed away. They are my own people. They have come a long way for her."), {"rama": {"eyes": "m1"}}, fov=34)
s.shot(4.2, raw([0.4, 1.7, 4.2], [0.0, 1.5, 8.6], to=[0.35, 1.7, 4.4]), None, {"m1": {"hands": {}, "face": "rama", "clip": "Bow_Head"}, "m2": {"hands": {}, "face": "rama", "clip": "Bow_Head"}}, fov=44, heads=[])
s.shot(5.4, on("rama", 18, 2.0), ("rama", "She need not hide from anybody. Let her walk, if she would like to."), {"rama": {"eyes": "litter"}}, fov=32)
s.shot(6.6, raw([-1.4, 1.5, 6.6], [0.0, 1.35, 10.6], to=[-1.3, 1.5, 6.9]), None, {"m1": {"show": False}, "m2": {"show": False}}, [(1.6, "sita", {"show": True, "go": [0.0, 0, 8.7], "over": 2.4, "steps": True, "clip": "Walk", "then": "Idle", "soft": [0.5, 0.6]})], fov=40, heads=[], fx=[[1.5, "petals", [0, 1.4, 10.0], 0.4]])
row = {"p%d" % i: {"clip": "Namaste"} for i in range(14)}
s.shot(9.0, raw([0.9, 1.6, 1.2], [0.0, 1.45, 7.4], to=[0.8, 1.6, -2.2], till=[0.0, 1.45, 3.2]), None, {"sita": {"at": (0.0, 8.2), "walk": (0.0, 1.0), "over": 9.0, "soft": [0, 0], "eyes": "rama"}}, [(0.8 + 1.0 * (i // 2), "p%d" % i, {"clip": "Namaste"}) for i in range(14)], fov=40, heads=[])
s.shot(5.0, raw([0.7, 1.7, -4.3], [-2.0, 1.8, -2.6], to=[0.6, 1.7, -4.2]), None, {**row, "sita": {"at": (0.0, 1.0), "walk": (-0.75, -2.0), "over": 3.8, "soft": [0, 0.6], "face": (0, -9)}, "angada": {"eyes": [0, 0.2, 2]}, "chapala": {"clip": "Namaste"}}, fov=40, heads=["angada"])
s.shot(4.8, raw([-1.9, 1.72, -3.5], [-0.75, 1.62, -2.0], to=[-1.85, 1.72, -3.4]), ("sita", "You bowed to me. From the tower."), {"sita": {"at": (-0.75, -2.0), "face": "angada", "eyes": "angada", "clip": "Idle"}}, fov=36, heads=["sita"])
s.shot(4.0, raw([-0.9, 1.65, -0.8], [-2.05, 1.86, -2.6], to=[-0.95, 1.65, -0.9]), None, {"angada": {"face": "sita", "eyes": "sita"}}, [(1.4, "angada", {"clip": "Bow_Head"})], fov=34, heads=["angada"])
s.shot(9.0, raw([-1.0, 1.6, -1.2], [0.15, 1.5, -6.9], to=[-0.95, 1.55, -2.2]), None, {"angada": {"clip": "Idle", "face": "rama"}, "sita": {"at": (-0.3, -2.8), "walk": (0.35, -6.4), "over": 5.0, "soft": [0.3, 0.7], "face": (0, -9), "eyes": "rama"}, "rama": {"eyes": "sita"}}, fov=34, heads=[])
s.save()

# ------------------------------------------------------------------ The fire
P = (0.0, -2.0)  # the pyre
s = Stage("ch10_the_fire", "Chapter 10, 'The fire'. The same place; the pyre at [0, -2].", {
    "rama": (None, 0.0, -7.6, (0, 9)), "sita": (None, 0.0, -6.5, (0, -9)), "lakshmana": (None, -1.7, -7.7, (0, 9)), "hanuman": (None, 2.4, -6.4, (0, 9)), "angada": (None, -2.6, -3.6, P, {"holds": "mace", "armed": False}), "chapala": (None, -3.2, -2.2, P),
    "wood": ("thing:small_pyre", P[0], P[1], {"hidden": True}), "fire_": ("thing:ring_fire", P[0], P[1], {"hidden": True}), "low": ("thing:low_fire", P[0], P[1], {"hidden": True}), "agni": ("prince", -0.75, -2.0, (0, -9), {"who": "indra", "hidden": True, "size": 1.22, "of_light": True}),
    **{"p%d" % i: one(i, (3.2 + 0.5 * (i % 3)) * (1 if i % 2 else -1), 4.6 - 1.4 * (i // 2), P) for i in range(12)}})
s.shot(6.0, raw([2.2, 1.9, 5.6], [-2.6, 1.5, 1.6], to=[3.2, 1.7, 5.2], till=[-1.4, 1.5, -4.0]), [(0.8, "somebody", "Almost a year."), (3.4, "somebody", "In his house.")], fov=44, heads=[], sky=["day", "clouds", 0.0])
s.shot(4.0, raw([-1.1, 1.72, -7.9], [0.0, 1.62, -6.5], to=[-1.05, 1.7, -7.8]), ("sita", "You have never believed that."), {"sita": {"eyes": "rama"}}, fov=36, heads=["sita"])
s.shot(3.2, raw([0.9, 1.75, -5.9], [0.0, 1.9, -7.6]), ("rama", "Never."), {"rama": {"eyes": "sita"}}, fov=32, heads=["rama"])
s.shot(9.0, raw([-1.1, 1.72, -7.9], [0.0, 1.62, -6.5], to=[-0.95, 1.68, -7.7]), ("sita", "But they will say it, in Ayodhya and everywhere, for as long as we live. I have not waited for a year to be whispered about."), fov=32, heads=["sita"])
s.shot(8.6, raw([0.8, 1.6, -4.0], [0.0, 1.55, -6.5], to=[0.7, 1.6, -4.2]), [(1.8, "sita", "Agni lives in every house, and he sees everything. Ask him. Lakshmana, make me a fire.")], {"sita": {"face": (0, 9), "turns": 1.8, "eyes": None}}, [(6.4, "sita", {"eyes": "lakshmana", "gaze": 1.2})], fov=36, heads=["sita"])
s.shot(5.6, raw([-0.7, 1.8, -4.6], [-0.75, 1.85, -7.7], to=[-0.7, 1.8, -4.8]), [(2.6, "rama", "It is her decision.")], {"sita": {"show": False}, "lakshmana": {"eyes": "rama"}, "rama": {"eyes": [0, 1.4, -4]}}, fov=40, heads=["rama", "lakshmana"])
s.shot(9.4, raw([1.0, 1.75, 1.7], [-0.4, 1.35, -3.6], to=[0.8, 1.7, 1.4]), [(5.4, "sita", "My heart has never left Rama. You know that. So protect me.")], {"rama": {"show": True}, "wood": {"show": True}, "fire_": {"show": True}, "sita": {"show": True, "at": (-2.0, -2.6), "walk": (0.0, -4.1), "over": 3.6, "soft": [0, 0.6], "face": P}},
       [(4.0, "sita", {"clip": "Namaste", "face": P, "eyes": [0, 1.2, -2]})], fov=40, heads=["sita"], sky=["evening", "clouds", 0.0])
s.shot(5.0, raw([2.9, 1.5, -5.4], [0.0, 1.2, -2.8], to=[2.75, 1.5, -5.25]), None, {"sita": {"at": (0.0, -4.1), "walk": (0.0, -2.2), "over": 3.2, "soft": [0.5, 0.5], "face": (0, 9)}, "lakshmana": {"show": False}}, [(3.0, "hanuman", {"clip": "Bow_Head"})], fov=38, heads=[])
s.shot(6.0, raw([0.0, 1.5, -6.4], [0.0, 1.1, -2.0], to=[0.0, 1.45, -5.6]), None, {"sita": {"at": (0.0, -2.2), "clip": "Idle", "face": (0, 9)}}, [(1.2, "fire_", {"show": False}), (1.2, "low", {"show": True})], fov=36, heads=[], fx=[[1.2, "gold", [0, 0.6, -2.0], 1.2]])
s.shot(6.4, raw([0.8, 1.6, -8.4], [-0.35, 1.5, -3.2], to=[0.8, 1.6, -8.1]), None, {"agni": {"show": True, "face": (-0.75, -9)}, "sita": {"face": (0, -9)}}, [(1.6, "agni", {"go": [-0.75, 0, -4.4], "over": 3.8, "steps": True, "clip": "Walk", "then": "Idle"}), (1.6, "sita", {"go": [0.05, 0, -4.5], "over": 3.8, "steps": True, "clip": "Walk", "then": "Idle"})], fov=40, heads=[], fx=[[0.1, "shaft", [-0.75, 0, -2.0], 0.8, None]])
s.shot(6.6, raw([1.3, 1.75, -7.9], [-0.35, 1.75, -4.4], to=[1.25, 1.75, -7.7]), ("agni", "Here is your Sita, Rama. There is no wrong in her, and there never was."), {"agni": {"at": (-0.75, -4.4), "clip": "Idle", "eyes": "rama"}, "sita": {"at": (0.05, -4.5), "clip": "Idle", "eyes": "rama"}}, fov=38, heads=["agni", "sita"])
s.shot(7.2, raw([-1.5, 1.72, -3.9], [0.05, 1.8, -5.7], to=[-1.42, 1.72, -4.0]), [(2.4, "rama", "I never doubted you, not for one breath. Now nobody else can.")], {"agni": {"show": False}, "rama": {"at": (0.05, -7.4), "walk": (0.05, -5.55), "over": 2.2, "soft": [0, 0.6], "face": "sita", "eyes": "sita"}}, fov=36, heads=["rama"], fx=[[0.02, "gold", [-0.75, 1.2, -4.4], 1.2]])
s.shot(6.0, raw([1.9, 1.75, -6.4], [0.05, 1.7, -5.0], to=[1.8, 1.75, -6.3]), [(1.6, "sita", "Then let us go home.")], {"rama": {"at": (0.05, -5.55), "clip": "Idle", "hands": {"R": ["sita", -0.12, 1.0, 0.25]}}, "sita": {"face": "rama"}}, fov=36, heads=["rama", "sita"])
s.save()

# ------------------------------------------------------------------ Who he is
s = Stage("ch10_who_he_is", "Chapter 10, 'Who he is'. The same place, evening; the sky is full of light.", {
    "rama": (None, -0.35, 0, (0, 9)), "sita": (None, 0.4, 0, (0, 9)), "lakshmana": (None, -1.7, -0.8, (0, 9)), "hanuman": (None, 2.1, 1.6, (0, 0), {"clip": "Kneel"}), "jambavan": (None, -3.3, 4.0, (0, 0), {"clip": "Kneel"}), "angada": (None, -2.15, 4.3, (0, 0), {"holds": "mace", "armed": False}),
    **{"p%d" % i: one(i, -4.4 + 1.75 * (i % 6), 6.2 + 1.5 * (i // 6), (0, 0)) for i in range(12)}})
s.shot(6.8, raw([1.6, 0.9, 4.6], [-0.1, 2.3, 0.0], to=[1.5, 0.95, 4.3]), [(1.8, "brahma", "You are Vishnu, Rama. You were there before the world was. Have you forgotten?")], {i: {"eyes": [0, 14, 12]} for i in ("rama", "sita")}, fov=46, heads=[], sky=["evening", "clear", 0.0], fx=[[0.1, "shaft", [0, 0, 0], 6.8, None], [0.4, "petals", [0, 4, 1], 1.0]])
s.shot(7.0, raw([0.7, 1.75, 1.7], [-0.1, 1.82, 0.0], to=[0.65, 1.75, 1.6]), ("rama", "I think of myself as a man. I am Rama, the son of Dasharatha."), {"rama": {"hands": {"L": ["sita", -0.14, 0.98, 0.2]}}}, fov=34, heads=["rama", "sita"])
s.shot(5.4, raw([0.0, 2.6, -3.2], [0.0, 0.9, 6.2], to=[0.0, 2.8, -3.8]), None, {}, [(0.5 + 0.22 * i, "p%d" % i, {"clip": "Kneel_Down"}) for i in range(12)] + [(3.6, "angada", {"clip": "Kneel_Down"})], fov=48, heads=[])
KN = {"angada": {"clip": "Kneel", "eyes": "rama"}, "jambavan": {"eyes": "rama"}}
s.shot(3.0, raw([-1.2, 1.35, 2.0], [-2.45, 1.3, 4.2]), ("angada", "You knew it."), KN, fov=46, heads=["angada", "jambavan"])
s.shot(3.0, raw([-2.3, 1.5, 2.3], [-3.3, 1.5, 4.0]), ("jambavan", "I had an idea."), {"jambavan": {"eyes": "angada"}}, fov=34, heads=["jambavan"])
s.shot(4.2, raw([-1.6, 1.45, 2.4], [-2.15, 1.42, 4.3]), ("angada", "And he never said a word about it?"), {"angada": {"eyes": "jambavan"}}, fov=34, heads=["angada"])
s.shot(7.6, raw([-2.3, 1.5, 2.3], [-3.3, 1.5, 4.0], to=[-2.35, 1.5, 2.4]), ("jambavan", "No. He asked you to come in out of the rain, and he thanked you for the blankets."), fov=34, heads=["jambavan"])
s.save()

# ------------------------------------------------------------------ As if from sleep: Laghu lies along x, his head at -x
s = Stage("ch10_as_from_sleep", "Chapter 10, 'As if from sleep'. The camp, first light; flat for 5 m.", {
    "laghu_lame": (None, 0.55, 0, (9, 0), {"fallen": 1, "bed": 0.03}), "over": ("thing:blanket_over", 0.0, 0, (9, 0)), "chapala": (None, -0.45, -1.15, (0, 9), {"clip": "Sit"}), "angada": (None, 0.55, -1.2, (0, 9), {"clip": "Sit"}),
    **{"p%d" % i: one(i, -5.0 + 3.1 * i, 6.5 + (i % 2) * 1.8, (0, 0), fallen=1, bed=0.03) for i in range(4)}})
s.h["laghu_lame"] = 0.3
s.shot(7.2, raw([2.9, 1.3, 2.9], [0.1, 0.65, -0.7], to=[2.6, 1.25, 2.6]), [(2.6, "indra", "You have freed the three worlds. Ask for something.")], {i: {"eyes": [0, 0.2, 0]} for i in ("chapala", "angada")}, fov=40, heads=[], sky=["first_light", "clouds", 0.0])
s.shot(8.0, raw([-0.3, 1.0, 1.1], [0.05, 0.85, -1.15], to=[-0.25, 1.0, 1.0]), [(0.8, "rama", "They left their homes for me, and their mothers and their children. Give them back.")], {}, [(6.0, "angada", {"eyes": [1, 6, 9], "gaze": 1.0})], fov=44, heads=[])
s.shot(6.4, raw([0.5, 1.6, -3.2], [0.0, 0.4, 5.6], to=[0.45, 1.6, -3.0]), None, {}, [(2.4 + 0.7 * i, "p%d" % i, {"fallen": 0}) for i in range(4)], fov=48, heads=[], sky=["first_light", "rain", 1.5], fx=[[4.2, "rain", [0, 0, 1], 26.0]])
s.shot(5.4, raw([1.1, 0.9, 1.5], [0.0, 0.3, 0.0], to=[1.0, 0.85, 1.4]), [(2.6, "laghu_lame", "Why is it so wet in here?")], {}, [(1.0, "over", {"from": [0, 0, 0], "go": [0.05, 0.05, 0.02], "over": 0.4})], fov=36, heads=[])
s.shot(4.4, raw([0.05, 0.8, 1.2], [0.05, 0.85, -1.15], to=[0.05, 0.8, 1.1]), None, {i: {"eyes": [-0.9, 0.3, 0]} for i in ("chapala", "angada")}, fov=44, heads=["chapala", "angada"])
UPL = {"laghu_lame": {"fallen": 0, "at": (-0.25, 0.0), "clip": "Sit", "face": (0.1, -9), "eyes": "chapala", "blend": 0}, "over": {"show": False}}
s.h["laghu_lame"] = 1.21
s.shot(4.4, raw([0.05, 1.0, -1.05], [-0.25, 0.75, 0.0], to=[0.05, 0.98, -1.0]), ("laghu_lame", "Is it over? Did I miss it?"), UPL, fov=44, heads=["laghu_lame"])
s.shot(6.6, raw([0.7, 1.0, 0.75], [-0.42, 0.85, -1.1], to=[0.62, 1.0, 0.65]), [(1.6, "chapala", "Yes. You missed it. You slept through all of it, you")], {"chapala": {"clip": "Sit_Talk", "eyes": "laghu_lame", "hands": {"L": ["laghu_lame", 0.10, 0.60, 0.10], "R": ["laghu_lame", -0.10, 0.60, 0.10]}}}, fov=36, heads=["chapala"])
s.shot(3.4, raw([0.05, 1.0, -1.05], [-0.25, 0.75, 0.0]), ("laghu_lame", "You look terrible."), {"laghu_lame": {"eyes": "angada"}, "chapala": {"clip": "Sit", "hands": {}}}, fov=42, heads=["laghu_lame"])
s.shot(7.0, raw([-1.7, 1.15, 1.9], [0.15, 0.8, -0.2], to=[-1.65, 1.15, 1.8]), [(4.6, "laghu_lame", "Yes, that's still there. It's damp today.")], {"laghu_lame": {"clip": "Idle", "at": (-0.25, 0.25), "face": (3, 0.6), "blend": 0.5}}, [(1.6, "laghu_lame", {"go": [0.65, 0, 0.45], "over": 1.6, "steps": True, "clip": "Walk", "then": "Idle"})], fov=40, heads=[])
s.shot(6.0, raw([0.35, 0.95, 0.95], [0.55, 0.92, -1.2], to=[0.38, 0.95, 0.85]), None, {"laghu_lame": {"show": False}, "angada": {"eyes": [0.6, 1.1, 0.4]}}, [(2.6, "angada", {"bend": 0.45, "hands": {"L": ["angada", 0.07, 0.80, 0.22], "R": ["angada", -0.07, 0.80, 0.22]}, "reach": 0.9, "eyes": None})], fov=38, heads=["angada"])
s.shot(8.0, raw([0.6, 1.5, -4.2], [0.6, 0.7, 0.2], to=[0.6, 1.9, -5.4]), None, {"laghu_lame": {"show": True, "at": (1.35, -1.2), "clip": "Sit", "face": (1.35, 9), "blend": 0, "eyes": None}, "chapala": {"eyes": None}}, fov=40, heads=[])
s.save()

# ------------------------------------------------------------------ Nine lines
s = Stage("ch10_nine_lines", "Chapter 10, 'Nine lines'. A street in Lanka, morning: a doorway at [0, 2.2] whose steps are gone (thing:broken_step).", {
    "door": ("thing:broken_step", 0, 2.2, (0, -9)), "girl": ("chapala", 0, 2.75, (0, -9), {"who": "maid2", "size": 0.68}), "horse": "thing:toy_horse", "angada": (None, 0.0, 0.3, (0, 9), {"holds": "mace", "armed": False}), "nala": (None, 3.0, 1.0, (0, 1)),
    "block": ("prop:stone", 0.9, -1.1, {"size": 0.55}), "v1": one(1, -4.0, 2.0, (-6, 2)), "r1": ("runner", -4.4, 0.6, (-6, 1), {"who": "r_courtier"})})
s.h["girl"] = 1.0
s.shot(6.0, raw([2.4, 1.6, -2.2], [0.0, 1.0, 1.8], to=[2.2, 1.55, -1.9]), None, {"girl": {"from": [0, 0.55, 2.75], "eyes": "angada"}, "horse": {"show": True, "in_hands": ["girl", "both"]}, "angada": {"eyes": "girl"}}, [(2.0, "angada", {"clip": "Kneel_Down"}), (4.8, "angada", {"clip": "Kneel_Up"})], fov=44, heads=[], sky=["morning", "clear", 0.0])
s.shot(9.0, raw([2.0, 1.0, -0.3], [0.1, 0.5, 1.2], to=[1.9, 0.95, -0.2]), None, {"block": {"from": [0.05, 0.02, 1.35]}, "angada": {"at": (0.0, 0.55), "face": (0, 9), "clip": "Kneel", "eyes": [0, 0.2, 1.35]}}, fov=40, heads=[], asks=["s_interact", "Turn the stone round"],
       fx=[[0.6, "dust", [0, 0.1, 1.3], 0.4], [0.62, "sound:hit0", -8.0, 0.8]])
s.shot(5.4, raw([2.0, 1.0, -0.3], [0.1, 0.8, 1.0], to=[1.9, 1.0, -0.4]), [(1.6, "vishvakarma", "You do not need me for that any more.")], {"block": {"face": (9, 1.35), "turns": 3.0}}, fov=40, heads=[], fx=[[1.0, "dust", [0, 0.1, 1.3], 0.5], [1.0, "sound:hit0", -4.0, 0.6]])
s.shot(4.2, raw([0.9, 1.6, 2.0], [0.0, 1.85, 0.2], to=[0.85, 1.6, 1.9]), ("angada", "No. But it was quicker with you."), {"angada": {"at": (0.0, 0.2), "clip": "Idle", "eyes": [1, 3, 6]}}, fov=34, heads=["angada"])
s.shot(6.4, raw([1.25, 1.55, 2.0], [0.0, 1.5, 0.2], to=[1.15, 1.55, 1.9]), [(3.2, "vishvakarma", "I built this city for people who would be glad in it. Perhaps it will turn out well now.")], {}, fov=42, heads=["angada"], fx=[[0.6, "sound:hit0", -6.0, 1.3], [1.5, "sound:hit0", -9.0, 1.3], [2.0, "god:home", [0, 9, 14], 1, "vishvakarma"]])
s.shot(6.0, raw([1.7, 0.95, -0.4], [0.0, 0.75, 1.9], to=[1.6, 0.95, -0.3]), None, {"angada": {"at": (-0.6, 0.1), "eyes": "girl"}}, [(1.2, "girl", {"go": [0.0, 0.36, 1.45], "over": 1.4, "clip": "Walk", "then": "Idle"})], fov=40, heads=[])
s.p["girl"] = (0.0, 1.45)
s.shot(3.0, raw([0.45, 1.5, -0.3], [0.0, 1.42, 1.45]), ("girl", "And the roof?"), {"girl": {"from": [0, 0.36, 1.45], "clip": "Idle", "eyes": "angada"}}, fov=36, heads=["girl"])
s.shot(4.2, raw([1.0, 1.6, 1.4], [-0.6, 1.75, 0.1]), ("angada", "I'll start on it tomorrow."), {}, fov=36, heads=["angada"])
s.shot(6.0, raw([3.0, 1.8, -3.2], [-0.4, 1.1, 1.4], to=[4.2, 3.0, -5.2]), None, {}, fov=44, heads=[])
s.save()
