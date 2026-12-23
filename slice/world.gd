class_name SliceWorld
extends RefCounted
## The solid shape of the level: ground, trees and ruins, and the questions
## everyone asks about it ("what is under me?", "what am I touching?").
## Nothing here is an invisible wall. The land is a great table of rock with a
## river all round it; the current turns swimmers back in midstream.

const X0 := -92
const Z0 := -76
const W := 184
const H := 272
const WATER := -8.0
const BED := -12.5
const RIM_C := Vector2(0, 58)
const RIM_HALF := Vector2(46, 84)
const RIVER_W := 34.0
const STEEP := 1.2 ## rise per metre above which ground is climbed, not walked
const LIMB_FLAT := 0.42 ## limbs leaning flatter than this are walked along
const CELL := 4.0

## Rock tables: x, z, radius, height. Overlapping ones make terraces.
const MESAS := [
	[20.0, 13.0, 8.0, 5.0], [22.0, 11.0, 4.0, 3.5],
	[-21.0, 19.0, 7.0, 4.5], [-23.0, 17.0, 3.8, 4.0],
	[25.0, 41.0, 9.0, 6.0], [27.0, 43.0, 5.0, 5.0],
	[-23.0, 57.0, 10.0, 6.5], [-25.0, 59.0, 6.0, 4.5], [-26.0, 60.0, 3.0, 4.0],
	[25.0, 79.0, 8.0, 5.0], [-21.0, 90.0, 6.0, 5.0],
	[24.0, 113.0, 8.0, 6.0], [26.0, 115.0, 4.0, 5.0], [-31.0, 113.0, 7.0, 4.5],
	[29.0, -5.0, 7.0, 4.0], [-30.0, -5.0, 8.0, 6.0],
]


## One straight piece of trunk or branch.
class Limb:
	var a: Vector3
	var b: Vector3
	var ra: float
	var rb: float
	var dir: Vector3
	var length: float
	var prev: Limb
	var nexts: Array[Limb] = []

	func steep() -> bool:
		return dir.y > LIMB_FLAT

	func at(t: float) -> Vector3:
		return a + dir * t

	func r(t: float) -> float:
		return lerpf(ra, rb, clampf(t / length, 0, 1))


class Box:
	var c: Vector2
	var h: Vector2 ## half size
	var yaw: float
	var y0: float
	var y1: float

	func local(p: Vector3) -> Vector2:
		return (Vector2(p.x, p.z) - c).rotated(yaw)

	func world_dir(v: Vector2) -> Vector3:
		var w := v.rotated(-yaw)
		return Vector3(w.x, 0, w.y)

	func world(v: Vector2, y: float) -> Vector3:
		var w := c + v.rotated(-yaw)
		return Vector3(w.x, y, w.y)


var heights := PackedFloat32Array()
var limbs := {} ## cell -> Array[Limb]
var boxes: Array[Box] = []
var trail: Callable ## signed distance to the trail (negative on it)
var ring_c := Vector2.ZERO ## Vikata's ring of smoke, only during his fight
var ring_r := 0.0
var _noise := FastNoiseLite.new()
var _roll := FastNoiseLite.new()
var _edge := FastNoiseLite.new()


func _init(trail_dist: Callable) -> void:
	trail = trail_dist
	_noise.seed = 11
	_noise.frequency = 0.08
	_roll.seed = 4
	_roll.frequency = 0.025
	_roll.fractal_octaves = 4
	_edge.seed = 9
	_edge.frequency = 0.09
	heights.resize((W + 1) * (H + 1))
	for j in H + 1:
		for i in W + 1:
			heights[j * (W + 1) + i] = _shape(X0 + i, Z0 + j)
	for f in SliceBuildings.footings():
		_level_off(f)


## Distance past the edge of the land: negative inside, positive over the river.
func rim(x: float, z: float) -> float:
	var q := (Vector2(x, z) - RIM_C).abs() - RIM_HALF + Vector2(30, 30)
	return q.max(Vector2.ZERO).length() + minf(maxf(q.x, q.y), 0.0) - 30.0 + _edge.get_noise_2d(x * 0.6, z * 0.6) * 5.0


func _shape(x: float, z: float) -> float:
	var e := rim(x, z)
	var roll := _roll.get_noise_2d(x, z) * 0.5 + 0.5
	if e > 4.0:
		if e < RIVER_W - 1.0:
			return BED
		return lerpf(BED, 7.0 + roll * 7.0, smoothstep(RIVER_W, RIVER_W + 7.0, e))
	var d: float = trail.call(Vector2(x, z))
	var y := _noise.get_noise_2d(x, z) * 0.12 + roll * 3.0 * smoothstep(1.0, 14.0, d)
	var rough := _edge.get_noise_2d(x, z) * 2.2
	for m in MESAS:
		var q: float = Vector2(x - m[0], z - m[1]).length() - m[2] + rough
		if q < 0.7:
			y += m[3] * (1.0 - smoothstep(-0.7, 0.7, q))
	if e > -1.0:
		y = lerpf(y, BED, smoothstep(-1.0, 3.0, e))
	return y


