extends RefCounted
## The Ten-Faced Guard: one body and ten wills. Whichever face looks at you decides, and then
## another does; the shoulders follow late, as if they had to be asked.

const B := preload("res://slice/anim/brood.gd")
const LIFE := {"breath": 3.4, "deep": 1.6, "sway": 5.8, "wide": 0.016}


static func clips() -> Dictionary:
	var stand := {"hip": [0.0, -0.06, 0.0], "hr": [0, 2, 0], "cr": [0, -2, 0], "look": [0, 0],
		"rh": [-0.42, -0.50, 0.14], "rw": [-0.30, -0.60, 0.74], "re": [-0.8, 0.0, -0.6], "lh": [0.42, -0.48, 0.16], "le": [0.8, 0.0, -0.6], "op": [0.0, 0.5],
		"rf": [-0.24, 0.0, -28], "lf": [0.24, 0.0, 28], "rk": [-0.45, 0, 1], "lk": [0.45, 0, 1]}
	var ready := {"hip": [0.0, -0.20, 0.0], "hr": [-10, 8, 0], "cr": [-6, 6, 0], "look": [0, 0],
		"rh": [-0.52, -0.16, 0.24], "rw": [-0.50, 0.72, 0.48], "re": [-0.8, -0.5, -0.4], "lh": [0.48, -0.06, 0.36], "le": [0.8, -0.6, -0.2], "la": [0.3, 0.8, 0.5, -0.2, -0.5, 0.8, 0.8], "op": [0.0, 0.8],
		"lf": [0.26, 0.18, 18], "rf": [-0.27, -0.14, -36], "lk": [0.5, 0, 1], "rk": [-0.6, 0, 1]}
	# one face after the other: the head is there at once, the chest comes after
	var faces := [[0.70, {"look": [0, 0]}], [0.78, {"look": [-34, -4]}], [1.05, {"cr": [-16, 6, 3]}], [1.55, {"look": [-34, -4], "cr": [-16, 6, 3]}], [1.63, {"look": [30, 6]}], [1.95, {"cr": [10, 8, -3]}], [2.30, {"look": [30, 6], "cr": [10, 8, -3]}], [2.38, {"look": [0, -6]}], [2.75, {"cr": [-6, 6, 0]}]]
	var c: Dictionary = B.boss({"stand": stand, "ready": ready, "heavy": 0.85, "guard": 3.0, "guard_moves": faces, "wait": 3.0, "wait_moves": faces.map(func(m): return [m[0], {"look": m[1].look} if m[1].has("look") else {}]), "walk": {"pace": 1.8, "round": 1.12, "carry": 0.60, "wide": 0.17, "out": 20.0, "lift": 0.12, "low": 0.10, "roll": 0.045, "twist": 8.0, "chest": 7.0, "lean": 8.0, "bend": 6.0, "sway": [0.05, 0.14, 0.04]}, "walk_as": ready, "run": {"pace": 4.0, "round": 0.78, "lean": 16.0, "wide": 0.16},
		"swings": {"turn": 1.0, "high": 0.02, "step": 0.30, "sink": 0.02, "snap": 0.15, "follow": 0.15, "stay": 0.34, "lead": 0.05}})
	return c
