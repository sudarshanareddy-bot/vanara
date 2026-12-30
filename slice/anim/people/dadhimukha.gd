extends RefCounted
## Dadhimukha, keeper of the king's honey: an old gardener with a short temper and a soft heart. The stick is for pointing at trees.

const LIFE := {"breath": 2.9, "deep": 1.4, "sway": 6.0, "wide": 0.010}
const TEMPER := {"slow": 1.0, "soft": 1.0}


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var stand: Dictionary = {"rh": [-0.30, -0.44, 0.25], "rw": [-0.22, 0.95, 0.10, 0.0], "free": [0.0], "hip": [-0.03, -0.075, -0.02], "hr": [-4, 5, -2], "cr": [-2, 15, 2], "look": [0, 6], "op": [0.0, 0.5],
		"lh": [0.30, -0.600, 0.16], "re": [-0.8, -0.6, -0.4], "le": [0.8, -0.1, -0.7],
		"rf": [-0.14, 0.02, -18, 0, 0], "lf": [0.15, -0.02, 18, 0, 0], "rk": [-0.25, 0, 1], "lk": [0.25, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 8.0, "at": [[0.0, stand], [2.40, o.call(stand, {"look": [12, 6]})], [4.00, o.call(stand, {"look": [9.600000000000001, 8]})], [5.76, o.call(stand, {"look": [-14, 3]})]]}
	SliceGestures.fill(c, stand, {"Idle_1": "round", "Idle_2": "sky", "Idle_3": ["brow", {"side": "L"}],
		"Talk_1": "scold", "Talk_2": "there", "Talk_3": "away", "Talk_4": "give", "Talk_Ask": "ask",
		"Hear_1": "no", "Hear_2": "tilt", "Hear_3": "nod", "Wave": "Wave", "Lookout": "Lookout", "Cheer": "loud"}, {"slow": 0.95, "side": "L"})
	c["Walk"] = SliceGait.make({"pace": 1.15, "round": 1.04, "carry": 0.68, "wide": 0.10, "out": 14.0, "lift": 0.04, "kick": 16.0, "strike": 8.0, "push": 26.0, "low": 0.075, "bob": 0.010, "roll": 0.026,
		"twist": 4.0, "chest": 3.0, "tilt": 2.0, "lean": 6, "bend": 15, "nod": 6.0, "arm": [0.30, -0.580, 0.14, 0.09, 0.03], "le": [0.8, -0.1, -0.7], "op": [0, 0.5], "with": {"free": [0.0], "op": [0, 0.5], "re": [-0.8, -0.5, -0.5], "rw": [-0.22, 0.95, 0.10, 0.0], "rh": func(u: float) -> Array: return [-0.31, -0.42 + 0.012 * sin(2.0 * TAU * (u - 0.1)), 0.24 + 0.05 * cos(TAU * u)]}})
	c["Walk_Formal"] = c["Walk"]
	c["Jog_Fwd"] = SliceGait.make({"pace": 2.64, "round": 0.62, "carry": 0.56, "wide": 0.10, "out": 13.0, "lift": 0.07, "kick": 30.0, "strike": 6.0, "push": 38.0, "low": 0.10, "bob": 0.016, "roll": 0.024,
		"twist": 6.0, "chest": 4.0, "lean": 9, "bend": 15, "nod": 1.0, "arm": [0.33, -0.38, 0.16, 0.14, 0.06], "le": [0.8, -0.3, -0.7], "op": [0, 0.3], "with": {"free": [0.0], "op": [0, 0.5], "re": [-0.8, -0.5, -0.5], "rw": [-0.22, 0.95, 0.10, 0.0], "rh": func(u: float) -> Array: return [-0.31, -0.42 + 0.012 * sin(2.0 * TAU * (u - 0.1)), 0.24 + 0.05 * cos(TAU * u)]}})
	# up goes the stick, and shakes
	var raised := {"rh": [-0.34, 0.24, 0.24], "rw": [-0.12, 1.0, 0.25, 0.0], "re": [-1, -0.1, 0.1], "cr": [-4, 2, 3], "look": [0, -5], "hip": [-0.01, -0.03, 0.02]}
	c["Talk_Loud"] = SliceManners._from(stand, 3.2, [
		[0.5, raised], [0.72, raised.merged({"rh": [-0.32, 0.17, 0.32], "rw": [-0.05, 0.9, 0.6, 0.0], "cr": [0, 8, 3]}, true)], [0.94, raised],
		[1.16, raised.merged({"rh": [-0.32, 0.17, 0.32], "rw": [-0.05, 0.9, 0.6, 0.0], "cr": [0, 8, 3]}, true)], [1.40, raised], [2.0, raised.merged({"rh": [-0.34, 0.06, 0.28], "look": [2, 3], "cr": [-2, 8, 2]}, true)]])
	# one tree after the other: this one, and that one, and that one
	c["Point_Trees"] = SliceManners._from(stand, 5.0, [
		[0.6, {"rh": [-0.44, 0.0, 0.42], "rw": [-0.7, 0.25, 0.8, 0.0], "look": [-38, -4], "cr": [-10, 6, 0]}], [1.3, {"rh": [-0.44, -0.02, 0.42], "rw": [-0.7, 0.22, 0.8, 0.0], "look": [-38, -3], "cr": [-10, 7, 0]}],
		[1.9, {"rh": [-0.20, 0.02, 0.52], "rw": [0.0, 0.3, 1.0, 0.0], "look": [0, -6], "cr": [0, 5, 0]}], [2.6, {"rh": [-0.20, 0.0, 0.52], "rw": [0.0, 0.26, 1.0, 0.0], "look": [0, -5], "cr": [0, 6, 0]}],
		[3.2, {"rh": [0.02, 0.0, 0.50], "rw": [0.7, 0.3, 0.7, 0.0], "look": [36, -5], "cr": [16, 5, 0]}], [4.0, {"rh": [0.02, -0.02, 0.50], "rw": [0.7, 0.26, 0.7, 0.0], "look": [36, -3], "cr": [16, 7, 0]}]])
	return c
