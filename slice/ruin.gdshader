shader_type spatial;
render_mode cull_disabled;
#include "res://slice/mood.gdshaderinc"
// Old temple stone, painted on from three sides, mossy on top. Always
// solid: the camera rises to look over it.
uniform sampler2D wall : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D patches : filter_linear_mipmap, repeat_enable;
varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	TANGENT = abs(NORMAL.x) > 0.6 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	BINORMAL = cross(NORMAL, TANGENT);
}

void fragment() {
	float grain = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	if (1.0 - smoothstep(0.7, 1.8, length(wp - CAMERA_POSITION_WORLD)) > grain) discard; // against the lens
	vec3 n = normalize(wn);
	vec2 uv = abs(n.y) > 0.6 ? wp.xz : (abs(n.x) > abs(n.z) ? wp.zy * vec2(1.0, -1.0) : wp.xy * vec2(1.0, -1.0));
	uv *= 0.42;
	vec3 c = texture(wall, uv).rgb * vec3(2.5, 2.3, 1.95);
	float m = texture(patches, wp.xz * 0.05 + wp.y * 0.03).r;
	float green = smoothstep(0.35, 0.75, m + max(n.y, 0.0) * 0.35);
	c = mix(c, texture(moss, uv * 1.3).rgb * vec3(0.85, 1.05, 0.6), green * 0.75);
	ALBEDO = soaked(c, weather.y);
	NORMAL_MAP = texture(wall_n, uv).rgb;
	NORMAL_MAP_DEPTH = 0.8;
	ROUGHNESS = mix(0.92, 0.38, weather.y * max(n.y, 0.35));
}
