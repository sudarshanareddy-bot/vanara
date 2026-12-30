extends RefCounted
## Jambavan's bears: heavy, patient, their weight always on its way from one side to the other.

const LIFE := {"breath": 4.4, "deep": 2.0, "sway": 6.4, "wide": 0.030}
const TEMPER := {"slow": 1.3, "soft": 1.0}


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var stand := {"hip": [0.0, -0.08, -0.02], "hr": [0, 5, 0], "cr": [0, 5, 0], "look": [0, 4], "free": [1.0], "op": [0.45, 0.45],
		"rh": [-0.47, -0.650, 0.18], "lh": [0.47, -0.650, 0.18], "re": [-0.9, 0.1, -0.5], "le": [0.9, 0.1, -0.5],
		"rf": [-0.22, 0.0, -22, 0, 0], "lf": [0.22, 0.04, 24, 0, 0], "rk": [-0.35, 0, 1], "lk": [0.35, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 9.6, "at": [[0.0, stand], [2.88, o.call(stand, {"look": [14, -6]})], [4.80, o.call(stand, {"look": [11.200000000000001, -4]})], [6.91, o.call(stand, {"look": [-16, 6]})]]}
	SliceGestures.fill(c, stand, {"Idle_1": "roll", "Idle_2": ["sky", {"slow": 0.9}], "Idle_3": ["scratch", {}],
		"Talk_1": "self", "Talk_2": "give", "Talk_3": "there", "Talk_Ask": "shrug", "Talk_Loud": "loud",
		"Hear_1": "nod", "Hear_2": "no", "Hear_3": "down", "Wave": "Wave", "Lookout": "Lookout", "Drink": "Drink", "Count": "count", "Cheer": "Cheer", "Startle": "Startle"}, {"slow": 1.25})
	c["Walk"] = SliceGait.make({"pace": 1.3, "round": 1.28, "carry": 0.66, "wide": 0.13, "out": 16.0, "lift": 0.07, "kick": 18.0, "strike": 8.0, "push": 32.0, "low": 0.08, "bob": 0.020, "roll": 0.055,
		"twist": 9.0, "chest": 7.0, "tilt": 4.0, "lean": 5.0, "bend": 5.0, "nod": 5.0, "late": 0.08, "arm": [0.47, -0.630, 0.14, 0.16, 0.03], "re": [-0.9, 0.1, -0.5], "le": [0.9, 0.1, -0.5], "op": [0.4, 0.4]})
	c["Walk_Formal"] = c["Walk"]
	c["Jog_Fwd"] = SliceGait.make({"pace": 5.0, "round": 0.80, "carry": 0.36, "front": 0.40, "wide": 0.12, "out": 10.0, "lift": 0.20, "kick": 70.0, "strike": 4.0, "push": 52.0, "low": 0.13, "bob": 0.062, "roll": 0.030,
		"twist": 12.0, "chest": 12.0, "lean": 16.0, "bend": 6.0, "nod": 2.0, "late": 0.05, "arm": [0.45, -0.34, 0.18, 0.30, 0.08], "re": [-0.9, -0.1, -0.6], "le": [0.9, -0.1, -0.6], "op": [0.3, 0.3]})
	return c
