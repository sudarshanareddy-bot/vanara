extends RefCounted
## Children: they lean back to look at the grown-ups, twist on the spot, bounce, and run before they walk.

const LIFE := {"breath": 2.0, "deep": 0.9, "sway": 3.0, "wide": 0.018}
const TEMPER := {"slow": 0.75, "soft": 1.2}


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var stand := {"hip": [0.0, -0.025, 0.01], "hr": [0, 0, 0], "cr": [0, -5, 0], "look": [0, -14], "free": [1.0], "op": [0.7, 0.7],
		"rh": [-0.30, -0.525, 0.06], "lh": [0.30, -0.525, 0.06], "re": [-0.7, -0.1, -0.7], "le": [0.7, -0.1, -0.7],
		"rf": [-0.12, 0.0, -6, 0, 0], "lf": [0.12, 0.0, 6, 0, 0], "rk": [-0.1, 0, 1], "lk": [0.1, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 5.0, "at": [[0.0, stand], [0.7, o.call(stand, {"hr": [14, 0, 2], "cr": [16, -5, 0], "look": [10, -12], "rh": [-0.24, -0.42, 0.14], "lh": [0.34, -0.40, -0.04]})], [1.5, o.call(stand, {"hr": [-14, 0, -2], "cr": [-16, -5, 0], "look": [-8, -14], "rh": [-0.34, -0.40, -0.04], "lh": [0.24, -0.42, 0.14]})],
		[2.3, o.call(stand, {"hr": [10, 0, 1], "cr": [10, -5, 0], "look": [4, -10]})], [3.2, o.call(stand, {"look": [-16, -6], "hip": [0, 0.0, 0.03], "rf": [-0.12, 0.0, -6, 0, 18], "lf": [0.12, 0.0, 6, 0, 18]})], [4.1, stand]]}
	SliceGestures.fill(c, stand, {"Idle_1": ["Cheer", {"amp": 0.7}], "Idle_2": "sky", "Idle_3": "scratch",
		"Talk_1": "both", "Talk_2": "there", "Talk_3": "self", "Talk_Ask": "ask", "Talk_Loud": "Cheer",
		"Hear_1": "nod", "Hear_2": ["tilt", {"amp": 1.3}], "Wave": "Wave", "Lookout": "Lookout", "Drink": "Drink", "Count": "count", "Cheer": "Cheer", "Startle": "Startle"}, {"slow": 0.75})
	c["Walk"] = SliceGait.make({"pace": 1.6, "round": 0.74, "carry": 0.55, "wide": 0.07, "out": 4.0, "lift": 0.12, "kick": 45.0, "push": 60.0, "low": 0.015, "bob": 0.036, "roll": 0.018,
		"twist": 10.0, "chest": 14.0, "tilt": 3.0, "lean": 3.0, "bend": -4.0, "nod": -8.0, "late": 0.02, "arm": [0.33, -0.485, 0.05, 0.24, 0.12], "re": [-0.7, -0.2, -0.8], "le": [0.7, -0.2, -0.8], "op": [0.7, 0.7]})
	c["Walk_Formal"] = c["Walk"]
	c["Jog_Fwd"] = SliceGait.make({"pace": 4.8, "round": 0.50, "carry": 0.32, "front": 0.38, "wide": 0.07, "out": 2.0, "lift": 0.26, "kick": 98.0, "strike": 0.0, "push": 64.0, "low": 0.05, "bob": 0.050, "roll": 0.016,
		"twist": 12.0, "chest": 18.0, "lean": 9.0, "bend": 1.0, "nod": -5.0, "late": 0.01, "arm": [0.36, -0.18, 0.12, 0.24, 0.18], "re": [-0.9, -0.3, -0.7], "le": [0.9, -0.3, -0.7], "op": [0.6, 0.6]})
	return c
