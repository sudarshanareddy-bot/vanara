class_name SliceBoulders
extends Node3D
## The granite boulders of Kishkindha: where they lie, that they are solid,
## and how they are drawn. The land itself is raised to their tops, so he runs,
## climbs and hides on them as on any hill, and nobody sees through them.
## Models: tools/make_boulders.gd. Colour: granite.gdshaderinc.

const KINDS := 7
const N := 44 ## height samples along each side of a boulder
const WIDE := 1.75 ## half the square they are taken from, in boulders
const CELL := 32.0

static var _meshes: Array[Mesh] = []
static var _tops: Array[PackedFloat32Array] = []


static func models() -> Array[Mesh]:
	if _meshes.is_empty():
		for n in KINDS:
			var m := load("res://slice/assets/env/granite/boulder_%d.res" % n) as Mesh
			var tm := m.generate_triangle_mesh()
			var top := PackedFloat32Array()
			for j in N:
				for i in N:
					var hit := tm.intersect_ray(Vector3((i + 0.5) / N * 2.0 - 1.0, 0, (j + 0.5) / N * 2.0 - 1.0) * WIDE + Vector3(0, 4, 0), Vector3.DOWN)
					top.append((hit.position as Vector3).y if hit else -INF)
			_meshes.append(m)
			_tops.append(top)
	return _meshes


# ------------------------------------------------------------------ where they lie
static func lay(w: SliceWorld) -> void:
	models()
	w.stony.resize(w.heights.size())
	var rng := RandomNumberGenerator.new()
	rng.seed = int(w.plan.d.seed) + 5
	var keep := w._taken
	for b in w.plan.d.boulders: # those the file asks for
		_pile(w, rng, b[0], b[1], b[2], [])
	for b in w.plan.d.stacks:
		_stack(w, rng, b[0], b[1], b[2], SliceCountry.WATER + b[3])
	for h in w.plan.d.hills:
		for i in int(h[2] * 0.8):
			var a := rng.randf() * TAU
			var r: float = h[2] * rng.randf_range(0.7, 1.08)
			_pile(w, rng, h[0] + cos(a) * r, h[1] + sin(a) * r, rng.randf_range(1.0, 1.0 + h[2] * 0.17), keep)
	var drift := FastNoiseLite.new() # here heaps, there none
	drift.seed = 71
	drift.frequency = 0.03
	var z := float(w.z0 + 4)
	while z < w.z0 + w.deep - 4:
		var x := float(w.x0 + 4)
		while x < w.x0 + w.wide - 4:
			var p := Vector2(x + rng.randf_range(-3, 3), z + rng.randf_range(-3, 3))
			var luck := rng.randf()
			var size := rng.randf()
			var e := w.rim(p.x, p.y)
			var much := drift.get_noise_2d(p.x, p.y)
			if e > (26.0 if w.plan.d.town else 1.0) and luck < 0.32 + much * 1.1:
				_pile(w, rng, p.x, p.y, 1.3 + size * size * 3.6, keep)
			elif e < -3.0 and not w.plan.d.town and luck < 0.045 + much * 0.12:
				_pile(w, rng, p.x, p.y, 0.8 + size * 1.0, keep)
			x += 7.0
		z += 7.0
	SliceBorder.stones(w)


## Every spot the file has given to something: x, z and the room it wants.
static func taken(plan: SlicePlan) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for k in plan.d:
		if not k in ["land", "trail", "grown", "mounts", "climbs", "hills", "ponds", "groves", "boulders", "country", "sky", "tasks", "burnt", "ruins", "shape", "jots", "plants", "lines", "notebook", "land_look"]:
			_gather(plan.d[k], out)
	for p in plan.d.pieces:
		if p.kind == "beast": # room to run round it
			out.append(Vector3(p.at[0], p.at[1], 6.0 * float(p.get("size", 1.0)) + 3.0))
	for q in plan.d.extras: # a garden, a yard: no boulder in it
		if q.has("room"):
			out.append(Vector3(q.at[0], q.at[1], q.room))
		if q.get("floors") is Array: # nor on a floor that somebody laid (fort_ground.gd)
			for f: Array in q.floors:
				if f[4] > 0.0:
					for i in ceili((f[2] - f[0]) / 5.0):
						for j in ceili((f[3] - f[1]) / 5.0):
							out.append(Vector3(minf(f[0] + 2.5 + i * 5.0, f[2]), minf(f[1] + 2.5 + j * 5.0, f[3]), 3.4))
	for r in plan.d.ruins:
		out.append(Vector3(r.at[0], r.at[1], 7.0))
	for f in plan.d.tasks:
		var t: Dictionary = f if f is Dictionary else (load("res://slice/missions/%s.json" % f) as JSON).data
		_gather(t, out)
		if t.has("area"):
			out.append(Vector3(t.area[0], t.area[1], t.area[2]))
	return out


static func _gather(v: Variant, out: Array[Vector3]) -> void:
	if v is Dictionary:
		for k in v:
			_gather(v[k], out)
	elif v is Array and not v.is_empty():
		var i := 1 if v[0] is String else 0
		if v.size() > i + 1 and (v[i] is float or v[i] is int) and (v[i + 1] is float or v[i + 1] is int):
			out.append(Vector3(v[i], v[i + 1], 2.2))
		else:
			for q in v:
				_gather(q, out)


