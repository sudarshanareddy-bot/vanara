extends RefCounted
## part=hidden level=<id>: is Angada behind stone where no camera area holds the picture? Walks the drawn path and round
## every step's entry, and says how steeply the usual picture must look down there to see him (a wall pushes it up) and
## where it cannot see him at all. Use it after taking a camera area out. "wide" also looks beside the path.

const STEEP := 73.0 ## degrees from which on one sees little but the top of his head


func run(t: Node, lv: SliceLevel) -> void:
	var spots: Array[Vector2] = []
	for s in lv.plan.d.trail:
		var a := Vector2(s[0], s[1])
		var b := Vector2(s[2], s[3])
		for i in maxi(1, int(a.distance_to(b) / 1.5)) + 1:
			spots.append(a.lerp(b, i / maxf(1.0, int(a.distance_to(b) / 1.5))))
	for q in lv.plan.d.tasks:
		if q.get("entry") is Array:
			for off in [Vector2.ZERO, Vector2(3, 0), Vector2(-3, 0), Vector2(0, 3), Vector2(0, -3)]:
				spots.append(Vector2(q.entry[0], q.entry[1]) + off)
	for a in OS.get_cmdline_user_args(): # box=x,z,half x,half z: every 1.5 m of that place too
		if a.begins_with("box="):
			var n := a.substr(4).split_floats(",")
			var x := -n[2]
			while x <= n[2]:
				var z := -n[3]
				while z <= n[3]:
					spots.append(Vector2(n[0] + x, n[1] + z))
					z += 1.5
				x += 1.5
	var seen := 0
	var steep := {}
	var blind := {}
	for q in spots:
		var p := lv.ground([q.x, q.y])
		if lv.views.list.any(func(v): return v.when.is_empty() and SliceViews.inside(v, p)) or lv.world.in_stone(p + Vector3.UP):
			continue
		seen += 1
		var pitch := lv._clear_pitch(p)
		var r := deg_to_rad(pitch)
		var eye := p + Vector3(-0.7071 * cos(r), 0, -0.7071 * cos(r)) * SliceLevel.CAM_DIST + Vector3.UP * SliceLevel.CAM_DIST * sin(r)
		var at := Vector2i(roundi(q.x / 6.0) * 6, roundi(q.y / 6.0) * 6)
		if not lv.world.sees(p + Vector3(0, 1.4, 0), eye + Vector3.UP):
			blind[at] = blind.get(at, 0) + 1
		elif pitch >= STEEP:
			steep[at] = steep.get(at, 0) + 1
	var sum := func(d: Dictionary) -> int: return d.values().reduce(func(a, b): return a + b, 0)
	print("  HIDDEN %s: %d places, %d steep, %d blind; steep near %s; blind near %s" % [lv.plan.id, seen, sum.call(steep), sum.call(blind), steep, blind])
	t._check(sum.call(blind) <= seen * 0.03, "he is seen in the usual picture (%d of %d places are not)" % [sum.call(blind), seen])
