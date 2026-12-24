extends PolyStage
## Rama against a giant, at night: who=ravana (fire and purple) or who=kumbhakarna
## (red ground, blue smoke). The light tells who matters: warm on the giant's breast,
## a cold edge behind him, the glowing arrow on the other side.
##   godot --rendering-driver vulkan res://slice/poly/scenes/duel.tscn -- who=ravana out=/tmp/x.png

const LOOKS := {
	"ravana": {"high": Color(0.045, 0.03, 0.075), "smoke": Color(0.20, 0.09, 0.15), "gap": Color(0.50, 0.25, 0.15), "edge": Color(0.66, 0.20, 0.95), "ground": Color(0.62, 0.13, 0.05), "cloud": Color(0.16, 0.10, 0.15)},
	"kumbhakarna": {"high": Color(0.02, 0.02, 0.07), "smoke": Color(0.07, 0.05, 0.36), "gap": Color(0.55, 0.27, 0.14), "edge": Color(0.16, 0.10, 1.0), "ground": Color(0.75, 0.05, 0.03), "cloud": Color(0.10, 0.10, 0.24)}}


func _ready() -> void:
	rng.seed = 5
	var out := "/tmp/duel.png"
	var who := "ravana"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
		if a.begins_with("who="):
			who = a.substr(4)
	var l: Dictionary = LOOKS[who]
	light(Vector3(6, 9, -8), l.edge, 0.32, l.high, l.gap, 0.22, 0.0, l.smoke)
	_sky(l)
	lift_clouds(l)
	clouds(260, 150.0, l.cloud, Vector3(0, 0, -1), 900.0, 1.5)
	_land(l)
	if who == "ravana":
		_ravana(l)
	else:
		_kumbhakarna(l)
	_rama(Vector3(3.55, 0.42, 4.2) if who == "ravana" else Vector3(3.9, 0.35, 3.4), l)
	look(Vector3(0.3, 1.35, 13.5), Vector3(0.0, 3.25, 0.0), 37.0)
	shoot(out)


func lift_clouds(l: Dictionary) -> void: # a little light from the fires below, so that their planes can be read
	var up := DirectionalLight3D.new()
	up.light_color = l.gap
	up.light_energy = 0.55
	up.shadow_enabled = false
	add_child(up)
	up.look_at_from_position(Vector3(4, -6, -5), Vector3.ZERO)


func _sky(l: Dictionary) -> void:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = """shader_type sky;
uniform vec3 high : source_color; uniform vec3 smoke : source_color; uniform vec3 gap : source_color;
uniform sampler2D n : filter_linear_mipmap, repeat_enable;
void sky() {
	vec2 u = EYEDIR.xy / max(-EYEDIR.z, 0.25);
	float h = u.y + 0.06 * (texture(n, u * vec2(0.35, 0.9)).r - 0.5);
	float s = texture(n, u * 0.30 + 0.17).r * 0.65 + texture(n, u * 0.95).r * 0.35;
	vec3 c = mix(high, smoke, smoothstep(0.38, 0.78, s + 0.16 * smoothstep(0.3, -0.7, u.x)));
	c = mix(gap * mix(0.8, 1.15, s), c, smoothstep(-0.02, 0.17, h - 0.05 * u.x));
	COLOR = c;
}"""
	var t := NoiseTexture2D.new()
	t.width = 512
	t.height = 512
	t.seamless = true
	var f := FastNoiseLite.new()
	f.frequency = 0.008
	f.fractal_octaves = 5
	f.domain_warp_enabled = true
	t.noise = f
	m.set_shader_parameter("n", t)
	m.set_shader_parameter("high", l.high)
	m.set_shader_parameter("smoke", l.smoke)
	m.set_shader_parameter("gap", l.gap)
	env.sky.sky_material = m


