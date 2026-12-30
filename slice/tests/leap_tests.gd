extends RefCounted
## part=leap level=rw_hanumans_leap: is there a way round the clefts for one who carries somebody? Every place he can come to
## on foot (SliceMover.sure) is searched, first without the slabs and then with them. The robot with the buttons is walk:<id>.

const STEP := 0.5
var lv: SliceLevel


func run(t: Node, level: SliceLevel) -> void:
	lv = level
	await t.main._begin()
	await t._frames(10)
	var way: Variant
	var home: Variant
	for x in lv.extras:
		if x.id == "way_down": way = x
		if x.id == "hermitage": home = x
	var top := lv.ground([-14, 94.0])
	var beach := Vector2(22, 17)
	var stages := [["no stone lies", [], Vector2(10, 80)], ["only the first lies", ["first"], Vector2(-20, 60)], ["the third still lies over the upper cleft", ["first", "second"], Vector2(7, 33)]]
	for s in stages:
		_lie(way, s[1])
		var seen := flood(top)
		t._check(not near(seen, s[2]) and not near(seen, beach), "%s: with Sampati nobody comes past the next cleft (%d places)" % [s[0], seen.size()])
	_lie(way, ["first", "second"])
	t._check(near(flood(top), Vector2(-10, 40)), "with two stones he comes between the last two clefts")
	_lie(way, ["first", "second", "third"])
	t._check(near(flood(lv.ground([-7, 39])), beach), "when the third has been drawn, the way down is open")
	var ledge := Vector2(-14, 95)
	var hut := lv.ground([10, 107])
	_lie(home, [])
	t._check(not near(flood(hut), ledge), "the hermit cannot be carried down without the stone")
	_lie(home, ["fourth"])
	t._check(near(flood(hut), ledge), "with the stone he can")
	t._check(not near(flood(lv.ground([24.5, 113.5])), Vector2(10, 107)), "and from the child's side the stone is missed then")
	t._done()


func _lie(x: Variant, lie: Array) -> void:
	for id in x.slabs:
		x.slabs[id].k = 1.0 if id in lie else 0.0
		x.slabs[id].to = x.slabs[id].k
		x._lay(x.slabs[id])


func near(seen: Dictionary, p: Vector2) -> bool:
	for k: Vector2i in seen:
		if (Vector2(k) * STEP).distance_to(p) < 1.6:
			return true
	return false


func flood(from: Vector3) -> Dictionary:
	var seen := {}
	var first := Vector2i(roundi(from.x / STEP), roundi(from.z / STEP))
	seen[first] = from.y
	var all := [first]
	while not all.is_empty():
		var c: Vector2i = all.pop_back()
		var a := Vector3(c.x * STEP, seen[c], c.y * STEP)
		for q in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
			var n: Vector2i = c + q
			if seen.has(n) or n.x < -88 or n.x > 64 or n.y < -90 or n.y > 370: # the land, without the open sea
				continue
			var b := Vector3(n.x * STEP, a.y, n.y * STEP)
			if not SliceMover.sure(lv.world, a, b):
				continue
			if lv.world.collide(b, 0.3).n != Vector3.ZERO:
				continue
			seen[n] = lv.world.floor_at(b, SliceWorld.STEP_UP, false).y
			all.append(n)
	return seen
