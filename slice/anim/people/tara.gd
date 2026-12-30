extends RefCounted
## How Tara moves. The wisest head in Kishkindha, and used to being right too late. A queen: tall,
## her chin level, one hand always gathered at her waist; she turns to people with her whole body, and
## when she has something to say she comes a step nearer and says it quietly. With her son she is warm
## and touches him. She does not wail; when Vali dies she sits down beside him.

const LIFE := {"breath": 3.8, "deep": 0.8, "sway": 8.4, "wide": 0.008}
const TEMPER := {"slow": 1.05, "soft": 0.8, "neat": 1.0}


static func _o(a: Dictionary, b: Dictionary) -> Dictionary:
	return a.merged(b, true)


static func clips() -> Dictionary:
	var waist := {"lh": [0.06, -0.33, 0.235], "la": [-0.92, 0.05, 0.30, 0.0, 0.35, -0.9, 1], "le": [0.95, -0.2, -0.2]}
	var s := SliceShared._whole(_o({"hip": [-0.022, -0.018, 0.0], "hr": [-5, 0, 2.5], "cr": [6, -5, -3.5], "look": [0, 0, 0], "free": [1.0], "op": [0.55, 0.6],
		"rh": [-0.30, -0.585, 0.07], "re": [-0.6, 0.0, -0.8],
		"rf": [-0.08, 0.0, -10, 0, 0], "lf": [0.08, 0.07, 14, 0, 0], "rk": [-0.05, 0, 1], "lk": [0.12, 0, 1]}, waist))
	var c := {}
	c["Idle"] = {"loop": 8.4, "at": [[0.0, s], [3.0, _o(s, {"look": [6, 0, 0]})], [6.0, _o(s, {"look": [-5, 2, 0]})]]}
	# a bracelet, turned round the wrist: she is thinking
	c["Idle_1"] = SliceManners._from(s, 5.0, [
		[0.9, {"rh": [0.02, -0.30, 0.285], "ra": [0.9, 0.0, 0.35, -0.2, -0.6, -0.7, 1], "op": [0.35, 0.6], "re": [-0.95, -0.3, 0.0], "look": [4, 17, 3], "cr": [3, -2, 3]}], [2.0, {"rh": [0.01, -0.29, 0.285], "ra": [0.9, 0.25, 0.35, -0.2, -0.3, -0.9, 1], "op": [0.35, 0.6], "re": [-0.95, -0.3, 0.0], "look": [4, 18, 3], "cr": [3, -2, 3]}], [3.2, {"rh": [0.02, -0.30, 0.285], "ra": [0.9, 0.0, 0.35, -0.2, -0.6, -0.7, 1], "op": [0.35, 0.6], "re": [-0.95, -0.3, 0.0], "look": [-6, 2, 0], "cr": [3, -4, 3]}]])
	c["Idle_2"] = SliceManners._from(s, 5.4, [[1.2, {"look": [32, -1, 0], "cr": [15, -5, 2]}], [3.4, {"look": [34, -1, 0], "cr": [16, -5, 2]}]])
	c["Idle_3"] = SliceManners._from(s, 5.6, [[1.5, {"hip": [0.022, -0.018, 0.0], "hr": [4, 0, -2.5], "cr": [-4, -5, 3], "look": [-4, 1, 1]}], [4.0, {"hip": [0.022, -0.018, 0.0], "hr": [4, 0, -2.5], "cr": [-4, -5, 3], "look": [3, 2, 1]}]])
	# ---- speaking: the right hand, wrist first
	c["Talk_1"] = SliceManners._from(s, 3.8, [
		[0.5, {"rh": [-0.20, -0.18, 0.36], "ra": [0.1, -0.4, 0.9, 0.2, -0.9, -0.3, 1], "op": [0.6, 0.6], "re": [-0.8, -0.6, -0.1], "look": [0, 0, 0]}],
		[1.0, {"rh": [-0.22, -0.13, 0.41], "ra": [-0.05, 0.35, 1.0, 0.35, 0.95, -0.2, 1], "op": [0.85, 0.6], "re": [-0.7, -0.9, -0.1], "look": [0, 3, 2], "cr": [8, -2, 2]}], [2.4, {"rh": [-0.26, -0.16, 0.40], "ra": [-0.2, 0.15, 1.0, 0.35, 0.95, -0.1, 1], "op": [0.85, 0.6], "re": [-0.7, -0.9, -0.1], "look": [0, 0, 1], "cr": [7, -3, 2]}]])
	# one reason, and another: the hand sets them down before him
	c["Talk_2"] = SliceManners._from(s, 4.0, [
		[0.6, {"rh": [-0.13, -0.10, 0.40], "ra": [0.1, 0.35, 1.0, 0.8, -0.3, 0.0, 1], "op": [0.65, 0.6], "re": [-0.8, -0.8, 0.0], "cr": [9, -3, 2]}], [0.95, {"rh": [-0.13, -0.19, 0.42], "ra": [0.1, 0.0, 1.0, 0.8, -0.3, 0.0, 1], "op": [0.65, 0.6], "re": [-0.8, -0.8, 0.0], "look": [0, 5, 0], "cr": [9, -1, 2]}],
		[1.6, {"rh": [-0.26, -0.10, 0.39], "ra": [-0.1, 0.35, 1.0, 0.8, -0.3, 0.0, 1], "op": [0.65, 0.6], "re": [-0.8, -0.8, 0.0], "cr": [3, -3, 2]}], [1.95, {"rh": [-0.26, -0.19, 0.41], "ra": [-0.1, 0.0, 1.0, 0.8, -0.3, 0.0, 1], "op": [0.65, 0.6], "re": [-0.8, -0.8, 0.0], "look": [0, 5, 0], "cr": [3, -1, 2]}], [2.9, {"rh": [-0.27, -0.24, 0.38], "op": [0.65, 0.6], "look": [0, 0, 0]}]])
	c["Talk_3"] = SliceManners._from(s, 3.8, [
		[0.9, {"rh": [-0.03, -0.15, 0.24], "ra": [0.85, 0.5, 0.1, 0.0, 0.1, -1.0, 1], "op": [0.8, 0.6], "re": [-1.0, -0.5, 0.1], "look": [0, 5, 3], "cr": [5, -2, 3]}], [2.4, {"rh": [-0.03, -0.155, 0.24], "ra": [0.85, 0.5, 0.1, 0.0, 0.1, -1.0, 1], "op": [0.8, 0.6], "re": [-1.0, -0.5, 0.1], "look": [0, 0, 2], "cr": [5, -3, 3]}]])
	c["Talk_Ask"] = SliceManners._from(s, 3.4, [
		[0.7, {"rh": [-0.25, -0.17, 0.40], "ra": [-0.15, 0.2, 1.0, 0.3, 1.0, -0.1, 1], "op": [0.85, 0.6], "re": [-0.7, -0.9, -0.1], "look": [3, -2, 6], "cr": [8, -1, 2]}], [2.0, {"rh": [-0.25, -0.19, 0.40], "ra": [-0.15, 0.1, 1.0, 0.3, 1.0, -0.1, 1], "op": [0.85, 0.6], "re": [-0.7, -0.9, -0.1], "look": [1, 1, 6], "cr": [8, -1, 2]}]])
	c["Talk_Loud"] = SliceManners._from(s, 3.6, [
		[0.6, {"hip": [0.0, -0.03, 0.05], "cr": [4, 1, 0], "look": [0, -5, 0], "rh": [-0.27, -0.06, 0.42], "ra": [0.0, 0.55, 0.9, 0.4, 0.4, 0.4, 1], "op": [0.9, 0.6], "re": [-0.8, -0.8, 0.0], "rf": [-0.08, 0.0, -10, 0, 16], "lf": [0.08, 0.16, 8, 0, 0]}], [2.2, {"hip": [0.0, -0.03, 0.05], "cr": [4, 1, 0], "look": [0, -3, 0], "rh": [-0.28, -0.11, 0.41], "ra": [-0.1, 0.4, 0.9, 0.4, 0.5, 0.3, 1], "op": [0.9, 0.6], "re": [-0.8, -0.8, 0.0], "rf": [-0.08, 0.0, -10, 0, 14], "lf": [0.08, 0.16, 8, 0, 0]}]])
	c["Hear_1"] = SliceManners._from(s, 3.6, [[0.8, {"look": [0, 3, 5]}], [1.4, {"look": [0, 9, 5], "cr": [6, -3, 3]}], [2.2, {"look": [0, 2, 4]}]])
	# she knows better, and waits
	c["Hear_2"] = SliceManners._from(s, 4.2, [[1.0, {"look": [10, 9, -4], "cr": [8, -4, 2]}], [2.6, {"look": [0, -2, 0], "cr": [6, -6, 2]}]])
	# ---- on her feet
	var walk := {"pace": 1.22, "round": 1.10, "carry": 0.64, "wide": 0.040, "out": 6.0, "lift": 0.045, "kick": 20.0, "strike": 9.0, "push": 36.0, "low": 0.022, "bob": 0.012, "roll": 0.026,
		"twist": 8.0, "chest": 3.0, "tilt": 4.0, "lean": 0.0, "bend": -5.0, "nod": 0.0, "late": 0.07, "arm": [0.30, -0.565, 0.05, 0.15, 0.04], "re": [-0.6, 0.0, -0.8], "le": [0.6, 0.0, -0.8], "op": [0.6, 0.6]}
	c["Walk"] = SliceGait.make(_o(walk, {"with": waist}))
	c["Walk_Formal"] = c["Walk"]
	c["Jog_Fwd"] = SliceGait.make({"pace": 3.8, "round": 0.68, "carry": 0.35, "front": 0.40, "wide": 0.040, "out": 3.0, "lift": 0.14, "kick": 62.0, "strike": 5.0, "push": 52.0, "low": 0.045, "bob": 0.034, "roll": 0.010,
		"twist": 10.0, "chest": 9.0, "tilt": 2.5, "lean": 7.0, "bend": 1.0, "nod": 0.0, "late": 0.03, "arm": [0.28, -0.30, 0.09, 0.20, 0.07], "re": [-0.6, -0.4, -0.8], "le": [0.6, -0.4, -0.8], "op": [0.4, 0.4]})
	# ---- beside Vali
	var seat: Dictionary = SliceShared.of(s, TEMPER).Sit.at[0][1]
	# turned to him who lies at her right, her hand on his
	var beside := _o(seat, {"cr": [4, 6, 4], "look": [-34, 14, -3], "rh": [-0.36, -0.34, 0.26], "ra": [-0.5, -0.4, 0.7, 0.1, -1.0, 0.0, 1], "op": [0.7, 0.6], "re": [-0.8, -0.4, -0.3]})
	c["Sit_Beside"] = {"loop": 7.6, "at": [[0.0, beside], [3.8, _o(beside, {"look": [-35, 11, -4]})]]}
	c["Sit_Grief"] = {"then": "Sit_Grief_Stay", "at": [[0.0, beside], [2.4, _o(beside, {"look": [-24, 33, -6], "cr": [2, 14, 5]})]]}
	c["Sit_Grief_Stay"] = {"loop": 7.6, "at": [[0.0, _o(beside, {"look": [-24, 33, -6], "cr": [2, 14, 5]})]]}
	return c
