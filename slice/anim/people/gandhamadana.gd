extends RefCounted
## Gandhamadana, big as his mountain and as quiet. Every movement starts late and goes all the way.

const LIFE := {"breath": 4.6, "deep": 1.7, "sway": 9.6, "wide": 0.020}
const TEMPER := {"slow": 1.3, "soft": 1.05}


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var stand := {"hip": [0.0, -0.05, 0.0], "hr": [0, 3, 0], "cr": [0, 2, 0], "look": [0, 3], "free": [1.0], "op": [0.3, 0.3],
		"rh": [-0.45, -0.610, 0.10], "lh": [0.45, -0.610, 0.10], "re": [-0.9, 0.0, -0.6], "le": [0.9, 0.0, -0.6],
		"rf": [-0.22, 0.0, -22, 0, 0], "lf": [0.22, 0.05, 24, 0, 0], "rk": [-0.3, 0, 1], "lk": [0.3, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 9.6, "at": [[0.0, stand], [2.88, o.call(stand, {"look": [12, 2]})], [4.80, o.call(stand, {"look": [9.600000000000001, 4]})], [6.91, o.call(stand, {"look": [-14, 0]})]]}
	SliceGestures.fill(c, stand, {"Idle_1": "roll", "Idle_2": "sky", "Idle_3": "shift",
		"Talk_1": ["both", {"amp": 1.05}], "Talk_2": "self", "Talk_3": "give", "Talk_Ask": "shrug", "Talk_Loud": "loud",
		"Hear_1": "nod", "Hear_2": "down", "Hear_3": "no", "Wave": "Wave", "Lookout": "Lookout", "Drink": "Drink", "Count": "count", "Cheer": "Cheer", "Startle": "Startle"}, {"slow": 1.25})
	c["Walk"] = SliceGait.make({"pace": 1.4, "round": 1.26, "carry": 0.64, "wide": 0.13, "out": 13.0, "lift": 0.08, "kick": 22.0, "push": 38.0, "low": 0.05, "bob": 0.024, "roll": 0.045,
		"twist": 7.0, "chest": 8.0, "tilt": 3.5, "lean": 3.0, "bend": 2.0, "nod": 3.0, "late": 0.08, "arm": [0.45, -0.610, 0.06, 0.18, 0.04], "re": [-0.9, 0.0, -0.6], "le": [0.9, 0.0, -0.6], "op": [0.2, 0.2]})
	c["Walk_Formal"] = c["Walk"]
	c["Jog_Fwd"] = SliceGait.make({"pace": 5.0, "round": 0.76, "carry": 0.34, "front": 0.38, "wide": 0.11, "out": 9.0, "lift": 0.22, "kick": 80.0, "strike": 5.0, "push": 56.0, "low": 0.10, "bob": 0.056, "roll": 0.026,
		"twist": 11.0, "chest": 13.0, "tilt": 4.0, "lean": 12.0, "bend": 5.0, "nod": 1.0, "late": 0.05, "arm": [0.44, -0.30, 0.10, 0.28, 0.09], "re": [-0.9, -0.2, -0.7], "le": [0.9, -0.2, -0.7], "op": [0, 0]})
	return c
