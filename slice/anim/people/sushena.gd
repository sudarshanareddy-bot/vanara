extends RefCounted
## Sushena, the healer: old, gentle, exact. His hands rest one in the other until somebody needs them;
## he bends to whoever speaks, and thinks before he answers.

const LIFE := {"breath": 4.2, "deep": 0.9, "sway": 9.0, "wide": 0.007}
const TEMPER := {"slow": 1.2, "soft": 0.9}


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var stand := {"hip": [0.0, -0.045, 0.0], "hr": [0, 5, 0], "cr": [0, 9, 0], "look": [0, 6], "free": [1.0], "op": [0.45, 0.45],
		"rh": [-0.05, -0.40, 0.235], "lh": [0.05, -0.42, 0.235], "ra": [0.85, -0.3, 0.3, 0.1, 0.3, -1, 0.9], "la": [-0.85, -0.3, 0.3, -0.1, 0.3, -1, 0.9], "re": [-1, -0.3, -0.1], "le": [1, -0.3, -0.1],
		"rf": [-0.14, 0.02, -14, 0, 0], "lf": [0.14, 0.04, 14, 0, 0], "rk": [-0.18, 0, 1], "lk": [0.18, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 8.4, "at": [[0.0, stand], [2.52, o.call(stand, {"look": [10, 8]})], [4.20, o.call(stand, {"look": [8.0, 10]})], [6.05, o.call(stand, {"look": [-12, 4]})]]}
	SliceGestures.fill(c, stand, {"Idle_1": "chin", "Idle_2": "sky", "Idle_3": "shift",
		"Talk_1": ["give", {"amp": 0.8}], "Talk_2": "count", "Talk_3": ["scold", {"amp": 0.75}], "Talk_4": "clasp", "Talk_Ask": "ask", "Talk_Loud": ["insist", {}],
		"Hear_1": "nod", "Hear_2": "tilt", "Hear_3": "chin", "Wave": "Wave", "Lookout": "Lookout", "Drink": "Drink", "Count": "count", "Cheer": "Cheer", "Startle": "Startle"}, {"slow": 1.18})
	c["Walk"] = SliceGait.make({"pace": 1.2, "round": 1.14, "carry": 0.65, "wide": 0.09, "out": 11.0, "lift": 0.055, "kick": 20.0, "push": 34.0, "low": 0.045, "bob": 0.012, "roll": 0.022,
		"twist": 5.0, "chest": 3.0, "lean": 5.0, "bend": 9.0, "nod": 6.0, "with": {"rh": [-0.05, -0.40, 0.235], "lh": [0.05, -0.42, 0.235], "ra": [0.85, -0.3, 0.3, 0.1, 0.3, -1, 0.9], "la": [-0.85, -0.3, 0.3, -0.1, 0.3, -1, 0.9],
		"re": [-1, -0.3, -0.1], "le": [1, -0.3, -0.1], "op": [0.45, 0.45]}})
	c["Walk_Formal"] = c["Walk"]
	c["Jog_Fwd"] = SliceGait.make({"pace": 3.6, "round": 0.68, "carry": 0.40, "front": 0.42, "wide": 0.09, "out": 9.0, "lift": 0.13, "kick": 55.0, "strike": 6.0, "push": 48.0, "low": 0.09, "bob": 0.028, "roll": 0.016,
		"twist": 8.0, "chest": 8.0, "lean": 11.0, "bend": 12.0, "nod": 2.0, "arm": [0.36, -0.36, 0.12, 0.18, 0.06], "re": [-0.8, -0.3, -0.8], "le": [0.8, -0.3, -0.8], "op": [0.4, 0.4]})
	return c
