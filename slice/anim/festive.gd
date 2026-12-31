class_name SliceFestive
extends RefCounted
## What people do on a festive evening and at a table; made like slice/anim/shared.gd, from each one's own way of standing.
## All that has a beat goes at one beat every 0.6 seconds, so that a street claps, drums and dances together.
##   Light_Low, Light_Sill      a lamp on the ground 0.45 m before him, and one on a sill 1.0 m high (0.5 m before him); once
##   Clap, Dance                to the music, going round and round
##   Flute, Drum                standing with the flute; sitting on the ground, the drum across his lap. Both come with the thing itself (PROPS)
##   Bench_Taste, Bench_Pass    at the table: he tastes from his bowl; he hands a bowl on to his left
##   Bench_Shell                beans in the lap, one after the other
##   Rail                       both hands on a rail 0.95 m high, 0.35 m before him
##   Borne                      he lies across somebody's arms, hurt or asleep (SliceVanara.carry)
##   Shoulder_Low, Give_Low_Out > Give_Low > Give_Low_Back   grown-ups with a child (1.25 m) before them: a hand on his shoulder; something held out to him.
##                              Bless is a hand on his head, Hug_Low a hug on their knees; both fit as they are, 0.6 m apart
##   Look_Up, Tug, Listen       a child: up at a grown-up; pulling at his cloth (his hand at 0.7 m, 0.3 m before him); on the ground, chin in hands
const BEAT := 0.6
const MUSIC := ["Light_Low", "Light_Sill", "Clap", "Dance", "Flute", "Drum", "Bench_Taste", "Bench_Pass", "Bench_Shell", "Rail"]
const TABLE := ["Light_Low", "Light_Sill", "Clap", "Bench_Taste", "Bench_Pass", "Rail"]
const WHO := {"angada": ["Clap", "Dance", "Rail", "Bench_Taste", "Bench_Pass"], "rama": ["Rail"], "sita": ["Rail"], "hanuman": ["Rail"], "sugriva": ["Rail", "Bench_Taste"], "vibhishana": ["Rail"], "jambavan": ["Bench_Taste"], "young": MUSIC, "young_2": MUSIC, "elder": MUSIC, "guard": ["Clap", "Light_Sill", "Rail"],
	"woman": ["Light_Low", "Light_Sill", "Clap", "Dance", "Bench_Taste", "Bench_Pass", "Bench_Shell", "Rail"], "woman_2": ["Light_Low", "Light_Sill", "Clap", "Dance", "Bench_Taste", "Bench_Pass", "Bench_Shell", "Rail"],
	"child": ["Light_Low", "Clap", "Dance", "Look_Up", "Tug", "Listen", "Bench_Taste", "Borne"],
	"chapala": TABLE + ["Dance"], "laghu": TABLE + ["Dance", "Borne"], "laghu_lame": TABLE + ["Borne"], "dadhimukha": TABLE, "nila": TABLE, "nala": TABLE + ["Dance"], "mainda": TABLE + ["Dance"], "dvivida": TABLE + ["Dance"], "sushena": TABLE, "gandhamadana": TABLE}


static func _o(a: Dictionary, b: Dictionary) -> Dictionary:
	return a.merged(b, true)


