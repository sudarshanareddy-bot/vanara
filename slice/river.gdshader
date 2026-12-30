shader_type spatial;
// Rivers and lakes: the flat sheet that lies over the whole land at one height (level.gd, _build_water).
render_mode cull_disabled;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/water.gdshaderinc"
uniform float silt = 0.0; // a river in flood: brown, and nobody sees the bottom
uniform vec2 current = vec2(0.10, 0.42); // metres a second
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 flow = current * (1.0 + 2.4 * silt);
	float soft = texture(water_f, wp.xz * 0.021 - flow * TIME * 0.004).b;
	vec2 s = waves_at(wp.xz, flow, TIME) * (0.30 + 0.35 * soft + 0.5 * silt) + rings(wp.xz, TIME, weather.x);
	float deep, path;
	vec3 seen = through(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, VERTEX, wp, s, TIME, deep, path);
	// the edge breathes; froth gathers on it and round whatever stands in the current
	float lap = 0.10 + 0.05 * sin(TIME * 0.9 + wp.x * 0.6 + wp.z * 0.45);
	float edge = 1.0 - smoothstep(0.0, lap + 0.22, deep);
	float drift = smoothstep(0.62, 0.95, texture(water_f, vec2(wp.x * 0.05, wp.z * 0.013) - flow * TIME * 0.013).b);
	float white = lace(wp.xz, flow, TIME, clamp(edge * edge * 0.62 + drift * mix(0.13, 0.42, silt), 0.0, 0.9));
	white *= smoothstep(0.0, 0.03, deep) * mix(0.85, 0.6, silt);
	seen *= mix(1.0, 0.0, silt * smoothstep(0.0, 0.35, deep));
	NORMAL = normalize((VIEW_MATRIX * vec4(-s.x, 1.0, -s.y, 0.0)).xyz);
	ALBEDO = mix(own(path) * mix(0.85 + 0.3 * soft, 0.55 + 0.9 * soft, silt), foam_white(wp.xz) * mix(vec3(1.0), vec3(0.66, 0.50, 0.34), silt), white);
	EMISSION = seen * (1.0 - white * 0.9);
	ROUGHNESS = mix(0.06, 0.8, white);
	SPECULAR = mix(0.5, 0.2, white);
}
