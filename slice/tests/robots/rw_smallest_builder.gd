extends RefCounted
## The robot's way over the floating stones of The Smallest Builder: he runs, leaps and swims to each stone and pushes it with the power button.
## The solutions are those of stones_tests.gd, but nobody sets him on a stone. Everything else in the level walk_tests.gd plays by itself (false).

const WAY := {">": Vector2i(1, 0), "<": Vector2i(-1, 0), "v": Vector2i(0, 1), "^": Vector2i(0, -1)}
var w: Variant
var t: Node
var lv: SliceLevel
var h: SliceHero


func solve(walker: Variant, m: SliceTask) -> Variant:
	w = walker
	t = w.t
	lv = w.lv
	h = lv.hero
	var all: Dictionary = load("res://slice/tests/stones_tests.gd").SOLVED
	for x in lv.extras:
		if x is SliceStones and m.id in x.d.opens and all.has(x.id):
			for i in 600: # what was torn out comes home first
				if x.stones.all(func(s): return s.go.is_empty()):
					break
				await t._frames(1)
			for q in all[x.id]:
				if not await push(x, q):
					return true
			for i in 200:
				if m.done:
					break
				await t._frames(2)
			return true
	return false


func push(s: SliceStones, q: Array) -> bool:
	var c := Vector2i(q[0], q[1])
	var way := Vector3(WAY[q[2]].x, 0, WAY[q[2]].y)
	for tries in 6:
		var f := s.afloat(c)
		if f.is_empty():
			print("    %s: no stone at %s" % [s.id, c])
			return false
		if not await onto(f.f):
			continue
		SliceKeys.pad = true
		w._steer(h.position + way * 3.0) # a pad: he looks where he pushes
		await t._frames(2)
		w._stop()
		for i in 120:
			if lv.gifts.wait.get("ocean", 0.0) <= 0.0 and s.stones.all(func(o): return o.go.is_empty()):
				break
			await t._frames(2)
		var before := s.pushes
		h.facing = atan2(way.x, way.z)
		await w._press("s_gift", 2)
		await t._frames(6)
		if s.pushes == before:
			print("    %s: %s not pushed: %s, he is at %s" % [s.id, q, lv.gifts.why, h.position.snappedf(0.1)])
			continue
		for i in 600:
			await t._frames(1)
			if i > 5 and f.go.is_empty() and s.sea.wave.is_empty():
				break
		return true
	return false


func on(f: Dictionary) -> bool:
	return h.mover.grounded() and absf(h.position.x - f.at.x) < 1.3 and absf(h.position.z - f.at.z) < 1.3 and h.position.y > SliceCountry.WATER + 0.2


## Straight to it: he leaps where the ground ends, and climbs out of the water where he swims.
func onto(f: Dictionary) -> bool:
	for i in 900:
		if on(f):
			w._stop()
			await t._frames(6)
			if on(f):
				return true
		w._steer(f.at)
		var to: Vector3 = (f.at - h.position) * Vector3(1, 0, 1)
		if h.mover.grounded() and to.length() > 1.6:
			var ahead: Vector3 = h.position + to.normalized() * 1.1
			if lv.world.floor_at(ahead + Vector3(0, 0.6, 0), 0.0, false).y < h.position.y - 0.5:
				await w._press("s_jump", 3)
		elif h.mover.state == "swim" and to.length() < 3.2 and i % 20 == 0:
			await w._press("s_jump", 3)
		await t._frames(2)
	w._stop()
	print("    cannot get onto the stone at %s, he is at %s %s" % [f.at.snappedf(0.1), h.position.snappedf(0.1), h.mover.state])
	return false
