extends RefCounted
## Can he really go anywhere? Runs Angada's movement on its own, thousands of
## steps a second: every tree, every ruin, every cliff, the river, and a long
## random scramble that looks for places to get stuck or float.

const DT := 1.0 / 60.0
var t: Node ## the test runner, for _check
var w: SliceWorld
var m: SliceMover


func run(runner: Node, world: SliceWorld) -> void:
	t = runner
	w = world
	m = SliceMover.new()
	m.world = w
	var a := OS.get_cmdline_user_args()
	if not "part=moves2" in a:
		_jumps()
		_ruins()
		_rocks()
		_cliffs()
		_trees()
	if not "part=moves1" in a:
		_river()
		_scramble()


func _screen(d: Vector3) -> Vector2:
	return Vector2(d.dot(Vector3(-1, 0, 1).normalized()), d.dot(Vector3(1, 0, 1).normalized()))


func _go(d: Vector3, secs: float, until := Callable()) -> bool:
	for i in int(secs / DT):
		m.tick(DT, d * SliceMover.SPEED, d, _screen(d), false, true)
		m.events.clear()
		if until.is_valid() and until.call():
			return true
	return false


func _flat(a: Vector3, b: Vector3) -> Vector3:
	return Vector3(b.x - a.x, 0, b.z - a.z).normalized()


func _jumps() -> void:
	m.place(Vector3(0, 0, 4))
	var y0 := m.pos.y
	m.jump(Vector3.ZERO)
	var top := 0.0
	var side := 0.0
	for i in 90:
		m.tick(DT, Vector3.ZERO, Vector3.ZERO, Vector2.ZERO, false, true)
		top = maxf(top, m.pos.y - y0)
		side = maxf(side, Vector2(m.pos.x, m.pos.z - 4).length())
	t._check(top > 1.8 and top < 2.5 and side < 0.05, "jump goes up %.1f m, not sideways" % top)
	t._check(m.grounded(), "and comes down again")
	m.jump(Vector3.ZERO)
	top = 0.0
	for i in 120:
		if i == 22:
			m.jump(Vector3.ZERO)
			t._check(not m.jump(Vector3.ZERO), "no third jump in the air")
		m.tick(DT, Vector3.ZERO, Vector3.ZERO, Vector2.ZERO, false, true)
		top = maxf(top, m.pos.y - y0)
	t._check(top > 3.3, "double jump reaches %.1f m" % top)


func _trees() -> void:
	# one trunk for each tree: where several limbs start at its foot, the most upright
	var trunks := {}
	for k in w.limbs:
		for l in w.limbs[k]:
			if l.prev == null and (not trunks.has(l.a) or trunks[l.a].dir.y < l.dir.y):
				trunks[l.a] = l
	var roots := trunks.values()
	var bad := 0
	var n := 0
	var bad_down := 0
	for l: SliceWorld.Limb in roots:
		var dir := Vector3(cos(n * 1.7), 0, sin(n * 1.7))
		# aim at the trunk where his chest meets it, as a player would
		var c := l.at(minf(0.9 / maxf(l.dir.y, 0.3), l.length))
		var from := c - dir * (l.ra + 0.6)
		n += 1
		if absf(w.height(from.x, from.z) - l.a.y) > 1.2:
			from = c + dir * (l.ra + 0.6)
			dir = -dir
		m.place(from)
		var up := _go(dir, 7.0, func(): return m.grounded() and (m.floor_kind in ["perch", "limb"] or m.pos.y > l.a.y + 4.0))
		if not up: # a ledge beside it may lead him past: come from the other side
			m.place(c + dir * (l.ra + 0.6))
			up = _go(-dir, 7.0, func(): return m.grounded() and (m.floor_kind in ["perch", "limb"] or m.pos.y > l.a.y + 4.0))
			dir = -dir
		if not up:
			bad += 1
			if bad < 30:
				print("    %s at %.1v lean %.1f r %.2f: ended %s %s at %.1v" % [l.tree.get("kind", "?"), l.a, l.dir.y, l.ra, m.state, m.floor_kind, m.pos])
			continue
		_go(-dir, 3.0)
		_go(Vector3.ZERO, 3.0)
		if m.state == "air":
			bad_down += 1
			if bad_down < 6:
				print("    left tree %.1v: still in the air at %.2v, speed %.1v, ground %.2f" % [l.a, m.pos, m.vel, w.height(m.pos.x, m.pos.z)])
	t._check(bad == 0, "every tree can be climbed to the top (%d of %d)" % [n - bad, n])
	t._check(bad_down == 0, "and left again")


