class_name SliceHerbMountain
extends Node3D
## The mountain of the healing herbs, whole, torn out of the earth: ridges of rock with snow on the highest,
## forest on the slopes, a waterfall, the glow of the herbs, and under it the broken root that lies on Hanuman's
## palm. At size 1 it is 9 m high and 10 m wide; y = 0 is the ground it stood on, its root ends at ROOT.

const ROOT := -2.3
const SEG := 60
const RINGS := 26
const PEAKS := [[0.3, -0.3, 9.4, 5.6], [-2.0, 0.9, 6.9, 3.9], [2.4, 0.9, 5.7, 3.6], [0.9, -2.5, 6.3, 3.6], [-1.9, -2.0, 5.0, 3.2], [0.2, 2.7, 3.7, 2.7]] ## x, z, how high, how wide

static var _kept := {} ## made once, shown as often as it is needed

var _fine := FastNoiseLite.new()
var _rng := RandomNumberGenerator.new()


func _init(lv: SliceLevel) -> void:
	_fine.seed = 5
	_fine.frequency = 0.42
	_fine.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	_fine.fractal_octaves = 3
	_rng.seed = 11
	if _kept.is_empty():
		_kept.rock = _rock()
		_kept.water = _water()
		_kept.trees = _trees()
		_kept.herbs = _herbs()
	_mesh(_kept.rock)
	_mesh(_kept.water)
	for m: MultiMesh in _kept.trees + [_kept.herbs]:
		var n := MultiMeshInstance3D.new()
		n.multimesh = m
		add_child(n)
	_woods(lv)
	var l := OmniLight3D.new() # the herbs shine
	l.light_color = Color(1.0, 0.93, 0.62)
	l.light_energy = 1.2
	l.omni_range = 5.0
	l.position = Vector3(1.2, 4.6, 3.0)
	add_child(l)


func _mesh(m: Mesh) -> void:
	var n := MeshInstance3D.new()
	n.mesh = m
	add_child(n)


## How far it reaches in this direction.
func _rim(a: float) -> float:
	return 4.75 + 0.45 * sin(a * 3.0 + 0.7) + 0.3 * sin(a * 7.0 + 2.0)


func _high(x: float, z: float) -> float:
	var h := 0.0
	for p in PEAKS:
		var v := Vector2(x - p[0], z - p[1])
		var d := v.length() / float(p[3])
		if d < 1.0:
			var spurs := 1.0 + 0.20 * cos(atan2(v.y, v.x) * 5.0 + p[2]) * smoothstep(0.08, 0.5, d) # ridges run down from every top
			h = maxf(h, float(p[2]) * pow(1.0 - d, 1.42) * spurs)
	var edge := clampf(1.0 - Vector2(x, z).length() / _rim(atan2(z, x)), 0.0, 1.0)
	h += (_fine.get_noise_2d(x, z) + 0.35) * 0.85 * smoothstep(0.0, 0.25, edge)
	return maxf(h, 0.15) * smoothstep(-0.12, 0.2, edge) + 0.1


func _broad(x: float, z: float) -> float:
	return sin(x * 1.3 + z * 0.7) * 0.5 + sin(z * 1.9 - x * 0.6 + 2.0) * 0.5


func _at(r_: int, s: int) -> Vector3:
	var a := TAU * (s + (0.5 if r_ % 2 else 0.0)) / SEG
	var k := float(r_) / RINGS
	var w := _rim(a) * k
	var x := cos(a) * w
	var z := sin(a) * w
	return Vector3(x, _high(x, z), z)


## Its broken foot: earth and stone, always narrower.
func _under(r_: int, s: int) -> Vector3:
	var a := TAU * s / SEG
	var k: float = [1.0, 0.93, 0.70, 0.46, 0.24, 0.07][r_]
	var y: float = [0.1, -0.45, -0.85, -1.35, -1.85, ROOT][r_]
	if r_ == 0:
		return _at(RINGS, s)
	var rough := sin(s * 2.4 + r_ * 1.9) * 0.10 + sin(s * 5.1 + r_) * 0.06
	return Vector3(cos(a), 0, sin(a)) * _rim(a) * (k + rough * k) + Vector3.UP * (y + (rough * 1.6 if r_ < 5 else 0.0))


