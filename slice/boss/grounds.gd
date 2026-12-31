class_name SliceGrounds
extends RefCounted
## What makes the ground of one boss different from another's: the colour of the
## smoke, what is drawn on the earth, what he runs into, and what stands round
## the ring. One line for each boss in grounds.json; no line = the ruins and the
## smoke of Vikata.
##   "pillar"  drum, trunk, gold, lanka, stack, crystal: what can be climbed (all alike to the hands)
##   "at"      where they stand, as "pillars" in the boss's file
##   "floor"   [pattern, colour, strength]: roots, lotus, coils, altar, hooves, wheel, tide
##   "round"   tall things behind the wall of smoke: [kind, how many, how tall]
##   "light"   [red, green, blue, strength] over the middle, where the place itself is dark
##   "lies"    flat things on the ground inside: [kind, how many]

const FILE := "res://slice/boss/grounds.json"
const FLOORS := {"roots": 1, "lotus": 2, "coils": 3, "altar": 4, "hooves": 5, "wheel": 6, "tide": 7}
static var _book := {}
static var _mats := {}


static func of(file: String) -> Dictionary:
	if _book.is_empty():
		_book = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	return _book.get(file, {})


# ------------------------------------------------------------------ stuff
static func _stuff(what: String) -> Material:
	if _mats.has(what):
		return _mats[what]
	var m := StandardMaterial3D.new()
	m.uv1_triplanar = true
	m.roughness = 0.9
	match what:
		"char":
			m.albedo_texture = load("res://slice/assets/env/granite/rock_boulder_dry_diff_1k.jpg")
			m.albedo_color = Color(0.46, 0.37, 0.32)
			m.uv1_scale = Vector3(2.2, 0.22, 2.2)
		"bark":
			m.albedo_texture = load("res://slice/assets/env/dead_tree_trunk/textures/dead_tree_trunk_diff_1k.jpg")
			m.albedo_color = Color(1.0, 0.88, 0.8)
			m.uv1_scale = Vector3(0.8, 0.45, 0.8)
			m.vertex_color_use_as_albedo = true # dark in the furrows
			m.roughness = 0.95
		"stone", "wet", "black", "crystal":
			m.albedo_texture = load("res://slice/assets/env/granite/rock_boulder_dry_diff_1k.jpg")
			m.uv1_scale = Vector3.ONE * 0.5
			m.albedo_color = {"stone": Color(0.95, 0.92, 0.88), "wet": Color(0.5, 0.56, 0.6), "black": Color(0.34, 0.31, 0.33), "crystal": Color(0.62, 0.86, 1.12)}[what]
			m.roughness = {"stone": 0.9, "wet": 0.35, "black": 0.55, "crystal": 0.08}[what]
			if what == "crystal": # clear as ice, with light in the depth and along the cut edges
				m.uv1_scale = Vector3.ONE * 0.16
				m.metallic = 0.25
				m.rim_enabled = true
				m.rim = 0.9
				m.rim_tint = 0.3
				m.emission_enabled = true
				m.emission = Color(0.06, 0.2, 0.34)
				m.emission_energy_multiplier = 0.9
		"weed":
			m.albedo_color = Color(0.13, 0.15, 0.045)
			m.roughness = 0.4
			m.uv1_triplanar = false
		"leaf":
			m.albedo_color = Color(0.075, 0.1, 0.06)
			m.uv1_triplanar = false
		"gold":
			m.albedo_color = Color(0.86, 0.6, 0.2)
			m.metallic = 0.6
			m.roughness = 0.36
			m.uv1_triplanar = false
		"wood":
			m.albedo_color = Color(0.2, 0.12, 0.07)
			m.uv1_triplanar = false
		"iron":
			m.albedo_color = Color(0.3, 0.3, 0.33)
			m.metallic = 0.7
			m.roughness = 0.45
			m.uv1_triplanar = false
		"red":
			m.albedo_color = Color(0.5, 0.045, 0.03)
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			m.uv1_triplanar = false
		"dark":
			m.albedo_color = Color(0.07, 0.05, 0.09)
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			m.uv1_triplanar = false
		"bone":
			m.albedo_color = Color(0.72, 0.66, 0.52)
			m.uv1_triplanar = false
	_mats[what] = m
	return m


## Turned on a wheel and then weathered: [[height, half width], ...] from the
## ground up. rough 0 = smooth; edge = every side is a flat face.
static func turned(shape: Array, sides: int, rough: float, seed_: int, lean := Vector2.ZERO, flat := false) -> ArrayMesh:
	var r := RandomNumberGenerator.new()
	r.seed = seed_
	var rows := []
	var tall: float = shape[-1][0]
	for q in shape:
		var row := PackedVector3Array()
		for i in sides:
			var a := TAU * i / sides
			var w: float = q[1] * (1.0 + r.randf_range(-rough, rough))
			var k: float = q[0] / tall
			row.append(Vector3(cos(a) * w + lean.x * k * k, q[0] + r.randf_range(-rough, rough) * 0.3, sin(a) * w + lean.y * k * k))
		rows.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1 if flat else 0)
	for j in rows.size() - 1:
		for i in sides:
			var n := (i + 1) % sides
			for v in [rows[j][i], rows[j][n], rows[j + 1][n], rows[j][i], rows[j + 1][n], rows[j + 1][i]]:
				st.add_vertex(v)
	var mid := Vector3.ZERO
	for v in rows[-1]:
		mid += v / sides
	st.set_smooth_group(-1)
	for i in sides:
		for v in [mid, rows[-1][i], rows[-1][(i + 1) % sides]]:
			st.add_vertex(v)
	st.generate_normals()
	st.index()
	return st.commit()


