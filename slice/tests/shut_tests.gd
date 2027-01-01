class_name ShutTests
extends RefCounted
## part=shut level=<id>: can a shut gate be got round? Floods the level with all that Angada can do without a god's
## power (run, double jump, climb, perches) and tells what he reaches while every gate and door is shut. A gate with
## "keeps": [x, z] must hold him from that place while it is shut, and let him there once it is open.

const UP := 3.9 ## a double jump
const ONE := 2.1 ## where only one jump is given
const POWERS := {"vishvakarma": [7.5, 14], "vayu": [5.0, 13], "garuda": [30.0, 40], "ocean": [5.0, 10], "ashvins": [3.9, 14], "varuna": [0.0, 8]} ## metres up and far that a power adds up to
const FAR := 8
var lv: SliceLevel
var w: SliceWorld
var gift: Array = [] ## what the power of this level adds, if it has one
var tops := {} ## cell -> how high one stands there
var hard := {} ## cell -> nothing holds there
var bald := {} ## cell -> loose and steep: he slides off
var over: Array = [] ## ways that the level's own mechanics open: [[x, z], [x, z]]
var trod := {} ## ledges of the extras that he has reached
var came := {} ## cell -> the one he came from


static func run(t, level: SliceLevel) -> void:
	var me := ShutTests.new()
	me.lv = level
	me.w = level.world
	var gates: Array = level.pieces.list.filter(func(p): return p.kind in ["gate", "door"]) if level.pieces else []
	me._floating(t)
	for g in level.gifts.have:
		if POWERS.has(g):
			me.gift = POWERS[g]
			print("  with the power of %s: up to %.1f m high and %d m far" % [g, me.gift[0], me.gift[1]])
	me._read(gates, true)
	var shut := me._flood()
	for m in level.plan.d.tasks:
		var at: Array = m.get("area", m.get("at", []))
		if at.size() >= 2:
			print("  with all shut: %-22s %s" % [m.id, "reached" if me._there(shut, at) else "out of reach"])
	for g in gates:
		var keeps: Array = g.d.get("keeps", [])
		if keeps.is_empty():
			continue
		t._check(not me._there(shut, keeps), "%s: nobody gets past it while it is shut" % g.id)
	for q in level.plan.d.keeps: # places of a puzzle that nobody may reach before it is solved
		t._check(not me._there(shut, q.at), "%s: cannot be passed by" % q.get("id", str(q.at)))
	if t.fails > 0:
		me._way(gates + level.plan.d.keeps.map(func(q): return {"id": q.get("id", ""), "d": {"keeps": q.at}}))
	for x in level.extras: # a power that the level itself gives him on the way
		if POWERS.has(x.d.get("power", "")):
			me.gift = POWERS[x.d.power]
	for x in level.extras:
		x.all_open()
		x.solved()
	me._read([], false)
	for x in level.extras:
		if not x.crossing().is_empty():
			me.over.append(x.crossing())
	var open := me._flood()
	for g in gates:
		if not g.d.get("keeps", []).is_empty():
			t._check(me._there(open, g.d.keeps), "%s: the way is free once it is open" % g.id)
	for m in level.plan.d.tasks:
		var at: Array = m.get("area", m.get("at", []))
		if at.size() > 2 and float(at[2]) > 40.0: # it begins wherever he is: then the place it stands for
			at = m.entry if m.get("entry") else at
		if at.size() >= 2 and not m.get("over", false):
			t._check(me._there(open, at), "%s can be reached" % m.id)


## Where he got through: the way back from the forbidden place, a point every few steps.
func _way(gates: Array) -> void:
	for g in gates:
		var k: Array = g.d.get("keeps", [])
		if k.is_empty():
			continue
		var c := Vector2i(roundi(k[0]), roundi(k[1]))
		var says := ""
		for i in 400:
			if not came.has(c):
				break
			says = "%d,%d (%.0f m)  " % [c.x, c.y, tops[c]] + says
			c = came[c]
		print("  way round %s: %s" % [g.id, says])


