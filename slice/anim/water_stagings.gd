class_name SliceWaterStagings
extends RefCounted
## Movements for the three scenes of The Falling Water ("A leader drinks last", "Stand still", "They drink"):
## the water skin, the lesson in standing still, falling into the water. Made like slice/anim/stagings.gd; SliceManners.of
## lays them over a person's own clips. Angada: only his double in a scene has these.


static func _o(a: Dictionary, b: Dictionary) -> Dictionary:
	return a.merged(b, true)


static func of(who: String, stand: Dictionary) -> Dictionary:
	match who:
		"angada": return _angada(stand)
		"vali": return _vali(stand)
		"laghu": return _laghu(stand)
		"chapala": return _chapala(stand)
		"hanuman": return _hanuman(stand)
		"jambavan": return _jambavan(stand)
	return {}


static func _angada(stand: Dictionary) -> Dictionary:
	var c := {}
	# ---- the skin
	var skin := {"rh": [-0.10, -0.26, 0.36], "ra": [0.45, 0.35, 0.8, 0.4, 0.8, 0.0, 1], "lh": [0.10, -0.30, 0.34], "la": [-0.45, 0.3, 0.8, -0.4, 0.8, 0.0, 1], "op": [0.45, 0.45], "re": [-0.8, -0.6, -0.3], "le": [0.8, -0.6, -0.3]}
	# he weighs it, looks into its mouth, and knows
	c["Skin_Look"] = {"at": [[0.0, _o(stand, _o(skin, {"look": [0, 10]}))], [0.7, _o(stand, _o(skin, {"rh": [-0.10, -0.22, 0.36], "lh": [0.10, -0.26, 0.34], "look": [0, 20], "cr": [0, 7, 0]}))],
		[1.7, _o(stand, _o(skin, {"rh": [-0.10, -0.20, 0.35], "lh": [0.10, -0.24, 0.33], "look": [-3, 27], "cr": [0, 9, 0]}))], [2.6, _o(stand, _o(skin, {"look": [-2, 25], "cr": [0, 9, 0]}))],
		[3.3, _o(stand, _o(skin, {"look": [-26, 14], "cr": [-8, 5, 0]}))], [6.0, _o(stand, _o(skin, {"look": [-26, 14], "cr": [-8, 5, 0]}))]]}
	# and holds it out to the boy
	var out := _o(skin, {"hr": [-2, 8, 0], "cr": [0, 14, 0], "look": [0, 20], "hip": [0.02, -0.08, 0.04], "rh": [-0.07, -0.20, 0.52], "lh": [0.10, -0.24, 0.50]})
	c["Skin_Give"] = {"at": [[0.0, _o(stand, skin)], [0.8, _o(stand, out)], [2.0, _o(stand, out)], [2.7, _o(stand, {"look": [0, 16], "cr": [0, 8, 0], "rh": [-0.24, -0.34, 0.34], "lh": [0.26, -0.40, 0.30], "op": [0.7, 0.7]})], [3.6, _o(stand, {"look": [0, 14], "cr": [0, 4, 0]})], [7.0, _o(stand, {"look": [0, 13], "cr": [0, 4, 0]})]]}
	# up the cliff, from one empty basin to the next
	c["Look_Up"] = SliceManners._from(stand, 7.0, [[0.9, {"look": [0, -14], "cr": [0, -4, 0]}], [2.6, {"look": [3, -30], "cr": [0, -9, 0], "hip": [0.0, -0.04, -0.03]}], [4.6, {"look": [-3, -38], "cr": [0, -11, 0], "hip": [0.0, -0.04, -0.04]}]])
	# ---- how his father stood
	var still := _o(stand, {"hip": [0.0, -0.17, -0.01], "hr": [0, 3, 0], "cr": [0, 0, 0], "look": [0, 8], "rf": [-0.27, 0.05, -20, 0, 0], "lf": [0.27, -0.05, 20, 0, 0], "rk": [-0.45, 0, 1], "lk": [0.45, 0, 1],
		"rh": [-0.36, -0.52, 0.10], "lh": [0.36, -0.52, 0.10], "op": [0.35, 0.35]})
	c["Still_Set"] = {"then": "Still", "at": [[0.0, stand], [0.45, _o(stand, {"rf": [-0.27, 0.05, -20, 0.10, 0], "hip": [0.05, -0.08, 0.0], "look": [0, 18]})], [0.75, _o(stand, {"rf": [-0.27, 0.05, -20, 0, 0], "hip": [0.0, -0.12, 0.0], "look": [0, 16]})],
		[1.15, _o(still, {"lf": [0.27, -0.05, 20, 0.08, 0], "hip": [-0.05, -0.12, 0.0]})], [1.45, _o(still, {"hip": [0.0, -0.20, 0.0]})], [1.9, still]]}
	c["Still"] = {"loop": 6.0, "at": [[0.0, still], [3.0, _o(still, {"look": [2, 7]})]]}
	# somebody throws himself against him: the blow runs through him and into the ground
	c["Still_Hit"] = {"then": "Still", "at": [[0.0, still], [0.07, _o(still, {"hip": [0.0, -0.19, -0.025], "cr": [2, 5, 0], "look": [0, 12]})], [0.35, _o(still, {"hip": [0.0, -0.185, 0.0]})], [0.9, still]]}
	# the open hand on the boy's chest, no more than a gust of wind
	var step := _o(stand, {"rf": [-0.14, 0.16, -4, 0, 0], "lf": [0.17, -0.20, 26, 0, 6], "hip": [0.0, -0.09, 0.02], "look": [0, 15], "lh": [0.36, -0.46, 0.14]})
	c["Push_Soft"] = {"then": "Push_Rest", "at": [[0.0, step], [0.35, _o(step, {"cr": [-12, 0, 0], "rh": [-0.20, -0.24, 0.28], "ra": [0.1, 0.9, 0.35, 0.1, -0.35, 1.0, 1], "op": [0.9, 0.5], "re": [-0.9, -0.5, -0.3]})],
		[0.62, _o(step, {"hip": [0.0, -0.10, 0.07], "cr": [16, 10, 0], "rh": [-0.10, -0.27, 0.54], "ra": [0.1, 0.9, 0.35, 0.1, -0.35, 1.0, 1], "op": [1.0, 0.5], "re": [-0.9, -0.5, -0.3]})],
		[0.85, _o(step, {"hip": [0.0, -0.10, 0.06], "cr": [14, 9, 0], "rh": [-0.12, -0.28, 0.50], "ra": [0.1, 0.9, 0.35, 0.1, -0.35, 1.0, 1], "op": [0.9, 0.5], "re": [-0.9, -0.5, -0.3]})], [1.4, _o(step, {"look": [0, 20]})]]}
	c["Push_Rest"] = {"loop": 5.0, "at": [[0.0, _o(step, {"look": [0, 20]})], [2.5, _o(step, {"look": [2, 19]})]]}
	# feet, knees; then two fingers to his own eyes
	# his father pushes him, and he has to take a step: the right foot goes back, and he comes to rest on it
	var moved := _o(still, {"hip": [-0.02, -0.12, -0.17], "hr": [0, -2, 0], "cr": [-6, -4, 0], "look": [0, 10], "rf": [-0.24, -0.38, -34, 0, 0], "lf": [0.20, 0.02, 12, 0, 0]})
	c["Moved"] = {"at": [[0.0, still], [0.10, _o(still, {"cr": [-12, -5, 0], "hip": [0.0, -0.19, -0.05]})], [0.28, _o(moved, {"rf": [-0.26, -0.20, -28, 0.12, 0], "hip": [0.0, -0.15, -0.13], "cr": [-14, -8, 0], "rh": [-0.52, -0.34, 0.12], "lh": [0.46, -0.38, 0.16]})],
		[0.46, _o(moved, {"hip": [-0.02, -0.16, -0.20], "cr": [-10, -3, 0]})], [0.95, moved], [1.8, _o(moved, {"look": [0, 16]})], [2.6, _o(moved, {"look": [0, 6], "cr": [-3, 0, 0]})], [6.0, _o(moved, {"look": [0, 6], "cr": [-3, 0, 0]})]]}
	c["Teach"] = SliceManners._from(stand, 6.0, [
		[0.6, {"look": [0, 34], "cr": [0, 10, 0], "rh": [-0.24, -0.34, 0.42], "ra": [0.1, -0.9, 0.5, 0.6, -0.3, 0.2, 1], "op": [0.7, 0.5]}],
		[1.5, {"look": [0, 34], "cr": [0, 10, 0], "rh": [-0.36, -0.36, 0.40], "ra": [-0.3, -0.9, 0.5, 0.6, -0.3, 0.2, 1], "lh": [0.36, -0.36, 0.40], "la": [0.3, -0.9, 0.5, -0.6, -0.3, 0.2, 1], "op": [0.8, 0.8]}],
		[2.5, {"look": [0, 22], "cr": [0, 6, 0], "hip": [0, -0.06, 0], "rh": [-0.33, -0.30, 0.38], "ra": [0.0, 0.0, 1.0, 0.0, -1.0, 0.0, 1], "lh": [0.33, -0.30, 0.38], "la": [0.0, 0.0, 1.0, 0.0, -1.0, 0.0, 1], "op": [0.9, 0.9]}],
		[3.1, {"look": [0, 18], "cr": [0, 6, 0], "hip": [0, -0.15, 0], "rh": [-0.33, -0.40, 0.38], "ra": [0.0, 0.0, 1.0, 0.0, -1.0, 0.0, 1], "lh": [0.33, -0.40, 0.38], "la": [0.0, 0.0, 1.0, 0.0, -1.0, 0.0, 1], "op": [0.9, 0.9]}],
		[4.2, {"look": [0, 14], "cr": [0, 3, 0]}]])
	c["Teach_Eyes"] = SliceManners._from(stand, 4.4, [
		[0.5, {"look": [0, 16], "cr": [0, 5, 0], "rh": [-0.24, -0.18, 0.46], "ra": [0.0, 0.2, 1.0, 0.0, -1.0, 0.2, 1], "op": [0.95, 0.5]}],
		[1.0, {"look": [0, 15], "cr": [0, 5, 0], "rh": [-0.27, -0.24, 0.42], "ra": [0.0, 0.0, 1.0, 0.0, -1.0, 0.2, 1], "op": [0.9, 0.5]}],
		[1.7, {"look": [0, 13], "cr": [0, 6, 0], "rh": [-0.15, 0.06, 0.32], "ra": [0.35, 0.85, -0.35, 0.2, 0.3, -1.0, 1], "op": [0.35, 0.5], "re": [-0.9, -0.6, 0.0]}],
		[2.8, {"look": [0, 13], "cr": [0, 6, 0], "rh": [-0.15, 0.05, 0.33], "ra": [0.35, 0.85, -0.35, 0.2, 0.3, -1.0, 1], "op": [0.35, 0.5], "re": [-0.9, -0.6, 0.0]}]])
	# "always?" the smile goes; his eyes are somewhere else
	c["Closes"] = SliceManners._from(stand, 9.0, [
		[0.7, {"look": [0, 14]}], [1.7, {"look": [-20, 22], "cr": [-4, 7, 1], "hip": [0.02, -0.055, -0.01], "op": [0.2, 0.2]}], [3.2, {"look": [-24, 25], "cr": [-5, 9, 1], "hip": [0.02, -0.055, -0.01], "op": [0.0, 0.0]}],
		[4.4, {"look": [-22, 23], "cr": [-4, 8, 1], "op": [0.0, 0.1]}], [7.5, {"look": [-22, 24], "cr": [-4, 8, 1], "op": [0.0, 0.1]}]])
	# ---- he drinks at last: both hands, and the second time slower
	var cup := {"rh": [-0.045, -0.24, 0.42], "lh": [0.045, -0.24, 0.42], "ra": [0.35, 0.1, 0.9, 0.5, 0.9, 0, 1], "la": [-0.35, 0.1, 0.9, -0.5, 0.9, 0, 1], "op": [0.6, 0.6], "re": [-0.8, -0.9, 0], "le": [0.8, -0.9, 0]}
	var low := _o(cup, {"hip": [0.0, -0.40, -0.10], "hr": [0, 34, 0], "cr": [0, 26, 0], "look": [0, 40], "rh": [-0.05, -0.36, 0.40], "lh": [0.05, -0.36, 0.40], "rf": [-0.17, 0.10, -10, 0, 0], "lf": [0.17, -0.14, 14, 0, 10]})
	var up := _o(cup, {"rh": [-0.045, 0.0, -7.0], "lh": [0.045, 0.0, -7.0], "ra": [0.4, 0.6, 0.5, 0.5, 0.5, -0.7, 1], "la": [-0.4, 0.6, 0.5, -0.5, 0.5, -0.7, 1], "look": [0, -4], "cr": [0, 3, 0], "hr": [0, 4, 0]})
	c["Drink"] = {"at": [[0.0, stand], [0.8, _o(stand, low)], [1.2, _o(stand, _o(low, {"rh": [-0.05, -0.40, 0.40], "lh": [0.05, -0.40, 0.40]}))], [2.1, _o(stand, up)], [3.4, _o(stand, _o(up, {"look": [0, -14], "cr": [0, -3, 0]}))],
		[4.2, _o(stand, {"look": [0, -6], "cr": [0, -5, 0], "rh": [-0.24, -0.34, 0.34], "lh": [0.24, -0.34, 0.34], "op": [0.8, 0.8]})], [6.5, _o(stand, {"look": [0, -4], "cr": [0, -3, 0]})]]}
	return c


