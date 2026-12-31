extends SliceExtra
## A find: the bones of fish pressed into a slab of rock, high above any water. "at", "yaw": where the slab leans; "card": what he
## reads there (stories/cards.json). When the facts in "when" are true, living fish swim in the pool of a fall:
## "pool": [id of a living_wall, lip].

const BONE := Color(0.95, 0.88, 0.72)
var _fish: Array[MeshInstance3D] = []
var _pool: Object
var _mid := Vector3.ZERO
var _r := 2.0
var _t := 0.0


func first() -> Dictionary:
	return {"yaw": 0.0, "card": "", "when": [], "pool": []}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 2.0


func begin() -> void:
	var at := lv.ground(d.at)
	for q: Vector2 in [Vector2(0.7, 0), Vector2(-0.7, 0), Vector2(0, 0.7), Vector2(0, -0.7)]: # its foot stands on the lowest ground under it
		at.y = minf(at.y, lv.height_at(at.x + q.x, at.z + q.y))
	var n := Node3D.new()
	add_child(n)
	n.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(d.yaw)) * Basis(Vector3.RIGHT, -0.42), at + Vector3(0, 0.58, 0))
	var st := SurfaceTool.new() # a slab broken out of the cliff, uneven at its rim
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var rim: Array[Vector3] = []
	for i in 19:
		var a := TAU * i / 19.0
		rim.append(Vector3(cos(a) * 0.98, sin(a) * 0.70, 0.0) * rng.randf_range(0.80, 1.12))
	for i in 19:
		var a := rim[i]
		var b := rim[(i + 1) % 19]
		var back := Vector3(0, 0, -0.34)
		for v in [Vector3.ZERO, b, a, a, b, b * 1.06 + back, a, b * 1.06 + back, a * 1.06 + back]:
			st.add_vertex(v)
	st.generate_normals()
	var slab := MeshInstance3D.new()
	slab.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_texture = lv._tex("sandstone_cracks/sandstone_cracks_diff_1k.jpg") if ResourceLoader.exists("res://slice/assets/env/sandstone_cracks/sandstone_cracks_diff_1k.jpg") else null
	m.albedo_color = Color(0.80, 0.71, 0.60)
	m.uv1_triplanar = true
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	slab.material_override = m
	slab.set_meta("dressed", true)
	n.add_child(slab)
	var bones := SurfaceTool.new()
	bones.begin(Mesh.PRIMITIVE_TRIANGLES)
	_bones(bones, Transform3D(Basis(Vector3.BACK, 0.16), Vector3(-0.05, 0.16, 0.0)), 1.05)
	_bones(bones, Transform3D(Basis(Vector3.BACK, -0.30).scaled(Vector3(-1, 1, 1)), Vector3(0.18, -0.26, 0.0)), 0.62)
	_bones(bones, Transform3D(Basis(Vector3.BACK, 0.55), Vector3(-0.52, -0.22, 0.0)), 0.36)
	bones.generate_normals()
	var b := MeshInstance3D.new()
	b.mesh = bones.commit()
	var bm := StandardMaterial3D.new()
	bm.albedo_color = BONE
	bm.roughness = 0.8
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	b.material_override = bm
	b.set_meta("dressed", true)
	n.add_child(b)
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.95, 0.30), deg_to_rad(d.yaw), at.y - 0.3, at.y + 0.95)
	lv.story._bundles.append({"node": n, "card": d.card, "at": at, "tip": "Look at the stone"})


