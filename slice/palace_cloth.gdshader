shader_type spatial;
render_mode cull_disabled;
// Heavy cloth hung in folds between two columns, gathered at both sides, with a gold hem.
uniform vec3 dye : source_color = vec3(0.45, 0.04, 0.05);
uniform float whole = 0.0; // 1: one whole sheet down to the floor

float drop(float u) { // how far down it hangs: low at the sides, high in the middle
	return whole > 0.5 ? 1.0 : 0.42 + 0.58 * pow(abs(u * 2.0 - 1.0), 1.7);
}

void vertex() {
	float fold = sin(UV.x * 62.0 + sin(UV.y * 5.0)) * 0.09;
	VERTEX.x += fold * (0.4 + UV.y) + sin(TIME * 0.8 + UV.x * 5.0) * 0.05 * UV.y;
	NORMAL = normalize(vec3(1.0, 0.0, -cos(UV.x * 62.0 + sin(UV.y * 5.0)) * 0.9));
}

void fragment() {
	float end = drop(UV.x) - UV.y;
	if (end < 0.0) {
		discard;
	}
	bool hem = end < 0.035 || (end > 0.05 && end < 0.06);
	float dots = step(length(fract(vec2(UV.x * 9.0, UV.y * 12.0)) - 0.5), 0.1);
	vec3 gold = vec3(0.6, 0.28, 0.04);
	ALBEDO = hem ? gold : mix(dye * (0.75 + 0.35 * sin(UV.x * 62.0)), gold * 0.8, dots * 0.8);
	METALLIC = hem ? 0.7 : 0.0;
	ROUGHNESS = hem ? 0.4 : 0.8;
	BACKLIGHT = dye * 0.3;
}
