"""The scenes of chapter 5, The Sleeping Asura. Words: script/new/chapter-5.md, never changed here."""
from stage import *

# ---------------------------------------------------------------- the tracks: the footprint lies along z, his head towards +z
s = Stage("ch5_tracks", "Chapter 5, 'The tracks': evening, a ravine, the last footprint before the hills (as long as a man, at [0, 0], along z); the level's own hiding rock stands at [4.4, 2.0], turned 180.", {
    "laghu": (None, 0, -0.62, (0, -9), {"fallen": 1, "clip": "Idle"}), "chapala": (None, 1.35, 0.55, (0, 0)), "angada": (None, -1.45, 0.15, (0, 0), {"holds": "mace"})})
s.shot(6.2, raw([1.9, 3.1, -2.9], [0.0, 0.2, 0.25], to=[1.6, 2.7, -2.5]), [(2.6, "laghu", "Is it him? Is it Ravana?")], {"laghu": {"fallen": 1, "hands": {"R": [0.62, 0.2, 0.3], "L": [-0.62, 0.2, 0.3]}}, "chapala": {"eyes": "laghu"}, "angada": {"eyes": "laghu"}}, fov=42)
s.shot(6.4, on("chapala", 24, 1.8), ("chapala", "I don't know. It's big enough. Angada, we should wait for Hanuman and the others."), {"chapala": {"clip": "Talk_1", "face": "angada", "eyes": "angada"}, "laghu": {"at": (0.55, 1.5), "fallen": 0, "blend": 0, "clip": "Idle", "face": "angada", "hands": {}}})
s.shot(5.2, on("angada", -26, 1.9), ("angada", "If he hadn't taken her, Rama would never have come to our hill."), {"angada": {"eyes": [0, 0, 0.2], "clip": "Idle", "mood": 0.5}, "chapala": {"clip": "Idle"}})
s.shot(2.6, on("chapala", 20, 1.7), ("chapala", "What?"), {"chapala": {"eyes": "angada"}})
s.shot(7.2, raw([-0.35, 1.45, 1.75], [-1.45, 1.55, 0.15], to=[-0.45, 1.42, 1.6], till=[-1.45, 1.6, 0.15]), ("angada", "Everything started with him. If he'd stayed at home, my father would be sitting down to dinner now."), {"angada": {"clip": "Knot", "eyes": None, "mood": 0.8, "face": (-0.5, 3)}})
s.shot(7.4, over("angada", "chapala", 1), ("chapala", "You're not listening to me. We're here to find Sita. If she's in there with him, and you go in like this"), {"chapala": {"clip": "Talk_2"}, "angada": {"clip": "Idle", "face": "chapala", "eyes": "chapala"}})
s.shot(3.8, over("chapala", "angada", -1), ("angada", "Then go and get Hanuman! I'm not waiting!"), {"angada": {"clip": "Talk_Loud", "mood": 1.0, "turns": 9}, "chapala": {"clip": "Startle"}})
s.shot(3.0, on("chapala", -20, 1.7), None, {"chapala": {"clip": "Idle", "eyes": "angada"}})
s.shot(3.2, raw([-3.4, 1.9, 2.6], [0.8, 1.0, -1.2]), None, {"chapala": {"walk": (2.0, -11.5), "over": 3.4, "soft": [0.25, 0], "clip": "Jog_Fwd"}, "angada": {"clip": "Idle", "eyes": None, "face": "chapala"}, "laghu": {"eyes": "chapala"}}, fov=44)
s.shot(6.0, raw([3.75, 1.6, -1.9], [3.95, 1.25, 1.0], to=[3.8, 1.55, -1.7]), ("angada", "Laghu, you stay behind this rock, whatever happens. Promise me."), {"chapala": {"show": False}, "laghu": {"at": (4.25, 1.0), "blend": 0, "face": "angada", "clip": "Idle", "eyes": "angada"}, "angada": {"at": (3.6, 1.0), "blend": 0, "face": "laghu", "clip": "Idle", "hands": "shoulder:laghu", "eyes": "laghu", "mood": 0.3, "armed": False}})
s.shot(3.4, raw([3.4, 1.3, -0.35], [4.25, 1.12, 1.0]), ("laghu", "I promise."), {"laghu": {"clip": "Idle"}}, heads=["laghu"])
s.shot(4.6, raw([3.3, 1.35, -0.4], [2.2, 1.35, 5.0], to=[3.35, 1.4, -0.7]), None, {"laghu": {"at": (4.4, 1.0), "blend": 0, "face": (4.4, 9), "clip": "Low", "eyes": "angada"}, "angada": {"at": (2.3, 1.7), "hands": {}, "armed": True, "walk": (0.4, 7.0), "over": 4.6, "soft": [0.2, 0], "eyes": None}}, fov=42)
s.save()

