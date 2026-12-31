extends Node3D
## A small made-up place to judge water, stone and buildings in seconds, without building a level.
##   godot --rendering-driver vulkan --fixed-fps 30 res://slice/tests/look_studio.tscn -- show=water [shots=play,low] [size=960x540]
## Saved as shots/studio/<show>_<shot>.jpg. A man-sized post stands in every picture.

const EYES := { # eye, target
	"water": {"play": [Vector3(-5, 9.5, 14.0), Vector3(0, 0.6, 5.5)], "fall": [Vector3(-3.5, 3.0, 11.0), Vector3(0, 4.0, 0)], "side": [Vector3(6.5, 3.0, 3.6), Vector3(0, 4.0, 0.5)], "brink": [Vector3(-4.5, 9.8, 6.5), Vector3(0, 7.4, -0.8)], "top": [Vector3(-3.2, 10.6, -7.5), Vector3(0.4, 7.7, -0.5)], "foot": [Vector3(-3.0, 2.6, 6.5), Vector3(0, 0.8, 0.8)], "low": [Vector3(-6, 2.0, 21.0), Vector3(2, 1.5, 4)], "bowls": [Vector3(-13, 6.5, 13.0), Vector3(-9, 0.5, 6.5)]},
	"skies": {"sun": [Vector3(0, 2, 0), Vector3(0, 0, 0)]},
	"hall": {"play": [Vector3(-9, 11, -13), Vector3(0, 2.5, 0)], "near": [Vector3(-3.5, 2.2, -9), Vector3(-1, 3.2, -4)], "wall": [Vector3(9.5, 3.4, -8.5), Vector3(12, 2.0, -2)], "side": [Vector3(0, 4.5, -21), Vector3(2, 3.6, 0)]},
	"tower": {"play": [Vector3(-4, 11, -30), Vector3(0, 12.5, 0)], "near": [Vector3(-6, 7.6, -7.5), Vector3(1, 8.6, 1)], "door": [Vector3(-5, 2.2, -9), Vector3(1, 3.2, 1)]},
	"well": {"play": [Vector3(0, 11, -32), Vector3(0, 10.5, 0)], "near": [Vector3(-3, 5.2, -9), Vector3(-7, 4.4, 3)], "low": [Vector3(4, 2.0, -9), Vector3(6, 4.5, 3)]},
	"town": {"play": [Vector3(-11, 5.5, -16), Vector3(-2, 3.4, 0)], "palace": [Vector3(40, 5, -26), Vector3(40, 6, 0)], "ghat": [Vector3(-26, 3.5, -16), Vector3(-24, -0.4, -2)]},
	"sun": {"play": [Vector3(-1, 5.0, -11), Vector3(0.5, 1.7, 0)], "hands": [Vector3(-7.0, 2.3, -4.2), Vector3(-5.4, 1.6, 0)], "mirror": [Vector3(-3.4, 2.4, -4.6), Vector3(-1.2, 1.7, 0)], "tree": [Vector3(3.2, 3.4, -7), Vector3(4.6, 3.0, 0)]},
	"three": {"play": [Vector3(-13, 14, -26), Vector3(0, 8.0, 0)]},
	"rock": {"play": [Vector3(-7, 6, -17), Vector3(0, 4.6, 0)], "things": [Vector3(14, 3.5, -10), Vector3(14, 1.3, -1)]},
	"signs": {"play": [Vector3(0, 7.0, -12.5), Vector3(0, 1.3, 0)], "near": [Vector3(-1.7, 2.6, -6.0), Vector3(-1.7, 2.0, 0)]},
	"pieces": {"play": [Vector3(0, 9, -13), Vector3(0, 0.8, 1)], "near": [Vector3(-6.5, 3.2, -8), Vector3(-4, 1.2, -1.5)], "right": [Vector3(5.0, 3.5, -9), Vector3(6, 1.3, 0)], "blocks": [Vector3(4, 6, 1), Vector3(-1, 1.5, 11)]},
}
var rock: ShaderMaterial
var noise := FastNoiseLite.new()


