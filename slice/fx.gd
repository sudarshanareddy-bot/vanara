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


## The shine round a flame: bright at the heart and gone long before the edge, so no disc is seen.
static func halo() -> Texture2D:
	if not _tex.has("halo"):
		var t: GradientTexture2D = soft_dot("halo_").duplicate()
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.12, 0.25, 0.4, 0.6, 0.8, 1.0])
		g.colors = PackedColorArray([1.0, 0.62, 0.34, 0.15, 0.045, 0.01, 0.0].map(func(a): return Color(1, 1, 1, a)))
		t.gradient = g
		t.width = 128
		t.height = 128
		_tex["halo"] = t
	return _tex.halo


## Four tongues of flame side by side: broad below, torn and pointed above, each its own way.
static func flame_tex() -> Texture2D:
	if not _tex.has("flame"):
		const W := 64
		const H := 96
		var img := Image.create(W * 4, H, false, Image.FORMAT_RGBA8)
		var n := FastNoiseLite.new()
		n.frequency = 0.045
		n.fractal_octaves = 3
		for f in 4:
			n.seed = 5 + f * 31
			for y in H:
				var up := 1.0 - (y + 0.5) / H
				var lean := (sin(up * 3.4 + f * 1.7) * 0.30 + sin(up * 7.0 + f * 2.9) * 0.10) * up
				var wide := 0.62 * pow(sin(PI * pow(clampf(up * 0.94 + 0.05, 0.0, 1.0), 0.55)), 0.85) * (1.0 - up * 0.35)
				for x in W:
					var u := (x + 0.5) / W * 2.0 - 1.0 - lean
					var bite := n.get_noise_2d(x, y * 0.6) * (0.25 + 0.75 * up)
					var k := 1.0 - absf(u) / maxf(wide, 0.01) + bite * 0.9
					var rim := minf(1.0 - absf((x + 0.5) / W * 2.0 - 1.0), minf(up, 1.0 - up) * 2.0) * 8.0
					var a := smoothstep(0.0, 0.30, k) * clampf(rim, 0.0, 1.0)
					var heart := 0.55 + 0.45 * smoothstep(0.2, 0.85, k)
					img.set_pixel(f * W + x, y, Color(heart, heart, heart, a))
		img.generate_mipmaps()
		_tex["flame"] = ImageTexture.create_from_image(img)
	return _tex["flame"]


## A burnt flake: small, uneven, with corners. Never a ball.
static func flake_tex() -> Texture2D:
	if not _tex.has("flake"):
		var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		var shape := PackedVector2Array([Vector2(15, 1), Vector2(20, 11), Vector2(17, 17), Vector2(21, 25), Vector2(13, 31), Vector2(12, 20), Vector2(9, 13)])
		for y in 32:
			for x in 32:
				img.set_pixel(x, y, Color(1, 1, 1, 1.0 if Geometry2D.is_point_in_polygon(Vector2(x, y), shape) else 0.0))
		img.generate_mipmaps()
		_tex["flake"] = ImageTexture.create_from_image(img)
	return _tex["flake"]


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


## A flame that somebody carries or wears: it stays on him, upright, and leaves
## no tongues hanging in the air behind him.
static func carried_fire(on: Node3D, at: Vector3, scale := 0.5, with_light := false) -> Node3D:
	var f := fire(scale, with_light)
	for p in f.get_children():
		if p is GPUParticles3D:
			p.local_coords = true
	f.top_level = true
	on.add_child(f)
	var keep := RemoteTransform3D.new()
	keep.update_rotation = false
	keep.update_scale = false
	keep.position = at
	on.add_child(keep)
	keep.remote_path = keep.get_path_to(f)
	return f


static var _tongues := {}

