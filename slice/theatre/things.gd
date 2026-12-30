class_name SliceStageThings
extends RefCounted
## What the people in the story's scenes hand to each other and stand beside, made for a close camera:
##   golden_bundle (Sita's scarf with the knot tied)   plate (Sugriva's, covered; plate_open: rice on it; lid)   campfire   seat_log
##   golden_cloth (the same, open, with her jewels on it)   garland (Vali's, as it lies on his chest; garland_slim: on Sugriva's)
##   garland_held (over two hands)   shaft (Rama's arrow, stuck fast; its end looks to +z)   seal (Shuka's)   leaning_rock   hiding_rock   bones (Dundubhi)   sala (one of the seven)   watch_tree
##   clay_lamp (without its flame) and flame ("lies": it bows down)   blade (one blade of grass, lying)   wild_fire (a creeping fire)   tail_fire (the burning end of Hanuman's tail)   ring (Rama's, with his name cut in the seal)   oil_jug (small, of clay, held at its belly; pours towards -z)   splinter (a burning stick of pine, held at its lower end)
## In a scene's cast: {"look": "thing:garland"}.

const GOLD := Color(0.95, 0.66, 0.20)

static var _mats := {}


static func make(kind: String) -> Node3D:
	var n := Node3D.new()
	match kind:
		"golden_bundle": _bundle(n)
		"golden_cloth": _cloth(n)
		"garland": _garland(n, false)
		"garland_slim": _garland(n, false, [0.265, 0.205, 0.245, 0.255, 0.20, 0.19], 0.125, -0.135, 0.02)
		"garland_held": _garland(n, true)
		"shaft": _shaft(n)
		"seal": _seal(n)
		"leaning_rock": _rocks(n, [[0.0, 0.0, -0.62, 1.05, 1.55, 0.62], [0.95, 0.0, -0.75, 0.6, 0.8, 0.55], [-0.9, 0.0, -0.7, 0.55, 0.6, 0.5]], 3)
		"hiding_rock": _rocks(n, [[0.0, 0.0, 0.0, 1.3, 1.25, 0.6], [1.35, 0.0, -0.1, 0.75, 0.8, 0.55], [-1.3, 0.0, 0.05, 0.6, 0.6, 0.5]], 8)
		"bones": _bones(n)
		"sala": _sala(n)
		"watch_tree": _watch_tree(n)
		"oil_jug": _oil_jug(n)
		"ring": _ring(n)
		"blade": _blade(n)
		"clay_lamp":
			SliceArsenal._lathe(n, [[0.0, 0.0], [0.045, 0.002], [0.085, 0.03], [0.095, 0.055], [0.086, 0.055], [0.05, 0.022], [0.0, 0.018]], _mat(Color(0.5, 0.2, 0.09)), 20)
		"flame":
			n.add_child(SliceFx.fire(0.12, false))
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.62, 0.3)
			l.light_energy = 1.3
			l.omni_range = 4.0
			l.position.y = 0.3
			n.add_child(l)
		"wild_fire": # burning wreckage that creeps over the sand; "grow" lets it bow down or rise
			n = WildFire.new()
		"tail_fire": n.add_child(SliceFx.fire(0.55, true))
		"splinter": _splinter(n)
		"plate": _plate(n, true)
		"plate_open": _plate(n, false)
		"lid": SliceArsenal._lathe(n, [[0.20, 0.0], [0.205, 0.02], [0.17, 0.09], [0.08, 0.13], [0.02, 0.14], [0.03, 0.17], [0.0, 0.19]], _mat(GOLD, 0.35, 0.8), 18)
		"campfire": _campfire(n)
		"seat_log": _seat_log(n)
	return n


## Tongues of fire that live in the world keep their size when their node is scaled; so the size is handed to them.
class WildFire extends Node3D:
	var _was := -1.0

	func _init() -> void:
		add_child(SliceFx.fire(1.25, true))
		add_child(SliceFx.fire(0.8, false))
		get_child(1).position = Vector3(0.15, 0, 0.8)

	func _process(_dt: float) -> void:
		var k := scale.x
		if is_equal_approx(k, _was):
			return
		_was = k
		for f in get_children():
			var big := 1.25 if f.get_index() == 0 else 0.8
			var m: ParticleProcessMaterial = (f.get_child(0) as GPUParticles3D).process_material
			m.scale_min = 0.6 * k
			m.scale_max = 1.2 * k
			m.gravity.y = 1.6 * big * k
			m.initial_velocity_min = 0.6 * big * k
			m.initial_velocity_max = 1.4 * big * k
			for l in f.get_children():
				if l is FlickerLight:
					l.base_energy = 2.6 * big * (0.35 + 0.65 * k)


