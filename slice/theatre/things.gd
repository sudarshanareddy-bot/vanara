class_name SliceStageThings
extends RefCounted
## What the people in the story's scenes hand to each other and stand beside, made for a close camera:
##   golden_bundle (Sita's scarf with the knot tied)   plate_king (Sugriva's, covered; plate_open: rice on it; lid)   campfire   seat_log
##   golden_cloth (the same, open, with her jewels on it)   garland (Vali's, as it lies on his chest; garland_slim: on Sugriva's)
##   garland_held (over two hands)   shaft (Rama's arrow, stuck fast; its end looks to +z)   seal (Shuka's)   leaning_rock   hiding_rock   bones (Dundubhi)   sala (one of the seven)   watch_tree
##   clay_lamp (without its flame) and flame ("lies": it bows down)   blade (one blade of grass, lying)   wild_fire (a creeping fire)   tail_fire (the burning end of Hanuman's tail)   seal_ring (Rama's, with his name cut in the seal)   oil_jug (small, of clay, held at its belly; pours towards -z)   splinter (a burning stick of pine, held at its lower end)
##   oil_jug (small, of clay, held at its belly; pours towards -z)   splinter (a burning stick of pine, held at its lower end)
##   flowers, flowers_wide (a broad chest), flowers_held: marigolds   pearls, pearls_held   armlet_green   ring   sandal_l, sandal_r   small_mace   wrap, wrap_open (over a hand)   veena
##   cloth_red, cloth_white (Laghu's signs)   bonds (the serpents round one who lies)   toy_horse   sky_deck (Pushpaka, its front towards +z)
##   jackfruit (ripe, 0.48 m; hold it with both hands)   leaf_letter (a palm leaf, written on)   leaf_folded   bean_bowl   herb_sprig
##   shell (sea water in it)   grass_bed (Rama's, on the shore)   arm_ropes (worn on DEF-spine.003)
##   grass_blade   dish (food)   plate (covered)   blankets   cup   pack (on a back)
##   splinter (a burning stick of pine, held at its lower end)   sand_map (the bay with its three landing places, drawn in the sand)
##   blanket_over (it lies over one who sleeps, his head at +z)   cord (Laghu's, a knot for every day)   grass_blade   dish (food)   blankets   cup   pack (on a back)
## In a scene's cast: {"look": "thing:garland"}.

const GOLD := Color(0.95, 0.66, 0.20)
const MARIGOLD := Color(0.98, 0.55, 0.06)
const PEARL := Color(0.95, 0.93, 0.88)

static var _mats := {}


static func make(kind: String, lv: SliceLevel = null) -> Node3D:
	var n := Node3D.new()
	if SliceFieldThings.make(kind, n):
		return n
	match kind:
		"cup": # a drinking cup of brass
			var c := Carved._put(n, Carved.turned([[0.001, 0.0], [0.03, 0.0], [0.034, 0.012], [0.046, 0.05], [0.052, 0.085], [0.048, 0.085], [0.04, 0.05], [0.02, 0.02], [0.001, 0.018]], 16), _mat(Color(0.86, 0.6, 0.2), 0.35, 0.7))
			c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		"golden_bundle": _bundle(n)
		"toy_boat": # of bark, its sail a leaf
			var b_ := SliceToyBoat.craft()
			b_.scale = Vector3.ONE * 0.5
			n.add_child(b_)
		"great_bow":
			var w_ := SliceRakshasa.weapon("bow")
			w_.rotation.z = PI / 2 # it lies on the ground
			n.add_child(w_)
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
		"small_tree": _small_tree(n)
		"splint": _splint(n)
		"watch_tree": _watch_tree(n, lv)
		"dam_stone": _dam_stone(n)
		"meal_plate": _plate(n, true)
		"meal_plate_open": _plate(n, false)
		"plate_king": _plate(n, true)
		"cloth_red": _rag(n, Color(0.72, 0.07, 0.05))
		"cloth_white": _rag(n, Color(0.95, 0.94, 0.9))
		"bonds": n.add_child(SliceSerpent.bonds(1.7))
		"toy_horse": _toy_horse(n)
		"sky_deck": _sky_deck(n)
		"oil_jug": _oil_jug(n)
		"seal_ring": _seal_ring(n)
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
		"sand_map": _sand_map(n)
		"cushions": _cushions(n)
		"sky_cloud": _sky_cloud(n)
		"last_cloud": _last_cloud(n)
		"mace": n.add_child(_lying_mace())
		"seat_stone": _body(n, [[Vector3(0, -0.12, 0), 0.62, 0.50], [Vector3(0, 0.12, 0), 0.60, 0.48], [Vector3(0, 0.36, 0), 0.54, 0.42], [Vector3(0, 0.44, 0), 0.44, 0.33], [Vector3(0, 0.45, 0), 0.03, 0.03]], 9, 0.10, 4, _mat(Color(0.44, 0.41, 0.38), 0.95))
		"blanket_over": _blanket_over(n)
		"cord": _cord(n)
		"flowers": _garland(n, false, [0.265, 0.205, 0.245, 0.255, 0.20, 0.19], 0.125, -0.135, 0.02, MARIGOLD)
		"flowers_wide": _garland(n, false, [0.285, 0.265, 0.295, 0.295, 0.285, 0.25], 0.185, -0.19, 0.055, MARIGOLD)
		"flowers_held": _garland(n, true, [], 0.0, 0.0, 0.0, MARIGOLD)
		"pearls": _garland(n, false, [0.265, 0.235, 0.265, 0.265, 0.24, 0.22], 0.15, -0.16, 0.04, PEARL)
		"pearls_held": _garland(n, true, [], 0.0, 0.0, 0.0, PEARL)
		"armlet_green": _armlet(n)
		"ring": _ring(n)
		"sandal_l": _sandal(n, 1.0)
		"sandal_r": _sandal(n, -1.0)
		"small_mace": _small_mace(n)
		"wrap": _wrap(n, false)
		"wrap_open": _wrap(n, true)
		"veena": _veena(n)
		"grass_blade": _facets(n, PackedVector3Array([Vector3(-0.10, 0.004, -0.004), Vector3(0.0, 0.012, 0.006), Vector3(0.0, 0.012, -0.006), Vector3(0.0, 0.012, -0.006), Vector3(0.0, 0.012, 0.006), Vector3(0.15, 0.004, 0.0)]), _two(Color(0.36, 0.62, 0.14)))
		"dish": _dish(n, true)
		"blankets": _blankets(n)
		"cup": _cup(n)
		"shell": _shell(n)
		"grass_bed": _grass_bed(n)
		"arm_ropes": _arm_ropes(n)
		"couch": _couch(n)
		"bench": _bench(n)
		"clay_pot": _turned_on_a_wheel(n, [[0.0, 0.05], [0.02, 0.13], [0.12, 0.20], [0.22, 0.19], [0.29, 0.10], [0.33, 0.12], [0.33, 0.10], [0.28, 0.08]], _mat(Color(0.62, 0.32, 0.17)), 14)
		"veena_covered": _veena_rest(n, true)
		"veena_bare": _veena_rest(n, false)
		"veena_cloth": _hanging(n)
		"arrow_plain": _arrow(n)
		"food_bundle": _body(n, [[Vector3(0, -0.02, 0), 0.10, 0.09], [Vector3(0, 0.03, 0), 0.155, 0.14], [Vector3(0, 0.10, 0), 0.14, 0.13], [Vector3(0, 0.155, 0), 0.045, 0.045], [Vector3(0, 0.19, 0), 0.085, 0.07], [Vector3(0, 0.23, 0), 0.03, 0.05]], 10, 0.10, 8, _mat(Color(0.86, 0.72, 0.42), 0.95))
		"seat_rock": _slab(n, 0.46, 1.05, 0.42, 4)
		"high_rock": _slab(n, 0.90, 1.5, 1.2, 6)
		"knot_cord": _knot_cord(n)
		"his_mace": _laid_mace(n)
		"pack": _pack(n)
		"squirrel": return SliceSquirrel.new()
		"name_stone": n.add_child(_name_stone())
		"load_rock": _rocks(n, [[0.0, -0.06, 0.0, 0.24, 0.27, 0.21]], 5)
		"basket": n.add_child(_basket())
		"flat_stone": _rocks(n, [[0.0, -0.05, 0.0, 0.24, 0.255, 0.19]], 7)
		"jackfruit": _jackfruit(n)
		"bean_bowl": _bean_bowl(n)
		"leaf_letter": _leaf(n, true)
		"leaf_folded": _leaf(n, false)
		"herb_sprig": _herb_sprig(n)
	return n


