extends RefCounted
## How Rama moves. He is never in a hurry, never tense, never afraid: nobody can do him harm, and he
## is kind to everybody. Upright and easy, his weight on one leg as the old bronzes show him; his eyes
## go first, then his head, then his hand; every hand is open and stops softly. With the bow he is as
## much at home as others with their own arm. Nothing here is quick, wide or loud.
## With the bow in his left hand: the same movements as "Arms_<name>".

const LIFE := {"breath": 4.6, "deep": 0.9, "sway": 9.0, "wide": 0.007}
const TEMPER := {"slow": 1.25, "soft": 0.85}


static func _o(a: Dictionary, b: Dictionary) -> Dictionary:
	return a.merged(b, true)


static func stand() -> Dictionary:
	return {"hip": [-0.035, -0.022, 0.0], "hr": [-3, 0, 2.5], "cr": [3, -3, -4], "look": [2, 2, 2], "free": [1.0], "op": [0.62, 0.62],
		"rh": [-0.325, -0.60, 0.07], "lh": [0.335, -0.59, 0.07], "re": [-0.45, -0.05, -0.9], "le": [0.45, -0.05, -0.9],
		"rf": [-0.12, -0.03, -12, 0, 0], "lf": [0.15, 0.09, 22, 0, 0], "rk": [-0.15, 0, 1], "lk": [0.30, 0, 1]}