## What every flame is painted with: as wood burns, or in the tint of a sorcerer.
static func tongues(tint := Color(1.55, 0.50, 0.07)) -> ShaderMaterial:
	if not _tongues.has(tint):
		var m := ShaderMaterial.new()
		m.shader = preload("res://slice/tongue.gdshader")
		m.set_shader_parameter("noise", SliceArena._smoke())
		m.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
		_tongues[tint] = m
	return _tongues[tint]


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
	var skin := tongues()
	var flame := particles(int(18 * scale) + 8, 0.75 + big * 0.25, 0.8 * scale / (1.0 + big * 0.6), skin, pm)
	(flame.draw_pass_1 as QuadMesh).size *= Vector2(0.9, 1.5)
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
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -200.0
	pm.angular_velocity_max = 200.0
	pm.color_ramp = ramp([Color(1, 0.8, 0.4, 1), Color(1, 0.3, 0.05, 1), Color(0.5, 0.05, 0, 0)], [0, 0.5, 1])
	var p := particles(int(14 * scale) + 4, 2.5, 0.055, billboard_mat(flake_tex(), true, Color(1.8, 1.15, 0.7)), pm)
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
	var e := particles(140, 7.0, 0.065, billboard_mat(flake_tex(), true, Color(3, 1.8, 0.8)), pm)
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -120.0
	pm.angular_velocity_max = 120.0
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