## Vali, the evening after the grove: one open hand on his son's shoulder, and a push.
static func _vali(stand: Dictionary) -> Dictionary:
	var c := {}
	var flat := {"ra": [0.1, 0.95, 0.3, 0.1, -0.3, 1.0, 1], "op": [0.9, 0.4], "re": [-0.9, -0.6, -0.3]}
	var ready := _o(stand, _o(flat, {"lf": [0.16, 0.14, 8, 0, 0], "rf": [-0.15, -0.14, -18, 0, 0], "hip": [0.0, -0.07, 0.0], "look": [0, 7], "rh": [-0.24, -0.10, 0.32]}))
	var far := _o(ready, {"hip": [0.0, -0.10, 0.08], "cr": [22, 8, 0], "look": [-14, 8], "rh": [-0.14, -0.07, 0.56]})
	c["Push_Son"] = {"at": [[0.0, ready], [0.35, _o(ready, {"cr": [-8, 2, 0], "rh": [-0.25, -0.10, 0.27]})], [0.55, far], [0.75, _o(far, {"rh": [-0.15, -0.09, 0.54]})], [1.4, _o(ready, {"rh": [-0.26, -0.30, 0.36]})],
		[2.2, _o(stand, {"lf": ready.lf, "rf": ready.rf, "hip": ready.hip, "look": [0, 8]})], [6.0, _o(stand, {"lf": ready.lf, "rf": ready.rf, "hip": ready.hip, "look": [0, 8]})]]}
	return c


