class_name SliceFx
extends RefCounted
## Shared look-building helpers for the dark vertical slice: particle
## systems (fire, smoke, embers, ichor, ash), materials and textures.
## Everything is made in code so it can be tuned in one place.

const GOLD := Color("f2a03d")
const EMBER := Color("c4220f")
const VIOLET := Color("5b2a6e")
const ICHOR := Color(0.16, 0.015, 0.01)

static var _tex := {}


static func soft_dot(name := "dot", hard := 0.0) -> Texture2D:
	var key := name + str(hard)
	if _tex.has(key):
		return _tex[key]
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	if hard > 0.0:
		g.add_point(hard, Color(1, 1, 1, 0.9))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 64
	t.height = 64
	_tex[key] = t
	return t


static func smoke_tex() -> Texture2D:
	if _tex.has("smoke"):
		return _tex.smoke
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	var n := FastNoiseLite.new()
	n.frequency = 0.05
	n.fractal_octaves = 4
	for y in 128:
		for x in 128:
			var d := Vector2(x - 64, y - 64).length() / 64.0
			var a := clampf(1.0 - d, 0, 1)
			a = a * a * clampf(0.55 + n.get_noise_2d(x, y) * 0.9, 0, 1)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	var t := ImageTexture.create_from_image(img)
	_tex.smoke = t
	return t


static func blood_tex(seed_v := 1) -> Texture2D:
	var key := "blood%d" % seed_v
	if _tex.has(key):
		return _tex[key]
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	var n := FastNoiseLite.new()
	n.seed = seed_v
	n.frequency = 0.035
	n.fractal_octaves = 3
	for y in 128:
		for x in 128:
			var d := Vector2(x - 64, y - 64).length() / 64.0
			var v := n.get_noise_2d(x, y) * 0.6 + (1.0 - d) - 0.35
			var a := clampf(v * 4.0, 0, 1)
			img.set_pixel(x, y, Color(0.22, 0.02, 0.015, a * 0.92))
	var t := ImageTexture.create_from_image(img)
	_tex[key] = t
	return t


## One leaf, pointed at both ends.
static func leaf_tex() -> Texture2D:
	if not _tex.has("leaf"):
		var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		for y in 32:
			for x in 32:
				var v := (y - 15.5) / 15.5
				var u := absf(x - 15.5) / 15.5
				var wide := 0.42 * sin(PI * clampf((v + 1.0) * 0.5, 0, 1))
				var c := 0.75 if u < 0.06 else 1.0
				img.set_pixel(x, y, Color(c, c, c, 1.0 if u < wide else 0.0))
		_tex["leaf"] = ImageTexture.create_from_image(img)
	return _tex["leaf"]


## The mark of a blow: a small hot heart with thin uneven rays, no soft ball.
static func star_tex() -> Texture2D:
	if not _tex.has("blow"):
		var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
		var rays := [[0.35, 1.0], [1.3, 0.55], [2.05, 0.9], [2.9, 0.5], [3.6, 1.0], [4.45, 0.6], [5.25, 0.85], [5.9, 0.45]]
		for y in 128:
			for x in 128:
				var p := Vector2(x - 63.5, y - 63.5) / 63.5
				var r := p.length()
				var v := pow(maxf(0.0, 1.0 - r / 0.22), 1.5)
				for q in rays:
					var off := absf(angle_difference(p.angle(), q[0])) * r
					var wide: float = 0.055 * maxf(0.0, 1.0 - r / q[1])
					if wide > 0.0:
						v = maxf(v, clampf(1.0 - off / wide, 0.0, 1.0) * (1.0 - r * 0.5))
				img.set_pixel(x, y, Color(1, 1, 1, clampf(v, 0.0, 1.0)))
		img.generate_mipmaps()
		_tex["blow"] = ImageTexture.create_from_image(img)
	return _tex["blow"]


