extends RefCounted
## Indrajit, who has bound the king of the gods: a prince who has never had to try. Upright, on
## light feet, the sword held out as others hold a flower; the bow stays in his other hand.

const B := preload("res://slice/anim/brood.gd")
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
	return c