func _ruins() -> void:
	var ways := {} ## roof -> does a pillar or wall under it lead up?
	var bad := 0
	var n := 0
	for b in w.boxes:
		if b.y1 - w.height(b.c.x, b.c.y) < 0.7 or b.y0 > w.height(b.c.x, b.c.y) + 0.5:
			continue
		n += 1
		var ok := false
		for k in 4:
			var out := b.world_dir([Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)][k])
			var half: float = b.h.x if k < 2 else b.h.y
			m.place(Vector3(b.c.x, b.y1, b.c.y) + out * (half + 0.7))
			# a pillar that bears a roof: he swings round its edge and stands on that
			var roof := w.over_head(Vector3(b.c.x, b.y1, b.c.y), 1.7, b)
			if _go(-out, 5.0, func(): return m.grounded() and (absf(m.pos.y - b.y1) < 0.05 or roof and m.pos.y > roof.y1 - 0.05)):
				ok = true
				break
		var bears := w.over_head(Vector3(b.c.x, b.y1, b.c.y), 1.7, b)
		if bears: # what stands under a roof need not lead up, but one of them must
			ways[bears] = ways.get(bears, false) or ok
		elif not ok:
			bad += 1
			print("    ruin block at %.1v top %.1f: ended %s at %.1v" % [b.c, b.y1, m.state, m.pos])
	for r: SliceWorld.Box in ways:
		if not ways[r]:
			bad += 1
			print("    no way up to the roof at %.1v top %.1f half %.1v" % [r.c, r.y1, r.h])
	t._check(bad == 0, "every ruin can be climbed (%d of %d)" % [n - bad, n])


## Walks straight at every rock, stump and root: over the low ones, round or
## against the tall ones, never into them.
func _rocks() -> void:
	var seen := {}
	var bad := 0
	for k in w._lumps:
		for l: SliceWorld.Lump in w._lumps[k]:
			if seen.has(l):
				continue
			seen[l] = true
			var c := l.inv.affine_inverse().origin
			for d: Vector3 in [Vector3(1, 0, 0), Vector3(-0.6, 0, 0.8)]:
				m.place(c - d * 2.2)
				var deep := 0.0
				for i in 45:
					m.tick(DT, d * SliceMover.SPEED, d, _screen(d), false, true)
					if m.state == "ground":
						deep = maxf(deep, l.top(m.pos.x, m.pos.z) - m.pos.y)
				if deep > SliceWorld.STEP_UP + 0.05:
					bad += 1
					if bad < 5:
						print("    rock at %.1v: %.2f m deep" % [c, deep])
	t._check(bad == 0, "rocks, stumps and roots are solid (%d of them)" % seen.size())


func _cliffs() -> void:
	var bad := 0
	var n := 0
	for mesa in w.plan.d.hills:
		for k in 8:
			var d := Vector3(cos(k * TAU / 8), 0, sin(k * TAU / 8))
			var c := Vector3(mesa[0], 0, mesa[1])
			var from: Vector3 = c - d * (mesa[2] + 3.0)
			if w.rim(from.x, from.z) > -2.0:
				continue
			n += 1
			m.place(from)
			# trees may stand in the way: he goes over them too
			var ok := false
			for tries in 48:
				var goal := func(): return m.grounded() and Vector2(m.pos.x - c.x, m.pos.z - c.z).length() < mesa[2] - 1.0 and m.floor_kind == "land"
				if _go(_flat(m.pos, c), 0.5, goal):
					ok = true
					break
				if tries % 8 == 7:
					m.jump(_flat(m.pos, c))
			if not ok:
				bad += 1
				print("    cliff at %.0f, %.0f from side %d: ended %s at %.1v" % [mesa[0], mesa[1], k, m.state, m.pos])
	t._check(bad == 0, "every cliff can be climbed (%d of %d ways)" % [n - bad, n])


