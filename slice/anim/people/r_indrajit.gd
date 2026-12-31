extends RefCounted
## Indrajit, who has bound the king of the gods: a prince who has never had to try. Upright, on
## light feet, the sword held out as others hold a flower; the bow stays in his other hand.

const B := preload("res://slice/anim/brood.gd")
## for his scenes under the banyan (tools/stage/ch10.py)
const SHARES := ["Knees_Down", "Knees", "Knees_Up", "Knees_Pray", "Knees_Low", "Knees_Sink", "Knees_Sunk", "Point", "Bow_Head", "Bow_Head_Stay", "Talk_1", "Talk_2", "Talk_Loud"]
const TEMPER := {"slow": 1.1}
const LIFE := {"breath": 4.0, "deep": 0.8, "sway": 7.0, "wide": 0.009}


static func clips() -> Dictionary:
	var stand := {"hip": [-0.05, -0.03, 0.0], "hr": [-10, -1, -4], "cr": [12, -7, 5], "look": [8, -5],
		"rh": [-0.34, -0.50, 0.20], "rw": [-0.25, -0.75, 0.62], "re": [-0.7, 0.0, -0.8], "lh": [0.40, -0.46, 0.14], "le": [0.8, 0.0, -0.7],
		"rf": [-0.12, -0.02, -24], "lf": [0.14, 0.14, 16], "rk": [-0.2, 0, 1], "lk": [0.2, 0, 1]}
	# side on, the point at his man's eyes, the bow arm behind him for balance
	var ready := {"hip": [0.0, -0.13, 0.0], "hr": [36, 2, 0], "cr": [14, -2, 0], "look": [0, -2],
		"rh": [-0.26, -0.08, 0.50], "rw": [0.04, 0.24, 1.0, 1.0], "re": [-0.6, -0.8, 0.0], "lh": [0.50, -0.10, -0.12], "le": [0.7, -0.5, -0.5],
		"rf": [-0.12, 0.30, -4], "lf": [0.17, -0.22, 62], "rk": [-0.1, 0, 1], "lk": [0.7, 0, 1]}
	var stroll := {"pace": 1.7, "round": 1.0, "carry": 0.60, "wide": 0.055, "out": 10.0, "lift": 0.07, "low": 0.035, "bob": 0.016, "roll": 0.018, "twist": 7.0, "chest": 6.0, "lean": 1.0, "bend": -5.0, "nod": -4.0, "sway": [0.10, 0.10, 0.05]}
	var back := {"lh": [0.52, 0.02, -0.16]}
	var c: Dictionary = B.boss({"stand": stand, "ready": ready, "heavy": 0.35, "guard": 2.0, "walk": stroll, "walk_as": stand, "run": {"pace": 4.6, "round": 0.62, "lean": 15.0, "wide": 0.06, "sway": [0.10, 0.18, 0.06]}, "run_as": B.over(stand, {"rh": [-0.40, -0.40, -0.02], "rw": [-0.30, 0.0, -0.95]}),
		"side": {"pace": 1.9, "round": 0.60, "lift": 0.05, "bob": 0.018},
		"swings": {"turn": 0.85, "high": 0.06, "step": 0.40, "sink": -0.06, "snap": 0.13, "follow": 0.12, "stay": 0.26, "lead": 0.04, "at": 0.44, "off": {"coil": back, "hit": back, "end": {"lh": [0.54, 0.06, -0.10]}, "back": back, "up": {"lh": [0.50, -0.04, 0.02]}}},
		"kneel": {"cr": [6, 14, -4], "look": [0, 18]}})
	# the bow stays out of the great blow: one hand strikes, the bow arm swings back against it
	var bow := {0.24: [0.46, -0.20, 0.10], 0.56: [0.48, 0.00, 0.02], 0.86: [0.50, 0.04, 0.04], 0.98: [0.50, 0.0, 0.0], 1.10: [0.50, -0.06, -0.16], 1.32: [0.48, -0.10, -0.10]}
	for n in ["Boss_Slam", "Boss_Stuck"]:
		c[n] = B.own(n, ready, func(ch: String, v: Array, _t: float) -> Array: return [0.0, 0.3] if ch == "on" else v)
		for m: Array in c[n].at:
			if n == "Boss_Slam" and bow.has(m[0]):
				m[1].lh = bow[m[0]]
				m[1].le = [0.7, -0.5, -0.5]
			elif n == "Boss_Stuck" and m[1].has("lh") and m[0] < 2.0:
				m[1].lh = bow[1.32]
				m[1].le = [0.7, -0.5, -0.5]
	# on the chariot: side on, the bow at his man, the right hand on the string
	var draw := B.over(stand, {"free": [1.0], "hip": [0.0, -0.12, 0.0], "hr": [-50, 2, 0], "cr": [-24, 0, 0], "look": [0, 0], "op": [0.3, 0.0],
		"lh": [0.72, 0.03, 0.17], "la": [0.96, 0.0, 0.27, -0.27, 0.0, 0.96, 1.0], "le": [0.2, -0.9, 0.0], "rh": [0.12, 0.05, 0.22], "re": [-0.96, 0.05, -0.27],
		"lf": [0.16, 0.24, 2], "rf": [-0.18, -0.22, -64], "lk": [0.2, 0, 1], "rk": [-0.7, 0, 1]})
	c["Bow_Ride"] = B.still(draw, 1.2, [[0.3, {"hip": [0.01, -0.15, 0.0]}], [0.6, {"hip": [0.0, -0.11, 0.0]}], [0.9, {"hip": [-0.01, -0.145, 0.0]}]])
	c["Bow_Loose"] = {"at": [[0.0, B.whole(B.over(draw, {"rh": [-0.14, 0.09, 0.06]}))], [0.05, B.whole(B.over(draw, {"rh": [-0.36, 0.09, 0.0], "op": [0.9, 0.0], "cr": [-27, -2, 0]}))],
		[0.22, B.whole(B.over(draw, {"rh": [-0.42, 0.08, -0.03], "op": [0.9, 0.0], "cr": [-28, -2, 0], "lh": [0.73, 0.0, 0.17]}))], [0.42, B.whole(B.over(draw, {"rh": [-0.20, 0.20, 0.0], "op": [0.4, 0.0]}))], [0.60, B.whole(draw)]]}
	return c
