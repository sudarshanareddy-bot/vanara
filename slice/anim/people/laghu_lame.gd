extends RefCounted
## Laghu after Angada's blow: the right leg does not carry him, a stick in his left hand does. A step, a dragging
## foot, the stick. He is the same boy, and he does not want to be helped. SliceManners.lame says when.

const LIFE := {"breath": 2.8, "deep": 1.0, "sway": 5.6, "wide": 0.008}
const TEMPER := {"slow": 1.0, "soft": 0.9}
const BLOWS := {"k1": {"clip": "Blow_1", "from": 0.0, "hit": 0.66, "to": 1.15, "snap": 1.25}}
const LONG := 0.88 ## of his stick, from the fist down


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	# on the left leg and the stick; the right one only touches the ground
	var stand: Dictionary = o.call(SliceGestures.stick([0.36, 0.17], [0.33, 0.19], LONG, "L"), {"hip": [0.055, -0.045, 0.0], "hr": [6, 3, 4], "cr": [-3, 5, -1], "look": [0, 0], "free": [1.0], "op": [0.5, 0.0],
		"rh": [-0.30, -0.650, 0.07], "re": [-0.7, -0.1, -0.7], "le": [0.8, -0.5, -0.5],
		"rf": [-0.15, 0.11, -26, 0, 9], "lf": [0.10, -0.01, 12, 0, 0], "rk": [-0.25, 0, 1], "lk": [0.12, 0, 1]})
	var c := {}
	c["Idle"] = {"loop": 7.0, "at": [[0.0, stand], [2.0, o.call(stand, {"look": [12, -3]})], [3.6, o.call(stand, {"look": [8, 3], "hip": [0.045, -0.05, 0.0]})], [5.2, o.call(stand, {"look": [-8, 0]})]]}
	SliceGestures.fill(c, stand, {
		"Idle_2": ["sky", {}], "Idle_3": ["scratch", {}],
		"Talk_1": "give", "Talk_2": "there", "Talk_3": "self", "Talk_4": "away",
		"Talk_Ask": "ask", "Talk_Loud": ["loud", {"amp": 0.8}],
		"Hear_1": "nod", "Hear_2": "tilt", "Hear_3": "down",
		"Wave": "Wave", "Lookout": "Lookout", "Cheer": ["loud", {}]}, {"slow": 0.95, "amp": 0.9})
	# he bends down and rubs the leg
	c["Idle_1"] = SliceManners._from(stand, 4.6, [
		[0.9, {"hr": [2, 22, 5], "cr": [-6, 22, 2], "look": [-10, 30], "rh": [-0.16, -0.56, 0.24], "ra": [0.3, -1, 0.2, 0.2, -0.2, -1, 0.9], "op": [0.6, 0.0], "hip": [0.055, -0.06, -0.05]}],
		[1.4, {"hr": [2, 24, 5], "cr": [-6, 24, 2], "look": [-10, 32], "rh": [-0.16, -0.63, 0.22], "ra": [0.3, -1, 0.2, 0.2, -0.2, -1, 0.9], "op": [0.5, 0.0], "hip": [0.055, -0.065, -0.05]}],
		[1.9, {"hr": [2, 22, 5], "cr": [-6, 22, 2], "look": [-10, 30], "rh": [-0.16, -0.55, 0.24], "ra": [0.3, -1, 0.2, 0.2, -0.2, -1, 0.9], "op": [0.6, 0.0], "hip": [0.055, -0.06, -0.05]}],
		[2.4, {"hr": [2, 24, 5], "cr": [-6, 24, 2], "look": [-10, 32], "rh": [-0.16, -0.63, 0.22], "ra": [0.3, -1, 0.2, 0.2, -0.2, -1, 0.9], "op": [0.5, 0.0], "hip": [0.055, -0.065, -0.05]}],
		[3.3, {"look": [4, -2]}]])
	c["Walk"] = SliceGait.make(limp({"pace": 1.05, "round": 1.22, "low": 0.045, "lean": 4.0, "bend": 5.0, "nod": 5.0, "arm": [0.31, -0.630, 0.05, 0.13, 0.05]}, 0.075))
	c["Walk_Formal"] = c["Walk"]
	# he can't run; this is how he hurries
	c["Jog_Fwd"] = SliceGait.make(limp({"pace": 2.5, "round": 0.86, "low": 0.07, "lean": 9.0, "bend": 8.0, "nod": 2.0, "arm": [0.34, -0.42, 0.08, 0.24, 0.12], "kick": 45.0, "lift": 0.12}, 0.10))
	c["Crouch_Fwd"] = SliceGait.make(limp({"pace": 1.1, "round": 1.2, "low": 0.17, "lean": 14.0, "bend": 16.0, "nod": 2.0, "arm": [0.31, -0.46, 0.14, 0.10, 0.05]}, 0.05))
	c["Crouch_Idle"] = {"loop": 4.0, "at": [[0.0, o.call(stand, {"hip": [0.05, -0.20, -0.04], "hr": [6, 14, 3], "cr": [-3, 16, 0], "look": [0, -2], "rh": [-0.28, -0.44, 0.22]})],
		[2.0, o.call(stand, {"hip": [0.05, -0.19, -0.04], "hr": [6, 14, 3], "cr": [-3, 15, 0], "look": [16, -3], "rh": [-0.28, -0.44, 0.22]})]]}
	var ready: Dictionary = o.call(stand, {"free": [0.0], "op": [0, 0], "hip": [0.055, -0.08, 0.0], "cr": [-8, 9, 0], "look": [0, 0], "rh": [-0.36, -0.36, 0.12], "rw": [-0.15, -0.9, 0.25, 1.0]})
	c["Sword_Idle"] = {"loop": 1.6, "at": [[0.0, ready], [0.4, o.call(ready, {"rw": [-0.05, -0.85, 0.5, 1.0]})], [0.8, o.call(ready, {"hip": [0.055, -0.065, 0.0]})], [1.2, o.call(ready, {"rw": [-0.2, -0.95, -0.1, 1.0]})]]}
	c["Blow_1"] = {"hit": 0.66, "at": SliceManners.file_of("laghu").whirl(o.call(stand, {"free": [0.0], "op": [0, 0]}), true)}
	return c


