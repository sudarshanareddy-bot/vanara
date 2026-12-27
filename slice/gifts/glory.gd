class_name SliceGlory
extends RefCounted
## What the gods' powers look like since they were made new (powers.gd): the
## small sun and its beam, the fireball and how it bursts, lightning that
## flickers and runs over water, a sheet of ice, the wave that the tide sends.
## Shapes that were good already are still in shapes.gd (SliceGodFx).

static var _shaders := {}
static var _meshes := {}

const LIGHT := "shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;\nuniform vec4 col : source_color = vec4(1.0);\nuniform float k = 1.0;\nuniform sampler2D noise : repeat_enable, filter_linear_mipmap;\n"

## A small sun: a white-hot heart, a boiling rim, and long rays that turn slowly.
const SUN := """
varying float seed;
void vertex() {
	seed = MODEL_MATRIX[3].x * 0.7;
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float boil = texture(noise, vec2(a / 6.28318 * 2.0 + TIME * 0.03, r * 0.8 - TIME * 0.22)).r;
	float boil2 = texture(noise, vec2(a / 6.28318 * 3.0 - TIME * 0.05, r * 0.5 - TIME * 0.35 + 0.4)).r;
	float ball = smoothstep(0.215, 0.185, r + (boil - 0.5) * 0.03);
	float corona = pow(max(0.0, 1.0 - max(r - 0.17, 0.0) / (0.20 + 0.36 * boil * boil2 * 2.2)), 2.4);
	float ray = pow(abs(sin(a * 6.0 + TIME * 0.22)), 14.0) * 0.75 + pow(abs(sin(a * 11.0 - TIME * 0.31 + 1.0)), 24.0) * 0.6;
	ray *= smoothstep(0.98, 0.2, r) * smoothstep(0.12, 0.26, r) * (0.55 + 0.45 * boil);
	float halo = exp(-r * r * 5.5) * 0.34 * smoothstep(1.0, 0.75, r);
	vec3 hot = mix(vec3(1.0, 0.42, 0.06), vec3(1.0, 0.93, 0.72), smoothstep(0.5, 0.0, r - 0.05));
	ALBEDO = hot * (1.0 + 1.6 * ball) * mix(vec3(1.0), col.rgb, 0.35);
	ALPHA = clamp(ball * (0.75 + 0.25 * boil) + corona * 0.85 + ray * 0.5 + halo, 0.0, 1.0) * k * col.a;
}
"""

## Its beam: a hard bright thread, a sleeve of streaming fire-dust, a wide soft glow.
const RAY := """
uniform float long = 5.0;
uniform float t = 0.0;
varying vec3 axis;
void vertex() { axis = normalize((MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz); }
void fragment() {
	vec3 v = VIEW - axis * dot(VIEW, axis);
	float side = length(v);
	float f = abs(dot(normalize(NORMAL), normalize(v)));
	float u = 1.0 - UV.y * 2.0;           // 0 where it starts
	float m = u * long;
	float n = texture(noise, vec2(UV.x * 2.0, m * 0.09 - TIME * 1.7)).r;
	float n2 = texture(noise, vec2(UV.x * 5.0 + 0.3, m * 0.22 - TIME * 2.9)).r;
	float core = smoothstep(0.90, 0.985, f);
	float sleeve = pow(f, 3.0) * smoothstep(0.34, 0.68, n * 0.6 + n2 * 0.55);
	float glow = pow(f, 2.0) * 0.16;
	float head = smoothstep(t * 60.0, t * 60.0 - 2.5, m); // it shoots out
	float pulse = 0.85 + 0.15 * sin(m * 2.2 - TIME * 26.0);
	ALBEDO = mix(col.rgb, vec3(1.0, 0.90, 0.62), core * 0.8) * (1.0 + core * 1.1);
	ALPHA = clamp(core * 0.9 + sleeve * 0.62 + glow, 0.0, 1.0) * pulse * head * mix(0.4, 1.0, smoothstep(0.1, 0.6, side)) * k * col.a;
}
"""

