class_name SliceTwinStar
extends MeshInstance3D
## Two golden stars over the head of whoever is Angada just now, while the
## Ashvins' power is his. The ring round them is the time the other one has left.

const CODE := """
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never, depth_test_disabled;
uniform float left = -1.0;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
float star(vec2 p, float r) {
	p = abs(p) / r;
	return smoothstep(1.0, 0.86, pow(p.x, 0.55) + pow(p.y, 0.55));
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float beat = 0.94 + 0.06 * sin(TIME * 3.0);
	float s = max(star(p - vec2(-0.13, 0.05), 0.52 * beat), star(p - vec2(0.24, -0.16), 0.34 / beat));
	float edge = max(star(p - vec2(-0.13, 0.05), 0.62 * beat), star(p - vec2(0.24, -0.16), 0.43 / beat));
	float r = length(p);
	float a = atan(p.x, -p.y) / 6.28318;
	a = a < 0.0 ? a + 1.0 : a;
	float band = smoothstep(0.05, 0.025, abs(r - 0.82));
	float dark = smoothstep(0.10, 0.075, abs(r - 0.82));
	float has = left >= 0.0 ? 1.0 : 0.0;
	float on = a < left ? 1.0 : 0.0;
	float hurry = left < 0.25 ? 0.6 + 0.4 * sin(TIME * 14.0) : 1.0;
	vec3 ring = mix(vec3(0.35, 0.28, 0.18), left < 0.25 ? vec3(1.6, 0.45, 0.15) : vec3(1.5, 1.05, 0.35), on * hurry);
	vec3 c = mix(vec3(0.10, 0.06, 0.02), vec3(1.7, 1.25, 0.5), s);
	ALBEDO = mix(c, ring, band * has * (1.0 - edge));
	ALPHA = max(edge * 0.95, max(band, dark * 0.75) * has);
}
"""

static var _shader: Shader


func _init() -> void:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = CODE
	var q := QuadMesh.new()
	q.size = Vector2(0.85, 0.85)
	mesh = q
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.render_priority = 5
	material_override = m
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	set_meta("dressed", true)


func left(k: float) -> void:
	material_override.set_shader_parameter("left", k)
