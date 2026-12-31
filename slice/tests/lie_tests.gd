extends RefCounted
## part=lie level=<id>: Reddy's rule for walls (31 Dec, docs/MAKING-LEVELS.md): up on the screen is north; walls with rooms or puzzles stand from
## west to north of the way and open to the south-east, and from south to east of it nothing built is tall. Lists what is built and tall there.

const TALL := 3.5 ## metres above his feet
const NEAR := 14.0 ## so far from his way it counts


func run(t: Node, lv: SliceLevel) -> void:
	var way: Array[Vector3] = []
	for s in lv.plan.d.trail:
		var a := Vector2(s[0], s[1])
		var b := Vector2(s[2], s[3])
		for i in maxi(1, int(a.distance_to(b) / 2.0)) + 1:
			var q := a.lerp(b, i / maxf(1.0, int(a.distance_to(b) / 2.0)))
			way.append(lv.ground([q.x, q.y]))
	for q in lv.plan.d.tasks:
		if q.get("entry") is Array:
			way.append(lv.ground(q.entry))
	var wrong := {} # square of 12 m -> how many metres of wall
	var good := 0
	var bad := 0
	for b: SliceWorld.Box in lv.world.boxes:
		if b.seat or maxf(b.h.x, b.h.y) < 1.2: # a tree, a post
			continue
		var turn := Vector2.RIGHT.rotated(-b.yaw)
		var at := b.c
		var best := INF
		var from := Vector3.ZERO
		for p in way:
			var off := Vector2(p.x, p.z) - at
			var x := clampf(off.dot(turn), -b.h.x, b.h.x)
			var y := clampf(off.dot(turn.orthogonal()), -b.h.y, b.h.y)
			var far := (off - turn * x - turn.orthogonal() * y).length()
			if far < best:
				best = far
				from = p
		if best > NEAR or best < 0.6 or b.y1 < from.y + TALL or b.y0 > from.y + 6.0: # an arch he walks through, a beam above him
			continue
		var to := (at - Vector2(from.x, from.z)).normalized()
		var south := to.dot(Vector2(-1, -1).normalized())
		var east := to.dot(Vector2(-1, 1).normalized())
		if south > 0.1 and east > -0.35 or east > 0.85: # from south to east, as the usual picture shows it
			bad += 1
			var k := Vector2i(roundi(at.x / 12.0) * 12, roundi(at.y / 12.0) * 12)
			wrong[k] = wrong.get(k, 0) + 1
		else:
			good += 1
	print("  LIE %s: %d tall pieces stand right, %d from south to east of the way, near %s" % [lv.plan.id, good, bad, wrong])
