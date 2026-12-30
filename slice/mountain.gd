class_name SliceMountain
extends RefCounted
## Mountains as a kind of land: "mounts" and "climbs" in a level's file.
##   mounts: {"at": [x, z], "wide": metres from its middle to its foot, "high", "flat": radius of its top,
##            "step": height of one terrace (0: a smooth slope), "to": [x, z] makes a ridge from "at" to there}
##   climbs: {"way": [[x, z, height, half width], ...], "bank": metres in which the rock takes over beside it}
## A climb is a way cut into the mountain: on it the ground has exactly the height written down, and what stands
## beside it is whatever the mountain is there: a cliff above him, a drop below. Heights count from the plain.

const MOUNT := {"at": [0, 0], "to": [], "wide": 40.0, "high": 30.0, "flat": 6.0, "step": 6.0, "rough": 1.0}
const CLIMB := {"way": [], "bank": 2.5}
const WIDTH := 2.6


static func lay(w: SliceWorld) -> void:
	var mounts: Array = w.plan.d.mounts.map(func(m): return SlicePlan.filled(m, MOUNT))
	var climbs: Array = w.plan.d.climbs.map(func(c): return SlicePlan.filled(c, CLIMB))
	if mounts.is_empty() and climbs.is_empty():
		return
	var row := w.wide + 1
	for j in w.deep + 1:
		for i in row:
			var p := Vector2(w.x0 + i, w.z0 + j)
			var dry := 1.0 - smoothstep(-9.0, -3.0, w.country.wet(p.x, p.y)) # water keeps its bed
			if dry <= 0.0:
				continue
			var y := w.heights[j * row + i]
			var up := 0.0
			var down := 0.0
			for m: Dictionary in mounts:
				var r := _rise(w, m, p)
				up = maxf(up, r)
				down = minf(down, r)
			y += (up + down) * dry
			for c: Dictionary in climbs:
				var on := along(c.way, p)
				if on.x < float(c.bank) + 0.01:
					y = lerpf(on.y, y, smoothstep(0.0, float(c.bank), on.x))
			w.heights[j * row + i] = y


static func _rise(w: SliceWorld, m: Dictionary, p: Vector2) -> float:
	var a := Vector2(m.at[0], m.at[1])
	var near := a if m.to.is_empty() else Geometry2D.get_closest_point_to_segment(p, a, Vector2(m.to[0], m.to[1]))
	var rough := (w._edge.get_noise_2d(p.x * 0.5, p.y * 0.5) * 5.0 + w._edge.get_noise_2d(p.x * 1.6, p.y * 1.6) * 1.6) * float(m.rough)
	var far := p.distance_to(near) + rough
	if far >= float(m.wide):
		return 0.0
	var k := 1.0 - clampf((far - float(m.flat)) / maxf(float(m.wide) - float(m.flat), 1.0), 0.0, 1.0)
	if float(m.high) < 0.0: # a gorge or a shaft: the same downward, its bed is "flat" wide
		var pit := m.duplicate()
		pit.high = -float(m.high)
		pit.at = [0.0, 0.0]
		pit.to = []
		pit.rough = 0.0
		return -_rise(w, pit, Vector2(far, 0.0))
	var y := float(m.high) * k
	var step: float = m.step
	if step <= 0.0:
		return float(m.high) * smoothstep(0.0, 1.0, k)
	# Terraces: nearly level for more than half of their depth, then a face of rock up to the next.
	var n := floorf(y / step + 0.001)
	var f := y / step - n
	return minf((n + f * 0.12 + 0.88 * smoothstep(0.62, 0.86, f)) * step, m.high)


## Loose rock that no hand can hold: the level's "slick" places, and every mount that says "slick": true.
static func crumbles(lv: SliceLevel, p: Vector3) -> bool:
	for s: Dictionary in lv.plan.d.slick + lv.plan.d.mounts.filter(func(m): return m.get("slick", false)):
		var a := Vector2(s.at[0], s.at[1])
		var q := Vector2(p.x, p.z)
		var to: Array = s.get("to", [])
		var near := a if to.is_empty() else Geometry2D.get_closest_point_to_segment(q, a, Vector2(to[0], to[1]))
		if q.distance_to(near) < float(s.get("wide", 30.0)) + 1.0 and (s.get("until", []).is_empty() or not lv.story.holds(s.until)):
			return true
	return false


## Metres beside a way (negative or 0 on it), and how high it lies there.
static func along(way: Array, p: Vector2) -> Vector2:
	var best := Vector2(INF, 0.0)
	for i in way.size():
		var a: Array = way[i]
		var b: Array = way[mini(i + 1, way.size() - 1)]
		var pa := Vector2(a[0], a[1])
		var ab := Vector2(b[0], b[1]) - pa
		var k := clampf((p - pa).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
		var half := lerpf(float(a[3]) if a.size() > 3 else WIDTH, float(b[3]) if b.size() > 3 else WIDTH, k)
		var off := p.distance_to(pa + ab * k) - half
		if off < best.x:
			best = Vector2(off, lerpf(a[2], b[2], k))
	return best
