extends RefCounted
## Shuka, whom the curse pulls apart: every movement begins as one thing and ends as another. He
## leans on the staff, starts at nothing, holds his side; a proud man still shows now and then.

const B := preload("res://slice/anim/brood.gd")
const LIFE := {"breath": 2.2, "deep": 1.5, "sway": 4.4, "wide": 0.024}


static func clips() -> Dictionary:
	var stand := {"hip": [-0.04, -0.12, -0.03], "hr": [-8, 10, -4], "cr": [-6, 26, 6], "look": [10, 14],
		"rh": [-0.36, -0.12, 0.40], "rw": [0.02, 1.0, 0.0, 1.0], "re": [-0.8, -0.7, 0.0], "lh": [0.08, -0.38, 0.24], "le": [1.0, -0.1, 0.1], "la": [-0.9, 0.1, 0.3, 0.0, 0.1, -1.0, 0.9], "op": [0.0, 0.5],
		"rf": [-0.12, 0.10, -14], "lf": [0.15, -0.08, 30], "rk": [-0.2, 0, 1], "lk": [0.35, 0, 1]}
	var ready := {"hip": [0.02, -0.20, -0.05], "hr": [-26, 12, 2], "cr": [-12, 22, 6], "look": [0, 0],
		"rh": [-0.36, -0.18, 0.18], "rw": [0.30, 0.55, 0.80], "on": [1.0, 0.40], "re": [-0.8, -0.5, -0.3], "le": [0.8, -0.6, 0.0],
		"lf": [0.15, 0.24, 8], "rf": [-0.19, -0.22, -44, 0, 12], "lk": [0.3, 0, 1], "rk": [-0.5, 0, 1]}
	return B.boss({"stand": stand, "ready": ready, "heavy": 0.2, "guard": 1.9, "wait": 5.0, "daze": 1.2,
		"guard_moves": [[0.55, {"cr": [-10, 26, 2], "hip": [0.0, -0.22, -0.04]}], [0.95, {"cr": [-12, 22, 6]}], [1.04, {"cr": [-2, 16, 14], "look": [-16, 10], "rh": [-0.32, -0.14, 0.20]}], [1.20, {"cr": [-18, 28, 0], "look": [10, -4]}]],
		"wait_moves": [[1.6, {"cr": [-6, 30, 8], "look": [12, 24]}], [1.72, {"cr": [6, 20, 0], "look": [-22, 4]}], [3.0, {"cr": [4, 6, 0], "look": [-14, -6], "hip": [-0.02, -0.06, 0]}], [3.7, {"cr": [2, 8, 0], "look": [-10, -4], "hip": [-0.02, -0.06, 0]}]],
		"walk": {"pace": 1.6, "round": 1.0, "carry": 0.64, "limp": 0.045, "wide": 0.08, "out": 8.0, "lift": 0.06, "low": 0.11, "roll": 0.03, "lean": 12.0, "bend": 18.0, "nod": 2.0, "sway": [0.04, 0.03, 0.05]}, "walk_as": ready, "run": {"pace": 4.0, "round": 0.62, "lean": 20.0},
		"side": {"pace": 1.7, "round": 0.58, "lift": 0.04},
		"swings": {"turn": 1.2, "two": 0.30, "step": 0.34, "sink": 0.04, "snap": 0.14, "follow": 0.18, "stay": 0.22, "lead": 0.08}, "kneel": {"cr": [8, 34, -8], "look": [0, 48], "lh": [0.06, -0.36, 0.26], "la": [-0.9, 0.1, 0.3, 0.0, 0.1, -1.0, 0.9]}})
