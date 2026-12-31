class_name SliceBronze
extends RefCounted
## Bronze and cut stone for the extras of chapter 3: turned shapes (lamp pillars, wheels, bells), their materials, kerbs
## and walls of dressed blocks. Only shapes; what they do stands in the extras that use them.

const PILLAR := [[0.0, 0.0], [0.78, 0.0], [0.78, 0.22], [0.66, 0.30], [0.66, 0.42], [0.50, 0.50], [0.34, 0.62], [0.27, 0.80], [0.31, 0.92], [0.24, 1.02], [0.21, 1.70], [0.30, 1.78], [0.30, 1.88], [0.20, 1.96],
	[0.18, 2.62], [0.28, 2.70], [0.28, 2.80], [0.18, 2.88], [0.16, 3.42], [0.24, 3.48], [0.34, 3.62], [0.22, 3.74], [0.12, 3.86], [0.16, 3.98], [0.05, 4.22], [0.0, 4.42]]
const BELL := [[0.0, 1.0], [0.16, 1.0], [0.30, 0.90], [0.36, 0.66], [0.40, 0.36], [0.52, 0.10], [0.60, 0.0], [0.54, 0.0], [0.42, 0.14], [0.0, 0.5]]
const HEART := [[0.0, 0.0], [0.62, 0.0], [0.62, 0.16], [0.40, 0.26], [0.30, 0.50], [0.30, 0.78], [0.46, 0.92], [0.60, 1.10], [0.52, 1.30], [0.34, 1.46], [0.16, 1.58], [0.10, 1.74], [0.0, 1.90]]
const ROCK := "granite/rock_boulder_dry_diff_1k.jpg"
const BUMPS := "granite/rock_boulder_dry_nor_gl_1k.jpg"

static var _turned := {}
static var _stones := {}