static func _laghu(stand: Dictionary) -> Dictionary:
	var c := {}
	var seat: Dictionary = SliceShared.of(stand).Sit.at[0][1]
	var plump := _o(seat, {"rh": [-0.42, -0.50, -0.02], "lh": [0.42, -0.50, -0.02], "ra": [-0.3, -0.7, 0.3, 0.0, -1.0, 0.0, 1], "la": [0.3, -0.7, 0.3, 0.0, -1.0, 0.0, 1], "op": [0.9, 0.9], "cr": [0, -4, 0], "look": [0, -10]})
	var hold := {"rh": [-0.13, -0.13, 0.36], "lh": [0.13, -0.13, 0.36], "ra": [0.1, 0.3, 1.0, 0.5, 0.8, 0.0, 1], "la": [-0.1, 0.3, 1.0, -0.5, 0.8, 0.0, 1], "op": [0.5, 0.5], "re": [-0.8, -0.8, -0.2], "le": [0.8, -0.8, -0.2]}
	# he has the skin, and does not drink
	c["Skin_Ask"] = {"at": [[0.0, _o(stand, _o(hold, {"rh": [-0.12, -0.06, 0.48], "lh": [0.12, -0.06, 0.48], "look": [0, 0], "cr": [0, 4, 0]}))], [0.8, _o(stand, _o(hold, {"look": [0, 14]}))], [1.5, _o(stand, _o(hold, {"look": [0, -14], "cr": [0, -3, 0]}))],
		[3.6, _o(stand, _o(hold, {"look": [4, -14, 5], "cr": [0, -3, 0]}))], [7.0, _o(stand, _o(hold, {"look": [2, -12, 3], "cr": [0, -2, 0]}))]]}
	# splashing about: both arms through the water, a turn, a laugh into the air
	c["Splash_About"] = {"loop": 2.8, "at": [[0.0, _o(stand, {"hip": [0.05, -0.12, 0.02], "cr": [28, 16, 0], "look": [10, 12], "rh": [-0.10, -0.50, 0.44], "lh": [0.44, -0.40, 0.10], "op": [0.9, 0.9]})],
		[0.45, _o(stand, {"hip": [0.0, 0.0, 0.03], "cr": [-4, -8, 0], "look": [0, -24], "rh": [-0.36, 0.30, 0.30], "lh": [0.36, 0.26, 0.28], "op": [1.0, 1.0], "lf": [0.13, -0.02, 10, 0.05, 20]})],
		[1.4, _o(stand, {"hip": [-0.05, -0.12, 0.02], "cr": [-28, 16, 0], "look": [-10, 12], "rh": [-0.44, -0.40, 0.10], "lh": [0.10, -0.50, 0.44], "op": [0.9, 0.9]})],
		[1.85, _o(stand, {"hip": [0.0, 0.0, 0.03], "cr": [4, -8, 0], "look": [0, -24], "rh": [-0.36, 0.26, 0.28], "lh": [0.36, 0.30, 0.30], "op": [1.0, 1.0], "rf": [-0.13, 0.04, -8, 0.05, 20]})]]}
	# with all his might: hands on the armour, the whole boy a slope behind them, his feet running on the spot
	var flat := {"ra": [0.05, 1.0, 0.25, 0.1, -0.25, 1.0, 1], "la": [-0.05, 1.0, 0.25, -0.1, -0.25, 1.0, 1], "op": [1.0, 1.0], "re": [-0.8, -0.6, 0.0], "le": [0.8, -0.6, 0.0]}
	var lean := _o(stand, _o(flat, {"hip": [0.0, -0.20, -0.16], "hr": [0, 24, 0], "cr": [0, 14, 0], "look": [0, 20], "rh": [-0.13, 0.12, 0.50], "lh": [0.13, 0.12, 0.50], "rf": [-0.12, -0.62, -6, 0, 40], "lf": [0.12, -0.30, 6, 0, 24]}))
	var shove := [[0.0, stand], [0.35, _o(stand, _o(flat, {"hip": [0.0, -0.14, -0.10], "cr": [0, -4, 0], "rh": [-0.18, -0.10, 0.22], "lh": [0.18, -0.10, 0.22]}))], [0.6, lean]]
	for i in 4:
		var t := 0.85 + i * 0.42
		shove.append([t, _o(lean, {"hip": [0.03 * (1 if i % 2 else -1), -0.24, -0.14], "look": [6 * (1 if i % 2 else -1), 34], ("rf" if i % 2 else "lf"): [-0.12 if i % 2 else 0.12, -0.34, 0, 0.09, 30]})])
		shove.append([t + 0.2, _o(lean, {"hip": [0.0, -0.21, -0.12], "look": [0, 36], ("rf" if i % 2 else "lf"): [-0.12 if i % 2 else 0.12, -0.64, 0, 0, 40]})])
	shove += [[2.9, _o(stand, {"hip": [0.0, -0.12, -0.05], "cr": [0, 20, 0], "look": [0, 16], "rh": [-0.26, -0.42, 0.26], "lh": [0.26, -0.42, 0.26], "op": [0.8, 0.8]})], [3.5, _o(stand, {"cr": [0, 6, 0], "look": [0, -10]})]]
	c["Shove"] = {"at": shove}
	# out of the run against him, and off again: arms in the air, and down on his seat
	c["Bounce"] = {"then": "Sat_Wet", "at": [[0.0, _o(lean, {"hip": [0.0, -0.10, 0.02], "hr": [0, 14, 0], "rh": [-0.14, 0.0, 0.40], "lh": [0.14, 0.0, 0.40]})], [0.09, _o(lean, {"hip": [0.0, -0.12, 0.06], "rh": [-0.14, 0.0, 0.28], "lh": [0.14, 0.0, 0.28], "look": [0, 6]})],
		[0.32, _o(stand, {"hip": [0.0, -0.22, -0.16], "hr": [0, -16, 0], "cr": [0, -8, 0], "look": [0, -6], "rh": [-0.42, 0.20, 0.26], "lh": [0.42, 0.24, 0.22], "op": [1.0, 1.0], "rf": [-0.13, 0.16, -8, 0.06, 0], "lf": [0.13, -0.10, 10, 0, 0]})],
		[0.62, _o(plump, {"rh": [-0.50, -0.10, 0.20], "lh": [0.50, -0.06, 0.18]})], [0.80, _o(plump, {"cr": [0, 14, 0], "look": [0, 12]})], [1.1, plump]]}
	c["Sat_Wet"] = {"loop": 4.0, "at": [[0.0, plump], [2.0, _o(plump, {"look": [3, -12, 3]})]]}
	# he tries it himself
	var brave := _o(stand, {"hip": [0.0, -0.16, 0.0], "hr": [0, 4, 0], "cr": [0, 2, 0], "look": [0, -12], "rf": [-0.24, 0.05, -20, 0, 0], "lf": [0.24, -0.04, 20, 0, 0], "rk": [-0.45, 0, 1], "lk": [0.45, 0, 1], "rh": [-0.42, -0.42, 0.14], "lh": [0.42, -0.42, 0.14], "op": [0.2, 0.2]})
	c["Stance_Set"] = {"then": "Stance", "at": [[0.0, stand], [0.5, _o(stand, {"look": [0, 34], "cr": [0, 10, 0]})], [0.8, _o(brave, {"rf": [-0.24, 0.05, -20, 0.10, 0], "hip": [0.05, -0.05, 0], "look": [0, 34], "cr": [0, 8, 0]})], [1.2, _o(brave, {"lf": [0.24, -0.04, 20, 0.10, 0], "hip": [-0.05, -0.07, 0], "look": [0, 32], "cr": [0, 8, 0]})],
		[1.9, _o(brave, {"hip": [0.0, -0.05, 0.0], "look": [0, 20]})], [2.6, _o(brave, {"hip": [0.0, -0.20, 0.0], "look": [0, 0]})], [3.1, brave]]}
	c["Stance"] = {"loop": 3.0, "at": [[0.0, brave], [1.5, _o(brave, {"hip": [0.01, -0.17, 0.0]})]]}
	# a touch, and he goes over; the arms look for something to hold on to
	c["Topple"] = {"then": "Sat_Wet", "at": [[0.0, brave], [0.10, _o(brave, {"cr": [0, -8, 0], "look": [0, 6]})], [0.40, _o(stand, {"hip": [0.0, -0.10, -0.18], "hr": [0, -14, 0], "cr": [0, -10, 0], "look": [0, 8], "rh": [-0.36, 0.34, 0.20], "lh": [0.46, -0.06, 0.24], "op": [1.0, 1.0], "rf": [-0.18, -0.16, -10, 0, 0], "lf": [0.18, 0.10, 10, 0.12, 0]})],
		[0.66, _o(stand, {"hip": [0.02, -0.36, -0.26], "hr": [0, -10, 0], "cr": [0, 0, 0], "look": [0, 4], "rh": [-0.50, 0.02, 0.10], "lh": [0.38, 0.32, 0.18], "op": [1.0, 1.0], "rf": [-0.18, -0.10, -10, 0, 0], "lf": [0.18, 0.16, 10, 0.08, 0]})],
		[0.92, _o(plump, {"cr": [0, 14, 0], "look": [0, 14]})], [1.25, plump]]}
	c["Topple_2"] = {"then": "Sat_Wet", "at": [[0.0, brave], [0.10, _o(brave, {"cr": [14, -4, 0], "look": [0, 6]})], [0.42, _o(stand, {"hip": [0.10, -0.12, -0.10], "hr": [20, -6, 10], "cr": [20, -4, 10], "look": [-10, 10], "rh": [-0.30, 0.36, 0.26], "lh": [0.52, 0.10, 0.02], "op": [1.0, 1.0], "rf": [-0.10, 0.10, -10, 0.16, 0], "lf": [0.24, -0.12, 20, 0, 0]})],
		[0.86, _o(plump, {"cr": [0, 16, 0], "look": [0, 20], "rh": [-0.46, -0.10, 0.26]})], [1.2, plump]]}
	# the fourth time: back, arms round, forward again, and there he is
	c["Stands"] = {"then": "Stance", "at": [[0.0, brave], [0.10, _o(brave, {"cr": [0, -8, 0], "look": [0, 0]})], [0.38, _o(brave, {"hip": [0.0, -0.18, -0.10], "hr": [0, -8, 0], "cr": [0, -8, 0], "look": [0, 4], "rh": [-0.52, 0.02, 0.22], "lh": [0.52, 0.06, 0.18], "op": [1.0, 1.0]})],
		[0.75, _o(brave, {"hip": [0.03, -0.24, 0.05], "hr": [0, 10, 0], "cr": [0, 14, 0], "look": [0, 4], "rh": [-0.50, -0.20, -0.10], "lh": [0.50, 0.04, 0.22], "op": [1.0, 1.0]})], [1.15, _o(brave, {"hip": [-0.02, -0.21, -0.02], "rh": [-0.50, -0.20, 0.16], "lh": [0.50, -0.24, 0.10], "op": [0.8, 0.8], "look": [0, 12]})],
		[1.7, _o(brave, {"look": [0, 16], "op": [0.4, 0.4]})], [2.3, _o(brave, {"look": [0, -4]})], [2.9, brave]]}
	return c