static func billboard_mat(tex: Texture2D, additive: bool, col := Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = tex
	m.albedo_color = col
	m.disable_receive_shadows = true
	m.no_depth_test = false
	return m


static func ramp(cols: Array, offs: Array) -> GradientTexture1D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(offs)
	g.colors = PackedColorArray(cols)
	var t := GradientTexture1D.new()
	t.gradient = g
	return t


static func curve_tex(points: Array) -> CurveTexture:
	var c := Curve.new()
	for p in points:
		c.add_point(p)
	var t := CurveTexture.new()
	t.curve = c
	return t


static func particles(amount: int, life: float, quad: float, mat: Material, pm: ParticleProcessMaterial) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	var q := QuadMesh.new()
	q.size = Vector2(quad, quad)
	q.material = mat
	p.draw_pass_1 = q
	p.process_material = pm
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-6, -2, -6), Vector3(12, 14, 12))
	return p


## A campfire / burning-tree flame with smoke and sparks, plus its light.
static func fire(scale := 1.0, with_light := true) -> Node3D:
	var root := Node3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.25 * scale
	pm.direction = Vector3.UP
	pm.spread = 12.0
	pm.initial_velocity_min = 0.6 * scale
	pm.initial_velocity_max = 1.4 * scale
	pm.gravity = Vector3(0, 1.6 * scale, 0)
	pm.damping_min = 0.5
	pm.damping_max = 1.0
	pm.scale_min = 0.6
	pm.scale_max = 1.2
	pm.scale_curve = curve_tex([Vector2(0, 0.6), Vector2(0.3, 1.0), Vector2(1, 0.1)])
	pm.color_ramp = ramp([Color(1.0, 0.85, 0.45, 1), Color(1.0, 0.45, 0.08, 0.9), Color(0.6, 0.08, 0.02, 0.5), Color(0.1, 0.02, 0.0, 0)], [0.0, 0.3, 0.65, 1.0])
	# a great fire is many small tongues, not one white ball: they are laid over one another
	var big := maxf(scale - 1.0, 0.0)
	pm.initial_velocity_max *= 1.0 + big * 0.7
	pm.emission_sphere_radius *= 1.0 + big * 0.5
	var flame := particles(int(48 * scale) + 8, 0.9 + big * 0.25, 0.7 * scale / (1.0 + big * 0.75), billboard_mat(soft_dot(), true, Color(2.4, 1.6, 1.0) / (1.0 + big * 2.2)), pm)
	root.add_child(flame)
	var sm := ParticleProcessMaterial.new()
	sm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	sm.emission_sphere_radius = 0.3 * scale
	sm.direction = Vector3.UP
	sm.spread = 15.0
	sm.initial_velocity_min = 0.6
	sm.initial_velocity_max = 1.2
	sm.gravity = Vector3(0.25, 0.5, 0.1)
	sm.scale_min = 1.0
	sm.scale_max = 2.0
	sm.scale_curve = curve_tex([Vector2(0, 0.4), Vector2(1, 1.0)])
	sm.angle_min = -180
	sm.angle_max = 180
	sm.color_ramp = ramp([Color(0.05, 0.04, 0.035, 0), Color(0.05, 0.04, 0.035, 0.55), Color(0.03, 0.03, 0.03, 0)], [0.0, 0.2, 1.0])
	var smoke := particles(int(16 * scale) + 4, 4.0, 1.4 * scale, billboard_mat(smoke_tex(), false), sm)
	smoke.position.y = 0.8 * scale
	root.add_child(smoke)
	root.add_child(sparks(scale))
	if with_light:
		var l := FlickerLight.new()
		l.light_color = Color(1.0, 0.55, 0.22)
		l.base_energy = 2.6 * scale
		l.omni_range = 7.0 * sqrt(scale) + 2.0
		l.omni_attenuation = 1.4
		l.position.y = 0.9 * scale
		l.shadow_enabled = scale >= 1.0
		root.add_child(l)
	return root


static func sparks(scale := 1.0) -> GPUParticles3D:
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.3 * scale
	pm.direction = Vector3.UP
	pm.spread = 25.0
	pm.initial_velocity_min = 1.0
	pm.initial_velocity_max = 2.6
	pm.gravity = Vector3(0, 0.6, 0)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 1.5
	pm.turbulence_influence_min = 0.2
	pm.turbulence_influence_max = 0.5
	pm.scale_min = 0.5
	pm.scale_max = 1.0
	pm.color_ramp = ramp([Color(1, 0.8, 0.4, 1), Color(1, 0.3, 0.05, 1), Color(0.5, 0.05, 0, 0)], [0, 0.5, 1])
	var p := particles(int(14 * scale) + 4, 2.5, 0.06, billboard_mat(soft_dot("s", 0.3), true, Color(3, 2, 1)), pm)
	return p