func _ready() -> void:
	RenderingServer.render_loop_enabled = false # needs --fixed-fps
	var show := "water"
	var shots := PackedStringArray()
	var size := Vector2i(960, 540)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("show="):
			show = a.substr(5)
		if a.begins_with("shots="):
			shots = a.substr(6).split(",")
		if a.begins_with("size="):
			size = Vector2i(int(a.substr(5).split("x")[0]), int(a.substr(5).split("x")[1]))
	get_window().size = size
	DirAccess.make_dir_recursive_absolute("res://shots/studio")
	_sky()
	rock = ShaderMaterial.new()
	rock.shader = load("res://slice/granite.gdshader")
	SliceBoulders.dress(rock)
	var t := NoiseTexture2D.new()
	t.noise = FastNoiseLite.new()
	t.noise.frequency = 0.02
	t.noise.fractal_octaves = 4
	t.seamless = true
	t.generate_mipmaps = true
	rock.set_shader_parameter("mask", t)
	await t.changed
	for i in 5:
		RenderingServer.global_shader_parameter_add("blight_%d" % i, RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(0, 0, 0, -9))
	RenderingServer.global_shader_parameter_add("weather", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(0, 0, 1, 0))
	RenderingServer.global_shader_parameter_add("hero_chest", RenderingServer.GLOBAL_VAR_TYPE_VEC3, Vector3(0, -1000, 0))
	RenderingServer.global_shader_parameter_set("weather", Vector4(1.0 if "rain" in OS.get_cmdline_user_args() else 0.0, 1.0 if "rain" in OS.get_cmdline_user_args() else 0.0, 1, 0))
	call("_" + show)
	var cam := Camera3D.new()
	cam.fov = 45
	add_child(cam)
	cam.make_current()
	var eyes: Dictionary = EYES.get(show, {})
	for a in OS.get_cmdline_user_args():
		if a.begins_with("eye="):
			var f := a.substr(4).split_floats(",")
			eyes = {"eye": [Vector3(f[0], f[1], f[2]), Vector3(f[3], f[4], f[5])]}
			shots = []
	if show == "skies":
		await _look_at_skies(cam)
		get_tree().quit()
		return
	for k in eyes:
		if not shots.is_empty() and not k in shots:
			continue
		cam.look_at_from_position(eyes[k][0], eyes[k][1])
		for i in 2:
			await get_tree().process_frame
		RenderingServer.render_loop_enabled = true
		for i in 3:
			await RenderingServer.frame_post_draw
		RenderingServer.render_loop_enabled = false
		get_viewport().get_texture().get_image().save_jpg("res://shots/studio/%s_%s.jpg" % [show, k], 0.92)
		print("shot ", k, " at ", Time.get_ticks_msec(), " ", " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	get_tree().quit()


func _sky() -> void:
	var env := Environment.new()
	env.sky = Sky.new()
	env.sky.sky_material = PanoramaSkyMaterial.new()
	env.sky.sky_material.panorama = load("res://slice/assets/env/sky/kloofendal_48d_partly_cloudy_puresky_2k.hdr")
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.95
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_hdr_threshold = 1.2
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 1.14
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.9, 0.76)
	sun.light_energy = 2.1
	sun.rotation_degrees = Vector3(-50, 35 if "show=water" in OS.get_cmdline_user_args() else 215, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)


