class_name SliceLampLights
extends RefCounted
## Many small flames in one picture call: each a point of fire with its glow, turned to the camera, lit at its own second.
##   var l := SliceLampLights.new(); l.add(place, size, second, kind); add_child(l.node()); l.gone(seconds)
## Used by lamps_answer.gd (a whole country of lamps) and home_things.gd (the lamps of the dinner).

const LAMP := 0.0
const FLOATS := 1.0 ## on water: it drifts a little, and its light lies in the water below it
const GREAT := 2.0
const CODE := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
uniform float gone = 100000.0; // seconds since the first one was lit
uniform float least = 0.0; // no smaller than this, measured from the eye: a lamp far away is still a spark
varying flat vec4 q; // second, luck, kind, -
varying float lit;
void vertex() {
	q = INSTANCE_CUSTOM;
	float since = gone - q.x;
	lit = smoothstep(0.0, 1.1, since) * (1.0 + 0.9 * exp(-2.5 * (since - 1.0) * (since - 1.0)));
	lit *= 0.88 + 0.12 * sin(TIME * (4.0 + 5.0 * q.y) + q.y * 61.0);
	vec3 at = MODEL_MATRIX[3].xyz;
	if (q.z > 0.5 && q.z < 1.5) {
		at.xz += vec2(sin(TIME * 0.11 + q.y * 40.0), cos(TIME * 0.09 + q.y * 23.0)) * 1.6;
	}
	vec3 v = (VIEW_MATRIX * vec4(at, 1.0)).xyz;
	float far = length(v);
	float s = max(length(MODEL_MATRIX[0].xyz), far * least * (0.6 + 0.8 * q.y)) * step(0.01, lit);
	v.xy += VERTEX.xy * s;
	v *= 1.0 - 0.035 * smoothstep(20.0, 90.0, far); // the crowns just before it do not put it out
	POSITION = PROJECTION_MATRIX * vec4(v, 1.0);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0; // y down
	float water = step(0.5, q.z) * step(q.z, 1.5);
	float r = length(p);
	float edge = max(1.0 - r, 0.0);
	float heart = exp(-r * r * 150.0);
	float glow = 0.30 * edge * edge * edge + 0.55 * exp(-r * r * 22.0) * edge;
	float broken = 0.55 + 0.45 * sin(p.y * 34.0 - TIME * 2.3 + q.y * 30.0);
	float streak = water * exp(-p.x * p.x * 130.0) * smoothstep(0.02, 0.12, p.y) * max(1.0 - p.y, 0.0) * broken * 0.8;
	ALBEDO = (COLOR.rgb * (glow + streak) + vec3(1.0, 0.80, 0.48) * heart * 2.2) * lit;
	ALPHA = 1.0;
}
"""
static var _shader: Shader
static var _quad: QuadMesh

var _at: Array[Transform3D] = []
var _data: Array[Color] = []
var _cols: Array[Color] = []
var _mat := ShaderMaterial.new()
var _rng := RandomNumberGenerator.new()


func _init(least := 0.0) -> void:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = CODE
		_quad = QuadMesh.new()
		_quad.size = Vector2.ONE * 2.0
	_mat.shader = _shader
	_mat.render_priority = 5 # after the water they float on
	_mat.set_shader_parameter("least", least)
	_rng.seed = 77


## size: how far the glow reaches, in metres.
func add(at: Vector3, size: float, second := 0.0, kind := LAMP, bright := 1.0) -> void:
	_at.append(Transform3D(Basis().scaled(Vector3.ONE * size), at))
	_data.append(Color(second, _rng.randf(), kind, 0.0))
	_cols.append(Color(1.0, _rng.randf_range(0.36, 0.50), _rng.randf_range(0.07, 0.15)) * bright)


func many() -> int:
	return _at.size()


func gone(seconds: float) -> void:
	_mat.set_shader_parameter("gone", seconds)


func node() -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = _quad
	mm.instance_count = _at.size()
	var box := AABB(_at[0].origin if not _at.is_empty() else Vector3.ZERO, Vector3.ZERO)
	for i in _at.size():
		mm.set_instance_transform(i, _at[i])
		mm.set_instance_custom_data(i, _data[i])
		mm.set_instance_color(i, _cols[i])
		box = box.expand(_at[i].origin)
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = _mat
	n.custom_aabb = box.grow(12.0)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
