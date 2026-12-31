"""The end of The First Lamp of Harvest: the fires that answer from hill to hill (slice/extras/answering_fires.gd lights them)."""
from stage import *

HILL = [40, 72, 223]  # Rishyamukha, seen from here
s = Stage("ch1_lights", "Chapter 1, 'Fires on the hills': the far rim of the lamp hill by night, flat 4 m, the valley and the hills at +z.", {
    "angada": (None, -0.55, 2.2, (6, 60)), "dadhimukha": ("runner", 0.95, 1.9, (12, 60), {"who": "dadhimukha"})})
s.shot(7.6, raw([-2.6, 2.7, -4.4], [6.0, 5.6, 40.0], to=[-2.3, 2.6, -3.6]), None, None, fov=50)
s.shot(6.4, raw([-1.5, 2.15, -0.1], HILL, to=[-1.4, 2.15, 0.1]), None, None, [(3.0, "says", "Angada", "There's a light on my uncle's hill.")], fov=30)
s.shot(3.8, over("angada", "dadhimukha", 1), ("dadhimukha", "There's one every year."), {"dadhimukha": {"face": "angada", "clip": "Talk_1"}, "angada": {"face": "dadhimukha"}})
s.shot(3.6, over("dadhimukha", "angada", -1), ("angada", "Does my father know?"), {"angada": {"clip": "Talk_1"}, "dadhimukha": {"clip": "Idle"}})
s.shot(6.4, over("angada", "dadhimukha", 1), ("dadhimukha", "He's seen it. He's never said a word about it."), {"dadhimukha": {"clip": "Talk_2"}, "angada": {"clip": "Idle"}})
s.shot(6.0, raw([0.4, 2.3, -2.6], [30.0, 40.0, 223.0], to=[0.35, 2.5, -3.6]), None, {"angada": {"face": (12, 60), "clip": "Idle"}, "dadhimukha": {"face": (12, 60), "clip": "Idle"}}, fov=44)
s.save()
