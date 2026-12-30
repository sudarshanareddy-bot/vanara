extends RefCounted
## Mahaparshva, the last general: forty years of war in one body. No step too many, the great axe
## always between himself and the other. When he strikes, he has decided it long before.
## One hand on the axe: he is so broad that both on it press his arms into his belly (Reddy, 30 Dec: "glitchy hands").

const B := preload("res://slice/anim/brood.gd")
const LIFE := {"breath": 4.2, "deep": 1.3, "sway": 8.0, "wide": 0.012, "joints": true}


static func clips() -> Dictionary:
	var stand := {"hip": [0.0, -0.05, 0.0], "hr": [0, 1, 0], "cr": [0, 0, 0], "look": [0, 2],
		"rh": [-0.42, -0.24, 0.24], "rw": [-0.04, 1.0, 0.03, 1.0], "re": [-0.8, -0.7, -0.2], "lh": [0.36, -0.56, 0.08], "le": [0.8, 0.0, -0.7], "op": [0.0, 0.2],
		"rf": [-0.22, 0.02, -24], "lf": [0.22, 0.02, 24], "rk": [-0.35, 0, 1], "lk": [0.35, 0, 1]}
	var ready := {"hip": [0.0, -0.22, 0.0], "hr": [-28, 8, 0], "cr": [-12, 10, 0], "look": [0, 1],
		"rh": [-0.47, -0.34, 0.20], "rw": [-0.10, 0.80, 0.52], "re": [-0.7, -0.6, -0.4], "lh": [0.44, -0.30, 0.30], "le": [0.8, -0.6, -0.2], "op": [0.0, 0.35],
		"lf": [0.23, 0.30, 6], "rf": [-0.25, -0.24, -50], "lk": [0.35, 0, 1], "rk": [-0.65, 0, 1]}
	var march := {"pace": 1.8, "round": 1.08, "carry": 0.62, "wide": 0.15, "out": 14.0, "lift": 0.10, "low": 0.10, "bob": 0.018, "roll": 0.035, "twist": 6.0, "chest": 5.0, "tilt": 2.5, "lean": 7.0, "bend": 8.0, "nod": 0.0, "sway": [0.03, 0.03, 0.03]}
	var c := B.boss({"stand": stand, "ready": ready, "heavy": 0.9, "guard": 2.6, "walk": march, "walk_as": B.over(ready, {"hr": [-10, 0, 0]}), "run": {"pace": 4.0, "round": 0.78, "lean": 16.0, "wide": 0.14, "sway": [0.04, 0.04, 0.04]},
		"kneel": {"on": [0.0, 0.3], "cr": [4, 14, -2], "look": [0, 24]}}, B.broad)
	c["Boss_Lunge"] = B.axe_lunge(ready)
	return c
