extends RefCounted
## Nala, son of the gods' builder. He is always measuring something: he looks along his arm, paces with his eyes,
## counts on his fingers, and draws in the air what is not there yet.

const LIFE := {"breath": 3.6, "deep": 1.0, "sway": 7.0, "wide": 0.012}
const TEMPER := {"slow": 1.0, "soft": 1.0}


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var stand := {"hip": [0.03, -0.045, 0.0], "hr": [6, 4, 3], "cr": [-4, 6, -3], "look": [-4, 5], "free": [1.0], "op": [0.5, 0.35],
		"rh": [-0.36, -0.640, 0.09], "lh": [0.29, -0.49, 0.04], "la": [-0.8, -0.5, 0.3, -0.2, -0.3, -1, 0.6], "re": [-0.6, -0.1, -0.8], "le": [1, 0, -0.35],
		"rf": [-0.17, 0.12, -22, 0, 0], "lf": [0.17, 0.0, 14, 0, 0], "rk": [-0.25, 0, 1], "lk": [0.2, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 7.2, "at": [[0.0, stand], [2.16, o.call(stand, {"look": [16, 14]})], [3.60, o.call(stand, {"look": [12.8, 16]})], [5.18, o.call(stand, {"look": [-16, -3]})]]}
	SliceGestures.fill(c, stand, {"Idle_2": "chin", "Idle_3": "count",
		"Talk_1": "plan", "Talk_2": "count", "Talk_3": "both", "Talk_4": "give", "Talk_Ask": "shrug", "Talk_Loud": "throw",
		"Hear_1": "chin", "Hear_2": "nod", "Hear_3": "tilt", "Wave": "Wave", "Lookout": "Lookout", "Drink": "Drink", "Count": "count", "Cheer": "Cheer", "Startle": "Startle"}, {})
	c["Walk"] = SliceGait.make({"pace": 1.4, "round": 1.10, "carry": 0.62, "wide": 0.09, "out": 12.0, "lift": 0.07, "low": 0.04, "bob": 0.018, "roll": 0.026,
		"twist": 7.0, "chest": 6.0, "lean": 4.0, "bend": 5.0, "nod": 8.0, "arm": [0.36, -0.630, 0.06, 0.18, 0.05], "re": [-0.6, -0.1, -0.8], "le": [0.6, -0.1, -0.8], "op": [0.5, 0.5]})
	c["Walk_Formal"] = c["Walk"]
	c["Jog_Fwd"] = SliceGait.make({"pace": 5.2, "round": 0.66, "carry": 0.32, "front": 0.36, "wide": 0.08, "out": 8.0, "lift": 0.24, "kick": 86.0, "strike": 4.0, "push": 58.0, "low": 0.08, "bob": 0.046, "roll": 0.014,
		"twist": 12.0, "chest": 11.0, "lean": 12.0, "bend": 8.0, "nod": 3.0, "arm": [0.37, -0.30, 0.10, 0.28, 0.10], "re": [-0.7, -0.3, -0.9], "le": [0.7, -0.3, -0.9], "op": [0.2, 0.2]})
	# one eye shut, his thumb held out: how wide is it?
	c["Idle_1"] = SliceManners._from(stand, 4.8, [
		[0.7, {"rh": [-0.10, 0.04, 0.62], "ra": [0.1, 1, 0.2, 0.5, 0, 0.8, 1], "op": [0.1, 0.35], "re": [-0.8, -0.7, 0], "look": [-6, 1], "cr": [6, 2, -4], "hip": [0.03, -0.05, 0.02]}],
		[1.6, {"rh": [-0.10, 0.02, 0.62], "ra": [0.1, 1, 0.2, 0.5, 0, 0.8, 1], "op": [0.1, 0.35], "re": [-0.8, -0.7, 0], "look": [-6, 3], "cr": [6, 3, -6], "hip": [0.03, -0.06, 0.02]}],
		[2.4, {"rh": [-0.40, 0.03, 0.54], "ra": [0.1, 1, 0.2, 0.5, 0, 0.8, 1], "op": [0.1, 0.35], "re": [-0.8, -0.7, 0], "look": [-32, 2], "cr": [-8, 2, -4], "hip": [0.03, -0.05, 0.02]}],
		[3.2, {"rh": [-0.40, 0.01, 0.54], "ra": [0.1, 1, 0.2, 0.5, 0, 0.8, 1], "op": [0.1, 0.35], "re": [-0.8, -0.7, 0], "look": [-32, 4], "cr": [-8, 4, -5], "hip": [0.03, -0.05, 0.02]}],
		[4.0, {"look": [2, 14]}]])
	return c