# ---------------------------------------------------------------- the hill opens its eyes (extras/sleeper.gd: eyes from picture 2 on, he rises in the last)
s = Stage("ch5_wakes", "Chapter 5, 'The giant': on the crown of the breathing hills; +z is the face of the hill, 5 m further and higher. The hill itself plays in extras/sleeper.gd.", {
    "angada": (None, 0, 0, (0, 9), {"holds": "mace"})})
s.shot(3.4, raw([1.3, 1.7, 2.2], [0, 1.6, 0], to=[1.2, 1.65, 2.0]), None, {"angada": {"clip": "Idle", "eyes": [0, 1.0, 6]}}, fx=[[0.9, "quake", [0, 0, 1], 0.35], [2.2, "quake", [0, 0, 1], 0.5]])
s.shot(4.6, raw([1.5, 2.5, -4.6], [0, 2.4, 9.0], to=[1.3, 2.4, -4.0]), None, {"angada": {"eyes": [0, 3, 9]}}, fov=50, fx=[[1.0, "quake", [0, 0, 4], 0.3]])
s.shot(4.6, raw([-1.3, 1.9, -2.0], [0, 3.0, 9.0], to=[-1.2, 1.9, -1.4]), ("asura", "Little ones. You are all dead."), None, fov=46, fx=[[0.1, "sound:roar", -4.0, 0.5], [3.4, "quake", [0, 0, 4], 0.8]])
s.shot(3.8, raw([15, 9, -46], [0, 7, -12], to=[14, 7.5, -44]), None, {"angada": {"clip": "Low"}}, fov=52, fx=[[0.3, "quake", [0, 0, -10], 1.2], [1.5, "quake", [0, 0, -14], 1.0], [2.6, "quake", [0, 0, -10], 0.8]])
s.save()

# ---------------------------------------------------------------- one blow too many: he lies along z, his head at [0, -4], his feet at +z
G = {"fallen": 1, "who": "r_asura", "size": 7.3}
A = (1.75, -4.6)
s = Stage("ch5_one_blow", "Chapter 5, 'One blow too many': the arena of the giant, flat 16 m. The dead giant lies on his back, feet at [0, 9.6], head towards -z; the hiding rock lies about 25 m away at -z. The player's own button (ask). No music, no blood, seen from afar.", {
    "giant": ("runner", 0, 9.6, (0, 30), G), "angada": (None, *A, (0, -4.4), {"holds": "mace"}), "laghu": (None, 5.0, -21, (1, 0), {"hidden": True}), "mace": ("thing:his_mace", 2.7, -4.0, {"hidden": True})})