## A long time on the good left foot, a short one on the right; the stick comes down with the bad leg, and he leans on it.
static func limp(how: Dictionary, dip: float) -> Dictionary:
	var p := how.duplicate()
	var after := 0.60 ## when the bad foot comes down
	var stays := 0.48 ## how long it stays
	p.merge({"wide": 0.09, "out": 8.0, "right_at": after, "carry": 0.74, "strike": 10.0, "push": 38.0, "kick": float(how.get("kick", 24.0)), "lift": float(how.get("lift", 0.07)), "bob": 0.0, "roll": 0.0, "twist": 5.0, "chest": 4.0, "tilt": 0.0, "op": [0.4, 0.0], "le": [0.8, -0.5, -0.5],
		"right": {"carry": stays, "lift": 0.022, "kick": 26.0, "push": 30.0, "strike": 0.0, "out": 24.0, "wide": 0.115}}, true)
	p.with = {"lw": [0.0, 1.0, 0.0, 1.0, 1.0], "free": [1.0], "op": [0.4, 0.0], "le": [0.8, -0.5, -0.5]}
	var step: float = p.pace * p.round * stays
	p.also = func(u: float, m: Dictionary) -> void:
		var k := fposmod(u - after, 1.0) # how long since the bad foot came down
		var weak := sin(PI * clampf(k / stays, 0.0, 1.0)) # he is on it
		weak *= weak
		var drag := sin(PI * clampf((k - stays) / (1.0 - stays), 0.0, 1.0)) # he pulls it after him
		m.hip = [0.03 + 0.030 * drag + 0.020 * weak, -float(p.low) - dip * weak + 0.022 * drag, 0.03 * sin(TAU * (k - 0.1))]
		m.hr = [m.hr[0], float(p.lean) + 5.0 * weak, 5.0 * weak - 7.0 * drag] # the hip of the dragging leg comes up
		m.cr = [m.cr[0], float(p.bend) + 5.0 * weak, -9.0 * weak + 5.0 * drag]
		m.look = [0.0, float(p.nod) + 5.0 * weak]
		# the stick: on the ground with the bad foot, then it swings forward
		var z: float
		var up := 0.0
		if k < stays:
			z = step * (0.62 - k / stays)
		else:
			var s := smoothstep(0.0, 1.0, (k - stays) / (1.0 - stays))
			z = step * lerpf(-0.38, 0.62, s)
			up = 0.05 * drag
		var fist := [0.35, 0.10 + z * 0.32]
		var at := SliceGestures.stick(fist, [0.33, 0.12 + z], LONG, "L")
		m.lh = at.lh
		m.lh[1] += up
		m.lw = at.lw
	return p
