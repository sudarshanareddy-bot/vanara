extends SliceExtra
## The dead banyan at the end of the canyon, seen from the first step on: one great trunk, bare boughs that reach far out, and the
## pillars its hanging roots once became. "high": metres to its highest twig.

var _st: SurfaceTool
var _rng := RandomNumberGenerator.new()


func first() -> Dictionary:
	return {"high": 24.0}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 5.0


func begin() -> void:
	_rng.seed = 9
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var foot := lv.ground(d.at)
	var h: float = d.high
	# the trunk is many stems grown into one
	for i in 7:
		var a := TAU * i / 7.0
		var out := Vector3(cos(a), 0, sin(a))
		_limb([out * 2.7 + Vector3(0, -1.2, 0), out * 1.5 + Vector3(0, 1.6, 0), out * 1.05 + Vector3(0, h * 0.2, 0), out * 1.3 + Vector3(0, h * 0.34, 0)], 1.25, 0.8)
	for i in 8:
		var a := TAU * (i + _rng.randf_range(-0.25, 0.25)) / 8.0
		var out := Vector3(cos(a), 0, sin(a))
		var far := h * _rng.randf_range(0.42, 0.62)
		var up := h * _rng.randf_range(0.58, 0.86)
		var from := out * 1.0 + Vector3(0, h * _rng.randf_range(0.26, 0.34), 0)
		var side := out.cross(Vector3.UP) * _rng.randf_range(-2.5, 2.5)
		var way := [from, from.lerp(out * far + Vector3(0, up, 0), 0.35) + side * 0.6 + Vector3(0, 1.2, 0), from.lerp(out * far + Vector3(0, up, 0), 0.7) + side, out * far + Vector3(0, up, 0)]
		_limb(way, 0.72, 0.16)
		_twigs(way[1], way[2], 0.30, 3, h * 0.20)
		_twigs(way[2], way[3], 0.22, 4, h * 0.17)
		if i % 2 == 0: # a root that came down from this bough and became a pillar
			var p: Vector3 = way[1].lerp(way[2], 0.5)
			var g := lv.height_at(foot.x + p.x, foot.z + p.z) - foot.y
			_limb([p, Vector3(p.x + 0.25, (p.y + g) * 0.5, p.z - 0.2), Vector3(p.x, g - 0.6, p.z)], 0.20, 0.32)
			lv.world.add_box(Vector2(foot.x + p.x, foot.z + p.z), Vector2(0.3, 0.3), 0.0, foot.y + g - 4.0, foot.y + p.y)
	var n := MeshInstance3D.new()
	n.mesh = _st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_texture = lv._tex("dead_tree_trunk/textures/dead_tree_trunk_diff_1k.jpg")
	m.albedo_color = Color(0.90, 0.87, 0.84)
	m.normal_enabled = true
	m.normal_texture = lv._tex("dead_tree_trunk/textures/dead_tree_trunk_nor_gl_1k.jpg")
	m.roughness = 1.0
	n.material_override = m
	n.set_meta("dressed", true)
	lv.add_child(n)
	n.position = foot
	lv.world.add_box(Vector2(foot.x, foot.z), Vector2(2.1, 2.1), 0.4, foot.y - 8.0, foot.y + h * 0.33)


func _twigs(a: Vector3, b: Vector3, r: float, many: int, long: float) -> void:
	for i in many:
		var p := a.lerp(b, _rng.randf_range(0.2, 1.0))
		var out := ((b - a).normalized() + Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-0.1, 0.9), _rng.randf_range(-1, 1))).normalized()
		var q := p + out * long * _rng.randf_range(0.7, 1.2)
		var bend := p.lerp(q, 0.5) + Vector3(_rng.randf_range(-0.5, 0.5), _rng.randf_range(-0.2, 0.6), _rng.randf_range(-0.5, 0.5))
		_limb([p, bend, q], r * 0.7, 0.03)
		for k in 2:
			var s := p.lerp(q, _rng.randf_range(0.45, 0.8))
			_limb([s, s + (out + Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-0.2, 0.8), _rng.randf_range(-1, 1))).normalized() * long * 0.45], r * 0.32, 0.02)


## A round limb along these points, from thick to thin.
func _limb(way: Array, r0: float, r1: float) -> void:
	var pts: Array[Vector3] = []
	var cu := Curve3D.new()
	for i in way.size():
		var t: Vector3 = (way[mini(i + 1, way.size() - 1)] - way[maxi(i - 1, 0)]) * 0.18
		cu.add_point(way[i], -t, t)
	var n := maxi(3, int(cu.get_baked_length() / 1.3))
	for i in n + 1:
		pts.append(cu.sample_baked(cu.get_baked_length() * i / n))
	var c := 9 if r0 > 0.5 else 6 if r0 > 0.12 else 4
	var x := (pts[1] - pts[0]).normalized().cross(Vector3(0.31, 0.2, 0.93)).normalized()
	var rings := []
	var along := 0.0
	for i in n + 1:
		var t := (pts[mini(i + 1, n)] - pts[maxi(i - 1, 0)]).normalized()
		x = (x - t * x.dot(t)).normalized()
		var y := t.cross(x)
		if i > 0:
			along += pts[i].distance_to(pts[i - 1])
		var row := []
		for j in c + 1:
			var a := TAU * j / c
			var o := x * cos(a) + y * sin(a)
			var r := lerpf(r0, r1, float(i) / n) * (1.0 + 0.13 * sin(a * 3.0 + along * 0.7))
			row.append([pts[i] + o * r, o, Vector2(float(j) / c * maxf(1.0, roundf(r0 * 3.0)), along * 0.35)])
		rings.append(row)
	for i in n:
		for j in c:
			for e in [rings[i][j], rings[i][j + 1], rings[i + 1][j], rings[i + 1][j], rings[i][j + 1], rings[i + 1][j + 1]]:
				_st.set_normal(e[1])
				_st.set_tangent(Plane(x, 1.0))
				_st.set_uv(e[2])
				_st.add_vertex(e[0])