## What flies when something happens: small solid pieces (slice/bits.gd).
static func burst(parent: Node, pos: Vector3, kind: String, dir := Vector3.UP, power := 1.0) -> void:
	if not parent.is_inside_tree():
		return
	var b := SliceBits.of(parent)
	var low := ground_under(parent, pos)
	var many := sqrt(clampf(power, 0.2, 4.0))
	match kind:
		"ichor":
			b.throw("drop", int(16 * power), pos, {"dir": dir, "spread": 50.0, "speed": [2.5 * power, 7.0 * power], "fall": 15.0, "drag": 0.8, "life": [0.45, 0.9], "size": [0.05, 0.11],
				"long": 0.8, "floor": low, "colours": [Color(0.34, 0.02, 0.02), Color(0.22, 0.01, 0.015), Color(0.45, 0.05, 0.03)]})
			if _level(parent): # the way the blow went, for a blink
				var s := SliceFlow.new()
				var side := dir.cross(Vector3.UP).normalized() if absf(dir.normalized().y) < 0.95 else Vector3.RIGHT
				for i in 5:
					var way := PackedVector3Array()
					var off := side * randf_range(-0.55, 0.55) + Vector3(0, randf_range(-0.35, 0.45), 0)
					for j in 7:
						var u := j / 6.0
						way.append((dir.normalized() + off) * u * randf_range(0.95, 1.0) * (0.6 + 0.6 * many) - Vector3(0, 0.35 * u * u, 0))
					s.line(way, 0.055, 0.1 * i)
				s.lay(_level(parent), pos, Color(0.62, 0.035, 0.02), 0.24, {"tail": 0.7, "dark": 0.35, "heart": 0.12, "much": 0.95})
		"ash":
			# burnt flakes that climb with the heat, like paper from a fire: never lumps
			b.throw("leaf", int(34 * power), pos, {"spread": 80.0, "speed": [0.5, 2.2 * many], "round": 0.5 * power, "high": 0.7 * power, "fall": -1.1, "drag": 1.7, "life": [0.9, 2.1], "size": [0.05, 0.12], "spin": 1.6,
				"colours": [Color(0.1, 0.09, 0.09), Color(0.2, 0.17, 0.15), Color(0.32, 0.27, 0.23), Color(0.55, 0.2, 0.06)]})
			b.throw("glow", int(12 * power), pos, {"spread": 80.0, "speed": [1.0, 4.0 * power], "round": 0.3 * power, "high": 0.6 * power, "fall": -1.5, "drag": 1.8, "life": [0.5, 1.4], "size": [0.03, 0.06],
				"colours": [Color(1.8, 0.5, 0.06), Color(1.4, 0.25, 0.03)]})
			b.throw("puff", int(7 * many), pos, {"spread": 60.0, "speed": [0.4, 1.4], "round": 0.4 * many, "high": 0.5 * many, "fall": -0.8, "drag": 1.8, "life": [0.6, 1.2], "size": [0.18, 0.4] , "spin": 0.3, "colours": [Color(0.22, 0.19, 0.18), Color(0.32, 0.28, 0.26)], "thick": 0.55})
		"smoke":
			# a column that hides a man for a moment and then tears apart: many small wisps
			b.throw("puff", int(64 * many), pos, {"spread": 28.0, "speed": [0.8, 3.4 * many], "round": 0.4 * many, "high": 1.0 * many, "out": [0.2, 1.3 * many], "ring": 0.2, "fall": -0.9, "drag": 2.2, "life": [0.4, 1.3], "size": [0.1, 0.27], "long": 2.1, "spin": 0.3,
				"colours": [Color(0.4, 0.34, 0.29), Color(0.3, 0.255, 0.22), Color(0.5, 0.43, 0.37), Color(0.21, 0.18, 0.16)]})
			b.throw("leaf", int(14 * power), pos, {"spread": 80.0, "speed": [0.6, 2.6 * many], "round": 0.6 * many, "high": 0.9 * many, "fall": -1.0, "drag": 1.6, "life": [0.7, 1.7], "size": [0.05, 0.11], "spin": 1.6,
				"colours": [Color(0.1, 0.09, 0.09), Color(0.55, 0.2, 0.06)]})
		"sparks":
			b.throw("glow", int(12 * power), pos, {"dir": dir, "spread": 75.0, "speed": [4.0 * power, 12.0 * power], "fall": 16.0, "drag": 3.0, "life": [0.16, 0.42], "size": [0.03, 0.06], "long": 1.2, "floor": low,
				"colours": [Color(3.0, 2.1, 0.9), Color(2.6, 1.2, 0.3)]})
		"embers":
			b.throw("glow", int(20 * power), pos, {"spread": 80.0, "speed": [1.0, 4.0 * power], "round": 0.5 * power, "fall": -1.5, "drag": 1.4, "life": [0.6, 1.5], "size": [0.032, 0.065],
				"colours": [Color(2.0, 0.65, 0.08), Color(1.6, 0.32, 0.04)]})
		"gold":
			b.throw("glow", int(34 * power), pos, {"spread": 60.0, "speed": [1.0, 3.5 * power], "out": [2.5 * power, 6.0 * power], "ring": 0.35, "fall": 1.0, "drag": 2.4, "life": [0.5, 1.2], "size": [0.045, 0.095], "long": 0.7,
				"colours": [Color(1.9, 1.05, 0.26), Color(1.5, 0.66, 0.12)]})
		"dust":
			var earth := earth_at(parent, pos)
			b.throw("puff", int(20 * many), pos, {"spread": 60.0, "speed": [0.4, 1.4 * many], "out": [1.6 * power, 4.6 * power], "ring": 0.3 * power, "fall": -0.35, "drag": 3.6, "life": [0.35, 0.95], "size": [0.1 * many, 0.3 * many], "spin": 0.4,
				"colours": SliceTread.dust(earth)})
			b.throw("shard", int(7 * power), pos, {"spread": 45.0, "speed": [2.0, 5.0 * many], "out": [0.6, 2.6 * power], "fall": 15.0, "drag": 0.5, "life": [0.5, 1.0], "size": [0.04, 0.12 * many], "spin": 2.5, "floor": low,
				"colours": [earth[0].darkened(0.3), earth[1].darkened(0.45)]})
		"water":
			splash(parent, pos, power)
		"leaves":
			b.throw("leaf", int(16 * power), pos, {"spread": 180.0, "speed": [0.4, 2.4 * power], "round": 0.7 * power, "high": 0.5 * power, "fall": 2.0, "drag": 1.8, "life": [1.0, 2.2], "size": [0.18, 0.34], "spin": 0.9, "floor": low,
				"colours": [Color(0.30, 0.47, 0.12), Color(0.2, 0.36, 0.08), Color(0.46, 0.52, 0.16)]})
		"chips":
			b.throw("puff", int(6 * many), pos, {"spread": 80.0, "speed": [0.5, 1.8], "round": 0.2, "fall": -0.2, "drag": 2.6, "life": [0.35, 0.8], "size": [0.16, 0.36], "colours": [Color(0.34, 0.27, 0.19), Color(0.27, 0.20, 0.13)], "thick": 0.6})
			b.throw("shard", int(14 * power), pos, {"dir": dir, "spread": 50.0, "speed": [1.5, 5.0 * power], "fall": 13.0, "drag": 0.6, "life": [0.5, 1.0], "size": [0.09, 0.24], "spin": 3.0, "floor": low,
				"colours": [Color(0.75, 0.55, 0.32), Color(0.55, 0.37, 0.2)]})
		"shards":
			b.throw("puff", int(6 * many), pos, {"spread": 80.0, "speed": [0.5, 1.8], "round": 0.2, "fall": -0.2, "drag": 2.6, "life": [0.35, 0.8], "size": [0.16, 0.36], "colours": [Color(0.38, 0.24, 0.17), Color(0.30, 0.18, 0.12)], "thick": 0.6})
			b.throw("shard", int(20 * power), pos, {"dir": dir, "spread": 70.0, "speed": [1.5, 5.5 * power], "fall": 14.0, "drag": 0.5, "life": [0.7, 1.3], "size": [0.11, 0.30], "spin": 2.5, "floor": low,
				"colours": [Color(0.72, 0.34, 0.16), Color(0.52, 0.22, 0.1)]})
		"stones":
			b.throw("puff", int(6 * many), pos, {"spread": 80.0, "speed": [0.5, 1.8], "round": 0.2, "fall": -0.2, "drag": 2.6, "life": [0.35, 0.8], "size": [0.16, 0.36], "colours": [Color(0.33, 0.31, 0.29), Color(0.25, 0.24, 0.22)], "thick": 0.6})
			b.throw("shard", int(10 * power), pos, {"dir": dir, "spread": 60.0, "speed": [1.5, 5.5 * many], "fall": 15.0, "drag": 0.5, "life": [0.5, 0.95], "size": [0.10, 0.24 * many], "spin": 2.0, "floor": low,
				"colours": [Color(0.56, 0.54, 0.5), Color(0.4, 0.38, 0.35)]})
		"blessing": # golden leaves drifting down on him
			b.throw("leaf", int(14 * power), pos, {"spread": 40.0, "speed": [0.3, 1.0], "round": 1.3, "high": 1.0, "fall": 0.8, "drag": 1.2, "life": [1.3, 2.4], "size": [0.12, 0.2], "spin": 0.6, "floor": low,
				"colours": [Color(1.0, 0.8, 0.28), Color(1.0, 0.65, 0.15)]})
			b.throw("glow", int(8 * power), pos, {"spread": 40.0, "speed": [0.3, 1.0], "round": 1.2, "high": 1.2, "fall": 0.3, "drag": 1.0, "life": [0.9, 1.8], "size": [0.03, 0.06], "colours": [Color(2.6, 1.9, 0.7)]})
		"violet":
			b.throw("puff", int(9 * power), pos, {"spread": 180.0, "speed": [0.6, 2.2], "round": 0.35, "high": 0.5, "fall": -0.8, "drag": 2.0, "life": [0.5, 1.0], "size": [0.2, 0.5], "spin": 0.4,
				"colours": [Color(0.42, 0.17, 0.62), Color(0.26, 0.08, 0.42)]})
			b.throw("glow", int(12 * power), pos, {"spread": 180.0, "speed": [1.0, 4.0], "fall": -0.5, "drag": 2.4, "life": [0.4, 0.9], "size": [0.03, 0.07], "colours": [Color(1.6, 0.6, 2.6)]})