static func of(who: String, stand: Dictionary, how := {}) -> Dictionary:
	if not WHO.has(who):
		return {}
	var h: Dictionary = SliceShared.PLAIN.merged(how, true)
	var s: float = h.slow
	var neat: float = h.neat
	var rest := SliceShared._whole(stand)
	var c := {}
	# ---- a lamp: down on one knee, the taper to the wick, the other hand behind the flame, a look, and up
	var low := {"hip": [0.0, -0.50, -0.05], "hr": [0, 22, 0], "cr": [6, 18, 0], "look": [0, 26, 0], "lf": [0.13, 0.26, 6, 0, 0], "rf": [-0.12, -0.42, 0, 0, 62], "lk": [0.35 - 0.3 * neat, 0, 1], "rk": [-0.12, -0.8, 0.8],
		"rh": [-0.12, 0.26, 0.42, 3.0], "ra": [0.35, -0.45, 0.8, 0.7, -0.4, 0.3, 1], "op": [0.25, 0.75], "re": [-0.9, -0.2, -0.3], "lh": [0.15, 0.24, 0.46, 3.0], "la": [-0.55, 0.45, 0.6, -0.8, 0.1, -0.5, 1], "le": [0.9, -0.2, -0.2]}
	var half := {"hip": [0.02, -0.24, 0.0], "hr": [0, 14, 0], "cr": [0, 14, 0], "look": [0, 22, 0], "lf": [0.13, 0.26, 6, 0, 0], "rf": [-0.12, -0.42, 0, 0, 58]}
	# one foot after the other is lifted to its place, neither is dragged
	var mid := func(ch: String, up: float, tilt: float) -> Array: return [(rest[ch][0] + half[ch][0]) * 0.5, (rest[ch][1] + half[ch][1]) * 0.5, half[ch][2], up, tilt]
	var step := {"hip": [0.03, -0.09, 0.03], "hr": [0, 5, 0], "cr": [0, 7, 0], "look": [0, 13, 0], "lf": half.lf, "rf": mid.call("rf", 0.09, 34)}
	var first := {"hip": [-0.04, -0.05, 0.0], "look": [0, 9, 0], "lf": mid.call("lf", 0.06, 8), "rf": rest.rf}
	var stood := {"hip": [0.03, -0.06, 0.03], "look": [0, 11, 0], "lf": half.lf, "rf": rest.rf}
	c["Light_Low"] = SliceShared._way(rest, 5.6 * s, [[0.18 * s, first], [0.36 * s, stood], [0.56 * s, step], [0.78 * s, half], [1.4 * s, low], [2.1 * s, _o(low, {"rh": [-0.05, 0.20, 0.46, 3.0], "look": [0, 30, 0]})], [3.1 * s, _o(low, {"rh": [-0.05, 0.20, 0.46, 3.0], "look": [0, 29, 0]})],
		[3.8 * s, _o(low, {"rh": [-0.22, 0.34, 0.32, 3.0], "look": [0, 20, 0], "cr": [2, 12, 0]})], [4.55 * s, half], [4.8 * s, step], [5.05 * s, stood], [5.3 * s, first]])
	var sill := {"cr": [8, 7, 0], "hr": [3, 4, 0], "look": [0, 14, 0], "rh": [-0.10, 1.10, 0.44, 3.0], "ra": [0.3, -0.25, 0.9, 0.7, -0.4, 0.3, 1], "op": [0.25, 0.75], "re": [-0.8, -0.7, -0.1],
		"lh": [0.15, 1.08, 0.46, 3.0], "la": [-0.55, 0.55, 0.6, -0.8, 0.1, -0.5, 1], "le": [0.8, -0.7, -0.1]}
	c["Light_Sill"] = SliceShared._way(rest, 4.4 * s, [[0.8 * s, sill], [1.4 * s, _o(sill, {"rh": [-0.05, 1.05, 0.46, 3.0], "look": [0, 17, 0]})], [2.5 * s, _o(sill, {"rh": [-0.05, 1.05, 0.46, 3.0], "look": [0, 16, 0]})],
		[3.1 * s, _o(sill, {"rh": [-0.18, 1.12, 0.36, 3.0], "look": [0, 8, 0], "cr": [2, 4, 0]})]])
	# ---- to the music
	c["Clap"] = _clap(rest)
	c["Dance"] = _dance_neat(rest) if neat > 0.5 else _dance(rest, 1.0 + 0.5 * (float(h.soft) - 1.0))
	var fl := _o(rest, {"cr": [-6, 2, 0], "hr": [4, 0, 0], "look": [-10, 9, 7], "free": [0.0], "rh": [-0.25, 0.075, 0.185], "rw": [1.0, 0.10, 0.03, 0.0], "ra": SliceForge.REST.ra, "re": [-1.0, -0.5, -0.1], "on": [0.0, 0.3],
		"lh": [-0.085, 0.075, 0.245], "la": [-0.75, 0.55, 0.05, 0.0, 0.1, -1.0, 1], "le": [0.9, -0.6, 0.2], "op": [0.0, 0.35]})
	c["Flute"] = {"loop": BEAT * 8, "prop": "flute", "at": [[0.0, fl], [BEAT * 2, _o(fl, {"cr": [-2, 4, 1], "hip": [rest.hip[0] + 0.02, rest.hip[1] - 0.01, rest.hip[2]], "look": [-8, 13, 8], "op": [0.0, 0.5]})],
		[BEAT * 4, _o(fl, {"cr": [-9, 0, -1], "look": [-12, 5, 5], "op": [0.0, 0.3]})], [BEAT * 6, _o(fl, {"cr": [-4, 5, 0], "hip": [rest.hip[0] - 0.02, rest.hip[1] - 0.01, rest.hip[2]], "look": [-9, 14, 7], "op": [0.0, 0.5]})]]}
	c["Drum"] = _drum(SliceShared._whole(rest, SliceShared.of(stand, _o(how, {"neat": 0.0, "staff": false})).Sit.at[0][1], true))
	if not SliceShared.of(stand, _o(how, {"staff": false})).has("Bench"): # he leans on his staff even then (Jambavan): no bench for him
		return {}
	# ---- at the table
	var bench: Dictionary = SliceShared.of(stand, _o(how, {"staff": false})).Bench.at[0][1]
	var bowl := {"lh": [0.06, -0.24, 0.32], "la": [-0.6, 0.0, 0.75, 0.1, 1.0, 0.0, 1], "op": [0.35, 0.8], "le": [0.9, -0.3, -0.3]}
	c["Bench_Taste"] = SliceShared._way(bench, 4.6 * s, [
		[0.7 * s, _o(bowl, {"rh": [-0.02, -0.16, 0.34], "ra": [0.45, -0.6, 0.6, 0.6, -0.4, -0.5, 1], "look": [0, 22, 0], "cr": [0, 11, 0]})],
		[1.5 * s, _o(bowl, {"rh": [-0.03, 0.02, -7.0], "ra": [0.5, 0.7, 0.0, 0.1, 0.2, -1.0, 1], "look": [0, 5, 0], "cr": [0, 9, 0], "re": [-0.9, -0.7, 0.1]})],
		[1.9 * s, _o(bowl, {"rh": [-0.03, 0.02, -7.0], "ra": [0.5, 0.7, 0.0, 0.1, 0.2, -1.0, 1], "look": [0, 3, 0], "cr": [0, 8, 0], "re": [-0.9, -0.7, 0.1]})],
		[2.6 * s, _o(bowl, {"rh": [-0.16, -0.20, 0.34], "look": [4, -6, 4], "cr": [0, 3, 0]})], [3.2 * s, _o(bowl, {"rh": [-0.17, -0.26, 0.33], "look": [2, 9, 2], "cr": [0, 5, 0]})], [3.6 * s, _o(bowl, {"rh": [-0.17, -0.28, 0.33], "look": [2, 1, 2]})]])
	var both := {"rh": [-0.11, -0.22, 0.38], "lh": [0.11, -0.22, 0.38], "ra": [0.35, 0.05, 0.9, 0.5, 0.85, 0.0, 1], "la": [-0.35, 0.05, 0.9, -0.5, 0.85, 0.0, 1], "op": [0.6, 0.6], "re": [-0.8, -0.8, -0.2], "le": [0.8, -0.8, -0.2]}
	c["Bench_Pass"] = SliceShared._way(bench, 3.8 * s, [[0.7 * s, _o(both, {"look": [0, 16, 0], "cr": [0, 9, 0]})], [1.6 * s, _o(both, {"hr": [8, 4, 0], "cr": [30, 9, 0], "look": [38, 4, 0], "rh": [-0.10, -0.20, 0.44], "lh": [0.12, -0.20, 0.44]})],
		[2.3 * s, _o(both, {"hr": [8, 4, 0], "cr": [31, 9, 0], "look": [40, 0, 0], "rh": [-0.10, -0.20, 0.45], "lh": [0.12, -0.20, 0.45]})], [2.8 * s, {"hr": [4, 3, 0], "cr": [14, 7, 0], "look": [30, 1, 0], "rh": [-0.17, -0.34, 0.34], "lh": [0.18, -0.34, 0.34]}]])
	var shell := _o(bench, {"cr": [0, 14, 0], "hr": [0, 6, 0], "look": [0, 26, 0], "rh": [-0.045, -0.33, 0.33], "lh": [0.045, -0.34, 0.33], "ra": [0.6, -0.3, 0.7, 0.4, -0.3, -0.7, 1], "la": [-0.6, -0.2, 0.7, -0.2, 0.7, -0.6, 1], "op": [0.25, 0.35], "re": [-0.9, -0.3, -0.4], "le": [0.9, -0.3, -0.4]})
	c["Bench_Shell"] = {"loop": 4.4, "at": [[0.0, shell], [0.5, _o(shell, {"rh": [-0.03, -0.31, 0.35], "op": [0.1, 0.3]})], [1.0, _o(shell, {"rh": [-0.10, -0.35, 0.34], "op": [0.45, 0.35]})], [1.5, shell],
		[2.0, _o(shell, {"rh": [-0.03, -0.31, 0.35], "op": [0.1, 0.3]})], [2.5, _o(shell, {"rh": [-0.11, -0.35, 0.34], "op": [0.45, 0.35], "look": [0, 22, 0]})], [3.4, _o(shell, {"look": [4, 6, 0], "cr": [0, 11, 0]})]]}
	var rail := _o(rest, {"cr": [0, 9, 0], "hr": [0, 5, 0], "look": [0, 5, 0], "rh": [-0.24, 0.98, 0.33, 3.0], "lh": [0.24, 0.98, 0.33, 3.0], "ra": [0.15, -0.1, 1.0, 0.0, -1.0, -0.1, 1], "la": [-0.15, -0.1, 1.0, 0.0, -1.0, -0.1, 1], "op": [0.5, 0.5], "re": [-0.9, -0.3, -0.4], "le": [0.9, -0.3, -0.4]})
	c["Rail"] = {"loop": 8.0, "at": [[0.0, rail], [2.8, _o(rail, {"look": [12, 10, 0], "cr": [4, 11, 0]})], [5.4, _o(rail, {"look": [-8, 3, 0], "cr": [-2, 9, 0]})]]}
	# ---- a child among grown-ups
	var up := _o(rest, {"look": [0, -34, 3], "cr": [0, -10, 0], "hr": [0, -2, 0]})
	c["Look_Up"] = {"loop": 6.0, "at": [[0.0, up], [1.6, _o(up, {"look": [5, -36, 8], "hip": [0.02, -0.03, 0.0]})], [3.4, _o(up, {"look": [-3, -31, -3], "hip": [-0.02, -0.02, 0.0]})]]}
	var tug := {"look": [0, -30, 0], "cr": [10, -4, 0], "rh": [-0.06, 1.16, 0.48, 3.0], "ra": [0.1, 0.1, 1.0, 0.7, -0.5, 0.0, 1], "op": [0.05, rest.op[1]], "re": [-0.8, -0.8, -0.1]}
	var pull := _o(tug, {"rh": [-0.09, 1.08, 0.38, 3.0], "hip": [0.0, -0.08, -0.05], "cr": [2, -6, 0], "look": [0, -34, 4]})
	c["Tug"] = SliceShared._way(rest, 3.2, [[0.5, tug], [0.8, pull], [1.1, tug], [1.4, pull], [1.8, tug], [2.5, _o(tug, {"look": [0, -33, 7]})]])
	var seat: Dictionary = SliceShared.of(stand, _o(how, {"neat": 0.0, "staff": false})).Sit.at[0][1]
	var listen := _o(seat, {"hr": [0, 12, 0], "cr": [0, 26, 0], "look": [0, -32, 0], "rh": [-0.07, 0.02, -8.0], "lh": [0.07, 0.02, -8.0], "ra": [0.15, 0.95, 0.1, 0.8, 0.0, -0.6, 1], "la": [-0.15, 0.95, 0.1, -0.8, 0.0, -0.6, 1], "op": [0.35, 0.35], "re": [-0.5, -1.0, 0.2], "le": [0.5, -1.0, 0.2]})
	c["Listen"] = {"loop": 7.0, "at": [[0.0, listen], [2.6, _o(listen, {"look": [4, -34, 5]})], [4.8, _o(listen, {"look": [-3, -29, -4], "cr": [0, 24, 0]})]]}
	c["Borne"] = {"loop": 5.0, "at": [[0.0, _borne(rest)], [2.4, _o(_borne(rest), {"look": [-28, -43, -4], "lh": [0.05, -0.29, 0.26]})]]}
	var out := {}
	for n in WHO[who]:
		out[n] = c[n]
	return out


