class_name SliceGoods
extends RefCounted
## Small models of everything that can be gathered, and the weapons that are
## made from it. All built here from simple turned shapes, so that an artist
## can later swap any of them for a real model.

static var _mats := {}


static func mat(key: String, col: Color, rough := 0.8, metal := 0.0) -> StandardMaterial3D:
	if not _mats.has(key):
		_mats[key] = SliceArsenal._mat(col, rough, metal)
	return _mats[key]


static func _turn(root: Node3D, outline: Array, m: Material, sides := 10, flat := 1.0) -> MeshInstance3D:
	return SliceArsenal._lathe(root, outline, m, sides, flat)


## Points of a rounded body: radius r, height h, fat below or above the middle.
static func _egg(r: float, h: float, low := 1.0) -> Array:
	var out := []
	for i in 9:
		var k := i / 8.0
		out.append([r * pow(sin(PI * pow(k, low)), 0.62) if i > 0 and i < 8 else 0.0, h * (0.5 - 0.5 * cos(PI * k))])
	return out


## Something to lie on the ground, with its middle near 0.
static func make(id: String) -> Node3D:
	var root := Node3D.new()
	match id:
		"mango":
			var m := _turn(root, _egg(0.13, 0.3, 0.8), mat("mango", Color(0.95, 0.5, 0.06), 0.42), 14, 0.82)
			m.position.y = -0.13
			m.material_override = _mango_skin()
			_stalk(root, 0.17)
			_leaf(root, Vector3(0, 0.18, 0), Vector3(1, 0.25, 0.2), 0.2, "mangoleaf", Color(0.16, 0.36, 0.08))
		"coconut":
			_turn(root, _egg(0.19, 0.38), mat("coconut", Color(0.34, 0.42, 0.1), 0.7), 12).position.y = -0.19
			_turn(root, [[0.0, 0.215], [0.055, 0.2], [0.09, 0.165]], mat("husk", Color(0.4, 0.27, 0.12), 0.95), 6)
		"banana":
			for i in 5:
				var b := _bent(root, 0.035, 0.28, 0.5, mat("banana", Color(0.95, 0.76, 0.12), 0.5))
				b.rotation = Vector3(0, i * 0.28 - 0.56, 0)
		"bamboo":
			_pole(root, 1.9, 0.045, mat("bamboo", Color(0.5, 0.62, 0.2), 0.5))
		"softwood", "hardwood":
			var hard := id == "hardwood"
			var bark := mat("bark" + id, Color(0.23, 0.13, 0.08) if hard else Color(0.42, 0.33, 0.24), 0.95)
			var log_ := _turn(root, [[0.0, -0.42], [0.1, -0.42], [0.095, -0.1], [0.11, 0.12], [0.1, 0.42], [0.0, 0.42]], bark, 9)
			log_.rotation.z = PI / 2
			for s in [-1.0, 1.0]:
				var cut := _turn(root, [[0.0, 0.0], [0.082, 0.0]], mat("cut" + id, Color(0.62, 0.3, 0.14) if hard else Color(0.9, 0.72, 0.42), 0.8), 9)
				cut.rotation.z = PI / 2
				cut.position.x = 0.424 * s
			var twig := _turn(root, [[0.035, 0.0], [0.03, 0.2], [0.0, 0.21]], bark, 6)
			twig.position = Vector3(0.12, 0.06, 0)
			twig.rotation = Vector3(0.4, 0, -0.5)
		"rope":
			for i in 3:
				var t := MeshInstance3D.new()
				var o := TorusMesh.new()
				o.inner_radius = 0.13 - i * 0.012
				o.outer_radius = 0.2 - i * 0.012
				o.rings = 16
				o.ring_segments = 6
				t.mesh = o
				t.material_override = mat("rope", Color(0.62, 0.47, 0.27), 1.0)
				t.position.y = -0.05 + i * 0.05
				t.rotation = Vector3(0.12 * (i - 1), i, 0.1)
				root.add_child(t)
		"sap":
			_turn(root, [[0.0, -0.14], [0.1, -0.13], [0.15, -0.04], [0.14, 0.05], [0.09, 0.1], [0.115, 0.14], [0.1, 0.14], [0.08, 0.1]], mat("pot", Color(0.62, 0.29, 0.14), 0.85), 12)
			_turn(root, [[0.0, 0.115], [0.095, 0.115]], mat("sap", Color(0.97, 0.94, 0.84), 0.25), 12)
		"leaf":
			for i in 2:
				_leaf(root, Vector3(-0.35, 0.02 + i * 0.03, 0), Vector3(1, 0.08, 0.25 * (i * 2 - 1)), 0.8, "bleaf", Color(0.3, 0.55, 0.1))
		"neem":
			for i in 7:
				_leaf(root, Vector3(-0.2 + i * 0.05, 0, 0), Vector3(0.5, 0.2, 1.0 if i % 2 else -1.0), 0.2, "neem", Color(0.2, 0.42, 0.1))
		"lotus":
			for i in 7:
				var a := TAU * i / 7.0
				_leaf(root, Vector3.ZERO, Vector3(cos(a), 0.7, sin(a)), 0.24, "petal", Color(0.93, 0.5, 0.66))
		"stone":
			root.add_child(_rock(0.17, 3, mat("stone", Color(0.3, 0.29, 0.28), 0.95)))
		"iron":
			var plate := mat("iron", Color(0.36, 0.37, 0.4), 0.38, 0.85)
			for q in [[Vector3(0.24, 0.03, 0.12), Vector3(0, 0, 0), Vector3(0.1, 0.4, 0.2)], [Vector3(0.14, 0.03, 0.15), Vector3(0.09, 0.04, 0.05), Vector3(-0.3, 1.2, 0.3)]]:
				var b := MeshInstance3D.new()
				var box := BoxMesh.new()
				box.size = q[0]
				b.mesh = box
				b.material_override = plate
				b.position = q[1]
				b.rotation = q[2]
				root.add_child(b)
	return root