static func _chapala(stand: Dictionary) -> Dictionary:
	# she has seen it: from the boy to Angada, and her eyes stay on him
	return {"Sees_It": SliceManners._from(stand, 7.0, [[0.6, {"look": [-24, 10], "cr": [-6, 3, 0]}], [1.5, {"look": [-20, 9], "cr": [-6, 3, 0]}], [2.3, {"look": [6, -2], "cr": [0, 1, 0]}], [5.8, {"look": [8, -1], "cr": [2, 1, 0]}]])}


static func _hanuman(stand: Dictionary) -> Dictionary:
	# one hand goes up, flat: quiet. Then his head turns, and he listens to the ground
	return {"Hush": {"at": [[0.0, stand], [0.55, _o(stand, {"rh": [-0.34, 0.12, 0.34], "ra": [0.0, 1.0, 0.1, 0.1, -0.1, 1.0, 1], "op": [0.95, 0.4], "re": [-0.8, -0.8, 0.0], "look": [0, 2]})], [2.2, _o(stand, {"rh": [-0.34, 0.12, 0.34], "ra": [0.0, 1.0, 0.1, 0.1, -0.1, 1.0, 1], "op": [0.95, 0.4], "re": [-0.8, -0.8, 0.0], "look": [-22, 12], "cr": [-6, 5, 0]})],
		[8.0, _o(stand, {"rh": [-0.34, 0.09, 0.34], "ra": [0.0, 1.0, 0.1, 0.1, -0.1, 1.0, 1], "op": [0.9, 0.4], "re": [-0.8, -0.8, 0.0], "look": [-26, 17], "cr": [-7, 7, 0]})]]}}


