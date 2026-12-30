extends SliceExtra
## A dry river canyon cut into high ground: arms that fork and join, walls of flaking shale that nobody can climb, and the
## signs water has left, by which the living arm is told from the dead one.
##   ways:  [{"way": [[x, z, height, half width], ...], "stones": "round" (water ran here), "sharp" (it never did), "both",
##            "roots": true (dead roots reach down for the water), "drift": true (bleached sticks along the walls, thrown up by high water)}]
##   rooms: [[x, z, radius, height]]   walls: how high the rock stands over the bed
##   cliff: [z, metres]: from this z on the rock is so much higher still (a dry fall)

const ROUND_COLOURS := [Color(0.40, 0.385, 0.36), Color(0.27, 0.265, 0.26), Color(0.50, 0.46, 0.40), Color(0.34, 0.29, 0.25), Color(0.22, 0.225, 0.235)]

var _segs: Array = [] ## {a, b, ha, hb, ra, rb}
var _rng := RandomNumberGenerator.new()


func first() -> Dictionary:
	return {"ways": [], "rooms": [], "walls": 14.0, "cliff": [], "holds": false}


func shape(w: SliceWorld) -> void:
	for q in d.ways:
		for i in q.way.size() - 1:
			var a: Array = q.way[i]
			var b: Array = q.way[i + 1]
			_segs.append({"a": Vector2(a[0], a[1]), "b": Vector2(b[0], b[1]), "ha": float(a[2]), "hb": float(b[2]), "ra": float(a[3]), "rb": float(b[3])})
	for r in d.rooms:
		_segs.append({"a": Vector2(r[0], r[1]), "b": Vector2(r[0], r[1]), "ha": float(r[3]), "hb": float(r[3]), "ra": float(r[2]), "rb": float(r[2])})
	var row := w.wide + 1
	for j in w.deep + 1:
		for i in row:
			var p := Vector2(w.x0 + i, w.z0 + j)
			var n := w._edge.get_noise_2d(p.x * 0.8, p.y * 0.8) * 1.5 + w._edge.get_noise_2d(p.x * 2.3 + 50.0, p.y * 2.3) * 0.6
			var f := floor_near(p)
			var off: float = f.x - n
			var y: float = f.y + w._noise.get_noise_2d(p.x * 1.4, p.y * 1.4) * 0.18
			if off > 0.0: # three shelves of rock, and rolling grey hills behind
				var high := float(d.walls)
				y += high * (0.55 * smoothstep(0.0, 1.7, off) + 0.30 * smoothstep(3.4 + n, 5.2 + n, off) + 0.15 * smoothstep(8.0 - n, 10.0 - n, off))
				y += (w._roll.get_noise_2d(p.x, p.y) * 5.0 + 1.0) * smoothstep(9.0, 20.0, off)
				if not d.cliff.is_empty():
					var up := p.y - float(d.cliff[0]) + n * 0.8
					y += (float(d.cliff[1]) - high) * (0.7 * smoothstep(0.0, 2.0, up) + 0.3 * smoothstep(5.0, 7.5, up))
			w.heights[j * row + i] = y


