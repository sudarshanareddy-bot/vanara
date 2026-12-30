class_name SliceWaterWork
extends RefCounted
## Water of chapter 5 as it is seen: it falls down a face of rock, runs in a bed, stands in a bowl. Only looks.
## Each returns a node with the values it answers to: fall and stream `run` (0 dry, 1 whole), bowl `level` (0 to 1).

const FLOW := """
shader_type spatial;
render_mode blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float run = 0.0;
uniform float gone = 0.0; // its tail, once nothing follows
uniform float long = 8.0;
uniform float steep = 1.0; // 1: it falls, 0: it runs in a bed
varying float cling;
void vertex() { cling = COLOR.r; }
void fragment() {
	float x = UV.x;
	float y = UV.y;
	float pace = mix(1.7, 5.2, steep);
	float bend = texture(noise, vec2(x * 0.35, y * 0.06 - TIME * 0.21 * pace * 0.3)).r - 0.5;
	// threads of water that run together and part again, at two speeds
	float a = texture(noise, vec2(x * mix(0.55, 1.25, steep) + bend * 0.16, y * mix(0.16, 0.055, steep) - TIME * pace * 0.055)).r;
	float b = texture(noise, vec2(x * mix(1.1, 3.1, steep) - bend * 0.2 + 0.37, y * mix(0.34, 0.10, steep) - TIME * pace * 0.10)).r;
	float c = texture(noise, vec2(x * 5.5, y * 0.21 - TIME * pace * 0.17)).r;
	float body = a * 0.5 + b * 0.35 + c * 0.15;
	float edge = min(x, 1.0 - x) * 2.0;
	float shape = edge + (a - 0.5) * 0.9 + (c - 0.5) * 0.35;
	float head = run * (long + 2.0) - y + (a - 0.5) * 2.4;
	float tail = y - gone * (long + 2.0) + (b - 0.5) * 2.4;
	float on = smoothstep(0.0, 0.7, head) * smoothstep(0.0, 0.7, tail);
	float white = smoothstep(0.40, 0.60, body + 0.10 * steep);
	white = max(white, smoothstep(1.1, 0.1, head) * 0.9);
	white = max(white, smoothstep(0.55, 0.15, shape) * 0.7);
	white = max(white, steep * smoothstep(long - 1.7, long - 0.2, y + (b - 0.5) * 1.5));
	vec3 deep = mix(vec3(0.045, 0.115, 0.105), vec3(0.24, 0.30, 0.24), steep);
	ALBEDO = mix(deep, vec3(0.93, 0.93, 0.84), white * 0.95); // warm, or the blue of the sky makes paint of it
	ROUGHNESS = mix(0.07, 0.55, white);
	SPECULAR = 0.6;
	EMISSION = vec3(0.10, 0.105, 0.10) * white * steep;
	float thin = mix(mix(0.6, 0.32, steep), 0.94, white) * mix(1.0, smoothstep(0.24, 0.42, body + 0.13), steep);
	ALPHA = clamp(on * smoothstep(0.12, 0.42, shape) * thin, 0.0, 1.0);
}
"""
const STILL := """
shader_type spatial;
render_mode blend_mix, cull_disabled, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform float stir = 0.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float z = texture(depth_tex, SCREEN_UV).r;
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	float deep = max(0.0, VERTEX.z - q.z / q.w);
	vec2 p = wp.xz;
	float a = texture(noise, p * 0.16 + TIME * vec2(0.021, 0.013)).r;
	float b = texture(noise, p * 0.31 - TIME * vec2(0.017, 0.026)).r;
	float h = a + b - 1.0;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(dFdx(h) * 1.2 + (a - 0.5) * 0.22, 1.0, (b - 0.5) * 0.22)), 0.0)).xyz);
	float look = pow(1.0 - clamp(dot(normalize(VIEW), NORMAL), 0.0, 1.0), 3.0);
	vec3 c = mix(vec3(0.13, 0.23, 0.17), vec3(0.018, 0.085, 0.085), smoothstep(0.0, 0.9, deep));
	float shore = smoothstep(0.16, 0.02, deep + (a - 0.5) * 0.12);
	float glints = smoothstep(0.62, 0.70, a * 0.55 + b * 0.45 + stir * 0.05);
	ALBEDO = mix(c, vec3(0.75, 0.86, 0.86), shore * 0.5 + glints * 0.14) + vec3(0.20, 0.27, 0.30) * look;
	ROUGHNESS = 0.07;
	SPECULAR = 0.65;
	ALPHA = clamp(smoothstep(0.0, 0.10, deep) * mix(0.62, 0.93, smoothstep(0.0, 0.8, deep)) + shore * 0.3, 0.0, 1.0);
}
"""


