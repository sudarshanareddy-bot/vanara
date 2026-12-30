extends RefCounted
## Where in a level does one step of a body cost too much script time? (part=speed level=<id>)


func run(t: Node, lv: SliceLevel) -> void:
	var w := lv.world
	var worst := []
	var x0 := int(lv.plan.middle.x - lv.plan.half.x)
	var z0 := int(lv.plan.middle.y - lv.plan.half.y)
	for x in range(x0, x0 + int(lv.plan.half.x * 2.0), 4):
		for z in range(z0, z0 + int(lv.plan.half.y * 2.0), 4):
			var p := Vector3(x + 2, 0, z + 2)
			p.y = w.height(p.x, p.z)
			var a := Time.get_ticks_usec()
			w.collide(p, 0.35, true)
			var b := Time.get_ticks_usec()
			w.clear_wood(p + Vector3(0, 1.35, 0), 0.24)
			w.clear_wood(p + Vector3(0, 0.8, 0), 0.24)
			var c := Time.get_ticks_usec()
			w.floor_at(p, 0.6)
			var d := Time.get_ticks_usec()
			worst.append([d - a, b - a, c - b, d - c, w.near_limbs(p).size(), w.near_lumps(p).size(), w.near_boxes(p).size(), p])
	worst.sort_custom(func(i, j): return i[0] > j[0])
	for r in worst.slice(0, 12):
		print("  %d us: collide %d, wood %d, floor %d | limbs %d, lumps %d, boxes %d at %s" % r)
	print("  middle %d us of %d places" % [worst[worst.size() / 2][0], worst.size()])
	t._check(worst[0][0] < 1500, "one step of a body never costs more than 1.5 ms")