## Skull, spine, ribs and tail of a fish as long as `long`, raised a finger's breadth out of the stone.
static func _bones(st: SurfaceTool, at: Transform3D, long: float) -> void:
	var curve := func(k: float) -> Vector3: return Vector3((k - 0.5) * long, 0.05 * long * sin(k * PI), 0.012)
	var rib := func(a: Vector3, b: Vector3, w: float) -> void:
		var side := (b - a).cross(Vector3.BACK).normalized() * w
		var up := Vector3(0, 0, w * 0.9)
		for t in [[a - side, b - side * 0.5, a + up], [b - side * 0.5, b + up * 0.5, a + up], [a + up, b + up * 0.5, a + side], [b + up * 0.5, b + side * 0.5, a + side]]:
			for v in t:
				st.add_vertex(at * (v as Vector3))
	for i in 18:
		rib.call(curve.call(0.24 + i * 0.036), curve.call(0.24 + (i + 1.1) * 0.036), 0.016 * long + 0.004)
	for i in 14:
		var k := 0.27 + i * 0.042
		var h := long * 0.19 * sin(PI * pow(1.0 - i / 15.0, 0.75)) + long * 0.02
		for s: float in [-1.0, 1.0]:
			rib.call(curve.call(k), curve.call(k) + Vector3(long * 0.055, s * h * 0.6, 0), 0.007 * long + 0.002)
			rib.call(curve.call(k) + Vector3(long * 0.055, s * h * 0.6, 0), curve.call(k) + Vector3(long * 0.10, s * h, 0), 0.005 * long + 0.002)
	for i in 7: # tail
		var a := lerpf(-0.75, 0.75, i / 6.0)
		rib.call(curve.call(0.885), curve.call(0.885) + Vector3(cos(a), sin(a), 0) * long * (0.13 + 0.05 * absf(a)), 0.007 * long + 0.002)
	var last := Vector3.ZERO
	for i in 13: # skull
		var a := TAU * i / 12.0
		var p := Vector3((0.13 + 0.12 * cos(a) - 0.5) * long, 0.02 * long + 0.095 * long * sin(a) * (0.75 + 0.25 * cos(a)), 0.012)
		if i > 0:
			rib.call(last, p, 0.012 * long + 0.003)
		last = p
	for i in 7:
		var a := TAU * i / 6.0
		var p := Vector3((0.10 - 0.5) * long, 0.035 * long, 0.012) + Vector3(cos(a), sin(a), 0) * long * 0.022
		if i > 0:
			rib.call(last, p, 0.006 * long + 0.002)
		last = p


# ------------------------------------------------------------------ and living ones
func _hatch() -> void:
	var wall: SliceExtra = lv.extras.filter(func(x): return x.id == d.pool[0])[0]
	var l: Dictionary = wall.lips[d.pool[1]]
	_pool = l.water
	_r = l.hollow.r * 0.62
	_mid = Vector3(l.hollow.c.x, 0, l.hollow.c.y)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.35
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in 7:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rings: Array = []
		for q: Array in [[0.20, 0.004, 0.004], [0.15, 0.026, 0.034], [0.06, 0.034, 0.052], [-0.05, 0.024, 0.040], [-0.13, 0.008, 0.014], [-0.16, 0.004, 0.018], [-0.23, 0.002, 0.060]]:
			var ring: Array[Vector3] = []
			for k in 8:
				ring.append(Vector3(cos(TAU * k / 8.0) * q[1], sin(TAU * k / 8.0) * q[2], q[0]))
			rings.append(ring)
		var back := [Color(0.34, 0.25, 0.10), Color(0.42, 0.18, 0.06), Color(0.16, 0.19, 0.14)][i % 3] as Color
		for j in rings.size() - 1:
			for k in 8:
				var a: Vector3 = rings[j][k]
				var b: Vector3 = rings[j][(k + 1) % 8]
				var c: Vector3 = rings[j + 1][k]
				var e: Vector3 = rings[j + 1][(k + 1) % 8]
				for v in [a, c, b, b, c, e]:
					st.set_color(back.lerp(Color(0.80, 0.72, 0.52), smoothstep(0.01, -0.03, v.y)))
					st.add_vertex(v)
		st.generate_normals()
		var n := MeshInstance3D.new()
		n.mesh = st.commit()
		n.material_override = m
		n.scale = Vector3.ONE * (0.8 + 0.12 * (i % 4))
		n.set_meta("dressed", true)
		add_child(n)
		_fish.append(n)


func tick(dt: float) -> void:
	if _fish.is_empty():
		if not d.pool.is_empty() and lv.story.holds(d.when):
			_hatch()
		return
	_t += dt
	for i in _fish.size(): # each on its own ring; they dart off when he wades in
		var n := _fish[i]
		var a := _t * (0.42 + 0.05 * i) * (1 if i % 2 else -1) + i * 0.9 + 0.35 * sin(_t * 0.8 + i)
		var r := _r * (0.50 + 0.38 * sin(i * 2.4 + _t * 0.17))
		var p := _mid + Vector3(cos(a) * r, 0, sin(a) * r * 0.85)
		var off := (p - lv.hero.position) * Vector3(1, 0, 1)
		if off.length() < 1.2:
			p += off.normalized() * (1.2 - off.length()) * 0.8
		p.y = maxf(_pool.global_position.y - 0.16 - 0.05 * (i % 3), lv.height_at(p.x, p.z) + 0.07)
		n.visible = _pool.level > 0.8 and p.y < _pool.global_position.y - 0.04
		var was := n.global_position
		n.global_position = p if was.distance_to(p) > 2.0 else was.lerp(p, clampf(dt * 5.0, 0.0, 1.0))
		var go := n.global_position - was
		if go.length() > 0.0005:
			n.rotation.y = lerp_angle(n.rotation.y, atan2(go.x, go.z) + 0.18 * sin(_t * 9.0 + i), clampf(dt * 8.0, 0.0, 1.0))