## A king's bed of cushions: a low mattress and four bolsters at its head (+z).
static func _cushions(n: Node3D) -> void:
	var soft := func(at: Vector3, size: Vector3, c: Color, tip := 0.0) -> void:
		var b := SphereMesh.new()
		b.radius = 0.5
		b.height = 1.0
		b.radial_segments = 14
		b.rings = 7
		var m := MeshInstance3D.new()
		m.mesh = b
		m.material_override = _mat(c, 0.9)
		m.position = at
		m.scale = size
		m.rotation.x = tip
		n.add_child(m)
	soft.call(Vector3(0, 0.02, -0.1), Vector3(3.0, 0.20, 2.3), Color(0.48, 0.11, 0.10))
	soft.call(Vector3(-0.62, 0.26, 0.62), Vector3(0.95, 0.42, 0.42), Color(0.72, 0.42, 0.12), -0.3)
	soft.call(Vector3(0.40, 0.27, 0.66), Vector3(1.0, 0.44, 0.42), Color(0.16, 0.28, 0.36), -0.3)
	soft.call(Vector3(-0.1, 0.52, 0.78), Vector3(0.85, 0.40, 0.36), Color(0.62, 0.16, 0.14), -0.5)
	soft.call(Vector3(1.15, 0.22, 0.30), Vector3(0.55, 0.36, 0.7), Color(0.70, 0.55, 0.30))


