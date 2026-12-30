extends RefCounted
## The women of the towns: upright, as people are who carry jars on their heads; small steps in a long skirt,
## hands that talk near the heart. woman_2.gd is the same from the other side.

const LIFE := {"breath": 3.5, "deep": 0.7, "sway": 7.0, "wide": 0.009}
const TEMPER := {"slow": 1.0, "soft": 0.85, "neat": 1.0}


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var stand := {"hip": [-0.030, -0.012, 0.0], "hr": [-6, 1, -4], "cr": [4, 1, 5], "look": [2, 3], "free": [1.0], "op": [0.5, 0.5],
		"rh": [-0.06, -0.40, 0.215], "lh": [0.05, -0.43, 0.215], "ra": [0.85, -0.3, 0.2, 0.1, 0.2, -1, 0.9], "la": [-0.85, -0.3, 0.2, -0.1, 0.2, -1, 0.9], "re": [-1, -0.4, -0.2], "le": [1, -0.4, -0.2],
		"rf": [-0.09, 0.0, -8, 0, 0], "lf": [0.10, 0.05, 10, 0, 0], "rk": [-0.1, 0, 1], "lk": [0.1, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 7.6, "at": [[0.0, stand], [2.28, o.call(stand, {"look": [14, 2]})], [3.80, o.call(stand, {"look": [11.200000000000001, 4]})], [5.47, o.call(stand, {"look": [-12, 4]})]]}
	SliceGestures.fill(c, stand, {"Idle_1": ["round", {"amp": 0.8}], "Idle_2": "cloth", "Idle_3": "shift", "Idle_4": ["Lookout", {"amp": 0.9}],
		"Talk_1": ["give", {"side": "L", "amp": 0.85}], "Talk_2": "clasp", "Talk_3": ["self", {}], "Talk_4": ["there", {"amp": 0.9}], "Talk_Ask": ["ask", {"side": "L"}], "Talk_Loud": ["throw", {"amp": 0.75}],
		"Hear_1": "tilt", "Hear_2": "nod", "Hear_3": "clasp", "Wave": "Wave", "Lookout": "Lookout", "Drink": "Drink", "Count": "count", "Cheer": "Cheer", "Startle": "Startle"}, {})
	c["Walk"] = SliceGait.make({"pace": 1.2, "round": 0.98, "carry": 0.63, "wide": 0.05, "out": 6.0, "lift": 0.055, "kick": 20.0, "strike": 14.0, "push": 36.0, "low": 0.018, "bob": 0.012, "roll": 0.020,
		"twist": 8.0, "chest": 5.0, "tilt": 4.5, "lean": 1.5, "bend": -2.0, "nod": 1.0, "arm": [0.29, -0.610, 0.05, 0.13, 0.04], "re": [-0.4, -0.1, -0.9], "le": [0.4, -0.1, -0.9], "op": [0.6, 0.6]})
	c["Walk_Formal"] = c["Walk"]
	c["Jog_Fwd"] = SliceGait.make({"pace": 3.9, "round": 0.60, "carry": 0.38, "front": 0.42, "wide": 0.05, "out": 4.0, "lift": 0.13, "kick": 62.0, "strike": 3.0, "push": 50.0, "low": 0.05, "bob": 0.030, "roll": 0.010,
		"twist": 10.0, "chest": 8.0, "tilt": 4.0, "lean": 9.0, "bend": 2.0, "nod": 0.0, "arm": [0.32, -0.30, 0.12, 0.18, 0.08], "re": [-0.7, -0.3, -0.8], "op": [0.3, 0.1],
		"with": {"lh": [0.26, -0.50, 0.17], "le": [0.9, -0.1, -0.5]}})
	return c
