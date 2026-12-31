class_name SliceRockwork
extends RefCounted
## Broken rock that moves: slabs that fall or slide, stones that sink. Cut in flat faces, its grain stays on it while it goes.

static var _mats := {}


## Rock whose grain moves with it (granite.gdshader takes it from the place in the world).
static func stuff(tint := Color(0.62, 0.57, 0.5), wet := 0.0) -> StandardMaterial3D:
	var key := "%s %s" % [tint, wet]
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://slice/assets/env/granite/rock_boulder_dry_diff_1k.jpg")
		m.albedo_color = tint
		m.normal_enabled = true
		m.normal_texture = load("res://slice/assets/env/granite/rock_boulder_dry_nor_gl_1k.jpg")
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * 0.35
		m.roughness = lerpf(0.92, 0.25, wet)
		m.vertex_color_use_as_albedo = true
		_mats[key] = m
	return _mats[key]


## A block hewn by nobody: a box with its corners broken off and its faces uneven. Its middle is at 0.
static func slab(size: Vector3, seed_ := 1, rough := 0.12) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var outline: Array[Vector2] = []
	var n := 14
	for i in n:
		var a := TAU * i / n
		var c := Vector2(cos(a), sin(a))
		var k := pow(pow(absf(c.x), 5.0) + pow(absf(c.y), 5.0), -0.2) # a square with worn corners
		outline.append(c * k * Vector2(size.x, size.z) * 0.5 * (1.0 - rng.randf() * rough))
	return column(outline, [[size.y * 0.5, 0.95], [size.y * 0.5 - 0.09, 1.0], [size.y * 0.05, 1.0 - rough * 0.3], [-size.y * 0.5, 0.86]], seed_, size.y * 0.1)


## A stone that stands in the sea: flat on top (at 0), broader and ragged below.
static func stack(r: float, deep: float, seed_ := 1) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var outline: Array[Vector2] = []
	for i in 11:
		outline.append(Vector2.from_angle(TAU * i / 11.0) * r * rng.randf_range(0.9, 1.12))
	return column(outline, [[0.0, 0.94], [-0.14, 1.02], [-0.8, 0.97], [-1.0, 1.1], [-deep * 0.45, 1.16], [-deep * 0.5, 1.34], [-deep, 1.6]], seed_, 0.3)


## Rings of one outline, one below the other: [height, how broad]. The top is flat; every face has an edge of its own.
static func column(outline: Array[Vector2], rings: Array, seed_: int, uneven: float) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_ + 99
	var n := outline.size()
	var rows: Array = []
	for j in rings.size():
		var row: Array[Vector3] = []
		for i in n:
			var o: Vector2 = outline[i] * float(rings[j][1]) * (1.0 if j < 1 else rng.randf_range(0.95, 1.05))
			row.append(Vector3(o.x, rings[j][0] + (0.0 if j < 1 else rng.randf_range(-uneven, uneven) * (0.25 if j == 1 else 1.0)), o.y))
		rows.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var tri := func(a: Vector3, b: Vector3, c: Vector3) -> void:
		var shade := rng.randf_range(0.86, 1.06)
		for v in [a, b, c]:
			st.set_color(Color(shade, shade, shade))
			st.add_vertex(v)
	for i in n:
		var k := (i + 1) % n
		tri.call(Vector3(0, rings[0][0], 0), rows[0][i], rows[0][k])
		tri.call(Vector3(0, rings[-1][0], 0), rows[-1][k], rows[-1][i])
		for j in rings.size() - 1:
			tri.call(rows[j][i], rows[j + 1][i], rows[j + 1][k])
			tri.call(rows[j][i], rows[j + 1][k], rows[j][k])
	st.generate_normals()
	return st.commit()


static func put(on: Node3D, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	on.add_child(m)
	return m