## Land from a function of x and z.
func _land(high: Callable, half: float, m: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var n := int(half / 0.25)
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			st.add_vertex(Vector3(i * 0.25, high.call(i * 0.25, j * 0.25), j * 0.25))
	var w := 2 * n + 1
	for j in 2 * n:
		for i in 2 * n:
			var k := j * w + i
			for q in [k, k + 1, k + w, k + 1, k + w + 1, k + w]:
				st.add_index(q)
	st.generate_normals()
	SliceWater._show(self, st.commit(), m).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


func _man(at: Vector3) -> void:
	var c := CapsuleMesh.new()
	c.radius = 0.28
	c.height = 1.8
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.6, 0.12, 0.05)
	SliceWater._show(self, c, m, at + Vector3(0, 0.9, 0)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


func _height(x: float, z: float) -> float:
	var y := 9.0 * smoothstep(0.7, -0.5, z + 1.4 * noise.get_noise_2d(x * 9.0, 3.0) * smoothstep(1.5, 4.0, absf(x))) # the cliff
	y -= 0.9 * smoothstep(2.2, 1.3, absf(x)) * smoothstep(1.5, 0.0, z)
	y += 0.7 * noise.get_noise_2d(x * 14.0, z * 14.0) * smoothstep(0.0, 3.0, z + 4.0) + 1.2 * noise.get_noise_3d(x * 7.0, y * 12.0, z * 7.0)
	var bed := absf(x + 1.2 * sin(z * 0.35) - 0.4)
	y -= 0.9 * smoothstep(2.6, 0.9, bed) * smoothstep(0.5, 2.0, z)
	y -= 2.4 * smoothstep(9.0, 17.0, z + 1.5 * noise.get_noise_2d(x * 5.0, 9.0))
	return y


func _water() -> void:
	_land(_height, 24.0, rock)
	var river := PlaneMesh.new()
	river.size = Vector2(60, 60)
	SliceWater._show(self, river, SliceWater.mat("river.gdshader", "river"), Vector3(0, -0.95, 32))
	var f := SliceWater.fall(Vector3(0, 8.0, -0.3), Vector3(0, 0, 1), 7.6, 3.2, rock)
	add_child(f)
	var pts := PackedVector3Array()
	for i in 40:
		var z := 1.8 + i * 0.3
		var x := 0.4 - 1.2 * sin(z * 0.35)
		pts.append(Vector3(x, minf(_height(x, z) + 0.42, INF if i == 0 else pts[i - 1].y - 0.005), z))
	var m := SliceWater.mat("stream.gdshader", "spring")
	m.set_shader_parameter("long", SliceWater.length(pts))
	SliceWater._show(self, SliceWater.stream(pts, 3.4, 0.0, 12, _height), m)
	for q in [[Vector3(-7, 0, 5), 4.0, 1.0], [Vector3(-11.5, 0, 8), 3.2, 0.45]]:
		var b := SliceWater.bowl(q[1], rock, int(q[1] * 10))
		b.position = q[0] + Vector3(0, _height(q[0].x, q[0].z), 0)
		b.level = q[2]
		add_child(b)
	if not "clean" in OS.get_cmdline_user_args():
		_man(Vector3(3.5, _height(3.5, 6), 6))
		_man(Vector3(-9, _height(-9, 5), 5))


func _hall() -> void:
	_land(func(x: float, z: float) -> float: return 0.1 * noise.get_noise_2d(x * 9.0, z * 9.0), 24.0, rock)
	_ornate("pillared_hall", Vector3.ZERO, {"bays": [3, 2]})
	_ornate("carved_wall", Vector3(12, 0, -2), {"long": 8.0})
	_ornate("carved_wall", Vector3(12, 0, 6), {"stone": "lanka", "long": 8.0})
	_ornate("carved_wall", Vector3(20, 0, -2), {"stone": "red", "long": 6.0})
	_man(Vector3(-3.6, 0, -6))
	_man(Vector3(10, 0, -4.2))


func _tower() -> void:
	_land(func(_x: float, _z: float) -> float: return 0.0, 24.0, rock)
	_ornate("tower_front", Vector3.ZERO)
	_man(Vector3(-4.6, 0, -2.5))


func _well() -> void:
	_land(func(x: float, z: float) -> float: return 19.18 if absf(x) > 13.0 or z > 3.8 else -0.3, 20.0, rock)
	_ornate("stepwell", Vector3.ZERO)
	_man(Vector3(-8, 3.2, 0))


func _town() -> void:
	_ornate("town_house", Vector3(-9, 0, 0))
	_ornate("town_house", Vector3(0, 0, 0), {"seed": 2, "floors": 3})
	_ornate("town_house", Vector3(9.5, 0, 0), {"seed": 3, "wide": 10.0})
	_ornate("rail", Vector3(-2, 0, -7))
	_ornate("stair", Vector3(4, 0, -5))
	_ornate("palace_front", Vector3(40, 0, 0))
	_ornate("ghat", Vector3(-28, 0, 0))
	_ornate("ghat", Vector3(-20, 0, 0))
	_ornate("river_pavilion", Vector3(-22, 0, 2.4))
	var g := PlaneMesh.new()
	g.size = Vector2(110, 40)
	SliceWater._show(self, g, SliceOrnate.stone("granite"), Vector3(40, -0.01, 12))
	SliceWater._show(self, g, SliceWater.mat("river.gdshader", "river"), Vector3(-60, -2.1, -14))
	_man(Vector3(-4, 0, -5.5))


func _sun() -> void:
	_land(func(_x: float, _z: float) -> float: return -0.36, 20.0, rock)
	for i in 7:
		for j in 3:
			_ornate("floor_slab", Vector3(i * 2.02 - 6.0, 0, j * 2.02 - 3.0))
	_ornate("bronze_hands", Vector3(-5.4, 0, 0))
	var ball := SphereMesh.new()
	ball.radius = 0.11
	ball.height = 0.22
	var m := StandardMaterial3D.new()
	m.emission_enabled = true
	m.emission = Color(1.0, 0.7, 0.3)
	m.emission_energy_multiplier = 5.0
	var at: Vector3 = SliceOrnate.cut("bronze_hands").lamps[0] + Vector3(-5.4, 0, 0)
	SliceWater._show(self, ball, m, at)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.75, 0.4)
	l.light_energy = 1.5
	l.position = at + Vector3(0, 0.2, -0.2)
	add_child(l)
	_ornate("mirror_foot", Vector3(-1.2, 0, 0))
	_ornate("mirror_tall", Vector3(-1.2, 0, 0))
	SliceWater._show(self, SliceOrnateSun.mirror_face(SliceOrnate.KINDS.mirror_tall), SliceOrnateSun.glass(), Vector3(-1.2, 0, 0))
	_ornate("golden_tree", Vector3(4.6, 0, 0))
	_ornate("golden_tree", Vector3(9.0, 0, 3), {"seed": 2, "high": 6.0})