## World-wide drifting embers and ash; parent it to the camera target.
static func ambient_embers() -> Node3D:
	var root := Node3D.new()
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(18, 4, 18)
	pm.direction = Vector3(0.3, 1, 0.1)
	pm.spread = 40
	pm.initial_velocity_min = 0.2
	pm.initial_velocity_max = 0.7
	pm.gravity = Vector3(0.15, 0.12, 0.05)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 2.0
	pm.turbulence_noise_scale = 3.0
	pm.color_ramp = ramp([Color(1, 0.5, 0.1, 0), Color(1, 0.45, 0.1, 1), Color(0.8, 0.15, 0.02, 0)], [0, 0.2, 1])
	var e := particles(140, 7.0, 0.05, billboard_mat(soft_dot("s", 0.3), true, Color(3, 1.8, 0.8)), pm)
	e.position.y = 2.0
	e.visibility_aabb = AABB(Vector3(-25, -6, -25), Vector3(50, 20, 50))
	root.add_child(e)
	var am := ParticleProcessMaterial.new()
	am.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	am.emission_box_extents = Vector3(18, 1, 18)
	am.direction = Vector3(0.2, -1, 0.1)
	am.spread = 20
	am.initial_velocity_min = 0.3
	am.initial_velocity_max = 0.6
	am.gravity = Vector3(0.1, -0.15, 0.05)
	am.turbulence_enabled = true
	am.turbulence_noise_strength = 1.0
	am.angle_min = -180
	am.angle_max = 180
	am.color_ramp = ramp([Color(0.3, 0.29, 0.28, 0), Color(0.35, 0.33, 0.31, 0.8), Color(0.3, 0.3, 0.3, 0)], [0, 0.2, 1])
	var a := particles(160, 9.0, 0.07, billboard_mat(soft_dot("a", 0.5), false), am)
	a.position.y = 8.0
	a.visibility_aabb = AABB(Vector3(-25, -12, -25), Vector3(50, 20, 50))
	root.add_child(a)
	return root


