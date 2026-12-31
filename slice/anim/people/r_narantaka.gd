extends RefCounted
## Narantaka, the lancer: a rider also on foot. Long legs a little apart, the back straight; the
## lance goes first, and he goes where it goes.

const B := preload("res://slice/anim/brood.gd")
const SHARES := ["Bench"] ## in the saddle (tools/stage/ch10_road.py)
const LIFE := {"breath": 3.2, "deep": 1.1, "sway": 6.4, "wide": 0.012}


static func clips() -> Dictionary:
	var stand := {"hip": [0.0, -0.05, 0.0], "hr": [8, -2, 0], "cr": [2, -4, 0], "look": [-6, -3],
		"rh": [-0.42, -0.10, 0.24], "rw": [-0.05, 1.0, 0.05, 1.0], "re": [-0.8, -0.7, -0.1], "lh": [0.30, -0.36, 0.14], "le": [1.0, 0.0, -0.3], "la": [-0.6, -0.7, 0.2, -0.6, 0.5, -0.4, 0.7], "op": [0.0, 0.3],
		"rf": [-0.21, 0.02, -24], "lf": [0.21, 0.02, 24], "rk": [-0.5, 0, 1], "lk": [0.5, 0, 1]}
	# the lance high in both hands, over the shoulder, its point down at him
	var ready := {"hip": [0.0, -0.19, -0.04], "hr": [-40, 6, 0], "cr": [-14, 4, 0], "look": [0, 2],
		"rh": [-0.32, 0.14, -0.04], "rw": [0.05, -0.12, 1.0, 1.0], "on": [1.0, 0.50], "re": [-1.0, 0.1, -0.3], "le": [0.7, -0.7, 0.1],
		"lf": [0.16, 0.32, 2], "rf": [-0.21, -0.24, -58], "lk": [0.2, 0, 1], "rk": [-0.7, 0, 1]}
	var low := B.over(ready, {"hr": [-10, 0, 0], "cr": [-6, 0, 0], "rh": [-0.40, -0.40, 0.06], "rw": [0.02, 0.05, 1.0, 1.0], "on": [0.0, 0.5], "lh": [0.34, -0.34, 0.26], "re": [-0.7, -0.4, -0.7]})
	var c: Dictionary = B.boss({"stand": stand, "ready": ready, "heavy": 0.5, "guard": 1.9, "walk_as": low, "run_as": low, "walk": {"pace": 1.8, "round": 1.02, "carry": 0.60, "wide": 0.12, "out": 14.0, "roll": 0.030, "lean": 6.0, "bend": 2.0, "low": 0.06, "sway": [0.05, 0.16, 0.02]},
		"run": {"pace": 4.6, "round": 0.66, "lean": 20.0, "sway": [0.04, 0.20, 0.02]}, "swings": {"turn": 1.0, "step": 0.40, "snap": 0.16, "follow": 0.17, "stay": 0.30, "lead": 0.06}})
	# the great thrust, all of him in one line
	c["Boss_Hew"] = B.blow(ready, 1.0,
		{"hip": [-0.03, -0.26, -0.20], "hr": [-56, 4, 4], "cr": [-24, 2, 2], "look": [0, 2], "rh": [-0.34, 0.14, -0.26], "rw": [0.03, -0.06, 1.0, 1.0], "on": [1.0, 0.46], "lf": [0.16, 0.24, 0, 0, 0]},
		{"lf": [0.16, 0.56, 2, 0.08, -8], "hip": [0.0, -0.24, 0.04]},
		{"hip": [0.02, -0.38, 0.28], "hr": [-4, 24, -2], "cr": [8, 20, -2], "look": [0, 2], "rh": [-0.12, -0.02, 0.56], "rw": [0.0, -0.08, 1.0, 1.0], "on": [1.0, 0.30], "lf": [0.16, 0.70, 4], "rf": [-0.21, -0.24, -40, 0, 50]},
		{"hip": [0.02, -0.40, 0.31], "hr": [2, 26, -2], "cr": [14, 22, -2], "rh": [-0.08, 0.0, 0.60]}, {"swing": 0.14, "follow": 0.10, "stay": 0.42, "lead": 0.05})
	return c