## The last of four months of rain, alone in a clear sky.
static func _last_cloud(n: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 26:
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2.ONE * rng.randf_range(3.2, 6.2)
		m.mesh = q
		var dark := rng.randf_range(0.20, 0.42)
		m.material_override = SliceFx.billboard_mat(SliceFx.smoke_tex(), false, Color(dark, dark * 1.05, dark * 1.22, 0.55))
		m.position = Vector3(rng.randfn(0.0, 3.2), rng.randfn(0.0, 0.8) + 0.6, rng.randfn(0.0, 1.2))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(m)


## The cloud one stands on who crosses the sky by magic: its top is at 0, it hides his feet.
static func _sky_cloud(n: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 64:
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		var out := rng.randf()
		q.size = Vector2.ONE * lerpf(1.7, 0.85, out) * rng.randf_range(0.8, 1.15)
		m.mesh = q
		var lit := rng.randf_range(0.62, 0.95)
		m.material_override = SliceFx.billboard_mat(SliceFx.smoke_tex(), false, Color(lit, lit * 0.97, lit * 1.02, 0.92))
		var a := rng.randf() * TAU
		m.position = Vector3(cos(a) * out * 1.5, -0.34 - 0.3 * (1.0 - out) + rng.randfn(0.0, 0.07), sin(a) * out * 0.8 - 0.1)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(m)


## His mace, laid down in the grass.
static func _lying_mace() -> Node3D:
	var m: Node3D = PolyArms.make("angada_gada")
	m.rotation = Vector3(deg_to_rad(88), 0.5, 0)
	return m


## The block that is missing in the old dam, a rope tied crosswise round it. Its foot is at 0.
static func _dam_stone(n: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	SliceBronze.block(st, Vector3(0, 0.78, 0), Vector3(1.48, 0.77, 1.05), 0.0, 0.85, 0.07)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var grey := StandardMaterial3D.new()
	grey.albedo_color = Color(0.36, 0.31, 0.25)
	grey.roughness = 0.8
	grey.vertex_color_use_as_albedo = true
	m.material_override = grey
	n.add_child(m)
	var hemp := _mat(Color(0.42, 0.33, 0.21), 0.95)
	for q in [[Vector3(0, 0.78, 0), Vector3(3.04, 1.62, 0.07)], [Vector3(0, 0.78, 0), Vector3(0.07, 1.62, 2.18)]]:
		var b := BoxMesh.new()
		b.size = q[1]
		var r := MeshInstance3D.new()
		r.mesh = b
		r.material_override = hemp
		r.position = q[0]
		n.add_child(r)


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


## Laghu's cord, with a knot for everything he wants to remember.
static func _knot_cord(n: Node3D) -> void:
	var m := _mat(Color(0.74, 0.24, 0.12), 0.95)
	var was := Vector3.ZERO
	for i in 19:
		var k := i / 18.0
		var p := Vector3(cos(k * 9.0) * (0.13 - 0.05 * k) + 0.05 * k, 0.014 + 0.01 * sin(k * 21.0), sin(k * 9.0) * (0.13 - 0.05 * k) + 0.30 * k * k)
		if i > 0:
			_rod(n, was, p, 0.010, 0.010, m)
		if i % 2 == 1:
			var b := MeshInstance3D.new()
			var s := SphereMesh.new()
			s.radius = 0.022
			s.height = 0.040
			s.radial_segments = 6
			s.rings = 3
			b.mesh = s
			b.material_override = m
			b.position = p
			n.add_child(b)
		was = p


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
static func _garland(n: Node3D, held: bool, front_: Array = [0.285, 0.265, 0.295, 0.295, 0.285, 0.25], wide := 0.185, nape := -0.19, top := 0.055, of := GOLD) -> void:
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
		if of == PEARL:
			_gem(n, at, 0.017 if i % 4 else 0.024, PEARL)
			continue
		if of == MARIGOLD: # heads of flowers, close together, a leaf between them
			_gem(n, at, 0.036, MARIGOLD if i % 3 else Color(0.97, 0.80, 0.18), 0.75)
			if i % 4 == 0:
				_gem(n, at + Vector3(0, 0.025, 0), 0.016, Color(0.20, 0.45, 0.12), 0.5)
			continue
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
	var m: Material = SliceBoulders._mat if SliceBoulders._mat else _mat(Color(0.47, 0.44, 0.40), 0.95) # the rock of the level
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
		var y := 0.22 + 1.33 * sin(PI * i / 12.0) # both ends lie on the ground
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


## Two spear shafts and three strips of cloth round a leg that lies along y.
static func _splint(n: Node3D) -> void:
	var wood := _mat(Color(0.45, 0.32, 0.20), 0.9)
	for s in [-1.0, 1.0]:
		_rod(n, Vector3(0.062 * s, -0.30, 0), Vector3(0.062 * s, 0.34, 0), 0.014, 0.014, wood, 7)
	for y in [-0.2, 0.0, 0.22]:
		_body(n, [[Vector3(0, y - 0.025, 0), 0.082, 0.072], [Vector3(0, y, 0), 0.086, 0.076], [Vector3(0, y + 0.025, 0), 0.082, 0.072]], 9, 0.02, int(y * 50.0) + 40, _mat(Color(0.72, 0.64, 0.50), 0.95))


## The green shoot of The Sage's Curse, one good rain later: three metres high.
static func _small_tree(n: Node3D) -> void:
	_body(n, [[Vector3(0, -0.2, 0), 0.10, 0.10], [Vector3(0.03, 0.6, 0), 0.07, 0.07], [Vector3(-0.02, 1.5, 0.03), 0.05, 0.05], [Vector3(0.02, 2.5, 0), 0.02, 0.02]], 7, 0.06, 3, _mat(Color(0.36, 0.27, 0.17), 0.95))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 13:
		var y := 1.05 + 0.13 * i
		var a := i * 2.4
		var far := lerpf(0.75, 0.12, i / 12.0)
		var tip := Vector3(cos(a) * far, y + 0.28, sin(a) * far)
		_rod(n, Vector3(0, y, 0), tip, 0.022, 0.008, _mat(Color(0.36, 0.27, 0.17), 0.95), 5)
		for k in 7:
			var o := tip + Vector3(rng.randf_range(-0.22, 0.22), rng.randf_range(-0.1, 0.16), rng.randf_range(-0.22, 0.22))
			var out := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.2, 0.7), rng.randf_range(-1, 1)).normalized() * 0.24
			var side := out.cross(Vector3.UP).normalized() * 0.07
			var leaf := _mat([Color(0.30, 0.47, 0.16), Color(0.37, 0.53, 0.18), Color(0.45, 0.58, 0.20)][k % 3], 0.8)
			_facets(n, PackedVector3Array([o, o + out * 0.5 + side, o + out, o, o + out, o + out * 0.5 - side, o, o + out, o + out * 0.5 + side, o, o + out * 0.5 - side, o + out]), leaf)


## Laghu's tree: a trunk and one broad bough at 5 metres, with leaves above and behind.
static func _watch_tree(n: Node3D, lv: SliceLevel = null) -> void:
	var bark := StandardMaterial3D.new()
	bark.albedo_texture = load("res://slice/assets/env/lite/jacaranda_jacaranda_tree_trunk_diff_1k.jpg")
	bark.uv1_triplanar = true
	bark.uv1_scale = Vector3.ONE * 0.45
	bark.roughness = 0.95
	_body(n, [[Vector3(0, -0.4, -0.9), 1.25, 1.2], [Vector3(0, 0.3, -0.9), 0.86, 0.84], [Vector3(0, 1.2, -0.9), 0.66, 0.66], [Vector3(0.03, 3.0, -0.9), 0.56, 0.57], [Vector3(0, 4.6, -0.9), 0.52, 0.56], [Vector3(-0.04, 6.2, -0.92), 0.42, 0.42], [Vector3(-0.1, 7.8, -0.95), 0.32, 0.32]], 18, 0.07, 7, bark)
	var last := Vector3(0, 4.5, -0.9)
	for q in [[0.05, 4.72, 0.0], [0.1, 4.80, 1.0], [0.3, 5.0, 2.4], [0.4, 5.4, 3.8], [0.35, 5.95, 4.9]]:
		var next := Vector3(q[0], q[1], q[2])
		_rod(n, last, next, 0.30 - 0.055 * maxf(last.z, 0.0), 0.30 - 0.055 * maxf(next.z, 0.0), bark, 14)
		var knee := SphereMesh.new() # no crack where the bough bends
		knee.radius = 0.30 - 0.055 * maxf(next.z, 0.0)
		knee.height = knee.radius * 2.0
		var k := MeshInstance3D.new()
		k.mesh = knee
		k.material_override = bark
		k.position = next
		k.set_meta("dressed", true)
		n.add_child(k)
		last = next
	# where it stands on, how tall, turned and leaned: every leaf hangs on wood that grows out of the trunk or the bough
	for t in [[Vector3(-0.08, 6.6, -0.94), 7.0, 0.4, Vector3(0, 1, 0)], [Vector3(0.05, 5.9, -0.9), 4.2, 2.0, Vector3(-0.9, 0.8, -0.5)], [Vector3(0, 6.6, -0.9), 3.6, 4.1, Vector3(0.7, 0.9, -1.0)],
			[Vector3(0.35, 5.85, 4.75), 1.7, 1.1, Vector3(-0.5, 0.6, 0.9)], [Vector3(0.38, 5.35, 3.7), 1.5, 5.0, Vector3(0.9, 0.35, 0.6)]]:
		_twig(n, lv, t[0], t[1], t[2], t[3], bark)


## A real mango tree of the forest, small, as a branch.
static func _twig(n: Node3D, lv: SliceLevel, at: Vector3, tall: float, turn: float, way: Vector3, bark: Material) -> void:
	if lv == null: # on a bare floor, without a level
		return
	lv._mm_load("k_mango")
	var e: Dictionary = lv._mm["k_mango"][0]
	var limbs := lv._limbs(e.parts)
	var foot := Vector3.ZERO
	var many := 0
	for part in e.parts:
		if part[0] == limbs:
			for v: Vector3 in limbs.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				var p: Vector3 = part[1] * v
				if p.y < e.h * 0.06:
					foot += p
					many += 1
	foot /= maxi(many, 1)
	var y := way.normalized()
	var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	var b := (Basis(x, y, x.cross(y)) * Basis(Vector3.UP, turn)).scaled(Vector3.ONE * tall / e.h)
	for part in e.parts:
		var m := MeshInstance3D.new()
		m.mesh = part[0]
		m.transform = Transform3D(b, at - b * foot) * (part[1] as Transform3D)
		for i in m.mesh.get_surface_count():
			var was: Material = m.mesh.surface_get_material(i)
			if was and (was.resource_name.ends_with("cast_wood") or was.resource_name.ends_with("cast_branches")):
				m.set_surface_override_material(i, bark)
		n.add_child(m)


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
	n.set_meta("hangs", true) # always in somebody's hands or beside him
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


## A stone of the bridge with the name of Rama on it: on top and on the side that people look at (-x).
static func _name_stone() -> Node3D:
	var n := Node3D.new()
	var m := MeshInstance3D.new()
	m.mesh = SliceCauseway._block()
	m.material_override = SliceStones.skin if SliceStones.skin else _mat(Color(0.5, 0.47, 0.42))
	m.scale = Vector3(3.12, 2.0, 3.12)
	m.position.y = 1.0
	m.set_meta("dressed", true)
	n.add_child(m)
	for q in [[Vector3(0, 2.012, 0.2), Vector3(-PI / 2, PI, 0), 0.0062], [Vector3(-1.572, 1.05, 0), Vector3(0, -PI / 2, 0), 0.0050]]:
		var l := Label3D.new()
		l.text = "राम"
		l.font = load("res://slice/assets/fonts/Eczar.ttf")
		l.font_size = 150
		l.pixel_size = q[2]
		l.outline_size = 0
		l.modulate = Color(0.80, 0.16, 0.05)
		l.shaded = true
		l.alpha_cut = Label3D.ALPHA_CUT_DISCARD
		l.position = q[0]
		l.rotation = q[1]
		n.add_child(l)
	return n


## A small basket of split cane, full of pebbles, 0.34 m wide.
static func _basket() -> Node3D:
	var n := Node3D.new()
	var st := SliceSeaThings.new()
	st.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.line = -99.0
	var ring := func(y: float, r: float, thick: float, c: Color) -> void:
		for i in 14:
			var a := TAU * i / 14.0
			var b := TAU * (i + 1) / 14.0
			st.pole(Vector3(cos(a) * r, y, sin(a) * r), Vector3(cos(b) * r, y, sin(b) * r), thick, thick, c, 5, false)
	for k in 7:
		ring.call(0.015 + k * 0.026, 0.115 + 0.055 * sin(k / 6.0 * PI * 0.5), 0.016, Color(0.62, 0.44, 0.22) if k % 2 else Color(0.50, 0.33, 0.15))
	ring.call(0.195, 0.172, 0.021, Color(0.42, 0.26, 0.11))
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for i in 22:
		var a := rng.randf() * TAU
		var r := 0.135 * sqrt(rng.randf())
		var p := Vector3(cos(a) * r, 0.175 + 0.05 * (1.0 - r / 0.135), sin(a) * r)
		var s := rng.randf_range(0.018, 0.034)
		st.pole(p - Vector3(0, s, 0), p + Vector3(0, s * 0.6, 0), s * 1.1, s * 0.7, Color(0.55, 0.52, 0.47).lightened(rng.randf_range(-0.2, 0.25)), 6)
	var m := MeshInstance3D.new()
	m.mesh = st.st.commit()
	m.material_override = SliceStrand._skin(0.9)
	m.set_meta("dressed", true)
	n.add_child(m)
	return n

static func _two(c: Color) -> StandardMaterial3D:
	var m := _mat(c, 0.8).duplicate() as StandardMaterial3D
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


static func _turned_on_a_wheel(n: Node3D, rows: Array, m: Material, sides := 12) -> void:
	_body(n, rows.map(func(r): return [Vector3(0, r[0], 0), r[1], r[1]]), sides, 0.0, 1, m)


## Its middle is the middle of the upper arm, which stands along y.
static func _armlet(n: Node3D) -> void:
	var gold := _mat(GOLD, 0.25, 0.9)
	for i in 14:
		var a := TAU * i / 14
		var b := TAU * (i + 1) / 14
		for y in [-0.022, 0.022]:
			_rod(n, Vector3(cos(a) * 0.072, y, sin(a) * 0.072), Vector3(cos(b) * 0.072, y, sin(b) * 0.072), 0.008, 0.008, gold)
		_gem(n, Vector3(cos(a) * 0.072, 0, sin(a) * 0.072), 0.012, Color(0.04, 0.55, 0.22) if i % 2 == 0 else GOLD, 1.2)
	_gem(n, Vector3(0, 0, 0.080), 0.024, Color(0.03, 0.60, 0.24), 1.2)


static func _ring(n: Node3D) -> void:
	var gold := _mat(GOLD, 0.2, 0.95)
	for i in 12:
		var a := TAU * i / 12
		var b := TAU * (i + 1) / 12
		_rod(n, Vector3(cos(a) * 0.012, sin(a) * 0.012, 0), Vector3(cos(b) * 0.012, sin(b) * 0.012, 0), 0.0028, 0.0028, gold)
	_gem(n, Vector3(0, 0.014, 0), 0.006, Color(0.95, 0.72, 0.28), 0.7)


## A wooden sandal with a knob for the toes. Its sole lies on y = 0, the toes look to +z.
static func _sandal(n: Node3D, side: float) -> void:
	var wood := _mat(Color(0.42, 0.25, 0.13), 0.7)
	_body(n, [[Vector3(0, 0, 0), 0.044, 0.125], [Vector3(0, 0.020, 0), 0.047, 0.130], [Vector3(0, 0.024, 0), 0.040, 0.122]], 14, 0.0, 1, wood)
	_rod(n, Vector3(side * -0.012, 0.022, 0.075), Vector3(side * -0.012, 0.055, 0.075), 0.007, 0.006, wood)
	_gem(n, Vector3(side * -0.012, 0.060, 0.075), 0.012, GOLD)


## Of wood, for a child of five. Its grip is in the fist, the head along +y.
static func _small_mace(n: Node3D) -> void:
	var wood := _mat(Color(0.55, 0.34, 0.17), 0.75)
	_turned_on_a_wheel(n, [[-0.09, 0.012], [-0.075, 0.017], [-0.06, 0.010], [0.14, 0.012], [0.155, 0.022], [0.175, 0.045], [0.21, 0.056], [0.245, 0.046], [0.262, 0.018], [0.285, 0.004]], wood, 9)


static func _wrap(n: Node3D, open: bool) -> void:
	var m := _two(Color(0.74, 0.30, 0.18))
	if not open:
		_body(n, [[Vector3(0, 0, -0.17), 0.025, 0.02], [Vector3(0, 0.01, -0.12), 0.05, 0.045], [Vector3(0, 0.01, 0.05), 0.055, 0.05], [Vector3(0, 0.01, 0.14), 0.075, 0.065], [Vector3(0, 0, 0.21), 0.03, 0.03]], 8, 0.14, 3, m)
		return
	var tris := PackedVector3Array()
	for i in 10: # it hangs over the hand on all sides
		var a := TAU * i / 10
		var b := TAU * (i + 1) / 10
		var p := Vector3(cos(a), 0, sin(a))
		var q := Vector3(cos(b), 0, sin(b))
		var low := func(k: int) -> float: return -0.13 - 0.05 * (k % 2)
		tris.append_array([Vector3(0, -0.012, 0), q * 0.10 + Vector3.UP * -0.010, p * 0.10 + Vector3.UP * -0.010])
		tris.append_array([p * 0.10 + Vector3.UP * -0.010, q * 0.10 + Vector3.UP * -0.010, p * 0.145 + Vector3.UP * low.call(i)])
		tris.append_array([q * 0.10 + Vector3.UP * -0.010, q * 0.145 + Vector3.UP * low.call((i + 1) % 10), p * 0.145 + Vector3.UP * low.call(i)])
	_facets(n, tris, m)


## Its body at the middle, the neck along +x.
static func _veena(n: Node3D) -> void:
	var wood := _mat(Color(0.45, 0.20, 0.09), 0.45)
	var pale := _mat(Color(0.86, 0.72, 0.48), 0.6)
	_gem(n, Vector3.ZERO, 0.135, Color(0.45, 0.20, 0.09), 0.9)
	_gem(n, Vector3(0.0, 0.0, 0.045), 0.112, Color(0.86, 0.72, 0.48), 0.9)
	_rod(n, Vector3(0.08, 0, 0.03), Vector3(0.86, 0, 0.03), 0.030, 0.024, wood, 8)
	_gem(n, Vector3(0.70, -0.09, 0.0), 0.085, Color(0.62, 0.40, 0.18), 1.0)
	_rod(n, Vector3(0.86, 0, 0.03), Vector3(0.96, -0.03, -0.03), 0.024, 0.014, wood, 8)
	for i in 9: # frets
		_rod(n, Vector3(0.18 + 0.065 * i, -0.022, 0.060), Vector3(0.18 + 0.065 * i, 0.022, 0.060), 0.004, 0.004, _mat(GOLD, 0.3, 0.9), 4)
	for i in 4:
		_rod(n, Vector3(-0.09, -0.012 + 0.008 * i, 0.115 - 0.02), Vector3(0.90, -0.012 + 0.008 * i, 0.066), 0.0012, 0.0012, pale, 3)


static func _dish(n: Node3D, full: bool) -> void:
	var metal := _mat(Color(0.80, 0.52, 0.26), 0.35, 0.8)
	_turned_on_a_wheel(n, [[0.0, 0.10], [0.008, 0.135], [0.030, 0.165], [0.034, 0.158], [0.016, 0.125], [0.012, 0.01]], metal, 16)
	if full: # bread, rice, fruit
		for i in 3:
			_turned_on_a_wheel(n, [[0.020 + 0.012 * i, 0.055], [0.030 + 0.012 * i, 0.060], [0.034 + 0.012 * i, 0.02]], _mat(Color(0.83, 0.63, 0.36)), 9)
		n.get_children().slice(-3).map(func(k): k.position += Vector3(-0.055, 0, 0.02))
		_gem(n, Vector3(0.05, 0.035, -0.03), 0.055, Color(0.95, 0.93, 0.86), 0.7)
		_gem(n, Vector3(0.055, 0.04, 0.065), 0.030, Color(0.90, 0.50, 0.10))
	else: # a cloth over it
		_body(n, [[Vector3(0, 0.02, 0), 0.172, 0.172], [Vector3(0, 0.05, 0), 0.14, 0.14], [Vector3(0, 0.085, 0), 0.05, 0.06]], 11, 0.10, 5, _mat(Color(0.86, 0.80, 0.66)))


## Folded wool, a sack of rice on top, a cord round it.
static func _blankets(n: Node3D) -> void:
	var tints := [Color(0.55, 0.16, 0.12), Color(0.80, 0.70, 0.50), Color(0.24, 0.30, 0.42)]
	for i in 3:
		_body(n, [[Vector3(0, 0.07 * i, 0), 0.235, 0.165], [Vector3(0, 0.07 * i + 0.033, 0), 0.250, 0.180], [Vector3(0, 0.07 * i + 0.066, 0), 0.235, 0.165]], 12, 0.05, i + 2, _mat(tints[i], 0.95))
	_body(n, [[Vector3(0, 0.21, 0), 0.11, 0.09], [Vector3(0, 0.26, 0), 0.12, 0.10], [Vector3(0, 0.31, 0), 0.05, 0.05], [Vector3(0, 0.34, 0), 0.06, 0.055]], 9, 0.10, 7, _mat(Color(0.86, 0.80, 0.66)))
	var cord := _mat(Color(0.36, 0.24, 0.12))
	for z in [-0.172, 0.172]:
		_rod(n, Vector3(0, 0.0, z), Vector3(0, 0.205, z), 0.009, 0.009, cord)


## A great sea shell, open upwards, full of water (0.3 m wide).
static func _shell(n: Node3D) -> void:
	_turned_on_a_wheel(n, [[0.0, 0.03], [0.02, 0.09], [0.06, 0.14], [0.10, 0.155], [0.10, 0.145], [0.06, 0.12], [0.03, 0.05]], _mat(Color(0.93, 0.84, 0.74), 0.35), 18)
	_body(n, [[Vector3(0, 0.075, 0), 0.125, 0.125], [Vector3(0, 0.08, 0), 0.128, 0.128]], 18, 0.0, 1, _mat(Color(0.30, 0.55, 0.62), 0.08))


## Rama's bed on the shore: darbha grass spread on the sand, 2.2 m long (x), pressed down where he has lain.
static func _grass_bed(n: Node3D) -> void:
	var greens := [_mat(Color(0.50, 0.55, 0.24), 0.95), _mat(Color(0.62, 0.62, 0.32), 0.95), _mat(Color(0.42, 0.50, 0.20), 0.95)]
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for k in 3:
		var tris := PackedVector3Array()
		for i in 330:
			var x := rng.randf_range(-1.12, 1.12)
			var z := rng.randf_range(-0.46, 0.46)
			var edge := maxf(absf(x) / 1.12, absf(z) / 0.46)
			var y := 0.012 + (0.075 if edge > 0.74 else 0.022) * rng.randf() # the print of his body
			var a := rng.randf_range(-0.5, 0.5) + (PI if rng.randf() < 0.5 else 0.0)
			var along := Vector3(cos(a), rng.randf_range(-0.02, 0.10) * edge, sin(a)) * rng.randf_range(0.22, 0.42)
			var side := Vector3(-sin(a), 0, cos(a)) * 0.011
			var at := Vector3(x, y, z)
			tris.append_array([at - side, at + along, at + side, at - side, at + side, at + along])
		_facets(n, tris, greens[k])


## Ropes round somebody's upper body, to be worn on DEF-spine.003.
static func _arm_ropes(n: Node3D) -> void:
	var hemp := _mat(Color(0.62, 0.50, 0.32), 0.95)
	for i in 3:
		var m := MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = 0.262
		t.outer_radius = 0.292
		t.rings = 26
		t.ring_segments = 6
		m.mesh = t
		m.material_override = hemp
		m.scale = Vector3(1.0, 1.0, 0.72)
		m.position = Vector3(0, -0.12 + 0.075 * i, 0.0)
		m.rotation = Vector3(0.05 * (i - 1), 0, 0.07 * (1 - i))
		n.add_child(m)


static func _cup(n: Node3D) -> void:
	_turned_on_a_wheel(n, [[0.0, 0.030], [0.008, 0.032], [0.022, 0.012], [0.045, 0.012], [0.060, 0.034], [0.105, 0.042], [0.105, 0.037], [0.065, 0.026]], _mat(GOLD, 0.25, 0.9), 12)


## On a back: its flat side at z = 0, everything else behind it (-z).
static func _pack(n: Node3D) -> void:
	var cloth := _mat(Color(0.52, 0.40, 0.24), 0.95)
	_body(n, [[Vector3(0, -0.34, -0.18), 0.17, 0.13], [Vector3(0, -0.25, -0.20), 0.24, 0.18], [Vector3(0, 0.02, -0.21), 0.26, 0.19], [Vector3(0, 0.24, -0.20), 0.22, 0.17], [Vector3(0, 0.33, -0.19), 0.08, 0.07], [Vector3(0, 0.38, -0.19), 0.11, 0.09]], 10, 0.09, 4, cloth)
	_rod(n, Vector3(-0.32, 0.30, -0.18), Vector3(0.32, 0.30, -0.18), 0.075, 0.075, _mat(Color(0.55, 0.16, 0.12), 0.95), 9)
	_turned_on_a_wheel(n, [[-0.45, 0.02], [-0.44, 0.09], [-0.36, 0.11], [-0.33, 0.10]], _mat(Color(0.25, 0.22, 0.20), 0.4, 0.7), 10)
	n.get_child(-1).position = Vector3(0.16, 0, -0.34)


## Over somebody small who lies on his back: from his feet (-z) to his chest (+z), in soft folds, its hem on the ground.
static func _blanket_over(n: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var at := func(i: int, k: int) -> Vector3:
		var u := (i - 4) / 4.0
		var v := (k - 5) / 5.0
		var hem := maxf(absf(u), absf(v))
		var y := 0.0 if hem > 0.99 else 0.27 * (1.0 - pow(absf(u), 2.6)) * (0.82 + 0.18 * v) + 0.018 * sin(i * 2.3 + k * 1.7)
		return Vector3(u * (0.44 + 0.03 * sin(k * 1.9)), maxf(y, 0.012), v * 0.52)
	for i in 8:
		for k in 10:
			var a: Vector3 = at.call(i, k)
			var b: Vector3 = at.call(i + 1, k)
			var c: Vector3 = at.call(i, k + 1)
			var e: Vector3 = at.call(i + 1, k + 1)
			for v in [a, b, c, b, e, c]:
				st.add_vertex(v)
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mat := _two(Color(0.42, 0.16, 0.10))
	m.material_override = mat
	n.add_child(m)


## A short cord of undyed wool with knots in it, as it hangs from a hand.
static func _cord(n: Node3D) -> void:
	var m := _two(Color(0.80, 0.66, 0.42))
	for i in 9:
		var y := -i * 0.034
		var x := 0.012 * sin(i * 1.3)
		var s := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.006
		c.bottom_radius = 0.006
		c.height = 0.036
		c.radial_segments = 6
		s.mesh = c
		s.material_override = m
		s.position = Vector3(x, y, 0)
		n.add_child(s)
		var k := MeshInstance3D.new()
		var b := SphereMesh.new()
		b.radius = 0.0125
		b.height = 0.022
		b.radial_segments = 6
		b.rings = 3
		k.mesh = b
		k.material_override = m
		k.position = Vector3(x, y - 0.017, 0)
		n.add_child(k)
## Cushions to lie on, 0.2 m high; the bolsters at +x, he who lies there looks to +z.
static func _bench(n: Node3D) -> void: # a low bench for two in the king's hall: dark wood, gold, a red cushion; 0.45 m high
	var wood := _mat(Color(0.24, 0.12, 0.07), 0.6)
	var gold := _mat(GOLD, 0.35, 0.8)
	for q in [[Vector3(2.1, 0.09, 0.62), Vector3(0, 0.325, 0), wood], [Vector3(2.12, 0.03, 0.64), Vector3(0, 0.285, 0), gold], [Vector3(1.96, 0.09, 0.54), Vector3(0, 0.41, 0), _mat(Color(0.50, 0.11, 0.10), 0.95)]]:
		var b := MeshInstance3D.new()
		b.mesh = BoxMesh.new()
		b.mesh.size = q[0]
		b.position = q[1]
		b.material_override = q[2]
		n.add_child(b)
	for x in [-0.92, 0.92]:
		for z in [-0.22, 0.22]:
			_rod(n, Vector3(x, 0.0, z), Vector3(x, 0.28, z), 0.075, 0.05, wood, 8)
			_gem(n, Vector3(x, 0.14, z * 1.28), 0.025, GOLD)


static func _couch(n: Node3D) -> void:
	var red := _mat(Color(0.50, 0.11, 0.10), 0.95)
	_body(n, [[Vector3(0, 0.0, 0), 1.02, 0.52], [Vector3(0, 0.05, 0), 1.08, 0.57], [Vector3(0, 0.15, 0), 1.08, 0.57], [Vector3(0, 0.20, 0), 1.00, 0.50]], 14, 0.02, 3, red)
	_rod(n, Vector3(-0.98, 0.10, 0.555), Vector3(0.98, 0.10, 0.555), 0.022, 0.022, _mat(GOLD, 0.35, 0.8))
	for q in [[0.62, 0.33, Color(0.78, 0.50, 0.14)], [0.84, 0.44, Color(0.16, 0.30, 0.34)]]:
		var m := _mat(q[2], 0.95)
		_rod(n, Vector3(q[0], q[1], -0.42), Vector3(q[0], q[1], 0.42), 0.145, 0.145, m, 10)
		for z in [-1.0, 1.0]:
			_rod(n, Vector3(q[0], q[1], 0.42 * z), Vector3(q[0], q[1], 0.49 * z), 0.145, 0.05, m, 10)
			_gem(n, Vector3(q[0], q[1], 0.50 * z), 0.035, GOLD)


## The veena on a low stand, 0.75 m high, under its cloth or bare.
static func _veena_rest(n: Node3D, covered: bool) -> void:
	var wood := _mat(Color(0.30, 0.16, 0.08), 0.6)
	for x in [-0.30, 0.42]:
		for z in [-0.17, 0.17]:
			_rod(n, Vector3(x, 0, z * 1.25), Vector3(x, 0.72, z), 0.026, 0.022, wood)
		_rod(n, Vector3(x, 0.70, -0.21), Vector3(x, 0.70, 0.21), 0.026, 0.026, wood)
	_rod(n, Vector3(-0.30, 0.30, 0), Vector3(0.42, 0.30, 0), 0.02, 0.02, wood)
	if not covered:
		var v := Node3D.new()
		n.add_child(v)
		_veena(v)
		v.rotation.x = -PI / 2
		v.position = Vector3(-0.30, 0.86, 0)
		return
	_body(n, [[Vector3(0.08, 0.50, 0), 0.64, 0.27], [Vector3(0.08, 0.78, 0), 0.60, 0.22], [Vector3(0.03, 0.93, 0), 0.50, 0.15], [Vector3(-0.12, 1.00, 0), 0.24, 0.09], [Vector3(-0.22, 1.02, 0), 0.06, 0.05]], 13, 0.12, 9, _mat(Color(0.36, 0.16, 0.30), 0.95))


## A cloth that hangs from the hand that holds it.
static func _hanging(n: Node3D) -> void:
	_body(n, [[Vector3(0, 0.02, 0), 0.03, 0.03], [Vector3(0, -0.12, 0.01), 0.09, 0.06], [Vector3(0.01, -0.45, 0.02), 0.16, 0.08], [Vector3(0.0, -0.72, 0.01), 0.20, 0.09]], 9, 0.18, 6, _mat(Color(0.36, 0.16, 0.30), 0.95))


## Along +z, its end at the string.
static func _arrow(n: Node3D) -> void:
	_rod(n, Vector3.ZERO, Vector3(0, 0, 0.80), 0.006, 0.006, _mat(Color(0.52, 0.36, 0.18)))
	_rod(n, Vector3(0, 0, 0.80), Vector3(0, 0, 0.88), 0.016, 0.001, _mat(Color(0.62, 0.62, 0.60), 0.3, 0.9), 4)
	for i in 3:
		var a := TAU * i / 3.0
		_rod(n, Vector3(cos(a), sin(a), 0) * 0.012 + Vector3(0, 0, 0.04), Vector3(cos(a), sin(a), 0) * 0.012 + Vector3(0, 0, 0.15), 0.013, 0.004, _mat(Color(0.88, 0.84, 0.74)), 3)


## Angada's mace as it lies in the grass, its head towards +z.
static func _laid_mace(n: Node3D) -> void:
	var m := PolyArms.make("angada_gada")
	m.set_meta("dressed", true)
	n.add_child(m)
	m.rotation = Vector3(PI / 2, 0, 0)
	m.position.y = 0.10


## A rock with a flat top, so high; half its width and half its depth.
static func _slab(n: Node3D, high: float, wide: float, deep: float, seed_: int) -> void:
	_body(n, [[Vector3(0, -0.25, 0), wide * 1.12, deep * 1.18], [Vector3(0, high * 0.45, 0), wide * 1.10, deep * 1.12], [Vector3(0, high * 0.88, 0), wide * 1.04, deep * 1.02], [Vector3(0, high, 0), wide * 0.93, deep * 0.88]], 11, 0.07, seed_, _mat(Color(0.47, 0.44, 0.40), 0.95))


## A signalling cloth that hangs from the hand that holds it.
static func _rag(n: Node3D, c: Color) -> void:
	n.set_meta("hangs", true)
	var p := PackedVector3Array()
	for i in 4:
		var y0 := -0.14 * i
		var a := Vector3(-0.05 - 0.05 * i, y0, 0.03 * (i % 2))
		var b := Vector3(0.05 + 0.05 * i, y0, 0.0)
		var e := Vector3(-0.10 - 0.05 * i, y0 - 0.14, 0.03 * ((i + 1) % 2))
		var f := Vector3(0.10 + 0.05 * i, y0 - 0.14, 0.0)
		p.append_array([a, b, e, b, f, e])
	_facets(n, p, _two(c))


static func _toy_horse(n: Node3D) -> void:
	var wood := _mat(Color(0.55, 0.33, 0.17), 0.8)
	_body(n, [[Vector3(0, 0.17, -0.12), 0.03, 0.03], [Vector3(0, 0.17, -0.08), 0.05, 0.05], [Vector3(0, 0.17, 0.06), 0.045, 0.05], [Vector3(0, 0.19, 0.10), 0.03, 0.04]], 7, 0.05, 3, wood)
	_body(n, [[Vector3(0, 0.17, 0.08), 0.03, 0.035], [Vector3(0, 0.27, 0.13), 0.025, 0.03], [Vector3(0, 0.29, 0.17), 0.022, 0.025], [Vector3(0, 0.26, 0.22), 0.015, 0.015]], 6, 0.05, 4, wood)
	for q in [[-0.03, -0.09], [0.03, -0.09], [-0.03, 0.06], [0.03, 0.06]]:
		SliceTask._rod(Vector3(q[0], 0.15, q[1]), Vector3(q[0] * 1.2, 0.0, q[1]), 0.012, wood, n)


## The deck of the flying chariot: a small golden pavilion with a rail, open towards +z.
static func _sky_deck(n: Node3D) -> void:
	n.set_meta("hangs", true)
	var c := SliceCarver.new()
	c.box(Vector3(0, -0.5, 0), Vector3(7.0, 0.5, 5.4), "geese", false, true, true)
	c.box(Vector3(0, -1.0, 0), Vector3(5.4, 0.5, 4.0), "petals", false, false, true)
	for x in [-3.2, 3.2]:
		for z in [-2.4, 2.4]:
			SliceOrnate.pillar(c, Vector3(x, 0, z), 3.4, 0.20, 1.0)
		c.box(Vector3(x, 0.78, 0), Vector3(0.16, 0.14, 4.6), "beads", false, true, true)
		for i in 6:
			c.box(Vector3(x, 0, -2.0 + 0.8 * i), Vector3(0.12, 0.8, 0.12), "", false, true)
	c.box(Vector3(0, 0.82, 2.45), Vector3(6.3, 0.14, 0.18), "beads", false, true, true)
	for i in 9:
		c.box(Vector3(-2.8 + 0.7 * i, 0, 2.45), Vector3(0.12, 0.84, 0.12), "", false, true)
	c.box(Vector3(0, 3.4, 0), Vector3(7.2, 0.4, 5.6), "vine", false, true, true)
	SliceOrnate.shala(c, Vector3(0, 3.8, 0), 6.0, 3.6, 2.0, 1.0)
	var m := MeshInstance3D.new()
	m.mesh = c.mesh()
	m.material_override = SliceOrnate.stone("lanka", null)
	n.add_child(m)


## Rama's ring: a heavy band and a flat seal with fine lines cut into it.
static func _seal_ring(n: Node3D) -> void:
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
## A finger's furrows: the line of the shore, three strokes that come in from the sea, and a ring for the camp fire.
static func _sand_map(n: Node3D) -> void:
	var wet := _mat(Color(0.30, 0.22, 0.14), 0.95)
	var ways := [[Vector2(-0.75, 0.10), Vector2(-0.42, 0.22), Vector2(-0.1, 0.12), Vector2(0.25, 0.22), Vector2(0.75, 0.08)],
		[Vector2(-0.55, 0.62), Vector2(-0.48, 0.30)], [Vector2(0.02, 0.66), Vector2(0.02, 0.26)], [Vector2(0.58, 0.60), Vector2(0.50, 0.26)]]
	var fire := []
	for i in 9:
		fire.append(Vector2(0.02, -0.28) + Vector2.from_angle(i * TAU / 8.0) * 0.10)
	ways.append(fire)
	for w: Array in ways:
		for i in w.size() - 1:
			var a: Vector2 = w[i]
			var b: Vector2 = w[i + 1]
			var m := MeshInstance3D.new()
			var q := BoxMesh.new()
			q.size = Vector3(0.035, 0.012, a.distance_to(b) + 0.03)
			m.mesh = q
			m.material_override = wet
			m.position = Vector3((a.x + b.x) * 0.5, 0.012, (a.y + b.y) * 0.5)
			m.rotation.y = atan2(b.x - a.x, b.y - a.y)
			n.add_child(m)
## Knobbly skin: rows of small blunt spikes on a long green and yellow body; its middle is the origin.
static func _jackfruit(n: Node3D) -> void:
	var skin := _two(Color(0.62, 0.60, 0.20))
	var under := _mat(Color(0.47, 0.47, 0.14), 0.95)
	var rows := []
	for i in 9:
		var a := PI * (i + 0.35) / 8.7
		rows.append([Vector3(0.012 * sin(a * 2.0), -cos(a) * 0.24, 0.0), sin(a) * 0.150 + 0.008, sin(a) * 0.142 + 0.008])
	_body(n, rows, 12, 0.04, 7, under)
	var t := PackedVector3Array()
	for i in 13:
		var a := PI * (i + 1.0) / 14.0
		var many := maxi(5, int(19 * sin(a)))
		for j in many:
			var b := TAU * (j + 0.5 * (i % 2)) / many
			var out := Vector3(cos(b) * sin(a), -cos(a) * 0.62, sin(b) * sin(a)).normalized()
			var p := Vector3(cos(b) * (sin(a) * 0.150 + 0.004), -cos(a) * 0.24, sin(b) * (sin(a) * 0.142 + 0.004))
			var u := out.cross(Vector3.UP).normalized() * 0.024
			var v := u.cross(out).normalized() * 0.024
			var c := [p + u, p + v, p - u, p - v]
			for k in 4:
				t.append_array([p + out * 0.020, c[(k + 1) % 4], c[k]])
	_facets(n, t, skin)
	_rod(n, Vector3(0.0, 0.225, 0.0), Vector3(0.012, 0.325, 0.0), 0.024, 0.017, _mat(Color(0.30, 0.22, 0.10)), 7)


## The herb that wakes the wounded: five stems out of one fist, narrow leaves, pale flowers that shine a little by themselves.
static func _herb_sprig(n: Node3D) -> void:
	var stem := _mat(Color(0.24, 0.40, 0.17), 0.8)
	var leaf := _mat(Color(0.33, 0.55, 0.24), 0.75)
	var flower := StandardMaterial3D.new()
	flower.albedo_color = Color(0.98, 0.95, 0.78)
	flower.emission_enabled = true
	flower.emission = Color(1.0, 0.92, 0.62)
	flower.emission_energy_multiplier = 0.7
	flower.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in 5:
		var a := TAU * i / 5.0 + 0.4
		var way := Vector3(cos(a) * 0.36, 1.0, sin(a) * 0.36) if i else Vector3(0.05, 1.12, 0.0)
		var foot := Vector3(cos(a) * 0.006, -0.05, sin(a) * 0.006)
		var tip := foot + way * 0.20
		_rod(n, foot, tip, 0.0035, 0.002, stem, 5)
		var tris := PackedVector3Array()
		for k in 4:
			var o := foot.lerp(tip, 0.38 + 0.16 * k)
			var out := Vector3(cos(a + 2.4 * k), 0.55, sin(a + 2.4 * k)) * 0.062
			var side := out.cross(Vector3.UP).normalized() * 0.013
			tris.append_array([o, o + out * 0.5 + side, o + out, o, o + out, o + out * 0.5 - side, o + out, o + out * 0.5 + side, o, o + out * 0.5 - side, o + out, o])
		_facets(n, tris, leaf)
		tris = PackedVector3Array()
		for k in 5: # five petals
			var b := TAU * k / 5.0
			tris.append_array([tip, tip + Vector3(cos(b - 0.4), 0.45, sin(b - 0.4)) * 0.026, tip + Vector3(cos(b + 0.4), 0.45, sin(b + 0.4)) * 0.026])
		_facets(n, tris, flower)


## A strip of palm leaf with four lines scratched into it; folded in three it lies in the hand.
static func _leaf(n: Node3D, open: bool) -> void:
	var leaf := _two(Color(0.80, 0.70, 0.42))
	var w := 0.15 if open else 0.055
	var t := PackedVector3Array()
	for layer in 1 if open else 3:
		var y := 0.004 * layer
		for i in 6:
			var x0 := lerpf(-w, w, i / 6.0)
			var x1 := lerpf(-w, w, (i + 1) / 6.0)
			var y0 := y + 0.10 * x0 * x0 / w
			var y1 := y + 0.10 * x1 * x1 / w
			t.append_array([Vector3(x0, y0, -0.032), Vector3(x1, y1, -0.032), Vector3(x1, y1, 0.032), Vector3(x0, y0, -0.032), Vector3(x1, y1, 0.032), Vector3(x0, y0, 0.032)])
	_facets(n, t, leaf)
	if open:
		var ink := _mat(Color(0.20, 0.13, 0.08))
		for i in 4:
			var z := -0.021 + 0.014 * i
			for j in 11 if i < 3 else 6:
				var x := -0.125 + 0.0235 * j
				_rod(n, Vector3(x, 0.10 * x * x / w + 0.002, z), Vector3(x + 0.014, 0.10 * x * x / w + 0.002, z + 0.002 * (j % 3 - 1)), 0.0017, 0.0017, ink, 3)
	else:
		_rod(n, Vector3(0, 0.0, -0.034), Vector3(0, 0.0, 0.034), 0.004, 0.004, _mat(Color(0.62, 0.16, 0.10)), 4)


static func _bean_bowl(n: Node3D) -> void:
	_turned_on_a_wheel(n, [[0.0, 0.12], [0.03, 0.15], [0.10, 0.175], [0.105, 0.165], [0.045, 0.13], [0.045, 0.01]], _mat(Color(0.66, 0.36, 0.20)), 14)
	for i in 26:
		var r := 0.13 * sqrt(i / 26.0)
		_gem(n, Vector3(cos(i * 2.4) * r, 0.065 + 0.02 * (1.0 - r * 7.0), sin(i * 2.4) * r), 0.015, Color(0.62, 0.70, 0.36), 0.8)
