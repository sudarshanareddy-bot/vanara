extends RefCounted
## The old people of the crowd: bent, slow, a stick; the free hand still has a lot to say.

const LIFE := {"breath": 3.8, "deep": 1.2, "sway": 7.4, "wide": 0.010}
const TEMPER := {"slow": 1.3, "soft": 0.9}


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var stand: Dictionary = o.call(SliceGestures.stick([-0.33, 0.27], [-0.32, 0.34], 0.88), {"hip": [-0.03, -0.075, -0.02], "hr": [-4, 7, -2], "cr": [-2, 20, 2], "look": [0, 6], "op": [0.0, 0.5],
		"lh": [0.30, -0.600, 0.16], "re": [-0.8, -0.6, -0.4], "le": [0.8, -0.1, -0.7],
		"rf": [-0.14, 0.02, -18, 0, 0], "lf": [0.15, -0.02, 18, 0, 0], "rk": [-0.25, 0, 1], "lk": [0.25, 0, 1]})
	var c := {}
	c["Idle"] = {"loop": 8.0, "at": [[0.0, stand], [2.40, o.call(stand, {"look": [12, 6]})], [4.00, o.call(stand, {"look": [9.600000000000001, 8]})], [5.76, o.call(stand, {"look": [-14, 3]})]]}
	SliceGestures.fill(c, stand, {"Idle_2": "sky", "Idle_3": ["brow", {"side": "L"}],
		"Talk_1": "give", "Talk_2": "scold", "Talk_3": "there", "Talk_4": "self", "Talk_Ask": "ask", "Talk_Loud": ["insist", {}],
		"Hear_1": "nod", "Hear_2": "tilt", "Hear_3": "no", "Wave": "Wave", "Lookout": "Lookout", "Cheer": "loud"}, {"slow": 1.2, "side": "L", "amp": 0.92})
	c["Walk"] = SliceGait.make({"pace": 0.95, "round": 1.24, "carry": 0.68, "wide": 0.10, "out": 14.0, "lift": 0.04, "kick": 16.0, "strike": 8.0, "push": 26.0, "low": 0.075, "bob": 0.010, "roll": 0.026,
		"twist": 4.0, "chest": 3.0, "tilt": 2.0, "lean": 8, "bend": 20, "nod": 6.0, "arm": [0.30, -0.580, 0.14, 0.09, 0.03], "le": [0.8, -0.1, -0.7], "op": [0, 0.5], "with": walks(1.178, 0.88)})
	c["Walk_Formal"] = c["Walk"]
	c["Jog_Fwd"] = SliceGait.make({"pace": 2.18, "round": 0.74, "carry": 0.56, "wide": 0.10, "out": 13.0, "lift": 0.07, "kick": 30.0, "strike": 6.0, "push": 38.0, "low": 0.10, "bob": 0.016, "roll": 0.024,
		"twist": 6.0, "chest": 4.0, "lean": 12, "bend": 20, "nod": 1.0, "arm": [0.33, -0.38, 0.16, 0.14, 0.06], "le": [0.8, -0.3, -0.7], "op": [0, 0.3], "with": walks(1.626, 0.88)})
	# both hands on the stick, and he looks at the road
	c["Idle_1"] = SliceManners._from(stand, 6.0, [
		[0.55, {"on": [0.0, 0.09], "lh": [0.14, -0.36, 0.42], "look": [2, 10]}],
		[1.1, {"on": [1.0, 0.09], "look": [4, 14], "cr": [-4, 23, 0], "hip": [-0.01, -0.08, -0.02]}], [3.0, {"on": [1.0, 0.09], "look": [-12, 10], "cr": [-4, 24, 0], "hip": [-0.01, -0.08, -0.02]}],
		[4.6, {"on": [1.0, 0.09], "look": [10, 4], "cr": [-4, 21, 0], "hip": [-0.01, -0.08, -0.02]}], [5.25, {"on": [0.0, 0.09], "lh": [0.14, -0.36, 0.42]}]])
	return c


## His stick goes with the left foot: down with its heel, on the ground as long as he passes it, then forward again. round: metres he goes in two steps.
static func walks(round: float, long: float) -> Dictionary:
	var at := func(u: float) -> Dictionary:
		var k := fposmod(u, 1.0)
		var on := 0.62
		var step := round * on
		var z := step * (0.6 - k / on) if k < on else step * lerpf(-0.4, 0.6, smoothstep(0.0, 1.0, (k - on) / (1.0 - on)))
		var up := 0.0 if k < on else 0.06 * sin(PI * (k - on) / (1.0 - on))
		var s := SliceGestures.stick([-0.33, 0.24 + z * 0.35], [-0.32, 0.26 + z], long)
		s.rh[1] += up
		return s
	return {"free": [0.0], "op": [0, 0.5], "re": [-0.8, -0.6, -0.4],
		"rh": func(u: float) -> Array: return at.call(u).rh, "rw": func(u: float) -> Array: return at.call(u).rw}