func _three() -> void:
	_land(func(_x: float, _z: float) -> float: return 0.0, 24.0, rock)
	_ornate("pillared_hall", Vector3.ZERO, {"bays": [4, 3], "floors": 3, "open": true})
	_man(Vector3(-3, 0.9, -5.6))


func _rock() -> void:
	_land(func(_x: float, z: float) -> float: return 0.0 if z < 0.4 else 11.0, 24.0, rock)
	_ornate("rock_front", Vector3.ZERO)
	for i in 6:
		_ornate("statue", Vector3(11 + i * 1.8, 0, -1), {"high": 3.2, "who": SliceOrnateFronts.FIGURES[i]})
	_ornate("lotus_open", Vector3(11, 0, -4))
	_ornate("lotus_bud", Vector3(14, 0, -4))


func _ornate(kind: String, at: Vector3, more := {}) -> void:
	var t0 := Time.get_ticks_msec()
	var c := SliceOrnate.cut(kind, more)
	var n := SliceWater._show(self, c.mesh(), SliceOrnate.stone(more.get("stone", SliceOrnate.KINDS[kind].stone)), at)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	SliceOrnate.figures(n, c, SliceOrnate.stone(more.get("stone", SliceOrnate.KINDS[kind].stone)))
	print("cut ", kind, " triangles ", c.pos.size() / 3, " in ", Time.get_ticks_msec() - t0, " ms")