func _land(l: Dictionary) -> void:
	var pts := PackedVector3Array()
	var tris := []
	for j in 41:
		for i in 61:
			var x := (i - 30) * 1.6 + rng.randf_range(-0.4, 0.4)
			var z := 12.0 - j * 1.6 + rng.randf_range(-0.4, 0.4)
			var y := sin(x * 0.33 + z * 0.21) * 0.16 + rng.randf_range(-0.05, 0.05)
			y += 0.42 * exp(-pow((x - 4.4) / 3.0, 2.0) - pow((z - 4.0) / 2.6, 2.0)) # the rise Rama stands on
			pts.append(Vector3(x, y, z))
			if i < 60 and j < 40:
				var a := j * 61 + i
				tris.append_array([a, a + 61, a + 1, a + 1, a + 61, a + 62])
	put(flat(pts, tris), mat(Color(0.46, 0.17, 0.10), 0.95), Vector3.ZERO)
	var dark := mat(l.cloud * 0.55, 1.0)
	for k in 9: # table mountains, only an outline against the glow
		var s := stone(k + 20, 1, 12, 0.10)
		put(s, dark, Vector3(-52 + k * 13.0 + rng.randf_range(-3, 3), 0.5, -62 + rng.randf_range(-6, 6)), Vector3(11, rng.randf_range(3.0, 7.0) * (0.45 if k in [4, 5, 6] else 1.2), 6))
	for k in 26:
		var s := rng.randf_range(0.15, 0.7)
		put(stone(k + 60, 1, 8, 0.08), mat(Color(0.20, 0.10, 0.10), 0.95), Vector3(rng.randf_range(-12, 12), 0.05, rng.randf_range(-9, 1.0)), Vector3(s * 1.3, s * 0.7, s), k)


func _spot(at: Vector3, to: Vector3, col: Color, power: float, wide: float, far := 22.0, shade := true) -> void:
	var s := SpotLight3D.new()
	add_child(s)
	s.look_at_from_position(at, to)
	s.light_color = col
	s.light_energy = power
	s.spot_angle = wide
	s.spot_angle_attenuation = 0.7
	s.spot_range = far
	s.spot_attenuation = 0.8
	s.shadow_enabled = shade
	s.shadow_blur = 0.8


func _rama(at: Vector3, l: Dictionary) -> void:
	# the bow arm at the giant, the other hand at the cheek
	var r := person("rama", at, -1.75, 1.12 if at.x < 3.7 else 0.92, {"DEF-spine.002": [-0.06, -0.55, 0.0], "DEF-spine.003": [-0.04, -0.35, 0.0], "DEF-head": [-0.18, 0.75, 0.0]},
		{"DEF-upper_arm.R": [-0.10, 0.30, 0.95], "DEF-forearm.R": [-0.02, 0.36, 0.93], "DEF-hand.R": [0.0, 0.34, 0.94],
		"DEF-upper_arm.L": [0.62, 0.22, -0.60], "DEF-forearm.L": [-0.62, 0.20, 0.72], "DEF-hand.L": [-0.4, 0.25, 0.85],
		"DEF-thigh.L": [0.16, -0.90, -0.40], "DEF-shin.L": [0.04, -0.94, -0.34], "DEF-foot.L": [0.5, -0.55, 0.7], "DEF-thigh.R": [-0.08, -0.88, 0.46], "DEF-shin.R": [-0.02, -0.99, -0.02], "DEF-foot.R": [-0.1, -0.5, 0.9]})
	var a := bone_at(r, "DEF-f_middle.01.L")
	var b := bone_at(r, "DEF-f_middle.01.R")
	var on := (b - a).normalized()
	var m := mat(Color(0.7, 0.9, 1.0))
	m.emission_enabled = true
	m.emission = Color(0.45, 0.75, 1.0)
	m.emission_energy_multiplier = 5.0
	var c := CylinderMesh.new()
	c.top_radius = 0.012
	c.bottom_radius = 0.016
	c.height = (b - a).length() + 0.5
	c.radial_segments = 5
	var n := put(c, m, a + on * c.height * 0.5)
	n.basis = Basis(Quaternion(Vector3.UP, on))
	var tip := CylinderMesh.new()
	tip.top_radius = 0.0
	tip.bottom_radius = 0.05
	tip.height = 0.16
	tip.radial_segments = 4
	put(tip, m, a + on * (c.height + 0.06)).basis = n.basis
	lamp(b + on * 0.35, Color(0.45, 0.75, 1.0), 0.9, 2.2)
	_spot(at + Vector3(-1.6, 2.2, 4.4), at + Vector3(0, 0.9, 0), l.ground.lerp(Color(1.0, 0.55, 0.30), 0.55) * 1.5, 4.5, 26.0, 9.0)


