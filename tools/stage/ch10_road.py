"""The scenes of chapter 10, The Road of the Wounded. Words: /mnt/project-files/script/new/chapter-10.md.
tools/levels/rework/road_1.py and road_2.py take them from slice/stories/scenes/: run those again afterwards."""
from stage import *

NAMES.update({"old_man": "Old vanara", "narantaka": "Narantaka", "vishvakarma": "Vishvakarma"})
TALL.update({"vibhishana": 1.74, "narantaka": 2.6, "old_man": 1.65})
V = {"tint": "6a86a0"}
R = "runner"
HAMMER = lambda *t: [[x, "sound:hit0", -14.0, 0.7] for x in t]

# ---- Is Hanuman alive. The field at night, one torch. Everybody lies; Jambavan sits against a stone at the middle.
s = Stage("road_alive", "The field at night, flat for 9 m. People lie everywhere.", {
    "jambavan": (None, 0, 0, (0, 9), {"clip": "Sit"}), "vibhishana": ("prince", -1.6, 9.5, "jambavan", V), "hanuman": (None, 0.6, 10.6, "jambavan"),
    "torch": ("prop:flame", -1.3, 9.3), "rama": (None, 5.2, 1.6, (5.2, 9), {"fallen": 1}), "lakshmana": (None, 6.5, 1.4, (6.5, 9), {"fallen": 1}),
    "sugriva": (None, -4.8, 3.4, (-9, 3.4), {"fallen": 1}), "m1": (R, -3.2, 6.4, (3, 9), {"fallen": 1, "who": "soldier"}), "m2": (R, 3.0, 5.2, (9, 5), {"fallen": 1, "who": "hillman1"}),
    "m3": (R, -5.6, 8.2, (-5, 0), {"fallen": 1, "who": "hillman2"}), "m4": (R, 2.4, 8.8, (9, 9), {"fallen": 1, "who": "messenger"})})
s.shot(7.0, raw([-2.6, 4.4, -5.6], [0.4, 0.4, 6.5], to=[-2.4, 3.6, -4.6]), None, {"vibhishana": {"walk": (-1.2, 3.4), "speed": 0.95, "soft": [0.0, 0.4]}, "hanuman": {"walk": (0.9, 4.6), "speed": 0.92, "soft": [0.0, 0.4]}, "torch": {"in_hands": ["vibhishana", "R", 0, -0.3, 0.05, 0, 0]}}, fov=42)
s.shot(5.4, raw([3.6, 1.5, 4.6], [5.8, 0.25, 1.9], to=[3.9, 1.35, 4.2]), None, {}, fov=36)
s.shot(4.6, over("vibhishana", "jambavan", 1), ("vibhishana", "Jambavan? Can you hear me?"), {"vibhishana": {"walk": (-0.75, 1.75), "speed": 0.8, "soft": [0.0, 0.3]}, "hanuman": {"at": (1.3, 2.9), "face": "jambavan"}}, fov=36)
s.shot(5.0, on("jambavan", 20, 1.9), ("jambavan", "I can't see you. I know the voice. Is Hanuman alive?"), {"jambavan": {"clip": "Sit_Talk", "eyes": [-0.5, 0.6, 1.4]}}, fov=34)
s.shot(5.4, raw([-1.75, 1.35, 0.3], [-0.75, 1.68, 1.75]), ("vibhishana", "You don't ask for Rama? Or for Sugriva?"), {"vibhishana": {"clip": "Talk_2", "eyes": "jambavan"}}, fov=34)
s.shot(7.8, on("jambavan", -18, 1.7, drift=0.88), ("jambavan", "If he's alive, then all of us are, even the dead ones. If he isn't, it doesn't matter who else is."), {"jambavan": {"clip": "Sit_Talk", "eyes": [0.3, 0.6, 1.6]}}, fov=32)
s.shot(6.0, raw([-1.9, 0.9, 1.9], [0.3, 0.6, 0.5], to=[-1.7, 0.85, 1.7]), [(3.2, "hanuman", "I am here.")], {"hanuman": {"walk": (0.35, 1.2), "speed": 1.1, "then": "Idle"}, "vibhishana": {"at": (-1.9, 2.6), "face": "jambavan", "clip": "Idle"}}, [(1.8, "hanuman", {"clip": "Feet_Down", "face": "jambavan"})], fov=36)
s.shot(4.4, raw([2.3, 1.5, 2.3], [0.2, 0.75, 0.6]), None, {"jambavan": {"hands": "bless:hanuman", "eyes": "hanuman"}, "hanuman": {"clip": "Feet"}}, fov=32)
s.shot(8.4, on("jambavan", 16, 1.6), ("jambavan", "Good. Then listen, child. Far in the north, between two peaks, there is a mountain that shines at night. Four herbs. You have until sunrise."), {"jambavan": {"clip": "Sit_Talk", "eyes": "hanuman"}}, fov=32)
s.shot(4.6, raw([-1.9, 0.8, 4.0], [0.3, 1.2, 1.1], to=[-1.7, 0.7, 4.4], till=[0.35, 1.75, 1.2]), None, {"hanuman": {"clip": "Feet_Up", "eyes": [0.4, 6, 20]}, "jambavan": {"hands": {}, "clip": "Sit"}}, fov=40)
s.save()

