extends SliceExtra
## Cuts a chasm with sheer walls through a mountain, also through a way (climbs), and exactly as wide as written where it
## is crossed. cuts: [{"a": [x, z], "b": [x, z], "wide", "floor": height of its bed at a, "end": at b,
## "true": metres to each side of its middle where nothing is ragged}]

const CUT := {"a": [0, 0], "b": [0, 0], "wide": 12.0, "floor": 0.0, "end": 0.0, "true": 6.0}


func first() -> Dictionary:
	return {"cuts": []}


func shape(w: SliceWorld) -> void:
	var row := w.wide + 1
	for q: Dictionary in d.cuts:
		var c := SlicePlan.filled(q, CUT)
		var a := Vector2(c.a[0], c.a[1])
		var ab := Vector2(c.b[0], c.b[1]) - a
		var long := ab.length()
		for j in w.deep + 1:
			for i in row:
				var p := Vector2(w.x0 + i, w.z0 + j)
				var k := (p - a).dot(ab) / (long * long)
				if k < -0.1 or k > 1.1:
					continue
				var off := absf((p - a - ab * k).dot(ab.orthogonal() / long))
				var mid := absf(k - 0.5) * long
				var wild := smoothstep(float(c["true"]), float(c["true"]) + 5.0, mid)
				var half := float(c.wide) * 0.5 + wild * (w._edge.get_noise_2d(p.x * 1.3, p.y * 1.3) * 5.0 - 6.0 * smoothstep(long * 0.42, long * 0.58, mid))
				if off > half + 1.2:
					continue
				var bed := lerpf(c.floor, c.end, clampf(k, 0.0, 1.0)) + 1.6 * smoothstep(half * 0.3, half, off) + w._edge.get_noise_2d(p.x * 2.0, p.y * 2.0) * 0.8
				var n := j * row + i
				if bed < w.heights[n]:
					w.heights[n] = lerpf(bed, w.heights[n], smoothstep(half, half + 1.2, off))


func keeps_clear(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	return d.cuts.any(func(c): return Geometry2D.get_closest_point_to_segment(p, Vector2(c.a[0], c.a[1]), Vector2(c.b[0], c.b[1])).distance_to(p) < float(c.get("wide", 12.0)) * 0.5 + 2.0)
