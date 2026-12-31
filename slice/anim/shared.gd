class_name SliceShared
extends RefCounted
## The movements that many scenes of the story share, each made once and done by everybody in his own
## way: from his own way of standing, as fast and as deep as his nature is. Laid beneath a person's own
## clips by SliceManners.of; a clip of the same name in his file takes the place of the one here.
## Those with a way in go on by themselves ("then"):
##   Point, Point_Up, Point_Down, Point_Back    Stay (an arm that holds somebody back)    Namaste    Shoulder (a hand on a shoulder)
##   Kneel_Down > Kneel > Kneel_Up              one knee
##   Knees_Down > Knees > Knees_Up              both, upright; Knees_Sunk: sat back on his heels; Knees_Pray; Knees_Heart: what he holds pressed to his chest;
##                                              Knees_Talk, Knees_Low (his head bowed), Knees_Take (both hands out), Knees_Hold
##   Feet_Down > Feet > Feet_Up                 he touches somebody's feet
##   Bless_Out > Bless > Bless_Back             a hand on the head of one who kneels
##   Lift                                       he raises one who kneels or lies before him by the shoulders
##   Give_Out > Give > Give_Back                both hands, palms up; Give_Low_..: down to one who kneels      Take_Out > Take > Take_Home (> Heart: held at his chest)
##   Hug_Out > Hug > Hug_Back                   two people, 0.50 m apart  Hug_Low: he kneels and takes a child in his arms
##   Sit_Down > Sit > Sit_Up, Sit_Talk, Sit_Hear, Sit_Low (the head sinks)      on the ground
##   Bench_Down > Bench > Bench_Up, Bench_Talk  on a stone or a wall, 0.45 m high
##   Wounded, Wounded_Talk, Wounded_Give, Wounded_Sink                          against a rock
##   Load, Load_Walk    something on his shoulder        Bear, Bear_Walk    somebody in both arms
##   Tow_Hold, Tow, Tow_Slip                 at a rope that comes from above and in front: holding, one long pull, it drags him back
##   Crouch, Crouch_Point    Bow_Head (for the dead, for a queen)

## slow: 1.2 takes a fifth longer   soft: how far he bends and swings (0.8 a king)   neat: 1 knees together, small gestures (a woman in a sari)
## staff: his right hand never leaves his staff, so the left one speaks
## palm: metres each hand keeps further from the other when they are joined (thick hands, see SliceManners.palm)
const PLAIN := {"slow": 1.0, "soft": 1.0, "neat": 0.0, "staff": false, "palm": 0.0}

# hands: [place, where the fingers point and the palm looks]
const OPEN := [0.95, 0.95]


static func _o(a: Dictionary, b: Dictionary) -> Dictionary:
	return a.merged(b, true)