far = lambda x=0.0: raw([9.5 + x, 2.6, -12.5], [1.0, 1.3, -4.2], to=[9.2 + x, 2.5, -12.0])
s.shot(4.8, raw([13.0, 3.4, -13.0], [0.0, 1.4, 0.0], to=[12.0, 3.0, -12.8]), None, {"angada": {"clip": "Idle", "eyes": [0, 1, -4]}}, fov=46, fx=[[0.1, "dust", [2, 0.3, 2], 2.5], [0.4, "dust", [-3, 0.3, -3], 2.5]])
hit = {"ask": "s_attack", "fov": 38}
s.shot(4.0, far(), None, None, least=0.8, **hit)
s.shot(3.0, far(), ("angada", "Get up! Get up!"), {"angada": {"clip": "Gada_1", "blend": 0.1, "mood": 1}}, [(1.0, "angada", {"clip": "Gada_2"}), (2.0, "angada", {"clip": "Idle"})], least=1.8, fx=[[0.45, "sound:slam", -8, 1.1], [1.5, "sound:slam", -8, 1.0]], **hit)
s.shot(3.6, far(-0.8), ("angada", "My father's dead because of you!"), {"angada": {"clip": "Gada_Over", "blend": 0.1}}, [(1.5, "angada", {"clip": "Gada_1"}), (2.6, "angada", {"clip": "Idle"})], least=2.2, fx=[[0.7, "sound:slam", -6, 0.95], [1.95, "sound:slam", -8, 1.1]], **hit)
s.shot(3.8, far(-1.6), ("angada", "I didn't even say goodbye to him!"), {"angada": {"clip": "Gada_2", "blend": 0.1}}, [(1.1, "angada", {"clip": "Gada_Over"}), (2.7, "angada", {"clip": "Idle"})], least=2.4, fx=[[0.5, "sound:slam", -8, 1.05], [1.8, "sound:slam", -6, 0.9]], **hit)
s.shot(3.4, raw([6.4, 1.5, -23.4], [4.2, 1.1, -14.0]), None, {"laghu": {"show": True, "at": (5.0, -21.0), "walk": (3.4, -11.5), "wait": 0.7, "over": 2.6, "soft": [0.3, 0], "clip": "Jog_Fwd", "then": "Jog_Fwd", "eyes": [0, 1, -4]}, "angada": {"clip": "Gada_1"}}, [(1.2, "angada", {"clip": "Gada_2"}), (2.3, "angada", {"clip": "Gada_1"})], ask="s_attack", least=2.4, fov=40, fx=[[0.45, "sound:slam", -14, 1.1], [1.7, "sound:slam", -14, 1.0], [2.8, "sound:slam", -14, 1.1]])
s.shot(4.4, far(-2.0), ("laghu", "Angada, stop! It isn't him! He's dead, Angada, he's already dead!"), {"laghu": {"at": (3.4, -11.5), "blend": 0, "walk": (2.3, -5.0), "over": 2.6, "soft": [0, 0.3], "clip": "Jog_Fwd"}, "angada": {"clip": "Gada_Over"}}, [(1.5, "angada", {"clip": "Gada_1"}), (2.7, "laghu", {"face": "angada", "hands": "arm:angada", "clip": "Walk_Plead", "eyes": "angada"}), (2.8, "angada", {"clip": "Idle"})], ask="s_attack", least=3.4, fov=38, heads=["angada"], fx=[[0.7, "sound:slam", -8, 1.0], [1.95, "sound:slam", -8, 1.1]])
s.shot(1.1, far(-2.0), None, {"angada": {"clip": "Gada_Round", "blend": 0.08}, "laghu": {"clip": "Idle", "hands": {}}}, [(0.42, "laghu", {"clip": "Topple", "go": [2.95, 0, -5.55], "over": 0.5})], ask="s_attack", least=1.05, fov=38)
s.shot(7.4, raw([10.5, 2.3, -11.5], [2.0, 0.9, -4.8], to=[10.2, 2.25, -11.2]), None, {"angada": {"clip": "Idle", "blend": 0.5, "face": "laghu", "eyes": "laghu", "turns": 2.5, "mood": 0}, "laghu": {"at": (2.95, -5.55), "face": (6.0, -8.0), "clip": "Wounded_Rest", "blend": 0, "hurt": True}}, [(2.6, "angada", {"armed": False}), (2.6, "mace", {"show": True})], fov=36, fx=[[2.65, "sound:hit1", -12, 0.8]])
s.shot(5.4, raw([4.6, 0.95, -7.3], [2.95, 0.62, -5.55], to=[4.4, 0.92, -7.0]), ("laghu", "I only wanted you to stop."), {"laghu": {"eyes": "angada", "clip": "Wounded_Talk"}}, heads=["laghu"])
s.shot(4.4, raw([5.6, 1.6, -7.6], [2.4, 1.0, -5.0], to=[5.4, 1.55, -7.3]), None, {"angada": {"at": (2.2, -4.95), "blend": 0.3, "face": "laghu", "clip": "Kneel_Down"}, "laghu": {"clip": "Wounded_Rest"}}, fov=38)
for q in s.d["shots"]:  # he is dead: not a finger of his moves
    q.setdefault("do", {}).setdefault("giant", {})["pose"] = ["Idle", 0.0, 0.0]
