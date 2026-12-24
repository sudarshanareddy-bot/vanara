class_name Land
extends Node3D
## The southern shore, the sea, the far country and the growing bridge.
## South (Lanka) is -Z. West, where the sun goes down, is +X.

const TOP := 1.0 ## how high the bridge stands above the water
const HALF := 3.1 ## half its width
const GOAL := 92.0 ## how long it must become to touch the islet

var built := 0.0
var rng := RandomNumberGenerator.new()
var stones: Array[Mesh] = []
var _hill := FastNoiseLite.new()
var _plant: ShaderMaterial


func _ready() -> void:
	rng.seed = 108
	_hill.seed = 4
	_hill.frequency = 0.022
	_plant = ShaderMaterial.new()
	_plant.shader = load("res://world/plant.gdshader")
	_light()
	_ground()
	_sea()
	_clouds()
	_plants()
	_far()
	for i in 6:
		var s := Shape.new(null, 20 + i)
		s.shade = 0.08
		s.ball(Vector3.ZERO, Vector3(rng.randf_range(0.62, 0.86), rng.randf_range(0.5, 0.68), 0.80), [Color("6d6a6b"), Color("595a60"), Color("7d7671")][i % 3], Callable(), Shape.PLAIN, 0.13, 1, 0.62)
		stones.append(s.mesh())
		stones[-1].surface_set_material(0, granite())
	_apron()
	grow(62.0, false)


static func bend(z: float) -> float:
	return 5.5 * sin(-z * 0.034)


func land_y(x: float, z: float) -> float:
	var shore := z - 2.0 + 3.0 * sin(x * 0.06 + 1.0) + 2.0 * sin(x * 0.15)
	var y := shore * 0.13 if shore < 0 else shore * 0.07 + 0.0011 * shore * shore
	var head := smoothstep(26.0, 60.0, absf(x + 4.0)) * smoothstep(-14.0, 14.0, z)
	y += head * (7.0 + 9.0 * _hill.get_noise_2d(x * 1.4, z * 1.4))
	y += smoothstep(26.0, 70.0, z) * (5.0 + 10.0 * _hill.get_noise_2d(x, z))
	# the islet at the far end
	var d := Vector2(x - bend(-GOAL - 8.0), z + GOAL + 8.0).length()
	y = maxf(y, 2.3 - d * d * 0.022)
	return maxf(y, -5.0)


## Where feet stand. -99 = water.
func floor_y(x: float, z: float) -> float:
	var y := land_y(x, z)
	if z < 5.0 and z > -built and absf(x - bend(z)) < HALF:
		y = maxf(y, TOP * smoothstep(5.0, 1.0, z) if z > 1.0 else TOP)
	return y if y > -0.35 else -99.0


func _light() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-19, 74, 0) # from the south-west, low
	sun.light_color = Color("ffc68e")
	sun.light_energy = 3.1
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 110
	sun.shadow_blur = 1.8
	add_child(sun)
	# the cool light of the open sky from the other side, so forms stay clear
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-38, -150 + 180 + 62 - 215, 0)
	fill.light_color = Color("9cc3e6")
	fill.light_energy = 0.35
	fill.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	add_child(fill)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://world/sky.gdshader")
	e.sky = Sky.new()
	e.sky.sky_material = sm
	e.background_mode = Environment.BG_SKY
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("a9bccb")
	e.ambient_light_energy = 0.36
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_white = 5.0
	e.tonemap_exposure = 1.05
	e.ssao_enabled = true
	e.ssao_radius = 1.2
	e.ssao_intensity = 2.0
	e.glow_enabled = true
	e.glow_intensity = 0.35
	e.glow_hdr_threshold = 1.8
	e.fog_enabled = true
	e.fog_light_color = Color("e3c3a4")
	e.fog_density = 0.0016
	e.fog_sun_scatter = 0.1
	e.fog_sky_affect = 0.0
	e.adjustment_enabled = true
	e.adjustment_saturation = 1.02
	e.adjustment_contrast = 1.05
	we.environment = e
	add_child(we)