static func of(stand: Dictionary, how := {}) -> Dictionary:
	var h: Dictionary = PLAIN.merged(how, true)
	var s: float = h.slow
	var soft: float = h.soft
	var neat: float = h.neat
	if h.staff or float(stand.get("free", [1.0])[0]) < 0.5:
		return _with_staff(stand, h)
	var c := {}
	var rest := _whole(stand)
	# ---- standing
	var point := {"rh": [-0.24, 0.02, 0.555], "ra": [0.0, 0.10, 1.0, 0.7, -0.7, 0.0, 1], "op": [0.72, rest.op[1]], "re": [-0.8, -0.7, 0.0]}
	c["Point"] = _way(rest, 3.6 * s, [
		[0.30 * s, {"cr": [-4, 2, 0], "look": [0, 2, 0], "rh": [-0.34, -0.36, 0.24], "op": [0.4, rest.op[1]]}],
		[0.80 * s, _o(point, {"cr": [12 * soft, 3, 0], "hr": [4, 2, 0], "look": [0, 0, 0]})],
		[2.40 * s, _o(point, {"cr": [10 * soft, 3, 0], "hr": [4, 2, 0], "look": [0, 1, 0], "rh": [-0.25, 0.0, 0.55]})]])
	c["Point_Up"] = _way(rest, 3.8 * s, [
		[0.35 * s, {"cr": [-4, 0, 0], "look": [0, -8, 0], "rh": [-0.36, -0.30, 0.28]}],
		[0.90 * s, {"cr": [8, -7 * soft, 0], "look": [0, -24, 0], "rh": [-0.22, 0.32, 0.46], "ra": [0.0, 0.62, 0.8, 0.7, -0.6, 0.3, 1], "op": [0.72, rest.op[1]], "re": [-0.9, -0.5, 0.0]}],
		[2.50 * s, {"cr": [7, -6 * soft, 0], "look": [0, -22, 0], "rh": [-0.23, 0.30, 0.47], "ra": [0.0, 0.62, 0.8, 0.7, -0.6, 0.3, 1], "op": [0.72, rest.op[1]], "re": [-0.9, -0.5, 0.0]}]])
	c["Point_Down"] = _way(rest, 3.6 * s, [
		[0.75 * s, {"cr": [8, 9 * soft, 0], "look": [0, 24, 0], "rh": [-0.22, -0.22, 0.52], "ra": [0.0, -0.55, 0.85, 0.7, -0.6, -0.4, 1], "op": [0.72, rest.op[1]], "re": [-0.9, -0.4, -0.2]}],
		[2.30 * s, {"cr": [7, 8 * soft, 0], "look": [0, 22, 0], "rh": [-0.23, -0.23, 0.51], "ra": [0.0, -0.55, 0.85, 0.7, -0.6, -0.4, 1], "op": [0.72, rest.op[1]], "re": [-0.9, -0.4, -0.2]}]])
	# out to his right and a little behind him: over there
	c["Point_Back"] = _way(rest, 3.8 * s, [
		[0.80 * s, {"hr": [-12, 1, 0], "cr": [-26, 0, 2], "look": [-52, 0, 0], "rh": [-0.52, 0.03, 0.26], "ra": [-0.9, 0.08, 0.35, 0.2, -0.6, 0.6, 1], "op": [0.75, rest.op[1]], "re": [-0.4, -0.9, -0.3]}],
		[1.70 * s, {"hr": [-10, 1, 0], "cr": [-22, 0, 2], "look": [-46, 0, 0], "rh": [-0.52, 0.02, 0.27], "ra": [-0.9, 0.05, 0.35, 0.2, -0.6, 0.6, 1], "op": [0.75, rest.op[1]], "re": [-0.4, -0.9, -0.3]}],
		[2.50 * s, {"hr": [-8, 1, 0], "cr": [-18, 1, 2], "look": [2, 1, 0], "rh": [-0.52, -0.02, 0.28], "ra": [-0.9, 0.0, 0.35, 0.2, -0.6, 0.6, 1], "op": [0.75, rest.op[1]], "re": [-0.4, -0.9, -0.3]}]])
	# his arm before the one beside him: leave it
	c["Stay"] = _way(rest, 5.0 * s, [
		[0.55 * s, {"cr": [-5, -1, 0], "look": [0, 0, 0], "rh": [-0.52, -0.20, 0.24], "ra": [-0.55, 0.15, 0.6, 0.35, 0.05, -1.0, 1], "op": [0.9, rest.op[1]], "re": [-0.5, -0.8, -0.3]}],
		[3.90 * s, {"cr": [-5, -1, 0], "look": [0, 0, 0], "rh": [-0.52, -0.21, 0.24], "ra": [-0.55, 0.15, 0.6, 0.35, 0.05, -1.0, 1], "op": [0.9, rest.op[1]], "re": [-0.5, -0.8, -0.3]}]])
	var joined := {"rh": [-0.032 - h.palm, -0.14, 0.33], "lh": [0.032 + h.palm, -0.14, 0.33], "ra": [0.0, 0.94, 0.34, 1, 0, 0, 1], "la": [0.0, 0.94, 0.34, -1, 0, 0, 1], "op": [1, 1], "re": [-1.0, -0.7, 0.0], "le": [1.0, -0.7, 0.0]}
	c["Namaste"] = _way(rest, 4.0 * s, [
		[0.70 * s, _o(joined, {"look": [0, 3, 0], "cr": [0, 2, 0]})],
		[1.40 * s, _o(joined, {"look": [0, 24 * soft, 0], "cr": [0, 11 * soft, 0], "hr": [0, 7 * soft, 0], "hip": [rest.hip[0], rest.hip[1] - 0.01, rest.hip[2] - 0.03]})],
		[2.20 * s, _o(joined, {"look": [0, 23 * soft, 0], "cr": [0, 10 * soft, 0], "hr": [0, 7 * soft, 0], "hip": [rest.hip[0], rest.hip[1] - 0.01, rest.hip[2] - 0.03]})],
		[3.00 * s, _o(joined, {"look": [0, 1, 0], "cr": [0, 0, 0]})]])
	c["Bow_Head"] = {"then": "Bow_Head_Stay", "at": _way(rest, 9.0, [[1.4 * s, {"look": [0, 26, 0], "cr": [0, 7, 0]}]]).at.slice(0, 2)}
	c["Bow_Head_Stay"] = _loop(_o(rest, {"look": [0, 26, 0], "cr": [0, 7, 0]}), 7.2)
	var shoulder := {"cr": [6, 4, 0], "hr": [2, 2, 0], "look": [0, 5, 0], "rh": [-0.17, -0.03, 0.52], "ra": [0.1, -0.05, 1.0, 0.1, -1.0, -0.1, 1], "op": [0.7, rest.op[1]], "re": [-0.9, -0.6, -0.1]}
	c["Shoulder"] = _way(rest, 5.0 * s, [[0.80 * s, shoulder], [3.80 * s, _o(shoulder, {"look": [0, 7, 0]})]])
	# ---- a hand on somebody's head; he who kneels has it 1.25 m above the ground
	var bless := {"cr": [8, 13 * soft, 0], "hr": [3, 8 * soft, 0], "look": [0, 33, 0], "rh": [-0.15, -0.19, 0.50], "ra": [0.05, -0.12, 1.0, 0.0, -1.0, -0.15, 1], "op": [0.85, rest.op[1]], "re": [-1.0, -0.2, -0.1]}
	_ways(c, "Bless", ["Out", "", "Back"], rest, _o(rest, bless), 1.1 * s, 1.0 * s, 6.0, [[0.6, {"rh": [-0.22, -0.10, 0.46], "cr": [6, 6, 0], "look": [0, 26, 0]}]])
	# both hands under his arms, and up
	c["Lift"] = _way(rest, 4.4 * s, [
		[0.95 * s, {"hip": [0, -0.20, -0.08], "hr": [0, 30, 0], "cr": [0, 24, 0], "look": [0, 40, 0], "rh": [-0.20, -0.26, 0.46], "lh": [0.20, -0.26, 0.46], "ra": [0.35, -0.3, 0.9, 0.7, 0.6, 0.0, 1], "la": [-0.35, -0.3, 0.9, -0.7, 0.6, 0.0, 1], "op": [0.8, 0.8], "re": [-0.9, -0.3, -0.3], "le": [0.9, -0.3, -0.3]}],
		[1.35 * s, {"hip": [0, -0.20, -0.08], "hr": [0, 28, 0], "cr": [0, 22, 0], "look": [0, 38, 0], "rh": [-0.20, -0.26, 0.46], "lh": [0.20, -0.26, 0.46], "ra": [0.35, -0.3, 0.9, 0.7, 0.6, 0.0, 1], "la": [-0.35, -0.3, 0.9, -0.7, 0.6, 0.0, 1], "op": [0.7, 0.7], "re": [-0.9, -0.3, -0.3], "le": [0.9, -0.3, -0.3]}],
		[2.60 * s, {"cr": [0, 2, 0], "hr": [0, 2, 0], "look": [0, 5, 0], "rh": [-0.20, -0.10, 0.47], "lh": [0.20, -0.10, 0.47], "ra": [0.2, 0.0, 1.0, 0.7, -0.2, 0.1, 1], "la": [-0.2, 0.0, 1.0, -0.7, -0.2, 0.1, 1], "op": [0.7, 0.7], "re": [-0.9, -0.5, -0.2], "le": [0.9, -0.5, -0.2]}],
		[3.50 * s, {"cr": [0, 1, 0], "look": [0, 3, 0], "rh": [-0.21, -0.12, 0.46], "lh": [0.21, -0.12, 0.46], "ra": [0.2, 0.0, 1.0, 0.7, -0.2, 0.1, 1], "la": [-0.2, 0.0, 1.0, -0.7, -0.2, 0.1, 1], "op": [0.7, 0.7], "re": [-0.9, -0.5, -0.2], "le": [0.9, -0.5, -0.2]}]])
	# ---- something goes from hand to hand
	var give := {"cr": [0, 5 * soft, 0], "hr": [0, 3 * soft, 0], "look": [0, 7, 0], "rh": [-0.115, -0.20, 0.50], "lh": [0.115, -0.20, 0.50], "ra": [0.12, 0.02, 1.0, 0.25, 1.0, 0.0, 1], "la": [-0.12, 0.02, 1.0, -0.25, 1.0, 0.0, 1], "op": [0.75, 0.75], "re": [-0.8, -0.9, -0.2], "le": [0.8, -0.9, -0.2]}
	var held := {"cr": [0, 2, 0], "look": [0, 14, 0], "rh": [-0.10, -0.26, 0.30], "lh": [0.10, -0.26, 0.30], "ra": [0.45, 0.05, 0.9, 0.25, 1.0, 0.0, 1], "la": [-0.45, 0.05, 0.9, -0.25, 1.0, 0.0, 1], "op": [0.65, 0.65], "re": [-0.9, -0.7, -0.3], "le": [0.9, -0.7, -0.3]}
	var heart := {"cr": [0, 5, 0], "look": [0, 20, 0], "rh": [-0.045, -0.17, 0.25], "lh": [0.055, -0.21, 0.26], "ra": [0.75, 0.55, 0.15, 0.0, 0.1, -1.0, 1], "la": [-0.75, 0.50, 0.15, 0.0, 0.1, -1.0, 1], "op": [0.7, 0.7], "re": [-1.0, -0.6, 0.0], "le": [1.0, -0.6, 0.0]}
	c["Hold"] = _loop(_o(rest, held), 6.0)
	c["Heart"] = _loop(_o(rest, heart), 6.0)
	c["Hold_Heart"] = {"then": "Heart", "at": [[0.0, _o(rest, held)], [1.1 * s, _o(rest, heart)]]}
	c["Give_Out"] = {"then": "Give", "at": [[0.0, _o(rest, held)], [0.95 * s, _o(rest, give)]]}
	c["Give"] = _loop(_o(rest, give), 6.0)
	c["Give_Back"] = {"then": "Idle", "at": [[0.0, _o(rest, give)], [0.35 * s, _o(rest, _o(give, {"rh": [-0.14, -0.22, 0.45], "lh": [0.14, -0.22, 0.45]}))], [1.2 * s, rest]]}
	var stoops := _o(rest, _o(give, {"hip": [0.0, -0.07, -0.07], "hr": [0, 17, 0], "cr": [0, 16, 0], "look": [0, 34, 0], "rh": [-0.115, -0.33, 0.46], "lh": [0.115, -0.33, 0.46], "ra": [0.12, 0.45, 1.0, 0.25, 1.0, -0.4, 1], "la": [-0.12, 0.45, 1.0, -0.25, 1.0, -0.4, 1]}))
	c["Give_Low_Out"] = {"then": "Give_Low", "at": [[0.0, _o(rest, held)], [1.1 * s, stoops]]}
	c["Give_Low"] = _loop(stoops, 6.0)
	c["Give_Low_Back"] = {"then": "Idle", "at": [[0.0, stoops], [1.4 * s, rest]]}
	var rope := {"hip": [0.0, -0.13, -0.10], "hr": [0, -6, 0], "cr": [4, -9, 0], "look": [0, -12, 0], "rh": [-0.05, 0.00, 0.44], "lh": [0.05, 0.14, 0.52], "op": [0.0, 0.0], "re": [-0.9, -0.5, -0.1], "le": [0.9, -0.5, -0.1], "lf": [0.15, 0.32, 6, 0, 0], "rf": [-0.17, -0.26, -28, 0, 8]}
	var drawn := _o(rope, {"hip": [0.0, -0.24, -0.26], "hr": [0, -14, 0], "cr": [-6, -16, 0], "look": [0, -20, 0], "rh": [-0.08, -0.20, 0.24], "lh": [0.07, -0.05, 0.34]})
	var dragged := _o(rope, {"hip": [0.0, -0.10, 0.06], "hr": [0, 8, 0], "cr": [8, 8, 0], "rh": [-0.04, 0.12, 0.54], "lh": [0.05, 0.26, 0.58]})
	c["Tow_Hold"] = {"loop": 3.0, "at": [[0.0, _whole(rest, rope)], [1.5, _whole(rest, _o(rope, {"cr": [4, -11, 0], "hip": [0.0, -0.145, -0.12]}))]]}
	c["Tow"] = {"then": "Tow_Hold", "at": [[0.0, _whole(rest, rope)], [0.25, _whole(rest, _o(rope, {"cr": [6, -2, 0], "rh": [-0.05, 0.05, 0.50], "lh": [0.05, 0.20, 0.56]}))], [1.05, _whole(rest, drawn)], [1.45, _whole(rest, drawn)], [2.1, _whole(rest, rope)]]}
	c["Tow_Slip"] = {"then": "Tow_Hold", "at": [[0.0, _whole(rest, rope)], [0.9, _whole(rest, drawn)], [1.3, _whole(rest, drawn)], [1.55, _whole(rest, dragged)], [2.3, _whole(rest, rope)]]}
	c["Take_Out"] = {"then": "Take", "at": [[0.0, _whole(rest, give)], [0.95 * s, _o(rest, _o(give, {"look": [0, 13, 0]}))]]}
	c["Take"] = _loop(_o(rest, _o(give, {"look": [0, 13, 0]})), 6.0)
	c["Take_Home"] = {"then": "Hold", "at": [[0.0, _o(rest, _o(give, {"look": [0, 13, 0]}))], [1.0 * s, _o(rest, held)]]}
	# ---- on one knee, the right one
	var kneel := {"hip": [0.0, -0.455, 0.0], "hr": [0, 0, 0], "cr": [0, 3, 0], "look": [0, 8, 0], "lf": [0.13, 0.38, 6, 0, 0], "rf": [-0.12, -0.50, 0, 0, 72], "lk": [0.15, 0, 1], "rk": [-0.10, -1.0, 0.8],
		"lh": [0.17, -0.42, 0.30], "la": [-0.25, -0.35, 0.9, 0.0, -1.0, -0.3, 1], "op": [rest.op[0], 0.7], "le": [0.9, 0.1, -0.5]}
	if neat > 0.5:
		kneel = _o(kneel, {"lf": [0.09, 0.34, 4, 0, 0], "rf": [-0.08, -0.48, 0, 0, 72], "lk": [0.05, 0, 1], "rh": [-0.10, -0.42, 0.24], "lh": [0.12, -0.38, 0.28]})
	_ways(c, "Kneel", ["Down", "", "Up"], rest, _whole(rest, kneel, true), 1.35 * s, 1.35 * s, 6.0, [[0.45, {"hip": [0.03, -0.20, 0.06], "cr": [0, 10, 0], "hr": [0, 6, 0], "look": [0, 12, 0], "lf": [0.13, 0.38, 6, 0, 0], "rf": [-0.13, -0.30, 0, 0, 48]}]])
	# ---- on both
	var knees := {"hip": [0.0, -0.455, 0.03], "hr": [0, 0, 0], "cr": [0, 2, 0], "look": [0, 4, 0], "lf": [0.11, -0.50, 0, 0, 72], "rf": [-0.11, -0.50, 0, 0, 72], "lk": [0.12, -1.0, 0.8], "rk": [-0.12, -1.0, 0.8]}
	var sunk := {"hip": [0.0, -0.70, -0.20], "hr": [0, 4, 0], "cr": [0, 7, 0], "look": [0, 16, 0], "lf": [0.10, -0.62, 0, 0.028, 150], "rf": [-0.10, -0.62, 0, 0.028, 150], "lk": [0.25, 0.4, 1.0], "rk": [-0.25, 0.4, 1.0],
		"rh": [-0.16, -0.40, 0.30], "lh": [0.16, -0.40, 0.30], "ra": [0.2, -0.25, 0.9, 0.0, -1.0, -0.2, 1], "la": [-0.2, -0.25, 0.9, 0.0, -1.0, -0.2, 1], "op": [0.7, 0.7], "re": [-0.9, -0.1, -0.5], "le": [0.9, -0.1, -0.5]}
	var on_knees := _whole(rest, knees, true)
	_ways(c, "Knees", ["Down", "", "Up"], rest, on_knees, 1.6 * s, 1.7 * s, 6.0, [
		[0.40, {"hip": [0.03, -0.22, 0.06], "cr": [0, 10, 0], "hr": [0, 7, 0], "look": [0, 12, 0], "lf": [0.12, 0.30, 5, 0, 0], "rf": [-0.12, -0.34, 0, 0, 52]}],
		[0.72, {"hip": [0.0, -0.44, 0.03], "cr": [0, 6, 0], "look": [0, 9, 0], "lf": [0.12, 0.12, 3, 0.06, 20], "rf": [-0.11, -0.50, 0, 0, 72], "rk": [-0.12, -1.0, 0.8]}]])
	c["Knees_Sink"] = {"then": "Knees_Sunk", "at": [[0.0, on_knees], [1.2 * s, _whole(rest, sunk, true)]]}
	c["Knees_Sunk"] = _loop(_whole(rest, sunk, true), 6.6)
	c["Knees_Pray"] = _loop(_o(on_knees, _o(joined, {"look": [0, 14, 0], "cr": [0, 6, 0]})), 6.6)
	c["Knees_Heart"] = {"then": "Knees_Heart_Stay", "at": [[0.0, _o(on_knees, held)], [1.3 * s, _o(on_knees, _o(heart, {"cr": [0, 9, 0], "look": [0, 27, 0]}))]]}
	c["Knees_Heart_Stay"] = _loop(_o(on_knees, _o(heart, {"cr": [0, 9, 0], "look": [0, 27, 0]})), 5.0)
	c["Knees_Hold"] = _loop(_o(on_knees, _o(held, {"look": [0, 24, 0]})), 6.0)
	c["Knees_Take"] = _loop(_o(on_knees, _o(give, {"look": [0, 14, 0], "cr": [0, 9, 0], "hr": [0, 5, 0]})), 6.0)
	c["Knees_Talk"] = _way(on_knees, 4.4 * s, [
		[0.7 * s, {"rh": [-0.06, -0.18, 0.28], "ra": [0.88, 0.42, 0.1, 0.0, 0.05, -1.0, 1], "op": [0.6, rest.op[1]], "re": [-1.0, -0.6, 0.1], "look": [0, 12, 0], "cr": [0, 8, 0]}],
		[1.7 * s, {"rh": [-0.22, -0.20, 0.44], "ra": [-0.1, 0.15, 1.0, 0.3, 1.0, 0.0, 1], "op": [0.9, rest.op[1]], "re": [-0.7, -0.9, -0.1], "look": [0, 0, 0], "cr": [0, 7, 0]}],
		[2.9 * s, {"rh": [-0.24, -0.26, 0.42], "ra": [-0.1, 0.05, 1.0, 0.3, 1.0, 0.0, 1], "op": [0.9, rest.op[1]], "re": [-0.7, -0.9, -0.1], "look": [0, 5, 0], "cr": [0, 8, 0]}]])
	c["Knees_Low"] = _loop(_o(on_knees, {"look": [0, 32, 0], "cr": [0, 14, 0]}), 5.0)
	# ---- the feet of his father
	var feet := _whole(rest, _o(sunk, {"hip": [0.0, -0.62, -0.26], "hr": [0, 50, 0], "cr": [0, 34, 0], "look": [0, 66, 0], "rh": [-0.12, -0.10, 0.56], "lh": [0.12, -0.10, 0.56], "ra": [0.0, 0.35, 1.0, 0.2, -0.6, 0.6, 1], "la": [0.0, 0.35, 1.0, -0.2, -0.6, 0.6, 1]}), true)
	c["Feet_Down"] = {"then": "Feet", "at": [[0.0, rest], [0.55 * s, _o(rest, {"hip": [0.03, -0.22, 0.04], "cr": [0, 12, 0], "hr": [0, 8, 0], "look": [0, 22, 0], "lf": [0.12, 0.30, 5, 0, 0], "rf": [-0.12, -0.34, 0, 0, 52]})],
		[1.05 * s, _o(on_knees, {"look": [0, 26, 0], "cr": [0, 14, 0]})], [1.85 * s, feet]]}
	c["Feet"] = _loop(feet, 5.0)
	c["Feet_Up"] = {"then": "Knees", "at": [[0.0, feet], [1.1 * s, on_knees]]}
	# ---- two people in each other's arms; the hands find his back (SliceScene: hands)
	var hug := {"cr": [-6, 9, -4], "hr": [0, 5, 0], "look": [-30, 14, 10], "rh": [-0.10, -0.22, 0.42], "lh": [0.14, 0.0, 0.42], "ra": [0.85, 0.1, 0.45, 0.4, 0.0, -1.0, 1], "la": [-0.85, 0.1, 0.45, -0.4, 0.0, -1.0, 1], "op": [0.8, 0.8], "re": [-1.0, -0.4, 0.2], "le": [1.0, 0.1, 0.2]}
	_ways(c, "Hug", ["Out", "", "Back"], rest, _o(rest, hug), 0.75 * s, 0.9 * s, 6.0, [[0.5, {"rh": [-0.40, -0.12, 0.40], "lh": [0.40, 0.02, 0.40], "op": [0.9, 0.9], "look": [-6, 6, 0]}]])
	c["Hug_Low"] = _loop(_whole(rest, _o(knees, {"cr": [0, 9, 0], "hr": [0, 4, 0], "look": [-26, 16, 10], "rh": [-0.10, -0.16, 0.38], "lh": [0.12, 0.0, 0.38], "ra": hug.ra, "la": hug.la, "op": [0.8, 0.8], "re": hug.re, "le": hug.le}), true), 6.0)
	# ---- on the ground
	var sit := {"hip": [0.0, -0.80, -0.08], "hr": [0, -4, 0], "cr": [0, 6, 0], "look": [0, 5, 0], "lt": [1.0], "rt": [1.0], "lf": [-0.07, 0.24, 0, 0.075, 0], "rf": [0.10, 0.36, 0, 0.075, 0], "lk": [1.0, 0.12, 0.30], "rk": [-1.0, 0.12, 0.30],
		"rh": [-0.32, -0.40, 0.36], "lh": [0.32, -0.40, 0.36], "ra": [-0.30, -0.45, 0.8, 0.0, -0.9, -0.5, 1], "la": [0.30, -0.45, 0.8, 0.0, -0.9, -0.5, 1], "op": [0.6, 0.6], "re": [-0.6, -0.2, -0.7], "le": [0.6, -0.2, -0.7]}
	if neat > 0.5: # both legs to her left, the back straight, the hands in her lap
		sit = {"hip": [-0.03, -0.80, -0.04], "hr": [-14, 0, -3], "cr": [14, 1, 3], "look": [0, 5, 0], "lt": [1.0], "rt": [1.0], "lf": [0.36, -0.10, 0, 0.075, 0], "rf": [0.30, 0.14, 0, 0.07, 0], "lk": [0.35, 0.20, 1.0], "rk": [-0.55, 0.12, 1.0],
			"rh": [-0.02, -0.46, 0.24], "lh": [0.05, -0.44, 0.24], "ra": [0.8, -0.2, 0.5, -0.1, 1.0, 0.0, 1], "la": [-0.8, -0.2, 0.5, 0.1, 1.0, 0.0, 1], "op": [0.6, 0.6], "re": [-0.9, -0.2, -0.3], "le": [0.9, -0.2, -0.3]}
	var seat := _whole(rest, sit, true)
	c["Sit_Down"] = {"then": "Sit", "at": [[0.0, rest], [0.60 * s, _o(rest, {"hip": [0.0, -0.34, -0.06], "hr": [0, 14, 0], "cr": [0, 14, 0], "look": [0, 20, 0], "lf": [0.11, 0.10, 6, 0, 0], "rf": [-0.12, -0.18, 0, 0, 40]})],
		[1.10 * s, _o(seat, {"hip": [0.0, -0.66, -0.06], "hr": [0, 8, 0], "cr": [0, 14, 0], "look": [0, 16, 0], "rh": [-0.40, -0.44, 0.10], "ra": [-0.2, -0.6, 0.6, 0.0, -1.0, 0.0, 1]})], [1.75 * s, seat]]}
	c["Sit"] = {"loop": 8.0, "at": [[0.0, seat], [3.0, _o(seat, {"look": [6, 4, 0]})], [5.6, _o(seat, {"look": [-4, 8, 0], "cr": [0, 8, 0]})]]}
	c["Sit_Up"] = {"then": "Idle", "at": [[0.0, seat], [0.55 * s, _o(seat, {"hip": [0.0, -0.66, -0.02], "hr": [0, 14, 0], "cr": [0, 16, 0], "look": [0, 14, 0]})], [1.05 * s, _o(rest, {"hip": [0.0, -0.36, -0.02], "hr": [0, 16, 0], "cr": [0, 14, 0], "look": [0, 12, 0], "lf": [0.11, 0.12, 6, 0, 0], "rf": [-0.12, -0.18, 0, 0, 40]})], [1.85 * s, rest]]}
	c["Sit_Talk"] = _way(seat, 3.8 * s, [
		[0.6 * s, {"rh": [-0.20, -0.16, 0.44], "ra": [0.05, 0.2, 1.0, 0.25, 1.0, -0.1, 1], "op": [0.9, 0.6], "re": [-0.8, -0.8, -0.2], "look": [0, 1, 0], "cr": [0, 9, 0]}],
		[1.5 * s, {"rh": [-0.32, -0.15, 0.42], "ra": [-0.35, 0.15, 1.0, 0.25, 1.0, -0.1, 1], "op": [0.9, 0.6], "re": [-0.8, -0.8, -0.2], "look": [0, 5, 0], "cr": [-3, 7, 0]}],
		[2.6 * s, {"rh": [-0.31, -0.19, 0.42], "ra": [-0.35, 0.05, 1.0, 0.25, 1.0, -0.1, 1], "op": [0.9, 0.6], "re": [-0.8, -0.8, -0.2], "look": [0, 2, 0], "cr": [-2, 6, 0]}]])
	c["Sit_Hear"] = _way(seat, 3.4 * s, [[0.7 * s, {"look": [2, 6, 3], "cr": [0, 9, 0]}], [1.2 * s, {"look": [2, 13, 3], "cr": [0, 10, 0]}], [1.7 * s, {"look": [2, 5, 3], "cr": [0, 9, 0]}]])
	c["Sit_Low"] = {"then": "Sit_Low_Stay", "at": [[0.0, seat], [1.8 * s, _o(seat, {"look": [0, 36, 0], "cr": [0, 17, 0], "hr": [0, 0, 0]})]]}
	c["Sit_Low_Stay"] = _loop(_o(seat, {"look": [0, 36, 0], "cr": [0, 17, 0], "hr": [0, 0, 0]}), 7.0)
	# ---- on a stone
	var bench := _whole(rest, {"hip": [0.0, -0.40, -0.10], "hr": [0, 2, 0], "cr": [0, 6, 0], "look": [0, 5, 0], "lf": [0.06 + 0.10 * (1.0 - neat), 0.30, 10 * (1.0 - neat), 0, 0], "rf": [-0.06 - 0.12 * (1.0 - neat), 0.22, -12 * (1.0 - neat), 0, 0],
		"rh": [-0.17, -0.42, 0.30], "lh": [0.17, -0.42, 0.30], "ra": [0.1, -0.35, 0.9, 0.0, -1.0, -0.3, 1], "la": [-0.1, -0.35, 0.9, 0.0, -1.0, -0.3, 1], "op": [0.6, 0.6], "re": [-0.9, 0.1, -0.4], "le": [0.9, 0.1, -0.4]}, true)
	_ways(c, "Bench", ["Down", "", "Up"], rest, bench, 1.4 * s, 1.4 * s, 7.0, [[0.55, {"hip": [0.0, -0.24, -0.06], "hr": [0, 20, 0], "cr": [0, 14, 0], "look": [0, 10, 0], "lf": [0.13, 0.28, 8, 0, 0], "rf": [-0.14, 0.20, -10, 0, 0]}]])
	c["Bench_Talk"] = _way(bench, 3.6 * s, [[0.6 * s, {"rh": [-0.24, -0.14, 0.46], "ra": [0.0, 0.2, 1.0, 0.25, 1.0, -0.1, 1], "op": [0.9, 0.6], "re": [-0.8, -0.8, -0.2], "look": [0, 1, 0]}], [2.2 * s, {"rh": [-0.30, -0.17, 0.45], "ra": [-0.2, 0.1, 1.0, 0.25, 1.0, -0.1, 1], "op": [0.9, 0.6], "re": [-0.8, -0.8, -0.2], "look": [0, 4, 0]}]])
	# ---- wounded, his back against a rock: one leg long, one drawn up, a hand at the wound
	var hurt := _whole(rest, {"hip": [0.0, -0.80, 0.05], "hr": [0, -24, 0], "cr": [0, 6, 3], "look": [0, 4, 5], "lf": [0.16, 0.66, 14, 0.17, -72], "rf": [-0.15, 0.34, -14, 0, 0], "lk": [0.4, 1.0, 0.2], "rk": [-0.3, 1.0, 0.4],
		"rh": [0.01, -0.20, 0.235], "ra": [0.85, 0.35, 0.1, 0.0, 0.0, -1.0, 1], "lh": [0.38, -0.50, 0.06], "la": [0.3, -0.7, 0.6, 0.0, -1.0, 0.1, 1], "op": [0.55, 0.6], "re": [-1.0, -0.7, 0.0], "le": [0.9, 0.0, -0.6]}, true)
	c["Wounded"] = _loop(hurt, 3.4)
	c["Wounded_Talk"] = _way(hurt, 4.6, [[0.8, {"look": [0, -2, 0], "cr": [0, 9, 0], "lh": [0.26, -0.30, 0.40], "la": [0.1, 0.1, 1.0, -0.25, 1.0, 0.0, 1], "op": [0.55, 0.85], "le": [0.8, -0.8, -0.2]}], [2.6, {"look": [0, 2, 2], "cr": [0, 8, 1], "lh": [0.28, -0.35, 0.39], "la": [0.1, 0.0, 1.0, -0.25, 1.0, 0.0, 1], "op": [0.55, 0.85], "le": [0.8, -0.8, -0.2]}]])
	# with both hands he lifts it over his head, and holds it out: the last of his strength
	var gives := {"hr": [0, -19, 0], "cr": [0, 14, 0], "look": [0, 4, 0], "rh": [-0.10, -0.16, 0.48], "lh": [0.10, -0.18, 0.47], "ra": [0.12, 0.0, 1.0, 0.25, 1.0, 0.0, 1], "la": [-0.12, 0.0, 1.0, -0.25, 1.0, 0.0, 1], "op": [0.6, 0.6], "re": [-0.8, -0.9, -0.2], "le": [0.8, -0.9, -0.2]}
	c["Wounded_Give"] = {"then": "Wounded_Out", "at": [[0.0, hurt],
		[0.9, _o(hurt, {"look": [0, 18, 0], "cr": [0, 10, 0], "rh": [-0.14, -0.06, 0.24], "lh": [0.14, -0.06, 0.24], "ra": [0.35, 0.85, 0.2, 0.3, 0.0, -1.0, 1], "la": [-0.35, 0.85, 0.2, -0.3, 0.0, -1.0, 1], "op": [0.4, 0.4]})],
		[2.1, _o(hurt, {"look": [0, 30, 0], "cr": [0, 14, 0], "rh": [-0.16, 0.36, 0.24], "lh": [0.16, 0.36, 0.24], "ra": [0.2, 0.9, 0.2, 0.7, 0.0, -0.6, 1], "la": [-0.2, 0.9, 0.2, -0.7, 0.0, -0.6, 1], "op": [0.3, 0.3], "re": [-1, 0, 0.2], "le": [1, 0, 0.2]})],
		[3.3, _o(hurt, gives)]]}
	c["Wounded_Out"] = _loop(_o(hurt, _o(gives, {"rh": [-0.10, -0.19, 0.47], "lh": [0.10, -0.21, 0.46]})), 3.4)
	c["Wounded_Rest"] = {"then": "Wounded", "at": [[0.0, _o(hurt, gives)], [1.3, hurt]]}
	# his head sinks to his shoulder, his hand slips from the wound; nothing falls, nothing jerks
	var gone := _o(hurt, {"look": [16, 40, 10], "cr": [2, 13, 5], "hr": [0, -21, 0], "rh": [-0.10, -0.42, 0.28], "ra": [0.5, -0.4, 0.7, 0.2, 0.9, 0.0, 1], "lh": [0.38, -0.53, 0.06], "op": [0.75, 0.75]})
	c["Wounded_Sink"] = {"then": "Wounded_Gone", "at": [[0.0, hurt], [0.9, _o(hurt, {"cr": [0, 4, 2], "look": [0, 1, 2]})], [2.6, _o(gone, {"rh": [-0.03, -0.30, 0.27]})], [3.6, gone]]}
	c["Wounded_Gone"] = {"still": true, "loop": 4.0, "at": [[0.0, gone]]}
	# ---- carrying
	var burden := {"cr": [0, 4, -4], "hr": [0, 2, 1], "look": [0, 2, -4], "rh": [-0.27, 0.14, 0.17], "ra": [0.1, 0.55, -0.8, 0.7, -0.4, 0.0, 1], "op": [0.35, rest.op[1]], "re": [-0.9, -0.3, 0.4]}
	c["Load"] = _loop(_o(rest, burden), 6.0)
	c["Load_Walk"] = SliceGait.make({"pace": 1.15, "round": 1.18, "carry": 0.65, "wide": 0.11 - 0.03 * neat, "low": 0.055, "roll": 0.030, "lean": 5.0, "bend": 3.0, "arm": [0.36, -0.54, 0.08, 0.14, 0.04],
		"with": {"rh": burden.rh, "ra": burden.ra, "re": burden.re, "op": burden.op, "look": [0, 5, -4]}})
	var bear := {"cr": [0, -4, 0], "hr": [0, -2, 0], "look": [0, 16, 0], "rh": [-0.23, -0.30, 0.40], "lh": [0.23, -0.30, 0.40], "ra": [0.55, 0.15, 0.8, 0.1, 1.0, -0.1, 1], "la": [-0.55, 0.15, 0.8, -0.1, 1.0, -0.1, 1], "op": [0.65, 0.65], "re": [-0.7, -0.8, -0.4], "le": [0.7, -0.8, -0.4]}
	c["Bear"] = _loop(_o(rest, bear), 6.0)
	c["Bear_Walk"] = SliceGait.make({"pace": 0.95, "round": 1.30, "carry": 0.66, "wide": 0.115 - 0.03 * neat, "low": 0.055, "roll": 0.034, "twist": 4.0, "chest": 1.0, "lean": 1.0, "bend": -3.0,
		"with": {"rh": bear.rh, "lh": bear.lh, "ra": bear.ra, "la": bear.la, "re": bear.re, "le": bear.le, "op": bear.op, "look": [0, 13, 0]}})
	# ---- low behind a wall
	var low := _whole(rest, {"hip": [0.0, -0.44, -0.06], "hr": [-8, 24, 0], "cr": [4, 14, 0], "look": [0, -2, 0], "lf": [0.14, 0.24, 8, 0, 0], "rf": [-0.14, -0.24, -10, 0, 40], "lk": [0.3, 0.2, 1], "rk": [-0.3, 0.1, 1],
		"rh": [-0.24, -0.34, 0.30], "lh": [0.20, -0.32, 0.34], "op": [0.5, 0.5]}, true)
	c["Low"] = _loop(low, 5.0)
	c["Low_Point"] = _way(low, 3.4 * s, [[0.6 * s, {"rh": [-0.22, 0.04, 0.53], "ra": [0.0, 0.1, 1.0, 0.7, -0.7, 0.0, 1], "op": [0.75, 0.5], "re": [-0.8, -0.7, 0.0]}], [2.3 * s, {"rh": [-0.23, 0.02, 0.52], "ra": [0.0, 0.1, 1.0, 0.7, -0.7, 0.0, 1], "op": [0.75, 0.5], "re": [-0.8, -0.7, 0.0]}]])
	if stand.has("lw") and stand.lw.size() > 4 and float(stand.lw[4]) > 0.0: # his left hand leans on a stick
		for n in c.keys():
			if not (n.begins_with("Point") or n.begins_with("Bless") or n.begins_with("Bow_Head") or n in ["Stay", "Shoulder"]):
				c.erase(n)
	return c


