shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform float sway = 0.06;
void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	float h = max(VERTEX.y - 0.2, 0.0);
	float w = sin(TIME * 1.1 + at.x * 0.7 + at.z * 0.5) + 0.4 * sin(TIME * 2.7 + at.x + VERTEX.x * 1.3);
	VERTEX.xz += vec2(0.8, 0.5) * w * sway * min(h * h * 0.03 + h * 0.06, 2.0);
	COLOR.rgb = pow(COLOR.rgb, vec3(2.2));
}
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.9;
	BACKLIGHT = COLOR.rgb * 0.5;
}