static func _mat(c: Color, rough := 0.85, metal := 0.0) -> StandardMaterial3D:
	var key := "%s %.2f %.2f" % [c.to_html(), rough, metal]
	if not _mats.has(key):
		_mats[key] = SliceArsenal._mat(c, rough, metal)
	return _mats[key]


## Flat planes, as everything beside these people has.
static func _facets(n: Node3D, tris: PackedVector3Array, m: Material, tints := PackedColorArray()) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0, tris.size(), 3):
		var nn := (tris[i + 2] - tris[i]).cross(tris[i + 1] - tris[i]).normalized()
		for k in 3:
			st.set_normal(nn)
			if not tints.is_empty():
				st.set_color(tints[i / 3])
			st.add_vertex(tris[i + k])
	var o := MeshInstance3D.new()
	o.mesh = st.commit()
	o.material_override = m
	o.set_meta("dressed", true)
	n.add_child(o)
	return o


## A body from rings of points: rows[i] = [centre, radius across, radius deep], pushed about a little.
static func _body(n: Node3D, rows: Array, sides: int, rough_: float, seed_: int, m: Material) -> MeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var at := []
	for r in rows:
		var ring := []
		for i in sides:
			var a := TAU * i / sides
			var k := 1.0 + rng.randf_range(-rough_, rough_)
			ring.append((r[0] as Vector3) + Vector3(sin(a) * float(r[1]) * k, rng.randf_range(-rough_, rough_) * float(r[1]) * 0.4, cos(a) * float(r[2]) * k))
		at.append(ring)
	var t := PackedVector3Array()
	for j in at.size() - 1:
		for i in sides:
			var a: Vector3 = at[j][i]
			var b: Vector3 = at[j][(i + 1) % sides]
			var c: Vector3 = at[j + 1][i]
			var e: Vector3 = at[j + 1][(i + 1) % sides]
			t.append_array([a, c, b, b, c, e])
	for i in sides: # both ends closed
		t.append_array([rows[0][0], at[0][i], at[0][(i + 1) % sides]])
		t.append_array([rows[-1][0], at[-1][(i + 1) % sides], at[-1][i]])
	return _facets(n, t, m)


static func _rod(n: Node3D, a: Vector3, b: Vector3, ra: float, rb: float, m: Material, sides := 6) -> void:
	var c := CylinderMesh.new()
	c.bottom_radius = ra
	c.top_radius = rb
	c.height = a.distance_to(b)
	c.radial_segments = sides
	c.rings = 1
	var o := MeshInstance3D.new()
	o.mesh = c
	o.material_override = m
	o.set_meta("dressed", true)
	n.add_child(o)
	var y := (b - a).normalized()
	var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	o.transform = Transform3D(Basis(x, y, x.cross(y)), (a + b) * 0.5)


static func _gem(n: Node3D, at: Vector3, size: float, c: Color, flat := 1.0) -> void:
	var s := SphereMesh.new()
	s.radius = size
	s.height = size * 2.0 * flat
	s.radial_segments = 8
	s.rings = 4
	var o := MeshInstance3D.new()
	o.mesh = s
	o.material_override = _mat(c, 0.25, 0.85 if c == GOLD else 0.1)
	o.set_meta("dressed", true)
	o.position = at
	n.add_child(o)


static func _bundle(n: Node3D) -> void:
	var m := _mat(Color(0.93, 0.62, 0.15), 0.55, 0.25)
	_body(n, [[Vector3(0, -0.055, 0), 0.05, 0.045], [Vector3(0, -0.04, 0), 0.105, 0.085], [Vector3(0, 0.005, 0), 0.125, 0.10], [Vector3(0, 0.05, 0), 0.09, 0.075], [Vector3(0, 0.075, 0), 0.03, 0.03], [Vector3(0, 0.09, 0), 0.026, 0.026]], 9, 0.10, 4, m)
	for s in [-1.0, 1.0]: # the two ends of the knot
		_body(n, [[Vector3(0, 0.085, 0), 0.022, 0.018], [Vector3(s * 0.05, 0.115, 0.01), 0.030, 0.012], [Vector3(s * 0.11, 0.09, 0.03), 0.040, 0.008]], 5, 0.12, 6, m)


