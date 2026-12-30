class_name SliceCarved
extends RefCounted
## Stone, wood, bronze, rope and cloth for the things of chapter 4, all in one hand: turned pillars with temple
## mouldings, wind wheels, trunks. Stone wears the temples' own shader: corner red = shade, corner green = gold leaf.

static var _mats := {}


static func stone(lv: SliceLevel, old := false) -> Material:
	var key := "stone%s" % old
	if not _mats.has(key):
		_mats[key] = StandardMaterial3D.new()
	return lv.buildings._stone(lv, _mats[key], SliceBuildings.GRANITE_OLD if old else SliceBuildings.GRANITE)


static func wood(c := Color(0.52, 0.38, 0.25)) -> Material:
	var key := "wood%s" % c
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://slice/assets/env/dead_tree_trunk/textures/dead_tree_trunk_diff_1k.jpg")
		m.albedo_color = c * 1.9
		m.uv1_triplanar = true
		m.uv1_scale = Vector3(0.9, 0.9, 0.9)
		m.roughness = 0.9
		_mats[key] = m
	return _mats[key]


static func bronze(shine := 0.0) -> Material:
	var key := "bronze%.1f" % shine
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.74, 0.48, 0.19)
		m.metallic = 0.75
		m.roughness = 0.38
		m.emission_enabled = shine > 0.0
		m.emission = Color(1.0, 0.5, 0.14) * shine
		_mats[key] = m
	return _mats[key]


const CLOTH := """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 a : source_color = vec3(0.80, 0.36, 0.08);
uniform vec3 b : source_color = vec3(0.86, 0.74, 0.50);
uniform float full = 0.0;
uniform float belly = 0.3;
varying float fold;
void vertex() {
	float s = sin(UV.x * 3.1416) * sin(UV.y * 3.1416);
	fold = sin(TIME * (2.0 + full * 7.0) + UV.y * 9.0 + UV.x * 4.0 + MODEL_MATRIX[3].x) * (0.3 + 0.7 * UV.x);
	VERTEX += NORMAL * (s * belly * (0.25 + full) + fold * 0.035);
}
void fragment() {
	float band = smoothstep(0.47, 0.5, abs(fract(UV.y * 3.0) - 0.5) * 1.35);
	float hem = step(0.93, UV.x) + step(UV.y, 0.05) + step(0.95, UV.y);
	vec3 c = mix(a, b, clamp(band, 0.0, 1.0));
	c = mix(c, vec3(0.45, 0.07, 0.04), clamp(hem, 0.0, 1.0));
	float weave = 0.93 + 0.07 * sin(UV.x * 210.0) * sin(UV.y * 260.0);
	ALBEDO = c * weave * (0.92 + 0.10 * fold);
	BACKLIGHT = ALBEDO * 0.55;
	ROUGHNESS = 0.95;
	SPECULAR = 0.1;
}
"""


static func cloth(belly := 0.3) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SliceWind._shader(CLOTH)
	m.set_shader_parameter("belly", belly)
	return m


