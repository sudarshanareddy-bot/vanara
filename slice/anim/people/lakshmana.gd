extends RefCounted
## How Lakshmana moves. The younger brother who never sleeps: straight as his bow, both feet ready,
## his eyes everywhere but on himself. His anger is quick and honest, and one look from Rama ends it.
## Short clean gestures, no softness, no swagger. He stands a step behind Rama's shoulder.
## With the bow in his left hand: the same movements as "Arms_<name>".

const LIFE := {"breath": 3.4, "deep": 0.9, "sway": 8.0, "wide": 0.004}
const TEMPER := {"slow": 0.95, "soft": 0.9}


static func _o(a: Dictionary, b: Dictionary) -> Dictionary:
	return a.merged(b, true)


static func clips() -> Dictionary:
	var s := {"hip": [0.0, -0.025, 0.01], "hr": [-7, 1, 0], "cr": [-3, -5, 0], "look": [0, -1, 0], "free": [1.0], "op": [0.35, 0.35],
		"rh": [-0.35, -0.58, 0.07], "lh": [0.36, -0.57, 0.07], "re": [-0.6, 0.0, -0.8], "le": [0.6, 0.0, -0.8],
		"rf": [-0.16, -0.07, -24, 0, 0], "lf": [0.14, 0.09, 10, 0, 0], "rk": [-0.3, 0, 1], "lk": [0.2, 0, 1]}
	var c := {}
	c["Idle"] = {"loop": 7.6, "at": [[0.0, s], [1.8, _o(s, {"look": [12, -1, 0]})], [3.6, _o(s, {"look": [11, -1, 0]})], [5.0, _o(s, {"look": [-9, 0, 0]})], [6.6, _o(s, {"look": [-8, 0, 0]})]]}
	# a sound in the trees
	c["Idle_1"] = SliceManners._from(s, 4.6, [
		[0.35, {"look": [-44, -2, 0], "cr": [-8, -4, 0]}], [1.2, {"look": [-52, -3, 0], "cr": [-18, -3, 0], "hr": [-12, 2, 0], "rh": [-0.34, -0.46, 0.16], "op": [0.55, 0.35]}], [2.6, {"look": [-50, -2, 0], "cr": [-17, -3, 0], "hr": [-12, 2, 0], "rh": [-0.34, -0.47, 0.16], "op": [0.55, 0.35]}], [3.4, {"look": [-14, 1, 0]}]])
	# his thumb runs under the strap of the quiver, and sets it right
	c["Idle_2"] = SliceManners._from(s, 4.2, [
		[0.8, {"rh": [-0.13, -0.10, 0.255], "ra": [0.5, 0.85, 0.1, 0.0, 0.1, -1.0, 1], "op": [0.35, 0.35], "re": [-1.0, -0.6, 0.0], "look": [-4, 12, 0], "cr": [2, -2, 0]}],
		[1.7, {"rh": [-0.09, -0.20, 0.275], "ra": [0.5, 0.85, 0.1, 0.0, 0.1, -1.0, 1], "op": [0.35, 0.35], "re": [-1.0, -0.5, 0.0], "look": [-4, 13, 0], "cr": [-3, -4, 0]}], [2.6, {"look": [2, -2, 0], "cr": [-3, -6, 0]}]])
	# he looks to his brother: is all well with him?
	c["Idle_3"] = SliceManners._from(s, 4.4, [[0.8, {"look": [42, 2, 0], "cr": [5, -4, 0]}], [2.4, {"look": [44, 5, 0], "cr": [5, -3, 0]}]])
	# ---- speaking: the edge of the hand
	var edge := {"rh": [-0.21, -0.15, 0.47], "ra": [0.05, 0.12, 1.0, 1.0, 0.0, 0.1, 1], "op": [0.75, 0.35], "re": [-0.8, -0.7, -0.1]}
	c["Talk_1"] = SliceManners._from(s, 3.4, [
		[0.55, _o(edge, {"rh": [-0.23, -0.07, 0.42], "look": [0, 0, 0], "cr": [2, -3, 0]})], [0.85, _o(edge, {"look": [0, 3, 0], "cr": [3, 0, 0]})], [2.0, _o(edge, {"rh": [-0.22, -0.17, 0.46], "look": [0, 1, 0], "cr": [3, -1, 0]})]])
	c["Talk_2"] = SliceManners._from(s, 3.6, [
		[0.6, {"rh": [-0.38, -0.20, 0.38], "ra": [-0.4, 0.1, 0.9, 0.35, 0.9, 0.1, 1], "op": [0.8, 0.35], "re": [-0.7, -0.8, -0.2], "look": [-6, 0, 0], "cr": [-8, -4, 0]}], [2.0, {"rh": [-0.38, -0.23, 0.38], "ra": [-0.4, 0.0, 0.9, 0.35, 0.9, 0.1, 1], "op": [0.8, 0.35], "re": [-0.7, -0.8, -0.2], "look": [0, 2, 0], "cr": [-6, -3, 0]}]])
	c["Talk_3"] = SliceManners._from(s, 3.4, [
		[0.7, {"rh": [-0.05, -0.17, 0.275], "ra": [0.88, 0.45, 0.1, 0.0, 0.05, -1.0, 1], "op": [0.1, 0.35], "re": [-1.0, -0.6, 0.1], "look": [0, 4, 0], "cr": [2, -3, 0]}], [2.2, {"rh": [-0.05, -0.175, 0.275], "ra": [0.88, 0.45, 0.1, 0.0, 0.05, -1.0, 1], "op": [0.1, 0.35], "re": [-1.0, -0.6, 0.1], "look": [0, -2, 0], "cr": [2, -5, 0]}]])
	c["Talk_Ask"] = SliceManners._from(s, 3.0, [[0.5, _o(edge, {"look": [4, -3, 3], "cr": [5, 0, 0], "ra": [0.05, 0.15, 1.0, 0.6, 0.8, 0.0, 1]})], [1.8, _o(edge, {"look": [2, -1, 3], "cr": [5, 0, 0], "ra": [0.05, 0.1, 1.0, 0.6, 0.8, 0.0, 1]})]])
	# his anger: a step forward, the fist closed, and held
	c["Talk_Loud"] = SliceManners._from(s, 3.4, [
		[0.30, {"hip": [0.0, -0.05, -0.02], "cr": [-10, -7, 0], "look": [0, -3, 0], "rh": [-0.37, -0.30, 0.20], "op": [0.0, 0.0]}],
		[0.60, {"hip": [0.0, -0.065, 0.085], "hr": [-2, 5, 0], "cr": [5, 1, 0], "look": [0, -4, 0], "rh": [-0.25, -0.10, 0.46], "ra": [0.05, 0.4, 1.0, 1.0, 0.0, 0.2, 1], "op": [0.0, 0.0], "re": [-0.9, -0.6, -0.1], "lf": [0.14, 0.24, 8, 0, 0], "rf": [-0.16, -0.07, -24, 0, 16]}],
		[2.1, {"hip": [0.0, -0.060, 0.075], "hr": [-2, 4, 0], "cr": [4, 0, 0], "look": [0, -3, 0], "rh": [-0.26, -0.13, 0.44], "ra": [0.05, 0.4, 1.0, 1.0, 0.0, 0.2, 1], "op": [0.0, 0.0], "re": [-0.9, -0.6, -0.1], "lf": [0.14, 0.24, 8, 0, 0], "rf": [-0.16, -0.07, -24, 0, 14]}],
		[2.8, {"hip": [0.0, -0.04, 0.03], "lf": [0.14, 0.17, 9, 0.02, 0]}]])
	c["Hear_1"] = SliceManners._from(s, 2.8, [[0.6, {"look": [0, 3, 0]}], [1.0, {"look": [0, 9, 0], "cr": [-3, -3, 0]}], [1.5, {"look": [0, 0, 0]}]])
	c["Hear_2"] = SliceManners._from(s, 3.6, [[0.8, {"look": [6, -2, 4], "cr": [-6, -4, 0]}], [2.4, {"look": [5, 0, 4], "cr": [-6, -4, 0]}]])
	# ---- on his feet: long quick steps, nothing swings that need not
	var walk := {"pace": 1.62, "round": 1.00, "carry": 0.61, "wide": 0.085, "out": 7.0, "lift": 0.075, "kick": 28.0, "push": 46.0, "low": 0.034, "bob": 0.018, "roll": 0.012,
		"twist": 7.0, "chest": 5.0, "tilt": 2.0, "lean": 3.0, "bend": -5.0, "nod": -1.0, "late": 0.03, "arm": [0.345, -0.565, 0.06, 0.17, 0.05], "re": [-0.5, 0.0, -0.9], "le": [0.5, 0.0, -0.9], "op": [0.3, 0.3]}
	c["Walk"] = SliceGait.make(walk)
	c["Walk_Formal"] = c["Walk"]
	var run := {"pace": 5.8, "round": 0.70, "carry": 0.29, "front": 0.35, "wide": 0.06, "out": 3.0, "lift": 0.27, "kick": 88.0, "strike": 4.0, "push": 60.0, "low": 0.068, "bob": 0.052, "roll": 0.008,
		"twist": 12.0, "chest": 11.0, "tilt": 2.5, "lean": 12.0, "bend": 3.0, "nod": 0.0, "late": 0.02, "arm": [0.33, -0.27, 0.10, 0.31, 0.11], "re": [-0.6, -0.4, -0.9], "le": [0.6, -0.4, -0.9], "op": [0.15, 0.15]}
	c["Jog_Fwd"] = SliceGait.make(run)
	# ---- his own
	# his hand is at the quiver before anybody else has seen anything. Then somebody stops him, and it sinks
	var bow := {"lh": [0.385, -0.51, 0.19], "la": [0.12, -0.06, 1.0, -1.0, 0.0, 0.1, 1], "le": [0.7, 0.0, -0.7]}
	var armed := _o(s, bow)
	var reach := {"hip": [0.0, -0.085, 0.03], "hr": [-22, 2, 0], "cr": [-16, -3, 0], "look": [0, 0, 0], "rh": [-0.245, 0.20, -0.02], "ra": [0.2, 0.55, -0.8, 0.8, -0.3, 0.0, 1], "op": [0.2, 0.0], "re": [-0.9, 0.5, 0.4], "lh": [0.32, -0.16, 0.46], "lf": [0.15, 0.24, 6, 0, 0], "rf": [-0.17, -0.16, -46, 0, 0]}
	c["Guard"] = {"then": "Guard_Stay", "at": [[0.0, SliceShared._whole(armed)], [0.45, SliceShared._whole(armed, reach)]]}
	c["Guard_Stay"] = {"loop": 3.4, "at": [[0.0, SliceShared._whole(armed, reach)]]}
	c["Guard_Down"] = {"then": "Idle", "at": [[0.0, SliceShared._whole(armed, reach)], [0.5, SliceShared._whole(armed, _o(reach, {"look": [28, 2, 0]}))], [1.6, SliceShared._whole(armed)]]}
	# before Tara: his eyes go to the ground, his bow with them
	c["Shamed"] = {"then": "Shamed_Stay", "at": [[0.0, SliceShared._whole(armed)], [1.0, SliceShared._whole(armed, {"look": [-8, 25, 0], "cr": [-4, 2, 0]})]]}
	c["Shamed_Stay"] = {"loop": 7.0, "at": [[0.0, SliceShared._whole(armed, {"look": [-8, 25, 0], "cr": [-4, 2, 0]})]]}
	# an arrow lies on the string, the bow is not raised; and he takes it off again and puts it back
	var nock := {"cr": [-6, 2, 0], "hr": [-6, 1, 0], "look": [10, 4, 0], "lh": [0.17, -0.38, 0.44], "la": [-0.45, -0.55, 0.7, -0.8, 0.2, -0.4, 1], "le": [0.9, -0.3, -0.3], "rh": [-0.13, -0.33, 0.22], "ra": [0.8, -0.3, 0.5, 0.2, 0.2, -1.0, 1], "op": [0.1, 0.0], "re": [-0.9, -0.2, -0.5]}
	c["Nock_Low"] = {"loop": 6.0, "at": [[0.0, SliceShared._whole(armed, nock)], [3.0, SliceShared._whole(armed, _o(nock, {"look": [10, 6, 0], "cr": [-6, 3, 0]}))]]}
	c["Shamed_Nock"] = {"loop": 7.0, "at": [[0.0, SliceShared._whole(armed, _o(nock, {"look": [-10, 26, 0], "cr": [-6, 5, 0]}))]]}
	# he bows with the bow in his left hand, the right one at his heart
	var low := {"hr": [0, 12, 0], "cr": [0, 14, 0], "look": [0, 27, 0], "rh": [-0.03, -0.17, 0.25], "ra": [0.8, 0.45, 0.15, 0.0, 0.1, -1.0, 1], "op": [0.7, 0.0], "re": [-1.0, -0.6, 0.0]}
	c["Bow_Low"] = {"then": "Idle", "at": [[0.0, SliceShared._whole(armed)], [1.4, SliceShared._whole(armed, low)], [3.0, SliceShared._whole(armed, low)], [4.4, SliceShared._whole(armed)]]}
	c["Nock_Off"] = {"then": "Idle", "at": [[0.0, SliceShared._whole(armed, nock)], [0.9, SliceShared._whole(armed, _o(nock, {"look": [4, 22, 0]}))], [1.7, SliceShared._whole(armed, _o(nock, {"look": [2, 18, 0], "rh": [-0.34, -0.20, 0.30], "ra": [0.2, 0.5, 0.8, 0.8, 0.0, -0.2, 1]}))],
		[2.7, SliceShared._whole(armed, {"look": [-4, 8, 0], "rh": [-0.245, 0.20, -0.02], "ra": [0.2, 0.55, -0.8, 0.8, -0.3, 0.0, 1], "op": [0.2, 0.0], "re": [-0.9, 0.5, 0.4]})], [3.7, SliceShared._whole(armed)]]}
	c["Bow_Draw"] = {"at": [[0.0, armed], [1.9, armed]]}
	c.merge(SliceShared.with_bow(c, ["Idle", "Idle_1", "Idle_2", "Idle_3", "Talk_1", "Talk_2", "Talk_3", "Talk_Ask", "Talk_Loud", "Hear_1", "Hear_2", "Walk"], bow))
	c["Arms_Run"] = SliceGait.make(_o(run, {"with": {"lh": [0.41, -0.40, 0.14], "la": [0.10, -0.5, 0.85, -1.0, 0.05, 0.1, 1], "le": [0.7, 0.0, -0.7], "op": [0.15, 0.0]}}))
	c.merge(SliceShared.with_bow(SliceShared.of(s, TEMPER), ["Point", "Point_Up", "Point_Down", "Point_Back", "Stay", "Shoulder", "Bow_Head", "Bow_Head_Stay", "Kneel_Down", "Kneel", "Kneel_Up"], bow))
	return c