s.save()

# ---------------------------------------------------------------- give him to me: he comes along +z with the boy in his arms
s = Stage("ch5_give_him", "Chapter 5, 'Carrying him', its end: dusk in the ravine; Angada comes along +z with Laghu in his arms, Chapala and Hanuman run towards him.", {
    "angada": (None, 0, -3.4, (0, 9), {"clip": "Bear"}), "laghu": (None, 0, -3, (0, 9)), "chapala": (None, 0.35, 13.5, (0, 0)), "hanuman": (None, 1.7, 16.5, (0, 0))})
s.shot(5.0, raw([-0.95, 1.95, -5.2], [0.2, 1.4, 4.0], to=[-0.9, 1.9, -3.6]), None, {"laghu": {"in_arms": "angada", "clip": "Idle"}, "angada": {"walk": (0, -0.6), "over": 3.2, "soft": [0, 0.5], "clip": "Bear_Walk", "then": "Bear"}, "chapala": {"walk": (0.1, 2.4), "over": 4.0, "soft": [0, 0.8], "clip": "Jog_Fwd", "eyes": "laghu"}, "hanuman": {"walk": (1.5, 4.6), "over": 4.2, "soft": [0, 0.8], "clip": "Jog_Fwd", "eyes": "laghu"}}, fov=46)
s.shot(3.8, over("angada", "chapala", 1, back=1.35), ("chapala", "Did that thing get him?"), {"chapala": {"clip": "Talk_Ask", "face": "angada", "eyes": "laghu"}, "hanuman": {"face": "angada"}})
s.shot(4.2, on("angada", 14, 2.1), None, {"angada": {"clip": "Bear", "eyes": "laghu"}, "chapala": {"clip": "Idle"}}, [(2.4, "angada", {"eyes": "chapala"})])
s.shot(3.8, on("angada", 10, 1.9), ("angada", "No. It was me. I hit him."), {"angada": {"clip": "Bear", "eyes": "chapala"}})
s.shot(4.0, on("chapala", -18, 1.7), None, {"chapala": {"clip": "Idle", "eyes": "angada", "mood": 0.4}})
s.shot(5.0, on("chapala", -18, 1.6), ("chapala", "You said you wouldn't let anything happen to him."), {"chapala": {"clip": "Idle", "eyes": "angada", "mood": 0.7}})
s.shot(3.6, on("angada", 14, 1.8), None, {"angada": {"clip": "Bear", "eyes": None}})
s.shot(3.6, two("angada", "chapala", -1, 3.0), ("chapala", "Give him to me."), {"chapala": {"walk": (0.0, 0.5), "over": 1.8, "soft": [0.2, 0.4], "then": "Bear", "face": "angada", "eyes": "laghu"}})
s.shot(5.6, raw([-3.0, 1.75, 1.2], [0.1, 1.25, 1.6]), None, {"laghu": {"in_arms": "chapala"}, "angada": {"clip": "Bear", "eyes": "laghu"}, "chapala": {"at": (0.0, 0.9), "face": (0.4, 14), "blend": 0, "walk": (0.35, 6.4), "over": 5.6, "soft": [0.4, 0], "clip": "Bear_Walk", "then": "Bear_Walk", "eyes": None}, "hanuman": {"clip": "Idle", "eyes": "laghu"}}, [(3.4, "hanuman", {"eyes": "angada"})], fov=44)
s.shot(6.0, raw([0.75, 1.7, 1.9], [0, 1.25, -0.6], to=[0.9, 1.7, 2.6]), None, {"chapala": {"show": False}, "laghu": {"show": False}, "angada": {"clip": "Bear", "eyes": None}}, fov=36, heads=["angada"])
s.save()