static func _cloth(n: Node3D) -> void:
	var m := _mat(Color(0.93, 0.62, 0.15), 0.55, 0.25).duplicate() as StandardMaterial3D
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var t := PackedVector3Array()
	var p := func(i: int, j: int) -> Vector3: # it lies in two hands and hangs down over them
		var x := (i - 4) * 0.062
		var z := (j - 3) * 0.056
		var out := maxf(absf(x) - 0.13, 0.0)
		var down := maxf(absf(z) - 0.09, 0.0)
		return Vector3(x - signf(x) * out * 0.55, 0.012 - out * 1.35 - down * 1.5 + 0.010 * sin(i * 2.1 + j * 1.3), z - signf(z) * down * 0.5)
	for i in 8:
		for j in 6:
			t.append_array([p.call(i, j), p.call(i + 1, j), p.call(i, j + 1), p.call(i + 1, j), p.call(i + 1, j + 1), p.call(i, j + 1)])
	_facets(n, t, m)
	for q in [[-0.05, 0.02, 0.036], [0.045, -0.015, 0.040], [0.0, 0.045, 0.030]]: # bracelets and anklets
		var r := TorusMesh.new()
		r.inner_radius = float(q[2]) - 0.006
		r.outer_radius = float(q[2]) + 0.003
		r.rings = 14
		r.ring_segments = 6
		var o := MeshInstance3D.new()
		o.mesh = r
		o.material_override = _mat(GOLD, 0.22, 0.9)
		o.set_meta("dressed", true)
		o.position = Vector3(q[0], 0.024, q[1])
		o.rotation = Vector3(0.25 * signf(q[0]), 0, 0.2)
		n.add_child(o)
	for q in [[0.09, 0.03, Color(0.75, 0.04, 0.10)], [-0.09, -0.03, Color(0.10, 0.50, 0.30)], [0.01, -0.05, Color(0.92, 0.95, 1.0)], [-0.01, 0.01, Color(0.75, 0.04, 0.10)]]:
		_gem(n, Vector3(q[0], 0.026, q[1]), 0.011, q[2])


## Indra's gift to Vali: golden lotuses on a chain, to the middle of his body.
## front: how far his chest stands out before the joint of the neck, at every 10 cm down from it; wide: over the shoulders; nape: behind.
static func _garland(n: Node3D, held: bool, front_: Array = [0.285, 0.265, 0.295, 0.295, 0.285, 0.25], wide := 0.185, nape := -0.19, top := 0.055) -> void:
	var many := 34
	for i in many:
		var a := TAU * i / many
		var at: Vector3
		if held: # the loop hangs over two hands, one side a little lower than the other
			var u := cos(a)
			var front := sin(a) >= 0.0
			at = Vector3(0.125 * u, -(0.44 if front else 0.36) * (1.0 - pow(absf(u), 2.4)), (0.035 if front else -0.03))
		else:
			var f := (1.0 + cos(a)) * 0.5 # 1 in front, 0 at the nape of his neck
			var y := lerpf(0.03, top, f / 0.22) if f < 0.22 else top - 0.48 * pow((f - 0.22) / 0.78, 1.1)
			var d := clampf(-y * 10.0, 0.0, 4.99)
			var z := lerpf(front_[int(d)], front_[int(d) + 1], d - int(d))
			at = Vector3(wide * sin(a) * (1.0 + 0.2 * f), y, lerpf(nape, 0.02, f / 0.22) if f < 0.22 else lerpf(0.02, z, smoothstep(0.22, 0.42, f)))
		if i % 2 == 0:
			_gem(n, at, 0.031, GOLD, 0.55)
			for k in 5:
				var b := TAU * k / 5
				_gem(n, at + Vector3(cos(b), sin(b), 0.12) * 0.027, 0.015, GOLD, 0.8)
			if i % 6 == 0:
				_gem(n, at + Vector3(0, 0, 0.017 if at.z > 0 else -0.017), 0.009, Color(0.75, 0.04, 0.10))
		else:
			_gem(n, at, 0.018, GOLD)