## Light lying on the ground beneath the beam or round the sun.
const POOL := """
uniform float wide = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float web = texture(noise, p * 0.45 + vec2(TIME * 0.03, 0.0)).r;
	float web2 = texture(noise, p * 0.6 - vec2(0.0, TIME * 0.04)).r;
	float caustic = pow(1.0 - abs(web - web2) * 2.6, 6.0);
	float ray = 0.75 + 0.25 * sin(a * 16.0 + TIME * 0.5);
	ALBEDO = col.rgb * 1.3;
	ALPHA = (exp(-r * r * 3.2) * 0.34 + clamp(caustic, 0.0, 1.0) * 0.28 * smoothstep(1.0, 0.25, r)) * ray * smoothstep(1.0, 0.7, r) * k * col.a;
}
"""

## The fireball: a ball of boiling fire, black crust over a white-hot heart.
const BALL := """
shader_type spatial;
render_mode unshaded, blend_mix, cull_back, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float age = 0.0;   // 0 whole, 1 burnt away
uniform float cool = 0.0;  // 1: smoke
varying vec3 local;
void vertex() {
	local = normalize(VERTEX);
	float n = textureLod(noise, local.xy * 0.42 + vec2(TIME * 0.55, local.z * 0.4), 0.0).r;
	VERTEX *= 0.78 + 0.52 * n;
}
void fragment() {
	float n = texture(noise, local.xy * 0.55 + vec2(local.z * 0.5 - TIME * 0.7, TIME * 0.35)).r;
	float m = texture(noise, local.yz * 1.1 + vec2(TIME * 0.9, local.x * 0.6)).r;
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float hot = n * 0.8 + m * 0.55 - rim * 0.55 + 0.22 - cool * 0.85;
	vec3 c = mix(vec3(0.045, 0.012, 0.008), vec3(0.75, 0.07, 0.008), smoothstep(0.08, 0.30, hot));
	c = mix(c, vec3(1.7, 0.42, 0.03), smoothstep(0.28, 0.52, hot));
	c = mix(c, vec3(2.6, 1.35, 0.30), smoothstep(0.50, 0.74, hot));
	c = mix(c, vec3(3.0, 2.5, 1.5), smoothstep(0.78, 1.02, hot));
	ALBEDO = c;
	float hole = n * 0.6 + m * 0.4;
	ALPHA = smoothstep(age * 1.25 - 0.16, age * 1.25, hole + 0.02) * (1.0 - smoothstep(0.86, 1.0, rim) * 0.6);
}
"""

