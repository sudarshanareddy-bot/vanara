shader_type spatial;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/granite.gdshaderinc"
// The blocks along the bridge: the granite of the land, each a little different,
// dark and wet as far up as the waves run, green at the waterline.
uniform sampler2D mask : repeat_enable, filter_linear_mipmap;
uniform vec3 slab : source_color = vec3(0.44, 0.42, 0.38);
uniform float tide = 0.0;
varying vec3 wp;
varying vec3 wn;
varying float one;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * (NORMAL / vec3(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), dot(MODEL_MATRIX[1].xyz, MODEL_MATRIX[1].xyz), dot(MODEL_MATRIX[2].xyz, MODEL_MATRIX[2].xyz))));
	NORMAL = normalize(inverse(mat3(MODEL_MATRIX)) * wn);
	one = fract(sin(dot(MODEL_MATRIX[3].xz, vec2(12.99, 78.23))) * 43758.5);
}
void fragment() {
	float moss;
	vec3 rock = granite(wp + one * 7.0, normalize(wn), mask, moss);
	vec3 c = mix(rock, slab * (0.5 + 1.1 * dot(rock, vec3(0.6))), 0.6) * mix(0.8, 1.15, one);
	float wet = 1.0 - smoothstep(0.1, 0.9, wp.y - tide + (texture(mask, wp.xz * 0.2).r - 0.5) * 0.8);
	c = mix(c, c * vec3(0.42, 0.46, 0.44), wet);
	c = mix(c, vec3(0.05, 0.085, 0.03), 0.6 * (1.0 - smoothstep(-0.1, 0.35, abs(wp.y - tide))) * smoothstep(0.35, 0.6, texture(mask, wp.zx * 0.4).r));
	ALBEDO = soaked(c, weather.y * 0.7);
	ROUGHNESS = mix(0.9, 0.35, max(wet, weather.y * 0.6));
	SPECULAR = 0.4;
}
