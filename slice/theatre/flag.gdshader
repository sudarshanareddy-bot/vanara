shader_type spatial;
render_mode cull_disabled;
// A long pennant in the wind; it hangs from the edge nearest +z.
uniform vec3 cloth : source_color = vec3(0.5, 0.05, 0.05);
uniform vec3 hem : source_color = vec3(0.9, 0.7, 0.3);

void vertex() {
	float k = 1.0 - UV.x;
	float w = sin(k * 7.0 - TIME * 7.0) * 0.16 * k + sin(k * 13.0 - TIME * 11.0) * 0.05 * k;
	VERTEX.x += w;
	VERTEX.y *= 1.0 - 0.75 * k;
	VERTEX.y -= 0.18 * k * k;
	NORMAL = normalize(NORMAL + vec3(0.0, 0.0, cos(k * 7.0 - TIME * 7.0) * 0.8 * k));
}

void fragment() {
	float edge = step(0.86, abs(UV.y - 0.5) * 2.0);
	ALBEDO = mix(cloth, hem, edge);
	ROUGHNESS = 0.85;
	BACKLIGHT = cloth * 0.4;
}