# ---- One step. The ledge is at z = 2 and rises 1 m; Angada has just set the stone before it.
s = Stage("road_one_step", "The road, its ledge of 1 m begins at z = 1.5.", {
    "old_man": (R, 0.1, -0.9, (0, 9), {"who": "elder"}), "angada": (None, -1.25, 0.5, "old_man"), "sushena": (None, 1.5, -1.6, "old_man"), "stone": ("thing:dam_stone", 0.0, 0.8, {"size": 0.42})}, even="land")
s.shot(6.4, over("angada", "sushena", 1), ("sushena", "They have to get up there, all of them. If Hanuman brings the herbs, the wind will carry the scent over that hill. Down here it won't reach them."), {"sushena": {"clip": "Point_Up", "eyes": "angada"}}, fov=38)
s.shot(5.4, raw([-2.6, 1.2, -2.2], [0.1, 0.9, -0.2]), ("old_man", "I've climbed trees all my life. Now I can't get up a step."), {"old_man": {"clip": "Bow_Head", "eyes": [0, 0.3, 1.5]}}, fov=36)
s.shot(3.6, raw([1.7, 0.9, -1.0], [-0.1, 0.4, 0.8]), None, {"angada": {"clip": "Low", "face": (0, 0.75)}}, fov=36, fx=[[0.9, "sound:slam", -10.0, 1.4], [0.9, "dust", [0, 0.1, 0.8], 0.6]])
s.shot(4.4, raw([-0.6, 1.5, 2.9], [-1.0, 1.4, 0.5]), ("vishvakarma", "It will slip. Turn it round."), {"angada": {"clip": "Low", "eyes": [0, 0.3, 0.8]}}, fov=36, fx=HAMMER(0.3, 1.5, 2.7, 3.9))
s.shot(3.0, raw([1.7, 0.9, -1.0], [-0.1, 0.4, 0.8]), None, {}, fov=36, asks=["s_interact", "Turn the stone round"])
s.shot(3.0, raw([1.6, 0.85, -0.9], [-0.1, 0.35, 0.8]), None, {"angada": {"clip": "Shake"}, "stone": {"face": (4, 0.75), "over": 0.8}}, fov=34, fx=[[0.7, "sound:slam", -8.0, 1.1], [0.7, "dust", [0, 0.1, 0.8], 0.8]])
s.shot(4.0, raw([-0.4, 1.5, 2.9], [-1.1, 1.5, 0.5]), ("vishvakarma", "Better. Who taught you that?"), {"angada": {"clip": "Idle", "eyes": [3, 2.5, 6]}}, [(2.0, "angada", {"eyes": [-4, 2, -5]})], fov=34, fx=HAMMER(0.6, 1.8, 3.0))
s.shot(2.6, on("angada", 24, 1.7), ("angada", "Nala."), {"angada": {"face": (3, 6), "clip": "Idle"}}, fov=32)
s.shot(6.0, raw([2.8, 1.5, -2.6], [-0.4, 1.0, 0.9], to=[2.5, 1.4, -2.3]), ("vishvakarma", "My son. He holds the hammer too short. I have told him so for years."), {"old_man": {"walk": (0.05, 0.5), "speed": 0.5}}, fov=38, fx=HAMMER(0.4, 1.6, 2.8, 4.0, 5.2))
s.shot(5.0, raw([-2.8, 1.8, -1.6], [0, 1.4, 1.4]), None, {"old_man": {"from": [0.05, 0.5, 0.75], "go": [0, 1.0, 2.6], "over": 4.0, "steps": True, "clip": "Walk", "then": "Idle"}, "angada": {"clip": "Idle", "face": "old_man", "eyes": "old_man"}}, fov=38)
s.shot(7.4, on("angada", -22, 1.8, drift=0.9), ("vishvakarma", "I built this city, with all its golden roofs. I built halls for the gods. In all that time nobody has asked me for a step."), {"angada": {"clip": "Listen", "eyes": [2, 2.4, 5]}}, fov=32, fx=HAMMER(0.6, 1.8, 3.0, 4.2, 5.4, 6.6))
s.shot(3.0, on("angada", 20, 1.7), ("angada", "He couldn't get up."), {"angada": {"clip": "Talk_1"}}, fov=32)
s.shot(6.4, raw([1.6, 0.8, 2.6], [-0.9, 0.7, 0.6], to=[1.2, 0.7, 2.2]), ("vishvakarma", "That is the only good reason to build anything. Lay your hand on the ground."), {}, [(3.6, "angada", {"clip": "Kneel_Lay", "face": (0.6, 1.0)})], fov=36, fx=[[4.6, "god:come", [-0.6, 0.1, 0.9], 1, "vishvakarma"]])
s.save()