## A shape turned on a wheel: points [radius, height] from the bottom to the top.
static func turned(line: Array, sides := 20) -> ArrayMesh:
	var key := [line.hash(), sides]
	if _turned.has(key):
		return _turned[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in line.size() - 1:
		var a := Vector2(line[i][0], line[i][1])
		var b := Vector2(line[i + 1][0], line[i + 1][1])
		var n2 := (b - a).orthogonal().normalized() * -1.0
		for s in sides:
			var u := TAU * s / sides
			var v := TAU * (s + 1) / sides
			var p := [_on(a, u), _on(b, u), _on(b, v), _on(a, v)]
			var n := [_on(n2, u), _on(n2, u), _on(n2, v), _on(n2, v)]
			for k in [0, 1, 2, 0, 2, 3]:
				st.set_normal(n[k])
				st.add_vertex(p[k])
	var m := st.commit()
	_turned[key] = m
	return m


static func _on(q: Vector2, turn: float) -> Vector3:
	return Vector3(q.x * cos(turn), q.y, q.x * sin(turn))


## Old bronze: brown and green where nobody touches it, bright on the edges. Each owner has his own, because it glows.
static func bronze(dark := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.80, 0.50, 0.20).darkened(dark)
	m.metallic = 0.85
	m.roughness = 0.34
	m.roughness_texture = SliceArena._smoke()
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * 0.7
	m.rim_enabled = true
	m.rim = 0.35
	m.emission_enabled = true
	m.emission = Color(0.55, 0.32, 0.10)
	m.emission_energy_multiplier = 0.10 # storm light alone leaves metal black
	return m


static func stone(lv: SliceLevel, tint := Color(0.86, 0.80, 0.72), wet := 0.5) -> Material:
	var key := [tint, wet]
	if _stones.has(key):
		return _stones[key]
	var m := StandardMaterial3D.new()
	m.albedo_texture = lv._tex(ROCK)
	m.albedo_color = tint
	m.normal_enabled = true
	m.normal_texture = lv._tex(BUMPS)
	m.normal_scale = 0.8
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * 0.33
	m.roughness = lerpf(0.95, 0.45, wet)
	m.vertex_color_use_as_albedo = true
	_stones[key] = SliceVeil.through(m) # what is built of it opens before him, too
	return _stones[key]


## One dressed block with bevelled edges, added to a SurfaceTool: middle, half size, turn round y, its own shade.
static func block(st: SurfaceTool, c: Vector3, h: Vector3, yaw: float, shade := 1.0, bevel := 0.045) -> void:
	var b := Basis(Vector3.UP, yaw)
	var e := minf(bevel, minf(h.x, minf(h.y, h.z)) * 0.6)
	var col := Color(shade, shade, shade)
	for axis in 3:
		for s in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[axis] = s
			var u := Vector3.ZERO
			u[(axis + 1) % 3] = 1.0
			var v := n.cross(u)
			var hu: float = h[(axis + 1) % 3]
			var hv := absf(v.dot(h))
			var face := func(du: float, dv: float, dn: float) -> Vector3:
				return c + b * (n * (h[axis] - dn) + u * du + v * dv)
			_quad(st, face.call(-hu + e, -hv + e, 0.0), face.call(hu - e, -hv + e, 0.0), face.call(hu - e, hv - e, 0.0), face.call(-hu + e, hv - e, 0.0), b * n, col)
			for q in [[1, 0], [0, 1], [-1, 0], [0, -1]]: # the bevel on each side, half of it from either face
				var o := Vector2(q[0], q[1])
				var t := Vector2(-o.y, o.x)
				var hh := Vector2(hu, hv)
				var o1 := o * (hh - Vector2(e, e))
				var o2 := o * (hh - Vector2(e, e) * 0.5)
				var t1 := t * (hh - Vector2(e, e))
				var way: Vector3 = b * (n + u * o.x * 0.7 + v * o.y * 0.7).normalized()
				_quad(st, face.call(o1.x - t1.x, o1.y - t1.y, 0.0), face.call(o2.x - t1.x, o2.y - t1.y, e * 0.5), face.call(o2.x + t1.x, o2.y + t1.y, e * 0.5), face.call(o1.x + t1.x, o1.y + t1.y, 0.0), way, col * 1.12)


static func _quad(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, n: Vector3, c: Color) -> void:
	var turn := (p1 - p0).cross(p2 - p0).dot(n) > 0.0
	for k in ([0, 2, 1, 0, 3, 2] if turn else [0, 1, 2, 0, 2, 3]):
		st.set_normal(n)
		st.set_color(c)
		st.set_uv(Vector2.ZERO)
		st.set_tangent(Plane(Vector3.UP, 1.0))
		st.add_vertex([p0, p1, p2, p3][k])


## A wall of dressed blocks from a to b, y0 to y1, `deep` thick, with a coping that stands out. Its solid box is made too.
static func wall(lv: SliceLevel, on: Node3D, a: Vector2, b: Vector2, y0: float, y1: float, deep := 1.2, coping := true, broken := 0.0) -> SliceWorld.Box:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var way := (b - a).normalized()
	var long := a.distance_to(b)
	var yaw := atan2(-way.y, way.x)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([a, b, y0])
	var rows := maxi(1, roundi((y1 - y0) / 0.62))
	var high := (y1 - y0) / rows
	for r in rows:
		var x := 0.0
		var y := y0 + (r + 0.5) * high
		while x < long - 0.01:
			var w := minf(rng.randf_range(0.9, 1.7), long - x)
			if long - x - w < 0.5:
				w = long - x
			if broken > 0.0 and r >= rows - 3 and rng.randf() < broken * (r - rows + 4) / 3.0:
				x += w
				continue
			var m := a + way * (x + w * 0.5)
			block(st, Vector3(m.x, y, m.y), Vector3(w * 0.5 - 0.008, high * 0.5 - 0.006, deep * 0.5 + rng.randf_range(-0.03, 0.03)), yaw, rng.randf_range(0.74, 1.05))
			x += w
	if coping and broken <= 0.0:
		var n := maxi(1, roundi(long / 1.9))
		for i in n:
			var m := a + way * (long * (i + 0.5) / n)
			block(st, Vector3(m.x, y1 + 0.13, m.y), Vector3(long / n * 0.5 - 0.01, 0.15, deep * 0.5 + 0.2), yaw, rng.randf_range(0.85, 1.05), 0.07)
			block(st, Vector3(m.x, y1 + 0.42, m.y), Vector3(long / n * 0.28, 0.17, deep * 0.36), yaw, rng.randf_range(0.8, 1.0), 0.12)
	var n2 := MeshInstance3D.new()
	n2.mesh = st.commit()
	n2.material_override = stone(lv)
	on.add_child(n2)
	n2.global_transform = Transform3D.IDENTITY
	var c := (a + b) * 0.5
	return lv.world.add_box(c, Vector2(long * 0.5, deep * 0.5), yaw, y0 - 1.0, y1 + (0.28 if coping and broken <= 0.0 else 0.0))