## One-shot burst, frees itself.
static func burst(parent: Node, pos: Vector3, kind: String, dir := Vector3.UP, power := 1.0) -> void:
	var pm := ParticleProcessMaterial.new()
	var amount := 24
	var life := 0.8
	var size := 0.18
	var mat: Material
	pm.direction = dir
	match kind:
		"ichor":
			pm.spread = 55.0
			pm.initial_velocity_min = 2.5 * power
			pm.initial_velocity_max = 6.0 * power
			pm.gravity = Vector3(0, -14, 0)
			pm.scale_min = 0.4
			pm.scale_max = 1.2
			pm.color_ramp = ramp([Color(0.22, 0.012, 0.01, 1), Color(0.1, 0.005, 0.005, 1), Color(0.05, 0, 0, 0)], [0, 0.6, 1])
			mat = billboard_mat(soft_dot("i", 0.6), false)
			amount = int(34 * power)
			size = 0.075
		"ash":
			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			pm.emission_sphere_radius = 0.6 * power
			pm.spread = 70.0
			pm.initial_velocity_min = 0.5
			pm.initial_velocity_max = 2.5 * power
			pm.gravity = Vector3(0, 1.2, 0)
			pm.damping_min = 1.0
			pm.damping_max = 2.0
			pm.angle_min = -180
			pm.angle_max = 180
			pm.scale_min = 0.6
			pm.scale_max = 1.6
			pm.color_ramp = ramp([Color(0.07, 0.06, 0.05, 0.9), Color(0.05, 0.05, 0.05, 0.6), Color(0.04, 0.04, 0.04, 0)], [0, 0.5, 1])
			mat = billboard_mat(smoke_tex(), false)
			amount = int(40 * power)
			life = 2.2
			size = 0.9 * power
		"sparks": # struck off by a blow: quick bright lines that fall
			pm.spread = 70.0
			pm.initial_velocity_min = 4.0 * power
			pm.initial_velocity_max = 11.0 * power
			pm.gravity = Vector3(0, -16, 0)
			pm.damping_min = 4.0
			pm.damping_max = 9.0
			pm.scale_min = 0.5
			pm.scale_max = 1.2
			pm.color_ramp = ramp([Color(1, 0.85, 0.5, 1), Color(1, 0.5, 0.12, 1), Color(0.6, 0.1, 0, 0)], [0, 0.5, 1])
			mat = billboard_mat(soft_dot("s", 0.3), true, Color(2.6, 1.8, 0.9))
			amount = int(16 * power)
			life = 0.38
			size = 0.045
		"embers":
			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			pm.emission_sphere_radius = 0.5 * power
			pm.spread = 80.0
			pm.initial_velocity_min = 1.0
			pm.initial_velocity_max = 4.0 * power
			pm.gravity = Vector3(0, 1.5, 0)
			pm.turbulence_enabled = true
			pm.turbulence_noise_strength = 2.0
			pm.color_ramp = ramp([Color(1, 0.7, 0.3, 1), Color(1, 0.25, 0.05, 1), Color(0.4, 0.02, 0, 0)], [0, 0.5, 1])
			mat = billboard_mat(soft_dot("s", 0.3), true, Color(3, 2, 1))
			amount = int(40 * power)
			life = 1.8
			size = 0.07
		"gold":
			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
			pm.emission_ring_axis = Vector3.UP
			pm.emission_ring_radius = 0.5
			pm.emission_ring_inner_radius = 0.3
			pm.emission_ring_height = 0.1
			pm.spread = 90.0
			pm.direction = Vector3.UP
			pm.initial_velocity_min = 1.0
			pm.initial_velocity_max = 3.5 * power
			pm.radial_velocity_min = 4.0 * power
			pm.radial_velocity_max = 8.0 * power
			pm.gravity = Vector3(0, 0.5, 0)
			pm.damping_min = 2
			pm.damping_max = 3
			pm.color_ramp = ramp([Color(1, 0.9, 0.6, 1), Color(1, 0.6, 0.15, 1), Color(0.6, 0.3, 0, 0)], [0, 0.4, 1])
			mat = billboard_mat(soft_dot("s", 0.3), true, Color(3, 2.2, 1.2))
			amount = int(90 * power)
			life = 1.4
			size = 0.1
		"dust":
			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
			pm.emission_ring_axis = Vector3.UP
			pm.emission_ring_radius = 0.6 * power
			pm.emission_ring_inner_radius = 0.2
			pm.emission_ring_height = 0.05
			pm.direction = Vector3.UP
			pm.spread = 80
			pm.initial_velocity_min = 0.5
			pm.initial_velocity_max = 1.5
			pm.radial_velocity_min = 2.0 * power
			pm.radial_velocity_max = 5.0 * power
			pm.damping_min = 3
			pm.damping_max = 5
			pm.angle_min = -180
			pm.angle_max = 180
			pm.gravity = Vector3(0, 0.2, 0)
			pm.color_ramp = ramp([Color(0.16, 0.13, 0.1, 0.7), Color(0.1, 0.09, 0.08, 0)], [0, 1])
			mat = billboard_mat(smoke_tex(), false)
			amount = int(30 * power)
			life = 1.4
			size = 1.2 * power
		"water":
			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
			pm.emission_ring_axis = Vector3.UP
			pm.emission_ring_radius = 0.5
			pm.emission_ring_inner_radius = 0.1
			pm.emission_ring_height = 0.1
			pm.spread = 35.0
			pm.initial_velocity_min = 2.0
			pm.initial_velocity_max = 6.0 * power
			pm.gravity = Vector3(0, -12, 0)
			pm.color_ramp = ramp([Color(0.85, 0.95, 1.0, 0.8), Color(0.7, 0.85, 0.9, 0)], [0, 1])
			mat = billboard_mat(soft_dot("s", 0.3), false)
			amount = int(50 * power)
			life = 0.9
			size = 0.22
		"leaves":
			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			pm.emission_sphere_radius = 0.9 * power
			pm.spread = 180
			pm.initial_velocity_min = 0.4
			pm.initial_velocity_max = 2.2 * power
			pm.gravity = Vector3(0, -2.2, 0)
			pm.damping_min = 0.6
			pm.damping_max = 1.4
			pm.angle_min = -180
			pm.angle_max = 180
			pm.angular_velocity_min = -160
			pm.angular_velocity_max = 160
			pm.turbulence_enabled = true
			pm.turbulence_noise_strength = 1.2
			pm.color_ramp = ramp([Color(0.32, 0.46, 0.12, 1), Color(0.2, 0.33, 0.07, 1), Color(0.2, 0.3, 0.05, 0)], [0, 0.8, 1])
			mat = billboard_mat(leaf_tex(), false)
			amount = int(26 * power)
			life = 2.0
			size = 0.17
		"chips": # struck off wood
			pm.spread = 50.0
			pm.initial_velocity_min = 1.5
			pm.initial_velocity_max = 4.5 * power
			pm.gravity = Vector3(0, -12, 0)
			pm.angle_min = -180
			pm.angle_max = 180
			pm.scale_min = 0.5
			pm.scale_max = 1.3
			pm.color_ramp = ramp([Color(0.75, 0.55, 0.32, 1), Color(0.5, 0.34, 0.18, 1), Color(0.4, 0.28, 0.15, 0)], [0, 0.8, 1])
			mat = billboard_mat(leaf_tex(), false)
			amount = int(18 * power)
			life = 0.7
			size = 0.13
		"shards": # of a clay pot
			pm.spread = 70.0
			pm.initial_velocity_min = 1.5
			pm.initial_velocity_max = 5.0 * power
			pm.gravity = Vector3(0, -14, 0)
			pm.angle_min = -180
			pm.angle_max = 180
			pm.scale_min = 0.5
			pm.scale_max = 1.4
			pm.color_ramp = ramp([Color(0.72, 0.34, 0.16, 1), Color(0.5, 0.22, 0.1, 1), Color(0.4, 0.18, 0.08, 0)], [0, 0.8, 1])
			mat = billboard_mat(leaf_tex(), false)
			amount = int(26 * power)
			life = 0.75
			size = 0.17
		"stones":
			pm.spread = 60.0
			pm.initial_velocity_min = 1.5
			pm.initial_velocity_max = 5.0 * power
			pm.gravity = Vector3(0, -14, 0)
			pm.scale_min = 0.4
			pm.scale_max = 1.3
			pm.color_ramp = ramp([Color(0.55, 0.54, 0.5, 1), Color(0.4, 0.39, 0.36, 1), Color(0.4, 0.39, 0.36, 0)], [0, 0.8, 1])
			mat = billboard_mat(soft_dot("st", 0.7), false)
			amount = int(20 * power)
			life = 0.7
			size = 0.09
		"blessing": # golden leaves drifting down on him
			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			pm.emission_sphere_radius = 1.4
			pm.spread = 40.0
			pm.initial_velocity_min = 0.3
			pm.initial_velocity_max = 1.0
			pm.gravity = Vector3(0, -1.3, 0)
			pm.angle_min = -180
			pm.angle_max = 180
			pm.angular_velocity_min = -140
			pm.angular_velocity_max = 140
			pm.color_ramp = ramp([Color(1, 0.85, 0.35, 0), Color(1, 0.8, 0.3, 1), Color(1, 0.6, 0.15, 0)], [0, 0.15, 1])
			mat = billboard_mat(leaf_tex(), false, Color(1.7, 1.4, 0.8))
			amount = int(14 * power)
			life = 2.0
			size = 0.17
		"violet":
			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			pm.emission_sphere_radius = 0.6
			pm.spread = 180
			pm.initial_velocity_min = 0.5
			pm.initial_velocity_max = 2.0
			pm.gravity = Vector3(0, 1.0, 0)
			pm.angle_min = -180
			pm.angle_max = 180
			pm.color_ramp = ramp([Color(0.6, 0.25, 0.9, 0.9), Color(0.25, 0.05, 0.4, 0.5), Color(0.05, 0, 0.1, 0)], [0, 0.5, 1])
			mat = billboard_mat(smoke_tex(), true, Color(1.5, 1.2, 2.0))
			amount = int(30 * power)
			life = 1.2
			size = 0.9
	var p := particles(max(amount, 4), life, size, mat, pm)
	if kind in ["sparks", "ichor"]: # drawn out along the way they fly
		(mat as BaseMaterial3D).billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
		(mat as BaseMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
		p.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY
		(p.draw_pass_1 as QuadMesh).size = Vector2(size, size * (5.0 if kind == "sparks" else 2.6))
	p.one_shot = true
	p.explosiveness = 0.95
	p.emitting = true
	parent.add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)


