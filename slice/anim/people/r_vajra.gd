extends RefCounted
## Vajradamshtra, Diamond Tusk: he fights to be looked at. The sword draws rings in the air while
## he waits, he laughs with his whole back, and he bows to nobody.

const B := preload("res://slice/anim/brood.gd")
const LIFE := {"breath": 3.0, "deep": 1.4, "sway": 5.0, "wide": 0.018}


static func clips() -> Dictionary:
	var stand := {"hip": [0.05, -0.05, -0.02], "hr": [12, -3, 4], "cr": [-10, -8, -5], "look": [-6, -6],
		"rh": [-0.26, -0.20, 0.28], "rw": [-0.10, 0.62, -0.78], "re": [-0.9, -0.6, 0.1], "lh": [0.27, -0.42, 0.12], "le": [1.0, 0.0, -0.2], "la": [-0.7, -0.6, 0.2, -0.6, 0.6, -0.4, 0.8], "op": [0.0, 0.3],
		"rf": [-0.20, 0.12, -26], "lf": [0.20, -0.03, 32], "rk": [-0.35, 0, 1], "lk": [0.35, 0, 1]}
	# the sword high beside the head, its point forward, the left hand asks him to come
	var ready := {"hip": [0.0, -0.18, -0.03], "hr": [-32, 4, 0], "cr": [-12, 2, 0], "look": [0, 0],
		"rh": [-0.36, 0.16, 0.06], "rw": [0.10, -0.04, 1.0, 1.0], "re": [-1.0, 0.1, -0.2], "lh": [0.22, -0.14, 0.52], "le": [0.8, -0.6, 0.0], "la": [0.1, 0.4, 0.9, 0.1, 0.9, -0.4, 0.9], "op": [0.0, 0.6],
		"lf": [0.19, 0.28, 4], "rf": [-0.22, -0.22, -52], "lk": [0.25, 0, 1], "rk": [-0.6, 0, 1]}
	var strut := {"pace": 1.75, "round": 1.06, "carry": 0.60, "wide": 0.12, "out": 20.0, "lift": 0.11, "low": 0.05, "bob": 0.024, "roll": 0.045, "twist": 11.0, "chest": 13.0, "tilt": 5.0, "lean": 0.0, "bend": -6.0, "nod": -4.0, "sway": [0.03, 0.20, 0.03]}
	var ring := []
	for i in 6:
		var u := (i + 1) / 7.0 * TAU
		ring.append([(i + 1) / 7.0 * 1.6, {"rh": [-0.36 + sin(u) * 0.02, 0.16 + cos(u) * 0.02 - 0.02, 0.06], "rw": [0.10 + sin(u) * 0.26, -0.04 + (1.0 - cos(u)) * 0.20, 1.0, 1.0], "op": [0.0, 0.6 if i < 3 else 0.15]}])
	var c: Dictionary = B.boss({"stand": stand, "ready": ready, "heavy": 0.6, "guard": 1.6, "guard_moves": ring, "walk": strut, "walk_as": stand, "run": {"pace": 4.2, "round": 0.70, "lean": 14.0},
		"swings": {"turn": 1.15, "high": 0.04, "step": 0.34, "snap": 0.15, "follow": 0.15, "stay": 0.32, "lead": 0.06, "off": {"end": {"lh": [0.54, 0.04, -0.12], "op": [0, 1]}, "back": {"lh": [0.50, 0.0, 0.10], "op": [0, 1]}}}})
	# he laughs: the head goes back, and the ribs shake
	var out := {"hip": [0.02, -0.08, 0.03], "hr": [0, -7, 0], "cr": [0, -20, 0], "look": [0, -22], "rh": [-0.56, -0.06, 0.06], "rw": [-0.75, 0.6, 0.2], "lh": [0.30, -0.40, 0.14], "le": [1.0, 0.0, -0.2], "la": [-0.7, -0.6, 0.2, -0.6, 0.6, -0.4, 0.8], "op": [0, 0.4], "re": [-0.8, -0.5, -0.4]}
	var laugh := [[0.30, {"hip": [0.0, -0.22, -0.02], "cr": [0, 14, 0], "look": [0, 14], "rh": [-0.30, -0.16, 0.32], "rw": [-0.2, 0.9, 0.3]}], [0.62, out]]
	for i in 5:
		laugh.append([0.76 + i * 0.16, B.over(out, {"cr": [0, -20.0 + (7.0 if i % 2 == 0 else 0.0), 0], "look": [i * 2.0, -22.0 + (6.0 if i % 2 == 0 else 0.0)], "hip": [0.02, -0.08 - (0.015 if i % 2 == 0 else 0.0), 0.03]})])
	c["Boss_Roar"] = B.little(ready, 1.90, laugh)
	c["Boss_Roar"].hit = 0.62
	return c