## What stands in the air: a solid piece whose underside shows above the ground, with nothing under it.
func _floating(t) -> void:
	var up: Array = lv.pieces.list.filter(func(p): return p.d.get("up", 0.0) > 0.0 and p.has("box")).map(func(p): return p.box) if lv.pieces else []
	var n := 0
	var inner: Array = lv.extras.filter(func(x): return x.get("held") is Array).map(func(x): return x.held)
	for b: SliceWorld.Box in w.boxes:
		if inner.any(func(l): return b in l):
			continue
		if b in up or b.y1 - b.y0 < 0.05:
			continue
		if b.y0 < SliceCountry.WATER and b.y1 > SliceCountry.WATER and w.height(b.c.x, b.c.y) < SliceCountry.WATER: # it floats
			continue
		var gap := -INF
		for q in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2.ZERO]:
			var p := b.world(b.h * q * 0.95, b.y0)
			gap = maxf(gap, b.y0 - w.height(p.x, p.z))
		if gap < 0.06 or w.boxes.any(func(o): return o != b and o.y1 > b.y0 - 0.45 and o.y0 < b.y0 and o.local(Vector3(b.c.x, 0, b.c.y)).abs().x < o.h.x + b.h.x + 0.03 and o.local(Vector3(b.c.x, 0, b.c.y)).abs().y < o.h.y + b.h.y + 0.03): # a ledge that touches the wall hangs from it
			continue
		n += 1
		if n <= 12:
			print("  in the air: a block %.1f x %.1f at %.1f, %.1f, %.2f m above the ground" % [b.h.x * 2, b.h.y * 2, b.c.x, b.c.y, gap])
	t._check(n == 0, "nothing stands in the air (%d do)" % n)


func _mark(c: Vector2i, from: Vector2i) -> void:
	if not came.has(c) and c != from:
		came[c] = from


func _there(seen: Dictionary, at: Array) -> bool:
	for dx in [0, 1, -1]:
		for dz in [0, 1, -1]:
			if seen.has(Vector2i(roundi(at[0]) + dx, roundi(at[1]) + dz)):
				return true
	return false


func _read(gates: Array, shut: bool) -> void:
	var sea := {}
	tops.clear()
	hard.clear()
	bald.clear()
	for z in w.deep:
		for x in w.wide:
			var far := w.country.rim(w.x0 + x, w.z0 + z) # the thorns behind the hills and the open sea let nobody through
			if far > SliceCountry.HILLS + 7.0 or w.country.way and w.country.way.past(w.x0 + x, w.z0 + z) > 1.0 and w.country.way.barred(w.x0 + x, w.z0 + z):
				continue
			if w.country.wet(w.x0 + x, w.z0 + z) > 26.0 and w.height(w.x0 + x, w.z0 + z) < SliceWorld.WATER: # the open sea; only islands and what floats
				sea[Vector2i(w.x0 + x, w.z0 + z)] = true
				continue
			if lv.extras.any(func(e): return e.sweeps(Vector3(w.x0 + x, 0, w.z0 + z))):
				continue
			tops[Vector2i(w.x0 + x, w.z0 + z)] = maxf(w.height(w.x0 + x, w.z0 + z), SliceWorld.WATER - 1.0)
	if not shut:
		for x in lv.extras:
			x.stands_open()
	var pits: Array = lv.extras.filter(func(x): return x.has_method("swallows")) # who falls in there stands on its edge again
	for c: Vector2i in tops.keys() if not pits.is_empty() else []:
		if pits.any(func(x): return x.swallows(Vector3(c.x, tops[c], c.y))):
			tops.erase(c)
	var of_gates: Array = lv.pieces.list.filter(func(p): return p.kind in ["gate", "door"]).map(func(p): return p.box) if lv.pieces else []
	for b: SliceWorld.Box in w.boxes:
		if b in of_gates and not shut:
			continue
		var r := ceili(b.h.length()) + 1
		for x in range(-r, r + 1):
			for z in range(-r, r + 1):
				var c := Vector2i(roundi(b.c.x) + x, roundi(b.c.y) + z)
				if sea.has(c) and b.y1 > SliceWorld.WATER and not b.y0 > SliceWorld.WATER:
					tops[c] = b.y1
				if not tops.has(c):
					continue
				var q := b.local(Vector3(c.x, 0, c.y)).abs()
				if q.x <= b.h.x + 0.5 and q.y <= b.h.y + 0.5 and (b.y0 < w.height(c.x, c.y) + 1.6 or b.y0 < SliceWorld.WATER): # what stands on the ground bars the way
					tops[c] = maxf(tops[c], b.y1)
	var plain: bool = lv.plan.d.slick.is_empty() and lv.plan.d.mounts.all(func(m): return not m.get("slick", false)) and lv.extras.is_empty() and gates.is_empty()
	if not plain:
		for c in tops:
			if lv.extras.any(func(x): return not x.lets(Vector3(c.x, tops[c], c.y))):
				bald[c] = true
			if lv.rock_holds(Vector3(c.x, tops[c], c.y)) < 0:
				hard[c] = true
				if tops[c] < w.height(c.x, c.y) + 0.1 and w.grad(c.x, c.y).length() > SliceWorld.STEEP:
					bald[c] = true


