class_name SliceGlory
extends RefCounted
## What the gods' powers look like since they were made new (powers.gd): the
## small sun and its beam, the fireball and how it bursts, lightning that
## flickers and runs over water, the wave that the tide sends.
## Shapes that were good already are still in shapes.gd (SliceGodFx).

static var _shaders := {}
static var _meshes := {}

const LIGHT := "shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;\nuniform vec4 col : source_color = vec4(1.0);\nuniform float k = 1.0;\nuniform sampler2D noise : repeat_enable, filter_linear_mipmap;\n"

## A small sun: a pale heart, a boiling golden rim, and rays that turn slowly. Laid on, not
## added, so that it is still a sun over bright sand.
const SUN := """
void vertex() {
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float boil = texture(noise, vec2(a / 6.28318 * 2.0 + TIME * 0.03, r * 0.8 - TIME * 0.22)).r;
	float ball = smoothstep(0.20, 0.17, r + (boil - 0.5) * 0.05);
	float corona = smoothstep(0.42 + (boil - 0.5) * 0.34, 0.16, r);
	float ray = pow(abs(sin(a * 6.0 + TIME * 0.22)), 10.0) * smoothstep(0.95, 0.25, r) + pow(abs(sin(a * 9.0 - TIME * 0.31 + 1.0)), 18.0) * smoothstep(0.7, 0.25, r) * 0.7;
	ray *= smoothstep(0.35, 0.65, boil + 0.12);
	float halo = pow(max(0.0, 1.0 - r), 2.0) * 0.42;
	vec3 gold = vec3(1.55, 0.74, 0.14);
	ALBEDO = mix(mix(gold * 0.75, gold, corona), vec3(1.75, 1.45, 0.88), ball);
	ALPHA = clamp(ball + corona * 0.8 + ray * 0.5 + halo, 0.0, 1.0) * k * col.a;
}
"""

## Its beam: morning light with dust in it. Soft at the rim, streaked, never a rod.
const RAY := """
uniform float long = 5.0;
uniform float t = 0.0;
varying vec3 axis;
void vertex() { axis = normalize((MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz); }
void fragment() {
	vec3 v = VIEW - axis * dot(VIEW, axis);
	float side = length(v);
	float across = dot(normalize(NORMAL), normalize(v));
	float f = abs(across);
	float u = 1.0 - UV.y * 2.0;           // 0 where it starts
	float m = u * long;
	float lane = UV.x * 6.0;
	float n = texture(noise, vec2(lane * 0.35, m * 0.035 - TIME * 0.35)).r;
	float dust = texture(noise, vec2(lane * 0.8 + 0.3, m * 0.16 - TIME * 0.8)).r;
	float streak = smoothstep(0.38, 0.66, n);
	float head = smoothstep(t * 40.0, t * 40.0 - 3.5, m); // it shoots out
	float body = smoothstep(0.05, 0.85, f);
	vec3 gold = vec3(1.45, 0.76, 0.20);
	ALBEDO = mix(gold, vec3(1.6, 1.34, 0.82), body * body * (0.35 + 0.65 * streak));
	ALPHA = clamp(body * (0.26 + 0.44 * streak) + body * smoothstep(0.62, 0.74, dust) * 0.4, 0.0, 0.85) * head * mix(0.4, 1.0, smoothstep(0.1, 0.6, side)) * k * col.a;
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

static func mat(kind: String, col := Color.WHITE) -> ShaderMaterial:
	if not _shaders.has(kind):
		var s := Shader.new()
		match kind:
			"sun", "ray": s.code = LIGHT.replace("blend_add", "blend_mix") + {"sun": SUN, "ray": RAY}[kind]
			_: s.code = LIGHT + POOL
		_shaders[kind] = s
	var m := ShaderMaterial.new()
	m.shader = _shaders[kind]
	m.set_shader_parameter("noise", SliceArena._smoke())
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
		for wide in [1.5, 0.7]:
			var s := CylinderMesh.new()
			s.top_radius = wide * 0.5
			s.bottom_radius = wide * (0.5 if i > 0 else 0.34)
			s.height = long
			s.radial_segments = 16
			s.rings = 1
			s.cap_top = false
			s.cap_bottom = false
			var m := mat("ray", Color(1.0, 0.70, 0.24, 0.9 if wide < 1.0 else 0.55))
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
			lt.tween_property(l, "light_energy", 1.8, 0.07)
			lt.tween_property(l, "light_energy", 1.3, secs * 0.55)
			lt.tween_property(l, "light_energy", 0.0, secs * 0.4)
			lt.tween_callback(l.queue_free)
		var bits := SliceBits.of(lv)
		for j in int(long / 1.2):
			bits.throw("glow", 5, a.lerp(b, (j + randf()) / (long / 1.2)), {"spread": 180.0, "speed": [0.2, 1.5], "round": 0.35, "high": 0.4, "fall": -0.7, "drag": 1.1, "life": [0.7, 1.9], "size": [0.025, 0.07], "delay": secs * 0.6, "colours": [Color(3.0, 2.2, 0.8), Color(2.6, 1.3, 0.3)]})
		gone += long


## Where the light lands.
static func dawn_burst(lv: SliceLevel, at: Vector3, r: float) -> void:
	SliceWonder.daybreak(lv, at, r)


# ------------------------------------------------------------------ Agni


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


## A handful of fire that flies: {node, fire}. Free the node and it is gone.
static func fireball(on: SliceLevel, at: Vector3, r: float) -> Dictionary:
	var n := Node3D.new()
	on.add_child(n)
	n.global_position = at
	return {"node": n, "fire": SliceWonder.held_fire(on, n, Vector3.ZERO, r * 4.2)}


static func _glow(c: Color) -> ShaderMaterial:
	var m := SliceGodFx._mat("glow", c, "blend_add")
	m.set_shader_parameter("k", 0.5)
	return m


## It bursts.
static func blaze(lv: SliceLevel, at: Vector3, r: float) -> void:
	SliceWonder.fireburst(lv, at, r)


# ------------------------------------------------------------------ Indra
## A stroke out of the sky that strikes three times in one place, as lightning does.
static func bolt(lv: SliceLevel, at: Vector3, _c: Color) -> void:
	SliceWonder.bolt(lv, at)


## Small sparks that run out over the ground, or over water.
static func crackle(lv: SliceLevel, at: Vector3, r: float, many: int, _c: Color) -> void:
	SliceWonder.crackle(lv, at, r, many)


## Water that lightning runs through: sparks dance over it for a while.
static func live_water(lv: SliceLevel, at: Vector3, r: float, y: float, _c: Color, secs: float) -> void:
	SliceWonder.live_water(lv, Vector3(at.x, y, at.z), r, secs)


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
