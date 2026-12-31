"""Fire in the Sacred Grove, how it ends: the same evening Angada shows his father the seal.
OURS (approved 31 December): Valmiki's Ramayana has no such talk. It lets the player know Vali while he lives. His own two
sayings come back when he dies ("If somebody can move you ...", "Come and sit with me for a minute").
SOURCE for "Ravana is my sworn brother": Valmiki's Ramayana, Uttara Kanda 34: Vali carries Ravana under his arm to the four seas, and they swear friendship before a fire."""
from stage import *

V, A = "vali", "angada"
s = Stage("seal_evening", "Chapter 2, Fire in the Sacred Grove, the end: 'That's Shuka's seal'. The same evening, in the king's hall, a room of its own. Ours.", {
    V: ("king", -0.5, 6.6, (-0.5, -20), {"clip": "Bench", "size": 1.07}), "bench": ("thing:bench", 0, 6.84, (0, -20)),
    A: ("runner", 0.2, -3.4, (0.2, 10)), "seal": ("thing:seal", 0, 0, {"hidden": True})}, set="kings_hall")
HELD = {"show": True, "size": 1.8, "in_hands": [A, "L", 0, 0.045, 0]}
HIS = {"show": True, "size": 1.8, "in_hands": [V, "R", 0, 0.045, 0]}
vali = lambda deg=-24, dist=1.75: on(V, deg, dist, up=-0.24, high=-0.12)
# he comes up the long hall; his father waits on the bench below the throne
s.shot(6.6, raw([1.9, 1.75, 9.0], [-0.15, 1.1, 3.0], to=[1.7, 1.65, 8.7]), [(2.6, V, "You drove them out of the grove on your own.")], {V: {"clip": "Bench", "eyes": A}, A: {"at": (0.1, -0.6), "walk": (-0.35, 4.75), "speed": 1.25, "face": V, "soft": [0, 0.5]}}, fov=42)
s.shot(4.8, vali(), (V, "I was a good deal older before I did anything like that."), {V: {"clip": "Bench_Talk", "blend": 0, "eyes": A}, A: {"face": V}})
s.shot(5.4, raw([1.2, 1.75, 4.95], [-0.42, 0.98, 5.85], to=[1.1, 1.7, 5.0]), (A, "Father, look at this. Their leader had it on him."), {A: {"at": (-0.42, 5.2), "face": V, "clip": "Give_Out", "blend": 0}, V: {"clip": "Bench"}, "seal": HELD})
s.shot(5.6, raw([0.55, 1.55, 4.4], [-0.5, 0.86, 6.5], to=[0.5, 1.5, 4.6]), (V, "That's Shuka's seal. Somebody must have stolen it."), {A: {"at": (-0.75, 4.7), "clip": "Idle", "blend": 0}, V: {"clip": "Bench_Talk", "eyes": "seal", "blend": 0}, "seal": HIS})
s.shot(7.4, over(V, A, 1), (A, "Laghu saw Ravana fly over the grove. He had a woman with him, and she was calling for help."), {A: {"at": (-0.2, 5.1), "clip": "Talk_1", "blend": 0}, V: {"clip": "Bench"}})
s.shot(4.8, vali(-26, 1.65), (V, "A small boy in a tree, with smoke all round him."), {V: {"clip": "Bench_Talk", "blend": 0, "eyes": A}, A: {"clip": "Idle"}})
s.shot(6.4, vali(30, 1.75), (V, "Ravana is my sworn brother, Angada. He wouldn't burn my forest."), {V: {"clip": "Bench_Talk", "blend": 0}})
s.shot(3.8, on(A, 24, 1.6), (A, "Sugriva is your brother too."), {A: {"clip": "Hall_Wait", "blend": 0}, V: {"clip": "Bench"}})
# he gets up, and it is no longer a talk
s.shot(5.0, raw([1.75, 1.35, 4.5], [-0.45, 1.35, 6.3], to=[1.6, 1.4, 4.6], till=[-0.45, 1.6, 6.2]), [(1.7, V, "Sugriva was always a traitor.")], {V: {"clip": "Bench_Up", "blend": 0, "eyes": A}, "seal": {"in_hands": None, "from": [-0.02, 0.455, 6.74], "show": True}, A: {"at": (-0.35, 4.75), "clip": "Idle", "blend": 0}}, fov=38)
s.shot(5.0, on(V, -24, 2.0, up=-0.4, high=-0.2), (V, "If you want to know who hates us, look up at his hill."), {V: {"clip": "Hall_Stubborn", "blend": 0, "eyes": A}})
# and then he is a father again
P, Q = (-0.4, 5.45), (-0.4, 4.55)
s.shot(6.0, raw([2.9, 1.25, 5.3], [-0.4, 1.0, 5.0], to=[2.6, 1.2, 5.25]), [(1.5, V, "Now put your feet apart, and bend your knees a bit.")], {V: {"walk": P, "speed": 0.95, "face": A}, A: {"at": Q, "face": V, "clip": "Idle", "blend": 0}}, [(3.4, A, {"clip": "Still_Set", "blend": 0.2})], fov=36)
s.shot(3.4, raw([-4.1, 1.3, 4.4], [-0.4, 1.2, 4.95], to=[-3.9, 1.3, 4.4]), None, {V: {"at": P, "clip": "Push_Son", "blend": 0, "face": A}, A: {"at": Q, "clip": "Still", "blend": 0}}, [(0.5, A, {"clip": "Moved", "blend": 0.05})], fov=40)
s.shot(4.6, over(A, V, -1, back=1.2), (V, "If somebody can move you, you've already lost."), {V: {"clip": "Idle", "blend": 0, "eyes": A}, A: {"clip": "Idle", "blend": 0, "at": (-0.4, 4.35)}})
s.shot(3.4, over(V, A, 1), (A, "You never let me win."), {A: {"clip": "Hall_Wait", "blend": 0}})
s.shot(3.8, over(A, V, -1, back=1.0), (V, "One day I won't have to."), {V: {"clip": "Idle", "blend": 0, "eyes": A}, A: {"clip": "Idle", "blend": 0}})
s.shot(7.0, raw([2.5, 1.3, 3.9], [-0.1, 1.0, 6.0], to=[2.3, 1.2, 4.0], till=[0.0, 0.9, 6.3]), [(2.9, V, "Come and sit with me for a minute.")], {V: {"at": (-0.5, 6.2), "face": (-0.5, -20), "clip": "Idle", "blend": 0, "walk": (-0.5, 6.6), "speed": 0.5, "soft": [0, 0.5]}, A: {"at": (0.35, 4.3), "face": V, "clip": "Idle", "blend": 0}},
       [(1.1, V, {"clip": "Bench_Down", "eyes": A}), (4.7, V, {"eyes": None}), (4.9, A, {"walk": (0.5, 5.7), "speed": 1.0, "soft": [0.4, 0]})], fov=40)
s.shot(8.0, raw([0.25, 1.75, 9.4], [0.0, 1.15, 3.0], to=[0.2, 1.7, 9.9]), None, {V: {"at": (-0.5, 6.6), "face": (-0.5, -20), "clip": "Bench", "blend": 0, "eyes": None}, A: {"at": (0.5, 6.6), "face": (0.5, -20), "clip": "Bench_Down", "blend": 0, "eyes": None}}, [(3.4, V, {"eyes": A}), (5.8, V, {"eyes": None})], fov=40)
s.save()