## x: metres from the edge of the nearest bed (below 0: in it), y: the height of the bed there.
func floor_near(p: Vector2) -> Vector2:
	var best := INF
	var y := 0.0
	var sum := 0.0
	var all := 0.0
	for s in _segs:
		var ab: Vector2 = s.b - s.a
		var k := clampf((p - s.a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		var off: float = p.distance_to(s.a + ab * k) - lerpf(s.ra, s.rb, k)
		var h: float = lerpf(s.ha, s.hb, k)
		if off < best:
			best = off
			y = h
		if off < 40.0:
			var m := 1.0 / pow(maxf(off, 0.4), 3.0)
			sum += h * m
			all += m
	return Vector2(best, y if best < 0.4 or all == 0.0 else sum / all)


func rock_holds(_p: Vector3) -> int:
	return 0 if d.holds else -1


## Trees stand on the heights and at the foot of the walls, not in the bed, where they would hide him.
func keeps_clear(x: float, z: float) -> bool:
	return floor_near(Vector2(x, z)).x < 1.0


# ------------------------------------------------------------------ the signs of the water
func begin() -> void:
	_rng.seed = 48
	var soft: Array[Transform3D] = []
	var hard: Array[Transform3D] = []
	var wood: Array[Transform3D] = []
	for q in d.ways:
		for i in q.way.size() - 1:
			var a := Vector2(q.way[i][0], q.way[i][1])
			var b := Vector2(q.way[i + 1][0], q.way[i + 1][1])
			var half: float = minf(q.way[i][3], q.way[i + 1][3])
			var kind: String = q.get("stones", "")
			if kind in ["round", "both"]:
				_strew(a, b, half * 0.55, soft, true)
			if kind in ["sharp", "both"]:
				_strew(a, b, half * 0.85, hard, false)
			if q.get("roots", false):
				_roots(a, b)
		if q.get("drift", false):
			_drift(q.way, wood)
	_lay(soft, _pebble(), ROUND_COLOURS)
	_lay(wood, _stick(), [Color(0.60, 0.56, 0.50), Color(0.50, 0.46, 0.41), Color(0.68, 0.64, 0.56)])
	_lay(hard, _shard(), [Color(0.33, 0.28, 0.25), Color(0.42, 0.35, 0.30), Color(0.27, 0.24, 0.23)])


func _strew(a: Vector2, b: Vector2, wide: float, out: Array[Transform3D], round_: bool) -> void:
	var on := (b - a).normalized()
	for i in int(a.distance_to(b) * (13.0 if round_ else 4.0)):
		var u := _rng.randf() * a.distance_to(b)
		# water lays its stones in long bands, what breaks off a wall lies anyhow
		var v := (sin(u * 0.16 + 1.0) * 0.4 + _rng.randfn(0.0, 0.24)) * wide if round_ else _rng.randf_range(-1.0, 1.0) * wide
		var p := a + on * u + on.orthogonal() * v
		var s := lerpf(0.07, 0.40, pow(_rng.randf(), 3.6)) * (1.0 if round_ else 1.25)
		var bas := Basis(Vector3.UP, atan2(on.x, on.y) + _rng.randfn(0.0, 0.3)) if round_ else Basis.from_euler(Vector3(_rng.randf_range(-0.5, 0.5), _rng.randf() * TAU, _rng.randf_range(-0.5, 0.5)))
		bas = bas.scaled_local(Vector3(s, s * (_rng.randf_range(0.42, 0.66) if round_ else 0.9), s * (_rng.randf_range(1.0, 1.5) if round_ else 1.0)))
		out.append(Transform3D(bas, Vector3(p.x, lv.height_at(p.x, p.y) + s * 0.06, p.y)))


func _lay(list: Array[Transform3D], mesh: Mesh, colours: Array) -> void:
	if list.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, list[i])
		mm.set_instance_color(i, (colours[i % colours.size()] as Color).lightened(_rng.randf() * 0.12))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = lv._tex("sandstone_cracks/sandstone_cracks_diff_1k.jpg")
	m.vertex_color_is_srgb = true
	m.albedo_color = Color(1.25, 1.25, 1.25)
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * 0.6
	m.roughness = 0.9
	n.material_override = m
	n.set_meta("dressed", true)
	lv.add_child(n)


static func _pebble() -> Mesh:
	var s := SphereMesh.new()
	s.radius = 1.0
	s.height = 2.0
	s.radial_segments = 12
	s.rings = 7
	return s


## A splinter of shale: thin, long, all edges.
static func _shard() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var low := [Vector3(-0.9, -0.25, -0.5), Vector3(0.6, -0.3, -0.75), Vector3(1.05, -0.2, 0.25), Vector3(0.1, -0.3, 0.8), Vector3(-0.8, -0.2, 0.45)]
	var top := [Vector3(-0.45, 0.35, -0.2), Vector3(0.35, 0.75, -0.4), Vector3(0.6, 0.45, 0.1), Vector3(0.05, 0.4, 0.4), Vector3(-0.5, 0.3, 0.2)]
	for i in 5:
		var k := (i + 1) % 5
		for v in [low[i], top[i], low[k], low[k], top[i], top[k]]:
			st.add_vertex(v)
	for i in range(1, 4):
		for v in [top[0], top[i + 1], top[i]]:
			st.add_vertex(v)
	st.generate_normals()
	return st.commit()


## Dead roots that hang over the edge of the bed and reach for where the water was.
func _roots(a: Vector2, b: Vector2) -> void:
	var on := (b - a).normalized()
	var u := 2.0
	while u < a.distance_to(b) - 1.0:
		var side: Vector2 = on.orthogonal() * (1.0 if _rng.randf() < 0.5 else -1.0)
		var c := a + on * u
		var k := 0.0
		while k < 16.0 and lv.height_at(c.x + side.x * k, c.y + side.y * k) < lv.height_at(c.x, c.y) + 3.4:
			k += 0.25
		if k < 15.0:
			for i in 4:
				_root(c + side * (k + 0.2) + on * (i - 1.5) * 0.7, c + on * (_rng.randf_range(-1.6, 1.6)) + side * k * _rng.randf_range(0.30, 0.62), _rng.randf_range(0.10, 0.19))
		u += _rng.randf_range(5.0, 7.0)


func _root(from: Vector2, to: Vector2, r: float) -> void:
	var pts: Array[Vector3] = []
	var bend := _rng.randf_range(-0.7, 0.7)
	for i in 15:
		var k := i / 14.0
		var p := from.lerp(to, k) + (to - from).orthogonal() * 0.22 * sin(k * PI * 1.6) * bend
		pts.append(Vector3(p.x, lv.height_at(p.x, p.y) + r * lerpf(0.7, 0.15, k), p.y))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const C := 7
	for i in 14:
		for j in C:
			var q := [[i, j], [i + 1, j], [i, j + 1], [i, j + 1], [i + 1, j], [i + 1, j + 1]]
			for e in q:
				var t: Vector3 = (pts[mini(e[0] + 1, 14)] - pts[maxi(e[0] - 1, 0)]).normalized()
				var side := t.cross(Vector3.UP).normalized()
				var out := side.rotated(t, TAU * e[1] / C)
				st.set_normal(out)
				st.set_uv(Vector2(float(e[1]) / C, e[0] * 0.3))
				st.add_vertex(pts[e[0]] + out * r * lerpf(1.0, 0.16, e[0] / 14.0))
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_texture = lv._tex("dead_tree_trunk/textures/dead_tree_trunk_diff_1k.jpg")
	m.albedo_color = Color(0.85, 0.78, 0.70)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	n.material_override = m
	n.set_meta("dressed", true)
	lv.add_child(n)


## What the river threw up when it stood high: bleached sticks in a row along the foot of both walls.
func _drift(way: Array, out: Array[Transform3D]) -> void:
	for i in way.size() - 1:
		var a := Vector2(way[i][0], way[i][1])
		var b := Vector2(way[i + 1][0], way[i + 1][1])
		var on := (b - a).normalized()
		for s: float in [-1.0, 1.0]:
			for j in int(a.distance_to(b) * 9.0):
				var c := a + on * _rng.randf() * a.distance_to(b)
				var side: Vector2 = on.orthogonal() * s
				var k := 1.0
				while k < 12.0 and lv.height_at(c.x + side.x * k, c.y + side.y * k) < floor_near(c).y + 0.55:
					k += 0.2
				var p := c + side * (k - 0.75 + _rng.randfn(0.0, 0.16))
				var y := lv.height_at(p.x, p.y)
				if k > 11.0 or absf(lv.height_at(p.x + side.x * 0.4, p.y + side.y * 0.4) - y) > 0.5:
					continue
				var long := _rng.randf_range(0.25, 0.95)
				var bas := Basis.from_euler(Vector3(_rng.randfn(0.0, 0.10), atan2(on.x, on.y) + _rng.randfn(0.0, 0.45), 0)).scaled_local(Vector3(0.035, 0.035, long * 0.5) * (1.0 + _rng.randf() * 0.7))
				out.append(Transform3D(bas, Vector3(p.x, y + 0.04 + _rng.randf() * 0.08, p.y)))


static func _stick() -> Mesh:
	var c := CylinderMesh.new()
	c.top_radius = 0.6
	c.bottom_radius = 1.0
	c.height = 2.0
	c.radial_segments = 6
	c.rings = 1
	var st := SurfaceTool.new()
	st.append_from(c, 0, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	return st.commit()
