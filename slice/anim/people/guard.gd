extends RefCounted
## Soldiers of the city: feet apart, fists closed, eyes on the street. They nod rather than speak.

const LIFE := {"breath": 3.8, "deep": 1.0, "sway": 10.0, "wide": 0.004}
const TEMPER := {"slow": 0.95, "soft": 0.85}


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var stand := {"hip": [0.0, -0.035, 0.0], "hr": [0, 1, 0], "cr": [0, -4, 0], "look": [0, 0], "free": [1.0], "op": [0.1, 0.1],
		"rh": [-0.41, -0.620, 0.04], "lh": [0.41, -0.620, 0.04], "re": [-0.8, 0.0, -0.7], "le": [0.8, 0.0, -0.7],
		"rf": [-0.20, 0.0, -20, 0, 0], "lf": [0.20, 0.0, 20, 0, 0], "rk": [-0.25, 0, 1], "lk": [0.25, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 9.0, "at": [[0.0, stand], [2.70, o.call(stand, {"look": [30, 0]})], [4.50, o.call(stand, {"look": [24.0, 2]})], [6.48, o.call(stand, {"look": [-32, 0]})]]}
	SliceGestures.fill(c, stand, {"Idle_1": ["round", {"amp": 0.9}], "Idle_2": ["roll", {"amp": 0.8}], "Idle_3": "hips",
		"Talk_1": ["there", {}], "Talk_2": ["insist", {"amp": 0.8}], "Talk_3": ["give", {"amp": 0.7}], "Talk_Ask": ["ask", {"amp": 0.7}], "Talk_Loud": "loud",
		"Hear_1": ["nod", {"amp": 0.7}], "Hear_2": "hips", "Wave": "Wave", "Lookout": "Lookout", "Drink": "Drink", "Count": "count", "Cheer": "Cheer", "Startle": "Startle"}, {})
	c["Walk"] = SliceGait.make({"pace": 1.45, "round": 1.08, "carry": 0.61, "wide": 0.10, "out": 8.0, "lift": 0.08, "strike": 22.0, "push": 42.0, "low": 0.03, "bob": 0.020, "roll": 0.018,
		"twist": 5.0, "chest": 9.0, "tilt": 1.5, "lean": 2.0, "bend": -5.0, "nod": 0.0, "late": 0.01, "arm": [0.40, -0.610, 0.05, 0.24, 0.07], "re": [-0.7, 0.0, -0.8], "le": [0.7, 0.0, -0.8], "op": [0, 0]})
	c["Walk_Formal"] = c["Walk"]
	c["Jog_Fwd"] = SliceGait.make({"pace": 5.4, "round": 0.68, "carry": 0.31, "front": 0.35, "wide": 0.09, "out": 5.0, "lift": 0.25, "kick": 90.0, "strike": 4.0, "push": 60.0, "low": 0.07, "bob": 0.046, "roll": 0.010,
		"twist": 11.0, "chest": 12.0, "lean": 12.0, "bend": 1.0, "nod": 0.0, "arm": [0.39, -0.27, 0.10, 0.30, 0.12], "re": [-0.7, -0.3, -0.9], "le": [0.7, -0.3, -0.9], "op": [0, 0]})
	return c
