extends RefCounted
## Hema's Golden Guardian: not alive, but made, and made well. It has no breath. Each movement ends
## before the next begins; the head turns first, alone, and the body follows it.

const B := preload("res://slice/anim/brood.gd")
const LIFE := {}


static func clips() -> Dictionary:
	# as it has stood for an age: the sword upright before it, both hands on the hilt
	var stand := {"hip": [0.0, -0.03, 0.0], "hr": [0, 0, 0], "cr": [0, -3, 0], "look": [0, 2],
		"rh": [-0.03, -0.32, 0.40], "rw": [0.0, 1.0, 0.02, 1.0], "on": [1.0, -0.13], "re": [-1.0, -0.4, 0.0], "le": [1.0, -0.4, 0.0],
		"rf": [-0.17, 0.02, -18], "lf": [0.17, 0.02, 18]}
	var ready := {"hip": [0.0, -0.14, 0.0], "hr": [-30, 2, 0], "cr": [-10, 4, 0], "look": [0, 0],
		"rh": [-0.40, -0.08, 0.10], "rw": [-0.10, 1.0, 0.12, 1.0], "re": [-1.0, -0.4, 0.0], "lh": [0.30, 0.02, 0.44], "le": [0.9, -0.5, 0.0], "la": [0.0, 1.0, 0.1, 0.0, 0.0, 1.0, 1.0], "op": [0.0, 1.0],
		"lf": [0.20, 0.26, 0], "rf": [-0.22, -0.22, -60], "lk": [0.1, 0, 1], "rk": [-0.8, 0, 1]}
	var tread := {"pace": 1.7, "round": 1.20, "carry": 0.66, "wide": 0.13, "out": 6.0, "lift": 0.17, "kick": 4.0, "strike": 0.0, "push": 12.0, "low": 0.06, "bob": 0.012, "roll": 0.030, "twist": 2.0, "chest": 0.0, "tilt": 0.0, "lean": 3.0, "bend": 2.0, "nod": 0.0, "sway": [0.0, 0.06, 0.0], "late": 0.0}
	var c: Dictionary = B.boss({"stand": stand, "ready": ready, "heavy": 1.0, "guard": 4.0, "guard_moves": [[1.0, {"look": [0, 0]}], [1.12, {"look": [-10, 0]}], [2.2, {"look": [-10, 0]}], [2.32, {"look": [8, 0]}], [3.5, {"look": [8, 0]}], [3.62, {"look": [0, 0]}]],
		"wait": 6.0, "walk": tread, "walk_as": B.over(ready, {"rh": [-0.36, -0.20, 0.22]}), "run": {"pace": 4.0, "round": 0.74, "lean": 10.0, "bend": 2.0, "chest": 2.0, "sway": [0.02, 0.10, 0.0]}, "daze": 0.7,
		"swings": {"turn": 1.1, "step": 0.30, "snap": 0.13, "follow": 0.09, "stay": 0.52, "lead": 0.0, "at": 0.36, "end": 0.7}, "kneel": {"rw": [0.0, 1.0, 0.0, 1.0], "cr": [0, 10, 0], "look": [0, 40]}},
		# nothing in it leans or tilts as flesh does
		func(ch: String, v: Array, _t: float) -> Array:
			if ch in ["hr", "cr"]:
				v[2] *= 0.25
			return v)
	# the blade lies level before its face, the open hand behind it: whoever strikes, strikes himself
	var glass := {"hip": [0.0, -0.10, 0.0], "hr": [0, 0, 0], "cr": [0, 0, 0], "look": [0, 0], "rh": [-0.30, 0.02, 0.42], "rw": [1.0, 0.06, 0.0], "re": [-1.0, -0.5, 0.0],
		"lh": [0.30, 0.02, 0.40], "la": [0.0, 1.0, 0.0, 0.0, 0.0, 1.0, 1.0], "le": [1.0, -0.5, 0.0], "op": [0.0, 1.0], "lf": [0.22, 0.04, 16], "rf": [-0.22, 0.04, -16]}
	c["Mirror_Still"] = B.little(ready, 3.2, [[0.30, {"look": [0, 0], "hr": [0, 0, 0], "lf": [0.22, 0.04, 16], "rf": [-0.22, 0.04, -16]}], [0.52, glass], [2.8, glass]])
	c["Mirror_Still"].hit = 0.62
	return c
