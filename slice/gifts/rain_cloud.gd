class_name SliceRainCloud
extends Node3D
## Varuna's cloud: a real cloud with a dark belly that hangs over one place and
## rain that falls from it in slanting curtains. Move the node and all of it goes along.
## It is drawn thin where Angada stands behind it. end() lets it rain out.

const CLOUD := """
shader_type spatial;
render_mode cull_disabled, shadows_disabled, specular_disabled, depth_draw_never, skip_vertex_transform;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float r = 3.5;
uniform float much = 0.0;
varying vec4 q;
varying float low;
void vertex() { // one card a lump, turned to the eye
	q = INSTANCE_CUSTOM;
	vec3 at = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	at.x += sin(TIME * 0.5 + q.x * 6.28) * 0.12 * r;
	float s = length(MODEL_MATRIX[0].xyz) * mix(0.4, 1.0, much);
	vec4 c = VIEW_MATRIX * vec4(at, 1.0);
	c.xy += VERTEX.xy * s;
	low = VERTEX.y;
	VERTEX = c.xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float a = texture(noise, p * 0.16 + q.xy * 5.0 + TIME * 0.012).r;
	float b = texture(noise, p * 0.40 + q.yx * 7.0 - TIME * 0.02).r;
	float body = (1.0 - length(p)) * 1.3 + (a - 0.5) * 1.6 + (b - 0.5) * 0.7 - 0.12;
	float crown = clamp(0.45 - p.y * 0.55 + (a - 0.5) * 1.1, 0.0, 1.0);
	ALBEDO = mix(vec3(0.10, 0.13, 0.18), vec3(0.62, 0.70, 0.78), crown * crown);
	EMISSION = ALBEDO * 0.18;
	ROUGHNESS = 1.0;
	ALPHA = smoothstep(0.0, 0.45, body) * smoothstep(1.0, 0.8, length(p)) * much * 0.62;
}
"""

var lv: SliceLevel
var r := 3.5
var high := 6.2
var heavy := 1.0
var secs := INF ## it rains out by itself after so long
var t := 0.0
var _much := 0.0
var _over := false
var _drop := 0.0
var _rain: ShaderMaterial
var _cloud: ShaderMaterial


func _ready() -> void:
	_rain = SliceDownpour.mat(SliceDownpour.FALL)
	_rain.set_shader_parameter("r", r)
	_rain.set_shader_parameter("high", high)
	var many := int(clampf(34.0 * r * r * heavy, 200, 1400))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = many
	for i in many:
		mm.set_instance_transform(i, Transform3D())
		mm.set_instance_custom_data(i, Color(randf(), randf(), randf(), randf()))
	var fall := MultiMeshInstance3D.new()
	fall.multimesh = mm
	fall.material_override = _rain
	fall.custom_aabb = AABB(Vector3(-r, -3, -r), Vector3(r * 2, high + 4, r * 2))
	fall.set_meta("dressed", true)
	add_child(fall)
	_cloud = SliceDownpour.mat(CLOUD)
	_cloud.set_shader_parameter("noise", SliceArena._smoke())
	_cloud.set_shader_parameter("r", r)
	var lumps := MultiMesh.new()
	lumps.transform_format = MultiMesh.TRANSFORM_3D
	lumps.use_custom_data = true
	lumps.mesh = QuadMesh.new()
	lumps.instance_count = 16
	for i in 16:
		var a := i * 2.4
		var far := r * 0.95 * sqrt(i / 16.0)
		var s := r * randf_range(0.75, 1.15) * (1.15 - 0.4 * far / r)
		lumps.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3(cos(a) * far, high + 0.4 + (0.5 - far / r * 0.5) * r * 0.3 + randf_range(-0.2, 0.2), sin(a) * far)))
		lumps.set_instance_custom_data(i, Color(randf(), randf(), randf(), randf()))
	var o := MultiMeshInstance3D.new()
	o.multimesh = lumps
	o.material_override = _cloud
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.custom_aabb = AABB(Vector3(-r * 2, high - r, -r * 2), Vector3(r * 4, r * 3, r * 4))
	o.set_meta("dressed", true)
	add_child(o)


func end() -> void:
	_over = true


func _process(dt: float) -> void:
	t += dt
	if t > secs:
		_over = true
	_much = move_toward(_much, 0.0 if _over else 1.0, dt / (0.9 if _over else 0.45))
	_cloud.set_shader_parameter("much", smoothstep(0.0, 1.0, _much))
	_rain.set_shader_parameter("much", smoothstep(0.55, 1.0, _much) * minf(heavy, 1.0))
	if _over and _much <= 0.0:
		queue_free()
		return
	_drop -= dt
	if _drop > 0.0 or _much < 0.7:
		return
	_drop = 0.07
	var b := SliceBits.of(lv)
	for i in int(1 + 2 * heavy):
		var a := randf() * TAU
		var p := global_position + Vector3(cos(a), 0, sin(a)) * r * 0.95 * sqrt(randf())
		p.y = lv.height_at(p.x, p.z)
		if p.y < SliceCountry.WATER:
			p.y = SliceCountry.WATER
			b.ripple(p + Vector3(0, 0.03, 0), randf_range(0.3, 0.6), 0.6)
		b.throw("drop", 3, p + Vector3(0, 0.05, 0), {"spread": 48.0, "speed": [0.8, 2.2], "fall": 9.0, "life": [0.18, 0.4], "size": [0.018, 0.04], "colours": [Color(0.80, 0.92, 1.0)]})