func _ground() -> void:
	var s := Shape.new(null, 3)
	s.shade = 0.045
	var step := 2.6
	var nx := 72
	var nz := 62
	var pts := {}
	for i in nx + 1:
		for j in nz + 1:
			var x := (i - nx * 0.5) * step + rng.randf_range(-0.8, 0.8)
			var z := -24.0 + j * step + rng.randf_range(-0.8, 0.8)
			pts[Vector2i(i, j)] = Vector3(x, land_y(x, z), z)
	for i in nx:
		for j in nz:
			var a: Vector3 = pts[Vector2i(i, j)]
			var b: Vector3 = pts[Vector2i(i + 1, j)]
			var c: Vector3 = pts[Vector2i(i + 1, j + 1)]
			var d: Vector3 = pts[Vector2i(i, j + 1)]
			for t in [[a, b, c], [a, c, d]]:
				_earth(s, t[0], t[1], t[2])
	var isle := Vector2(bend(-GOAL - 8.0), -GOAL - 8.0)
	for i in 14:
		for j in 14:
			var f := func(ii: int, jj: int) -> Vector3:
				var x := isle.x + (ii - 7) * 2.0 + 0.5 * sin(ii * 7.0 + jj * 3.0)
				var z := isle.y + (jj - 7) * 2.0 + 0.5 * sin(ii * 2.0 + jj * 5.0)
				return Vector3(x, land_y(x, z), z)
			_earth(s, f.call(i, j), f.call(i + 1, j), f.call(i + 1, j + 1))
			_earth(s, f.call(i, j), f.call(i + 1, j + 1), f.call(i, j + 1))
	add_child(s.node())


func _earth(s: Shape, a: Vector3, b: Vector3, c: Vector3) -> void:
	var m := (a + b + c) / 3.0
	var n := (b - a).cross(c - a).normalized()
	var col := Color("e2b468")
	if m.y < 0.35:
		col = Color("b98850")
	elif absf(n.y) < 0.80:
		col = Color("8a6250") if rng.randf() < 0.5 else Color("7a5648")
	elif m.y > 2.0 + rng.randf() * 0.8:
		col = [Color("68813f"), Color("778d47"), Color("5a753d")][rng.randi() % 3]
	elif m.y > 1.5:
		col = Color("c0aa55")
	s.tri(a, b, c, Vector3.UP, col)


func _sea() -> void:
	for big in [false, true]:
		var p := PlaneMesh.new()
		p.size = Vector2(2600, 2600) if big else Vector2(240, 240)
		p.subdivide_width = 170 if big else 150
		p.subdivide_depth = p.subdivide_width
		var m := MeshInstance3D.new()
		var mat := ShaderMaterial.new()
		mat.shader = load("res://world/sea.gdshader")
		mat.set_shader_parameter("hole", 117.0 if big else 0.0)
		m.mesh = p
		m.material_override = mat
		m.position = Vector3(0, 0, -40)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
	var bed := MeshInstance3D.new()
	var bp := PlaneMesh.new()
	bp.size = Vector2(3000, 3000)
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Color("0c3742")
	bp.material = bm
	bed.mesh = bp
	bed.position.y = -5.2
	add_child(bed)


func many(mesh: Mesh, at: Array, mat: Material = null) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat
	add_child(n)
	return n