static func _stalk(root: Node3D, y: float) -> void:
	_turn(root, [[0.012, y - 0.03], [0.01, y + 0.06], [0.0, y + 0.06]], mat("stalk", Color(0.3, 0.2, 0.08), 0.9), 5)


static func _leaf(root: Node3D, at: Vector3, way: Vector3, long: float, key: String, col: Color) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	way = way.normalized()
	var side := way.cross(Vector3.UP).normalized()
	for i in 8:
		var k := i / 7.0
		var w := sin(PI * minf(k * 1.02 + 0.03, 1.0)) * long * 0.17
		var mid := at + way * long * k + Vector3.UP * (sin(k * 2.6) * long * 0.12 - k * k * long * 0.2)
		for s in [-1.0, 1.0]:
			st.set_normal(Vector3.UP)
			st.add_vertex(mid + side * s * w + Vector3.UP * w * 0.3)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var g := mat(key, col, 0.6)
	g.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = g
	root.add_child(m)


## A tube bent into an arc, thin at both ends: a banana, a limb of a bow.
static func _bent(root: Node3D, r: float, long: float, bend: float, m: StandardMaterial3D, sides := 7, ends := 0.35) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 12
	var ring := func(i: int, j: int) -> Vector3:
		var k := i / float(N)
		var a := (k - 0.5) * 2.0
		var mid := Vector3(0, a * long * 0.5, -bend * long * a * a * 0.5)
		var t := TAU * j / sides
		var rr := r * lerpf(1.0, ends, a * a)
		return mid + Vector3(cos(t) * rr, 0, sin(t) * rr)
	for i in N:
		for j in sides:
			var q := [ring.call(i, j), ring.call(i, j + 1), ring.call(i + 1, j + 1), ring.call(i + 1, j)]
			for c in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(q[c])
	st.index()
	st.generate_normals()
	var o := MeshInstance3D.new()
	o.mesh = st.commit()
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	o.material_override = m
	root.add_child(o)
	return o


## A bamboo pole along Y with its joints.
static func _pole(root: Node3D, long: float, r: float, m: Material) -> void:
	var out := [[0.0, -long * 0.5]]
	var y := -long * 0.5
	while y < long * 0.5 - 0.05:
		out.append_array([[r, y], [r * 0.95, y + 0.26], [r * 1.22, y + 0.285], [r * 0.95, y + 0.31]])
		y += 0.31
	out.append([0.0, y])
	_turn(root, out, m, 8)