# ---- Five stones: the sixth has risen, the first crumbles behind them.
s = Stage("road_five_stones", "Before a gap: its edge is at z = 2.", {"angada": (None, -0.5, 0.2, (0, 9)), "chapala": (None, 0.8, -0.7, "angada")})
s.shot(4.0, over("chapala", "angada", -1), ("angada", "One stone, and out there it's six."), {"angada": {"clip": "Talk_2", "eyes": [0, 0, 6]}}, fov=36)
s.shot(8.6, on("angada", 26, 1.9, drift=0.9), ("vishvakarma", "You have five. Take the last one, and put it in front. No road was ever built in any other way."), {"angada": {"clip": "Listen", "eyes": [2, 2.2, 5]}}, fov=34, fx=HAMMER(0.6, 1.8, 3.0, 4.2, 5.4, 6.6) + [[5.4, "god:grow", [-0.5, 0.1, 0.9], 1, "vishvakarma"]])
s.save()

# ---- A wall: hoofbeats somewhere above, and the first boulder comes down.
s = Stage("road_wall", "The road before the chute, which lies 9 m ahead.", {"angada": (None, -0.4, 0, (0, 9)), "laghu": (None, 0.9, -0.9, "angada", {"who": "laghu"})})
s.shot(4.6, raw([1.9, 0.9, 3.2], [-0.2, 1.2, 0]), [(1.4, "laghu", "Is that a horse?")], {"laghu": {"eyes": [3, 4, 9]}, "angada": {"eyes": [2, 3, 12]}}, fov=38, fx=[[0.3 + 0.28 * k, "sound:step", 2.0, 0.6] for k in range(14)])
s.shot(5.6, on("angada", 24, 1.8, drift=0.9), ("vishvakarma", "Now a wall. This one need not be beautiful."), {"angada": {"clip": "Listen"}}, fov=34, fx=HAMMER(0.5, 1.7, 2.9, 4.1) + [[2.6, "god:grow", [-0.4, 0.1, 0.8], 1, "vishvakarma"]])
s.save()

# ---- Narantaka. Angada stands at the middle, the wounded lie behind him towards -z, the horseman comes from +z.
s = Stage("road_narantaka", "A straight, level road, 45 m along +z.", {
    "angada": (None, 0, 0, (0, 9)), "narantaka": ("general", 0, 30, "angada", {"who": "r_narantaka", "holds": "spear", "clip": "Bench"}), "horse": ("horse", 0, 30, "angada"), "mace": ("thing:his_mace", -2.6, 0.9, (0, 9), {"hidden": True})})