func _clouds() -> void:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 1.0
	mat.disable_fog = true
	mat.emission_enabled = true
	mat.emission = Color("c98a72")
	mat.emission_energy_multiplier = 0.2
	for v in 5:
		var s := Shape.new(null, 60 + v)
		s.shade = 0.02
		for i in 5 + v % 3:
			var r := rng.randf_range(5, 11) * (1.0 - absf(i - 3) * 0.12)
			s.ball(Vector3((i - 3) * 8.0 + rng.randf_range(-2, 2), r * 0.25, rng.randf_range(-4, 4)), Vector3(r * 1.35, r * 0.62, r), Color("fff1e2"), Callable(), Shape.PLAIN, 0.14, 1)
		var at := []
		for i in 60:
			var a := rng.randf() * TAU
			var d := 240.0 + 1500.0 * pow(rng.randf(), 0.8)
			var k := rng.randf_range(0.4, 1.45) * (0.55 + d / 1500.0)
			at.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(k * 1.5, k * 0.75, k)), Vector3(cos(a) * d, rng.randf_range(95, 135) + d * 0.03, sin(a) * d)))
		var n := many(s.mesh(), at, mat)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _palm(v: int) -> Mesh:
	var s := Shape.new(null, 80 + v)
	var h := 7.0 + v * 1.1
	var lean := 1.6 - v * 0.9
	var path := []
	var rad := []
	for i in 8:
		var t := i / 7.0
		path.append(Vector3(lean * t * t, h * t - 0.4, 0.3 * sin(t * 3.0)))
		rad.append(lerpf(0.30, 0.13, sqrt(t)))
	s.tube(path, rad, 7, func(i: int, _j: int) -> Color: return Color("8d6845") if i % 2 else Color("76543a"))
	var top: Vector3 = path[-1]
	for i in 5:
		s.ball(top + Vector3(cos(i * 1.3) * 0.25, -0.2, sin(i * 1.3) * 0.25), Vector3.ONE * 0.17, Color("6d7a2c") if i % 2 else Color("8a5a2a"), Callable(), Shape.PLAIN, 0, 0)
	for f in 11:
		var a := TAU * f / 11.0 + rng.randf_range(-0.15, 0.15)
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-out.z, 0, out.x)
		var rise: float = [0.9, 0.35, 0.6][f % 3]
		var g := func(t: float) -> Vector3: return top + out * 3.5 * t + Vector3.UP * (rise * 2.6 * t - (rise + 1.5) * 2.0 * t * t)
		var col: Color = [Color("55783a"), Color("6d8a42"), Color("46683a")][f % 3]
		for i in 9:
			var t0 := i / 9.0
			var t1 := (i + 1) / 9.0
			var w := 0.75 * sin(PI * clampf(t0 * 0.86 + 0.16, 0, 1))
			for x in [1.0, -1.0]:
				var tip: Vector3 = g.call(minf(t1 + 0.07, 1.05)) + side * x * w - Vector3.UP * w * 0.42
				s.tri(g.call(t0), g.call(t1), tip, Vector3.UP, col if x > 0 else col.darkened(0.12))
	return s.mesh()


func _tree(v: int) -> Mesh:
	var s := Shape.new(null, 90 + v)
	s.tube([Vector3(0, -0.4, 0), Vector3(0.2, 1.4, 0), Vector3(-0.1, 3.0, 0.2)], [0.5, 0.34, 0.26], 7, Color("5f4030"))
	for i in 7:
		var a := i * 2.4
		var r := 0.0 if i == 0 else 1.7
		s.ball(Vector3(cos(a) * r, 4.4 - r * 0.3 + rng.randf_range(-0.4, 0.5), sin(a) * r), Vector3(1.6, 1.15, 1.6), [Color("4f6f36"), Color("65833f"), Color("415f37")][i % 3], Callable(), Shape.PLAIN, 0.2, 1)
	return s.mesh()


func _tuft(v: int) -> Mesh:
	var s := Shape.new(null, 95 + v)
	for i in 7:
		var a := i * 2.4
		var o := Vector3(cos(a), 0, sin(a)) * 0.16
		s.spike(o, o * 2.6 + Vector3.UP * rng.randf_range(0.35, 0.7), Vector3(0.05, 0, 0), Vector3(0, 0, 0.05), 3, [Color("7fae3e"), Color("5f9436"), Color("9fbe4c")][i % 3])
	if v == 1:
		for i in 3:
			s.ball(Vector3(cos(i * 2.0) * 0.2, 0.5 + i * 0.07, sin(i * 2.0) * 0.2), Vector3(0.08, 0.06, 0.08), Color("f0522c") if i % 2 else Color("ffc23a"), Callable(), Shape.PLAIN, 0, 0)
	return s.mesh()


func _spot(low: float, high: float) -> Vector3:
	for i in 60:
		var x := rng.randf_range(-85, 85)
		var z := rng.randf_range(4, 110)
		var y := land_y(x, z)
		if y > low and y < high and (Vector2(x, z - 8).length() > 13.0):
			return Vector3(x, y, z)
	return Vector3(60, land_y(60, 60), 60)