## One great boulder and, more often than not, smaller ones against it or on it.
static func _pile(w: SliceWorld, rng: RandomNumberGenerator, x: float, z: float, size: float, keep: Array[Vector3]) -> void:
	_lay(w, rng, x, z, size, keep)
	for i in rng.randi_range(0, 3) if size > 1.3 else 0:
		var a := rng.randf() * TAU
		var s := size * rng.randf_range(0.3, 0.62)
		var r := (size + s) * rng.randf_range(0.35, 0.95)
		_lay(w, rng, x + cos(a) * r, z + sin(a) * r, s, keep)


static func _lay(w: SliceWorld, rng: RandomNumberGenerator, x: float, z: float, s: float, keep: Array[Vector3]) -> void:
	var kind := rng.randi() % KINDS
	var yaw := rng.randf() * TAU
	if x < w.x0 + 5 or z < w.z0 + 5 or x > w.x0 + w.wide - 5 or z > w.z0 + w.deep - 5:
		return
	if w.country.wet(x, z) > 6.0 or w.pond_at(x, z) > -s - 0.8 or w.plan.trail_dist(Vector2(x, z)) < s * 1.3 + 0.8 or SliceBuildings.crowds(w.feet, x, z, s * 1.2 + 0.5):
		return
	for q in keep:
		if absf(q.x - x) < q.z + s * 1.4 and Vector2(q.x - x, q.y - z).length() < q.z + s * 1.4:
			return
	var low := INF
	for q in [Vector2.ZERO, Vector2(0.6, 0), Vector2(-0.6, 0), Vector2(0, 0.6), Vector2(0, -0.6)]:
		low = minf(low, w.height(x + q.x * s, z + q.y * s))
	var tall: float = _meshes[kind].get_aabb().size.y * 0.5
	var y := low + tall * s * 0.22
	var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), Vector3(x, y, z))
	w.stones.append({"kind": kind, "xf": xf, "r": s})
	_raise(w, kind, xf, s)


## A rock that stands in the sea, its top this high: boulders on broader boulders,
## down to the bed. The file's "stacks": [x, z, radius, metres above the water].
static func _stack(w: SliceWorld, rng: RandomNumberGenerator, x: float, z: float, r: float, top: float) -> void:
	var at := Vector2(x, z)
	while top > w.country.lie(x, z) - 0.5:
		var kind := rng.randi() % KINDS
		var box := _meshes[kind].get_aabb()
		var flat := rng.randf_range(0.75, 0.95)
		var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(r, r * flat, r)), Vector3(at.x, top - box.end.y * r * flat, at.y))
		w.stones.append({"kind": kind, "xf": xf, "r": r})
		_raise(w, kind, xf, r)
		top -= r * rng.randf_range(0.75, 1.05)
		r *= rng.randf_range(1.12, 1.28)
		at = Vector2(x, z) + Vector2.from_angle(rng.randf() * TAU) * r * 0.16


## The land rises to its top. A square metre reaches past the edge, so the
## solid shape is a little slimmer than the drawn one.
static func _raise(w: SliceWorld, kind: int, xf: Transform3D, s: float) -> void:
	var x := xf.origin.x
	var z := xf.origin.z
	var y := xf.origin.y
	var high := xf.basis.y.length()
	var inv := (xf * Transform3D(Basis().scaled(Vector3(0.93, 1, 0.93)), Vector3.ZERO)).affine_inverse()
	var reach := ceili(s * WIDE)
	for j in range(maxi(int(z) - reach - w.z0, 0), mini(int(z) + reach - w.z0, w.deep) + 1):
		for i in range(maxi(int(x) - reach - w.x0, 0), mini(int(x) + reach - w.x0, w.wide) + 1):
			var q := inv * Vector3(w.x0 + i, 0, w.z0 + j)
			var a := int((q.x / WIDE + 1.0) * 0.5 * N)
			var b := int((q.z / WIDE + 1.0) * 0.5 * N)
			if a < 0 or b < 0 or a >= N or b >= N:
				continue
			var top := _tops[kind][b * N + a]
			if top == -INF:
				continue
			var k := j * (w.wide + 1) + i
			if y + top * high > w.heights[k]:
				w.heights[k] = y + top * high
				w.stony[k] = 1


# ------------------------------------------------------------------ how they look
static var _mat: ShaderMaterial


static func material(mask: Texture2D) -> ShaderMaterial:
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://slice/granite.gdshader")
	dress(_mat)
	_mat.set_shader_parameter("mask", mask)
	return _mat


## The photographs granite.gdshaderinc shades its colours with.
static func dress(m: ShaderMaterial) -> void:
	m.set_shader_parameter("stone_a", load("res://slice/assets/env/granite/rock_boulder_dry_diff_1k.jpg"))
	m.set_shader_parameter("cliff_a", load("res://slice/assets/env/rock_face_03/rock_face_03_diff_1k.jpg"))
	m.set_shader_parameter("cliff_n", load("res://slice/assets/env/rock_face_03/rock_face_03_nor_gl_1k.jpg"))
	m.set_shader_parameter("stone_n", load("res://slice/assets/env/granite/rock_boulder_dry_nor_gl_1k.jpg"))


func build(lv: SliceLevel) -> void:
	var mat := material(lv.ground_mask)
	var cells := {}
	for s in lv.world.stones:
		var k := Vector3i(floori(s.xf.origin.x / CELL), floori(s.xf.origin.z / CELL), s.kind)
		cells.get_or_add(k, []).append(s.xf)
	for k: Vector3i in cells:
		add_child(many(_meshes[k.z], cells[k], mat))


static func many(mesh: Mesh, list: Array, mat: Material) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, list[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	return mi