static func _shaft(n: Node3D) -> void:
	var gold := _mat(GOLD, 0.25, 0.9)
	_rod(n, Vector3(0, 0, -0.05), Vector3(0, 0, 0.56), 0.0085, 0.0085, _mat(Color(0.55, 0.16, 0.10), 0.6))
	_rod(n, Vector3(0, 0, 0.0), Vector3(0, 0, 0.03), 0.013, 0.011, gold)
	_rod(n, Vector3(0, 0, 0.54), Vector3(0, 0, 0.575), 0.011, 0.011, gold)
	var white := _mat(Color(0.93, 0.90, 0.82), 0.8).duplicate() as StandardMaterial3D
	white.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in 3:
		var u := Basis(Vector3.BACK, TAU * i / 3) * Vector3.UP
		_facets(n, PackedVector3Array([Vector3(0, 0, 0.38), Vector3(0, 0, 0.53), u * 0.045 + Vector3(0, 0, 0.53), Vector3(0, 0, 0.38), u * 0.045 + Vector3(0, 0, 0.53), u * 0.030 + Vector3(0, 0, 0.42)]), white)


static func _seal(n: Node3D) -> void:
	_body(n, [[Vector3(0, 0.0, 0), 0.034, 0.034], [Vector3(0, 0.016, 0), 0.036, 0.036], [Vector3(0, 0.020, 0), 0.026, 0.026]], 10, 0.02, 2, _mat(Color(0.30, 0.30, 0.32), 0.35, 0.8))
	_gem(n, Vector3(0, 0.022, 0), 0.012, Color(0.15, 0.55, 0.20), 0.6)


static func _rocks(n: Node3D, list: Array, seed_: int) -> void:
	var m := _mat(Color(0.47, 0.44, 0.40), 0.95)
	for i in list.size():
		var q: Array = list[i]
		var o := Vector3(q[0], q[1], q[2])
		var h: float = q[4]
		_body(n, [[o + Vector3(0, -0.25, 0), q[3], q[5]], [o + Vector3(0, h * 0.30, 0), float(q[3]) * 1.02, float(q[5]) * 0.98], [o + Vector3(0, h * 0.68, -0.03), float(q[3]) * 0.86, float(q[5]) * 0.84], [o + Vector3(0, h * 0.94, -0.06), float(q[3]) * 0.55, float(q[5]) * 0.60], [o + Vector3(0, h, -0.06), float(q[3]) * 0.25, float(q[5]) * 0.28]], 9, 0.11, seed_ + i * 5, m)


## The buffalo demon Dundubhi, as the years have left him: ribs like a boat, a horned skull.
static func _bones(n: Node3D) -> void:
	var m := _mat(Color(0.80, 0.75, 0.63), 0.9)
	for i in 13: # the back
		var z := -2.4 + i * 0.40
		var y := 1.05 + 0.50 * sin(PI * i / 12.0)
		_body(n, [[Vector3(0, y - 0.13, z), 0.15, 0.13], [Vector3(0, y + 0.06, z), 0.17, 0.14], [Vector3(0, y + 0.34, z - 0.06), 0.05, 0.07]], 6, 0.10, i, m)
		if i > 2 and i < 11: # and the ribs
			var big := sin(PI * (i - 1) / 11.0)
			for s in [-1.0, 1.0]:
				var last := Vector3(s * 0.12, y, z)
				for k in 5:
					var a := PI * 0.5 - (k + 1) * 0.52
					var next := Vector3(s * (0.25 + 0.85 * big * cos(a * 0.92)), maxf(y - 0.05 - (1.0 - sin(a)) * 0.72 * big - 0.05 * k, 0.03), z + 0.05 * k)
					_rod(n, last, next, 0.075 - k * 0.009, 0.066 - k * 0.009, m)
					last = next
	var skull := Node3D.new()
	n.add_child(skull)
	skull.position = Vector3(0.1, 0.5, 3.0)
	skull.rotation = Vector3(0.35, 0.2, 0.12)
	_body(skull, [[Vector3(0, 0.0, 0.95), 0.20, 0.12], [Vector3(0, 0.05, 0.70), 0.24, 0.20], [Vector3(0, 0.14, 0.2), 0.33, 0.28], [Vector3(0, 0.24, -0.15), 0.46, 0.34], [Vector3(0, 0.22, -0.42), 0.30, 0.22]], 8, 0.05, 9, m)
	for s in [-1.0, 1.0]:
		var last := Vector3(s * 0.38, 0.32, -0.15)
		for q in [[0.85, 0.36, -0.30], [1.20, 0.62, -0.25], [1.25, 1.02, -0.05]]:
			var next := Vector3(s * q[0], q[1], q[2])
			_rod(skull, last, next, 0.13 - last.length() * 0.055, 0.13 - next.length() * 0.055, m, 7)
			last = next


