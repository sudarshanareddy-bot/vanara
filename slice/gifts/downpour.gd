class_name SliceDownpour
extends Node3D
## Varuna's rain: a cloud gathers over one place and bursts. The ground under it
## turns to mud for a while, and grass and flowers come up there and stay. On
## water broad lotus leaves open, which bear him (leaf()).
## It only shows. Whom the mud holds stands in gifts.gd, what fills or grows in pieces.gd.

const HIGH := 6.2 ## of the cloud over the ground
const RAINS := 3.6 ## seconds
const GREEN := 14 ## so many green places at once

const FALL := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, skip_vertex_transform;
uniform float r = 4.0;
uniform float high = 6.0;
uniform float much = 0.0;
varying float fade;
void vertex() {
	vec4 q = INSTANCE_CUSTOM;
	float y = high * (1.0 - fract(q.z + TIME * mix(2.1, 2.9, q.w)));
	float a = q.x * 6.2832;
	vec3 w = (MODEL_MATRIX * vec4(vec3(cos(a), 0.0, sin(a)) * sqrt(q.y) * r + vec3(0.0, y, 0.0), 1.0)).xyz;
	vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), w - CAMERA_POSITION_WORLD));
	w += vec3(0.0, VERTEX.y * 0.75, 0.0) + side * VERTEX.x * 0.0016 * distance(w, CAMERA_POSITION_WORLD);
	fade = step(q.w * 0.98 + 0.01, much) * smoothstep(0.0, 0.5, y);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
}
void fragment() {
	ALBEDO = vec3(0.74, 0.88, 1.0);
	ALPHA = 0.42 * fade * smoothstep(0.0, 0.5, UV.y) * smoothstep(0.5, 0.2, abs(UV.x - 0.5));
}
"""

const MUD := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float r = 4.0;
uniform float grown = 0.0;
uniform float gone = 0.0;
uniform float rain = 1.0;
void fragment() {
	vec2 p = UV;
	float d = length(p);
	float a = texture(noise, p * 0.13).r;
	float b = texture(noise, p.yx * 0.34 + 0.3).r;
	float on = smoothstep(0.0, 0.5, r * grown - d + (a - 0.5) * 1.8 + (b - 0.5) * 0.6);
	float pool = smoothstep(0.50, 0.60, a * 0.7 + b * 0.3); // water stands in the hollows
	// rings where drops strike
	vec2 cell = floor(p * 1.7);
	float luck = fract(sin(dot(cell, vec2(12.9, 78.2))) * 43758.5);
	float age = fract(TIME * 1.3 + luck);
	float ring = length(fract(p * 1.7) - 0.5 - 0.2 * vec2(luck - 0.5, fract(luck * 7.0) - 0.5));
	ring = smoothstep(0.05, 0.0, abs(ring - age * 0.4)) * (1.0 - age) * pool * rain;
	vec3 mud = mix(vec3(0.085, 0.050, 0.026), vec3(0.19, 0.12, 0.065), b);
	ALBEDO = mix(mud, vec3(0.10, 0.13, 0.13), pool * 0.7) + ring * 0.35;
	ROUGHNESS = mix(0.5, 0.06, pool);
	SPECULAR = 0.65;
	ALPHA = on * 0.93 * (1.0 - gone);
}
"""

const SPROUT := """
shader_type spatial;
render_mode cull_disabled;
uniform float t = 0.0;
varying float up;
void vertex() {
	float k = smoothstep(INSTANCE_CUSTOM.x, INSTANCE_CUSTOM.x + 0.9, t);
	up = VERTEX.y;
	VERTEX *= k * (1.0 + 0.25 * sin(k * 3.14159));
	VERTEX.xz += 0.05 * up * sin(TIME * 1.7 + NODE_POSITION_WORLD.x + INSTANCE_CUSTOM.y * 9.0);
}
void fragment() {
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL; // the engine turns it over on the far side of a blade: it stays lit from above
	ALBEDO = COLOR.rgb * mix(0.55, 1.15, clamp(up, 0.0, 1.0));
	ROUGHNESS = 0.8;
	BACKLIGHT = COLOR.rgb * 0.35;
}
"""

## The bed of a dead stream: mud cracked by the sun.
const DRY := """
shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = wp.xz * 1.5 + texture(noise, wp.xz * 0.2).rg * 0.9;
	vec2 cell = floor(q);
	float one = 9.0;
	float two = 9.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		vec2 c = cell + vec2(float(i), float(j));
		vec2 at = c + 0.5 + 0.4 * sin(6.28 * fract(sin(vec2(dot(c, vec2(127.1, 311.7)), dot(c, vec2(269.5, 183.3)))) * 43758.5));
		float d = distance(q, at);
		if (d < one) { two = one; one = d; } else two = min(two, d);
	}
	float crack = 1.0 - smoothstep(0.03, 0.13, two - one);
	float a = texture(noise, wp.xz * 0.4).r;
	ALBEDO = mix(vec3(0.37, 0.27, 0.17) * mix(0.75, 1.15, a), vec3(0.09, 0.06, 0.035), crack);
	ROUGHNESS = 1.0;
	float edge = min(UV.x, 1.0 - UV.x);
	ALPHA = smoothstep(0.0, 0.14, edge + (a - 0.5) * 0.12);
}
"""