func _pieces() -> void:
	_land(func(x: float, z: float) -> float: return 0.05 * noise.get_noise_2d(x * 9.0, z * 9.0), 24.0, rock)
	var n := func(x: float, z: float) -> Node3D:
		var q := Node3D.new()
		q.position = Vector3(x, 0, z)
		add_child(q)
		return q
	var P := SliceOrnatePieces
	var a: Node3D = n.call(-9, 0)
	P.put(a, "plate_rim", "sandstone", null)
	P.put(a, "plate", "bronze", null, Vector3(0, 0.12, 0))
	a = n.call(-6, 0)
	P.put(a, "lever_foot", "sandstone", null)
	P.put(a, "lever_arm", "bronze", null, Vector3(0, 0.45, 0)).rotation.x = -0.6
	a = n.call(-3.4, 0)
	P.put(a, "mirror_foot", "sandstone", null)
	P.put(a, "mirror_stem", "bronze", null)
	P.put(a, "mirror_frame", "bronze", null, Vector3(0, 1.75, 0)).rotation.y = PI + 0.4
	a = n.call(-0.6, 0)
	P.put(a, "sun_foot", "sandstone", null)
	P.put(a, "sun_claws", "bronze", null)
	a = n.call(1.8, 0)
	P.put(a, "bolt_foot", "sandstone", null)
	P.put(a, "bolt_pillar", "bronze", null)
	a = n.call(5.2, 0)
	P.put(a, "basin", "sandstone", null)
	var w := CylinderMesh.new()
	w.top_radius = 1.55
	w.bottom_radius = 1.55
	w.height = 0.01
	SliceWater._show(a, w, SliceWater.mat("pool.gdshader", "spring"), Vector3(0, 0.84, 0))
	for q in [[10.0, 0], [10.0, 6]]:
		a = n.call(q[0], q[1])
		for s in [-1.0, 1.0]:
			P.post(a, 2.8 if q[1] == 0 else 6.0, null, Vector3(s * 2.35, 0, 0))
		if q[1] == 0:
			P.leaf(a, 4.0, 2.8, null)
		else:
			P.great_stone(a, 4.0, 6.0, null)
	for q in [[-8, 10, 4.0, 4.0, 1.0, 0.0], [-2, 11, 5.0, 4.0, 3.2, 0.0], [4, 12, 3.0, 3.0, 0.4, 2.2], [-9, 17, 14.0, 2.0, 5.0, 0.0]]:
		P.block(n.call(q[0], q[1]), {"wide": q[2], "deep": q[3], "high": q[4], "up": q[5]}, q[5] - (0.6 if q[5] == 0.0 else 0.0), null)
	_man(Vector3(3.4, 0, -1.5))
	_man(Vector3(-5, 0, 9))


## The golden signs (devotion/golden_sign.gd) beside a man-sized post: lotus, flame, bell, conch.
## With the word "begin" early in their few seconds, else at their fullest; "dark" as at night.
func _signs() -> void:
	_land(func(x: float, z: float) -> float: return 0.05 * noise.get_noise_2d(x * 9.0, z * 9.0), 24.0, rock)
	var args := OS.get_cmdline_user_args()
	var whens := {"lotus": [1.5, 4.3], "flame": [0.7, 2.8], "bell": [0.75, 1.9], "conch": [1.0, 2.6]}
	var x := -5.1
	for k: String in whens:
		var g := SliceGoldenSign.new()
		g.kind = k
		g.dark = 1.0 if "dark" in args else 0.0
		g.position = Vector3(x, 2.3, 0)
		g.ground = Vector3(x, 0, 0)
		add_child(g)
		g._placed = true
		g.t = whens[k][0 if "begin" in args else 1]
		for a in args:
			if a.begins_with("when="):
				g.t = float(a.substr(5))
		_man(Vector3(x - 1.0, 0, 0.4))
		x += 3.4



func _skies() -> void:
	_land(func(x: float, z: float) -> float: return 0.6 * noise.get_noise_2d(x * 4.0, z * 4.0), 24.0, rock)


## Every hour in clear weather and a few in others, towards the sun (and away from it: `back`).
func _look_at_skies(cam: Camera3D) -> void:
	var dome := SliceDome.new()
	add_child(dome)
	dome._ridges = 1.0
	await (dome._mat.get_shader_parameter("noise") as NoiseTexture2D).changed
	for q in ["day/clear", "morning/clear", "evening/clear", "sunrise/clear", "first_light/clear", "dusk/clear", "night/clear", "morning/clouds", "day/monsoon"]:
		var s := SliceWeather.sky(q.get_slice("/", 0), q.get_slice("/", 1))
		dome.show_sky(s)
		var way := Vector3(sin(deg_to_rad(s.from)), 0, cos(deg_to_rad(s.from))) * (-1.0 if "back" in OS.get_cmdline_user_args() else 1.0)
		cam.look_at_from_position(Vector3(0, 3, 0), way.rotated(Vector3.UP, 0.35) * 10 + Vector3(0, 4.7, 0))
		RenderingServer.render_loop_enabled = true
		for i in 2:
			await RenderingServer.frame_post_draw
		RenderingServer.render_loop_enabled = false
		get_viewport().get_texture().get_image().save_jpg("res://shots/studio/sky_%s.jpg" % q.replace("/", "_"), 0.92)
