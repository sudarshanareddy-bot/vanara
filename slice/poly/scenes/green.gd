class_name PolyGreen
extends RefCounted
## Plants in flat planes for the scenes: palms, broad-leaved plants, ferns, bushes, grass.
## Each is one mesh with its colours in it; the wind is in the material.

static var _wind: ShaderMaterial


static func wind() -> ShaderMaterial: # one for all; the scene sets its clock `t`
	if _wind == null:
		_wind = ShaderMaterial.new()
		_wind.shader = Shader.new()
		_wind.shader.code = """shader_type spatial;
render_mode cull_disabled;
uniform float t = 0.0;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	float k = COLOR.a; // how far this point gives way
	float w = sin(t * 1.6 + o.x * 0.7 + o.z * 0.5 + VERTEX.x * 0.8) * 0.6 + sin(t * 2.7 + o.x * 1.9 + VERTEX.z * 1.3) * 0.4;
	VERTEX += vec3(0.10, 0.025, 0.05) * w * k * length(VERTEX) * 0.55;
}
void fragment() {
	ALBEDO = COLOR.rgb * COLOR.rgb;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	ROUGHNESS = 0.75; SPECULAR = 0.25;
	BACKLIGHT = COLOR.rgb * COLOR.rgb * 0.45; // the sun comes through a leaf
}"""
	return _wind


class Made: # gathers flat triangles with a colour and how much each point sways
	var st := SurfaceTool.new()
	var r := RandomNumberGenerator.new()

	func _init(s: int) -> void:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		r.seed = s

	func tri(a: Vector3, b: Vector3, c: Vector3, col: Color, sway := Vector3.ZERO) -> void:
		var n := (c - a).cross(b - a).normalized()
		var g := col.lightened(r.randf_range(0.0, 0.07)) if r.randf() < 0.5 else col.darkened(r.randf_range(0.0, 0.10))
		var p := [a, b, c]
		for k in 3:
			st.set_normal(n)
			g.a = sway[k]
			st.set_color(g)
			st.add_vertex(p[k])

	func tube(path: Array, wide: Array, col: Color, sway := 0.0, sides := 6) -> void:
		for i in path.size() - 1:
			var d: Vector3 = (path[i + 1] - path[i]).normalized()
			var u := d.cross(Vector3.RIGHT if absf(d.x) < 0.8 else Vector3.UP).normalized()
			var v := d.cross(u)
			for k in sides:
				var a := TAU * k / sides
				var b := TAU * (k + 1) / sides
				var e := u * cos(a) + v * sin(a)
				var f := u * cos(b) + v * sin(b)
				var s0: float = sway * i / path.size()
				var s1: float = sway * (i + 1) / path.size()
				tri(path[i] + e * wide[i], path[i] + f * wide[i], path[i + 1] + f * wide[i + 1], col, Vector3(s0, s0, s1))
				tri(path[i] + e * wide[i], path[i + 1] + f * wide[i + 1], path[i + 1] + e * wide[i + 1], col, Vector3(s0, s1, s1))

	## A leaf folded along its middle: from `at` towards `dir`, bending down by `fall`.
	func leaf(at: Vector3, dir: Vector3, long: float, wide: float, fall: float, col: Color, parts := 4, notch := 0.0, base := 0.0) -> void:
		dir = dir.normalized()
		var side := dir.cross(Vector3.UP).normalized()
		var mid := []
		var w := []
		var p := at
		var d := dir
		for i in parts + 1:
			mid.append(p)
			var u := float(i) / parts
			w.append(wide * sin(PI * minf(0.12 + u * 0.88, 1.0)) * (1.0 if i < parts else 0.0))
			d = (d + Vector3.DOWN * fall / parts).normalized()
			p += d * long / parts
		for i in parts:
			var up: Vector3 = side.cross(mid[i + 1] - mid[i]).normalized()
			var s0 := base + (1.0 - base) * i / parts
			var s1 := base + (1.0 - base) * (i + 1) / parts
			for s in [-1.0, 1.0]:
				var a: Vector3 = mid[i] + side * s * w[i] * (1.0 - notch) + up * w[i] * 0.35
				var b: Vector3 = mid[i + 1] + side * s * w[i + 1] + up * w[i + 1] * 0.35 - (mid[i + 1] - mid[i]) * notch * -0.25
				var c := col if s > 0.0 else col.darkened(0.12)
				tri(mid[i], a, b, c, Vector3(s0, s0, s1))
				tri(mid[i], b, mid[i + 1], c, Vector3(s0, s1, s1))

	func done() -> ArrayMesh:
		return st.commit()


static func palm(s: int, high := 6.0, lean := Vector3(1.2, 0, 0.3)) -> ArrayMesh:
	var m := Made.new(s)
	var path := []
	var wide := []
	for i in 11:
		var u := i / 10.0
		path.append(Vector3(0, high * u, 0) + lean * u * u)
		wide.append(lerpf(0.21, 0.10, u) + (0.05 if i == 0 else 0.0) + (0.018 if i % 2 else 0.0))
	m.tube(path, wide, Color(0.62, 0.50, 0.40), 0.05)
	var top: Vector3 = path[10]
	for k in 5:
		var a := TAU * k / 5.0
		var c := top + Vector3(cos(a) * 0.17, -0.16, sin(a) * 0.17)
		var q := [c + Vector3(0, 0.13, 0), c + Vector3(0.12, 0, 0), c + Vector3(0, 0, 0.12), c + Vector3(-0.12, 0, 0), c + Vector3(0, 0, -0.12), c - Vector3(0, 0.14, 0)]
		for i in 4:
			m.tri(q[0], q[1 + i], q[1 + (i + 1) % 4], Color(0.60, 0.42, 0.20), Vector3.ONE * 0.05)
			m.tri(q[5], q[1 + (i + 1) % 4], q[1 + i], Color(0.50, 0.33, 0.16), Vector3.ONE * 0.05)
	for k in 13:
		var a := TAU * k / 13.0 * 1.0 + m.r.randf_range(-0.15, 0.15)
		var rise := [0.95, 0.45, 0.10][k % 3] as float
		var d := Vector3(cos(a), rise, sin(a))
		_frond(m, top, d, m.r.randf_range(2.3, 2.9), [1.5, 1.7, 1.5][k % 3], [Color(0.45, 0.66, 0.22), Color(0.36, 0.58, 0.20), Color(0.52, 0.66, 0.24)][k % 3])
	return m.done()


