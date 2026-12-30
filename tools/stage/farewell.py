"""Farewell to Vali: he lies on the pyre (no words), and the plate."""
from stage import *

s = Stage("the_pyre", "Chapter 2, Farewell to Vali. No words. The middle is the pyre of slice/extras/kings_pyre.gd, which brings the people who stand at -z; Angada comes from +x.", {"angada": (None, 5.4, 1.6, (0, 0))})
s.shot(6.2, raw([6.6, 1.9, 4.6], [0, 0.85, -0.8], to=[5.6, 1.7, 4.1]), None, {"angada": {"walk": (3.9, 0.9), "speed": 0.75, "face": (0, 0), "soft": [0, 0.5]}}, fov=40)
s.shot(5.4, raw([1.9, 2.0, 1.6], [0.25, 1.05, 0.0], to=[1.45, 1.95, 1.5]), None, None, fov=34)
s.shot(5.2, raw([0.6, 1.65, -3.4], [-1.1, 1.42, -6.8], to=[0.3, 1.62, -3.7]), None, None, fov=38)
s.shot(5.0, on("angada", 28, 2.0), None, {"angada": {"clip": "Idle", "eyes": [0, 1.0, 0]}}, [(2.2, "angada", {"clip": "Bow_Head", "eyes": None})])
s.save()

T, A = "tara", "angada"
s = Stage("the_plate", "Chapter 2, Farewell to Vali, 'The plate'. Flat 8 x 8 m at the top of the river steps, the river towards +z; Tara comes from -x, Angada goes away to +x. The first rain begins.", {
    A: (None, 0.45, 0, (0.3, 20), {"clip": "Sit_Low_Stay"}), T: (None, -4.2, -1.7, (0, 0)), "plate": ("thing:plate", 0, 0, {"hidden": True})})
s.shot(5.6, raw([2.9, 1.35, 2.7], [-0.9, 0.95, -0.4], to=[2.6, 1.3, 2.5]), None, {T: {"walk": (-0.75, 0.0), "speed": 0.95, "face": (0.2, 12), "soft": [0, 0.5]}, "plate": {"show": True, "in_hands": [T, "both"]}}, fov=40)
s.shot(5.4, raw([1.5, 1.15, 2.4], [-0.15, 1.05, 0], to=[1.4, 1.12, 2.25]), [(0.3, T, "Your uncle sent you some dinner."), (3.4, A, "I'm not hungry.")], {T: {"face": A, "clip": "Hold"}, A: {"eyes": T, "clip": "Sit"}}, [(3.2, A, {"eyes": None})], fov=38)
s.shot(5.6, raw([0.9, 1.0, 1.6], [-0.7, 1.5, 0], to=[0.85, 1.0, 1.5]), [(0.2, T, "He didn't know what you like, so he sent some of everything.")], {T: {"clip": "Hold"}})
s.shot(4.0, raw([-0.9, 1.0, 1.55], [0.43, 0.88, 0], to=[-0.8, 1.0, 1.5]), [(0.4, A, "Then he can have it back.")], {A: {"clip": "Sit", "eyes": None}})
s.shot(4.6, raw([1.7, 0.95, 2.5], [-0.15, 0.55, 0.1], to=[1.6, 0.92, 2.4]), None, {T: {"face": (-0.6, 20), "clip": "Sit_Down", "blend": 0.3}, "plate": {"in_hands": None, "from": [-0.15, 0, 0.36], "show": True}}, fov=38)
s.shot(7.4, raw([0.75, 0.95, 1.7], [-0.72, 0.85, 0], to=[0.7, 0.95, 1.6]), [(0.3, T, "They're going to crown him tomorrow. And you'll be crown prince."), (4.7, T, "Rama asked for that.")], {T: {"clip": "Sit_Talk", "eyes": A, "blend": 0}})
s.shot(5.2, raw([-0.95, 1.0, 1.6], [0.43, 0.88, 0], to=[-0.9, 1.0, 1.52]), [(0.4, A, "He kills my father, and then he gives me a title?")], {A: {"clip": "Sit", "eyes": T}, T: {"clip": "Sit"}})
s.shot(8.0, raw([0.75, 0.95, 1.7], [-0.72, 0.85, 0], to=[0.68, 0.95, 1.55]), [(0.4, T, "I think he's trying to keep you safe. A new king doesn't always let the old king's son live.")], {T: {"clip": "Sit_Talk"}})
s.shot(3.4, raw([-0.95, 1.0, 1.55], [0.43, 0.88, 0]), [(0.5, A, "And what about you?")], {A: {"clip": "Sit", "eyes": T}, T: {"clip": "Sit"}})
s.shot(7.2, raw([0.7, 0.95, 1.6], [-0.72, 0.85, 0], to=[0.6, 0.93, 1.45]), [(0.8, T, "I'm staying in the palace, with Sugriva."), (4.1, T, "Please don't ask me about it tonight.")], {T: {"clip": "Sit", "eyes": None}}, [(3.9, T, {"clip": "Sit_Hear", "eyes": A})])
s.shot(6.4, raw([0.2, 1.7, -3.6], [-0.1, 0.6, 5.0], to=[0.2, 1.65, -3.3]), None, {A: {"clip": "Sit_Low_Stay", "eyes": None}, T: {"clip": "Sit_Low_Stay", "eyes": None}}, fov=40, sky=["evening", "rain", 5.0])
s.shot(6.6, raw([-2.5, 1.3, 2.9], [0.4, 0.95, 0.0], to=[-2.4, 1.3, 2.8]), None, {A: {"clip": "Sit_Up"}}, [(2.0, A, {"face": (9, -3), "turns": 2.2}), (2.8, A, {"walk": (5.2, -1.6), "speed": 1.15, "soft": [0.4, 0]})], fov=40)
s.shot(6.0, raw([0.9, 0.62, 1.75], [-0.3, 0.3, 0.2], to=[0.75, 0.55, 1.5]), None, {A: {"show": False}, T: {"clip": "Sit_Low_Stay"}}, fov=34)
s.save()
