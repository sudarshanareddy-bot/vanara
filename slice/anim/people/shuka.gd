extends RefCounted
## Shuka in the scenes of the story, without his staff (in a fight: r_shuka.gd). A tired man, once proud: he
## stoops, his hands stay near his own body, he looks at people from below and away again. Never comic.

const LIFE := {"breath": 3.4, "deep": 1.3, "sway": 7.0, "wide": 0.014}
const TEMPER := {"slow": 1.2, "soft": 0.9}


static func clips() -> Dictionary:
	var stand := {"hip": [-0.02, -0.06, -0.02], "hr": [-4, 7, 0], "cr": [-3, 19, 3], "look": [4, 8, 2], "free": [1.0],
		"rh": [-0.22, -0.46, 0.20], "lh": [0.14, -0.36, 0.26], "ra": [0.4, -0.7, 0.5, 0.4, 0.2, -0.9, 0.8], "la": [-0.8, -0.2, 0.5, -0.2, 0.2, -1.0, 0.9], "op": [0.5, 0.45], "re": [-0.9, -0.3, -0.4], "le": [0.9, -0.3, -0.3],
		"rf": [-0.12, 0.05, -14, 0, 0], "lf": [0.13, -0.05, 18, 0, 0], "rk": [-0.2, 0, 1], "lk": [0.25, 0, 1]}
	var o := func(b: Dictionary) -> Dictionary: return stand.merged(b, true)
	var c := {}
	c["Idle"] = {"loop": 9.0, "at": [[0.0, stand], [2.6, o.call({"look": [14, 12, 2]})], [4.6, o.call({"look": [10, 14, 3], "cr": [-3, 21, 3]})], [6.8, o.call({"look": [-4, 6, 1]})]]}
	SliceGestures.fill(c, stand, {"Talk_1": "self", "Talk_2": "give", "Talk_3": "there", "Talk_Ask": "ask", "Talk_Loud": ["insist", {}], "Hear_1": "nod", "Hear_2": "tilt"}, {"slow": 1.2, "amp": 0.75})
	c["Walk"] = SliceGait.make({"pace": 1.05, "round": 1.15, "carry": 0.66, "wide": 0.08, "out": 10.0, "lift": 0.05, "kick": 22.0, "strike": 10.0, "push": 30.0, "low": 0.07, "bob": 0.014, "roll": 0.02,
		"twist": 5.0, "chest": 4.0, "tilt": 2.0, "lean": 5, "bend": 14, "nod": 3.0, "arm": [0.27, -0.55, 0.12, 0.14, 0.04], "le": [0.8, -0.1, -0.7], "op": [0.4, 0.4]})
	c["Walk_Formal"] = c["Walk"]
	return c