func _ravana(l: Dictionary) -> void:
	var g := person("ravana_empty", Vector3(-2.3, 0.0, 0.0), 0.32, 2.95, {"DEF-spine.002": [-0.05, 0.10, 0.0], "DEF-head": [0.10, 0.12, 0.0]},
		{"DEF-upper_arm.R": [-0.80, -0.55, 0.15], "DEF-forearm.R": [-0.80, 0.05, 0.60], "DEF-hand.R": [-0.85, 0.1, 0.5],
		"DEF-upper_arm.L": [0.78, -0.58, 0.18], "DEF-forearm.L": [0.42, -0.42, 0.80],
		"DEF-thigh.L": [0.36, -0.90, 0.16], "DEF-shin.L": [0.14, -0.98, -0.08], "DEF-thigh.R": [-0.36, -0.92, 0.05], "DEF-shin.R": [-0.16, -0.96, -0.16], "DEF-foot.R": [-0.6, -0.4, 0.7], "DEF-foot.L": [0.5, -0.4, 0.8]})
	blade(bone_at(g, "DEF-f_middle.01.R"), Vector3(-0.70, 0.68, 0.20), 2.9)
	_giant_light(g, l, 6.5)


func _kumbhakarna(l: Dictionary) -> void:
	# the club goes up over him; the other hand reaches for the archer
	var g := person("kumbhakarna_empty", Vector3(-2.5, -0.1, -0.4), 0.55, 3.0, {"DEF-spine.001": [0.10, 0, 0], "DEF-spine.002": [0.05, 0.30, 0.0], "DEF-head": [0.18, 0.10, 0.0]},
		{"DEF-upper_arm.R": [-0.82, 0.50, 0.05], "DEF-forearm.R": [-0.05, 0.97, 0.20], "DEF-hand.R": [0.1, 0.95, 0.2],
		"DEF-upper_arm.L": [0.62, -0.42, 0.66], "DEF-forearm.L": [0.10, -0.12, 0.98], "DEF-hand.L": [0.05, -0.1, 0.95],
		"DEF-thigh.L": [0.34, -0.84, 0.44], "DEF-shin.L": [0.10, -0.98, -0.14], "DEF-thigh.R": [-0.36, -0.92, -0.18], "DEF-shin.R": [-0.14, -0.93, -0.34], "DEF-foot.R": [-0.5, -0.4, 0.8]})
	club(bone_at(g, "DEF-f_middle.01.R"), Vector3(0.86, 0.36, -0.30), 0.95)
	_giant_light(g, l, 7.5)


