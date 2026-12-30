extends RefCounted
## Vikata, the Smoke Captain: a butcher who enjoys his work. He leans on the axe while he waits; the weight
## always coming forward. His blows are the ones Reddy liked: only their beginnings and ends are new.

const B := preload("res://slice/anim/brood.gd")
const LIFE := {"breath": 3.2, "deep": 1.9, "sway": 5.6, "wide": 0.020, "joints": true}


static func clips() -> Dictionary:
	# the axe head on the ground before him, both hands on its end
	var stand := {"hip": [0.0, -0.07, -0.04], "hr": [0, 6, 0], "cr": [0, 14, 0], "look": [0, 4],
		"rh": [-0.10, -0.36, 0.46], "rw": [0.0, -1.0, 0.12, 1.0], "re": [-0.9, -0.2, -0.2], "lh": [0.06, -0.33, 0.48], "la": [-0.8, -0.2, 0.5, 0.0, -1.0, 0.0, 0.8], "le": [0.9, -0.2, -0.2], "op": [0.0, 0.3],
		"rf": [-0.25, -0.02, -30], "lf": [0.25, 0.02, 30], "rk": [-0.5, 0, 1], "lk": [0.5, 0, 1]}
	var ready := {"hip": [0.0, -0.20, 0.0], "hr": [-22, 14, 0], "cr": [-10, 18, 0], "look": [0, 0],
		"rh": [-0.48, -0.40, 0.16], "rw": [-0.24, 0.62, 0.74], "re": [-0.8, -0.5, -0.4], "lh": [0.48, -0.40, 0.22], "le": [0.8, -0.5, -0.3], "op": [0.0, 0.5],
		"lf": [0.24, 0.26, 14], "rf": [-0.26, -0.20, -40], "lk": [0.45, 0, 1], "rk": [-0.6, 0, 1]}
	var tread := {"pace": 1.8, "round": 1.10, "carry": 0.58, "wide": 0.17, "out": 22.0, "lift": 0.13, "low": 0.11, "bob": 0.030, "roll": 0.055, "twist": 12.0, "chest": 12.0, "tilt": 5.0, "lean": 12.0, "bend": 16.0, "nod": -2.0, "sway": [0.05, 0.05, 0.05], "late": 0.08}
	var c := B.boss({"stand": stand, "ready": ready, "heavy": 0.8, "guard": 2.2, "walk": tread, "walk_as": ready, "run": {"pace": 4.0, "round": 0.80, "lean": 18.0, "wide": 0.16}, "kneel": {"on": [1.0, 0.2]}}, B.broad)
	c["Boss_Lunge"] = B.axe_lunge(ready)
	return c