## One moment with every channel named that any of these movements touches, so that nothing jumps where
## one clip ends and the next begins. `legs`: knees and feet from the change, not from the stand.
static func _whole(stand: Dictionary, change := {}, _legs := false) -> Dictionary:
	var out := {}
	for ch in SliceForge.REST:
		out[ch] = SliceForge.REST[ch].duplicate()
	out.free = [1.0]
	out.merge(stand, true)
	out.merge(change, true)
	for hand in [["ra", stand], ["la", stand]]: # an empty hand that is not told anything hangs as it likes
		if not change.has(hand[0]) and not stand.has(hand[0]):
			out[hand[0]] = SliceForge.REST[hand[0]].duplicate()
	return out


## From standing (or sitting) through these moments and back.
static func _way(base: Dictionary, secs: float, steps: Array) -> Dictionary:
	return SliceManners._from(base, secs, steps)


static func _loop(pose: Dictionary, secs: float) -> Dictionary:
	return {"loop": secs, "at": [[0.0, pose], [secs * 0.5, _o(pose, {"look": [pose.look[0] + 1.5, pose.look[1] + 1.5, pose.look[2] if pose.look.size() > 2 else 0.0]})]]}


## A way in, a stay and a way out. `through`: moments between, at a share of the way in.
static func _ways(c: Dictionary, what: String, names: Array, from: Dictionary, to: Dictionary, secs_in: float, secs_out: float, stay: float, through: Array) -> void:
	var there := [[0.0, from]]
	var back := [[0.0, to]]
	for t in through:
		there.append([t[0] * secs_in, _o(from, t[1])])
	for i in range(through.size() - 1, -1, -1):
		back.append([(1.0 - through[i][0]) * secs_out, _o(from, through[i][1])])
	there.append([secs_in, to])
	back.append([secs_out, from])
	c["%s_%s" % [what, names[0]]] = {"then": what, "at": there}
	c[what] = _loop(to, stay)
	c["%s_%s" % [what, names[2]]] = {"then": "Idle", "at": back}