## With a child of 1.25 m before him.
static func small(who: String, stand: Dictionary, how := {}) -> Dictionary:
	if who in ["child", "laghu", "laghu_lame"] or how.get("staff", false) or stand.has("rw") or float(stand.get("free", [1.0])[0]) < 0.5:
		return {}
	var s: float = how.get("slow", 1.0)
	var rest := SliceShared._whole(stand)
	var c := {}
	var hand := {"cr": [8, 11, 0], "hr": [3, 7, 0], "look": [0, 27, 0], "rh": [-0.14, 1.02, 0.45, 3.0], "ra": [0.15, -0.30, 0.95, 0.1, -0.95, -0.3, 1], "op": [0.7, rest.op[1]], "re": [-0.9, -0.3, -0.2]}
	c["Shoulder_Low"] = SliceShared._way(rest, 5.0 * s, [[0.85 * s, hand], [3.7 * s, _o(hand, {"look": [2, 29, 0]})]])
	var give := {"hip": [rest.hip[0], rest.hip[1] - 0.03, rest.hip[2] - 0.03], "cr": [0, 12, 0], "hr": [0, 10, 0], "look": [0, 25, 0], "rh": [-0.105, 0.96, 0.50, 3.0], "lh": [0.105, 0.96, 0.50, 3.0], "ra": [0.12, -0.10, 1.0, 0.25, 1.0, 0.0, 1], "la": [-0.12, -0.10, 1.0, -0.25, 1.0, 0.0, 1], "op": [0.65, 0.65], "re": [-0.9, -0.5, -0.3], "le": [0.9, -0.5, -0.3]}
	SliceShared._ways(c, "Give_Low", ["Out", "", "Back"], rest, _o(rest, give), 1.1 * s, 1.0 * s, 6.0, [])
	return c