## Small stars that circle the head of somebody dazed.
static func daze(tall: float) -> Node3D:
	var root := Node3D.new()
	root.position.y = tall + 0.12
	for i in 4:
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2.ONE * 0.24
		m.mesh = q
		var mat := billboard_mat(star_tex(), true, Color(2.0, 1.5, 0.5))
		mat.vertex_color_use_as_albedo = false
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.position = Vector3(cos(i * TAU / 4), 0.04 * (i % 2), sin(i * TAU / 4)) * 0.36
		root.add_child(m)
	return root


## Dark blood / scorch decal on the ground.
## Ground that has split under a heavy blow. Heals after a while.
static func crack(parent: Node, pos: Vector3, size: float) -> void:
	if _crack == null:
		var im := Image.create(256, 256, false, Image.FORMAT_RGBA8)
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		for arm in 11:
			var a := TAU * arm / 11.0 + rng.randf_range(-0.2, 0.2)
			var p := Vector2(128, 128)
			var far := rng.randf_range(70, 122)
			for i in int(far):
				a += rng.randf_range(-0.14, 0.14)
				p += Vector2.from_angle(a)
				var wide := lerpf(3.6, 0.4, i / far)
				for x in range(-4, 5):
					for y in range(-4, 5):
						var k := clampf(wide - Vector2(x, y).length(), 0.0, 1.0)
						var q := Vector2i(p) + Vector2i(x, y)
						if k > 0.0 and q.x >= 0 and q.y >= 0 and q.x < 256 and q.y < 256:
							im.set_pixelv(q, Color(0.03, 0.022, 0.015, maxf(im.get_pixelv(q).a, k * 0.92)))
		im.generate_mipmaps()
		_crack = ImageTexture.create_from_image(im)
	var d := Decal.new()
	d.texture_albedo = _crack
	d.size = Vector3(size * 2.0, 1.6, size * 2.0)
	d.rotation.y = randf() * TAU
	parent.add_child(d)
	d.global_position = pos
	var tw := d.create_tween()
	tw.tween_interval(5.0)
	tw.tween_property(d, "modulate:a", 0.0, 3.0)
	tw.tween_callback(d.queue_free)


static var _crack: ImageTexture


static func stain(parent: Node, pos: Vector3, size: float, scorch := false) -> Decal:
	var d := Decal.new()
	d.size = Vector3(size, 1.5, size)
	d.texture_albedo = blood_tex(randi() % 6)
	if scorch:
		d.modulate = Color(0.12, 0.1, 0.09, 0.95)
	d.cull_mask = 1
	parent.add_child(d)
	d.global_position = pos
	d.rotation.y = randf() * TAU
	return d


## Flat ring that expands (Bhakti wave, slam telegraph).
static func ring_mat(col: Color, soft := 0.15) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 col : source_color;
uniform float fill = 0.0;
uniform float thick = 0.12;
uniform float alpha = 1.0;
void fragment() {
	float r = length(UV - vec2(0.5)) * 2.0;
	float edge = smoothstep(1.0, 1.0 - thick, r) * smoothstep(1.0 - thick * 2.5, 1.0 - thick, r);
	float inner = step(r, fill) * 0.35 * (1.0 - r * 0.3);
	float a = (edge + inner) * alpha;
	ALBEDO = col.rgb * a;
	ALPHA = a;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("col", col)
	return m