static func clips() -> Dictionary:
	var s := stand()
	var c := {}
	c["Idle"] = {"loop": 9.2, "at": [[0.0, s], [3.6, _o(s, {"look": [7, 2, -2]})], [6.6, _o(s, {"look": [-3, 3, -1]})]]}
	# he looks a long way out, to the south, and comes back
	c["Idle_1"] = SliceManners._from(s, 7.6, [
		[1.6, {"look": [34, -2, 0], "cr": [9, -3, 3]}], [4.2, {"look": [38, -3, 0], "cr": [10, -4, 3]}], [5.4, {"look": [16, 9, -2], "cr": [5, -2, 4]}]])
	# the weight goes to the other leg
	c["Idle_2"] = SliceManners._from(s, 7.0, [
		[1.7, {"hip": [0.035, -0.022, 0.0], "hr": [3, 0, -2.5], "cr": [-3, -3, 4], "look": [-6, 2, 2]}], [5.0, {"hip": [0.035, -0.022, 0.0], "hr": [3, 0, -2.5], "cr": [-3, -3, 4], "look": [4, 3, 2]}]])
	# his eyes rest on something small before him, and he is glad of it
	c["Idle_3"] = SliceManners._from(s, 6.4, [[1.5, {"look": [-14, 20, -5], "cr": [0, 0, 3]}], [3.8, {"look": [-10, 21, -5], "cr": [0, 0, 3]}]])
	# ---- speaking: one hand, from the waist, open
	var given := {"rh": [-0.235, -0.215, 0.445], "ra": [-0.05, 0.12, 1.0, 0.30, 1.0, 0.0, 1], "op": [0.85, 0.62], "re": [-0.6, -0.9, -0.2]}
	c["Talk_1"] = SliceManners._from(s, 5.0, [
		[1.1, _o(given, {"look": [0, 3, -2], "cr": [5, -1, 3]})], [2.5, _o(given, {"rh": [-0.29, -0.205, 0.43], "ra": [-0.28, 0.10, 1.0, 0.30, 1.0, 0.0, 1], "look": [0, 5, -1], "cr": [3, -1, 3]})], [3.6, {"rh": [-0.30, -0.42, 0.28], "op": [0.75, 0.62], "look": [0, 2, -2]}]])
	# the raised palm: have no fear
	c["Talk_2"] = SliceManners._from(s, 5.4, [
		[1.2, {"rh": [-0.27, -0.04, 0.33], "ra": [-0.06, 1.0, 0.10, 0.10, 0.0, 1.0, 1], "op": [0.92, 0.62], "re": [-0.7, -0.9, -0.1], "look": [0, 3, -2]}],
		[3.4, {"rh": [-0.27, -0.05, 0.335], "ra": [-0.06, 1.0, 0.12, 0.10, 0.0, 1.0, 1], "op": [0.92, 0.62], "re": [-0.7, -0.9, -0.1], "look": [0, 7, -2]}]])
	# to his heart, and from there to the one he speaks to
	c["Talk_3"] = SliceManners._from(s, 5.6, [
		[1.2, {"rh": [-0.05, -0.19, 0.285], "ra": [0.88, 0.45, 0.10, 0.0, 0.1, -1.0, 1], "op": [0.85, 0.62], "re": [-1.0, -0.6, 0.1], "look": [0, 9, -2], "cr": [2, 0, 3]}],
		[2.3, {"rh": [-0.05, -0.195, 0.285], "ra": [0.88, 0.45, 0.10, 0.0, 0.1, -1.0, 1], "op": [0.85, 0.62], "re": [-1.0, -0.6, 0.1], "look": [0, 7, -2], "cr": [2, 0, 3]}],
		[3.4, _o(given, {"look": [0, 1, -2]})]])
	c["Talk_Ask"] = SliceManners._from(s, 4.4, [
		[1.0, _o(given, {"look": [2, 2, -7], "cr": [4, 1, 1]})], [2.9, _o(given, {"look": [1, 4, -6], "cr": [4, 1, 1], "rh": [-0.25, -0.225, 0.44]})]])
	# he does not raise his voice: he stands a little taller, and the hand comes down flat. It is decided.
	c["Talk_Loud"] = SliceManners._from(s, 4.8, [
		[0.9, {"hip": [0.0, -0.015, 0.0], "hr": [0, 0, 0], "cr": [0, -6, 0], "look": [0, -1, 0], "rh": [-0.25, -0.13, 0.42], "ra": [0.05, 0.2, 1.0, 0.1, -1.0, 0.1, 1], "op": [0.9, 0.62], "re": [-0.8, -0.7, -0.2]}],
		[1.7, {"hip": [0.0, -0.015, 0.0], "hr": [0, 0, 0], "cr": [0, -4, 0], "look": [0, 2, 0], "rh": [-0.25, -0.27, 0.43], "ra": [0.05, 0.0, 1.0, 0.1, -1.0, 0.0, 1], "op": [0.9, 0.62], "re": [-0.8, -0.5, -0.3]}],
		[3.3, {"hip": [0.0, -0.015, 0.0], "hr": [0, 0, 0], "cr": [0, -4, 0], "look": [0, 1, 0], "rh": [-0.25, -0.27, 0.43], "ra": [0.05, 0.0, 1.0, 0.1, -1.0, 0.0, 1], "op": [0.9, 0.62], "re": [-0.8, -0.5, -0.3]}]])
	# ---- listening: he gives himself wholly to who speaks
	c["Hear_1"] = SliceManners._from(s, 4.6, [[1.0, {"look": [1, 5, -6], "cr": [3, 1, 2]}], [1.8, {"look": [1, 11, -6], "cr": [3, 2, 2]}], [2.8, {"look": [1, 4, -5], "cr": [3, 1, 2]}]])
	c["Hear_2"] = SliceManners._from(s, 5.2, [[1.3, {"look": [-4, 12, 3], "cr": [2, 2, 3]}], [3.4, {"look": [-4, 13, 3], "cr": [2, 2, 3]}]])
	# ---- three nights on the shore: on his right side, his arm under his head. Whoever plays it lays him down (turned a quarter about z).
	var lain := _o(s, {"hip": [0.0, -0.03, -0.02], "hr": [0, 4, 0], "cr": [0, 6, 0], "look": [0, 6, 3], "free": [1.0], "op": [0.8, 0.7],
		"rh": [-0.13, 0.26, 0.02], "ra": [0.35, 0.9, -0.1, 1.0, -0.2, 0.0, 1], "re": [-0.35, 1.0, 0.35], "lh": [0.27, -0.55, 0.10], "le": [0.6, -0.2, -0.8],
		"rf": [-0.085, 0.0, -4, 0, 0], "lf": [0.075, 0.07, 6, 0, 0], "rk": [0.0, 0, 1], "lk": [0.0, 0, 1]})
	c["Shore_Rest"] = SliceShared._loop(lain, 9.0)
	# ---- on his feet
	var walk := {"pace": 1.38, "round": 1.16, "carry": 0.63, "wide": 0.080, "out": 8.0, "lift": 0.065, "kick": 24.0, "strike": 14.0, "push": 40.0, "low": 0.030, "bob": 0.014, "roll": 0.018,
		"twist": 6.0, "chest": 5.0, "tilt": 2.5, "lean": 1.0, "bend": -3.0, "nod": 1.0, "late": 0.07, "arm": [0.325, -0.585, 0.05, 0.15, 0.035], "re": [-0.4, -0.05, -0.95], "le": [0.4, -0.05, -0.95], "op": [0.6, 0.6]}
	c["Walk"] = SliceGait.make(walk)
	c["Walk_Formal"] = c["Walk"]
	var run := {"pace": 5.2, "round": 0.76, "carry": 0.31, "front": 0.36, "wide": 0.06, "out": 3.0, "lift": 0.22, "kick": 78.0, "strike": 5.0, "push": 56.0, "low": 0.060, "bob": 0.042, "roll": 0.008,
		"twist": 11.0, "chest": 10.0, "tilt": 2.5, "lean": 8.0, "bend": 1.0, "nod": 1.0, "late": 0.03, "arm": [0.32, -0.30, 0.08, 0.27, 0.09], "re": [-0.6, -0.4, -0.9], "le": [0.6, -0.4, -0.9], "op": [0.35, 0.35]}
	c["Jog_Fwd"] = SliceGait.make(run)
	# ---- his own great moments
	# the bones of the demon: he looks at them, and moves them with one toe
	c["Toe"] = SliceManners._from(s, 4.6, [
		[1.0, {"look": [0, 26, 0], "cr": [0, 0, 1]}],
		[1.75, {"look": [0, 26, 0], "hip": [0.055, -0.03, 0.0], "hr": [4, 1, 3], "cr": [-4, -1, -4], "rf": [-0.12, -0.12, -6, 0.0, 26], "lf": [0.10, 0.05, 20, 0, 0]}],
		[2.05, {"look": [0, 20, 0], "hip": [0.060, -0.025, 0.0], "hr": [10, -2, 3], "cr": [-7, 0, -4], "rf": [-0.09, 0.46, -2, 0.16, -16], "rk": [0, 0, 1], "lf": [0.10, 0.05, 20, 0, 0]}],
		[2.5, {"look": [0, -6, 0], "hip": [0.055, -0.025, 0.0], "hr": [8, -1, 3], "cr": [-6, 0, -4], "rf": [-0.09, 0.38, -2, 0.09, -8], "rk": [0, 0, 1], "lf": [0.10, 0.05, 20, 0, 0]}],
		[2.95, {"rf": [s.rf[0], 0.08, s.rf[2], 0.075, 4]}], [3.3, {"look": [0, -10, 0], "hip": [0.01, -0.022, 0.0], "rf": s.rf, "lf": [0.12, 0.07, 21, 0, 0]}]])
	# beside a queen who has lost her husband
	c["Mourn"] = {"then": "Mourn_Stay", "at": [[0.0, SliceShared._whole(s)], [2.2, SliceShared._whole(s, {"hr": [0, 0, 0], "hip": [0, -0.022, 0], "cr": [0, 5, 0], "look": [0, 27, 0], "rh": [-0.04, -0.46, 0.22], "lh": [0.04, -0.44, 0.23], "ra": [0.6, -0.75, 0.2, 0.1, 0.0, -1.0, 1], "la": [-0.6, -0.75, 0.2, -0.1, 0.0, -1.0, 1], "re": [-0.9, -0.1, -0.4], "le": [0.9, -0.1, -0.4]})]]}
	c["Mourn_Stay"] = {"loop": 9.2, "at": [c["Mourn"].at[1].duplicate()]}
	c["Mourn_Stay"].at[0][0] = 0.0
	# a seat for a guest: the open hand shows it
	c["Seat"] = SliceManners._from(s, 5.0, [
		[1.2, {"cr": [-10, 3, 2], "look": [-14, 14, 0], "rh": [-0.42, -0.24, 0.36], "ra": [-0.35, -0.25, 0.9, 0.35, 0.95, 0.0, 1], "op": [0.9, 0.62], "re": [-0.6, -0.8, -0.3]}],
		[3.2, {"cr": [-8, 2, 2], "look": [2, 4, -2], "rh": [-0.42, -0.25, 0.36], "ra": [-0.35, -0.25, 0.9, 0.35, 0.95, 0.0, 1], "op": [0.9, 0.62], "re": [-0.6, -0.8, -0.3]}]])
	# kneeling, his open hand on the ground for a small animal; then three fingers along its back
	var small := SliceShared._whole(s, {"hip": [0.0, -0.50, 0.0], "hr": [0, 26, 0], "cr": [0, 24, 0], "look": [-4, 46, -3], "lf": [0.13, 0.34, 8, 0, 0], "rf": [-0.12, -0.54, 0, 0, 72], "lk": [0.25, 0, 1], "rk": [-0.10, -1.0, 0.8],
		"rh": [-0.10, -0.37, 0.46], "ra": [0.1, -0.3, 1.0, 0.1, 1.0, 0.25, 1], "op": [0.95, 0.65], "re": [-0.9, 0.0, -0.4], "lh": [0.20, -0.36, 0.28], "la": [-0.2, -0.3, 0.9, 0.0, -1.0, -0.3, 1], "le": [0.9, 0.2, -0.4]})
	c["Small_Friend"] = {"loop": 6.0, "at": [[0.0, small], [3.0, _o(small, {"look": [-4, 44, -4]})]]}
	c["Small_Stroke"] = {"loop": 2.6, "at": [[0.0, _o(small, {"rh": [-0.10, -0.31, 0.50], "ra": [0.4, -0.5, 0.8, 0.1, -1.0, -0.2, 1], "op": [0.8, 0.65]})], [1.3, _o(small, {"rh": [-0.14, -0.33, 0.38], "ra": [0.4, -0.5, 0.8, 0.1, -1.0, -0.2, 1], "op": [0.8, 0.65]})]]}
	# three nights on a bed of grass by the sea: on his right side, his head on his arm, his eyes on the water
	var lies := SliceShared._whole(s, {"hip": [0.0, -0.80, 0.0], "hr": [0, 0, -88], "cr": [0, 6, 3], "look": [0, 0, -72], "lt": [1.0], "rt": [1.0], "rf": [0.84, 0.05, 0, 0.09, 0], "lf": [0.80, 0.16, 0, 0.20, 0], "rk": [0, 0, 1], "lk": [0, 0.2, 1],
		"rh": [-0.03, 0.18, 0.13], "ra": [0.6, 0.7, 0.0, 1.0, -0.4, 0.0, 1], "op": [0.8, 0.8], "re": [-0.2, 1.0, 0.7], "lh": [0.245, -0.56, 0.10], "la": [0.0, -1.0, 0.15, -1.0, 0.0, 0.1, 1], "le": [0.9, 0, -0.4]})
	c["Shore"] = {"loop": 9.2, "at": [[0.0, lies]]}
	# the string sings, and he waits
	var bow := _hold()
	c["Arms_Bow_Low"] = {"loop": 9.2, "at": [[0.0, _o(s, bow)]]}
	c["Bow_Draw"] = {"at": [[0.0, _o(s, bow)], [1.9, _o(s, bow)]]}
	# his right hand runs down the bow, as one touches an old friend
	c["Bow_Touch"] = SliceManners._from(_o(s, bow), 5.4, [
		[1.3, {"cr": [16, 1, 2], "look": [24, 12, 0], "rh": [0.17, 0.02, 0.40], "ra": [0.75, 0.6, 0.35, 0.4, -0.3, -0.7, 1], "op": [0.75, 0.0], "re": [-0.9, -0.6, 0.2]}],
		[2.9, {"cr": [16, 3, 2], "look": [22, 20, 0], "rh": [0.17, -0.24, 0.40], "ra": [0.85, 0.2, 0.45, 0.4, -0.2, -0.7, 1], "op": [0.75, 0.0], "re": [-0.9, -0.3, 0.2]}]])
	c.merge(SliceShared.with_bow(c, ["Idle", "Idle_1", "Idle_2", "Idle_3", "Talk_1", "Talk_2", "Talk_3", "Talk_Ask", "Talk_Loud", "Hear_1", "Hear_2", "Walk", "Toe", "Seat"], bow))
	c["Arms_Idle_4"] = c["Bow_Touch"]
	c["Arms_Walk"] = c["Arms_Walk"]
	c["Arms_Run"] = SliceGait.make(_o(run, {"with": {"lh": [0.40, -0.44, 0.10], "la": [0.10, -0.55, 0.85, -1.0, 0.05, 0.1, 1], "le": [0.7, 0.0, -0.7], "op": [0.35, 0.0]}}))
	c.merge(SliceShared.with_bow(SliceShared.of(s, TEMPER), ["Point", "Point_Up", "Point_Down", "Point_Back", "Stay", "Shoulder", "Bless_Out", "Bless", "Bless_Back", "Bow_Head", "Bow_Head_Stay", "Kneel_Down", "Kneel", "Kneel_Up"], bow))
	return c


## The bow as he carries it: upright at his left side, its lower end a hand above the ground.
static func _hold() -> Dictionary:
	return {"lh": [0.375, -0.545, 0.14], "la": [0.10, -0.12, 1.0, -1.0, 0.0, 0.1, 1], "le": [0.6, 0.0, -0.8]}