func _rock() -> ArrayMesh:
	# one surface a colour: the game's looks keep a plain colour, not one painted on the corners
	var kinds := [Color(0.22, 0.23, 0.26), Color(0.30, 0.30, 0.33), Color(0.39, 0.40, 0.42), Color(0.93, 0.95, 0.98), Color(0.09, 0.20, 0.07), Color(0.14, 0.26, 0.10), Color(0.20, 0.31, 0.12), Color(0.15, 0.12, 0.095), Color(0.20, 0.16, 0.125)]
	var tools: Array[SurfaceTool] = []
	for k in kinds:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_smooth_group(-1)
		tools.append(st)
	var put := func(a: Vector3, b: Vector3, c: Vector3, below: bool) -> void:
		var n := (c - a).cross(b - a)
		if n.length() < 0.00001:
			return
		n = n.normalized()
		var h := (a.y + b.y + c.y) / 3.0
		var luck := _rng.randf()
		var k := 7 if luck < 0.6 else 8
		if below:
			if luck > 0.82:
				k = 0
		elif h > 6.7 and n.y > 0.28:
			k = 3
		elif n.y < 0.41 + _broad(a.x, a.z) * 0.12 or h > 5.9: # bare rock: the side in the sun is paler
			k = 2 if n.x + n.z > 0.75 else (0 if n.x + n.z < -0.2 else 1)
		else: # woods and meadows, in patches and not triangle by triangle
			var q := _broad(b.z + 9.0, b.x)
			k = 4 if q < -0.12 else (5 if q < 0.22 else 6)
		for v in [a, b, c]:
			tools[k].add_vertex(v)
	for r_ in RINGS:
		for s in SEG:
			var a := _at(r_, s)
			var b := _at(r_, s + 1)
			var c := _at(r_ + 1, s)
			var e := _at(r_ + 1, s + 1)
			if r_ % 2:
				put.call(a, b, e, false)
				put.call(a, e, c, false)
			else:
				put.call(a, b, c, false)
				put.call(b, e, c, false)
	for r_ in 5:
		for s in SEG:
			var a := _under(r_, s)
			var b := _under(r_, s + 1)
			var c := _under(r_ + 1, s)
			var e := _under(r_ + 1, s + 1)
			put.call(a, b, c, true)
			put.call(b, e, c, true)
	for s in SEG:
		put.call(_under(5, s), _under(5, s + 1), Vector3(0, ROOT, 0), true)
	var mesh := ArrayMesh.new()
	for k in kinds.size():
		tools[k].generate_normals()
		tools[k].commit(mesh)
		var mat: StandardMaterial3D = SliceArsenal._mat(kinds[k], 0.95, 0.0)
		if k != 3: # real stone, fine enough for a whole mountain
			mat = SliceRockwork.stuff((kinds[k] as Color) * 2.1).duplicate()
			mat.uv1_scale = Vector3.ONE * 0.9
			mat.normal_scale = 1.4
			mat.vertex_color_use_as_albedo = false
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mesh.surface_set_material(mesh.get_surface_count() - 1, mat)
	return mesh


