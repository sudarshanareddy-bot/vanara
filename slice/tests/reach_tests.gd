extends RefCounted
## part=reach level=<id>: every step "reach" that asks for a height (up, high): can he stand high enough somewhere in its place, and
## is he not done by merely walking about on the low ground there? Reckoned from land and stone, nobody plays.


func run(t: Node, lv: SliceLevel) -> void:
	var n := 0
	for m in lv.missions:
		if not m is SliceReach or (m.d.up <= 0.0 and m.d.high <= 0.0):
			continue
		n += 1
		var yes := 0
		var low := 0 # done although he stands no higher than half of what is asked, above where he came from
		var from: float = lv.height_at(m.d.entry[0], m.d.entry[1])
		var a: Array = m.d.area
		for x in range(-int(a[2]), int(a[2]) + 1):
			for z in range(-int(a[2]), int(a[2]) + 1):
				if Vector2(x, z).length() >= a[2]:
					continue
				var p := Vector3(a[0] + x, 0, a[1] + z)
				var tops: Array = [lv.height_at(p.x, p.z)]
				for b in lv.world.near_boxes(p):
					var q: Vector2 = b.local(p).abs()
					if q.x < b.h.x and q.y < b.h.y:
						tops.append(b.y1)
				for y in tops:
					p.y = y
					if m._up(p) >= m.d.up and m._high_enough(y):
						yes += 1
						if y - from < maxf(m.d.up, m.d.high) * 0.5:
							low += 1
		t._check(yes > 0 and low == 0, "%s: %d places to stand high enough, %d of them low" % [m.id, yes, low])
	if n == 0:
		t._check(true, "no step asks for a height")