func _flood() -> Dictionary:
	var seen := {}
	var sat := {}
	trod = {}
	came = {}
	var start := Vector2i(roundi(lv.plan.start.x), roundi(lv.plan.start.z))
	came[start] = Vector2i(99999, 0)
	var todo: Array = [start]
	seen[start] = true
	var ways: Array[Vector2] = []
	for i in 16:
		ways.append(Vector2.from_angle(i * TAU / 16.0))
	var next := 0
	while next < todo.size(): # nearest first, so that the way told is a short one
		var c: Vector2i = todo[next]
		next += 1
		_from(Vector3(c.x, tops[c], c.y), ways, seen, todo)
		for q in over:
			for k in 2:
				var to := Vector2i(roundi(q[1 - k][0]), roundi(q[1 - k][1]))
				if Vector2(q[k][0] - c.x, q[k][1] - c.y).length() < 3.0 and tops.has(to) and not seen.has(to):
					seen[to] = true
					_mark(to, c)
					todo.append(to)
		if not lv.plan.d.limits.is_empty() and "trees" in lv.limits.off_at(Vector3(c.x, tops[c], c.y)):
			continue
		for p: SliceWorld.Perch in w.near_perches(Vector3(c.x, tops[c], c.y), SliceMover.LEAP_AT):
			if Vector2(p.foot.x - c.x, p.foot.z - c.y).length() > SliceMover.LEAP_AT or absf(p.foot.y - tops[c]) > UP or p.closed:
				continue
			_mark(Vector2i(roundi(p.top.x), roundi(p.top.z)), c)
			_perch(p, ways, seen, sat, todo)
	return seen


func _perch(first: SliceWorld.Perch, ways: Array[Vector2], seen: Dictionary, sat: Dictionary, todo: Array) -> void:
	var next := [first]
	while not next.is_empty():
		var p: SliceWorld.Perch = next.pop_back()
		if sat.has(p) or p.closed:
			continue
		sat[p] = true
		_from(p.top, ways, seen, todo)
		for q: SliceWorld.Perch in w.near_perches(p.top, SliceMover.LEAP_ON):
			if not sat.has(q) and not q.closed and q.top.distance_to(p.top) < SliceMover.LEAP_ON:
				next.append(q)
				_mark(Vector2i(roundi(q.top.x), roundi(q.top.z)), Vector2i(roundi(p.top.x), roundi(p.top.z)))


func _from(at: Vector3, ways: Array[Vector2], seen: Dictionary, todo: Array) -> void:
	var off: Array = lv.limits.off_at(at) if not lv.plan.d.limits.is_empty() else []
	var up := ONE if "double" in off else UP
	var far := 5 if "double" in off else FAR
	if not gift.is_empty() and not "power" in off:
		up = maxf(up, gift[0])
		far = maxi(far, gift[1])
	var climbs := not "climb" in off
	for a in ways:
		for i in range(1, far + 1):
			var c := Vector2i(roundi(at.x + a.x * i), roundi(at.z + a.y * i))
			if not tops.has(c):
				break
			var y: float = tops[c]
			if y > at.y + up: # only climbing helps, and only from beside it
				if climbs and i == 1 and not hard.has(c) and not seen.has(c):
					seen[c] = true
					_mark(c, Vector2i(roundi(at.x), roundi(at.z)))
					todo.append(c)
				break
			if not seen.has(c) and not bald.has(c):
				seen[c] = true
				_mark(c, Vector2i(roundi(at.x), roundi(at.z)))
				todo.append(c)
	for x in lv.extras: # ledges that hang from a wall, one over another
		if x.has_method("steps"):
			for s: Vector3 in x.steps():
				if not trod.has(s) and s.y - at.y <= up and Vector2(s.x - at.x, s.z - at.z).length() <= far:
					trod[s] = true
					_from(s, ways, seen, todo)