## Drops thrown up in a crown, foam, and a ring that runs out over the water.
static func splash(parent: Node, pos: Vector3, power := 1.0) -> void:
	if power >= 0.9 and _level(parent): # a body falls in, a wave strikes: a crown of water
		return SliceWonder.splash(_level(parent), pos, clampf(sqrt(power) * 0.85, 0.7, 2.2))
	var b := SliceBits.of(parent)
	var many := sqrt(clampf(power, 0.1, 4.0))
	var white := [Color(0.86, 0.95, 0.97), Color(0.62, 0.84, 0.9), Color(0.75, 0.9, 0.95)]
	b.throw("drop", int(22 * power) + 3, pos, {"spread": 22.0, "speed": [2.0 * many, 5.0 * many], "out": [0.7 * many, 2.4 * many], "ring": 0.18 * many, "fall": 13.0, "drag": 0.3, "life": [0.35, 0.8], "size": [0.05, 0.12 * many], "long": 0.7,
		"floor": pos.y - 0.05, "colours": white})
	if power > 0.45:
		b.throw("puff", int(6 * power), pos, {"spread": 40.0, "speed": [0.5, 1.6 * many], "out": [0.5, 1.8 * many], "fall": 4.0, "drag": 2.0, "life": [0.25, 0.5], "size": [0.12 * many, 0.3 * many], "colours": white})
	b.ripple(pos + Vector3(0, 0.01, 0), 1.1 * many + 0.3, 0.8)