## A great sala tree: straight as a pillar, its crown far up.
static func _sala(n: Node3D) -> void:
	_body(n, [[Vector3(0, -0.3, 0), 0.95, 0.95], [Vector3(0, 0.5, 0), 0.62, 0.62], [Vector3(0, 4.0, 0), 0.50, 0.50], [Vector3(0.1, 9.0, 0), 0.36, 0.36], [Vector3(0.1, 12.5, 0), 0.15, 0.15]], 9, 0.06, 5, _mat(Color(0.36, 0.25, 0.17), 0.95))
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 11:
		var a := rng.randf() * TAU
		var r := rng.randf_range(0.5, 2.0)
		var o := Vector3(cos(a) * r, rng.randf_range(8.0, 13.0), sin(a) * r)
		var w := rng.randf_range(1.2, 1.9)
		_body(n, [[o + Vector3(0, -w * 0.45, 0), w * 0.5, w * 0.5], [o, w, w], [o + Vector3(0, w * 0.5, 0), w * 0.75, w * 0.75], [o + Vector3(0, w * 0.8, 0), w * 0.2, w * 0.2]], 7, 0.16, i, _mat(Color(0.20, 0.40, 0.13).lightened(rng.randf() * 0.14), 0.9))


## Laghu's tree: a trunk and one broad bough at 5 metres, with leaves above and behind.
static func _watch_tree(n: Node3D) -> void:
	var bark := _mat(Color(0.33, 0.23, 0.16), 0.95)
	_body(n, [[Vector3(0, -0.4, -0.9), 1.0, 1.0], [Vector3(0, 1.0, -0.9), 0.66, 0.66], [Vector3(0, 5.0, -0.9), 0.50, 0.50], [Vector3(-0.2, 10.0, -1.0), 0.32, 0.32]], 9, 0.08, 7, bark)
	var last := Vector3(0, 4.55, -0.9)
	for q in [[0.05, 4.72, 0.0], [0.1, 4.80, 1.0], [0.3, 5.0, 2.4], [0.4, 5.4, 3.8]]:
		var next := Vector3(q[0], q[1], q[2])
		_rod(n, last, next, 0.30 - 0.055 * maxf(last.z, 0.0), 0.30 - 0.055 * maxf(next.z, 0.0), bark, 8)
		last = next
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for i in 16:
		var o := Vector3(rng.randf_range(-2.6, 2.6), rng.randf_range(7.6, 10.5), rng.randf_range(-3.2, 1.2))
		if i < 4:
			o = [Vector3(0.5, 5.7, 4.2), Vector3(-0.4, 5.9, 3.9), Vector3(-2.0, 5.4, -2.2), Vector3(2.0, 6.2, -2.4)][i]
		var w := rng.randf_range(0.8, 1.4) * (0.6 if i < 4 else 1.0)
		_body(n, [[o + Vector3(0, -w * 0.45, 0), w * 0.5, w * 0.5], [o, w, w], [o + Vector3(0, w * 0.5, 0), w * 0.75, w * 0.75], [o + Vector3(0, w * 0.8, 0), w * 0.2, w * 0.2]], 7, 0.18, i, _mat(Color(0.24, 0.42, 0.13).lightened(rng.randf() * 0.12), 0.9))


static func _oil_jug(n: Node3D) -> void:
	var clay := StandardMaterial3D.new()
	clay.albedo_color = Color(0.40, 0.19, 0.105)
	clay.roughness = 0.7
	var body := MeshInstance3D.new()
	body.mesh = load("res://slice/extras/fires.gd").turned([[0.0, -0.075], [0.04, -0.075], [0.078, -0.03], [0.082, 0.01], [0.055, 0.055], [0.026, 0.075], [0.026, 0.105], [0.042, 0.125], [0.034, 0.122], [0.0, 0.09]], 18)
	body.material_override = clay
	n.add_child(body)
	var spout := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.010
	c.bottom_radius = 0.020
	c.height = 0.10
	c.radial_segments = 10
	spout.mesh = c
	spout.material_override = clay
	spout.position = Vector3(0, 0.055, -0.092)
	spout.rotation.x = -0.75
	n.add_child(spout)


static func _splinter(n: Node3D) -> void:
	var stick := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.008
	c.bottom_radius = 0.013
	c.height = 0.42
	c.radial_segments = 6
	stick.mesh = c
	stick.material_override = SliceArsenal._mat(Color(0.32, 0.20, 0.10), 0.9)
	stick.position.y = 0.17
	n.add_child(stick)
	var f := SliceFx.fire(0.10, true)
	f.position.y = 0.40
	n.add_child(f)