RIDE = lambda z0, z1, secs: {"horse": {"from": [0, 0, z0], "go": [0, 0, z1], "over": secs, "ease": False}, "narantaka": {"from": [0, 1.15, z0], "go": [0, 1.15, z1], "over": secs, "ease": False, "clip": "Bench"}}
HOOFS = lambda secs: [[0.05 + 0.2 * k, "sound:step", 3.0, 0.7] for k in range(int(secs / 0.2))]
s.shot(5.0, raw([1.8, 0.7, -2.6], [0, 1.9, 22], to=[1.6, 0.7, -2.2]), None, RIDE(38, 15, 5.0), fov=40, fx=HOOFS(5))
s.shot(3.2, raw([1.5, 1.9, 9.2], [0, 2.7, 13.0]), ("narantaka", "Get off the road!"), {"horse": {"from": [0, 0, 13]}, "narantaka": {"from": [0, 1.15, 13]}}, fov=40)
s.shot(3.8, on("angada", 18, 2.0), ("angada", "There are people lying behind me."), {"angada": {"clip": "Talk_1", "eyes": [0, 2.7, 13]}}, fov=34)
s.shot(3.0, raw([-1.4, 1.7, 9.6], [0, 2.8, 13.0]), ("narantaka", "I can see that!"), {}, fov=38)
s.shot(4.2, raw([-1.9, 1.3, 2.6], [0, 1.2, 0], to=[-1.7, 1.3, 2.4]), None, {"angada": {"clip": "Open_Hand"}, "mace": {"show": True}}, fov=38, fx=[[0.5, "sound:slam", -6.0, 1.5]])
s.shot(3.4, raw([0.0, 1.4, 2.7], [0, 1.3, 0]), ("angada", "Then hit me."), {"angada": {"clip": "Stands", "hands": {"L": [0.85, 1.25, 0.25], "R": [-0.85, 1.25, 0.25]}, "eyes": [0, 2.7, 13]}}, fov=36)
s.shot(2.2, raw([2.4, 0.8, 2.0], [0, 1.6, 8]), None, RIDE(16, 3.2, 2.2), fov=46, fx=HOOFS(2.2))
s.shot(3.0, raw([2.3, 1.4, 0.4], [0, 1.6, 0.8], to=[2.6, 1.5, 0.2]), None, {**RIDE(3.2, 1.9, 0.3), "narantaka": {**RIDE(3.2, 1.9, 0.3)["narantaka"], "armed": False}}, fov=42, slow=0.4, fx=[[0.25, "sparks", [0, 1.4, 0.6], 1.4], [0.25, "stones", [0, 1.4, 0.7], 0.8], [0.25, "sound:slam", 3.0, 1.2], [0.25, "quake", [0, 0, 0], 0.6]])
s.shot(4.6, raw([-2.2, 1.5, -2.4], [0, 2.3, 4], to=[-2.4, 1.5, -2.6]), None, RIDE(2.4, 7.0, 3.2), fov=42, fx=HOOFS(3))
s.save()

# ---- A letter. The dead boy lies at the edge of the road.
s = Stage("road_letter", "Flat for 3 m.", {"angada": (None, -0.75, 0.0, "boy"), "boy": ("rakshasa", 0.3, 0.1, (0.3, 9), {"fallen": 1, "who": "r_scout", "size": 0.82}), "leaf": ("thing:cloth_white", 0.0, 0.0, (0, 9), {"size": 0.16, "hidden": True})})
s.shot(5.0, raw([1.9, 1.5, 2.6], [-0.2, 0.85, 0.2], to=[1.7, 1.3, 2.4]), None, {"angada": {"clip": "Kneel_Down"}}, fov=50)
s.shot(9.6, raw([0.8, 0.95, 1.5], [-0.65, 0.95, 0.1], to=[0.6, 0.95, 1.3]), ("angada", "\"Dear mother. The soup here is terrible. They've sent me to the hill road, where it's quiet.\""), {"angada": {"clip": "Kneel", "eyes": [-0.4, 0.6, 0.5]}, "leaf": {"show": True, "in_hands": ["angada", "both", 0, 0, 0, 0, 40]}}, fov=34)
s.shot(9.0, raw([1.5, 0.7, -0.9], [-0.2, 0.6, 0.3], to=[1.4, 0.7, -0.8]), ("angada", "\"Don't tell father that I've lost his knife. I'll be home when the jackfruit is ripe.\""), {}, fov=36)
s.shot(6.4, raw([1.9, 1.2, 2.4], [-0.1, 0.75, 0.3], to=[2.3, 1.6, 3.0]), None, {"leaf": {"show": False}, "angada": {"clip": "Heart"}}, [(2.6, "angada", {"clip": "Kneel", "hands": {"R": ["boy", 0.0, 1.62, 0.16]}})], fov=38)
s.save()

# ---- A whole mountain. The top of the hill at sunrise; Lanka's plain lies towards +z.
s = Stage("road_mountain", "The top of the hill, flat for 9 m.", {
    "angada": (None, -1.2, 0, (0, 20)), "laghu": (None, 0.0, 0.3, (0, 20), {"who": "laghu"}), "sushena": (None, 1.4, -0.2, (0, 20)), "chapala": (None, -2.4, -0.7, (0, 20)), "old_man": (R, 2.9, -1.0, (0, 20), {"who": "elder", "clip": "Wounded"}),
    "w1": (R, -3.6, -1.9, (0, 20), {"who": "soldier", "clip": "Wounded"}), "w2": (R, 3.9, 0.6, (0, 20), {"who": "hillman1", "clip": "Wounded"}), "hanuman": (None, 0, 60, "laghu", {"hidden": True}), "peak": ("mountain", 0, 60, {"hidden": True}),
    "rama": (None, 0.0, 16.0, "hanuman", {"hidden": True}), "lakshmana": (None, 1.2, 16.6, "rama", {"hidden": True})})