static func put(on: Node3D, mesh: Mesh, m: Material, at := Vector3.ZERO, turn := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = m
	n.position = at
	n.rotation = turn
	n.set_meta("dressed", true)
	on.add_child(n)
	return n


## A shape turned (or cut) round an upright line. rows: [radius, height, gold 0..1]; sides 8 is a temple pillar, 4 a
## square foot, 40 a round one. Edges stay sharp. A ledge throws its shade on what is under it.
static func turned(rows: Array, sides := 8) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var off := PI / sides
	var long := 1.0 / cos(PI / sides) if sides <= 8 else 1.0 # measured to the flat side
	for i in rows.size() - 1:
		var a: Array = rows[i]
		var b: Array = rows[i + 1]
		var under := 0.62 if i + 2 < rows.size() and float(rows[i + 2][0]) > float(b[0]) + 0.05 or float(a[0]) > float(b[0]) + 0.05 else 1.0
		for s in sides:
			var u := [off + TAU * s / sides, off + TAU * (s + 1) / sides]
			var p := []
			for q in [[a, 0], [a, 1], [b, 1], [b, 0]]:
				var r: float = float(q[0][0]) * long
				p.append(Vector3(sin(u[q[1]]) * r, q[0][1], cos(u[q[1]]) * r))
			var n: Vector3 = (p[2] - p[0]).cross(p[1] - p[0])
			if n.length() < 0.00001:
				n = (p[3] - p[0]).cross(p[2] - p[0])
			n = n.normalized()
			var mid := Vector3(sin((u[0] + u[1]) * 0.5), 0, cos((u[0] + u[1]) * 0.5))
			var smooth: bool = sides > 12
			for t in ([0, 1, 2, 0, 2, 3]):
				st.set_normal((n + (Vector3(p[t].x, 0, p[t].z).normalized() - mid) * (1.0 if absf(n.y) < 0.9 else 0.0)).normalized() if smooth else n)
				var low: bool = t < 2
				st.set_color(Color(1.0 if not low else under, float(a[2]) if a.size() > 2 else 0.0, 0.0))
				st.set_uv(Vector2(float(s) / sides, p[t].y))
				st.add_vertex(p[t])
	return st.commit()


## A foot with mouldings, as every shrine at Hampi stands on: r half its width, high all of it.
static func foot(r: float, high: float, sides := 4) -> ArrayMesh:
	var h := high
	return turned([[r * 1.0, -1.5], [r * 1.0, h * 0.16], [r * 0.94, h * 0.18], [r * 0.90, h * 0.30], [r * 0.96, h * 0.36], [r * 0.96, h * 0.42], [r * 0.84, h * 0.46], [r * 0.84, h * 0.68],
		[r * 0.93, h * 0.74], [r * 0.99, h * 0.82, 0.0], [r * 0.99, h * 0.90], [r * 0.92, h * 0.95], [r * 0.92, h], [0.0, h]], sides)


static func rod(a: float, high: float, b := -1.0, sides := 12) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.bottom_radius = a
	m.top_radius = b if b >= 0.0 else a
	m.height = high
	m.radial_segments = sides
	m.rings = 1
	return m


static func box(x: float, y: float, z: float) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = Vector3(x, y, z)
	return m


## A wheel of eight spokes in its rim, like the wheel of the Law; it lies in the x-y plane, its front along +z.
static func wheel(r: float) -> Node3D:
	var n := Node3D.new()
	var rim := TorusMesh.new()
	rim.outer_radius = r
	rim.inner_radius = r - 0.16
	rim.rings = 40
	rim.ring_segments = 6
	put(n, rim, wood(), Vector3.ZERO, Vector3(PI / 2, 0, 0))
	var small := TorusMesh.new()
	small.outer_radius = r * 0.36
	small.inner_radius = r * 0.36 - 0.1
	small.rings = 28
	small.ring_segments = 6
	put(n, small, bronze(), Vector3(0, 0, 0.03), Vector3(PI / 2, 0, 0))
	put(n, turned([[0.0, -0.32], [r * 0.09, -0.32], [r * 0.13, -0.2], [r * 0.13, 0.08], [r * 0.10, 0.16], [r * 0.05, 0.26], [0.0, 0.34]], 16), bronze(), Vector3.ZERO, Vector3(PI / 2, 0, 0))
	var sails: Array[ShaderMaterial] = []
	for i in 8:
		var a := Node3D.new()
		a.rotation.z = TAU * i / 8.0
		n.add_child(a)
		put(a, rod(0.075, r, 0.05, 8), wood(), Vector3(0, r * 0.5, 0))
		put(a, turned([[0.0, -0.1], [0.10, -0.06], [0.12, 0.04], [0.05, 0.16], [0.0, 0.24]], 10), bronze(), Vector3(0, r + 0.02, 0))
		var c := cloth(0.42)
		if i % 2:
			c.set_shader_parameter("a", Color(0.86, 0.74, 0.50))
			c.set_shader_parameter("b", Color(0.80, 0.36, 0.08))
		put(a, _sail(r), c, Vector3(0, 0, 0.05))
		sails.append(c)
	n.set_meta("sails", sails)
	return n


## One sail between two spokes: a three-cornered cloth, slack at its free edge.
static func _sail(r: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 7
	for j in N + 1:
		var v := float(j) / N
		for i in N + 1:
			var u := float(i) / N
			var y := lerpf(r * 0.38, r * 0.93, v)
			var a := lerpf(0.0, TAU / 8.0 * 0.80, u) * lerpf(0.55, 1.0, v)
			st.set_uv(Vector2(u, v))
			st.set_normal(Vector3.BACK)
			st.add_vertex(Vector3(sin(a) * y, cos(a) * y, 0.34 * u * v))
	for j in N:
		for i in N:
			var k := j * (N + 1) + i
			for x in [k, k + 1, k + N + 1, k + 1, k + N + 2, k + N + 1]:
				st.add_index(x)
	return st.commit()


## A rope between two points; stretch it with lay_rope when one of them moves.
static func rope(on: Node, r := 0.045) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = rod(r, 1.0, r, 7)
	n.material_override = wood(Color(0.62, 0.50, 0.32))
	n.top_level = true
	n.set_meta("dressed", true)
	on.add_child(n)
	return n


static func lay_rope(n: Node3D, a: Vector3, b: Vector3) -> void:
	var v := b - a
	var l := maxf(v.length(), 0.01)
	var y := v / l
	var x := y.cross(Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.BACK).normalized()
	n.global_transform = Transform3D(Basis(x, y * l, x.cross(y)), (a + b) * 0.5)


## A felled trunk along +z, its bark on, rings on its cut ends, stumps of boughs. The middle of its first end is at 0.
static func trunk(long: float, r: float, seed_ := 1) -> Node3D:
	var n := Node3D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const A := 16
	var rows := int(long / 0.8) + 1
	var lumps := []
	for i in A:
		lumps.append(rng.randf_range(0.92, 1.08))
	for j in rows + 1:
		var z := long * j / rows
		var w := r * lerpf(1.06, 0.92, float(j) / rows) * rng.randf_range(0.97, 1.03)
		for i in A + 1:
			var a := TAU * i / A
			var q: float = w * lumps[i % A]
			st.set_uv(Vector2(3.0 * i / A, z / (TAU * r) * 3.0))
			st.add_vertex(Vector3(cos(a) * q, sin(a) * q, z))
	for j in rows:
		for i in A:
			var k := j * (A + 1) + i
			for x in [k, k + 1, k + A + 1, k + 1, k + A + 2, k + A + 1]:
				st.add_index(x)
	st.generate_normals()
	st.generate_tangents()
	var bark := StandardMaterial3D.new()
	bark.albedo_texture = load("res://slice/assets/env/lite/jacaranda_jacaranda_tree_trunk_diff_1k.jpg")
	bark.albedo_color = Color(1.15, 0.98, 0.82)
	bark.roughness = 0.95
	bark.cull_mode = BaseMaterial3D.CULL_DISABLED
	put(n, st.commit(), bark)
	for e in [[0.0, 1.04], [long, 0.92]]:
		var cut := put(n, rod(r * e[1], 0.06, r * e[1], 20), wood(Color(0.72, 0.54, 0.34)), Vector3(0, 0, e[0]), Vector3(PI / 2, 0, 0))
		put(cut, rod(r * e[1] * 0.55, 0.08, r * e[1] * 0.55, 18), wood(Color(0.50, 0.34, 0.20)))
		put(cut, rod(r * e[1] * 0.28, 0.10, r * e[1] * 0.28, 14), wood(Color(0.66, 0.48, 0.30)))
	for i in int(long / 3.2):
		var a := rng.randf_range(0.15, PI - 0.15) + (PI if i % 2 else 0.0)
		var z := rng.randf_range(1.0, long - 1.0)
		put(n, rod(r * 0.24, r * 0.7, r * 0.16, 8), bark, Vector3(cos(a) * r, sin(a) * r, z), Vector3(0, 0, a - PI / 2))
	return n
