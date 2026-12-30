extends RefCounted
## Nila, son of the fire god, captain of the vanguard: straight as a flame, his chin up, his hands on his hips.
## He says a thing once, with the edge of his hand.

const LIFE := {"breath": 3.4, "deep": 1.1, "sway": 9.0, "wide": 0.005}
const TEMPER := {"slow": 0.95, "soft": 0.85}


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var stand := {"hip": [0.0, -0.03, 0.0], "hr": [0, 1, 0], "cr": [0, -5, 0], "look": [0, -3], "free": [1.0], "op": [0.2, 0.2],
		"rh": [-0.40, -0.610, 0.05], "lh": [0.29, -0.49, 0.06], "la": [-0.8, -0.5, 0.3, -0.2, -0.3, -1, 0.6], "re": [-0.7, 0.0, -0.8], "le": [1, 0, -0.35],
		"rf": [-0.19, 0.0, -18, 0, 0], "lf": [0.19, 0.04, 20, 0, 0], "rk": [-0.25, 0, 1], "lk": [0.25, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 7.6, "at": [[0.0, stand], [2.28, o.call(stand, {"look": [18, -3]})], [3.80, o.call(stand, {"look": [14.4, -1]})], [5.47, o.call(stand, {"look": [-20, -4]})]]}
	SliceGestures.fill(c, stand, {"Idle_1": "round", "Idle_2": "roll", "Idle_3": ["Lookout", {"slow": 1.0}],
		"Talk_1": "insist", "Talk_2": "there", "Talk_3": "plan", "Talk_4": ["give", {"amp": 0.9}], "Talk_Ask": "ask", "Talk_Loud": "loud",
		"Hear_1": "hips", "Hear_2": ["nod", {"amp": 0.7}], "Hear_3": "tilt", "Wave": "Wave", "Lookout": "Lookout", "Drink": "Drink", "Count": "count", "Cheer": "Cheer", "Startle": "Startle"}, {"slow": 0.95})
	c["Walk"] = SliceGait.make({"pace": 1.6, "round": 1.02, "carry": 0.61, "wide": 0.10, "out": 9.0, "lift": 0.08, "kick": 28.0, "push": 46.0, "low": 0.03, "bob": 0.020, "roll": 0.018,
		"twist": 7.0, "chest": 9.0, "tilt": 2.0, "lean": 2.5, "bend": -6.0, "nod": -2.0, "arm": [0.40, -0.610, 0.04, 0.22, 0.06], "re": [-0.7, 0.0, -0.8], "le": [0.7, 0.0, -0.8], "op": [0.1, 0.1]})
	c["Walk_Formal"] = c["Walk"]
	c["Jog_Fwd"] = SliceGait.make({"pace": 6.1, "round": 0.66, "carry": 0.29, "front": 0.34, "wide": 0.07, "out": 4.0, "lift": 0.28, "kick": 96.0, "strike": 3.0, "push": 62.0, "low": 0.07, "bob": 0.050, "roll": 0.008,
		"twist": 13.0, "chest": 13.0, "lean": 13.0, "bend": 2.0, "nod": 0.0, "late": 0.02, "arm": [0.37, -0.26, 0.10, 0.34, 0.14], "re": [-0.7, -0.3, -0.9], "le": [0.7, -0.3, -0.9], "op": [0, 0]})
	return c