## The height of the ground there, for things that fall.
static func ground_under(parent: Node, pos: Vector3) -> float:
	var lv := _level(parent)
	return lv.world.floor_at(pos + Vector3(0, 0.4, 0), 0.0, false).y + 0.03 if lv and lv.world else pos.y - 1.0


static func _level(n: Node) -> SliceLevel:
	while n and not n is SliceLevel:
		n = n.get_parent()
	return n


## The colours of the earth thrown up at a place.
static func earth_at(parent: Node, pos: Vector3) -> Array:
	var lv := _level(parent)
	return SliceTread.EARTH[SliceTread.ground(lv, pos)] if lv and lv.world else SliceTread.EARTH.trail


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
		# splinters of ground with sharp corners, open towards the middle, some of them forked
		var lines := []
		for arm in 9:
			var a := TAU * arm / 9.0 + rng.randf_range(-0.22, 0.22)
			var p := Vector2(128, 128) + Vector2.from_angle(a) * rng.randf_range(6, 26)
			var far := rng.randf_range(0.55, 1.0)
			for i in 6:
				var q := p + Vector2.from_angle(a + rng.randf_range(-0.55, 0.55)) * rng.randf_range(10, 21) * far
				lines.append([p, q, lerpf(2.5, 0.5, i / 6.0), lerpf(2.5, 0.5, (i + 1) / 6.0)])
				if i in [1, 3] and rng.randf() < 0.7:
					var r := q + Vector2.from_angle(a + (0.9 if rng.randf() < 0.5 else -0.9)) * rng.randf_range(12, 26) * far
					lines.append([q, r, 1.3, 0.3])
				p = q
		for l in lines:
			var steps := int(l[0].distance_to(l[1]) * 1.5)
			for i in steps + 1:
				var p: Vector2 = l[0].lerp(l[1], float(i) / steps)
				var wide: float = lerpf(l[2], l[3], float(i) / steps)
				for x in range(-3, 4):
					for y in range(-3, 4):
						var k := clampf(wide - Vector2(x, y).length() + 0.4, 0.0, 1.0)
						var q := Vector2i(p) + Vector2i(x, y)
						if k > 0.0 and q.x >= 0 and q.y >= 0 and q.x < 256 and q.y < 256:
							im.set_pixelv(q, Color(0.05, 0.038, 0.028, maxf(im.get_pixelv(q).a, k * 0.85)))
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


static var _ring: Shader


## Flat ring that expands (Bhakti wave, slam telegraph).
static func ring_mat(col: Color, soft := 0.15) -> ShaderMaterial:
	var sh: Shader = _ring if _ring else Shader.new()
	_ring = sh
	if sh.code == "":
		sh.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 col : source_color;
uniform float fill = 0.0;
uniform float thick = 0.12;
uniform float alpha = 1.0;
void fragment() {
	vec2 p = UV - vec2(0.5);
	float w = atan(p.y, p.x);
	// drawn by hand: its line swells, thins out and is broken here and there
	float hand = sin(w * 3.0 + 0.7) * 0.5 + sin(w * 7.0 - 1.3) * 0.3 + sin(w * 17.0 + 2.1) * 0.2;
	float r = length(p) * 2.0 * (1.0 + 0.018 * hand);
	float t = thick * (0.42 + 0.26 * hand);
	float d = abs(r - (1.0 - thick * 1.2));
	float line = smoothstep(t, t * 0.35, d) * smoothstep(-0.95, -0.55, hand);
	float rim = smoothstep(t * 1.7, t * 0.9, d);
	float inner = step(r, fill) * 0.35 * (1.0 - r * 0.3);
	ALBEDO = mix(col.rgb * 0.28, col.rgb, clamp(line + inner, 0.0, 1.0));
	ALPHA = clamp(line * 0.9 + rim * 0.3 + inner, 0.0, 0.92) * alpha;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("col", col)
	return m
