extends RefCounted
## The old rakshasa mother of chapter 11: her back is bent, her hands are never empty, and she
## does not look up when somebody comes to the gate, because it is never him.
## Until she has a body of her own she wears the vanara mother's.

const BODY := "mother"
const LIFE := {"breath": 3.8, "deep": 1.1, "sway": 7.0, "wide": 0.009}


static func clips() -> Dictionary:
	var stand := {"free": [1.0], "hip": [0.02, -0.06, -0.02], "hr": [4, 6, 1], "cr": [2, 19, -2], "look": [0, 8], "op": [0.35, 0.35],
		"rh": [-0.10, -0.34, 0.30], "lh": [0.10, -0.36, 0.28], "ra": [0.7, -0.4, 0.5, 0.2, 0.3, -0.9, 0.8], "la": [-0.7, -0.4, 0.5, -0.2, 0.3, -0.9, 0.8], "re": [-0.9, -0.3, -0.4], "le": [0.9, -0.3, -0.4],
		"rf": [-0.11, 0.02, -14, 0, 0], "lf": [0.12, -0.02, 14, 0, 0], "rk": [-0.2, 0, 1], "lk": [0.2, 0, 1]}
	var slow := {"slow": 1.35, "soft": 0.85}
	var c := {}
	c["Idle"] = {"loop": 8.0, "at": [[0.0, stand], [2.6, stand.merged({"look": [12, 10]}, true)], [5.4, stand.merged({"look": [-9, 6], "cr": [0, 17, 1]}, true)]]}
	SliceGestures.fill(c, stand, {"Talk_1": "give", "Talk_2": "there", "Talk_3": "self", "Talk_Ask": "ask", "Talk_Loud": ["insist", {}], "Hear_1": "nod", "Hear_2": "tilt"}, {"slow": 1.25, "amp": 0.8})
	c["Walk"] = SliceGait.make({"pace": 0.85, "round": 1.26, "carry": 0.70, "wide": 0.09, "out": 12.0, "lift": 0.035, "kick": 14.0, "strike": 8.0, "push": 24.0, "low": 0.07, "bob": 0.010, "roll": 0.030,
		"twist": 4.0, "chest": 3.0, "tilt": 2.0, "lean": 6, "bend": 20, "nod": 6.0, "arm": [0.26, -0.56, 0.14, 0.08, 0.03], "le": [0.8, -0.1, -0.7], "op": [0.4, 0.4]})
	c["Walk_Formal"] = c["Walk"]
	c.merge(SliceShared.of(stand, slow))
	c.merge(SliceFestive.of("woman", stand, slow))
	return c
