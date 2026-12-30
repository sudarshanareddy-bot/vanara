extends RefCounted
## Kumbhakarna: a mountain that has just been woken. Everything about him takes its time; his
## head is heavy with sleep, he has to look for what is small, and what he starts he finishes.
## He is eleven metres tall and plays his standing at half speed (slice/boss/giant.gd), so the
## seconds here are short. His arm on the ground and his reaching for a climber are laid by giant.gd.

const B := preload("res://slice/anim/brood.gd")
const LIFE := {"breath": 2.0, "deep": 2.0, "sway": 4.0, "wide": 0.02}


static func clips() -> Dictionary:
	var stand := {"hip": [0.0, -0.07, -0.03], "hr": [-4, 6, 0], "cr": [0, 14, 0], "look": [0, 14],
		"rh": [-0.50, -0.50, 0.10], "ra": [0.0, -1.0, 0.25, -0.5, 0.0, 0.8, 0.45], "re": [-0.9, 0.1, -0.4], "lh": [0.50, -0.50, 0.10], "la": [0.0, -1.0, 0.25, 0.5, 0.0, 0.8, 0.45], "le": [0.9, 0.1, -0.4], "op": [0.4, 0.4],
		"rf": [-0.24, -0.04, -24], "lf": [0.25, 0.08, 24], "rk": [-0.5, 0, 1], "lk": [0.5, 0, 1]}
	# bent over the small thing at his feet, arms away from him to keep his balance
	var ready := B.over(stand, {"hip": [0.0, -0.17, -0.07], "hr": [0, 18, 0], "cr": [4, 26, 0], "look": [0, 14],
		"rh": [-0.60, -0.36, 0.26], "ra": [0.2, -0.7, 0.7, -0.3, 0.3, 0.9, 0.6], "lh": [0.58, -0.38, 0.24], "la": [-0.2, -0.7, 0.7, 0.3, 0.3, 0.9, 0.6], "op": [0.8, 0.8],
		"rf": [-0.27, -0.12, -28], "lf": [0.28, 0.16, 26]})
	var c := {}
	# he nearly falls asleep on his feet, and catches himself
	c["Idle"] = B.still(stand, 5.6, [
		[1.2, {"hip": [0.03, -0.08, -0.03], "hr": [-4, 8, -1], "cr": [-2, 18, -2], "look": [-4, 24]}],
		[2.4, {"hip": [0.04, -0.09, -0.02], "hr": [-4, 9, -1], "cr": [-3, 23, -3], "look": [-6, 36]}],
		[2.8, {"hip": [0.03, -0.05, -0.05], "hr": [-4, 2, 0], "cr": [0, 6, 0], "look": [0, -6]}],
		[3.5, {"hip": [-0.02, -0.06, -0.04], "cr": [6, 10, 1], "look": [16, 2]}],
		[4.5, {"hip": [-0.03, -0.07, -0.03], "cr": [-6, 12, 1], "look": [-14, 8]}]])
	c["Own_Ready"] = B.still(ready, 3.4, [
		[0.9, {"hip": [0.04, -0.18, -0.06], "cr": [12, 28, -2], "look": [16, 18], "rh": [-0.62, -0.32, 0.30]}],
		[1.8, {"hip": [0.0, -0.15, -0.08], "cr": [2, 22, 0], "look": [2, 10]}],
		[2.6, {"hip": [-0.04, -0.18, -0.06], "cr": [-10, 28, 2], "look": [-18, 18], "lh": [0.62, -0.32, 0.28]}]])
	# each step takes the whole of him over to that side, and the belly comes after
	c["Walk"] = B.go(B.over(stand, {"look": [0, 16]}), {"pace": 0.95, "round": 1.7, "carry": 0.66, "wide": 0.22, "out": 20.0, "lift": 0.12, "kick": 10.0, "strike": 8.0, "push": 24.0, "low": 0.09, "bob": 0.034, "roll": 0.085, "twist": 9.0, "chest": 10.0, "tilt": 7.0, "lean": 8.0, "bend": 14.0, "nod": 4.0, "sway": [0.16, 0.16, 0.0], "late": 0.10})
	c["Jog_Fwd"] = c["Walk"]
	# one knee comes up as high as the belly lets it, he hangs there, and the foot falls
	for s: String in ["R", "L"]:
		var o := -1.0 if s == "R" else 1.0
		var up: String = "rf" if s == "R" else "lf"
		var stays: String = "lf" if s == "R" else "rf"
		var near: String = "rh" if s == "R" else "lh"
		var far: String = "lh" if s == "R" else "rh"
		var foot := {"hit": 1.05, "at": []}
		foot.at = B.little(ready, 2.3, [
			[0.34, {"hip": [-0.11 * o, -0.16, -0.05], "hr": [0, 8, 5 * o], "cr": [0, 14, 9 * o], "look": [0, 22], stays: [-0.20 * o, 0.0, -20 * o], up: [0.25 * o, -0.08, 20 * o, 0.02, 24], near: [0.60 * o, -0.28, 0.20], far: [-0.66 * o, -0.22, 0.16]}],
			[0.72, {"hip": [-0.14 * o, -0.06, -0.07], "hr": [-6 * o, -6, 8 * o], "cr": [8 * o, 8, 12 * o], "look": [0, 28], stays: [-0.18 * o, 0.0, -20 * o], up: [0.21 * o, 0.20, 12 * o, 0.48, -8], near: [0.70 * o, 0.0, 0.16], far: [-0.74 * o, 0.10, 0.06]}],
			[0.90, {"hip": [-0.12 * o, -0.05, -0.04], "hr": [-6 * o, -6, 8 * o], "cr": [8 * o, 10, 12 * o], "look": [0, 30], stays: [-0.18 * o, 0.0, -20 * o], up: [0.21 * o, 0.28, 12 * o, 0.50, -10], near: [0.70 * o, 0.04, 0.12], far: [-0.74 * o, 0.12, 0.04]}],
			[1.05, {"hip": [0.05 * o, -0.27, 0.13], "hr": [4 * o, 18, -4 * o], "cr": [0, 26, -6 * o], "look": [0, 24], stays: [-0.20 * o, -0.04, -20 * o], up: [0.26 * o, 0.38, 18 * o], near: [0.58 * o, -0.40, 0.18], far: [-0.62 * o, -0.30, 0.10]}],
			[1.22, {"hip": [0.07 * o, -0.34, 0.15], "hr": [4 * o, 24, -5 * o], "cr": [0, 32, -7 * o], "look": [0, 22], stays: [-0.20 * o, -0.04, -20 * o, 0.0, 10], up: [0.26 * o, 0.38, 18 * o], near: [0.60 * o, -0.48, 0.14], far: [-0.62 * o, -0.44, 0.08]}],
			[1.65, {"hip": [0.04 * o, -0.22, 0.08], "cr": [0, 24, -3 * o], stays: [-0.20 * o, -0.04, -20 * o], up: [0.26 * o, 0.36, 18 * o]}]]).at
		c["Stamp_" + s] = foot
	c["Boss_Stamp"] = c["Stamp_R"]
	# the open hand goes up over his head, he leans after it, and it comes down like a roof
	c["Overhead_Slam"] = B.little(ready, 2.6, [
		[0.30, {"hip": [-0.05, -0.12, -0.10], "hr": [-14, 4, 3], "cr": [-16, 6, 4], "look": [6, 20], "rh": [-0.62, -0.02, 0.16], "op": [0.9, 0.6], "lh": [0.52, -0.30, 0.34]}],
		[0.58, {"hip": [-0.09, -0.06, -0.12], "hr": [-24, -6, 5], "cr": [-26, -10, 8], "look": [14, 24], "rh": [-0.36, 0.50, -0.02], "ra": [0.0, 0.7, 0.7, 0.0, -0.7, 0.7, 0.7], "op": [1.0, 0.6], "lh": [0.46, -0.24, 0.42], "lf": [0.28, 0.22, 22]}],
		[0.70, {"hip": [-0.08, -0.05, -0.10], "hr": [-24, -6, 5], "cr": [-26, -10, 8], "look": [14, 26], "rh": [-0.34, 0.54, 0.0], "ra": [0.0, 0.7, 0.7, 0.0, -0.7, 0.7, 0.7], "op": [1.0, 0.6], "lh": [0.46, -0.24, 0.42], "lf": [0.28, 0.24, 22]}],
		[0.86, {"hip": [0.02, -0.34, 0.12], "hr": [10, 34, -2], "cr": [14, 40, -4], "look": [0, 4], "rh": [-0.20, -0.30, 0.56], "ra": [0.0, -0.4, 0.9, 0.0, 0.9, 0.4, 0.9], "op": [1.0, 0.6], "lh": [0.44, -0.40, 0.34], "lf": [0.28, 0.36, 22], "rf": [-0.27, -0.24, -24, 0.0, 16]}],
		[1.00, {"hip": [0.03, -0.40, 0.13], "hr": [10, 38, -2], "cr": [14, 44, -4], "look": [0, 2], "rh": [-0.20, -0.36, 0.54], "ra": [0.0, -0.4, 0.9, 0.0, 0.9, 0.4, 0.9], "op": [1.0, 0.6], "lh": [0.42, -0.44, 0.34], "lf": [0.28, 0.36, 22], "rf": [-0.27, -0.24, -24, 0.0, 18]}],
		[1.70, {"hip": [0.02, -0.34, 0.08], "hr": [6, 32, -2], "cr": [10, 38, -4], "rh": [-0.24, -0.34, 0.50], "lh": [0.44, -0.44, 0.32], "lf": [0.28, 0.34, 22], "rf": [-0.27, -0.22, -24, 0.0, 12]}]])
	c["Overhead_Slam"].hit = 0.86
	return c