## A broad curved sword: the grip at `at`, the point along `along`.
func blade(at: Vector3, along: Vector3, size: float) -> void:
	var back := [[0.0, 0.03], [0.18, 0.05], [0.42, 0.06], [0.66, 0.13], [0.88, 0.27], [1.05, 0.42]]
	var edge := [[0.0, -0.05], [0.18, -0.08], [0.42, -0.14], [0.66, -0.15], [0.88, -0.02], [1.05, 0.42]]
	var pts := PackedVector3Array()
	var tris := []
	for k in back.size():
		var mid := Vector2(lerpf(back[k][1], edge[k][1], 0.35), 0.026 if k < 5 else 0.0)
		pts.append(Vector3(back[k][1], back[k][0], 0))
		pts.append(Vector3(mid.x, back[k][0], mid.y))
		pts.append(Vector3(edge[k][1], edge[k][0], 0))
		pts.append(Vector3(mid.x, back[k][0], -mid.y))
	for k in back.size() - 1:
		for i in 4:
			var a := k * 4 + i
			var b := k * 4 + (i + 1) % 4
			tris.append_array([a, a + 4, b, b, a + 4, b + 4])
	var y := along.normalized()
	var z := (Vector3(0, 0, 1) - y * y.z).normalized()
	var steel := mat(Color(0.72, 0.70, 0.74), 0.35, 0.35)
	steel.cull_mode = BaseMaterial3D.CULL_DISABLED
	var n := put(flat(pts, tris), steel, at + y * 0.10 * size)
	n.basis = Basis(y.cross(z), y, z).scaled(Vector3.ONE * size)
	var gold := mat(Color(0.95, 0.58, 0.12), 0.35, 0.5)
	_rod(at - y * 0.14 * size, at + y * 0.08 * size, [0.022, 0.020, 0.022], size, mat(Color(0.35, 0.10, 0.06)))
	_rod(at + y * 0.075 * size, at + y * 0.115 * size, [0.03, 0.085, 0.05], size, gold)
	_rod(at - y * 0.21 * size, at - y * 0.13 * size, [0.0, 0.05, 0.02], size, gold)


func _rod(a: Vector3, b: Vector3, wide: Array, size: float, m: Material, sides := 7) -> void:
	var pts := PackedVector3Array()
	var tris := []
	var len := (b - a).length()
	for k in wide.size():
		for i in sides:
			pts.append(Vector3(cos(TAU * i / sides) * wide[k] * size, len * k / (wide.size() - 1.0), sin(TAU * i / sides) * wide[k] * size))
	for k in wide.size() - 1:
		for i in sides:
			var p := k * sides + i
			var q := k * sides + (i + 1) % sides
			tris.append_array([p, p + sides, q, q, p + sides, q + sides])
	put(flat(pts, tris), m, a).basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))


## A tree of a club, bound with gold and set with spikes.
func club(at: Vector3, along: Vector3, size: float) -> void:
	var y := along.normalized()
	_rod(at - y * 0.55 * size, at + y * 3.6 * size, [0.10, 0.10, 0.12, 0.26, 0.40, 0.46, 0.36], size, mat(Color(0.34, 0.17, 0.11)), 8)
	_rod(at + y * 3.58 * size, at + y * 3.75 * size, [0.36, 0.0], size, mat(Color(0.34, 0.17, 0.11)), 8)
	var gold := mat(Color(0.95, 0.58, 0.12), 0.35, 0.5)
	_rod(at + y * 1.55 * size, at + y * 1.72 * size, [0.24, 0.30, 0.27], size, gold, 8)
	_rod(at - y * 0.72 * size, at - y * 0.50 * size, [0.0, 0.17, 0.10], size, gold)
	var side := y.cross(Vector3(0, 0, 1)).normalized()
	var other := y.cross(side)
	for k in 4:
		for i in 6:
			var a := TAU * (i + 0.5 * (k % 2)) / 6.0
			var d := side * cos(a) + other * sin(a)
			var r: float = [0.28, 0.36, 0.42, 0.42][k] * size
			_rod(at + y * (1.95 + k * 0.45) * size + d * r * 0.9, at + y * (1.95 + k * 0.45) * size + d * (r + 0.20 * size), [0.07, 0.0], size, gold, 4)


func _giant_light(g: Node3D, l: Dictionary, power: float) -> void:
	var c := bone_at(g, "DEF-spine.003")
	_spot(c + Vector3(3.4, 1.6, 5.2), c + Vector3(0, 0.5, 0), Color(1.0, 0.76, 0.48), power, 38.0) # fire on his breast, falling off to the legs
	_spot(c + Vector3(-5.0, 1.0, -3.5), c, l.edge, 7.0, 40.0) # the cold edge
	_spot(c + Vector3(5.0, -0.5, -4.0), c, l.edge.lerp(Color(1, 0.3, 0.2), 0.3), 5.0, 40.0)
	_spot(Vector3(1.5, 6.0, 8.0), Vector3(0.5, 0, 2.5), l.ground, 2.6, 42.0, 22.0, false)