## A palm frond: a rib with broad fingers on both sides.
static func _frond(m: Made, at: Vector3, dir: Vector3, long: float, fall: float, col: Color) -> void:
	dir = dir.normalized()
	var side := dir.cross(Vector3.UP).normalized()
	var p := at
	var d := dir
	var n := 9
	for i in n:
		var u := float(i) / n
		var q := p + d * long / n
		var up := side.cross(d).normalized()
		var l := long * 0.30 * sin(PI * (0.18 + 0.78 * u))
		for s in [-1.0, 1.0]:
			var tip: Vector3 = p + d * l * 0.75 + side * s * l - Vector3.UP * l * (0.25 + 0.5 * u) + up * 0.05
			var c := col if (i + (1 if s > 0 else 0)) % 2 else col.darkened(0.10)
			m.tri(p, tip, q, c, Vector3(u, u + 0.12, u + 0.1) * 0.55 + Vector3.ONE * 0.05)
		p = q
		d = (d + Vector3.DOWN * fall / n).normalized()


static func plant(s: int, leaves := 9, long := 0.9, wide := 0.17, col := Color(0.34, 0.58, 0.24)) -> ArrayMesh: # broad leaves from one root
	var m := Made.new(s)
	for k in leaves:
		var a := TAU * k / leaves * 1.618
		var rise := lerpf(2.2, 0.5, float(k) / leaves)
		var c := col.lerp(Color(0.62, 0.72, 0.28), 0.5 * (1.0 - float(k) / leaves))
		m.leaf(Vector3(cos(a), 0, sin(a)) * 0.04, Vector3(cos(a), rise, sin(a)), long * m.r.randf_range(0.8, 1.15), wide, 1.5, c, 5)
	return m.done()


static func fern(s: int) -> ArrayMesh:
	var m := Made.new(s)
	for k in 9:
		var a := TAU * k / 9.0 + m.r.randf_range(-0.2, 0.2)
		_frond(m, Vector3.ZERO, Vector3(cos(a), m.r.randf_range(0.9, 1.6), sin(a)), m.r.randf_range(0.6, 0.85), 2.1, Color(0.36, 0.60, 0.20).lerp(Color(0.55, 0.70, 0.26), m.r.randf()))
	return m.done()


static func grass(s: int, col := Color(0.50, 0.66, 0.26)) -> ArrayMesh:
	var m := Made.new(s)
	for k in 14:
		var a := m.r.randf() * TAU
		m.leaf(Vector3(cos(a), 0, sin(a)) * m.r.randf_range(0.0, 0.12), Vector3(cos(a), m.r.randf_range(2.0, 4.5), sin(a)), m.r.randf_range(0.28, 0.55), 0.020, 0.9, col.lerp(Color(0.70, 0.70, 0.32), m.r.randf() * 0.6), 3)
	return m.done()


static func bush(s: int, col := Color(0.25, 0.46, 0.17), flower := Color(0, 0, 0, 0)) -> ArrayMesh: # rounded heads of leaves, in clean planes
	var m := Made.new(s)
	var b := PolySkin._ball(1)
	for k in 10:
		var at := Vector3(m.r.randf_range(-0.60, 0.60), m.r.randf_range(0.18, 0.72), m.r.randf_range(-0.45, 0.45))
		at.y *= 1.0 - 0.5 * absf(at.x)
		var w := m.r.randf_range(0.20, 0.36)
		var pts := []
		for p: Vector3 in b[0]:
			pts.append(at + p * w * Vector3(1, 0.85, 1) * m.r.randf_range(0.86, 1.12))
		for i in range(0, b[1].size(), 3):
			var hi: float = (pts[b[1][i]].y - at.y) / w
			m.tri(pts[b[1][i]], pts[b[1][i + 1]], pts[b[1][i + 2]], col.lerp(Color(0.62, 0.74, 0.28), clampf(hi * 0.35 + 0.05, 0.0, 0.45)), Vector3.ONE * 0.35)
		if flower.a > 0.0:
			for q in 5:
				var d := Vector3(m.r.randfn(), absf(m.r.randfn()) + 0.2, m.r.randfn()).normalized()
				var c := at + d * w * 1.02
				var u := d.cross(Vector3.RIGHT).normalized()
				var v := d.cross(u)
				for i in 5:
					var a := TAU * i / 5.0
					m.tri(c + d * 0.03, c + (u * cos(a - 0.5) + v * sin(a - 0.5)) * 0.075, c + (u * cos(a + 0.5) + v * sin(a + 0.5)) * 0.075, flower, Vector3.ONE * 0.35)
	return m.done()
