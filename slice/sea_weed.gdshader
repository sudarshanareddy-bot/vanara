shader_type spatial;
// Weed and sea fans. UV.y: 0 at the root, 1 at the tip. It leans over and drips where the water has gone.
render_mode cull_disabled;
uniform float t = 0.0;
varying float tip;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	tip = UV.y;
	float k = UV.y * UV.y;
	float s = sin(t * 1.1 + o.x * 1.7 + o.z * 2.3 + UV.y * 2.0);
	VERTEX.x += k * (0.16 * s + 0.10) * UV2.x;
	VERTEX.z += k * 0.11 * cos(t * 0.8 + o.x * 2.1) * UV2.x;
}
void fragment() {
	ALBEDO = COLOR.rgb * mix(0.55, 1.15, tip);
	ROUGHNESS = 0.38;
	SPECULAR = 0.45;
	BACKLIGHT = COLOR.rgb * 0.35;
}