## The trunk of a banyan: strands that came down as air roots and have grown together, with
## deep furrows between them. shape as in turned(); each strand winds a little on its way up
## and spreads into a root at the foot.
static func _strands(shape: Array, many: int, seed_: int) -> ArrayMesh:
	var r := RandomNumberGenerator.new()
	r.seed = seed_
	var strands := []
	for i in many:
		strands.append([TAU * i / many + r.randf_range(-0.25, 0.25), r.randf_range(0.28, 0.5), r.randf_range(-0.16, 0.16), r.randf_range(0.0, TAU), r.randf_range(0.86, 1.1)])
	const SIDES := 56
	const ROWS := 18
	var from: float = shape[0][0]
	var tall: float = shape[-1][0]
	var pts := PackedVector3Array()
	var shade := PackedColorArray()
	for j in ROWS + 1:
		var y := lerpf(from, tall, float(j) / ROWS)
		var w: float = shape[-1][1]
		for q in shape.size() - 1:
			if y <= shape[q + 1][0]:
				w = lerpf(shape[q][1], shape[q + 1][1], (y - shape[q][0]) / (shape[q + 1][0] - shape[q][0]))
				break
		var foot := 1.0 - smoothstep(-0.2, 1.3, y)
		for i in SIDES:
			var a := TAU * i / SIDES
			var out := 0.0
			for s in strands:
				var d: float = angle_difference(s[0] + s[2] * y + sin(y * 1.1 + s[3]) * 0.12, a) / (s[1] * (1.0 - 0.35 * foot))
				if absf(d) < 1.0:
					out = maxf(out, sqrt(1.0 - d * d) * s[4])
			var deep := 0.66 - 0.28 * foot
			pts.append(Vector3(cos(a), 0, sin(a)) * w * (deep + (1.06 - deep) * out) + Vector3(0, y, 0))
			shade.append(Color.WHITE * lerpf(0.34, 1.0, smoothstep(0.15, 0.8, out)))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for j in ROWS:
		for i in SIDES:
			var n := (i + 1) % SIDES
			for v: int in [j * SIDES + i, j * SIDES + n, (j + 1) * SIDES + n, j * SIDES + i, (j + 1) * SIDES + n, (j + 1) * SIDES + i]:
				st.set_color(shade[v])
				st.add_vertex(pts[v])
	for i in SIDES: # over the top the strands close into a knuckle of wood
		for v: Vector3 in [Vector3(0, tall + 0.12, 0), pts[ROWS * SIDES + i], pts[ROWS * SIDES + (i + 1) % SIDES]]:
			st.set_color(Color(0.8, 0.8, 0.8))
			st.add_vertex(v)
	st.generate_normals()
	st.index()
	return st.commit()


## A bough that bends, with leaves on it and roots hanging down; way: where it grows to.
static func _bough(n: Node3D, p: Vector3, way: Vector3, reach: float, lift: Array, thick: float, r: RandomNumberGenerator, roots := 2) -> void:
	for k in lift.size():
		var q: Vector3 = p + way.rotated(Vector3.UP, r.randf_range(-0.5, 0.5)) * reach + Vector3(0, reach * lift[k] * r.randf_range(0.6, 1.4), 0)
		_rod(n, p, q, thick, thick * 0.74, "bark")
		thick *= 0.74
		var was := p
		p = q
		if k == 0:
			continue
		var clump := MeshInstance3D.new()
		clump.mesh = _clump(r.randi() % 3)
		clump.material_override = _clump_mat()
		clump.position = p + Vector3(0, 0.3, 0)
		clump.rotation.y = r.randf() * TAU
		clump.scale = Vector3(1.0, 0.8, 1.0) * r.randf_range(0.85, 1.35)
		n.add_child(clump)
		for hang in roots:
			var from := was.lerp(p, r.randf_range(0.35, 1.0)) # out of the bough itself
			_rod(n, from - Vector3(r.randf_range(-0.2, 0.2), from.y * r.randf_range(0.25, 0.75), 0), from, 0.012, 0.03, "bark")