## On his back in somebody's arms: the knees over one of them, the shoulders on the other, the head against a chest.
static func _borne(rest: Dictionary) -> Dictionary:
	return _o(rest, {"hip": [0.0, 0.0, 0.0], "hr": [0, -64, 0], "cr": [0, 16, -6], "look": [-24, -40, -4], "free": [1.0], "op": [0.55, 0.55],
		"lf": [0.07, 0.60, 4, 0.56, 50], "rf": [-0.06, 0.54, -4, 0.50, 54], "lk": [0.10, 0.9, 0.8], "rk": [-0.05, 0.9, 0.8],
		"rh": [-0.13, -0.33, 0.24], "ra": [0.8, -0.3, 0.3, 0.0, -0.2, -1.0, 1], "re": [-1.0, -0.6, -0.2], "lh": [0.05, -0.30, 0.25], "la": [-0.85, -0.2, 0.3, 0.0, -0.2, -1.0, 1], "le": [0.9, -0.6, -0.2]})


static func _clap(rest: Dictionary) -> Dictionary:
	var at := []
	for i in 4:
		var side := 1.0 if i % 2 else -1.0
		var body := {"hip": [rest.hip[0] + side * 0.022, rest.hip[1] - 0.012, rest.hip[2]], "cr": [side * 3.0, 3, side * -1.5], "look": [side * 4.0, 1, side * 2.0], "ra": [0.30, 0.65, 0.7, 0.95, 0.0, 0.2, 1], "la": [-0.45, 0.55, 0.7, -0.95, 0.0, 0.2, 1], "op": [0.9, 0.9], "re": [-1, -0.55, 0], "le": [1, -0.55, 0]}
		at.append([i * BEAT, _o(rest, _o(body, {"rh": [-0.028, -0.12, 0.36], "lh": [0.028, -0.13, 0.36]}))])
		at.append([i * BEAT + 0.30, _o(rest, _o(body, {"rh": [-0.19, -0.11, 0.34], "lh": [0.17, -0.17, 0.34], "hip": [rest.hip[0], rest.hip[1] + 0.004, rest.hip[2]]}))])
	return {"loop": BEAT * 4, "beat": true, "at": at}


