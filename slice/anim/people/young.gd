extends RefCounted
## The men of the towns and hills: at ease, a little curious. young_2.gd is the same from the other side.

const LIFE := {"breath": 3.4, "deep": 1.0, "sway": 6.8, "wide": 0.012}
const TEMPER := {}


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var stand := {"hip": [0.04, -0.045, 0.0], "hr": [6, 3, 4], "cr": [-4, 4, -4], "look": [0, 2], "free": [1.0], "op": [0.55, 0.55],
		"rh": [-0.37, -0.640, 0.08], "lh": [0.38, -0.630, 0.05], "re": [-0.6, -0.1, -0.8], "le": [0.6, -0.1, -0.8],
		"rf": [-0.16, 0.12, -20, 0, 0], "lf": [0.15, -0.02, 14, 0, 0], "rk": [-0.25, 0, 1], "lk": [0.18, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 7.0, "at": [[0.0, stand], [2.10, o.call(stand, {"look": [16, 1]})], [3.50, o.call(stand, {"look": [12.8, 3]})], [5.04, o.call(stand, {"look": [-14, 3]})]]}
	SliceGestures.fill(c, stand, {"Idle_1": "round", "Idle_2": "scratch", "Idle_3": "stretch", "Idle_4": "brow", "Idle_5": "hips",
		"Talk_1": "give", "Talk_2": "there", "Talk_3": "both", "Talk_4": "away", "Talk_Ask": "shrug", "Talk_Loud": "loud",
		"Hear_1": "nod", "Hear_2": "hips", "Hear_3": "chin", "Wave": "Wave", "Lookout": "Lookout", "Drink": "Drink", "Count": "count", "Cheer": "Cheer", "Startle": "Startle"}, {})
	c["Walk"] = SliceGait.make({"pace": 1.4, "round": 1.08, "carry": 0.62, "wide": 0.09, "out": 10.0, "lift": 0.08, "low": 0.035, "bob": 0.020, "roll": 0.022,
		"twist": 7.0, "chest": 7.0, "lean": 3.0, "bend": 1.0, "nod": 2.0, "arm": [0.38, -0.630, 0.05, 0.20, 0.05], "re": [-0.6, -0.1, -0.8], "le": [0.6, -0.1, -0.8], "op": [0.5, 0.5]})
	c["Walk_Formal"] = c["Walk"]
	c["Jog_Fwd"] = SliceGait.make({"pace": 5.4, "round": 0.66, "carry": 0.31, "front": 0.35, "wide": 0.08, "out": 6.0, "lift": 0.25, "kick": 92.0, "strike": 4.0, "push": 60.0, "low": 0.075, "bob": 0.048, "roll": 0.012,
		"twist": 12.0, "chest": 12.0, "lean": 13.0, "bend": 4.0, "nod": 1.0, "arm": [0.38, -0.28, 0.10, 0.30, 0.12], "re": [-0.7, -0.3, -0.9], "le": [0.7, -0.3, -0.9], "op": [0.2, 0.2]})
	return c