## A sheet of ice that runs out over the ground from its middle.
const SHEET := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float r = 4.0;
uniform float grown = 0.0;
uniform float gone = 0.0;
void fragment() {
	vec2 p = UV;
	float d = length(p);
	float a = texture(noise, p * 0.13).r;
	float b = texture(noise, p.yx * 0.21 + 0.3).r;
	float ragged = (a - 0.5) * 1.6 + (b - 0.5) * 0.7;
	float on = smoothstep(0.0, 0.22, r * grown - d + ragged);
	float crack = 1.0 - smoothstep(0.004, 0.03, abs(a - b));
	float star = pow(abs(sin(atan(p.x, p.y) * 5.0 + a * 3.0)), 18.0) * smoothstep(0.1, 0.6, d / r);
	float frost = smoothstep(0.50, 0.80, texture(noise, p * 0.6).r);
	float edge = on * smoothstep(0.75, 0.0, r * grown - d + ragged);
	vec3 c = mix(vec3(0.05, 0.27, 0.40), vec3(0.55, 0.78, 0.88), clamp(frost * 0.7 + edge * 0.8, 0.0, 1.0));
	c = mix(c, vec3(0.90, 0.98, 1.0), max(crack, star) * 0.8);
	ALBEDO = c;
	ROUGHNESS = mix(0.10, 0.6, max(frost, crack));
	SPECULAR = 0.8;
	EMISSION = vec3(0.16, 0.42, 0.55) * (edge * 0.8 * (1.0 - gone) + 0.10);
	ALPHA = on * (0.72 + 0.26 * max(frost, crack)) * (1.0 - gone);
}
"""


static func mat(kind: String, col := Color.WHITE) -> ShaderMaterial:
	if not _shaders.has(kind):
		var s := Shader.new()
		match kind:
			"ball": s.code = BALL
			"sheet": s.code = SHEET
			_: s.code = LIGHT + {"sun": SUN, "ray": RAY, "pool": POOL}[kind]
		_shaders[kind] = s
	var m := ShaderMaterial.new()
	m.shader = _shaders[kind]
	m.set_shader_parameter("noise", SliceArena._smoke())
	if not kind in ["ball", "sheet"]:
		m.set_shader_parameter("col", col)
	return m


static func put(on: Node, mesh: Mesh, m: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("dressed", true)
	on.add_child(n)
	return n


static func quad(size: float) -> QuadMesh:
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	return q


static func shine(on: Node, at: Vector3, c: Color, energy: float, far: float, shadow := false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = energy
	l.omni_range = far
	l.omni_attenuation = 1.1
	l.shadow_enabled = shadow
	l.light_volumetric_fog_energy = 1.6
	on.add_child(l)
	if on is Node3D and l.is_inside_tree():
		l.global_position = at
	else:
		l.position = at
	return l


# ------------------------------------------------------------------ Surya
## A sun of his own: {node, disc, light}. `size`: metres across, rays and all.
static func sun(on: Node3D, at: Vector3, size: float, energy: float, far: float, shadow := true) -> Dictionary:
	var n := Node3D.new()
	on.add_child(n)
	n.global_position = at
	var disc := put(n, quad(size), mat("sun", Color(1.0, 0.8, 0.45)))
	disc.extra_cull_margin = size
	return {"node": n, "disc": disc, "light": shine(n, at, Color(1.0, 0.78, 0.44), energy, far, shadow)}


## The beam along a path of points, as long as `secs`. It lights the ground as it goes.
static func ray(lv: SliceLevel, path: Array, secs: float) -> void:
	var gone := 0.0
	for i in path.size() - 1:
		var a: Vector3 = path[i]
		var b: Vector3 = path[i + 1]
		var long := a.distance_to(b)
		if long < 0.1:
			continue
		for wide in [0.95, 0.30]:
			var s := CylinderMesh.new()
			s.top_radius = wide * 0.5
			s.bottom_radius = wide * (0.5 if i > 0 else 0.34)
			s.height = long
			s.radial_segments = 16
			s.rings = 1
			s.cap_top = false
			s.cap_bottom = false
			var m := mat("ray", Color(1.0, 0.70, 0.24, 1.0 if wide < 0.5 else 0.8))
			m.set_shader_parameter("long", long)
			var n := put(lv, s, m)
			n.global_position = (a + b) * 0.5
			var up := (b - a).normalized()
			n.basis = Basis(Quaternion(Vector3.UP, up)) if absf(up.y) < 0.999 else Basis()
			var tw := n.create_tween()
			tw.tween_interval(gone / 60.0)
			tw.tween_method(func(v: float) -> void:
				m.set_shader_parameter("t", v * secs)
				m.set_shader_parameter("k", 1.0 - smoothstep(0.62, 1.0, v)), 0.0, 1.0, secs)
			tw.tween_callback(n.queue_free)
		for j in ceili(long / 5.0): # it is not only seen, it shines
			var l := shine(lv, a.lerp(b, (j + 0.5) / ceilf(long / 5.0)) + Vector3(0, 0.3, 0), Color(1.0, 0.76, 0.40), 0.0, 6.5)
			var lt := l.create_tween()
			lt.tween_interval((gone + long * j / ceilf(long / 5.0)) / 60.0)
			lt.tween_property(l, "light_energy", 3.4, 0.07)
			lt.tween_property(l, "light_energy", 2.2, secs * 0.55)
			lt.tween_property(l, "light_energy", 0.0, secs * 0.4)
			lt.tween_callback(l.queue_free)
		var bits := SliceBits.of(lv)
		for j in int(long / 1.2):
			bits.throw("glow", 5, a.lerp(b, (j + randf()) / (long / 1.2)), {"spread": 180.0, "speed": [0.2, 1.5], "round": 0.35, "high": 0.4, "fall": -0.7, "drag": 1.1, "life": [0.7, 1.9], "size": [0.025, 0.07], "delay": secs * 0.6, "colours": [Color(3.0, 2.2, 0.8), Color(2.6, 1.3, 0.3)]})
		gone += long


## Where the light lands: it bursts, throws a ring over the ground, and motes rise.
static func dawn_burst(lv: SliceLevel, at: Vector3, r: float) -> void:
	var b := SliceBits.of(lv)
	b.star(at + Vector3(0, 1.4, 0), 3.4, Color(3.0, 2.3, 1.1), 0.22)
	b.wave(at + Vector3(0, 0.15, 0), r * 1.15, Color(2.4, 1.5, 0.5), 0.7, true, 1.3)
	b.wave(at + Vector3(0, 0.15, 0), r * 0.7, Color(2.6, 1.9, 0.9), 0.5, true, 0.8)
	b.throw("glow", 70, at + Vector3(0, 1.3, 0), {"spread": 180.0, "speed": [2.0, 9.0], "fall": -0.4, "drag": 3.0, "life": [0.6, 1.7], "size": [0.03, 0.09], "long": 1.4, "colours": [Color(3.0, 2.2, 0.8), Color(2.8, 1.4, 0.3), Color(3.0, 2.8, 2.0)]})
	SliceGodFx.daylight(lv, at, r * 1.5, Color(1.0, 0.74, 0.36), 1.5)


# ------------------------------------------------------------------ Agni
static func ball_mesh() -> SphereMesh:
	if not _meshes.has("ball"):
		var s := SphereMesh.new()
		s.radius = 1.0
		s.height = 2.0
		s.radial_segments = 40
		s.rings = 20
		_meshes.ball = s
	return _meshes.ball


## Flames that stay behind whatever carries them.
static func tail(size: float, many := 46, life := 0.55) -> GPUParticles3D:
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.42 * size
	pm.direction = Vector3.UP
	pm.spread = 50.0
	pm.initial_velocity_min = 0.2
	pm.initial_velocity_max = 1.3
	pm.gravity = Vector3(0, 3.0, 0)
	pm.scale_min = 0.7
	pm.scale_max = 1.4
	pm.angle_min = -25.0
	pm.angle_max = 25.0
	pm.anim_offset_max = 1.0
	pm.scale_curve = SliceFx.curve_tex([Vector2(0, 0.8), Vector2(0.25, 1.0), Vector2(1, 0.05)])
	pm.color_ramp = SliceFx.ramp([Color(1.0, 0.92, 0.6, 1), Color(1.0, 0.5, 0.1, 0.95), Color(0.7, 0.1, 0.02, 0.55), Color(0.1, 0.02, 0.0, 0)], [0.0, 0.25, 0.65, 1.0])
	var skin := SliceFx.billboard_mat(SliceFx.flame_tex(), true, Color(2.2, 1.4, 0.8))
	skin.particles_anim_h_frames = 4
	skin.particles_anim_v_frames = 1
	var p := SliceFx.particles(many, life, 0.75 * size, skin, pm)
	(p.draw_pass_1 as QuadMesh).size *= Vector2(0.9, 1.5)
	p.local_coords = false
	p.visibility_aabb = AABB(Vector3(-20, -20, -20), Vector3(40, 40, 40))
	return p


## {node, mat}: the ball itself with its tail and its light.
static func fireball(on: Node3D, at: Vector3, r: float) -> Dictionary:
	var n := Node3D.new()
	on.add_child(n)
	n.global_position = at
	var m := mat("ball")
	var o := put(n, ball_mesh(), m)
	o.scale = Vector3.ONE * r
	put(n, quad(r * 7.0), _glow(Color(1.0, 0.42, 0.10, 0.75)))
	n.add_child(tail(r * 2.2))
	shine(n, at, Color(1.0, 0.52, 0.18), 4.0, 9.0)
	return {"node": n, "ball": o, "mat": m}


static func _glow(c: Color) -> ShaderMaterial:
	var m := SliceGodFx._mat("glow", c, "blend_add")
	m.set_shader_parameter("k", 0.5)
	return m


## It bursts: a flash, a ball of fire that tears open and turns to smoke, a ring, embers.
static func blaze(lv: SliceLevel, at: Vector3, r: float) -> void:
	var b := SliceBits.of(lv)
	b.star(at + Vector3(0, 0.7, 0), r * 1.5, Color(3.4, 2.2, 0.8), 0.16)
	b.wave(at + Vector3(0, 0.1, 0), r * 1.7, Color(2.6, 0.9, 0.12), 0.42, true, 1.4)
	for i in 5:
		var off := Vector3(randf_range(-1, 1), randf_range(0.0, 0.8), randf_range(-1, 1)) * r * (0.0 if i == 0 else 0.42)
		var m := mat("ball")
		var n := put(lv, ball_mesh(), m)
		n.global_position = at + Vector3(0, r * 0.35, 0) + off
		n.rotation = Vector3(randf(), randf(), randf()) * TAU
		var big := r * (0.62 if i == 0 else randf_range(0.28, 0.44))
		n.scale = Vector3.ONE * big * 0.25
		var secs := randf_range(0.5, 0.72)
		var tw := n.create_tween().set_parallel()
		tw.tween_property(n, "scale", Vector3.ONE * big, secs * 0.5).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		tw.tween_property(n, "position", n.position + off * 0.7 + Vector3(0, r * 0.55, 0), secs).set_ease(Tween.EASE_OUT)
		tw.tween_method(func(v: float) -> void:
			m.set_shader_parameter("age", smoothstep(0.25, 1.0, v))
			m.set_shader_parameter("cool", smoothstep(0.15, 0.9, v)), 0.0, 1.0, secs)
		tw.chain().tween_callback(n.queue_free)
	b.throw("glow", 90, at + Vector3(0, 0.4, 0), {"dir": Vector3.UP, "spread": 78.0, "speed": [4.0, 14.0], "round": r * 0.3, "fall": 14.0, "drag": 1.4, "life": [0.5, 1.4], "size": [0.04, 0.11], "long": 1.6, "floor": at.y + 0.04, "colours": [Color(3.0, 1.6, 0.4), Color(2.8, 0.8, 0.1), Color(3.0, 2.4, 1.2)]})
	b.throw("shard", 22, at + Vector3(0, 0.2, 0), {"spread": 65.0, "speed": [3.0, 9.0], "round": 0.6, "fall": 16.0, "drag": 0.5, "life": [0.7, 1.3], "size": [0.07, 0.2], "spin": 3.0, "floor": at.y + 0.04, "colours": [Color(0.10, 0.06, 0.05), Color(0.30, 0.09, 0.03)]})
	b.throw("puff", 26, at + Vector3(0, 0.8, 0), {"spread": 55.0, "speed": [0.8, 2.8], "out": [0.5, 2.0], "round": r * 0.5, "fall": -1.3, "drag": 1.5, "life": [0.9, 2.0], "size": [0.35, 0.85], "delay": 0.25, "colours": [Color(0.13, 0.10, 0.09), Color(0.22, 0.14, 0.10), Color(0.34, 0.16, 0.08)]})
	var l := shine(lv, at + Vector3(0, 1.2, 0), Color(1.0, 0.55, 0.2), 11.0, r * 4.5)
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 3.0, 0.18)
	tw.tween_property(l, "light_energy", 0.0, 0.7)
	tw.tween_callback(l.queue_free)
	SliceFx.stain(lv, at, r * 1.7, true)


# ------------------------------------------------------------------ Indra
## A stroke out of the sky that strikes three times in one place, as lightning does.
static func bolt(lv: SliceLevel, at: Vector3, c: Color) -> void:
	var from := at + Vector3(randf_range(-4, 4), 24, randf_range(-4, 4))
	for i in 3:
		var late := [0.0, 0.09, 0.21][i] as float
		var go := func() -> void:
			if not is_instance_valid(lv):
				return
			SliceGodFx.stroke(lv, from + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)), at, [0.42, 0.24, 0.36][i], c, [0.34, 0.2, 0.46][i], [6, 3, 5][i])
			SliceGodFx.stroke(lv, from, at, [0.95, 0.5, 0.8][i], Color(0.12, 0.30, 0.95, 0.35), 0.16, 0) # the air glows round it
			var l := shine(lv, at + Vector3(0, 3.0, 0), Color(0.72, 0.84, 1.0), [13.0, 6.0, 10.0][i], 20.0)
			var tw := l.create_tween()
			tw.tween_property(l, "light_energy", 0.0, 0.16 if i < 2 else 0.5)
			tw.tween_callback(l.queue_free)
			crackle(lv, at, 3.0, 6 - i, c)
		if late == 0.0:
			go.call()
		else:
			lv.get_tree().create_timer(late).timeout.connect(go)
	var b := SliceBits.of(lv)
	b.star(at + Vector3(0, 0.5, 0), 3.8, Color(2.4, 3.0, 3.8), 0.2)
	b.wave(at + Vector3(0, 0.12, 0), 4.2, Color(1.1, 1.6, 2.6), 0.4, true, 1.0)
	b.throw("glow", 80, at + Vector3(0, 0.2, 0), {"spread": 82.0, "speed": [5.0, 16.0], "fall": 17.0, "drag": 1.5, "life": [0.3, 1.0], "size": [0.03, 0.08], "long": 1.8, "floor": at.y, "colours": [Color(1.6, 2.2, 3.4), Color(3.2, 3.2, 3.4)]})


## Small sparks that run out over the ground, or over water.
static func crackle(lv: SliceLevel, at: Vector3, r: float, many: int, c: Color) -> void:
	for i in many:
		var a := TAU * (i + randf()) / many
		var p := at + Vector3(0, 0.15, 0)
		var way := Vector3(sin(a), 0, cos(a))
		for j in 2:
			var q := p + way.rotated(Vector3.UP, randf_range(-0.7, 0.7)) * r * randf_range(0.35, 0.6)
			q.y = maxf(lv.height_at(q.x, q.z), minf(SliceCountry.WATER, at.y)) + 0.12
			SliceGodFx.stroke(lv, p, q, 0.12 - 0.04 * j, c, randf_range(0.2, 0.42), 1)
			p = q


## Water that lightning runs through: sparks dance over it for a while.
static func live_water(lv: SliceLevel, at: Vector3, r: float, y: float, c: Color, secs: float) -> void:
	var l := shine(lv, Vector3(at.x, y + 0.9, at.z), Color(0.5, 0.72, 1.0), 5.0, r * 2.2)
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, secs)
	tw.tween_callback(l.queue_free)
	for i in int(secs / 0.06):
		lv.get_tree().create_timer(i * 0.06).timeout.connect(func() -> void:
			if not is_instance_valid(lv):
				return
			for j in 2:
				var a := Vector3(at.x, y + 0.07, at.z) + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * r * 0.75
				var b := a + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * r * 0.55
				if lv.height_at(a.x, a.z) < y + 0.05 and lv.height_at(b.x, b.z) < y + 0.05:
					SliceGodFx.stroke(lv, a, b, 0.09, c, 0.22, 2)
			if i % 4 == 0:
				SliceBits.of(lv).throw("drop", 6, Vector3(at.x, y, at.z), {"spread": 25.0, "speed": [1.5, 4.0], "round": r * 0.8, "fall": 11.0, "life": [0.3, 0.7], "size": [0.03, 0.08], "colours": [Color(0.8, 0.95, 1.0)]}))


# ------------------------------------------------------------------ Varuna
## Ice over the ground, r metres wide, for so long.
static func sheet(lv: SliceLevel, at: Vector3, mesh: ArrayMesh, r: float, stays: float) -> void:
	var m := mat("sheet")
	m.set_shader_parameter("r", r)
	var n := put(lv, mesh, m)
	n.global_position = Vector3(at.x, 0, at.z)
	var tw := n.create_tween()
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("grown", v), 0.0, 1.0, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_interval(stays)
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("gone", v), 0.0, 1.0, 0.9)
	tw.tween_callback(n.queue_free)


# ------------------------------------------------------------------ the Ocean
static var _roller: Shader

## A straight wave, `wide` metres long, that faces +z of its node. roll() moves it.
static func roller(lv: SliceLevel, wide: float) -> MeshInstance3D:
	if _roller == null:
		_roller = Shader.new()
		var c: String = SliceGodFx.WAVE.code
		c = c.replace("uniform float r = 3.4;", "uniform float r = 3.4;\nuniform float wide = 10.0;")
		c = c.replace("float b = (uv.x - 0.5) * 4.4;", "float b = (uv.x - 0.5) * wide * 0.62;")
		var from := c.find("	// a shallow arc")
		c = c.substr(0, from) + "	return vec3((uv.x - 0.5) * wide, y, 1.9 - x + 0.35 * sin(b * 1.3 + t));\n}\n" + c.substr(c.find("\nvoid vertex()"))
		_roller.code = c
	var was := SliceGodFx.sea(lv, Vector3.ZERO, 3.4, Vector3.BACK)
	var m := ShaderMaterial.new()
	m.shader = _roller
	m.set_shader_parameter("foam", SliceGodFx._meshes.foam)
	m.set_shader_parameter("r", 3.4)
	m.set_shader_parameter("wide", wide)
	was.material_override = m
	was.set_meta("dressed", true)
	was.custom_aabb = AABB(Vector3(-wide, -2, -9), Vector3(wide * 2, 8, 18))
	return was


const WASH := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float front = 0.0;
uniform float wet = 0.0;
uniform float wide = 11.0;
void fragment() {
	vec2 p = UV; // metres across, metres up the beach
	float a = texture(noise, p * vec2(0.09, 0.05) + vec2(TIME * 0.02, -TIME * 0.10)).r;
	float b = texture(noise, p.yx * 0.16 + vec2(TIME * 0.05, 0.4)).r;
	float ragged = (a - 0.5) * 2.4 + (b - 0.5) * 1.0;
	float side = smoothstep(0.0, 1.6, wide * 0.5 - abs(p.x) + ragged * 0.7);
	float on = smoothstep(0.0, 0.25, front - p.y + ragged) * side;
	float lace = 1.0 - smoothstep(0.02, 0.11, abs(a - b));
	float edge = smoothstep(1.5, 0.0, front - p.y + ragged);
	float foam = clamp(max(lace * 0.75, edge), 0.0, 1.0);
	float damp = smoothstep(0.0, 1.2, wet - p.y + ragged) * side * 0.42; // what it leaves: dark sand
	ALBEDO = mix(vec3(0.10, 0.07, 0.05), mix(vec3(0.10, 0.42, 0.48), vec3(0.92, 0.98, 0.98), foam), on);
	ROUGHNESS = mix(0.35, 0.12 + foam * 0.5, on);
	ALPHA = max(damp, on * mix(0.72, 0.97, foam));
}
"""
static var _wash: Shader

## The water that follows the wave up the beach, lies on the sand, and runs back.
static func wash(lv: SliceLevel, from: Vector3, way: Vector3, wide: float, far: float) -> MeshInstance3D:
	if _wash == null:
		_wash = Shader.new()
		_wash.code = WASH
	var side := way.cross(Vector3.UP)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := int(wide * 1.2 / 0.5)
	var nz := int((far + 6.0) / 0.5)
	for j in nz + 1:
		for i in nx + 1:
			var x := (float(i) / nx - 0.5) * wide * 1.2
			var z := float(j) / nz * (far + 6.0) - 4.0
			var p := from + side * x + way * z
			st.set_uv(Vector2(x, z))
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(p.x, maxf(lv.height_at(p.x, p.z), from.y) + 0.07, p.z))
	for j in nz:
		for i in nx:
			var k := j * (nx + 1) + i
			for v in [k, k + nx + 1, k + 1, k + 1, k + nx + 1, k + nx + 2]:
				st.add_index(v)
	var m := ShaderMaterial.new()
	m.shader = _wash
	m.set_shader_parameter("noise", SliceArena._smoke())
	m.set_shader_parameter("wide", wide)
	return put(lv, st.commit(), m)