class Flow:
	extends MeshInstance3D
	var run := 0.0
	var way := PackedVector3Array() ## its middle line
	var wide := 2.0
	var steep := 1.0
	var _shown := 0.0
	var _gone := 0.0
	var _due := 0.0
	var _foot := Vector3.ZERO
	var _out := Vector3.ZERO
	var long := 1.0
	var by_hand := false ## somebody else says how far it has come: set_head()

	func set_head(s: float) -> void:
		visible = s > 0.0
		(material_override as ShaderMaterial).set_shader_parameter("run", maxf(s, 0.0) / (long + 2.0))
		_shown = maxf(s, 0.0) / (long + 2.0)

	func _process(dt: float) -> void:
		if by_hand:
			return
		var m: ShaderMaterial = material_override
		if run > 0.02:
			if _gone > 0.0 and _shown < 0.02 or _gone >= 1.0:
				_gone = 0.0
				_shown = 0.0
			_shown = move_toward(_shown, run, dt * (9.0 if steep > 0.5 else 6.0) / maxf(long, 1.0))
			_gone = 0.0 if _gone < 0.05 else move_toward(_gone, 0.0, dt)
		elif _shown > 0.0:
			_gone = move_toward(_gone, 1.0, dt * (8.0 if steep > 0.5 else 5.0) / maxf(long, 1.0))
			if _gone >= 1.0:
				_shown = 0.0
		visible = _shown > 0.0
		m.set_shader_parameter("run", _shown)
		m.set_shader_parameter("gone", _gone)
		_due -= dt
		if steep > 0.5 and _due <= 0.0 and _shown * (long + 2.0) > long and _gone < 0.1 and is_inside_tree():
			_due = 0.12
			var b := SliceBits.of(get_parent())
			var at := global_position + _foot
			b.throw("puff", 3, at + Vector3(0, 0.1, 0) + _out * 0.4, {"dir": Vector3.UP + _out * 0.6, "spread": 55.0, "speed": [0.3, 1.1], "round": wide * 0.45, "high": 0.4, "fall": -0.15, "drag": 0.8, "life": [0.8, 1.6], "size": [0.25, 0.6], "colours": [Color(0.80, 0.87, 0.90, 0.5), Color(0.70, 0.79, 0.83, 0.5)]})
			b.throw("drop", 6, at + _out * 0.3, {"dir": Vector3.UP + _out * 0.5, "spread": 50.0, "speed": [1.2, 3.4], "round": wide * 0.4, "fall": 9.0, "life": [0.3, 0.6], "size": [0.02, 0.05], "colours": [Color(0.8, 0.91, 1.0)]})

	## Has its head come to the end?
	func there() -> bool:
		return _shown * (long + 2.0) > long and _gone < 0.5


class Pool:
	extends MeshInstance3D
	var level := 0.0
	var low := 0.0
	var high := 0.5

	func _process(_dt: float) -> void:
		visible = level > 0.02
		position.y = lerpf(low, high, smoothstep(0.0, 1.0, level))


static func _mat(code: String) -> ShaderMaterial:
	var m := SliceDownpour.mat(code)
	m.set_shader_parameter("noise", SliceArena._smoke())
	return m


## `pts`: its middle line in the world, from the lip down. `side`: across it.
static func flow(on: Node3D, pts: PackedVector3Array, side: Vector3, wide: float, falls: bool) -> Flow:
	var n := Flow.new()
	n.way = pts
	n.wide = wide
	n.steep = 1.0 if falls else 0.0
	var st := PackedVector3Array()
	var uv := PackedVector2Array()
	var col := PackedColorArray()
	var nor := PackedVector3Array()
	var ix := PackedInt32Array()
	const C := 8
	var ran := 0.0
	var out := side.cross(Vector3.UP).normalized()
	if out.dot(pts[-1] - pts[0]) < 0.0:
		out = -out
	for i in pts.size():
		if i > 0:
			ran += pts[i].distance_to(pts[i - 1])
		var across := side
		if not falls:
			var w := pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]
			across = Vector3(w.x, 0, w.z).normalized().cross(Vector3.UP)
		var broad := wide * (lerpf(0.72, 1.25, smoothstep(0.0, 6.0, ran)) if falls else 1.0 + 0.12 * sin(ran * 0.8))
		for j in C + 1:
			var x := float(j) / C
			var belly := (1.0 - pow(absf(x * 2.0 - 1.0), 2.0)) * 0.22 if falls else -0.03 * absf(x * 2.0 - 1.0)
			st.append(pts[i] - pts[0] + across * (x - 0.5) * broad + (out * belly if falls else Vector3.UP * belly))
			uv.append(Vector2(x, ran))
			nor.append((out * (0.75 if falls else 0.0) + Vector3.UP * (0.6 if falls else 1.0) + across * (x - 0.5) * (0.9 if falls else 0.1)).normalized())
			col.append(Color.WHITE)
			if i < pts.size() - 1 and j < C:
				var k := i * (C + 1) + j
				ix.append_array([k, k + 1, k + C + 1, k + 1, k + C + 2, k + C + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = st
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_NORMAL] = nor
	arr[Mesh.ARRAY_COLOR] = col
	arr[Mesh.ARRAY_INDEX] = ix
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	n.mesh = mesh
	n.long = maxf(ran, 0.5)
	n._foot = pts[-1] - pts[0]
	n._out = out
	n.material_override = _mat(FLOW)
	n.material_override.set_shader_parameter("long", n.long)
	n.material_override.set_shader_parameter("steep", n.steep)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("dressed", true)
	n.visible = false
	on.add_child(n)
	n.global_position = pts[0]
	return n


## Water that stands in a hollow: from `low` to `high` above the sea, r metres round.
static func pool(on: Node3D, at: Vector3, r: float, low: float, high: float) -> Pool:
	var n := Pool.new()
	var st := PackedVector3Array([Vector3.ZERO])
	var uv := PackedVector2Array([Vector2.ZERO])
	var ix := PackedInt32Array()
	for ring in 4:
		for i in 24:
			var a := TAU * i / 24.0
			st.append(Vector3(cos(a), 0, sin(a)) * r * (ring + 1) / 4.0)
			uv.append(Vector2(cos(a), sin(a)) * (ring + 1) / 4.0)
			var k := 1 + ring * 24 + i
			var l := 1 + ring * 24 + (i + 1) % 24
			if ring == 0:
				ix.append_array([0, k, l])
			else:
				ix.append_array([k - 24, k, l, k - 24, l, l - 24])
	n.mesh = SliceAim._mesh(st, uv, ix)
	n.low = low
	n.high = high
	n.material_override = _mat(STILL)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("dressed", true)
	on.add_child(n)
	n.global_position = Vector3(at.x, low, at.z)
	return n