const WATER := """
shader_type spatial;
render_mode blend_mix, cull_disabled, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float full = 0.0; // how far along it has run
uniform float long = 1.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	bool runs = long > 1.0;
	vec2 q = runs ? vec2(UV.x * 1.4, UV.y * 0.35 - TIME * 0.5) : wp.xz * 0.35 + TIME * 0.03;
	float a = texture(noise, q * 0.55).r;
	float b = texture(noise, q * 0.9 + 0.37).r;
	float foam = smoothstep(0.60, 0.72, a * 0.6 + b * 0.4);
	float head = full * (long + 1.5) - UV.y + (a - 0.5);
	float edge = runs ? min(UV.x, 1.0 - UV.x) : 0.5;
	if (runs) foam = max(foam, max(smoothstep(0.9, 0.1, head), smoothstep(0.12, 0.03, edge + (a - 0.5) * 0.1)));
	ALBEDO = mix(vec3(0.03, 0.17, 0.20), vec3(0.72, 0.86, 0.88), foam * 0.75);
	ROUGHNESS = mix(0.05, 0.5, foam);
	SPECULAR = 0.7;
	ALPHA = 0.9 * (runs ? smoothstep(0.0, 0.3, head) * smoothstep(0.0, 0.08, edge) : 1.0);
}
"""


static func water() -> ShaderMaterial:
	return mat(WATER)


static var _shaders := {}
static var _meshes := {}
static var _greens: Array = []


static func mat(code: String) -> ShaderMaterial:
	if not _shaders.has(code):
		var s := Shader.new()
		s.code = code
		_shaders[code] = s
	var m := ShaderMaterial.new()
	m.shader = _shaders[code]
	if code in [MUD, WATER]:
		m.set_shader_parameter("noise", SliceArena._smoke())
	return m


## The cloud bursts over `at`. mud: seconds the ground stays soft.
static func burst(lv: SliceLevel, at: Vector3, r: float, mud: float) -> SliceDownpour:
	var n := SliceDownpour.new()
	lv.add_child(n)
	n.global_position = at
	n._start(lv, r, mud)
	return n


var lv: SliceLevel
var _r := 4.0
var _t := 0.0
var _puff := 0.0
var _rain: ShaderMaterial


## A cloud that rains until end() is called, and goes where it is told (step 3 of Varuna, powers.gd). It soaks nothing by itself.
static func wander(level: SliceLevel, at: Vector3, r: float) -> SliceDownpour:
	var n := SliceDownpour.new()
	level.add_child(n)
	n.global_position = at
	n._walks = true
	n._start(level, r, 0.0)
	return n


## Mud and green where the wandering cloud has been.
static func soak(level: SliceLevel, at: Vector3, r: float, mud: float) -> void:
	var m := mat(MUD)
	m.set_shader_parameter("r", r)
	var ground := SliceGlory.put(level, _drape(level, at, r + 1.0), m)
	ground.global_position = Vector3(at.x, 0, at.z)
	var tw := ground.create_tween()
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("grown", v), 0.0, 1.0, 0.8)
	tw.tween_interval(maxf(mud - 0.8, 0.1))
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("gone", v), 0.0, 1.0, 1.6)
	tw.tween_callback(ground.queue_free)


func end() -> void:
	_walks = false
	_t = RAINS


var _walks := false


func _start(level: SliceLevel, r: float, mud: float) -> void:
	lv = level
	_r = r
	_rain = mat(FALL)
	_rain.set_shader_parameter("r", r)
	_rain.set_shader_parameter("high", HIGH)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = 420
	for i in 420:
		mm.set_instance_transform(i, Transform3D())
		mm.set_instance_custom_data(i, Color(randf(), randf(), randf(), randf()))
	var fall := MultiMeshInstance3D.new()
	fall.multimesh = mm
	fall.material_override = _rain
	fall.custom_aabb = AABB(Vector3(-r, -1, -r), Vector3(r * 2, HIGH + 2, r * 2))
	add_child(fall)
	if _walks:
		return
	var m := mat(MUD)
	m.set_shader_parameter("r", r)
	var ground := SliceGlory.put(lv, _drape(lv, at_(), r + 1.0), m)
	ground.global_position = Vector3(position.x, 0, position.z)
	var tw := ground.create_tween()
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("grown", v), 0.0, 1.0, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_interval(maxf(mud - 1.1, 0.1))
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("gone", v), 0.0, 1.0, 1.6)
	tw.tween_callback(ground.queue_free)
	get_tree().create_timer(RAINS).timeout.connect(func() -> void: m.set_shader_parameter("rain", 0.0))
	_green()