static func _rock(r: float, seed_: int, m: Material, stretch := Vector3.ONE) -> MeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var pts := PackedVector3Array()
	for i in 16:
		var y := 1.0 - 2.0 * (i + 0.5) / 16.0
		var a := i * 2.39996
		pts.append(Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y)) * r * rng.randf_range(0.84, 1.1) * stretch)
	var o := MeshInstance3D.new()
	o.mesh = _hull(pts)
	o.material_override = m
	return o


## The convex hull of a few points, with hard edges like broken stone.
static func _hull(p: PackedVector3Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in p.size():
		for j in range(i + 1, p.size()):
			for k in range(j + 1, p.size()):
				var n := (p[j] - p[i]).cross(p[k] - p[i])
				if n.length() < 0.000001:
					continue
				n = n.normalized()
				var over := 0
				var under := 0
				for q in p.size():
					if q in [i, j, k]:
						continue
					var h := n.dot(p[q] - p[i])
					if h > 0.00001:
						over += 1
					elif h < -0.00001:
						under += 1
				if over > 0 and under > 0:
					continue
				var out := n if over == 0 else -n
				st.set_normal(out)
				# Godot's front faces run clockwise
				for v in ([p[i], p[k], p[j]] if over == 0 else [p[i], p[j], p[k]]):
					st.set_normal(out)
					st.add_vertex(v)
	return st.commit()


# ------------------------------------------------------------------ weapons, his fist at 0, the shaft along Y
static func club(spikes := false) -> Node3D:
	var root := Node3D.new()
	var wood := mat("clubwood", Color(0.5, 0.3, 0.14), 0.6)
	_turn(root, [[0.0, -0.17], [0.034, -0.165], [0.036, -0.14], [0.023, -0.12], [0.023, 0.12], [0.03, 0.3], [0.05, 0.5], [0.068, 0.66], [0.07, 0.76], [0.05, 0.83], [0.0, 0.85]], wood, 11)
	for i in 4: # knots left where the boughs were
		var a := i * 2.4
		var y := 0.44 + i * 0.1
		var k := _turn(root, [[0.024, 0.0], [0.018, 0.02], [0.0, 0.028]], mat("knot", Color(0.3, 0.17, 0.08), 0.8), 7)
		k.position = Vector3(cos(a), 0, sin(a)) * (0.042 + i * 0.008) + Vector3(0, y, 0)
		k.basis = Basis(Quaternion(Vector3.UP, Vector3(cos(a), 0.2, sin(a)).normalized()))
	_wrap(root, -0.1, 0.11, 0.026)
	var red := mat("cloth", Color(0.55, 0.05, 0.03), 0.9)
	_turn(root, [[0.034, 0.27], [0.036, 0.29], [0.038, 0.33], [0.034, 0.345]], red, 10)
	if spikes:
		var iron := mat("iron", Color(0.36, 0.37, 0.4), 0.38, 0.85)
		for y in [0.52, 0.72]:
			_turn(root, [[0.07, y - 0.02], [0.077, y - 0.012], [0.079, y + 0.012], [0.073, y + 0.02]], iron, 11)
		for i in 9:
			var a := i * 2.39996
			var s := _turn(root, [[0.016, 0.0], [0.0, 0.075]], iron, 5)
			s.position = Vector3(cos(a) * 0.06, 0.54 + (i % 5) * 0.052, sin(a) * 0.06)
			s.basis = Basis(Quaternion(Vector3.UP, Vector3(cos(a), 0.1, sin(a)).normalized()))
	return root


static func hammer() -> Node3D:
	var root := Node3D.new()
	_turn(root, [[0.0, -0.36], [0.034, -0.35], [0.03, -0.3], [0.027, 0.0], [0.03, 0.7], [0.036, 1.08], [0.0, 1.1]], mat("hammerwood", Color(0.27, 0.15, 0.08), 0.75), 9)
	var head := _rock(0.21, 11, mat("hammerstone", Color(0.2, 0.2, 0.21), 0.95), Vector3(0.78, 0.76, 1.3))
	head.position.y = 0.9
	root.add_child(head)
	for a in [0.62, -0.62]: # bound on crosswise
		var t := MeshInstance3D.new()
		var o := TorusMesh.new()
		o.inner_radius = 0.165
		o.outer_radius = 0.2
		o.rings = 18
		o.ring_segments = 6
		t.mesh = o
		t.material_override = mat("rope", Color(0.62, 0.47, 0.27), 1.0)
		t.position.y = 0.9
		t.rotation = Vector3(0, 0, PI / 2 + a)
		t.scale = Vector3(1.0, 1.4, 1.0)
		root.add_child(t)
	_wrap(root, -0.12, 0.14, 0.031)
	_wrap(root, 0.66, 0.74, 0.034)
	return root


static func _wrap(root: Node3D, from: float, to: float, r: float) -> void:
	var out := []
	var y := from
	while y < to:
		out.append_array([[r, y], [r + 0.006, y + 0.008], [r, y + 0.016]])
		y += 0.016
	_turn(root, out, mat("cord", Color(0.72, 0.56, 0.34), 1.0), 9)


## The bow stands along Y with its belly towards +Z; the string is drawn by pull().
static func bow() -> Node3D:
	var root := Node3D.new()
	_bent(root, 0.021, 1.36, 0.42, mat("bowwood", Color(0.66, 0.5, 0.2), 0.45), 7, 0.45)
	for s in [-1.0, 1.0]: # joints of the bamboo, and red thread where the string is tied
		for k in [0.34, 0.68]:
			var j := _turn(root, [[0.016, -0.012], [0.026 - k * 0.008, 0.0], [0.016, 0.012]], mat("joint", Color(0.42, 0.3, 0.1), 0.6), 7)
			j.position = Vector3(0, s * k * 0.68, -0.42 * 1.36 * k * k * 0.5)
		var tie := _turn(root, [[0.013, -0.05], [0.015, 0.0], [0.013, 0.05]], mat("cloth", Color(0.55, 0.05, 0.03), 0.9), 6)
		tie.position = Vector3(0, s * 0.94 * 0.68, -0.42 * 1.36 * 0.94 * 0.94 * 0.5)
		tie.rotation.x = s * 0.75
	_wrap(root, -0.07, 0.08, 0.021)
	for i in 2:
		var c := MeshInstance3D.new()
		var m := CylinderMesh.new()
		m.top_radius = 0.004
		m.bottom_radius = 0.004
		m.height = 1.0
		m.radial_segments = 4
		c.mesh = m
		c.name = "String%d" % i
		c.material_override = mat("string", Color(0.9, 0.84, 0.7), 0.9)
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(c)
	pull(root, Vector3.INF)
	return root


## Lays the string from tip to tip through this point (of the bow's own space).
static func pull(b: Node3D, to: Vector3) -> void:
	var back := -0.42 * 1.36 * 0.96 * 0.96 * 0.5
	if to == Vector3.INF:
		to = Vector3(0, 0, back)
	for i in 2:
		var tip := Vector3(0, (i * 2 - 1) * 0.655, back)
		var way := to - tip
		(b.get_node("String%d" % i) as Node3D).transform = Transform3D(Basis(Quaternion(Vector3.UP, way.normalized())) * Basis.from_scale(Vector3(1, way.length(), 1)), tip + way * 0.5)


## Where the string is tied, above the grip.
static func bow_tip() -> Vector3:
	return Vector3(0, 0.655, -0.42 * 1.36 * 0.96 * 0.96 * 0.5)


static func arrow() -> Node3D:
	return SliceRakshasa.weapon("arrow")


static var _skin: ShaderMaterial
## One skin from green at the tip through gold to a red cheek where the sun was.
static func _mango_skin() -> ShaderMaterial:
	if _skin == null:
		var sh := Shader.new()
		sh.code = """shader_type spatial;
varying vec3 at;
void vertex() { at = VERTEX; }
void fragment() {
	float up = smoothstep(-0.16, 0.16, at.y);
	float cheek = smoothstep(-0.02, 0.13, at.x + at.y * 0.35 + 0.02 * sin(at.z * 40.0 + at.y * 25.0));
	vec3 c = mix(vec3(0.62, 0.6, 0.08), vec3(0.93, 0.56, 0.07), up);
	c = mix(c, vec3(0.72, 0.17, 0.05), cheek * 0.7);
	float speck = step(0.93, fract(sin(dot(floor(at * 130.0), vec3(12.9, 78.2, 37.7))) * 43758.5));
	ALBEDO = mix(c, vec3(0.95, 0.8, 0.4), speck * 0.25);
	ROUGHNESS = 0.46;
	SPECULAR = 0.4;
}"""
		_skin = ShaderMaterial.new()
		_skin.shader = sh
	return _skin
