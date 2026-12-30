class_name SliceOmSign
extends Node3D
## The golden Om over his head while he meditates: carved gold, as large as his
## chest, with a soft light that breathes and falls on him, the ground, the
## leaves and the stones around. It always faces the camera, so it is never
## seen mirrored; it is never laid on the ground. Drawn by tools/make_om.py.

const SIZE := 1.1 ## metres across the whole picture; the letter itself fills about two thirds of it
const BRIGHT := 3.4
const DAY := 0.16 ## how much of the light is left under the sun
const SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform sampler2D gold : source_color, filter_linear_mipmap;
uniform sampler2D halo : filter_linear;
uniform float show = 0.0; // 0: not there, 1: there
uniform float full = 0.0; // how full the lotus is
void vertex() { // upright and towards the camera: the right of the letter is always the camera's right
	vec3 side = normalize(INV_VIEW_MATRIX[0].xyz);
	vec3 up = normalize(INV_VIEW_MATRIX[1].xyz);
	vec3 at = MODEL_MATRIX[3].xyz;
	float grow = mix(0.82, 1.0, show);
	vec3 w = at + (side * VERTEX.x + up * VERTEX.y) * grow;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
}
void fragment() {
	vec4 g = texture(gold, UV);
	float h = texture(halo, UV).r;
	float breath = 0.5 + 0.5 * sin(TIME * 1.5);
	float warm = mix(0.55, 1.0, full) * (0.86 + 0.14 * breath);
	vec3 light = vec3(1.0, 0.55, 0.12) * (0.9 + 0.5 * full);
	float around = h * mix(0.42, 0.85, full) * (0.8 + 0.2 * breath);
	vec3 metal = g.rgb * (1.0 + 0.55 * full * (0.8 + 0.2 * breath)) + vec3(0.10, 0.05, 0.0) * warm * g.r;
	ALBEDO = mix(light, metal, g.a);
	ALPHA = max(g.a, around) * show;
}
"""

static var _shader: Shader

var mat: ShaderMaterial
var light: OmniLight3D
var shown := 0.0
var _t := 0.0


func _ready() -> void:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER
	mat = ShaderMaterial.new()
	mat.shader = _shader
	mat.set_shader_parameter("gold", load("res://slice/assets/om/om.png"))
	mat.set_shader_parameter("halo", load("res://slice/assets/om/om_halo.png"))
	mat.render_priority = 4
	var q := QuadMesh.new()
	q.size = Vector2(SIZE, SIZE)
	var m := MeshInstance3D.new()
	m.name = "Sign"
	m.mesh = q
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin = 1.0
	add_child(m)
	light = OmniLight3D.new()
	light.light_color = Color(1.0, 0.74, 0.36)
	light.omni_range = 9.5
	light.omni_attenuation = 0.9
	light.light_energy = 0.0
	light.position = Vector3(0, -0.1, 0)
	add_child(light)
	visible = false


## Every frame. dark: 0 in full daylight, 1 at night or in a cave; by day the light is only a breath, or it would bleach the grass. on: he sits; full: 0 to 1, how full the lotus is; over: the crown of his head.
func tick(dt: float, on: bool, full: float, over: Vector3, dark := 1.0) -> void:
	shown = move_toward(shown, 1.0 if on else 0.0, dt / (0.9 if on else 0.6))
	visible = shown > 0.0
	if not visible:
		return
	_t += dt
	if on:
		global_position = over + Vector3(0, 0.04 + SIZE * 0.30 + sin(_t * 0.9) * 0.018, 0)
	mat.set_shader_parameter("show", shown)
	mat.set_shader_parameter("full", full)
	light.light_energy = shown * BRIGHT * lerpf(DAY, 1.0, dark) * (1.1 + 2.6 * full) * (0.9 + 0.1 * sin(_t * 1.5))