func at_() -> Vector3:
	return global_position


## The ground there, dry or under water, as a skin just above it.
static func _drape(lv: SliceLevel, at: Vector3, r: float) -> ArrayMesh:
	var n := clampi(int(r * 5.0), 14, 40)
	var st := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	for j in n + 1:
		for i in n + 1:
			var x := lerpf(-r, r, float(i) / n)
			var z := lerpf(-r, r, float(j) / n)
			var y := lv.height_at(at.x + x, at.z + z)
			st.append(Vector3(x, (y if y > SliceCountry.WATER + 0.05 else y - 0.5) + 0.07, z)) # no mud floats on water
			uv.append(Vector2(x, z))
	for j in n:
		for i in n:
			var k := j * (n + 1) + i
			var ys := [st[k].y, st[k + 1].y, st[k + n + 1].y, st[k + n + 2].y]
			if ys.max() - ys.min() < r / n * 2.4: # mud lies on the land, it does not hang down a cliff
				ix.append_array([k, k + 1, k + n + 1, k + 1, k + n + 2, k + n + 1])
	return SliceAim._mesh(st, uv, ix)


func _process(dt: float) -> void:
	_t += dt
	if _walks:
		_t = minf(_t, RAINS - 1.0)
	_rain.set_shader_parameter("much", smoothstep(0.1, 0.5, _t) * smoothstep(RAINS + 0.5, RAINS - 0.4, _t))
	_puff -= dt
	if _puff <= 0.0 and _t < RAINS: # the cloud: dark below, and thin enough to see through from above
		_puff = 0.11
		SliceBits.of(lv).throw("puff", 5, global_position + Vector3(0, HIGH, 0), {"spread": 180.0, "speed": [0.1, 0.5], "round": _r * 0.85, "high": 0.7, "fall": 0.0, "drag": 0.6, "life": [0.9, 1.5], "size": [0.5, 1.15], "colours": [Color(0.42, 0.50, 0.58), Color(0.60, 0.68, 0.74), Color(0.30, 0.37, 0.46)]})
		SliceBits.of(lv).throw("drop", 7, global_position + Vector3(0, 0.15, 0), {"spread": 40.0, "speed": [0.8, 2.4], "round": _r * 0.9, "fall": 9.0, "life": [0.2, 0.45], "size": [0.015, 0.04], "colours": [Color(0.75, 0.88, 1.0)]})
	if _t > RAINS + 0.8:
		queue_free()


## Grass, ferns and flowers that come up in the rain, and stay.
func _green() -> void:
	var spots := []
	for i in 64:
		var a := randf() * TAU
		var p := global_position + Vector3(cos(a), 0, sin(a)) * _r * sqrt(randf()) * 1.05
		p.y = lv.height_at(p.x, p.z)
		if p.y > SliceCountry.WATER + 0.05 and absf(p.y - global_position.y) < 2.0 and lv.world.pond_at(p.x, p.z) < 0.0:
			spots.append(p)
	if spots.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = tuft()
	mm.instance_count = spots.size()
	for i in spots.size():
		var s := randf_range(0.35, 0.85)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3(s, s * randf_range(0.8, 1.2), s)), spots[i]))
		mm.set_instance_custom_data(i, Color(randf_range(0.5, RAINS - 0.6), randf(), 0, 0))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	var m := mat(SPROUT)
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lv.add_child(n)
	n.set_meta("dressed", true)
	n.create_tween().tween_method(func(v: float) -> void: m.set_shader_parameter("t", v), 0.0, RAINS + 1.0, RAINS + 1.0)
	_greens = _greens.filter(func(g): return is_instance_valid(g))
	_greens.append(n)
	if _greens.size() > GREEN:
		_greens.pop_front().queue_free()


## One tuft: bent blades, and a flower in the middle.
static func tuft() -> ArrayMesh:
	if not _meshes.has("tuft"):
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 9:
			var out := Vector3(cos(TAU * i / 9.0), 0, sin(TAU * i / 9.0))
			var side := out.cross(Vector3.UP) * 0.075
			var tall := rng.randf_range(0.55, 1.0)
			var c := Color(0.16, 0.42, 0.08).lerp(Color(0.36, 0.60, 0.13), rng.randf())
			var low := out * 0.04
			var mid := out * 0.22 + Vector3.UP * tall * 0.65
			var tip := out * rng.randf_range(0.45, 0.7) + Vector3.UP * tall
			_face(st, c, [low - side, low + side, mid + side, low - side, mid + side, mid - side, mid - side, mid + side, tip])
		for i in 5:
			var out := Vector3(cos(TAU * i / 5.0), 0, sin(TAU * i / 5.0))
			var side := out.cross(Vector3.UP) * 0.06
			_face(st, Color(0.95, 0.72, 0.85), [Vector3(0, 0.98, 0), out * 0.11 + side + Vector3.UP * 1.04, out * 0.11 - side + Vector3.UP * 1.04])
		_meshes.tuft = st.commit()
	return _meshes.tuft


