extends RefCounted
## Vikarala, the Breaker of Gates: everything he does begins with the shoulder. He carries his head
## low between them like a ram, and the club goes where he has already gone.

const B := preload("res://slice/anim/brood.gd")
const LIFE := {"breath": 2.9, "deep": 2.2, "sway": 6.0, "wide": 0.024}


static func clips() -> Dictionary:
	var stand := {"hip": [0.02, -0.09, -0.04], "hr": [18, 10, 3], "cr": [10, 20, 0], "look": [-6, 0],
		"rh": [-0.30, 0.02, 0.22], "rw": [-0.30, 0.45, -0.85], "re": [-0.9, -0.5, 0.2], "lh": [0.46, -0.50, 0.20], "le": [0.9, 0.0, -0.5], "op": [0.0, 0.3],
		"rf": [-0.26, 0.08, -30], "lf": [0.26, -0.06, 38], "rk": [-0.5, 0, 1], "lk": [0.5, 0, 1]}
	# the left shoulder at his man, the club behind him
	var ready := {"hip": [0.0, -0.26, 0.04], "hr": [-44, 20, 0], "cr": [-16, 24, -6], "look": [0, -4],
		"rh": [-0.50, -0.30, -0.04], "rw": [-0.55, 0.40, -0.72], "re": [-0.8, -0.3, -0.6], "lh": [0.34, -0.14, 0.40], "le": [0.9, -0.3, 0.3], "la": [-0.4, 0.8, 0.3, -0.6, -0.4, -0.2, 0.7], "op": [0.0, 0.0],
		"lf": [0.24, 0.34, 6], "rf": [-0.27, -0.24, -58], "lk": [0.35, 0, 1], "rk": [-0.8, 0, 1]}
	var tread := {"pace": 1.8, "round": 1.18, "carry": 0.58, "wide": 0.19, "out": 22.0, "lift": 0.14, "low": 0.13, "bob": 0.035, "roll": 0.065, "twist": 14.0, "chest": 16.0, "tilt": 6.0, "lean": 18.0, "bend": 18.0, "nod": -6.0, "sway": [0.06, 0.24, 0.06], "late": 0.09}
	return B.boss({"stand": stand, "ready": ready, "heavy": 0.9, "guard": 2.4, "walk": tread, "walk_as": B.over(ready, {"hr": [0, 0, 0], "cr": [0, 0, 0]}),
		"run": {"pace": 4.0, "round": 0.84, "lean": 26.0, "bend": 14.0, "wide": 0.18}, "swings": {"turn": 1.15, "high": -0.06, "step": 0.32, "sink": 0.08, "snap": 0.20, "follow": 0.18, "stay": 0.40, "lead": 0.09}, "kneel": {"rw": [-0.10, -0.9, 0.3, 1.0]}})