# ---------------------------------------------------------------- the night after, and the rain that nobody called: the fire at [0, 0], the dark at [-5, -4]
CAMP = {"fire": ("prop:campfire", 0, 0, {}), "laghu": ("chapala", 1.35, 0.6, (0, 0), {"who": "laghu_lame", "clip": "Sit"}), "splint": ("thing:splint", 1.2, 0.4),
        "chapala": (None, 0.55, 1.45, (3, 6), {"clip": "Sit"}), "jambavan": (None, 1.5, -1.0, (0, 0), {"clip": "Sit"}), "bear": (None, 0.1, -1.75, (0, 0), {"clip": "Sit"}), "nila": (None, -1.0, 1.45, (0, 0), {"clip": "Sit"}), "angada": (None, -5.0, -4.0, (-9, -8), {"clip": "Sit"})}
s = Stage("ch5_night", "Chapter 5, 'The night after': the camp at the mouth of the ravine, flat 7 m; the fire and all who sit round it are the scene's. Angada sits at [-5, -4], outside the light.", {**CAMP, "hanuman": (None, -1.6, -1.2, (-5, -4))})
SP = {"splint": {"worn": ["laghu", "DEF-shin.R", 0, -0.18, 0, 0, 0]}}
s.shot(6.0, raw([-7.4, 1.7, -6.0], [0.0, 0.7, 0.0], to=[-7.0, 1.6, -5.6]), None, {**SP, "laghu": {"clip": "Sit"}}, fov=42, sky=["night", "clear"])
s.shot(5.2, raw([-0.6, 1.0, -0.9], [1.3, 0.55, 0.6]), None, {"laghu": {"clip": "Sit", "eyes": None}, "chapala": {"eyes": None}}, fov=42, heads=["laghu"])
s.shot(5.4, raw([-7.6, 1.2, -2.6], [-4.6, 0.95, -3.7], to=[-7.4, 1.2, -2.7]), None, {"hanuman": {"walk": (-4.35, -4.75), "over": 3.4, "soft": [0, 0.5], "then": "Idle", "face": (-9, -8)}}, [(3.8, "hanuman", {"clip": "Sit_Down"})], fov=40)
s.shot(3.8, raw([-6.7, 1.05, -5.3], [-5.0, 0.95, -4.0]), ("angada", "Will he walk again?"), {"hanuman": {"clip": "Sit"}, "angada": {"clip": "Sit_Low_Stay"}})
s.shot(5.8, raw([-6.2, 1.1, -5.9], [-4.4, 1.0, -4.7]), ("hanuman", "Yes. He will walk. But he will limp, Angada, for the rest of his life."), {"hanuman": {"clip": "Sit_Talk", "eyes": "angada"}})
s.shot(5.2, raw([-6.7, 1.05, -5.3], [-5.0, 0.95, -4.0], to=[-6.6, 1.05, -5.2]), None, {"angada": {"clip": "Sit_Low_Stay"}, "hanuman": {"clip": "Sit"}})
s.shot(3.0, raw([-6.7, 1.05, -5.3], [-5.0, 0.95, -4.0]), ("angada", "Say something."), {"angada": {"clip": "Sit"}})
s.shot(3.6, raw([-6.2, 1.1, -5.9], [-4.4, 1.0, -4.7]), ("hanuman", "What would you like me to say?"), {"hanuman": {"clip": "Sit_Hear", "eyes": "angada"}})
s.shot(3.6, raw([-6.7, 1.05, -5.3], [-5.0, 0.95, -4.0]), ("angada", "That it was an accident."), {"angada": {"clip": "Sit", "eyes": "hanuman"}})
s.shot(6.4, raw([-6.2, 1.1, -5.9], [-4.4, 1.0, -4.7], to=[-6.1, 1.1, -5.8]), ("hanuman", "You did not know that it was him. That is true. Is it enough for you?"), {"hanuman": {"clip": "Sit_Talk", "eyes": "angada"}})
s.shot(3.6, raw([-6.7, 1.05, -5.3], [-5.0, 0.95, -4.0]), ("angada", "No."), {"angada": {"clip": "Sit", "eyes": None}, "hanuman": {"clip": "Sit"}})
s.shot(5.8, raw([-6.2, 1.1, -5.9], [-4.4, 1.0, -4.7]), ("hanuman", "Then I will not say it. Come nearer to the fire. It is cold here."), {"hanuman": {"clip": "Sit_Talk", "eyes": "angada"}})
s.shot(3.2, raw([-6.7, 1.05, -5.3], [-5.0, 0.95, -4.0]), ("angada", "I'll stay here."), {"angada": {"clip": "Sit", "eyes": None}, "hanuman": {"clip": "Sit"}})
s.shot(5.0, raw([-0.4, 1.15, 0.9], [1.5, 0.95, -1.0]), None, {"jambavan": {"clip": "Sit_Talk", "eyes": "laghu"}}, [(1.4, "jambavan", {"clip": "Sit", "eyes": [0, 0.3, 0]})], heads=["jambavan"])
s.shot(6.6, raw([-7.6, 2.0, -7.0], [-1.8, 0.8, -1.6], to=[-8.2, 2.2, -7.6]), None, {"laghu": {"clip": "Sit"}, "hanuman": {"clip": "Sit"}, "angada": {"clip": "Sit_Low_Stay"}}, fov=44)
s.save()

