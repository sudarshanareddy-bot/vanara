extends SliceExtra
## What a day of war has left on a field: war standards, arrows, shields and chariot wheels, sea rocks and dead trees.
## "at": its middle. "far": metres it reaches. "bare": [[x, z, r], ...] where nothing lies (a ring, a road, a scene).
## "tall", "low": how many. Nothing solid: what stands tall is thin, and rocks stand only at the edge.

const TALL := ["standard", "black_standard", "dead_tree", "standard"]
const LOW := ["arrows", "wheel", "shield", "arrows"]


func first() -> Dictionary:
	return {"far": 34.0, "bare": [], "tall": 14, "low": 46, "seed": 5}


func begin() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = int(d.seed)
	var all := Node3D.new()
	add_child(all)
	all.position = -global_position # all is measured from the middle of the land
	for i in int(d.tall) + int(d.low):
		var high := i < int(d.tall)
		for attempt in 20:
			var a := dice.randf() * TAU
			var r := sqrt(dice.randf()) * float(d.far)
			var p := Vector2(d.at[0] + cos(a) * r, d.at[1] + sin(a) * r)
			if d.bare.any(func(b): return p.distance_to(Vector2(b[0], b[1])) < float(b[2]) + (1.2 if high else 0.0)):
				continue
			var y: float = lv.height_at(p.x, p.y)
			var low := y
			for q in 8: # on a slope one side of it would hang in the air
				low = minf(low, lv.height_at(p.x + cos(q * PI / 4.0) * 1.1, p.y + sin(q * PI / 4.0) * 1.1))
			if y - low > (0.45 if high else 0.12):
				continue
			var n := SliceGrounds._tall(TALL[i % TALL.size()], dice.randf_range(3.2, 5.0), dice) if high else SliceGrounds._low(LOW[i % LOW.size()], dice)
			all.add_child(n)
			n.position = Vector3(p.x, (low - 0.1) if high else y - 0.03, p.y)
			n.rotation = Vector3(dice.randf_range(-0.10, 0.10) if high else 0.0, dice.randf() * TAU, dice.randf_range(-0.16, 0.16) if high else 0.0)
			break
	SliceGrounds._as_one(all, self)
