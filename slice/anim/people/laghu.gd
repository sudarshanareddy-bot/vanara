extends RefCounted
## Laghu, a boy of about ten. He can't stand still: he rocks on his feet, swings his arms, looks up into the trees,
## talks with both arms and walks with a hop. In a fight he is no small warrior: he watches on his toes. After his injury he is slice/anim/people/laghu_lame.gd.

const LIFE := {"breath": 2.3, "deep": 1.0, "sway": 3.0, "wide": 0.016}
const TEMPER := {"slow": 0.8, "soft": 1.15}
const BLOWS := {"k1": {"clip": "Blow_1", "from": 0.0, "hit": 0.66, "to": 1.15, "snap": 1.25}}


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var stand := {"hip": [0.0, -0.03, 0.015], "hr": [4, 2, 0], "cr": [-2, 1, 0], "look": [0, -5], "free": [1.0], "op": [0.5, 0.5],
		"rh": [-0.31, -0.640, 0.08], "lh": [0.31, -0.640, 0.06], "re": [-0.7, -0.1, -0.7], "le": [0.7, -0.1, -0.7],
		"rf": [-0.13, 0.04, -8, 0, 0], "lf": [0.13, -0.02, 10, 0, 0], "rk": [-0.1, 0, 1], "lk": [0.12, 0, 1]}
	var c := {}
	# heel, toe, heel, toe
	c["Idle"] = {"loop": 6.0, "at": [[0.0, stand], [0.9, o.call(stand, {"hip": [0.03, -0.02, 0.03], "rf": [-0.13, 0.04, -8, 0, 14], "look": [10, -10], "hr": [16, 0, 1], "cr": [16, -3, 0], "rh": [-0.24, -0.58, 0.20], "lh": [0.34, -0.60, -0.08]})], [1.7, o.call(stand, {"hip": [0.02, -0.035, 0.0], "look": [12, -6]})],
		[2.6, o.call(stand, {"hip": [-0.03, -0.02, 0.03], "lf": [0.13, -0.02, 10, 0, 14], "look": [-6, -6], "hr": [-10, 0, -1], "cr": [-16, -3, 0], "rh": [-0.34, -0.60, -0.08], "lh": [0.24, -0.58, 0.20]})], [3.5, o.call(stand, {"hip": [-0.02, -0.035, 0.0], "look": [-10, -5]})],
		[4.4, o.call(stand, {"hip": [0.0, 0.0, 0.04], "rf": [-0.13, 0.04, -8, 0, 20], "lf": [0.13, -0.02, 10, 0, 20], "look": [-12, -10], "rh": [-0.34, -0.63, 0.0], "lh": [0.34, -0.63, -0.02]})], [5.1, stand]]}
	SliceGestures.fill(c, stand, {
		"Idle_1": ["scratch", {}], "Idle_2": ["sky", {}], "Idle_3": ["stretch", {"slow": 0.85}],
		"Talk_1": "both", "Talk_2": ["there", {"side": "L"}], "Talk_3": "self", "Talk_4": "count", "Talk_5": "shrug",
		"Talk_Ask": "ask", "Talk_Loud": "throw",
		"Hear_1": "nod", "Hear_2": ["tilt", {"amp": 1.2}], "Hear_3": ["nod", {"amp": 1.2}],
		"Wave": ["Wave", {"slow": 0.85}], "Lookout": "Lookout", "Drink": "Drink", "Count": "count", "Cheer": ["Cheer", {"slow": 0.9}], "Startle": "Startle"}, {"slow": 0.76, "amp": 1.18})
	# a stone goes up and comes down into the same hand
	c["Idle_4"] = SliceManners._from(stand, 3.6, [
		[0.5, {"rh": [-0.24, -0.28, 0.40], "ra": SliceGestures.UP, "op": [0.4, 0.5], "re": [-0.9, -0.6, -0.2], "look": [-6, 10]}],
		[0.8, {"rh": [-0.24, -0.32, 0.40], "ra": SliceGestures.UP, "op": [0.4, 0.5], "re": [-0.9, -0.6, -0.2], "look": [-6, 10], "hip": [0, -0.05, 0]}],
		[1.0, {"rh": [-0.24, -0.10, 0.42], "ra": SliceGestures.UP, "op": [1.0, 0.5], "re": [-0.9, -0.6, -0.2], "look": [-6, -12], "hip": [0, -0.01, 0.02]}],
		[1.5, {"rh": [-0.24, -0.16, 0.42], "ra": SliceGestures.UP, "op": [0.9, 0.5], "re": [-0.9, -0.6, -0.2], "look": [-6, -4]}],
		[1.75, {"rh": [-0.24, -0.31, 0.40], "ra": SliceGestures.UP, "op": [0.1, 0.5], "re": [-0.9, -0.6, -0.2], "look": [-6, 11], "hip": [0, -0.05, 0]}],
		[2.4, {"rh": [-0.25, -0.28, 0.38], "ra": SliceGestures.UP, "op": [0.1, 0.5], "re": [-0.9, -0.6, -0.2], "look": [2, 0]}]])
	# up on every step as if the road were a branch
	var walk := {"pace": 1.55, "round": 0.86, "carry": 0.57, "wide": 0.07, "out": 5.0, "lift": 0.11, "kick": 38.0, "push": 58.0, "low": 0.015, "bob": 0.044, "roll": 0.016,
		"twist": 10.0, "chest": 13.0, "tilt": 3.0, "lean": 3.0, "bend": -2.0, "nod": -4.0, "late": 0.02, "arm": [0.31, -0.610, 0.06, 0.28, 0.13], "re": [-0.6, -0.2, -0.8], "le": [0.6, -0.2, -0.8], "op": [0.5, 0.5]}
	c["Walk"] = SliceGait.make(walk)
	c["Walk_Formal"] = c["Walk"]
	c["Jog_Fwd"] = SliceGait.make({"pace": 5.6, "round": 0.56, "carry": 0.29, "front": 0.36, "wide": 0.06, "out": 3.0, "lift": 0.32, "kick": 105.0, "strike": 0.0, "push": 66.0, "low": 0.05, "bob": 0.058, "roll": 0.012,
		"twist": 13.0, "chest": 17.0, "tilt": 4.0, "lean": 8.0, "bend": 0.0, "nod": -6.0, "late": 0.01, "arm": [0.33, -0.22, 0.12, 0.32, 0.20], "re": [-0.8, -0.4, -0.8], "le": [0.8, -0.4, -0.8], "op": [0.2, 0.4]})
	# while the others fight: up on his toes to see past them, down again, a duck of the head; the sling hangs forgotten in his fist
	var watch: Dictionary = o.call(stand, {"free": [0.0], "op": [0, 0.35], "hip": [0.0, -0.05, 0.02], "hr": [-8, 5, 0], "cr": [-4, 4, 0], "look": [0, -3], "rh": [-0.31, -0.56, 0.10], "rw": [-0.10, -0.98, 0.10, 1.0],
		"lh": [0.07, -0.15, 0.29], "la": [-0.3, 0.85, 0.3, -0.8, 0.0, -0.4, 1], "le": [0.9, -0.7, 0], "lf": [0.12, 0.08, 6, 0, 0], "rf": [-0.12, -0.06, -14, 0, 4]})
	c["Sword_Idle"] = {"loop": 3.4, "at": [[0.0, watch], [0.45, o.call(watch, {"hip": [0.05, 0.02, 0.05], "cr": [2, 2, -5], "look": [6, -9, -6], "lf": [0.12, 0.08, 6, 0, 24], "rf": [-0.12, -0.06, -14, 0, 28]})],
		[1.1, o.call(watch, {"hip": [0.05, 0.015, 0.05], "cr": [4, 2, -5], "look": [-4, -8, -6], "lf": [0.12, 0.08, 6, 0, 22], "rf": [-0.12, -0.06, -14, 0, 26]})],
		[1.5, watch], [1.8, o.call(watch, {"hip": [-0.03, -0.13, 0.0], "cr": [-8, 13, 3], "look": [-4, 3, 3], "lh": [0.08, -0.10, 0.30]})], [2.3, o.call(watch, {"hip": [-0.05, 0.0, 0.03], "cr": [-10, 3, 5], "look": [-8, -7, 6], "rf": [-0.12, -0.06, -14, 0, 20]})]]}
	# twice round over his head, then the whole boy goes after the stone
	c["Blow_1"] = {"hit": 0.66, "at": whirl(o.call(stand, {"free": [0.0]}), false)}
	return c