sleeps = {"clip": "Idle", "fallen": 1}
s = Stage("ch5_varuna", "Chapter 5, 'Rain that nobody called': the same camp much later; all sleep. Rain falls only where Angada sits, at [-5, -4]. Varuna is a voice. The gift goes home; then the morning, and the ground is green.", {
    "embers": ("prop:embers", 0, 0, {}), "laghu": ("chapala", 1.75, 0.9, (3.4, 1.7), {"who": "laghu_lame", **sleeps}), "splint": ("thing:splint", 1.2, 0.4), "chapala": (None, 1.2, 2.6, (2.6, 5.0), sleeps), "jambavan": (None, 2.6, -1.4, (6, -3), sleeps), "hanuman": (None, -1.6, 0.8, (-4, 1.7), sleeps),
    "angada": (None, -5.0, -4.0, (-9, -8), {"clip": "Sit"}), "mace": ("thing:his_mace", -5.75, -3.3)})
face = raw([-6.75, 1.1, -5.15], [-5.0, 0.95, -4.0], to=[-6.65, 1.08, -5.05])
s.shot(6.4, raw([-8.4, 2.3, -8.2], [-3.2, 0.9, -2.6], to=[-8.1, 2.1, -7.9]), None, {**SP}, fov=44, sky=["night", "clear"], fx=[[0.1, "rain", [-5.0, 0, -4.0], 1.7]])
s.shot(5.4, raw([-6.5, 1.25, -5.2], [-5.25, 0.72, -4.25]), None, {"angada": {"clip": "Sit", "hands": {"R": [-5.42, 0.62, -4.32], "L": [-5.28, 0.60, -4.48]}}}, [(1.8, "angada", {"hands": {"R": [-5.36, 0.61, -4.38], "L": [-5.33, 0.58, -4.42]}}), (2.8, "angada", {"hands": {"R": [-5.40, 0.62, -4.34], "L": [-5.30, 0.59, -4.46]}}), (3.8, "angada", {"hands": {"R": [-5.36, 0.61, -4.38], "L": [-5.33, 0.58, -4.42]}})], fov=36)
s.shot(4.2, face, ("varuna", "I cannot wash that off."), {"angada": {"clip": "Sit"}})
s.shot(3.2, face, ("angada", "I know."), {"angada": {"clip": "Sit"}})
s.shot(8.0, raw([-7.2, 1.6, -3.0], [-5.0, 0.85, -4.0], to=[-7.1, 1.5, -3.05]), ("varuna", "I heard what you promised her. I heard you break it. I will not tell you that it is nothing."), {"angada": {"clip": "Sit", "hands": {}}})
s.shot(3.0, raw([-6.0, 0.55, -4.9], [-5.35, 0.12, -4.35]), None, None, fov=34, fx=[[1.2, "splash", [-5.5, 0.05, -4.5], 0.3]])
s.shot(5.8, face, ("angada", "Then take it back. You gave it to me so that I'd look after him."), {"angada": {"clip": "Sit", "eyes": [-5.0, 4.5, -4.2]}})
s.shot(3.4, face, ("varuna", "Yes."), {"angada": {"clip": "Sit", "eyes": "mace"}})
s.shot(5.6, raw([-7.4, 1.5, -4.4], [-5.5, 0.9, -3.6], till=[-5.3, 2.6, -3.4]), None, {"angada": {"clip": "Sit", "eyes": "mace"}}, fov=46, fx=[[0.6, "god:home", [-5.0, 5.0, -4.0], 1, "varuna"]])
s.shot(6.0, raw([-8.4, 2.1, -7.6], [-4.2, 0.95, -3.2], to=[-8.6, 2.2, -7.8]), ("varuna", "I will stay until it is morning. You need not say anything."), {"angada": {"clip": "Sit_Low_Stay", "eyes": None}}, fov=40)
s.shot(7.0, raw([-8.8, 3.0, -6.8], [0.0, 0.6, 0.6], to=[-8.3, 2.7, -6.2]), None, {"angada": {"clip": "Sit"}, "laghu": {"at": (1.35, 0.6), "fallen": 0, "blend": 0, "clip": "Sit", "face": (0, 0)}, "chapala": {"at": (0.75, 1.1), "fallen": 0, "blend": 0, "clip": "Sit", "face": "laghu", "eyes": "laghu"}}, fov=46, dark=True, sky=["first_light", "clear"], fx=[[0.0, "dry"], [0.6, "green", [0, 0, 0], 11]])
s.save()