## A stream down the valley between two tops, and over the edge into the air.
func _water() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: Array[Vector3] = []
	var a := 1.02
	for i in 26:
		var w := lerpf(1.7, _rim(a) + 0.04, i / 25.0)
		var turn := a + sin(i * 0.7) * 0.035
		pts.append(Vector3(cos(turn) * w, _high(cos(turn) * w, sin(turn) * w) + 0.07, sin(turn) * w))
	var out := Vector3(cos(a), 0, sin(a))
	for i in 7: # it falls, and is blown thin
		pts.append(pts[25] + out * (0.10 + 0.05 * i) + Vector3.DOWN * (0.24 * (i + 1)))
	var side := Vector3(-sin(a), 0, cos(a))
	for i in pts.size() - 1:
		var w0 := (0.07 + 0.004 * i) * (1.0 if i < 26 else 1.0 - (i - 25) * 0.13)
		var w1 := (0.07 + 0.004 * (i + 1)) * (1.0 if i + 1 < 26 else 1.0 - (i - 24) * 0.13)
		for v in [pts[i] - side * w0, pts[i] + side * w0, pts[i + 1] - side * w1, pts[i + 1] - side * w1, pts[i] + side * w0, pts[i + 1] + side * w1]:
			st.add_vertex(v)
	st.generate_normals()
	var mat: StandardMaterial3D = SliceArsenal._mat(Color(0.86, 0.94, 0.98), 0.35, 0.0)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.emission_enabled = true
	mat.emission = Color(0.55, 0.65, 0.7)
	mat.emission_energy_multiplier = 0.08
	st.set_material(mat)
	return st.commit()


func _many(mesh: Mesh, c: Color, spots: Array, glow := 0.0) -> MultiMesh:
	var mat: StandardMaterial3D = SliceArsenal._mat(c, 0.9, 0.0)
	if glow > 0.0:
		mat.emission_enabled = true
		mat.emission = c
		mat.emission_energy_multiplier = glow
	mesh.surface_set_material(0, mat)
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.mesh = mesh
	m.instance_count = spots.size()
	for i in spots.size():
		m.set_instance_transform(i, spots[i])
	return m


## A place on its slopes, and how steep it is there.
func _spot(low: float, high: float) -> Array:
	for i in 60:
		var a := _rng.randf() * TAU
		var w := _rim(a) * sqrt(_rng.randf()) * 0.96
		var x := cos(a) * w
		var z := sin(a) * w
		var h := _high(x, z)
		var n := Vector3(_high(x - 0.1, z) - _high(x + 0.1, z), 0.2, _high(x, z - 0.1) - _high(x, z + 0.1)).normalized()
		if h >= low and h <= high and n.y > 0.33:
			return [Vector3(x, h, z), n.y]
	return []


func _trees() -> Array:
	var out := []
	var tones := [Color(0.05, 0.13, 0.06), Color(0.08, 0.18, 0.07)]
	for k in 2:
		var spots := []
		for i in 380:
			var p := _spot(0.1, 6.2)
			if p.is_empty():
				continue
			var tall := _rng.randf_range(0.26, 0.50) * (1.0 - (p[0] as Vector3).y * 0.06)
			spots.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(tall, tall, tall)), p[0] + Vector3.UP * tall * 0.42))
		var mesh := CylinderMesh.new() # firs
		mesh.top_radius = 0.0
		mesh.bottom_radius = 0.26
		mesh.height = 1.1
		mesh.radial_segments = 6
		mesh.rings = 1
		out.append(_many(mesh, tones[k], spots))
	return out


## Leafy trees, the game's own, as small as they look on a whole mountain.
func _woods(lv: SliceLevel) -> void:
	var e := SliceSeaWonders.tree_parts(lv, "k_peepal")
	var spots: Array[Transform3D] = []
	for i in 190:
		var p := _spot(0.1, 5.2)
		if not p.is_empty():
			spots.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * _rng.randf_range(0.45, 0.85) / float(e.h)), p[0] - Vector3.UP * 0.05))
	for q in e.parts:
		var m := MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.mesh = q[0]
		m.instance_count = spots.size()
		for i in spots.size():
			m.set_instance_transform(i, spots[i] * (q[1] as Transform3D))
		var n := MultiMeshInstance3D.new()
		n.multimesh = m
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)


func _herbs() -> MultiMesh:
	var spots := []
	for i in 70:
		var p := _spot(1.2, 7.2)
		if not p.is_empty():
			spots.append(Transform3D(Basis().scaled(Vector3.ONE * _rng.randf_range(0.6, 1.3)), p[0] + Vector3.UP * 0.05))
	var ball := SphereMesh.new()
	ball.radius = 0.055
	ball.height = 0.11
	ball.radial_segments = 6
	ball.rings = 3
	return _many(ball, Color(1.0, 0.9, 0.5), spots, 2.5)
