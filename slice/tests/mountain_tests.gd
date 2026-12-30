class_name MountainTests
extends RefCounted
## Checks of slice/mountain.gd and slice/extra.gd, without a picture: part=mountain level=<a level with climbs>.


static func run(t, lv: SliceLevel) -> void:
	var w := lv.world
	for c: Dictionary in lv.plan.d.climbs:
		var way: Array = c.way
		var off := 0.0
		var steepest := 0.0
		for i in way.size() - 1:
			var a := Vector3(way[i][0], way[i][2], way[i][1])
			var b := Vector3(way[i + 1][0], way[i + 1][2], way[i + 1][1])
			for k in 11:
				var p := a.lerp(b, k / 10.0)
				off = maxf(off, absf(w.height(p.x, p.z) - p.y))
			steepest = maxf(steepest, absf(b.y - a.y) / Vector2(b.x - a.x, b.z - a.z).length())
		t._check(off < 0.8, "a climb lies as high as its file says (%.2f m off)" % off)
		t._check(steepest < 0.9, "nowhere too steep to walk (%.2f)" % steepest)
		var from := lv.ground(way[0])
		var to := lv.ground(way[-1])
		if w._ways == null:
			w.measure_ways()
		var path := w.way(from, to)
		t._check(path.size() > 2 and Vector2(path[-1].x - to.x, path[-1].z - to.z).length() < 4.0, "a rakshasa can walk it to the top (%d points)" % path.size())
	for x in lv.extras:
		if x.has_method("bites"):
			await _stone(t, lv, x)


## The curse of The Forbidden Hill (extras/stone_feet.gd).
static func _stone(t, lv: SliceLevel, x: SliceExtra) -> void:
	lv.stand_at(lv.plan.start)
	await t._frames(30)
	t._check(x.stone > 0.2, "bare ground turns him to stone (%.1f s, %s on %s, scene %s, mode %s)" % [x.stone, lv.hero.mover.state, lv.hero.mover.floor_kind, lv.in_scene(), lv.mode])
	x.stone = 2.0
	lv.hero.parry.met.emit(null, true)
	t._check(x.stone == 0.0, "a clean parry shakes it off")