s = Stage("ch5_first_rakshasas", "Chapter 5, the first rakshasas Angada meets on the way south (ours): he and Jambavan crouch in the dead river bed; 11 m farther on (+z) stands the last cistern, and they pour its water into the sand. Flat 4 m round the two.", {
    "angada": (None, 0.0, 0.0, (0, 9), {"clip": "Crouch_Idle"}), "jambavan": (None, -1.3, -0.5, (0, 9), {}),
    "one": ("runner", -1.6, 10.6, (0.6, 11.2), {"who": "r_warrior", "holds": "khadga"}), "two": ("runner", 1.9, 11.4, (0.4, 11.0), {"who": "r_brute", "size": 1.35, "clip": "Idle"}), "jar": ("prop:jar", 0.2, 10.4)})
s.shot(3.6, raw([-2.6, 1.9, -3.0], [-0.2, 1.3, 3.0], to=[-2.4, 1.8, -2.6]), ("jambavan", "Stay down. Look, there by the water."), {"jambavan": {"eyes": [0, 1, 10]}}, fov=40)
s.shot(5.0, raw([-0.6, 1.3, 6.6], [0.2, 1.4, 11.0], to=[-0.4, 1.3, 7.2]), None, {"one": {"clip": "Talk_1"}, "two": {"clip": "Idle"}}, fov=38, fx=[[1.0, "splash", [0.3, 0.1, 9.9], 1.0], [2.2, "splash", [0.4, 0.1, 9.8], 0.8]])
s.shot(4.2, on("angada", 26, 2.0), ("angada", "They're pouring it away. Those aren't hunters."), {"angada": {"eyes": [0, 1, 10]}})
s.shot(8.6, over("angada", "jambavan", 1, apart=26), [(0, "jambavan", "No. Those are rakshasas, like Vikata. The hunters at home fought for money, and they ran when it went badly."), (6.2, "jambavan", "These won't run.")], {"jambavan": {"clip": "Talk_2", "eyes": "angada"}})
s.shot(3.6, on("angada", 26, 2.0), ("angada", "Then Lanka can't be far."), {"angada": {"eyes": "jambavan"}, "jambavan": {"clip": "Idle"}})
s.shot(5.6, over("angada", "jambavan", 1, apart=26), ("jambavan", "Far enough. But we're going the right way, and somebody doesn't want us to."), {"jambavan": {"clip": "Talk_1", "eyes": "angada"}})
s.shot(3.0, raw([-2.6, 1.9, -3.0], [-0.2, 1.3, 3.0]), None, {"angada": {"clip": "Idle", "face": (0, 9)}, "jambavan": {"clip": "Idle"}}, fov=40)
s.save()