static func _face(st: SurfaceTool, c: Color, pts: Array) -> void:
	for p: Vector3 in pts:
		st.set_color(c)
		st.set_normal(Vector3.UP)
		st.add_vertex(p)


## A lotus leaf as wide as `wide`, its rim turned up, with a flower now and then. No two alike.
static func leaf(rng: RandomNumberGenerator, wide: float) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 14
	var c := Color(0.13, 0.36, 0.15).lerp(Color(0.24, 0.46, 0.14), rng.randf())
	var at := func(i: int, k: float) -> Vector3:
		var a := lerpf(0.16, TAU - 0.16, float(i) / N) # the cleft every lotus leaf has
		return Vector3(cos(a), 0, sin(a)) * wide * 0.5 * k + Vector3.UP * (0.10 + 0.09 * smoothstep(0.85, 1.0, k))
	for i in N:
		var shade := c.darkened(0.14 * (i % 2)) # ribs
		_face(st, shade, [Vector3(0, 0.09, 0), at.call(i, 0.86), at.call(i + 1, 0.86)])
		_face(st, c.lightened(0.18), [at.call(i, 0.86), at.call(i, 1.0), at.call(i + 1, 1.0), at.call(i, 0.86), at.call(i + 1, 1.0), at.call(i + 1, 0.86)])
	if rng.randf() < 0.28:
		var o := Vector3(rng.randf_range(-0.3, 0.3), 0.1, rng.randf_range(-0.3, 0.3)) * wide
		o.y = 0.1
		for ring in 2:
			for i in 7:
				var out := Vector3(cos(TAU * (i + ring * 0.5) / 7.0), 0, sin(TAU * (i + ring * 0.5) / 7.0))
				var side := out.cross(Vector3.UP) * 0.09
				var mid: Vector3 = o + out * (0.17 - ring * 0.05) + Vector3.UP * (0.10 + ring * 0.06)
				var tip: Vector3 = o + out * (0.30 - ring * 0.14) + Vector3.UP * (0.26 + ring * 0.08)
				_face(st, Color(0.93, 0.55, 0.72).lightened(0.25 * ring), [o, mid + side, mid - side, mid + side, tip, mid - side])
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	if not _meshes.has("leaf_mat"):
		var mat_ := StandardMaterial3D.new()
		mat_.vertex_color_use_as_albedo = true
		mat_.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat_.roughness = 0.45
		_meshes.leaf_mat = mat_
	m.material_override = _meshes.leaf_mat
	m.set_meta("dressed", true)
	return m


## Mud that has closed round somebody's feet and shins: a low ragged heap that lies on the ground.
static func clod(on: Node3D, r: float) -> Node3D:
	var n := Node3D.new()
	on.add_child(n)
	if not _meshes.has("clod"):
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_smooth_group(-1)
		const N := 13
		var rings := [[1.0, -0.06], [0.74, 0.10], [0.46, 0.27], [0.2, 0.30], [0.0, 0.26]]
		var pts := []
		for q in rings:
			var row := []
			for i in N:
				var a := TAU * i / N
				row.append(Vector3(cos(a), 0, sin(a)) * q[0] * rng.randf_range(0.78, 1.2) + Vector3.UP * (q[1] * rng.randf_range(0.7, 1.3)))
			pts.append(row)
		for j in rings.size() - 1:
			for i in N:
				var k := (i + 1) % N
				var c := Color(0.27, 0.175, 0.10).lerp(Color(0.37, 0.25, 0.15), rng.randf())
				for v: Vector3 in [pts[j][i], pts[j][k], pts[j + 1][i], pts[j][k], pts[j + 1][k], pts[j + 1][i]]:
					st.set_color(c)
					st.add_vertex(v)
		st.generate_normals()
		_meshes.clod = st.commit()
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 0.6
		_meshes.clod_mat = m
	var s := MeshInstance3D.new()
	s.mesh = _meshes.clod
	s.material_override = _meshes.clod_mat
	n.add_child(s)
	s.rotation.y = randf() * TAU
	var full := Vector3(r * 1.35, minf(r * 1.5, 1.5), r * 1.35)
	s.scale = full * 0.05
	s.create_tween().tween_property(s, "scale", full, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	return n
