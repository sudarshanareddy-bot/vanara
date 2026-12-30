extends RefCounted
## Chapala, first of Angada's friends: a scout. Light, quick, awake; she stands with her weight on one leg,
## ready to go, sees everything first, and says it straight. The spear is part of her.

const LIFE := {"breath": 3.2, "deep": 0.8, "sway": 6.4, "wide": 0.008}
const TEMPER := {"slow": 0.88, "soft": 1.0}
const BLOWS := {
	"s1": {"clip": "Blow_1", "from": 0.0, "hit": 0.34, "to": 0.86, "snap": 1.25},
	"s2": {"clip": "Blow_2", "from": 0.0, "hit": 0.42, "to": 1.06, "snap": 1.25},
	"s3": {"clip": "Blow_3", "from": 0.0, "hit": 0.64, "to": 1.30, "snap": 1.25}}


static func clips() -> Dictionary:
	var o := func(a: Dictionary, b: Dictionary) -> Dictionary: return a.merged(b, true)
	var stand := {"hip": [-0.035, -0.03, 0.0], "hr": [-10, 2, -4], "cr": [6, -2, 5], "look": [2, -1], "free": [1.0], "op": [0.5, 0.5],
		"rh": [-0.27, -0.630, 0.03], "lh": [0.28, -0.615, 0.08], "re": [-0.6, 0.0, -0.8], "le": [0.6, -0.1, -0.8],
		"rf": [-0.10, -0.03, -14, 0, 0], "lf": [0.12, 0.15, 14, 0, 0], "rk": [-0.12, 0, 1], "lk": [0.15, 0, 1]}
	# the spear stands beside her, its foot by her own
	var armed: Dictionary = o.call(stand, o.call(SliceGestures.stick([-0.33, 0.20], [-0.30, 0.16], 0.80), {"re": [-0.8, -0.6, -0.4], "op": [0, 0.5], "cr": [2, -1, 3], "hr": [-6, 2, -3]}))
	var ready := {"hip": [0.0, -0.17, -0.03], "hr": [-42, 8, 0], "cr": [-12, 6, 0], "look": [0, 2], "free": [0.0], "op": [0, 0],
		"rh": [-0.17, -0.40, 0.14], "rw": [0.13, 0.20, 1.0, 1.0], "on": [1, 0.44], "lh": [0.2, -0.2, 0.4], "re": [-0.9, -0.2, -0.6], "le": [0.8, -0.8, 0.1],
		"lf": [0.10, 0.30, 4, 0, 0], "rf": [-0.14, -0.26, -58, 0, 8], "lk": [0.2, 0, 1], "rk": [-0.6, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 6.4, "at": [[0.0, stand], [2.2, o.call(stand, {"look": [16, -2]})], [3.4, o.call(stand, {"look": [14, -1]})], [4.4, o.call(stand, {"look": [-8, 0]})]]}
	c["Arms_Idle"] = {"loop": 9.6, "at": [[0.0, armed], [1.8, o.call(armed, {"look": [24, -2], "cr": [6, -1, 3]})], [3.4, o.call(armed, {"look": [26, 0], "cr": [6, -1, 3]})],
		[4.4, o.call(armed, {"look": [0, 3], "hip": [0.03, -0.035, 0.0], "hr": [-2, 2, 3], "cr": [0, 0, -3]})], [6.2, o.call(armed, {"look": [-26, -3], "hip": [0.03, -0.035, 0.0], "hr": [-2, 2, 3], "cr": [-6, -1, -3]})],
		[7.6, o.call(armed, {"look": [-22, 0], "hip": [0.03, -0.035, 0.0], "hr": [-2, 2, 3], "cr": [-5, 0, -3]})]]}
	SliceGestures.fill(c, stand, {
		"Idle_1": ["round", {"slow": 0.85}], "Idle_2": ["Lookout", {"slow": 0.9}], "Idle_3": "cloth",
		"Talk_1": ["give", {"side": "L"}], "Talk_2": ["there", {}], "Talk_3": ["insist", {"amp": 0.85}], "Talk_4": ["self", {"amp": 0.9}], "Talk_5": "hush",
		"Talk_Ask": ["ask", {"side": "L"}], "Talk_Loud": ["throw", {"amp": 0.85}],
		"Hear_1": "hips", "Hear_2": "tilt", "Hear_3": "nod",
		"Wave": "Wave", "Lookout": "Lookout", "Drink": "Drink", "Count": "count", "Cheer": "Cheer", "Startle": "Startle"}, {"slow": 0.92})
	# narrow steps, one before the other, a quiet head
	var walk := {"pace": 1.5, "round": 0.98, "carry": 0.61, "wide": 0.045, "out": 5.0, "lift": 0.07, "kick": 28.0, "push": 46.0, "low": 0.03, "bob": 0.020, "roll": 0.020,
		"twist": 10.0, "chest": 6.0, "tilt": 5.0, "lean": 2.0, "bend": -2.0, "nod": 0.0, "arm": [0.27, -0.615, 0.04, 0.20, 0.07], "re": [-0.4, -0.1, -0.9], "le": [0.4, -0.1, -0.9], "op": [0.5, 0.5]}
	c["Walk"] = SliceGait.make(walk)
	c["Walk_Formal"] = c["Walk"]
	# the spear lies on her shoulder
	c["Arms_Walk"] = SliceGait.make(o.call(walk, {"with": {"free": [0.0], "op": [0, 0.5], "re": [-0.8, -0.8, 0.0], "rw": [-0.10, 0.62, -0.78],
		"rh": func(u: float) -> Array: return [-0.20, -0.18 + 0.008 * sin(2.0 * TAU * (u - 0.1)), 0.25]}}))
	var run := {"pace": 5.9, "round": 0.62, "carry": 0.30, "front": 0.34, "wide": 0.045, "out": 3.0, "lift": 0.27, "kick": 98.0, "strike": 2.0, "push": 62.0, "low": 0.07, "bob": 0.048, "roll": 0.008,
		"twist": 14.0, "chest": 11.0, "tilt": 4.0, "lean": 14.0, "bend": 5.0, "nod": 1.0, "late": 0.02, "arm": [0.27, -0.27, 0.10, 0.30, 0.14], "re": [-0.6, -0.4, -0.9], "le": [0.6, -0.4, -0.9], "op": [0.2, 0.2]}
	c["Jog_Fwd"] = SliceGait.make(run)
	# the spear low in one hand, its point before her, as a hunter carries it
	c["Arms_Run"] = SliceGait.make(o.call(run, {"with": {"free": [0.0], "op": [0, 0.2], "re": [-0.6, 0.0, -0.9],
		"rw": func(u: float) -> Array: return [0.05, 0.10 + 0.05 * sin(2.0 * TAU * u), 1.0, 1.0],
		"rh": func(u: float) -> Array: return [-0.33, -0.47 + 0.025 * sin(2.0 * TAU * (u - 0.1)), 0.06 + 0.13 * cos(TAU * (u - 0.02))]}}))
	# ---- fighting: side on, small behind the point
	c["Spear_Ready"] = {"loop": 1.5, "at": [[0.0, ready], [0.75, o.call(ready, {"hip": [0.0, -0.13, 0.0], "rh": [-0.17, -0.37, 0.16], "rw": [0.10, 0.24, 1.0, 1.0], "rf": [-0.14, -0.26, -58, 0, 16]})]]}
	# a thrust: hips, shoulder, and the long arm behind it
	c["Blow_1"] = {"hit": 0.34, "at": [
		[0.00, ready],
		[0.17, o.call(ready, {"hip": [-0.02, -0.21, -0.14], "hr": [-54, 6, 2], "cr": [-20, 2, 2], "rh": [-0.24, -0.33, -0.06], "rw": [0.10, 0.12, 1.0, 1.0], "lf": [0.10, 0.30, 4, 0.04, -6]})],
		[0.28, o.call(ready, {"hip": [0.02, -0.21, 0.16], "hr": [-20, 14, -1], "cr": [0, 10, -2], "rh": [-0.17, -0.27, 0.32], "rw": [0.02, 0.10, 1.0, 1.0], "lf": [0.10, 0.60, 2, 0.0, -10], "rf": [-0.14, -0.24, -48, 0, 34], "on": [0.8, 0.40]})],
		[0.34, o.call(ready, {"hip": [0.03, -0.24, 0.30], "hr": [4, 19, -2], "cr": [18, 13, -4], "rh": [-0.06, -0.12, 0.60], "rw": [0.0, 0.08, 1.0, 1.0], "lh": [0.30, -0.34, 0.10], "on": [0, 0.30], "lf": [0.10, 0.64, 2, 0, 0], "rf": [-0.14, -0.22, -40, 0, 48]})],
		[0.44, o.call(ready, {"hip": [0.03, -0.24, 0.31], "hr": [6, 19, -2], "cr": [20, 13, -4], "rh": [-0.06, -0.12, 0.61], "rw": [0.0, 0.07, 1.0, 1.0], "lh": [0.36, -0.36, -0.06], "on": [0, 0.30], "lf": [0.10, 0.64, 2, 0, 0], "rf": [-0.14, -0.22, -40, 0, 48]})],
		[0.86, o.call(ready, {"hip": [0.0, -0.17, 0.05]})]]}
	# the shaft goes round low, from her right to her left, and takes their feet
	c["Blow_2"] = {"hit": 0.42, "at": [
		[0.00, ready],
		[0.20, o.call(ready, {"hip": [-0.06, -0.24, -0.08], "hr": [-66, 10, 4], "cr": [-38, 4, 4], "look": [8, 4], "rh": [-0.34, -0.24, -0.04], "rw": [-0.85, 0.25, -0.35], "on": [1, 0.34], "lf": [0.12, 0.26, 0, 0.05, 6]})],
		[0.33, o.call(ready, {"hip": [0.0, -0.28, 0.10], "hr": [-20, 16, 0], "cr": [-16, 12, 0], "rh": [-0.36, -0.26, 0.28], "rw": [-0.95, -0.10, 0.45], "on": [0.7, 0.30], "lf": [0.14, 0.50, 10, 0, -6], "rf": [-0.16, -0.24, -36, 0, 30]})],
		[0.42, o.call(ready, {"hip": [0.05, -0.29, 0.20], "hr": [18, 18, -3], "cr": [12, 14, -3], "rh": [-0.12, -0.26, 0.52], "rw": [-0.25, -0.14, 1.0], "on": [0, 0.30], "lh": [0.42, -0.24, 0.06], "lf": [0.14, 0.52, 14, 0, 0], "rf": [-0.16, -0.22, -16, 0, 46]})],
		[0.54, o.call(ready, {"hip": [0.07, -0.26, 0.22], "hr": [46, 15, -4], "cr": [38, 9, -6], "look": [-6, 3], "rh": [0.18, -0.22, 0.46], "rw": [0.95, 0.05, 0.35], "on": [0, 0.30], "lh": [0.44, -0.18, -0.12], "lf": [0.14, 0.52, 14, 0, 0], "rf": [-0.16, -0.18, 10, 0, 56]})],
		[0.70, o.call(ready, {"hip": [0.06, -0.20, 0.20], "hr": [44, 10, -3], "cr": [36, 4, -5], "rh": [0.16, -0.14, 0.36], "rw": [0.85, 0.50, 0.0], "on": [0, 0.30], "lh": [0.42, -0.24, 0.0], "lf": [0.14, 0.52, 14, 0, 0], "rf": [-0.16, -0.18, 10, 0, 50]})],
		[1.06, o.call(ready, {"hip": [0, -0.17, 0.08], "lf": [0.10, 0.40, 4, 0, 0], "rf": [-0.14, -0.16, -58, 0, 10]})]]}
	# up, the point down, and all of her behind it
	c["Blow_3"] = {"hit": 0.64, "at": [
		[0.00, ready],
		[0.18, o.call(ready, {"hip": [0, -0.36, -0.04], "hr": [-24, 22, 0], "cr": [-8, 14, 0], "look": [0, -6], "rh": [-0.30, -0.30, 0.10], "rw": [0.1, 0.5, 0.9, 1.0]})],
		[0.34, o.call(ready, {"hip": [0, 0.36, 0.12], "hr": [-14, -2, 0], "cr": [-10, -12, 2], "look": [0, 12], "rh": [-0.26, 0.36, 0.10], "rw": [0.05, 0.10, 1.0, 1.0], "on": [0.9, 0.30], "le": [0.9, 0.1, 0.2], "lf": [0.11, 0.14, 4, 0.34, 40], "rf": [-0.12, -0.20, -14, 0.42, 80]})],
		[0.50, o.call(ready, {"hip": [0, 0.50, 0.24], "hr": [-10, -4, 0], "cr": [-12, -18, 2], "look": [0, 26], "rh": [-0.24, 0.44, 0.02], "rw": [0.0, -0.45, 0.9, 1.0], "on": [0.9, 0.30], "le": [0.9, 0.1, 0.2], "lf": [0.11, 0.34, 4, 0.66, 30], "rf": [-0.12, -0.10, -14, 0.70, 84], "lk": [0.2, 0, 1], "rk": [-0.2, 0, 1]})],
		[0.64, o.call(ready, {"hip": [0, -0.30, 0.34], "hr": [6, 26, 0], "cr": [8, 24, 0], "look": [0, 26], "rh": [-0.08, -0.12, 0.54], "rw": [0.0, -0.55, 0.85, 1.0], "on": [0.9, 0.34], "lf": [0.13, 0.62, 6, 0, 0], "rf": [-0.15, 0.0, -26, 0, 46]})],
		[0.82, o.call(ready, {"hip": [0, -0.34, 0.34], "hr": [6, 28, 0], "cr": [8, 26, 0], "look": [0, 20], "rh": [-0.08, -0.15, 0.52], "rw": [0.0, -0.55, 0.85, 1.0], "on": [0.9, 0.34], "lf": [0.13, 0.62, 6, 0, 0], "rf": [-0.15, 0.0, -26, 0, 46]})],
		[1.30, o.call(ready, {"hip": [0, -0.17, 0.12], "lf": [0.10, 0.44, 4, 0, 0], "rf": [-0.14, -0.12, -58, 0, 10]})]]}
	return c
