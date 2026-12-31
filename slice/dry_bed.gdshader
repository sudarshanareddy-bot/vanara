shader_type spatial;
// The bed of a brook: river pebbles in the middle, cracked mud at the sides, wet as far as the water has run.
render_mode cull_disabled, shadows_disabled;
#include "res://slice/mood.gdshaderinc"
uniform sampler2D stones : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D stones_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D mud : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D mud_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D water_f : repeat_enable, filter_linear_mipmap;
uniform float wet = 0.0; // metres from the start
varying vec3 wp;
varying vec3 wn;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	TANGENT = normalize(cross(vec3(0.0, 0.001, 1.0), NORMAL));
	BINORMAL = cross(NORMAL, TANGENT);
}
void fragment() {
	vec2 p = abs(wn.y) > 0.6 ? wp.xz : vec2(UV.x * UV2.x, UV.y);
	float soft = texture(water_f, p * 0.11).b;
	float edge = min(UV.x, 1.0 - UV.x) * 2.0;
	float lies = smoothstep(0.30, 0.62, edge + (soft - 0.5) * 0.9);
	vec3 s = texture(stones, p * 0.62).rgb * vec3(0.60, 0.53, 0.45);
	vec3 m = texture(mud, p * 0.40).rgb * vec3(0.52, 0.42, 0.34);
	vec3 c = mix(m, s, lies);
	float damp = max(weather.y * 0.8, smoothstep(0.6, -0.4, UV.y - wet));
	ALBEDO = soaked(c, damp);
	NORMAL_MAP = mix(texture(mud_n, p * 0.40).rgb, texture(stones_n, p * 0.62).rgb, lies);
	NORMAL_MAP_DEPTH = 1.2;
	ROUGHNESS = mix(0.95, 0.35, damp);
	ALPHA = smoothstep(0.02, 0.30, edge + (soft - 0.5) * 0.35 + (dot(s, vec3(0.33)) - 0.35) * 0.3);
	ALPHA_SCISSOR_THRESHOLD = 0.5; // solid, or the water over it could not show it
}
