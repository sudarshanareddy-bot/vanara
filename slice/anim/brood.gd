class_name SliceBrood
extends RefCounted
## The rakshasas' movements, built from a few measures of each kind: how he stands, how he waits
## for a blow, how heavy he is. One file per kind in slice/anim/people/r_<body>.gd; this file has
## what they share: steps in any direction, blows whose hips lead and whose weapon comes last,
## the way a blow is felt, and the bosses' common moves begun and ended in each one's own stance.
## Channels: slice/anim/forge.gd. Made into clips by tools/forge_manners.gd, seen with
## slice/tests/brood_film.tscn, played by slice/demon.gd (play_clip) and slice/boss/.
##   Idle  on guard, nobody near        Idle_1..3  what he does now and then there
##   Own_Ready  Angada is near          Notice  the moment he sees him
##   Side_L, Side_R, Back_Off  round him and away from him, eyes on him    Walk, Jog_Fwd, Sprint

const LEGS := ["hip", "hr", "lf", "rf", "lk", "rk"]
const TRUNK := ["cr", "look"]


static func over(a: Dictionary, b: Dictionary) -> Dictionary:
	return a.merged(b, true)


## Every channel, so that no clip forgets where a hand was.
static func whole(d: Dictionary) -> Dictionary:
	var out := {}
	for c in SliceForge.REST:
		var v: Array = SliceForge.REST[c].duplicate()
		if d.has(c):
			for i in d[c].size():
				v[i] = d[c][i]
		out[c] = v
	return out