## A man's: from foot to foot, the free one lifted, one arm up and one low, changing on every second beat.
static func _dance(rest: Dictionary, big: float) -> Dictionary:
	var at := []
	for i in 4:
		var m := 1.0 if i % 2 else -1.0 # -1: he stands on the right foot
		var on := "rf" if m < 0.0 else "lf"
		var off := "lf" if m < 0.0 else "rf"
		var high := i < 2 # which arm is up
		var arms := {"rh": [-0.36, 0.34, 0.16] if high else [-0.42, -0.20, 0.24], "lh": [0.42, -0.20, 0.24] if high else [0.36, 0.34, 0.16],
			"ra": [0.35, 0.9, 0.1, 0.1, -0.1, 1.0, 1] if high else [-0.4, 0.1, 0.9, 0.1, 1.0, 0.0, 1], "la": [0.4, 0.1, 0.9, -0.1, 1.0, 0.0, 1] if high else [-0.35, 0.9, 0.1, -0.1, -0.1, 1.0, 1],
			"op": [0.85, 0.85], "re": [-1.0, -0.2 if high else -0.5, -0.1], "le": [1.0, -0.5 if high else -0.2, -0.1]}
		var there := _o(arms, {"hip": [m * 0.085, -0.075, 0.0], "hr": [m * -8.0 * big, 0, 0], "cr": [m * 10.0 * big, -1, m * 4.0], "look": [m * 6.0, -3, m * -5.0], "rk": [-0.3, 0, 1], "lk": [0.3, 0, 1]})
		there[on] = [m * 0.13, 0.0, m * 14.0, 0, 0]
		there[off] = [m * -0.13, 0.10, m * -16.0, 0.13 * big, 18]
		var land := _o(there, {"hip": [m * 0.02, -0.115, 0.0], "cr": [0, 3, 0], "look": [0, -1, 0]})
		land[off] = [m * -0.14, 0.02, m * -14.0, 0, 0]
		at.append([i * BEAT, _o(rest, _o(land, {"hip": [m * -0.02, -0.115, 0.0], on: [m * 0.13, 0.0, m * 14.0, 0, 0]}))])
		at.append([i * BEAT + 0.32, _o(rest, there)])
	return {"loop": BEAT * 4, "beat": true, "at": at}