## A bough of a tree that stands in a ring: a short limb, drawn out to a point, stays for good; what grows
## on from it goes aside with its leaves when it hangs between the eye and the ground of the fight.
static func _limb(n: Node3D, p: Vector3, way: Vector3, r: RandomNumberGenerator) -> void:
	var b := Node3D.new()
	_bough(b, p, way, 0.5, [1.9, 1.5, 0.9, 0.3], 0.24, r, 0)
	var st := SurfaceTool.new()
	var mid := Vector3.ZERO
	var long := r.randf_range(0.45, 1.0) # no two alike, or they look like the spikes of a crown
	for c in b.get_children():
		b.remove_child(c)
		if c is MeshInstance3D and c.mesh is CylinderMesh:
			if mid == Vector3.ZERO:
				var up: Vector3 = c.transform.basis.y.normalized()
				var top: Vector3 = c.position + up * c.mesh.height * 0.5
				mid = top + Vector3(0, 0.5, 0)
				var half: Vector3 = p + up * c.mesh.height * long * 0.7
				var turn: Vector3 = (up + way * r.randf_range(0.5, 1.1)).normalized()
				_rod(n, p - up * 0.25, half, 0.25, 0.15, "bark")
				_rod(n, half - turn * 0.03, half + turn * long * 0.45, 0.145, 0.07, "bark")
				_rod(n, half + turn * long * 0.44, half + turn * long * 0.6 + up * long * 0.25, 0.068, 0.004, "bark")
			st.append_from(c.mesh, 0, Transform3D(Basis.IDENTITY, -mid) * c.transform)
			c.free()
		else:
			n.add_child(c)
	b.free()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = _clump_mat(true)
	m.position = mid
	n.add_child(m)


## All the rods of a tree in one mesh: a hundred roots would be a hundred things to draw.
static func _join(n: Node3D) -> void:
	var st := SurfaceTool.new()
	for c in n.get_children():
		if c is MeshInstance3D and c.mesh is CylinderMesh:
			st.append_from(c.mesh, 0, c.transform)
			n.remove_child(c)
			c.free()
	_put(n, st.commit(), "bark")


## An air root that has reached the earth and become a stem: from a bough down to the ground, bent.
static func _stem(n: Node3D, top: Vector3, foot: Vector3, thick: float, r: RandomNumberGenerator) -> void:
	var p := foot - Vector3(0, 0.6, 0)
	for k in 5:
		var t := (k + 1) / 5.0
		var q := foot.lerp(top, t) + (Vector3(r.randf_range(-0.09, 0.09), 0, r.randf_range(-0.09, 0.09)) if k < 4 else Vector3.ZERO)
		_rod(n, p, q, thick * (1.5 - 0.6 * (t - 0.2) if k == 0 else 1.0), thick * (1.0 - 0.1 * k), "bark")
		p = q