# ------------------------------------------------------------------ with something in his hands
## The bow in his left hand, upright beside him, whatever the rest of him does; the right hand speaks.
## Gives "Arms_<name>" for each of `names`; played by SliceVanara.play_clip when he is armed.
## hold: {"lh", "la", "le"} as he carries it. When he sinks, the hand stays above the length of the bow.
static func with_bow(clips: Dictionary, names: Array, hold: Dictionary, half := 0.80) -> Dictionary:
	var out := {}
	for n in names:
		if not clips.has(n):
			continue
		var c: Dictionary = clips[n].duplicate()
		c.at = c.at.map(func(m: Array) -> Array:
			var v: Dictionary = m[1].duplicate()
			var hip: Array = v.get("hip", [0.0, -0.03, 0.0])
			var own := hold.duplicate(true)
			own.lh[1] = maxf(own.lh[1], half + 0.03 - 1.44 - hip[1])
			own.op = [v.op[0] if v.has("op") else 0.5, 0.0]
			return [m[0], v.merged(own, true)])
		if c.has("then"):
			c.then = c.then if c.then == "Idle" or c.then in names else c.then
		out["Arms_" + n] = c
	return out


## He who never lets go of his staff points and blesses with the left hand: only what can be done so.
static func _with_staff(stand: Dictionary, h: Dictionary) -> Dictionary:
	var c := {}
	var s: float = h.slow * 1.15
	var over := {"look": [0, 1, 0], "le": [0.8, -0.8, -0.1]}
	c["Point"] = _way(stand, 3.8 * s, [[0.85 * s, _o(over, {"cr": [-10, 7, 3], "lh": [0.26, 0.05, 0.54], "la": [0.0, 0.1, 1.0, -0.7, -0.7, 0.0, 1], "op": [0, 0.75]})], [2.5 * s, _o(over, {"cr": [-9, 8, 3], "lh": [0.27, 0.03, 0.53], "la": [0.0, 0.1, 1.0, -0.7, -0.7, 0.0, 1], "op": [0, 0.75]})]])
	c["Shoulder"] = _way(stand, 5.0 * s, [[0.9 * s, _o(over, {"cr": [-6, 10, 3], "look": [0, 8, 0], "lh": [0.17, -0.02, 0.52], "la": [-0.1, -0.05, 1.0, 0.0, -1.0, 0.0, 1], "op": [0, 0.7]})], [3.8 * s, _o(over, {"cr": [-6, 11, 3], "look": [0, 10, 0], "lh": [0.17, -0.03, 0.52], "la": [-0.1, -0.05, 1.0, 0.0, -1.0, 0.0, 1], "op": [0, 0.7]})]])
	c["Bless"] = _way(stand, 6.0 * s, [[1.1 * s, _o(over, {"cr": [-8, 20, 3], "hr": [-5, 12, -3], "look": [0, 34, 0], "lh": [0.15, -0.17, 0.50], "la": [-0.05, -0.1, 1.0, 0.0, -1.0, -0.1, 1], "op": [0, 0.85]})], [4.8 * s, _o(over, {"cr": [-8, 20, 3], "hr": [-5, 12, -3], "look": [0, 33, 0], "lh": [0.15, -0.17, 0.50], "la": [-0.05, -0.1, 1.0, 0.0, -1.0, -0.1, 1], "op": [0, 0.85]})]])
	c["Bow_Head"] = {"then": "Bow_Head_Stay", "at": [[0.0, stand], [1.5 * s, _o(stand, {"look": [0, 30, 0], "cr": [-3, 15, 4]})]]}
	c["Bow_Head_Stay"] = {"loop": 7.0, "at": [[0.0, _o(stand, {"look": [0, 30, 0], "cr": [-3, 15, 4]})]]}
	# he sits only on a stone (slice/extras/seat.gd), the staff upright beside him, the left hand on his knee
	var seat := _o(stand, {"hip": [0.0, -0.40, -0.10], "hr": [0, 4, 0], "cr": [0, 10, 0], "look": [0, 5, 0], "lf": [0.20, 0.30, 16, 0, 0], "rf": [-0.21, 0.24, -16, 0, 0],
		"rh": [stand.rh[0], stand.rh[1] + 0.30, stand.rh[2]], "lh": [0.24, -0.40, 0.32], "la": [0.0, -0.35, 0.9, 0.0, -1.0, -0.3, 1], "op": [0, 0.6], "le": [0.9, 0.1, -0.4]})
	_ways(c, "Sit", ["Down", "", "Up"], stand, seat, 1.6 * s, 1.6 * s, 7.0, [[0.5, _o(seat, {"hip": [0.0, -0.24, -0.06], "hr": [0, 20, 0], "cr": [0, 14, 0], "look": [0, 10, 0]})]])
	c["Sit_Talk"] = _way(seat, 3.8 * s, [[0.7 * s, _o(over, {"lh": [0.25, -0.12, 0.46], "la": [0.0, 0.2, 1.0, -0.25, 1.0, -0.1, 1], "op": [0, 0.9]})], [2.4 * s, _o(over, {"lh": [0.32, -0.16, 0.45], "la": [0.2, 0.1, 1.0, -0.25, 1.0, -0.1, 1], "op": [0, 0.9], "look": [0, 5, 0]})]])
	c["Sit_Hear"] = _way(seat, 3.4 * s, [[0.7 * s, {"look": [-2, 7, -3]}], [1.2 * s, {"look": [-2, 13, -3]}], [1.7 * s, {"look": [-2, 6, -3]}]])
	c["Sit_Low"] = {"then": "Sit_Low_Stay", "at": [[0.0, seat], [1.8 * s, _o(seat, {"look": [0, 32, 0], "cr": [0, 17, 0]})]]}
	c["Sit_Low_Stay"] = _loop(_o(seat, {"look": [0, 32, 0], "cr": [0, 17, 0]}), 7.0)
	return c