## A woman's: small steps on the spot, the hips after them, the hands turning at the height of her shoulders.
static func _dance_neat(rest: Dictionary) -> Dictionary:
	var at := []
	for i in 8:
		var m := 1.0 if i % 2 else -1.0
		var open := (i / 2) % 2 == 0
		var one := {"hip": [m * 0.055, -0.022, 0.015], "hr": [m * -5.0, 3, m * 3.0], "cr": [m * 6.0, 3, m * -4.0], "look": [(9.0 if i < 4 else -9.0), 2, m * -5.0], "rk": [-0.06, 0, 1], "lk": [0.06, 0, 1],
			"rh": [-0.42, 0.02, 0.24] if i < 4 else [-0.13, -0.16, 0.36], "lh": [0.13, -0.16, 0.36] if i < 4 else [0.42, 0.02, 0.24],
			"ra": [-0.35, 0.85 if open else -0.3, 0.5, -0.6, 0.3 if open else 0.8, 0.8, 1] if i < 4 else [0.7, 0.4 if open else 0.0, 0.6, 0.0, 0.8, -0.6, 1],
			"la": [-0.7, 0.4 if open else 0.0, 0.6, 0.0, 0.8, -0.6, 1] if i < 4 else [0.35, 0.85 if open else -0.3, 0.5, 0.6, 0.3 if open else 0.8, 0.8, 1],
			"op": [0.95, 0.95], "re": [-1.0, -0.5, -0.1], "le": [1.0, -0.5, -0.1]}
		one["rf" if m < 0.0 else "lf"] = [m * 0.085, 0.0, m * 8.0, 0, 0]
		one["lf" if m < 0.0 else "rf"] = [m * -0.095, 0.05, m * -14.0, 0.0, 20]
		at.append([i * BEAT, _o(rest, one)])
	return {"loop": BEAT * 8, "beat": true, "at": at}


## Sitting on the ground: the right hand gives the deep note, the left one answers twice.
static func _drum(seat: Dictionary) -> Dictionary:
	var base := _o(seat, {"cr": [0, 10, 0], "look": [0, 6, 0], "rh": [-0.40, -0.40, 0.30], "lh": [0.40, -0.40, 0.30], "ra": [0.35, -0.2, 0.9, 1.0, 0.0, -0.3, 1], "la": [-0.35, -0.2, 0.9, -1.0, 0.0, -0.3, 1], "op": [0.85, 0.85], "re": [-1, -0.3, -0.5], "le": [1, -0.3, -0.5]})
	var up_r := [-0.50, -0.32, 0.30]
	var up_l := [0.49, -0.34, 0.30]
	var on_r := [-0.335, -0.42, 0.31]
	var on_l := [0.335, -0.42, 0.31]
	var at := []
	for b in [[0.0, on_r, up_l, 8], [0.30, up_r, on_l, 4], [0.45, up_r, up_l, 4], [0.60, up_r, on_l, 6], [0.90, up_r, up_l, 2], [1.20, on_r, up_l, 8], [1.50, on_r, up_l, 7], [1.65, up_r, up_l, 4], [1.80, up_r, on_l, 5], [2.15, up_r, up_l, 1]]:
		at.append([b[0], _o(base, {"rh": b[1], "lh": b[2], "look": [3.0 if b[0] < 1.2 else -3.0, b[3], 2.0 if b[0] < 1.2 else -2.0]})])
	return {"loop": BEAT * 4, "beat": true, "prop": "drum", "at": at}