## Levels the ground where a building stands, easing back over three metres.
func _level_off(f: Array) -> void:
	var c := Vector2(f[0], f[1])
	var y := height(c.x, c.y)
	var reach := ceili(Vector2(f[2], f[3]).length()) + 3
	for j in range(int(c.y) - reach - Z0, int(c.y) + reach - Z0 + 1):
		for i in range(int(c.x) - reach - X0, int(c.x) + reach - X0 + 1):
			var q := (Vector2(X0 + i, Z0 + j) - c).rotated(f[4]).abs() - Vector2(f[2], f[3])
			var d := q.max(Vector2.ZERO).length()
			var k := j * (W + 1) + i
			heights[k] = lerpf(y, heights[k], smoothstep(0.0, 3.0, d))


# ------------------------------------------------------------------ ground
func height(x: float, z: float) -> float:
	## Exactly the drawn ground: the same two triangles per square metre.
	var gx := clampf(x - X0, 0.0, W - 0.001)
	var gz := clampf(z - Z0, 0.0, H - 0.001)
	var i := int(gx)
	var j := int(gz)
	var fx := gx - i
	var fz := gz - j
	var k := j * (W + 1) + i
	var h0 := heights[k]
	var h2 := heights[k + W + 2]
	if fx >= fz:
		var h1 := heights[k + 1]
		return h0 + (h1 - h0) * fx + (h2 - h1) * fz
	var h3 := heights[k + W + 1]
	return h0 + (h3 - h0) * fz + (h2 - h3) * fx


func grad(x: float, z: float) -> Vector2:
	const D := 0.45
	return Vector2(height(x + D, z) - height(x - D, z), height(x, z + D) - height(x, z - D)) / (2.0 * D)


func over_river(x: float, z: float) -> bool:
	return height(x, z) < WATER - 0.9


# ------------------------------------------------------------------ building
func add_limb(a: Vector3, b: Vector3, ra: float, rb: float, prev: Limb = null) -> Limb:
	var l := Limb.new()
	l.a = a
	l.b = b
	l.ra = ra
	l.rb = rb
	l.length = maxf(a.distance_to(b), 0.01)
	l.dir = (b - a) / l.length
	l.prev = prev
	if prev:
		prev.nexts.append(l)
	var m := maxf(ra, rb) + 0.9
	for i in range(floori((minf(a.x, b.x) - m) / CELL), floori((maxf(a.x, b.x) + m) / CELL) + 1):
		for j in range(floori((minf(a.z, b.z) - m) / CELL), floori((maxf(a.z, b.z) + m) / CELL) + 1):
			var k := Vector2i(i, j)
			if not limbs.has(k):
				limbs[k] = []
			limbs[k].append(l)
	return l


## A whole tree from local points: [x, y, z, radius, index of the piece below].
func add_tree(pts: Array, xf: Transform3D, scale_v: float) -> void:
	var made: Array[Limb] = []
	made.resize(pts.size())
	for i in pts.size():
		var p: Array = pts[i]
		if p[4] < 0:
			continue
		var from: Array = pts[p[4]]
		made[i] = add_limb(xf * Vector3(from[0], from[1], from[2]), xf * Vector3(p[0], p[1], p[2]), from[3] * scale_v, p[3] * scale_v, made[p[4]])


func add_box(c: Vector2, half: Vector2, yaw: float, y0: float, y1: float) -> Box:
	var b := Box.new()
	b.c = c
	b.h = half
	b.yaw = yaw
	b.y0 = y0
	b.y1 = y1
	boxes.append(b)
	return b


func near_limbs(p: Vector3) -> Array:
	return limbs.get(Vector2i(floori(p.x / CELL), floori(p.z / CELL)), [])


# ------------------------------------------------------------------ questions
## Highest surface at p that is no more than `up` above it.
func floor_at(p: Vector3, up: float, trees := true) -> Dictionary:
	var top := p.y + up
	var out := {"y": height(p.x, p.z), "kind": "land", "limb": null}
	for b in boxes:
		if b.y1 > top or b.y1 <= out.y:
			continue
		var q := b.local(p).abs()
		if q.x <= b.h.x + 0.12 and q.y <= b.h.y + 0.12:
			out = {"y": b.y1, "kind": "box", "limb": null}
	if not trees:
		return out
	for l: Limb in near_limbs(p):
		if l.steep():
			# the broken-off top of a branch is a perch
			if l.nexts.is_empty() and l.b.y <= top and l.b.y > out.y and Vector2(p.x - l.b.x, p.z - l.b.z).length() < maxf(l.rb, 0.42):
				out = {"y": l.b.y, "kind": "perch", "limb": l}
			continue
		var ab := Vector2(l.b.x - l.a.x, l.b.z - l.a.z)
		var t := clampf(Vector2(p.x - l.a.x, p.z - l.a.z).dot(ab) / maxf(ab.length_squared(), 0.0001), 0, 1)
		var c := l.a.lerp(l.b, t)
		var r := lerpf(l.ra, l.rb, t)
		if r < 0.09:
			continue
		var y := c.y + r * 0.95
		if y <= top and y > out.y and Vector2(p.x - c.x, p.z - c.z).length() < maxf(r, 0.42):
			out = {"y": y, "kind": "limb", "limb": l}
	return out