func _plants() -> void:
	for v in 3:
		var at := []
		for i in 22:
			var p := _spot(1.0, 7.0)
			at.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.85, 1.25)), p))
		if v == 0:
			at.append(Transform3D(Basis(Vector3.UP, 2.6), Vector3(-13, land_y(-13, 9), 9)))
			at.append(Transform3D(Basis(Vector3.UP, 0.4).scaled(Vector3.ONE * 1.15), Vector3(14.5, land_y(14.5, 13), 13)))
			var ic := Vector3(bend(-GOAL - 8), 0, -GOAL - 10)
			at.append(Transform3D(Basis(Vector3.UP, 1.0).scaled(Vector3.ONE * 0.9), ic + Vector3(-3, land_y(ic.x - 3, ic.z), 0)))
		many(_palm(v), at, _plant)
	for v in 2:
		var at := []
		for i in 45:
			at.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.9, 1.7)), _spot(3.4, 30.0)))
		many(_tree(v), at, _plant)
	for v in 2:
		var at := []
		for i in 380:
			at.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.5)), _spot(1.5, 9.0)))
		many(_tuft(v), at, _plant).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# dark rocks along the water
	for v in 3:
		var s := Shape.new(null, 100 + v)
		s.shade = 0.08
		s.ball(Vector3.ZERO, Vector3(1, 0.85, 1), Color("5d5048") if v else Color("6e5a4c"), Callable(), Shape.PLAIN, 0.24, 1)
		var at := []
		for i in 34:
			var x := rng.randf_range(9, 70) * (1 if i % 2 else -1)
			var z := rng.randf_range(-12, 7) + absf(x) * 0.02
			var k := rng.randf_range(0.5, 2.6)
			at.append(Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf() * TAU, rng.randf() * 0.5)).scaled(Vector3(k, k * 0.9, k)), Vector3(x, land_y(x, z) + 0.1, z)))
		many(s.mesh(), at)


## Lanka on its three-peaked hill, small and golden in the haze.
func _far() -> void:
	var s := Shape.new(null, 120)
	s.shade = 0.05
	var o := Vector3(-70, -4, -620)
	for p in [[-105, 58, 80], [0, 92, 96], [110, 66, 84], [-40, 40, 80], [60, 44, 80]]:
		var base := Shape.ring(o + Vector3(p[0], 0, 0), Vector3(p[2], 0, 0), Vector3(0, 0, p[2]), 9)
		var mid := Shape.ring(o + Vector3(p[0] + 4, p[1] * 0.55, 0), Vector3(p[2] * 0.52, 0, 0), Vector3(0, 0, p[2] * 0.5), 9, 0.3)
		var top := Shape.ring(o + Vector3(p[0], p[1], 0), Vector3(p[2] * 0.17, 0, 0), Vector3(0, 0, p[2] * 0.17), 9)
		s.loft([base, mid, top], func(i: int, j: int) -> Color: return Color("4d6b4a") if i == 0 and j % 3 else Color("6e6660"))
	for t in 13: # the golden city: a crowd of towers of every size on the middle peak
		var x := sin(t * 2.4) * (6.0 + t * 2.4)
		var r := 7.0 - t * 0.28
		var h := 34.0 - absf(x) * 0.65 + 6.0 * sin(t * 5.0)
		var b := o + Vector3(x, 84.0 - absf(x) * 0.9, 14 + cos(t * 2.4) * 9.0)
		s.loft([Shape.ring(b - Vector3(0, 14, 0), Vector3(r, 0, 0), Vector3(0, 0, r), 6), Shape.ring(b + Vector3(0, h * 0.35, 0), Vector3(r * 0.8, 0, 0), Vector3(0, 0, r * 0.8), 6), Shape.ring(b + Vector3(0, h * 0.4, 0), Vector3(r, 0, 0), Vector3(0, 0, r), 6), Shape.ring(b + Vector3(0, h * 0.62, 0), Vector3(r * 0.62, 0, 0), Vector3(0, 0, r * 0.62), 6), Shape.ring(b + Vector3(0, h, 0), Vector3(0.3, 0, 0), Vector3(0, 0, 0.3), 6)], Color("f2b94a"))
	var m := s.node()
	m.scale = Vector3(1, 0.7, 1)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)


static var _granite: StandardMaterial3D
## Dark speckled stone.
static func granite() -> StandardMaterial3D:
	if _granite == null:
		var n := FastNoiseLite.new()
		n.frequency = 0.045
		n.fractal_octaves = 4
		n.fractal_gain = 0.75
		var img := n.get_seamless_image(256, 256)
		for x in 256:
			for y in 256:
				var v := img.get_pixel(x, y).r
				v = 0.72 + 0.42 * v + (0.22 if v > 0.68 else 0.0)
				img.set_pixel(x, y, Color(v, v, v))
		img.generate_mipmaps()
		_granite = StandardMaterial3D.new()
		_granite.vertex_color_use_as_albedo = true
		_granite.vertex_color_is_srgb = true
		_granite.albedo_texture = ImageTexture.create_from_image(img)
		_granite.uv1_triplanar = true
		_granite.uv1_scale = Vector3.ONE * 0.9
		_granite.roughness = 0.8
	return _granite