static func _put(into: Node3D, mesh: Mesh, stuff: String, at := Vector3.ZERO, turn := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = _stuff(stuff)
	m.position = at
	m.rotation = turn
	into.add_child(m)
	return m


## A head of leaves, each leaf two flat planes, looser at its edge.
static var _clumps := {}

static func _clump(kind: int) -> ArrayMesh:
	if _clumps.has(kind):
		return _clumps[kind]
	var r := RandomNumberGenerator.new()
	r.seed = 71 + kind
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i in 84:
		var y := r.randf_range(-0.55, 1.0)
		var out := Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * sqrt(maxf(1.0 - y * y, 0.05)) + Vector3(0, y, 0)
		var at := out * r.randf_range(0.55, 0.95)
		var way := (out + Vector3(r.randf_range(-0.7, 0.7), r.randf_range(-0.9, 0.1), r.randf_range(-0.7, 0.7))).normalized()
		var side := way.cross(out + Vector3(0.01, 0.0, 0.02)).normalized()
		var up := side.cross(way).normalized()
		var long := r.randf_range(0.34, 0.52)
		var a := at
		var tip := at + way * long
		var l := at + way * long * 0.42 + side * long * 0.27 + up * long * 0.1
		var q := at + way * long * 0.42 - side * long * 0.27 + up * long * 0.1
		st.set_color(Color(0.10, 0.135, 0.055).lerp(Color(0.20, 0.22, 0.08), maxf(y, 0.0) * r.randf()))
		for v: Vector3 in [a, l, tip, a, tip, q]:
			st.add_vertex(v)
	st.generate_normals()
	_clumps[kind] = st.commit()
	return _clumps[kind]


## It folds aside, whole, when it hangs between the eye and the ground of the fight.
static func _clump_mat(wood := false) -> ShaderMaterial:
	var name := "wood" if wood else "mat"
	if not _clumps.has(name):
		var m := ShaderMaterial.new()
		var code := """shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D bark : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
global uniform vec3 hero_chest;
global uniform vec4 fight_ring;
void vertex() {
	vec3 mid = MODEL_MATRIX[3].xyz;
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 dir = hero_chest - eye;
	float len = max(length(dir), 0.01);
	dir /= len;
	float along = dot(mid - eye, dir);
	float over = smoothstep(0.9, 2.2, len - along) * (1.0 - smoothstep(2.6, 3.8, length(mid - eye - dir * along)));
	if (fight_ring.w > 0.0 && mid.y > fight_ring.y + 1.2 && eye.y > mid.y + 0.05) {
		vec3 to = mid - eye;
		vec2 lands = eye.xz + to.xz * (eye.y - fight_ring.y - 1.0) / -to.y;
		over = max(over, 1.0 - smoothstep(0.0, 3.0, length(lands - fight_ring.xz) - fight_ring.w - 4.0));
	}
	over = max(over, 1.0 - smoothstep(3.0, 4.5, length(mid - eye))); // right before the lens
	VERTEX *= 1.0 - over;
}
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.8;
	BACKLIGHT = COLOR.rgb * 0.5;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
"""
		if wood:
			code = code.replace("ALBEDO = COLOR.rgb;", "ALBEDO = texture(bark, UV * vec2(1.0, 0.6)).rgb * vec3(1.0, 0.88, 0.8);").replace("BACKLIGHT = COLOR.rgb * 0.5;", "")
			m.set_shader_parameter("bark", load("res://slice/assets/env/dead_tree_trunk/textures/dead_tree_trunk_diff_1k.jpg"))
		m.shader = SliceArena._made(code)
		if not wood:
			m.set_meta("leafy", true) # tests/floating_tests.gd: loose leaves are one head
		_clumps[name] = m
	return _clumps[name]


static func _rod(into: Node3D, from: Vector3, to: Vector3, a: float, b: float, stuff: String) -> void:
	var c := CylinderMesh.new()
	c.bottom_radius = a
	c.top_radius = b
	c.height = from.distance_to(to)
	c.radial_segments = 7
	c.rings = 1
	var m := _put(into, c, stuff, (from + to) * 0.5)
	m.quaternion = Quaternion(Vector3.UP, (to - from).normalized())


static func _cloth(into: Node3D, at: Vector3, wide: float, long: float, stuff: String, turn := 0.0) -> void:
	# a long pennon with a cut end, stiff with dust, a little bent
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 8
	for j in N:
		for i in 2:
			for c in [[0, 0], [1, 1], [1, 0], [0, 0], [0, 1], [1, 1]]:
				var u: float = (i + c[0]) * 0.5
				var v: float = float(j + c[1]) / N
				var cut := 0.18 * long * (absf(u - 0.5) * 2.0) * smoothstep(0.8, 1.0, v)
				st.add_vertex(Vector3((u - 0.5) * wide * (1.0 - v * 0.25), -v * long - cut, sin(v * 5.0 + u) * 0.1 * v + 0.02))
	st.generate_normals()
	_put(into, st.commit(), stuff, at, Vector3(0, turn, 0))


# ------------------------------------------------------------------ what can be climbed
## All have a foot 0.95 wide, a shaft 0.62 wide and a flat top at 4.1, as the
## walls that the hands feel (arena.gd).
static func pillar(kind: String, k: float, seed_: int) -> Node3D:
	var n := Node3D.new()
	match kind:
		"trunk": # a great tree, dead since the curse and broken off
			_put(n, turned([[-1.0, 1.15], [0.1, 1.0], [0.5 * k, 0.72], [1.4 * k, 0.6], [2.5 * k, 0.58], [3.4 * k, 0.6], [4.02 * k, 0.66], [4.1 * k, 0.56]], 13, 0.11, seed_), "char")
			var r := RandomNumberGenerator.new()
			r.seed = seed_
			for i in 6: # roots
				var a := TAU * i / 6.0 + r.randf_range(-0.3, 0.3)
				var way := Vector3(cos(a), 0, sin(a))
				_rod(n, way * 0.55 + Vector3(0, 0.6, 0), way * r.randf_range(1.3, 1.8) + Vector3(0, -0.15, 0), 0.24, 0.07, "char")
			for i in 3: # stumps of boughs, above his hands
				var a := r.randf() * TAU
				var way := Vector3(cos(a), 0.55, sin(a)).normalized()
				var from := Vector3(0, k * r.randf_range(2.9, 3.6), 0) + way * 0.4
				_rod(n, from, from + way * r.randf_range(0.5, 1.0), 0.2, 0.09, "char")
			for i in 9: # and splinters round the break
				var a := TAU * i / 9.0
				var rim := Vector3(cos(a) * 0.54, 4.0 * k, sin(a) * 0.54)
				_rod(n, rim, rim + Vector3(r.randf_range(-0.12, 0.12), r.randf_range(0.05, 0.55), r.randf_range(-0.12, 0.12)), 0.16, 0.03, "char")
		"banyan": # still living: strands grown together, boughs from its shoulders, roots that became stems
			_put(n, _strands([[-1.0, 1.5], [0.05, 1.12], [0.55 * k, 0.78], [1.4 * k, 0.64], [2.6 * k, 0.6], [3.4 * k, 0.66], [3.85 * k, 0.66], [4.1 * k, 0.46], [4.22 * k, 0.12]], 9, seed_), "bark")
			var r := RandomNumberGenerator.new()
			r.seed = seed_
			for i in 6:
				var a := TAU * i / 6.0 + r.randf_range(-0.3, 0.3)
				var way := Vector3(cos(a), 0, sin(a))
				_limb(n, Vector3(0, k * r.randf_range(3.35, 3.85), 0) + way * 0.42, way, r)
			for i in 4:
				var a := TAU * i / 4.0 + r.randf_range(-0.4, 0.4)
				var way := Vector3(cos(a), 0, sin(a))
				_stem(n, way * 0.75 + Vector3(0, k * 3.7, 0), way * r.randf_range(0.95, 1.1), r.randf_range(0.07, 0.12), r)
			_join(n)
		"gold": # Maya's hall: sixteen-sided, with a lotus at its head
			_put(n, turned([[-1.0, 0.95], [0.34 * k, 0.95], [0.42 * k, 0.82], [0.43 * k, 0.6], [3.3 * k, 0.56], [3.34 * k, 0.64], [3.46 * k, 0.64], [3.5 * k, 0.55], [3.85 * k, 0.78], [4.1 * k, 0.7]], 16, 0.0, 1, Vector2.ZERO, true), "gold")
			for y in [0.7, 1.9, 3.1]:
				var t := TorusMesh.new()
				t.inner_radius = 0.55
				t.outer_radius = 0.67
				t.rings = 24
				t.ring_segments = 6
				_put(n, t, "gold", Vector3(0, y * k, 0))
		"lanka": # black stone bound with gold, a red pennon on two sides
			_put(n, turned([[-1.0, 1.2], [0.3 * k, 1.2], [0.42 * k, 1.02], [0.43 * k, 0.8], [3.72 * k, 0.74], [3.76 * k, 0.9], [4.1 * k, 0.9]], 4, 0.0, 1, Vector2.ZERO, true), "black", Vector3.ZERO, Vector3(0, PI * 0.25, 0))
			for y in [0.56, 3.6]:
				_put(n, turned([[0.0, 0.86], [0.16, 0.86]], 4, 0.0, 1, Vector2.ZERO, true), "gold", Vector3(0, y * k, 0), Vector3(0, PI * 0.25, 0))
			for a in [0.0, PI]:
				_cloth(n, Vector3(sin(a) * 0.62, 3.6 * k, cos(a) * 0.62), 0.72, 2.3 * k, "red", a)
		"stack": # what the sea has left of a cliff
			_put(n, turned([[-1.0, 1.2], [0.2, 1.02], [0.6 * k, 0.74], [1.3 * k, 0.66], [2.0 * k, 0.56], [2.8 * k, 0.66], [3.6 * k, 0.6], [4.1 * k, 0.62]], 9, 0.12, seed_, Vector2.ZERO, true), "wet")
		"crystal": # rock that has grown like a tooth
			_put(n, turned([[-1.0, 1.1], [0.42 * k, 0.78], [2.2 * k, 0.68], [3.7 * k, 0.6], [4.1 * k, 0.5]], 6, 0.05, seed_, Vector2.ZERO, true), "crystal")
			for i in 5:
				var a := TAU * i / 5.0 + seed_
				var way := Vector3(cos(a), 0, sin(a))
				_put(n, turned([[-0.4, 0.3], [0.7 + 0.25 * (i % 3), 0.22], [1.05 + 0.3 * (i % 3), 0.02]], 5, 0.06, i, Vector2(way.x, way.z) * 0.5, true), "crystal", way * 0.85)
	return n


# ------------------------------------------------------------------ what stands round the ring
static func _tall(kind: String, tall: float, r: RandomNumberGenerator) -> Node3D:
	var n := Node3D.new()
	match kind:
		"dead_tree":
			var lean := Vector2(r.randf_range(-1.2, 1.2), r.randf_range(-1.2, 1.2))
			_put(n, turned([[-1.0, 0.85], [0.4, 0.55], [tall * 0.35, 0.36], [tall * 0.7, 0.24], [tall, 0.07]], 9, 0.1, r.randi(), lean), "char")
			for i in 7:
				var k := r.randf_range(0.38, 0.92)
				var a := i * 2.4 + r.randf() * 0.6
				var way := Vector3(cos(a), r.randf_range(0.25, 0.8), sin(a)).normalized()
				var from := Vector3(lean.x * k * k, tall * k, lean.y * k * k)
				var to := from + way * tall * (1.15 - k) * 0.42
				_rod(n, from, to, 0.17 * (1.2 - k), 0.05, "char")
				for j in 2: # it forks, and claws upwards
					var side := way.rotated(Vector3.UP, 0.7 if j else -0.7)
					_rod(n, to, to + (side + Vector3(0, 0.35, 0)).normalized() * tall * 0.13, 0.045, 0.012, "char")
		"banyan": # its boughs let down roots, and the roots become trunks
			_put(n, _strands([[-1.0, 1.7], [0.2, 1.25], [1.2, 0.9], [tall * 0.35, 0.78], [tall * 0.55, 0.62], [tall * 0.64, 0.24]], 10, r.randi()), "bark")
			for i in 8:
				var a := TAU * i / 8.0 + r.randf_range(-0.3, 0.3)
				var way := Vector3(cos(a), 0.0, sin(a))
				_bough(n, Vector3(0, tall * r.randf_range(0.34, 0.58), 0) + way * 0.3, way, tall * 0.15, [0.87, 0.53, 0.13, -0.2], 0.3, r)
				if i % 2 == 0:
					_stem(n, way * tall * 0.13 + Vector3(0, tall * 0.55, 0), way * r.randf_range(1.2, 1.7), r.randf_range(0.09, 0.16), r)
			_join(n)
		"standard", "black_standard": # a war standard: pole, cross-bar, long pennon, trident
			_rod(n, Vector3(0, -1, 0), Vector3(0, tall, 0), 0.1, 0.07, "wood")
			_rod(n, Vector3(-0.75, tall - 0.5, 0), Vector3(0.75, tall - 0.5, 0), 0.045, 0.045, "gold")
			_cloth(n, Vector3(0, tall - 0.52, 0), 1.35, tall * 0.5, "red" if kind == "standard" else "dark")
			_rod(n, Vector3(0, tall, 0), Vector3(0, tall + 0.9, 0), 0.06, 0.005, "gold")
			for s in [-1.0, 1.0]:
				_rod(n, Vector3(0, tall + 0.1, 0), Vector3(s * 0.26, tall + 0.3, 0), 0.035, 0.035, "gold")
				_rod(n, Vector3(s * 0.26, tall + 0.3, 0), Vector3(s * 0.2, tall + 0.75, 0), 0.04, 0.004, "gold")
		"spears": # planted in a bundle by those who fled
			for i in 5:
				var a := i * 2.4
				var foot := Vector3(cos(a), 0, sin(a)) * 0.35 * sqrt(i)
				var top := foot * 2.2 + Vector3(0, tall * r.randf_range(0.8, 1.0), 0)
				_rod(n, foot - Vector3(0, 0.5, 0), top, 0.04, 0.035, "wood")
				_rod(n, top, top + (top - foot).normalized() * 0.55, 0.09, 0.0, "iron")
		"teeth": # rock that broke out of the earth
			for i in 3:
				var h: float = tall * [1.0, 0.7, 0.5][i]
				var lean := Vector2(r.randf_range(-1.0, 1.0), r.randf_range(-1.0, 1.0))
				_put(n, turned([[-1.0, h * 0.24], [h * 0.45, h * 0.17], [h * 0.8, h * 0.1], [h, 0.02]], 6, 0.1, r.randi(), lean, true), "crystal" if r.randf() < 0.6 else "stone", Vector3([0.0, 1.3, -1.1][i], 0, [0.0, 0.5, 0.7][i]))
		"sea_rock":
			_put(n, turned([[-1.0, tall * 0.34], [tall * 0.3, tall * 0.27], [tall * 0.6, tall * 0.2], [tall * 0.85, tall * 0.16], [tall, tall * 0.06]], 9, 0.16, r.randi(), Vector2(r.randf_range(-0.8, 0.8), 0), true), "wet")
		"gold_column": # Maya built a hall in the cave, and its roof is the light
			_put(n, turned([[-1.0, 0.95], [0.5, 0.95], [0.6, 0.8], [0.62, 0.55], [tall * 0.84, 0.46], [tall * 0.85, 0.56], [tall * 0.88, 0.56], [tall * 0.89, 0.46], [tall * 0.97, 0.95], [tall, 0.8]], 16, 0.0, 1, Vector2.ZERO, true), "gold")
			for i in 8: # the petals of the lotus it bears
				var a := TAU * i / 8.0
				_rod(n, Vector3(cos(a) * 0.5, tall * 0.9, sin(a) * 0.5), Vector3(cos(a) * 1.15, tall * 1.05, sin(a) * 1.15), 0.2, 0.02, "gold")
	return n


static func _low(kind: String, r: RandomNumberGenerator) -> Node3D:
	var n := Node3D.new()
	match kind:
		"arrows":
			return SliceProps.make("arrows")
		"wheel": # of a chariot, flat on the ground
			var t := TorusMesh.new()
			t.outer_radius = 0.62
			t.inner_radius = 0.52
			t.rings = 20
			t.ring_segments = 5
			_put(n, t, "wood", Vector3(0, 0.05, 0))
			for i in 4:
				var a := PI * i / 4.0
				_rod(n, Vector3(cos(a), 0, sin(a)) * -0.56 + Vector3(0, 0.05, 0), Vector3(cos(a), 0, sin(a)) * 0.56 + Vector3(0, 0.05, 0), 0.03, 0.03, "wood")
			n.rotation = Vector3(0.09, r.randf() * TAU, 0.05)
		"shield":
			_put(n, turned([[0.0, 0.46], [0.05, 0.44], [0.12, 0.26], [0.16, 0.08]], 14, 0.0, 1), "gold" if r.randf() < 0.4 else "iron")
			n.rotation = Vector3(r.randf_range(-0.12, 0.12), 0, r.randf_range(-0.12, 0.12))
		"ribs": # of some great beast, half sunk
			for i in 4:
				for s in [-1.0, 1.0]:
					var z := (i - 1.5) * 0.3
					_rod(n, Vector3(s * 0.1, 0.02, z), Vector3(s * 0.42, 0.2, z), 0.035, 0.03, "bone")
					_rod(n, Vector3(s * 0.42, 0.2, z), Vector3(s * 0.36, 0.42, z), 0.03, 0.01, "bone")
			n.rotation.y = r.randf() * TAU
		"shards":
			for i in 5:
				var a := i * 2.4
				_put(n, turned([[-0.1, 0.1], [0.12 + 0.05 * i, 0.07], [0.22 + 0.06 * i, 0.01]], 5, 0.1, i, Vector2(cos(a), sin(a)) * 0.12, true), "crystal", Vector3(cos(a), 0, sin(a)) * 0.16 * i)
		"kelp":
			for i in 5:
				var a := r.randf() * TAU
				_rod(n, Vector3.ZERO, Vector3(cos(a), 0.03, sin(a)) * r.randf_range(0.4, 1.0), 0.05, 0.01, "weed")
	return n


## Everything that only stands about. It is there from the start: the place looks
## like his before he comes.
static func dress(into: Node3D, line: Dictionary, lv: Node3D, centre: Vector3, ring_r: float) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = hash(str(centre))
	var all := Node3D.new()
	for q in line.get("round", []) if not lv.plan.boss.has("yard") else []:
		var turn := r.randf() * TAU
		for i in int(q[1]):
			var a := turn + TAU * (i + r.randf_range(-0.22, 0.22)) / float(q[1])
			var at := centre + Vector3(cos(a), 0, sin(a)) * (ring_r + r.randf_range(1.6, 3.0))
			# nothing between the eye and the fight
			if Vector2(at.x - centre.x, at.z - centre.z).normalized().dot(Vector2(-0.7071, -0.7071)) > 0.35 or lv.world.over_river(at.x, at.z):
				continue
			var n := _tall(q[0], float(q[2]) * r.randf_range(0.85, 1.15), r)
			n.position = Vector3(at.x, lv.height_at(at.x, at.z), at.z)
			n.rotation.y = -a + PI * 0.5 + r.randf_range(-0.25, 0.25)
			all.add_child(n)
	for q in line.get("lies", []):
		for i in int(q[1]):
			var a := r.randf() * TAU
			var at := centre + Vector3(cos(a), 0, sin(a)) * ring_r * sqrt(r.randf_range(0.16, 0.86))
			var n := Node3D.new()
			n.position = Vector3(at.x, lv.height_at(at.x, at.z) + (-0.28 if q[0] == "arrows" else 0.02), at.z) # arrows stick in the ground, on a slope too
			var g: Vector2 = lv.world.grad(at.x, at.z)
			n.quaternion = Quaternion(Vector3.UP, Vector3(-g.x, 1, -g.y).normalized())
			n.add_child(_low(q[0], r))
			all.add_child(n)
	_as_one(all, into)
	if line.has("light"): # a dark place, but both fighters are to be seen
		var l := OmniLight3D.new()
		l.light_color = Color(line.light[0], line.light[1], line.light[2])
		l.light_energy = line.light[3]
		l.omni_range = 24.0
		l.omni_attenuation = 0.7
		l.position = centre + Vector3(0, 9.0, 0)
		into.add_child(l)
	if line.has("floor"):
		into.add_child(_floor(line.floor, lv, centre, ring_r))


## Hundreds of rods and leaves become one mesh for each material.
static func _as_one(all: Node3D, into: Node3D) -> void:
	var by := {}
	var walk := func(n: Node3D, xf: Transform3D, again: Callable) -> void:
		xf = xf * n.transform
		if n is MeshInstance3D and n.mesh:
			var m: Material = n.material_override
			if not by.has(m):
				by[m] = SurfaceTool.new()
				by[m].begin(Mesh.PRIMITIVE_TRIANGLES)
			by[m].append_from(n.mesh, 0, xf)
		for c in n.get_children():
			again.call(c, xf, again)
	walk.call(all, Transform3D(), walk)
	for m in by:
		var one := MeshInstance3D.new()
		one.mesh = by[m].commit()
		one.material_override = m
		into.add_child(one)
	all.free()


# ------------------------------------------------------------------ what is drawn on the earth
static func _floor(q: Array, lv: Node3D, centre: Vector3, ring_r: float) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var far := int(ceil(ring_r)) + 1
	var cx := int(round(centre.x))
	var cz := int(round(centre.z))
	var wide := far * 2 + 1
	for j in wide:
		for i in wide:
			var x := float(cx - far + i)
			var z := float(cz - far + j)
			st.set_uv(Vector2(x - centre.x, z - centre.z))
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(x, lv.height_at(x, z) + 0.035, z))
	for j in wide - 1:
		for i in wide - 1:
			var a := j * wide + i
			for v in [a, a + 1, a + wide, a + 1, a + wide + 1, a + wide]:
				st.add_index(v)
	st.generate_normals()
	var sh := Shader.new()
	sh.code = FLOOR
	var m := ShaderMaterial.new()
	m.shader = sh
	m.render_priority = -3
	m.set_shader_parameter("kind", FLOORS[q[0]])
	m.set_shader_parameter("ink", Vector3(q[1][0], q[1][1], q[1][2]))
	m.set_shader_parameter("strength", float(q[2]))
	m.set_shader_parameter("radius", ring_r)
	m.set_shader_parameter("worn", SliceArena._smoke())
	var out := MeshInstance3D.new()
	out.name = "Drawn"
	out.mesh = st.commit()
	out.material_override = m
	out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return out