SKY = ["sunrise", "clear"]
UP = lambda a, b, secs: {"hanuman": {"show": True, "from": a, "go": b, "over": secs, "clip": "Mountain_Palm", "face": (0, 0), "eyes": [0, 0, 0]}, "peak": {"show": True, "in_hands": ["hanuman", "R", 0, 2.32, 0, 20], "within": 0.01}}
s.shot(5.0, raw([-3.0, 1.0, -4.2], [0, 2.2, 6], to=[-2.7, 1.0, -3.8]), ("laghu", "What's that? Is that a cloud?"), {"laghu": {"clip": "Point_Up"}, **UP([10, 34, 90], [7, 28, 66], 5.0)}, fov=46, sky=SKY)
s.shot(4.0, on("sushena", -28, 2.0), ("sushena", "Clouds don't have trees."), {"laghu": {"clip": "Idle"}, "sushena": {"clip": "Look_Up"}}, fov=36)
s.shot(6.0, raw([-4.5, 0.9, -3.0], [1, 9, 24], till=[0.5, 2.5, 9]), None, UP([7, 24, 60], [0, 0, 9.0], 5.6), fov=54, fx=[[5.5, "dust", [0, 0.2, 9], 3.0], [5.5, "quake", [0, 0, 9], 0.5]])
s.shot(5.0, raw([4.8, 1.3, 3.0], [0, 2.6, 9.0], to=[5.2, 1.5, 2.4]), None, {"hanuman": {"from": [0, 0, 7.2], "clip": "Idle", "face": (0, 0)}, "peak": {"in_hands": None, "from": [0, 4.6, 12.4], "go": [0, 0.0, 14.5], "over": 3.6}}, fov=50, fx=[[3.6, "dust", [0, 0.2, 11], 2.5], [3.7, "sound:wind", 0.0, 1.0], [3.8, "petals", [0, 3, 6], 1.0]])
s.shot(5.4, raw([0.1, 1.35, 2.0], [2.9, 0.7, -1.0], to=[0.3, 1.5, 1.8], till=[2.9, 1.3, -1.0]), None, {"old_man": {"clip": "Wounded", "eyes": [2.9, 0.2, 0.4]}, "w2": {"clip": "Idle"}}, [(2.2, "old_man", {"clip": "Idle"})], fov=38, fx=[[0.2, "petals", [2, 2.5, 0], 1.0], [0.4, "sound:wind", -4.0, 1.1]])
s.shot(3.4, over("hanuman", "sushena", 1), ("sushena", "I needed four leaves."), {"sushena": {"at": (0.7, 5.0), "face": "hanuman", "clip": "Talk_1"}, "hanuman": {"at": (0, 7.0), "face": "sushena", "clip": "Idle"}}, fov=36)
s.shot(3.8, over("sushena", "hanuman", -1), ("hanuman", "I did not know which ones."), {"hanuman": {"clip": "Talk_1"}, "sushena": {"clip": "Idle"}}, fov=36)
s.shot(5.6, raw([-3.2, 1.5, 3.4], [-1.6, 1.5, 7.6]), None, {"rama": {"show": True, "at": (-6.8, 9.0), "walk": (-1.7, 7.0), "speed": 1.0, "soft": [0.0, 0.5]}, "lakshmana": {"show": True, "at": (-8.0, 9.4), "walk": (-2.9, 7.6), "speed": 1.0, "soft": [0.0, 0.5]}, "sushena": {"at": (1.7, 4.4), "face": "rama", "clip": "Namaste"}, "hanuman": {"face": "rama", "clip": "Namaste"}}, fov=42)
s.shot(6.2, over("hanuman", "rama", 1), ("rama", "So you have brought them all. Thank you, my friend."), {"rama": {"clip": "Talk_1", "face": "hanuman", "eyes": "hanuman"}, "hanuman": {"clip": "Idle"}}, fov=34)
s.shot(5.4, over("rama", "hanuman", -1), ("hanuman", "I will take it back, my lord. There are birds living on it."), {"hanuman": {"clip": "Talk_2"}, "rama": {"clip": "Idle"}}, fov=34)
s.shot(6.0, raw([-7.0, 3.4, -5.0], [0, 2.2, 8], to=[-8.4, 4.6, -7.4], till=[0, 3.0, 9]), None, {"hanuman": {"clip": "Idle"}}, fov=52, fx=[[0.2, "petals", [0, 4, 4], 1.4]])
s.save()