## What ends the land: the river's current, the rapids at both its ends, and
## the thorns behind the hills. He runs, jumps and swims at all of them.
func _river() -> void:
	var bad := 0
	var far := -INF
	var past := -INF
	var mid := w.plan.middle
	for k in 5:
		var d: Vector3 = [Vector3(-1, 0, 0), Vector3(-0.9, 0, 0.44), Vector3(-0.9, 0, -0.44), Vector3(-0.5, 0, 0.87), Vector3(-0.5, 0, -0.87)][k]
		m.place(Vector3(mid.x - w.plan.half.x + 3.0, 0, mid.y + (k - 2) * 22.0))
		for i in 40 * 60:
			if i % 25 == 0:
				m.jump(d)
			m.tick(DT, d * SliceMover.SPEED, d, _screen(d), false, true)
			if m.state == "swim":
				far = maxf(far, w.plan.middle.x - w.plan.half.x - m.pos.x)
				past = maxf(past, absf(m.pos.z - mid.y) - w.plan.half.y)
		var swam: bool = m.state == "swim"
		var ok := false # and back: swim home and climb out
		for tries in 8:
			if _go(Vector3(1, 0, 0), 4.0, func(): return m.grounded() and m.pos.y > -2.0 and w.country.wet(m.pos.x, m.pos.z) < 0.0):
				ok = true
				break
			m.jump(Vector3(1, 0, 0))
		if not ok or not swam:
			bad += 1
			print("    river side %d: swam %s, ended %s at %.1v" % [k, swam, m.state, m.pos])
	t._check(far > 8.0 and far < 30.0, "the current turns every swimmer back (reached %.0f of 37 m)" % far)
	t._check(past < 32.0, "and rapids close both ends of the river (%.0f m past the land)" % past)
	t._check(bad == 0, "and he can always climb out again")
	var out := -INF
	for k in 7:
		var d := Vector3(cos(k * TAU / 16 - TAU / 8), 0, sin(k * TAU / 16 - TAU / 8) + 0.001).normalized()
		m.place(Vector3(mid.x + d.x * (w.plan.half.x - 8.0), 0, mid.y + d.z * (w.plan.half.y - 8.0)))
		for i in 40 * 45:
			if i % 25 == 0:
				m.jump(d)
			m.tick(DT, d * SliceMover.SPEED, d, _screen(d), false, true)
			if w.country.wet(m.pos.x, m.pos.z) < 0.0:
				out = maxf(out, w.rim(m.pos.x, m.pos.z))
	t._check(out > 25.0 and out < SliceCountry.HILLS + 4.5, "he can climb the hills, and the thorns behind them stop him (%.0f m past the land)" % out)

func _scramble() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var under := 0.0
	var hover := 0.0
	var stuck := 0
	var long_air := 0.0
	var runs := 60
	for r in runs:
		m.place(Vector3(rng.randf_range(-40, 40), 0, rng.randf_range(-20, 135)))
		var d := Vector3.ZERO
		var air := 0.0
		for i in 25 * 60:
			if i % 40 == 0:
				var a := rng.randf() * TAU
				d = Vector3(cos(a), 0, sin(a)) if rng.randf() < 0.9 else Vector3.ZERO
			if rng.randf() < 0.025:
				m.jump(d)
			if rng.randf() < 0.004:
				m.let_go()
			if rng.randf() < 0.004:
				m.plunge(m.pos + d * 4.0)
			var slow := DT if r % 3 else 0.09 # also on a computer that drops to 11 frames a second
			m.tick(slow, d * SliceMover.SPEED, d, _screen(d), rng.randf() < 0.05, rng.randf() < 0.5)
			m.events.clear()
			if w.height(m.pos.x, m.pos.z) - m.pos.y > maxf(under, 0.18):
				print("    %.2f m under at %.1v (%s) step %.2f grad %.1f" % [w.height(m.pos.x, m.pos.z) - m.pos.y, m.pos, m.state, slow, w.grad(m.pos.x, m.pos.z).length()])
			under = maxf(under, w.height(m.pos.x, m.pos.z) - m.pos.y)
			air = air + slow if m.state == "air" else 0.0
			long_air = maxf(long_air, air)
			if m.grounded():
				hover = maxf(hover, absf(m.pos.y - w.floor_at(m.pos, 0.02).y))
		# wherever that left him, he must be able to get clear of it
		var at := m.pos
		var free := false
		for k in 8:
			var e := Vector3(cos(k * TAU / 8), 0, sin(k * TAU / 8))
			m.jump(e)
			_go(e, 1.5)
			if Vector2(m.pos.x - at.x, m.pos.z - at.z).length() > 3.0:
				free = true
				break
		if not free:
			stuck += 1
			print("    stuck at %.1v (%s)" % [m.pos, m.state])
	t._check(stuck == 0, "never stuck in %d random scrambles" % runs)
	t._check(under < 0.18, "never under the ground (%.2f m)" % under)
	t._check(hover < 0.18, "feet always on something when standing (%.2f m)" % hover)
	t._check(long_air < 4.0, "never hangs in the air (longest %.1f s)" % long_air)
