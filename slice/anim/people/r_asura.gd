extends RefCounted
## The Asura of the dead forest: old as a hill, and lonely. Nothing in him hurries. He lifts his
## feet out of the ground as if they had roots, and every blow is a tree that falls.

const B := preload("res://slice/anim/brood.gd")
const LIFE := {"breath": 5.2, "deep": 2.6, "sway": 9.0, "wide": 0.034}


static func clips() -> Dictionary:
	var stand := {"hip": [-0.04, -0.10, -0.06], "hr": [-6, 12, -3], "cr": [-4, 28, -4], "look": [8, 14],
		"rh": [-0.42, -0.56, 0.24], "rw": [-0.16, -0.80, 0.55], "re": [-0.8, 0.0, -0.6], "lh": [0.42, -0.62, 0.20], "le": [0.8, 0.0, -0.6], "op": [0.0, 0.7],
		"rf": [-0.24, -0.04, -28], "lf": [0.25, 0.08, 30], "rk": [-0.5, 0, 1], "lk": [0.5, 0, 1]}
	var ready := {"hip": [0.0, -0.19, -0.04], "hr": [-14, 16, 2], "cr": [-8, 26, 2], "look": [0, 0],
		"rh": [-0.52, -0.46, 0.22], "rw": [-0.45, -0.35, 0.82], "re": [-0.8, -0.2, -0.6], "lh": [0.50, -0.34, 0.40], "le": [0.8, -0.4, -0.3], "la": [0.1, 0.0, 1.0, -0.4, -0.9, 0.0, 0.7], "op": [0.0, 0.8],
		"lf": [0.27, 0.22, 24], "rf": [-0.28, -0.16, -38], "lk": [0.6, 0, 1], "rk": [-0.6, 0, 1]}
	var tread := {"pace": 1.55, "round": 1.62, "carry": 0.62, "wide": 0.20, "out": 24.0, "lift": 0.24, "kick": 8.0, "strike": 2.0, "push": 24.0, "low": 0.12, "bob": 0.045, "roll": 0.090, "twist": 12.0, "chest": 13.0, "tilt": 7.0, "lean": 12.0, "bend": 22.0, "nod": 2.0, "sway": [0.12, 0.26, 0.10], "late": 0.12}
	return B.boss({"stand": stand, "ready": ready, "heavy": 1.0, "guard": 3.4, "walk": tread, "walk_as": ready, "run": B.over(tread, {"pace": 3.2, "round": 1.05, "carry": 0.46, "lean": 22.0}),
		"swings": {"turn": 1.0, "high": -0.10, "step": 0.22, "sink": 0.04, "snap": 0.23, "follow": 0.24, "stay": 0.50, "lead": 0.12, "at": 0.6}, "kneel": {"look": [0, 46], "rw": [-0.1, -0.9, 0.3, 1.0]}})