## Stones laid along the water's edge, where the bridge begins.
func _apron() -> void:
	var per := [[], [], [], [], [], []]
	var i := 0
	for a in 24:
		for b in 11:
			var x := (a - 11.5) * 1.05 + rng.randf_range(-0.2, 0.2) + 0.5 * (b % 2)
			var z := 4.6 - b * 0.88 + rng.randf_range(-0.15, 0.15)
			var k := rng.randf_range(0.9, 1.25)
			var y := TOP + rng.randf_range(-0.05, 0.03) - 0.5 * smoothstep(7.5, 12.0, absf(x)) - 0.35 * smoothstep(3.2, 4.8, z)
			per[i % 6].append(Transform3D(Basis.from_euler(Vector3(-PI / 2 + rng.randf_range(-0.07, 0.07), rng.randf_range(-0.5, 0.5), 0), EULER_ORDER_YXZ).scaled(Vector3.ONE * k), Vector3(x, y - 0.50 * k, z)))
			i += 1
	for j in 6:
		many(stones[j], per[j])


## Lays the bridge further out, row by row. Returns the new length.
func grow(by: float, show := true) -> float:
	var to := minf(built + by, GOAL)
	var z := built
	var rows := []
	while z < to - 0.01:
		var n := 7
		for i in n:
			var zz := -z - 0.45 + rng.randf_range(-0.25, 0.25)
			var x := bend(zz) + (i - (n - 1) * 0.5) * 1.04 + rng.randf_range(-0.16, 0.16) + (0.26 if int(z / 0.86) % 2 else -0.26)
			var k := rng.randf_range(0.92, 1.16)
			var drop := 0.0 if i > 0 and i < n - 1 else rng.randf_range(0.0, 0.45)
			var tr := Transform3D(Basis.from_euler(Vector3(-PI / 2 + rng.randf_range(-0.05, 0.05), rng.randf_range(-0.4, 0.4) + PI * (rng.randi() % 2), 0), EULER_ORDER_YXZ).scaled(Vector3.ONE * k), Vector3(x, TOP - 0.50 * k - drop + rng.randf_range(-0.05, 0.03), zz))
			rows.append(tr)
		z += 0.86
	if not show:
		var per := [[], [], [], [], [], []]
		for i in rows.size():
			per[i % 6].append(rows[i])
		for i in 6:
			many(stones[i], per[i])
	else:
		for i in rows.size():
			var m := MeshInstance3D.new()
			m.mesh = stones[i % 6]
			m.transform = rows[i].translated(Vector3(0, -2.2, 0))
			add_child(m)
			var t := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.tween_property(m, "transform", rows[i], 0.55).set_delay(0.02 * i)
	built = to
	return built


## Water thrown up where something falls in.
func splash(at: Vector3, big := 1.0) -> void:
	var p := CPUParticles3D.new()
	var s := Shape.new(null, 7)
	s.ball(Vector3.ZERO, Vector3.ONE * 0.13 * big, Color("eafaf4"), Callable(), Shape.PLAIN, 0, 0)
	p.mesh = s.mesh()
	p.amount = 34
	p.one_shot = true
	p.explosiveness = 0.95
	p.lifetime = 1.1
	p.direction = Vector3.UP
	p.spread = 34
	p.initial_velocity_min = 3.0 * big
	p.initial_velocity_max = 7.5 * big
	p.gravity = Vector3(0, -12, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.5
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.6 * big
	p.position = at
	add_child(p)
	p.emitting = true
	get_tree().create_timer(2.0).timeout.connect(p.queue_free)


func chips(at: Vector3, col := Color("8a7a6c"), n := 16) -> void:
	var p := CPUParticles3D.new()
	var s := Shape.new(null, 8)
	s.ball(Vector3.ZERO, Vector3.ONE * 0.09, col, Callable(), Shape.PLAIN, 0, 0)
	p.mesh = s.mesh()
	p.amount = n
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 0.7
	p.direction = Vector3.UP
	p.spread = 80
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 6.0
	p.gravity = Vector3(0, -14, 0)
	p.position = at
	add_child(p)
	p.emitting = true
	get_tree().create_timer(1.5).timeout.connect(p.queue_free)