## The sling: round, round, and away. still: he stays on his good leg and his stick.
static func whirl(stand: Dictionary, still: bool) -> Array:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var at := [[0.0, stand]]
	var body := {"hip": [-0.02, -0.08, -0.05], "hr": [-34, 0, 0], "cr": [-20, -6, 3], "look": [0, -4], "re": [-1, 0.1, 0.1],
		"lh": [0.20, -0.06, 0.46], "le": [0.9, -0.6, 0], "op": [0, 0.6], "lf": [0.13, 0.26, 6, 0, 0], "rf": [-0.14, -0.18, -46, 0, 8]}
	if still:
		body = {"hip": [0.05, -0.06, 0.0], "hr": [-14, 0, 2], "cr": [-22, -5, 5], "look": [0, -3], "re": [-1, 0.1, 0.1]}
	for i in 7: # the fist goes a small way round, the pouch a long one
		var a := TAU * (i / 4.0) + 0.6
		at.append([0.12 + i * 0.066, o.call(stand, o.call(body, {"rh": [-0.26 + 0.05 * sin(a), 0.36, 0.05 + 0.05 * cos(a)], "rw": [sin(a) * 1.0, 0.18, cos(a) * 1.0, 1.0]}))])
	var gone := {"hip": [0.03, -0.12, 0.16], "hr": [14, 12, -2], "cr": [22, 14, -4], "look": [0, 2], "rh": [-0.10, 0.10, 0.52], "rw": [0.05, 0.25, 1.0, 1.0], "re": [-1, -0.2, 0],
		"lh": [0.42, -0.30, -0.06], "le": [0.7, -0.1, -0.8], "op": [0, 0.6], "lf": [0.13, 0.36, 4, 0, 0], "rf": [-0.14, -0.14, -30, 0, 46]}
	var after := {"hip": [0.04, -0.13, 0.18], "hr": [26, 14, -3], "cr": [32, 18, -6], "look": [-4, 0], "rh": [0.14, -0.28, 0.42], "rw": [0.7, -0.5, 0.5, 1.0], "re": [-1, -0.2, 0],
		"lh": [0.42, -0.32, -0.10], "le": [0.7, -0.1, -0.8], "op": [0, 0.6], "lf": [0.13, 0.36, 4, 0, 0], "rf": [-0.14, -0.14, -30, 0, 50]}
	if still:
		gone = {"hip": [0.07, -0.08, 0.05], "hr": [6, 7, 3], "cr": [16, 14, 1], "look": [0, 2], "rh": [-0.10, 0.10, 0.52], "rw": [0.05, 0.25, 1.0, 1.0], "re": [-1, -0.2, 0]}
		after = {"hip": [0.07, -0.09, 0.06], "hr": [9, 9, 3], "cr": [24, 18, 0], "look": [-3, 0], "rh": [0.12, -0.28, 0.42], "rw": [0.7, -0.5, 0.5, 1.0], "re": [-1, -0.2, 0]}
	at.append([0.66, o.call(stand, gone)])
	at.append([0.80, o.call(stand, after)])
	at.append([1.15, stand])
	return at
