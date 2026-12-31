extends SliceExtra
## An old processional stair: worn slabs laid up a slope, each a little higher than the ground, with a carved lotus
## on every fourth and low kerb stones between which grass grows. "way": [[x, z], ...], "wide", "every" (metres).
## "landing": metres of level ground on each side of a turn (the climb must be level there): then it is a built stair,
## even treads set into the slope, an unbroken kerb and a round landing with a lotus at every turn.

func first() -> Dictionary:
	return {"way": [], "wide": 3.4, "every": 1.15, "landing": 0.0}


func keeps_clear(x: float, z: float) -> bool:
	if float(d.landing) > 0.0: # no grass on a landing
		for i in range(1, d.way.size() - 1):
			if Vector2(x, z).distance_to(Vector2(d.way[i][0], d.way[i][1])) < float(d.landing) + float(d.wide) * 0.5 + 1.2:
				return true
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
	if float(d.landing) > 0.0:
		_built(st)
	for i in (0 if float(d.landing) > 0.0 else d.way.size() - 1):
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


## The built stair: treads end "landing" metres before a turn, a round landing lies on the turn itself.
func _built(st: SurfaceTool) -> void:
	var reach := float(d.landing)
	var last: int = d.way.size() - 1
	for i in last:
		var a := Vector2(d.way[i][0], d.way[i][1])
		var b := Vector2(d.way[i + 1][0], d.way[i + 1][1])
		var go := (b - a).normalized()
		var yaw := atan2(go.x, go.y)
		a += go * (reach if i > 0 else 0.0)
		b -= go * (reach if i + 1 < last else 0.0)
		var steps := maxi(roundi(a.distance_to(b) / float(d.every)), 1)
		var deep := a.distance_to(b) / steps
		var half := Vector2(float(d.wide) * 0.5, deep * 0.5)
		var side := go.orthogonal() * half.x * 0.6
		for k in steps:
			var c := a + go * (k + 0.5) * deep
			var top := -INF
			var low := INF
			for e in [c + go * half.y, c - go * half.y]: # the tread lies level with the ground at its upper edge
				for w in [e, e + side, e - side]:
					top = maxf(top, lv.height_at(w.x, w.y))
					low = minf(low, lv.height_at(w.x, w.y))
			top += 0.03
			lv.world.add_box(c, half, yaw, low - 0.5, top)
			var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(c.x, top, c.y))
			_slab(st, xf, half + Vector2(0, 0.02), top - low + 0.5)
			for s in [-1.0, 1.0]:
				_slab(st, xf * Transform3D(Basis(), Vector3(s * (half.x + 0.17), 0.14, 0)), Vector2(0.17, half.y + 0.02), top - low + 0.7)
	var r := sqrt(reach * reach + float(d.wide) * float(d.wide) * 0.25) + 0.36
	for i in range(1, last):
		var c := Vector2(d.way[i][0], d.way[i][1])
		var xf := Transform3D(Basis(), Vector3(c.x, lv.height_at(c.x, c.y) + 0.035, c.y))
		var rim: Array = []
		for k in 16:
			rim.append(Vector3(cos(k * TAU / 16), 0, sin(k * TAU / 16)) * r)
		for k in 16:
			var p: Vector3 = rim[k]
			var q: Vector3 = rim[(k + 1) % 16]
			_quad(st, xf, [Vector3.ZERO, p, q, q], 1.0) # front faces are clockwise, as in _slab
			_quad(st, xf, [p * 1.03 + Vector3.DOWN * 0.6, q * 1.03 + Vector3.DOWN * 0.6, q, p], 0.8)
		_lotus(st, xf, 0.7)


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