## The plate that Sugriva carries to Angada every evening.
static func _plate(n: Node3D, covered: bool) -> void:
	SliceArsenal._lathe(n, [[0.0, 0.0], [0.17, 0.0], [0.235, 0.03], [0.24, 0.045], [0.17, 0.02], [0.0, 0.015]], _mat(GOLD, 0.35, 0.8), 20)
	if covered:
		var lid := make("lid")
		lid.position.y = 0.03
		n.add_child(lid)
		return
	SliceArsenal._lathe(n, [[0.13, 0.015], [0.12, 0.05], [0.07, 0.085], [0.0, 0.095]], _mat(Color(0.93, 0.89, 0.78)), 12)
	for q in [[0.15, 0.04, Color(0.75, 0.42, 0.08)], [-0.14, 0.07, Color(0.32, 0.42, 0.12)]]:
		var b := SliceArsenal._lathe(n, [[0.055, 0.015], [0.05, 0.045], [0.0, 0.055]], _mat(q[2]), 10)
		b.position = Vector3(q[0], 0, q[1])


static func _campfire(n: Node3D) -> void:
	for i in 9:
		var a := TAU * i / 9.0
		_body(n, [[Vector3(sin(a) * 0.5, -0.06, cos(a) * 0.5), 0.13, 0.13], [Vector3(sin(a) * 0.5, 0.06, cos(a) * 0.5), 0.14, 0.12], [Vector3(sin(a) * 0.48, 0.13, cos(a) * 0.48), 0.05, 0.05]], 6, 0.03, i + 3, _mat(Color(0.33, 0.31, 0.29)))
	for i in 4:
		var a := TAU * i / 4.0 + 0.3
		SliceTask._rod(Vector3(sin(a) * 0.38, 0.04, cos(a) * 0.38), Vector3(-sin(a) * 0.08, 0.26, -cos(a) * 0.08), 0.05, _mat(Color(0.16, 0.09, 0.05)), n)
	var f := SliceFx.fire(0.7, false)
	f.position.y = 0.1
	n.add_child(f)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.6, 0.28)
	l.light_energy = 4.0
	l.omni_range = 9.0
	l.position.y = 1.0
	n.add_child(l)


static func _seat_log(n: Node3D) -> void:
	SliceTask._rod(Vector3(-1.1, 0.2, 0), Vector3(1.1, 0.2, 0), 0.23, _mat(Color(0.27, 0.18, 0.11)), n)
	for s in [-1.0, 1.0]:
		SliceTask._rod(Vector3(s * 1.1, 0.2, 0), Vector3(s * 1.115, 0.2, 0), 0.19, _mat(Color(0.62, 0.45, 0.28)), n)


## Rama's ring: a heavy band and a flat seal with fine lines cut into it.
static func _ring(n: Node3D) -> void:
	var band := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.0085
	t.outer_radius = 0.0125
	t.rings = 28
	t.ring_segments = 10
	band.mesh = t
	band.material_override = _mat(GOLD, 0.22, 1.0)
	band.rotation.x = PI / 2
	band.position.y = 0.0125
	n.add_child(band)
	SliceArsenal._lathe(n, [[0.0, 0.0225], [0.008, 0.0225], [0.0095, 0.025], [0.0092, 0.0275], [0.0078, 0.0272], [0.0, 0.0268]], _mat(GOLD, 0.25, 1.0), 20)
	for i in 5: # his name
		var l := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.0009, 0.0006, [0.009, 0.006, 0.008, 0.005, 0.009][i])
		l.mesh = b
		l.material_override = _mat(Color(0.35, 0.16, 0.03), 0.6, 0.5)
		l.position = Vector3((i - 2) * 0.0024, 0.0271, 0.0)
		n.add_child(l)
	n.scale = Vector3.ONE * 1.5


static func _blade(n: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 9:
		var k := i / 8.0
		var w := 0.007 * (1.0 - k * k)
		var p := Vector3(sin(k * 1.1) * 0.05, 0.012 + sin(k * PI) * 0.022, k * 0.24)
		for s in [-1.0, 1.0]:
			st.set_normal(Vector3.UP)
			st.add_vertex(p + Vector3(w * s, 0, 0))
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mat := _mat(Color(0.36, 0.62, 0.12), 0.6)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = mat
	n.add_child(m)
