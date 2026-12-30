extends RefCounted
## Trijata, old, a rakshasi and kind: the only one in the grove who is on Sita's side. A little bent, her
## hands folded before her when she does not need them; she comes near softly and never points at anybody.

const LIFE := {"breath": 3.9, "deep": 1.0, "sway": 7.6, "wide": 0.008}
const TEMPER := {"slow": 1.3, "soft": 0.8}


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var stand := {"free": [1.0], "hip": [-0.02, -0.045, -0.01], "hr": [-3, 5, -1], "cr": [-2, 11, 1], "look": [0, 5], "op": [0.35, 0.35],
		"rh": [-0.07, -0.40, 0.28], "lh": [0.07, -0.42, 0.26], "ra": [0.7, -0.5, 0.4, 0.2, 0.3, -0.9, 0.8], "la": [-0.7, -0.5, 0.4, -0.2, 0.3, -0.9, 0.8], "re": [-0.9, -0.2, -0.4], "le": [0.9, -0.2, -0.4],
		"rf": [-0.11, 0.0, -14, 0, 0], "lf": [0.12, 0.02, 14, 0, 0], "rk": [-0.2, 0, 1], "lk": [0.2, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 8.6, "at": [[0.0, stand], [2.9, o.call(stand, {"look": [9, 9, -3]})], [5.8, o.call(stand, {"look": [-10, 4, 2], "cr": [-3, 9, 1]})]]}
	SliceGestures.fill(c, stand, {"Talk_1": "give", "Talk_2": "self", "Talk_3": "there", "Talk_Ask": "ask", "Talk_Loud": ["insist", {}], "Hear_1": "nod", "Hear_2": "tilt"}, {"slow": 1.25, "amp": 0.75})
	c["Walk"] = SliceGait.make({"pace": 0.95, "round": 1.18, "carry": 0.68, "wide": 0.075, "out": 10.0, "lift": 0.035, "kick": 14.0, "strike": 8.0, "push": 24.0, "low": 0.05, "bob": 0.010, "roll": 0.022,
		"twist": 4.0, "chest": 3.0, "tilt": 2.0, "lean": 4, "bend": 11, "nod": 5.0, "arm": [0.26, -0.56, 0.12, 0.08, 0.03], "le": [0.8, -0.1, -0.7], "op": [0.4, 0.4]})
	c["Walk_Formal"] = c["Walk"]
	c.merge(SliceShared.of(stand, TEMPER))
	c.merge(SliceFestive.of("woman", stand, TEMPER))
	return c
