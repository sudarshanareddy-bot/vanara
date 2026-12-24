shader_type spatial;
render_mode cull_disabled;
// A silk cloth with a woven border of gold along its edges.
uniform vec3 cloth : source_color = vec3(0.6, 0.1, 0.05);

void fragment() {
	float side = min(UV.x, 1.0 - UV.x);
	float hem = max(step(side, 0.035), step(UV.y, 0.745));
	float dots = step(length(fract(vec2(UV.x * 26.0, UV.y * 17.0)) - 0.5), 0.12);
	ALBEDO = mix(mix(cloth, vec3(0.8, 0.5, 0.14), dots * 0.7), vec3(0.82, 0.52, 0.15), hem);
	METALLIC = max(hem, dots) * 0.5;
	ROUGHNESS = mix(0.62, 0.38, hem);
	BACKLIGHT = cloth * 0.25;
}
