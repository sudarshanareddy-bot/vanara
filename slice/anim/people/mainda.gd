extends RefCounted
## Mainda, one of the twins, sons of the Ashvins: young, handsome, never quite serious. His brother Dvivida
## (dvivida.gd) moves as his reflection does.

const LIFE := {"breath": 2.9, "deep": 0.9, "sway": 5.4, "wide": 0.014}
const TEMPER := {"slow": 0.92, "soft": 1.1}


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var stand := {"hip": [-0.05, -0.045, 0.0], "hr": [-10, 2, -5], "cr": [6, -4, 6], "look": [6, -2], "free": [1.0], "op": [0.4, 0.5],
		"rh": [-0.27, -0.49, 0.05], "ra": [0.8, -0.5, 0.3, 0.2, -0.3, -1, 0.6], "lh": [0.37, -0.630, 0.09], "re": [-1, 0, -0.35], "le": [0.7, -0.1, -0.8],
		"rf": [-0.12, -0.02, -14, 0, 0], "lf": [0.17, 0.18, 26, 0, 0], "rk": [-0.15, 0, 1], "lk": [0.3, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 6.0, "at": [[0.0, stand], [1.80, o.call(stand, {"look": [20, -4]})], [3.00, o.call(stand, {"look": [16.0, -2]})], [4.32, o.call(stand, {"look": [-12, 0]})]]}
	SliceGestures.fill(c, stand, {"Idle_1": ["stretch", {"slow": 0.9}], "Idle_2": "shift", "Idle_3": ["round", {}],
		"Talk_1": ["give", {"side": "L", "amp": 1.1}], "Talk_2": ["away", {"side": "L"}], "Talk_3": "both", "Talk_4": ["self", {"side": "L"}], "Talk_Ask": "shrug", "Talk_Loud": ["throw", {}],
		"Hear_1": "tilt", "Hear_2": "hips", "Hear_3": "nod", "Wave": "Wave", "Lookout": "Lookout", "Drink": "Drink", "Count": "count", "Cheer": "Cheer", "Startle": "Startle"}, {"slow": 0.92})
	c["Walk"] = SliceGait.make({"pace": 1.6, "round": 1.06, "carry": 0.60, "wide": 0.07, "out": 9.0, "lift": 0.09, "kick": 32.0, "push": 50.0, "low": 0.025, "bob": 0.026, "roll": 0.030,
		"twist": 9.0, "chest": 12.0, "tilt": 4.0, "lean": 0.5, "bend": -5.0, "nod": -3.0, "late": 0.07, "arm": [0.37, -0.630, 0.03, 0.24, 0.07], "re": [-0.6, 0.0, -0.8], "le": [0.6, 0.0, -0.8], "op": [0.5, 0.5]})
	c["Walk_Formal"] = c["Walk"]
	c["Jog_Fwd"] = SliceGait.make({"pace": 6.2, "round": 0.64, "carry": 0.28, "front": 0.34, "wide": 0.06, "out": 4.0, "lift": 0.31, "kick": 102.0, "strike": 2.0, "push": 64.0, "low": 0.06, "bob": 0.058, "roll": 0.010,
		"twist": 14.0, "chest": 14.0, "lean": 11.0, "bend": 2.0, "nod": -1.0, "late": 0.03, "arm": [0.36, -0.25, 0.09, 0.36, 0.15], "re": [-0.7, -0.3, -0.9], "le": [0.7, -0.3, -0.9], "op": [0.2, 0.2]})
	return c