## From a to b, k of the way (more than 1: beyond it).
static func mix(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var out := {}
	for c in a:
		var v: Array = a[c].duplicate()
		for i in mini(v.size(), b.get(c, v).size()):
			v[i] = lerpf(v[i], b.get(c, v)[i], k)
		out[c] = v
	return out


static func add(p: Dictionary, d: Dictionary, k := 1.0) -> Dictionary:
	var out := p.duplicate(true)
	for c in d:
		for i in d[c].size():
			out[c][i] += d[c][i] * k
	return out


static func still(p: Dictionary, loop: float, moves := []) -> Dictionary:
	var w := whole(p)
	return {"loop": loop, "at": [[0.0, w]] + moves.map(func(m): return [m[0], over(w, m[1])])}


## Something he does, from his stance and back to it.
static func little(p: Dictionary, secs: float, steps: Array, last := {}) -> Dictionary:
	var w := whole(p)
	return {"at": [[0.0, w]] + steps.map(func(m): return [m[0], over(w, m[1])]) + [[secs, whole(last) if not last.is_empty() else w]]}


# ------------------------------------------------------------------ steps
## Walk or run with his arms where `p` has them, swinging with the step.
## sway: [right hand, left hand, weapon's point] how far, in metres; otherwise as SliceGait.
static func go(p: Dictionary, how: Dictionary) -> Dictionary:
	var w := whole(p)
	var sway: Array = how.get("sway", [0.08, 0.12, 0.10])
	var late: float = how.get("late", 0.07)
	var limp: float = how.get("limp", 0.0)
	var with := {}
	for c in ["rw", "on", "re", "le", "op", "free", "ra", "la"]:
		with[c] = w[c]
	with.rh = func(u: float) -> Array:
		var s := cos(TAU * (u - late))
		return [w.rh[0], w.rh[1] + absf(s) * sway[0] * 0.25, w.rh[2] + s * sway[0], w.rh[3]]
	with.lh = func(u: float) -> Array:
		var s := cos(TAU * (u - late))
		return [w.lh[0] + maxf(-s, 0.0) * -sway[1] * 0.3, w.lh[1] + absf(s) * sway[1] * 0.25, w.lh[2] - s * sway[1]]
	with.rw = func(u: float) -> Array:
		var s := cos(TAU * (u - late - 0.06))
		return [w.rw[0], w.rw[1] + sin(2.0 * TAU * (u - late)) * sway[2] * 0.4, w.rw[2] + s * sway[2], w.rw[3]]
	var g := SliceGait.make({"with": with}.merged(how, true))
	for m in g.at:
		var u: float = m[0] / g.loop
		m[1].cr[0] += how.get("side", 0.0) # he carries one shoulder forward
		m[1].look[0] += how.get("gaze", 0.0)
		if limp > 0.0: # down over the right leg, and dragged up again
			var k := maxf(0.0, cos(TAU * (u - 0.5 - float(how.get("carry", 0.62)) * 0.5)))
			m[1].hip[1] -= limp * k
			m[1].hr[2] -= limp * k * 130.0
			m[1].cr[2] += limp * k * 190.0
			m[1].look[0] += limp * k * 90.0
	return g


## Steps to a side or backwards without crossing his feet, his eyes and his weapon on his man.
## way: [x, z] as he faces (+x his left).
static func shuffle(p: Dictionary, way: Array, how := {}) -> Dictionary:
	var w := whole(p)
	var pace: float = how.get("pace", 1.5)
	var loop: float = how.get("round", 0.72)
	var carry: float = how.get("carry", 0.58)
	var lift: float = how.get("lift", 0.07)
	var bob: float = how.get("bob", 0.022)
	var dir := Vector2(way[0], way[1]).normalized()
	var at := []
	var n := 20
	var stride := pace * loop * carry
	# the foot on the side he goes to begins
	var first := 0.0 if dir.x > 0.3 or absf(dir.x) <= 0.3 and w.lf[1] * dir.y > w.rf[1] * dir.y else 0.5
	for i in n:
		var u := float(i) / n
		var m := w.duplicate(true)
		for s in ["lf", "rf"]:
			var k := fposmod(u - (first if s == "lf" else 0.5 - first), 1.0)
			var off := 0.0
			var up := 0.0
			if k < 1.0 - carry: # through the air
				var q := k / (1.0 - carry)
				off = lerpf(-0.5, 0.5, q * q * (3.0 - 2.0 * q)) * stride
				up = sin(PI * q) * lift
			else:
				off = lerpf(0.5, -0.5, (k - 1.0 + carry) / carry) * stride
			m[s][0] += dir.x * off * 0.92
			m[s][1] += dir.y * off
			m[s][3] += up
			m[s][4] += up * 160.0
		var beat := cos(2.0 * TAU * (u - 0.2))
		m.hip[1] += beat * bob
		m.hip[0] += dir.x * 0.02 * sin(2.0 * TAU * u)
		m.hr[2] -= dir.x * 3.0
		m.hr[1] -= dir.y * -3.0
		m.cr[2] += dir.x * 2.0 + sin(TAU * u) * 1.5
		m.rh[1] += cos(2.0 * TAU * (u - 0.3)) * bob * 0.6
		m.lh[1] += cos(2.0 * TAU * (u - 0.34)) * bob * 0.8
		at.append([u * loop, m])
	return {"loop": loop, "at": at, "pace": pace}


# ------------------------------------------------------------------ blows
## A blow from his stance and back: coil (drawn back, held while the warning shows), mid (the way
## of the weapon), hit, on (where it carries him). The legs go first, the chest after, the arm last.
## how: from = the pose it begins in (the end of the blow before it)   at = when he is drawn back (share of the time to the hit)   lead = seconds the hips are ahead
##      stay = seconds he stands in the end of the blow   end = seconds of the way back   last = the stance it ends in
static func blow(p: Dictionary, hit: float, coil: Dictionary, mid: Dictionary, land: Dictionary, on: Dictionary, how := {}) -> Dictionary:
	var a := whole(p)
	var b := over(a, coil)
	var m := over(b, mid)
	var c := over(m, land)
	var d := over(c, on)
	var lead: float = how.get("lead", 0.05)
	var stay: float = how.get("stay", 0.30)
	var swing: float = how.get("swing", 0.16) # from the drawn weapon to the hit
	var follow: float = how.get("follow", 0.13)
	var last := whole(how.last) if how.has("last") else a
	var end: float = hit + follow + stay + float(how.get("end", 0.55))
	# he gathers before he draws back, and sinks a little deeper while he waits
	var first := whole(how.from) if how.has("from") else a
	var keys := [[0.0, first], [hit * float(how.get("at", 0.5)), mix(first, b, 0.93)], [hit - swing, b], [hit - swing * 0.42, m], [hit, c],
		[hit + follow, d], [hit + follow + stay * 0.5, mix(c, d, 1.05)], [hit + follow + stay, mix(d, last, 0.12)], [end, last]]
	if how.has("before"): # something on the way to the coil: [share of the hit time, changes]
		keys.insert(1, [hit * float(how.before[0]), over(a, how.before[1])])
	var out := []
	for i in keys.size():
		var t: float = keys[i][0]
		var pose: Dictionary = keys[i][1]
		var moving := i > 0 and t < hit + follow + stay and t > hit * 0.2
		var early := lead if moving else 0.0
		out.append([t - early, _only(pose, LEGS)])
		out.append([t - early * 0.5, _only(pose, TRUNK)])
		out.append([t, _only(pose, LEGS + TRUNK, true)])
	out.sort_custom(func(x, y): return x[0] < y[0])
	return {"hit": hit, "at": out}


static func _only(d: Dictionary, which: Array, without := false) -> Dictionary:
	var out := {}
	for c in d:
		if (c in which) != without:
			out[c] = d[c]
	return out


## One of the common blows (slice/anim/blows.gd), begun and ended in his own stance.
## change: func(channel, value, second) -> value, for what is his alone. The seconds stay as they are.
static func own(name: String, p: Dictionary, change := Callable()) -> Dictionary:
	var c: Dictionary = SliceBlows.CLIPS[name]
	var a := whole(p)
	var out := []
	var n: int = c.at.size()
	for i in n:
		var t: float = c.at[i][0]
		if i == 0 and not name in ["Boss_Stuck"] or i == n - 1 and not name in ["Boss_Slam"]:
			out.append([t, a])
			continue
		var m := {}
		for ch in c.at[i][1]:
			var v: Array = c.at[i][1][ch].duplicate()
			while v.size() < SliceForge.REST[ch].size():
				v.append(float(SliceForge.REST[ch][v.size()]))
			m[ch] = change.call(ch, v, t) if change.is_valid() else v
		out.append([t, m])
	# channels of his stance that the common blow says nothing of go back to plain while it lasts
	var plain := {}
	for ch in a:
		if not c.at.any(func(m): return m[1].has(ch)):
			plain[ch] = SliceForge.REST[ch]
	if not plain.is_empty() and n > 2:
		out[1][1].merge(plain)
		out[n - 2][1].merge(plain)
	var r := {"at": out}
	if c.has("hit"):
		r.hit = c.hit
	return r


## For own() and boss(): a broad one, whose free arm must not stand up behind him like a wing when the chest goes round.
static func broad(ch: String, v: Array, _t: float) -> Array:
	return [0.50, minf(v[1], -0.46), 0.12] + v.slice(3) if ch == "lh" and v[0] > 0.3 and v[2] < 0.1 else v


## The lunge with an axe: no fist can point a shaft along its own arm, so the arm goes in low and the head of the axe leads.
static func axe_lunge(p: Dictionary) -> Dictionary:
	return own("Boss_Lunge", p, func(ch: String, v: Array, t: float) -> Array:
		if ch == "rw" and t > 0.0:
			return [0.02, 0.42, 0.90, 1.0]
		if ch == "rh" and t > 0.0:
			return [minf(v[0], -0.14), v[1] - 0.26, v[2] * 0.86, 1.0]
		return broad(ch, v, t))


# ------------------------------------------------------------------ what a blow does to him
## heavy: 0 a light one, thrown about; 1 one who hardly moves.
static func struck(p: Dictionary, heavy: float, head := false) -> Dictionary:
	var a := whole(p)
	var k := lerpf(1.0, 0.42, heavy)
	var slow := lerpf(1.0, 1.35, heavy)
	var first := add(a, {"hip": [0.02, -0.05, -0.10], "hr": [6, -7, 0], "cr": [16, 6, -3], "look": [22, 6], "rh": [-0.05, 0.10, -0.05], "lh": [0.10, 0.12, -0.10], "rw": [-0.3, 0.1, -0.1]}, k)
	var then := add(a, {"hip": [0.02, -0.10, -0.15], "hr": [10, 6, 3], "cr": [20, 17, 6], "look": [12, 22], "rh": [0.05, 0.02, 0.05], "lh": [-0.12, 0.05, 0.02]}, k)
	if head:
		first = add(a, {"hip": [-0.03, -0.03, -0.08], "hr": [-6, -5, 3], "cr": [-20, -10, 12], "look": [-42, -14], "rh": [0.0, 0.14, -0.08], "lh": [0.12, 0.18, 0.0], "rw": [0.3, 0.1, 0]}, k)
		then = add(a, {"hip": [-0.06, -0.10, -0.11], "hr": [-10, 8, -3], "cr": [-18, 14, -5], "look": [-24, 20], "rh": [0.02, 0.0, 0.05], "lh": [-0.06, 0.16, -0.02]}, k)
	if heavy < 0.8: # a step back catches him
		var f := "rf" if a.rf[1] <= a.lf[1] else "lf"
		first[f] = [a[f][0], a[f][1] - 0.10 * k, a[f][2], 0.06, 14.0]
		then[f] = [a[f][0] * 1.1, a[f][1] - 0.20 * k, a[f][2], 0.0, 0.0]
	return {"at": [[0.0, a], [0.07 * slow, first], [0.24 * slow, then], [0.46 * slow, mix(then, a, 0.55)], [0.80 * slow, a]]}


## On his feet and out of his senses: his weight goes round over his feet and the head after it.
static func dazed(p: Dictionary, loop := 2.4, deep := 1.0) -> Dictionary:
	var a := add(whole(p), {"hip": [0, -0.05, -0.02], "hr": [0, 5, 0], "cr": [0, 11, 0], "look": [0, 24], "rh": [0.04, -0.20, -0.02], "lh": [0, -0.22, -0.14]}, deep)
	if a.rw[1] > 0.9: # a staff goes on holding him up
		a.rh = whole(p).rh.duplicate()
	else:
		a.rw = [-0.25, -0.55, 0.75, 0.0]
	a.op = [0.0, 0.8]
	var at := []
	for i in 8:
		var u := i / 8.0 * TAU
		at.append([i / 8.0 * loop, add(a, {"hip": [sin(u) * 0.055, cos(2.0 * u) * 0.012, cos(u) * 0.035], "hr": [0, cos(u) * 4.0, sin(u) * 5.0], "cr": [sin(u - 0.5) * 6.0, cos(u - 0.6) * 6.0, sin(u - 0.6) * 7.0],
			"look": [sin(u - 1.1) * 20.0, cos(u - 1.1) * 9.0], "rh": [sin(u - 0.9) * 0.04, 0, cos(u - 0.9) * 0.05], "lh": [sin(u - 0.9) * 0.05, 0, cos(u - 0.9) * 0.06]}, deep)])
	return {"loop": loop, "at": at}


## The moment his strength leaves him; after a third of a second his own weight takes him (slice/fall.gd).
static func dies(p: Dictionary, turn := 1.0) -> Dictionary:
	var a := whole(p)
	return {"at": [[0.0, a],
		[0.10, add(a, {"hip": [0.02 * turn, -0.04, -0.12], "hr": [10 * turn, -10, 0], "cr": [22 * turn, -14, -8 * turn], "look": [26 * turn, -16], "rh": [-0.10, 0.18, -0.06], "lh": [0.14, 0.22, -0.10], "op": [0.2, 0.8]})],
		[0.34, add(a, {"hip": [0.06 * turn, -0.22, -0.16], "hr": [18 * turn, 4, 6 * turn], "cr": [28 * turn, 12, 10 * turn], "look": [14 * turn, 30], "rh": [-0.02, -0.10, 0.02], "lh": [-0.10, -0.02, 0.0], "op": [0.6, 1.0]})],
		[0.75, add(a, {"hip": [0.10 * turn, -0.52, -0.12], "hr": [22 * turn, 16, 10 * turn], "cr": [26 * turn, 30, 14 * turn], "look": [6 * turn, 44], "rh": [0.02, -0.22, 0.04], "lh": [-0.06, -0.24, 0.04], "op": [1.0, 1.0]})],
		[1.60, add(a, {"hip": [0.12 * turn, -0.62, -0.10], "hr": [22 * turn, 20, 12 * turn], "cr": [26 * turn, 36, 16 * turn], "look": [4 * turn, 50], "rh": [0.04, -0.26, 0.04], "lh": [-0.04, -0.28, 0.04], "op": [1.0, 1.0]})]]}


## What every one of them has, from his two stances, his steps and his weight.
## h: {"stand", "ready", "wait": seconds of a round of standing, "guard": of waiting for a blow, "heavy": 0..1,
##     "walk": {}, "run": {}, "sprint": {}, "side": {}, "back": {}, "walk_as", "run_as": how he carries his arms there}
static func common(h: Dictionary) -> Dictionary:
	var c := {}
	var heavy: float = h.get("heavy", 0.3)
	var ready: Dictionary = h.ready
	c["Idle"] = still(h.stand, h.get("wait", 5.0), h.get("wait_moves", []))
	c["Own_Ready"] = still(ready, h.get("guard", 1.8), h.get("guard_moves", [[h.get("guard", 1.8) * 0.5, add(whole(ready), {"hip": [0.02, -0.022, 0.01], "cr": [2, 1.5, 0], "rh": [0, -0.012, 0.01], "lh": [0, -0.02, 0.01]})]]))
	c["Walk"] = go(h.get("walk_as", h.stand), h.get("walk", {}))
	c["Jog_Fwd"] = go(h.get("run_as", ready), {"pace": 4.0, "round": 0.72, "carry": 0.40, "front": 0.42, "low": 0.09, "bob": 0.03, "lift": 0.20, "kick": 55.0, "lean": 14.0, "bend": 6.0, "nod": -2.0, "chest": 9.0, "twist": 9.0}.merged(h.get("run", {}), true))
	c["Sprint"] = go(h.get("run_as", ready), {"pace": 6.0, "round": 0.62, "carry": 0.34, "front": 0.40, "low": 0.12, "bob": 0.035, "lift": 0.26, "kick": 65.0, "lean": 22.0, "bend": 10.0, "nod": -4.0, "chest": 10.0, "twist": 10.0}.merged(h.get("sprint", h.get("run", {}).duplicate().merged({"pace": 6.0}, true)), true))
	c["Side_L"] = shuffle(ready, [1, 0], h.get("side", {}))
	c["Side_R"] = shuffle(ready, [-1, 0], h.get("side", {}))
	c["Back_Off"] = shuffle(ready, [0, -1], h.get("back", h.get("side", {})))
	c["Hit_Chest"] = struck(ready, heavy)
	c["Hit_Head"] = struck(ready, heavy, true)
	c["Dizzy"] = dazed(ready, lerpf(2.0, 3.2, heavy), h.get("daze", 1.0))
	c["Own_Fall_1"] = dies(ready, 1.0)
	c["Own_Fall_2"] = dies(ready, -1.0)
	c["Boss_Reel"] = own("Boss_Reel", ready)
	# a stone out of the left hand; the weapon stays where it is
	c["OverhandThrow"] = blow(ready, 0.62,
		{"hip": [0.05, -0.14, -0.12], "hr": [34, -4, -5], "cr": [38, -10, -7], "look": [2, -8], "rh": [-0.34, -0.22, 0.40], "lh": [0.34, 0.34, -0.14], "le": [0.9, 0.1, -0.2], "la": [0, 0, 1, -1, 0, 0, 0], "op": [0.0, 0.2]},
		{"hr": [8, 6, 0], "cr": [20, 0, 0], "lh": [0.30, 0.42, 0.12]},
		{"hip": [-0.04, -0.20, 0.14], "hr": [-16, 16, 4], "cr": [-14, 16, 6], "look": [0, -4], "lh": [0.14, 0.22, 0.54], "op": [0.0, 1.0], "rh": [-0.44, -0.30, 0.04], "rf": [-0.20, 0.28, -16], "lf": [0.21, -0.20, 34, 0, 20]},
		{"hip": [-0.05, -0.22, 0.17], "hr": [-28, 22, 6], "cr": [-32, 22, 8], "lh": [-0.04, -0.26, 0.50], "lf": [0.21, -0.20, 34, 0, 34]})
	c.merge(flies(h.stand))
	return c


## Three swings that follow each other: across from the right, back again, and one from above.
## s: turn = how far he winds himself up (1 as a man does)   high = the way of the weapon, metres higher or lower
##    two = the left hand holds the shaft, so many metres from the right one (0: one hand)   step = length of the step into it
##    sink = how much deeper he goes   snap, follow, stay, lead = seconds, as in blow()   off = what the free hand does meanwhile
static func swings(p: Dictionary, s := {}) -> Dictionary:
	var k: float = s.get("turn", 1.0)
	var h: float = s.get("high", 0.0)
	var two: bool = s.has("two")
	var on := [1.0, s.get("two", 0.0)] if two else [0.0, 0.3]
	var st: float = s.get("step", 0.26)
	var sk: float = s.get("sink", 0.0)
	var ready := whole(p)
	var off: Dictionary = s.get("off", {})
	var how := {"swing": s.get("snap", 0.17), "follow": s.get("follow", 0.15), "stay": s.get("stay", 0.34), "lead": s.get("lead", 0.06), "end": s.get("end", 0.6), "at": s.get("at", 0.52)}
	var lf: Array = [ready.lf[0], ready.lf[1] + st, ready.lf[2] + 6.0, 0.0, 0.0]
	var up: Array = [lf[0], lf[1] - 0.06, lf[2], 0.06, 0.0]
	var push := func(turn: float, heel: float) -> Array: return [ready.rf[0], ready.rf[1] + 0.02, turn, 0.0, heel]
	var c := {}
	var coil := over({"hip": [-0.10, -0.24 - sk, -0.13], "hr": [-46 * k, 10, 7], "cr": [-48 * k, 6, 8], "look": [-5, 5], "rh": [-0.32 if two else -0.44, 0.02 + h, 0.06 if two else -0.10],
		"rw": [-0.42, 0.32, -0.84], "on": on, "lh": [0.08, -0.04, 0.54]}, off.get("coil", {}))
	var end := over({"hip": [0.10, -0.25 - sk, 0.19], "hr": [40, 14, -8], "cr": [44, 13, -10], "look": [4, 6], "rh": [0.20, -0.06 + h, 0.32], "rw": [0.86, 0.28, -0.32], "on": on, "lh": [0.48, -0.22, -0.12], "rf": push.call(8.0, 40.0)}, off.get("end", {}))
	c["Boss_Cleave"] = blow(ready, 1.0, coil,
		{"hr": [-12 * k, 14, 0], "cr": [-26 * k, 14, 0], "rh": [-0.30 if two else -0.46, -0.08 + h, 0.32], "rw": [-1.0, 0.05, 0.06], "lf": up},
		over({"hip": [0.05, -0.31 - sk, 0.16], "hr": [18, 18, -5], "cr": [6, 17, -7], "look": [0, 6], "rh": [-0.08 if two else -0.20, -0.14 + h, 0.53], "rw": [-0.50, -0.03, 0.86], "on": on, "lh": [0.42, -0.18, 0.06], "lf": lf, "rf": push.call(-14.0, 22.0)}, off.get("hit", {})),
		end, how)
	var left := over(over(coil, end), {"lf": lf})
	var back := over({"hip": [-0.09, -0.23 - sk, 0.20], "hr": [-34, 11, 7], "cr": [-40, 8, 9], "look": [-4, 5], "rh": [-0.40 if two else -0.58, 0.02 + h, 0.12], "rw": [-0.88, 0.34, -0.30], "on": on, "lh": [0.34, -0.12, 0.34], "lf": [ready.lf[0], ready.lf[1] - 0.12, 14, 0, 36]}, off.get("back", {}))
	c["Boss_Back"] = blow(ready, 0.9,
		over({"hip": [0.10, -0.27 - sk, 0.06], "hr": [46 * k, 12, -8], "cr": [50 * k, 10, -10], "look": [6, 5], "rh": [0.24, 0.02 + h, 0.26], "rw": [0.80, 0.36, -0.48], "on": on, "lh": [0.46, -0.24, -0.06], "lf": lf, "rf": push.call(4.0, 34.0)}, off.get("over", {})),
		{"hr": [10 * k, 14, 0], "cr": [18 * k, 14, 0], "rh": [0.06, -0.06 + h, 0.50], "rw": [0.92, 0.06, 0.40], "rf": [ready.rf[0], ready.lf[1] + st * 0.4, -18, 0.06, 0]},
		{"hip": [-0.05, -0.31 - sk, 0.22], "hr": [-14, 17, 5], "cr": [-10, 16, 7], "look": [0, 6], "rh": [-0.18 if two else -0.24, -0.10 + h, 0.56], "rw": [0.30, 0.0, 0.95], "on": on, "lh": [0.44, -0.24, 0.0], "rf": [ready.rf[0], ready.lf[1] + st * 0.8, -20, 0.0, 0.0], "lf": [ready.lf[0], ready.lf[1] - 0.08, 20, 0, 18]},
		back, over(how, {"from": left}))
	c["Boss_Hew"] = blow(ready, 1.0,
		over({"hip": [-0.03, -0.08, -0.15], "hr": [-16, -9, 3], "cr": [-14, -18, 5], "look": [0, 11], "rh": [-0.14 if two else -0.24, 0.50, -0.04], "rw": [-0.16, 0.36, -0.92], "on": on, "lh": [0.34, 0.10, 0.40], "le": [0.9, 0.2, 0.2], "re": [-0.9, 0.1, 0.1]}, off.get("up", {})),
		{"hip": [0.0, -0.10, 0.03], "hr": [-4, 8, 0], "cr": [-4, 0, 0], "rh": [-0.10 if two else -0.18, 0.54, 0.24], "rw": [-0.06, 0.98, 0.12], "lf": [lf[0], lf[1] - 0.05, lf[2], 0.10, 0]},
		{"hip": [0.02, -0.38 - sk, 0.18], "hr": [4, 30, 0], "cr": [4, 33, 0], "look": [0, 8], "rh": [-0.05 if two else -0.14, -0.10, 0.58], "rw": [0.0, -0.08, 1.0, 1.0], "on": on, "lh": [0.42, -0.20, 0.10], "lf": lf, "rf": push.call(-18.0, 28.0), "le": ready.le, "re": ready.re},
		{"hip": [0.03, -0.45 - sk, 0.20], "hr": [6, 36, 0], "cr": [6, 40, 0], "rh": [-0.04 if two else -0.10, -0.32, 0.50], "rw": [0.0, -0.42, 0.90, 1.0]}, how)
	return c


## The lookout: the torch held up and away from his eyes, the head back, from one treetop to the next.
static func looks_up(p: Dictionary) -> Dictionary:
	var up := over(p, {"lh": [0.42, 0.10, 0.34], "le": [0.9, -0.6, 0.0], "la": [0.25, 0.25, 0.95, -1.0, 0.0, 0.2, 0.9], "op": [0.0, 0.0], "cr": [0, -10, 0], "look": [0, -26]})
	return still(up, 5.6, [
		[1.2, {"look": [18, -30], "cr": [6, -11, 0], "lh": [0.46, 0.14, 0.32]}],
		[2.2, {"look": [22, -20], "cr": [8, -8, 0], "lh": [0.47, 0.13, 0.32]}],
		[3.4, {"look": [-14, -24], "cr": [-6, -10, 0], "lh": [0.36, 0.12, 0.38]}],
		[4.4, {"look": [-22, -34], "cr": [-8, -13, 0], "lh": [0.34, 0.17, 0.38]}]])


## Beaten: down on one knee, the weapon under his fist to hold him, the head hanging. slice/boss/boss.gd keeps him there from 1.6 on.
static func kneels(p: Dictionary, other := {}) -> Dictionary:
	var a := whole(p)
	var down := over(a, over({"hip": [0.03, -0.55, -0.04], "hr": [4, 16, 0], "cr": [6, 26, -4], "look": [4, 34], "rh": [-0.34, -0.26, 0.42], "rw": [-0.04, 1.0, -0.04, 1.0], "on": [0, 0.3], "re": [-0.9, -0.4, 0.0],
		"lh": [0.20, -0.42, 0.42], "la": [0.2, -0.5, 0.8, -0.3, -0.8, -0.4, 0.6], "le": [0.9, -0.1, 0.0], "op": [0.0, 0.7], "free": [0.0],
		"lf": [0.20, 0.28, 14, 0, 0], "rf": [-0.18, -0.38, -8, 0.02, 60], "rk": [-0.15, -0.6, 1.0], "lk": [0.3, 0, 1]}, other))
	return {"at": [[0.0, a], [0.30, add(a, {"hip": [0.04, -0.12, -0.12], "hr": [6, 8, 4], "cr": [10, 14, -8], "look": [12, 20]})], [0.55, mix(a, down, 0.55)], [0.95, mix(a, down, 1.05)], [1.30, down], [2.2, add(down, {"cr": [0, 3, 0], "look": [0, 3], "hip": [0, -0.01, 0]})], [3.0, down]]}


## A boss has more to do: these keep their seconds, for slice/boss/ counts on them.
## h also: "swings" as in swings() ({} as a man does; left out: the common three), "kneel": what is his own when he is beaten.
## In the air, by their own magic (rakshasas need no wings): "Fly" on the way, laid forward with the legs behind him;
## "Hover" when he stays in one place, upright, the toes hanging. Nobody in the sky may stand as if on a floor.
static func flies(p: Dictionary) -> Dictionary:
	var hang := over(p, {"hr": [4, 5, 0], "cr": [0, 2, 0], "look": [0, 8], "lf": [0.10, -0.07, 8, 0.09, 58], "rf": [-0.12, -0.20, -6, 0.27, 66], "lk": [0.2, 0, 1], "rk": [-0.25, 0, 1]})
	var way := over(p, {"hr": [3, 48, 0], "cr": [0, 6, 0], "look": [0, -6], "rh": [-0.40, -0.50, -0.10], "lh": [0.40, -0.50, -0.10], "re": [-0.8, 0.0, -0.6], "le": [0.8, 0.0, -0.6],
		"lt": [1.0], "rt": [1.0], "lf": [0.10, -0.80, 0, 0.28, 0], "rf": [-0.12, -0.74, 0, 0.36, 0], "lk": [0.15, 0, 1], "rk": [-0.2, 0, 1]})
	return {"Hover": {"loop": 4.2, "still": true, "at": [[0.0, whole(hang)], [2.1, whole(over(hang, {"hip": [0.0, 0.05, 0.0], "cr": [0, 0, 0], "lf": [0.10, -0.10, 8, 0.14, 60], "rf": [-0.12, -0.16, -6, 0.30, 66]}))]]},
		"Fly": {"loop": 2.8, "still": true, "at": [[0.0, whole(way)], [1.4, whole(over(way, {"hip": [0.0, 0.03, 0.0], "hr": [-2, 44, 0], "lf": [0.10, -0.76, 0, 0.36, 0], "rf": [-0.12, -0.80, 0, 0.27, 0]}))]]}}


static func boss(h: Dictionary, change := Callable()) -> Dictionary:
	var c := common(h)
	for n in ["Boss_Cleave", "Boss_Back", "Boss_Hew", "Boss_Lunge", "Boss_Rise", "Boss_Slam", "Boss_Stuck", "Boss_Stamp", "Boss_Roar", "Boss_Paw", "Boss_Throw", "Boss_Call", "Boss_Cast", "Boss_Reel", "Boss_Spent"]:
		c[n] = own(n, h.ready, change)
	if h.has("swings"):
		c.merge(swings(h.ready, h.swings), true)
	c["Fixing_Kneeling"] = kneels(h.ready, h.get("kneel", {}))
	for n in ["Own_Fall_1", "Own_Fall_2", "OverhandThrow"]: # not his (slice/boss/boss.gd die)
		c.erase(n)
	return c
