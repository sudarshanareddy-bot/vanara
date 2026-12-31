shader_type spatial;
// The floor of the sea where it has opened: sand in long ripples, wet and shining, water still standing in the troughs,
// light that falls through the walls. UV.x: across, 0 to 1; UV.y: metres along the road.
render_mode cull_disabled, shadows_disabled;
#include "res://slice/mood.gdshaderinc"
uniform sampler2D water_f : repeat_enable, filter_linear_mipmap;
uniform sampler2D stones : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float age = 0.0; // seconds since it opened: it drains
uniform float t = 0.0;
varying vec3 wp;
varying vec3 wn;
float ripple(vec2 p) {
	float bend = texture(water_f, p * 0.035).b * 5.0 + texture(water_f, p * 0.11).b * 1.6;
	float s = sin(p.x * 4.6 + p.y * 10.8 + bend * 3.2);
	return 0.5 + 0.5 * s - 0.18 * sin(2.0 * (p.x * 4.6 + p.y * 10.8 + bend * 3.2) + 0.9);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}
void fragment() {
	vec2 p = wp.xz;
	float h = ripple(p);
	vec2 e = vec2(0.03, 0.0);
	float calm = 1.0 - smoothstep(12.0, 34.0, length(VERTEX));
	vec2 g = vec2(ripple(p + e.xy) - h, ripple(p + e.yx) - h) / 0.03 * 0.055 * calm;
	float patch_ = texture(water_f, p * 0.045 + 0.3).b;
	float stony = smoothstep(0.60, 0.72, texture(water_f, p * 0.07 + 0.61).b);
	vec3 sand = mix(vec3(0.42, 0.335, 0.225), vec3(0.60, 0.50, 0.345), smoothstep(0.1, 0.95, h * 0.75 + patch_ * 0.4));
	sand *= 0.9 + 0.2 * texture(water_f, p * 1.7).r;
	vec3 c = mix(sand, texture(stones, p * 0.55).rgb * vec3(0.80, 0.82, 0.74), stony * 0.8);
	float level_ = mix(0.75, 0.30, smoothstep(0.0, 7.0, age)) + (patch_ - 0.5) * 0.7;
	float pool = (1.0 - smoothstep(level_ - 0.10, level_ + 0.04, h)) * (1.0 - stony * 0.6);
	c = mix(c * 0.66, vec3(0.035, 0.115, 0.115) + c * 0.20, pool * 0.75);
	// the net of light under water, faint on wet sand
	float a = texture(water_f, p * 0.17 + vec2(t * 0.021, -t * 0.016)).r;
	float b = texture(water_f, p * 0.21 + vec2(-t * 0.018, t * 0.023)).r;
	float net = smoothstep(0.075, 0.0, abs(a - b));
	float edge = abs(UV.x - 0.5) * 2.0;
	c += vec3(0.10, 0.19, 0.17) * net * (0.25 + 0.75 * edge) * 0.55;
	ALBEDO = c;
	vec3 n = normalize(wn + vec3(-g.x, 0.0, -g.y) * (1.0 - pool));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ROUGHNESS = mix(0.50, 0.10, pool);
	SPECULAR = mix(0.35, 0.6, pool);
	ALPHA = smoothstep(0.0, 0.10, 1.0 - edge) * smoothstep(0.0, 2.5, UV.y);
}