## Pushes a standing body out of trunks and walls.
## Returns {p, n, limb, box}: n is zero when nothing was touched.
func collide(p: Vector3, radius: float, skip: Limb = null) -> Dictionary:
	var out := {"p": p, "n": Vector3.ZERO, "limb": null, "box": null}
	var deepest := 0.0
	for l: Limb in near_limbs(p):
		if not l.steep() or l == skip or maxf(l.ra, l.rb) < 0.08:
			continue
		var y := p.y + 0.8
		if y < l.a.y - (1.2 if l.prev == null else 0.05) or y > l.b.y + 0.05:
			continue
		var t := clampf((y - l.a.y) / maxf(l.b.y - l.a.y, 0.01), 0, 1)
		var c := l.a.lerp(l.b, t)
		var v := Vector3(out.p.x - c.x, 0, out.p.z - c.z)
		var need := lerpf(l.ra, l.rb, t) + radius
		var dist := v.length()
		if dist < need:
			var n := v / dist if dist > 0.001 else Vector3(-0.7071, 0, -0.7071)
			out.p += n * (need - dist)
			if need - dist > deepest:
				deepest = need - dist
				out.n = n
				out.limb = l
	for b in boxes:
		if out.p.y > b.y1 - 0.55 or out.p.y + 1.5 < b.y0:
			continue
		var q := b.local(out.p)
		var over := b.h + Vector2(radius, radius) - q.abs()
		if over.x > 0.0 and over.y > 0.0:
			var push := Vector2(signf(q.x) if q.x != 0.0 else 1.0, 0) if over.x < over.y else Vector2(0, signf(q.y) if q.y != 0.0 else 1.0)
			var n := b.world_dir(push)
			out.p += n * minf(over.x, over.y)
			out.n = n
			out.box = b
			out.limb = null
	return out


func in_ring(p: Vector3, r: float) -> Vector3:
	if ring_r <= 0.0:
		return p
	var v := Vector2(p.x, p.z) - ring_c
	if v.length() > ring_r - r:
		v = v.normalized() * (ring_r - r)
	return Vector3(ring_c.x + v.x, p.y, ring_c.y + v.y)


## Moves a walking rakshasa: round trunks and walls, along the foot of cliffs.
## "inside": he belongs to the smoke ring's fight. Returns {p, blocked}.
func walk(from: Vector3, to: Vector3, radius: float, inside := false) -> Dictionary:
	var step := Vector3(to.x - from.x, 0, to.z - from.z)
	var blocked := false
	if step.length_squared() > 0.0000001:
		# look far enough ahead that nobody stops with a foot in the cliff
		var ahead := from + step.normalized() * maxf(step.length(), radius)
		var g := grad(ahead.x, ahead.z)
		if g.length() > STEEP and absf(g.dot(Vector2(step.x, step.z).normalized())) > 0.3:
			var side := Vector2(-g.y, g.x).normalized()
			var along := side * side.dot(Vector2(step.x, step.z))
			to = from + Vector3(along.x, 0, along.y)
			blocked = true
			var g2 := grad(to.x, to.z)
			if g2.length() > STEEP and height(to.x, to.z) - from.y > 0.5:
				to = from
	var c := collide(Vector3(to.x, from.y, to.z), radius)
	if c.n != Vector3.ZERO and step.dot(c.n) < 0.0:
		blocked = blocked or step.normalized().dot(c.n) < -0.8
	var p: Vector3 = in_ring(c.p, radius) if inside else out_of_ring(from, c.p, radius)
	return {"p": p, "blocked": blocked}


## Whoever stands outside the smoke cannot come in; whoever is caught inside
## without being part of the fight may still walk out.
func out_of_ring(from: Vector3, to: Vector3, r: float) -> Vector3:
	if ring_r <= 0.0 or Vector2(from.x, from.z).distance_to(ring_c) < ring_r:
		return to
	var v := Vector2(to.x, to.z) - ring_c
	if v.length() < ring_r + r:
		v = v.normalized() * (ring_r + r)
	return Vector3(ring_c.x + v.x, to.y, ring_c.y + v.y)


## Does anything solid stand at this point? Used by thrown and cast things.
func solid(p: Vector3) -> bool:
	if p.y < height(p.x, p.z):
		return true
	for b in boxes:
		if p.y < b.y1 and p.y > b.y0:
			var q := b.local(p).abs()
			if q.x < b.h.x and q.y < b.h.y:
				return true
	for l: Limb in near_limbs(p):
		if l.ra < 0.2:
			continue
		var t := clampf((p - l.a).dot(l.dir), 0, l.length)
		if p.distance_to(l.at(t)) < l.r(t):
			return true
	return false