## He lets himself down with his staff before him, both hands on it at last, and his head sinks: like a rock in the river.
static func _jambavan(stand: Dictionary) -> Dictionary:
	var seat := _o(stand, {"hip": [0.0, -0.80, -0.08], "hr": [0, -2, 0], "cr": [0, 8, 0], "look": [0, 6], "lt": [1.0], "rt": [1.0], "lf": [-0.07, 0.24, 0, 0.075, 0], "rf": [0.10, 0.36, 0, 0.075, 0],
		"lk": [1.0, 0.12, 0.30], "rk": [-1.0, 0.12, 0.30], "lh": [0.34, -0.42, 0.34], "op": [0, 0.6]})
	var half := _o(stand, {"hip": [0.0, -0.36, -0.10], "hr": [0, 16, 0], "cr": [0, 14, 0], "look": [0, 18], "lh": [0.38, -0.44, 0.22]})
	var c := {}
	c["Sit_Down"] = {"then": "Sit", "at": [[0.0, stand], [0.9, half], [1.5, _o(seat, {"hip": [0.0, -0.68, -0.08], "hr": [0, 8, 0], "cr": [0, 14, 0], "look": [0, 16]})], [2.1, _o(seat, {"look": [0, -10], "cr": [0, -2, 0]})], [3.2, seat]]}
	c["Sit"] = {"loop": 8.0, "at": [[0.0, seat], [3.0, _o(seat, {"look": [6, 10]})], [5.6, _o(seat, {"look": [-4, 12], "cr": [0, 10, 0]})]]}
	return c
