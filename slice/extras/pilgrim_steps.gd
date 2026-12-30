extends SliceExtra
## An old processional stair: worn slabs laid up a slope, each a little higher than the ground, with a carved lotus
## on every fourth and low kerb stones between which grass grows. "way": [[x, z], ...], "wide", "every" (metres).

func first() -> Dictionary:
	return {"way": [], "wide": 3.4, "every": 1.15}


func keeps_clear(x: float, z: float) -> bool:
	for i in d.way.size() - 1:
		var a := Vector2(d.way[i][0], d.way[i][1])
		var b := Vector2(d.way[i + 1][0], d.way[i + 1][1])
		if Geometry2D.get_closest_point_to_segment(Vector2(x, z), a, b).distance_to(Vector2(x, z)) < d.wide * 0.5 + 0.8:
			return true
	return false


func begin() -> void:
	var stone := StandardMaterial3D.new()
	stone.albedo_texture = lv._tex("mossy_rock/mossy_rock_diff_1k.jpg")
	stone.albedo_color = Color(1.0, 0.93, 0.80)
	stone.uv1_triplanar = true
	stone.uv1_world_triplanar = true
	stone.uv1_scale = Vector3.ONE * 0.5
	stone.roughness = 0.9
	stone.vertex_color_use_as_albedo = true
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 0
	for i in d.way.size() - 1:
		var a := Vector2(d.way[i][0], d.way[i][1])
		var b := Vector2(d.way[i + 1][0], d.way[i + 1][1])
		var go := (b - a).normalized()
		var yaw := atan2(go.x, go.y)
		var steps := maxi(int(a.distance_to(b) / d.every), 1)
		for k in steps:
			var c := a + go * (k + 0.5) * a.distance_to(b) / steps
			var luck := SliceRealm.luck(c.x, c.y)
			var half := Vector2(float(d.wide) * (0.5 - 0.05 * luck), float(d.every) * 0.5 - 0.03)
			var low := INF
			var high := -INF
			for q in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2.ZERO]:
				var w: Vector2 = c + (q * half).rotated(-yaw)
				low = minf(low, lv.height_at(w.x, w.y))
				high = maxf(high, lv.height_at(w.x, w.y))
			var top := high + 0.10
			lv.world.add_box(c, half, yaw, low - 0.4, top)
			var xf := Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.FORWARD, (luck - 0.5) * 0.02), Vector3(c.x, top, c.y))
			_slab(st, xf, half, top - low + 0.4)
			for s in [-1.0, 1.0]: # kerbs, some sunk, some gone
				if SliceRealm.luck(c.x * s, c.y + 3.0) > 0.25:
					_slab(st, xf * Transform3D(Basis(), Vector3(s * (half.x + 0.16), 0.16 - 0.2 * luck, 0)), Vector2(0.15, half.y * 0.96), 0.9)
			if n % 4 == 1:
				_lotus(st, xf, 0.42)
			n += 1
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = stone
	m.top_level = true # its places are those of the land
	add_child(m)


static func _quad(st: SurfaceTool, xf: Transform3D, p: Array, shade: float) -> void:
	st.set_color(Color(shade, shade, shade))
	st.set_smooth_group(-1)
	for i in [0, 1, 2, 0, 2, 3]:
		st.add_vertex(xf * (p[i] as Vector3))


## A block with worn, sloping edges; its top lies at 0.
static func _slab(st: SurfaceTool, xf: Transform3D, h: Vector2, deep: float) -> void:
	var e := 0.07
	var t := [Vector3(-h.x + e, 0, -h.y + e), Vector3(h.x - e, 0, -h.y + e), Vector3(h.x - e, 0, h.y - e), Vector3(-h.x + e, 0, h.y - e)]
	var u := [Vector3(-h.x, -e, -h.y), Vector3(h.x, -e, -h.y), Vector3(h.x, -e, h.y), Vector3(-h.x, -e, h.y)]
	_quad(st, xf, t, 1.0)
	for i in 4:
		var j := (i + 1) % 4
		_quad(st, xf, [u[i], u[j], t[j], t[i]], 0.92)
		var down := Vector3(0, e - deep, 0)
		_quad(st, xf, [u[i] + down, u[j] + down, u[j], u[i]], 0.72)


static func _lotus(st: SurfaceTool, xf: Transform3D, r: float) -> void:
	for ring in [[r, 8, 0.0], [r * 0.6, 8, 0.39]]:
		for i in ring[1]:
			var a: float = i * TAU / ring[1] + ring[2]
			var at := func(k: float, w: float, y: float) -> Vector3: return Vector3(cos(a + w) * ring[0] * k, y, sin(a + w) * ring[0] * k)
			st.set_smooth_group(-1)
			for tri in [[at.call(0.35, 0.0, 0.05), at.call(0.72, -0.3, 0.012), at.call(1.0, 0.0, 0.012)], [at.call(0.35, 0.0, 0.05), at.call(1.0, 0.0, 0.012), at.call(0.72, 0.3, 0.012)]]:
				st.set_color(Color(1.12, 1.05, 0.92))
				for p in tri:
					st.add_vertex(xf * (p as Vector3))