## Old lines, trodden and burnt into the earth: never as bright as a warning.
const FLOOR := """
shader_type spatial;
render_mode depth_draw_never, specular_disabled;
uniform sampler2D worn : repeat_enable;
uniform int kind = 1;
uniform vec3 ink = vec3(0.0);
uniform float strength = 0.6;
uniform float radius = 14.5;

float line(float d, float w) {
	float soft = max(fwidth(d), 0.012);
	return 1.0 - smoothstep(w, w + soft * 1.5, abs(d));
}

void fragment() {
	vec2 p = UV;
	float n1 = texture(worn, p * 0.045).r;
	float n2 = texture(worn, p * 0.17 + 0.3).r;
	float r = length(p);
	float a = atan(p.y, p.x);
	float s = 0.0;
	if (kind == 1) { // roots that all run to the middle
		for (int i = 0; i < 2; i++) {
			float k = 9.0 + float(i) * 8.0;
			float w = a * k / TAU + sin(r * (0.8 + float(i) * 0.5) + float(i) * 2.0) * 0.17 + (n1 - 0.5) * 1.6;
			float d = abs(fract(w) - 0.5) * TAU * r / k;
			s = max(s, 1.0 - smoothstep(0.05, 0.2 + r * 0.012, d));
		}
		s *= smoothstep(0.8, 3.0, r);
	} else if (kind == 2) { // a lotus in rings
		float pet = abs(sin(a * 8.0));
		s = max(line(r - 1.4, 0.05), max(line(r - (2.2 + 1.7 * sqrt(pet)), 0.055), line(r - 4.4, 0.08)));
		pet = abs(sin(a * 16.0));
		s = max(s, max(line(r - (6.0 + 1.6 * sqrt(pet)), 0.055), max(line(r - 8.2, 0.08), line(r - 8.6, 0.03))));
		s = max(s, max(line(r - (10.6 + 1.2 * sqrt(abs(sin(a * 24.0)))), 0.05), line(r - 12.6, 0.1)));
	} else if (kind == 3) { // two serpents wound round one another
		for (int i = 0; i < 2; i++) {
			float turn = a / TAU + float(i) * 0.5;
			float d = (fract(r * 0.17 - turn + sin(a * 3.0 + r) * 0.03) - 0.5) / 0.17;
			float body = 1.0 - smoothstep(0.36, 0.42, abs(d));
			float along = r * a * 1.2 + r * 5.0;
			float scale_ = abs(fract(along) - 0.5) + abs(d) * 0.9;
			s = max(s, body * (0.45 + 0.55 * step(0.32, scale_)));
		}
		s *= smoothstep(1.2, 2.4, r);
	} else if (kind == 4) { // the plan of a fire altar: square in square, the corners marked
		vec2 q = abs(p);
		float m = max(q.x, q.y);
		float dia = (q.x + q.y) * 0.7071;
		s = max(line(m - 2.0, 0.1), max(line(m - 2.6, 0.04), max(line(dia - 4.4, 0.07), line(m - 6.4, 0.1))));
		s = max(s, max(line(m - 7.0, 0.04), max(line(dia - 9.6, 0.07), line(r - 12.4, 0.1))));
		s = max(s, line(min(q.x, q.y), 0.05) * step(2.6, m) * step(m, 6.4));
		s = max(s, (1.0 - smoothstep(0.42, 0.5, length(q - vec2(6.4)))));
	} else if (kind == 5) { // torn up by hooves, round and round
		vec2 g = vec2(a * 9.0 + floor(r / 0.9) * 0.37, r / 0.9);
		vec2 c = fract(g) - 0.5;
		float h = fract(sin(dot(floor(g), vec2(12.9, 78.2))) * 43758.5);
		c = (c + (vec2(h, fract(h * 7.0)) - 0.5) * 0.45) * vec2(r / 9.0 * 1.4, 0.9);
		float d = length(c);
		s = smoothstep(0.1, 0.13, d) * (1.0 - smoothstep(0.2, 0.24, d)) * step(c.x, 0.1) * step(0.35, h) * smoothstep(4.0, 6.0, r);
	} else if (kind == 6) { // a wheel of ten spokes with teeth of flame
		float k = abs(fract(a * 10.0 / TAU) - 0.5) * TAU * r / 10.0;
		s = max(line(r - 3.0, 0.1), max(line(r - 3.5, 0.04), line(k, 0.07) * step(3.5, r) * step(r, 9.4)));
		s = max(s, max(line(r - 9.4, 0.1), line(r - 9.9, 0.04)));
		float t = fract(a * 30.0 / TAU);
		s = max(s, line(r - 10.2 - 2.0 * pow(t, 1.6), 0.06) );
	} else { // foam left by the last wave
		float w = r + sin(a * 5.0) * 0.5 + (n1 - 0.5) * 5.0;
		float tide = fract(w * 0.32 - TIME * 0.05);
		s = smoothstep(0.86, 0.97, tide) * (1.0 - smoothstep(0.97, 1.0, tide)) + 0.25 * smoothstep(0.55, 0.9, tide) * n2;
	}
	float gone = smoothstep(0.36, 0.62, n1 * 0.45 + n2 * 0.55);
	ALBEDO = ink;
	ROUGHNESS = 0.9;
	ALPHA = s * mix(0.08, 1.0, gone) * strength * (1.0 - smoothstep(radius - 1.4, radius, r));
}
"""
