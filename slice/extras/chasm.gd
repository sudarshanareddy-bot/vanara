extends SliceExtra
## Cuts a chasm with sheer walls through a mountain, also through a way (climbs), and exactly as wide as written where it
## is crossed. cuts: [{"a": [x, z], "b": [x, z], "wide", "floor": height of its bed at a, "end": at b,
## "true": metres to each side of its middle where nothing is ragged}]

const CUT := {"a": [0, 0], "b": [0, 0], "wide": 12.0, "floor": 0.0, "end": 0.0, "true": 6.0, "back": false}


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


# ------------------------------------------------------------------ nobody climbs through it
var _safe := Vector3.INF ## where he last stood firm
var _falls := -1.0


## Is p in one of the cuts with "back"? How deep under the edge it begins to count: any.
func _within(p: Vector3, more := 0.0) -> bool:
	for q: Dictionary in d.cuts:
		if not q.get("back", false):
			continue
		var a := Vector2(q.a[0], q.a[1])
		var b := Vector2(q.b[0], q.b[1])
		var at := Vector2(p.x, p.z)
		if Geometry2D.get_closest_point_to_segment(at, a, b).distance_to(at) < float(q.wide) * 0.5 + more:
			return true
	return false


## Who comes here is put back on the edge (for tools/check.sh shut).
func swallows(p: Vector3) -> bool:
	return _within(p, -1.5)


func rock_holds(p: Vector3) -> int:
	return -1 if _within(p, 1.6) else 0


func tick(dt: float) -> void:
	var h := lv.hero
	if _falls >= 0.0:
		_falls += dt
		if _falls > 0.35:
			_falls = -1.0
			if _within(h.position, 2.0): # somebody else may have set him down elsewhere meanwhile (a lamp, a scene, a test): then he stays there
				lv.stand_at(_safe)
				h.mover.vel = Vector3.ZERO
			lv.hud.fade_to(0.0, 0.5)
		return
	if h.mover.grounded() and not _within(h.position, 1.0):
		_safe = h.position
	elif _safe != Vector3.INF and _within(h.position) and h.position.y < _safe.y - 5.0:
		_falls = 0.0
		lv.hud.fade_to(1.0, 0.3)


func again() -> void:
	_falls = -1.0
	_safe = Vector3.INF
