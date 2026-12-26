shader_type spatial;
render_mode cull_disabled;
#include "res://slice/mood.gdshaderinc"
// Carved temple stone with its own painted texture, darkened by rain and mossy
// where water sits. Always solid, like the ruins.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D patches : filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float age = 1.0; // how far moss and rain have got
uniform float plain = 0.0; // washed with lime plaster: how little of the stone still shows
uniform float made = 0.0; // 1 for our own pieces: corner colours carry shade (red) and gold leaf (green)
uniform float painted = 0.0; // 1: mud, lime and straw have their own colours at the corners
instance uniform float lit = 0.0; // the lamps behind the panes of our houses (blue of the corners)
varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	float grain = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	if (1.0 - smoothstep(0.7, 1.8, length(wp - CAMERA_POSITION_WORLD)) > grain) discard; // against the lens
	vec3 n = normalize(wn);
	vec3 c = texture(albedo_tex, UV).rgb;
	float daub = 0.72 + 0.75 * dot(c, vec3(0.33));
	c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))) * vec3(1.06, 1.0, 0.92), c, 0.5) * tint; // sun-greyed granite
	c = mix(c, tint * (0.27 + 0.08 * texture(patches, wp.xz * 0.11 + wp.y * 0.17).r), plain);
	float gilt = COLOR.g * made;
	c = mix(c, vec3(0.83, 0.55, 0.16) * (0.55 + 0.6 * dot(c, vec3(0.45))), gilt);
	c *= mix(1.0, COLOR.r, made);
	float pane = COLOR.b * made;
	c = mix(c, vec3(0.05, 0.035, 0.03), pane);
	if (painted > 0.5) c = COLOR.rgb * tint * daub;
	float m = texture(patches, wp.xz * 0.06 + wp.y * 0.05).r;
	float fine = texture(patches, vec2(wp.x + wp.z, wp.y) * 0.31).r;
	// rain runs down the faces in dark streaks
	float streak = texture(patches, vec2((wp.x - wp.z) * 0.35, wp.y * 0.03)).r;
	c *= mix(1.0, 0.55, age * (1.0 - gilt * 0.7) * smoothstep(0.45, 0.75, streak) * (1.0 - abs(n.y)));
	float green = age * smoothstep(0.42, 0.72, m * 0.75 + fine * 0.35 + max(n.y, 0.0) * 0.28 - 0.08);
	vec2 uv = abs(n.y) > 0.6 ? wp.xz : (abs(n.x) > abs(n.z) ? wp.zy : wp.xy);
	c = mix(c, texture(moss, uv * 0.5).rgb * vec3(0.34, 0.56, 0.2), green * 0.75 * (1.0 - gilt));
	// no stone is whiter than stone: in a golden evening the carving stays, and red stone is earth, not neon
	float top = max(c.r, max(c.g, c.b));
	float over = max(top - 0.22, 0.0);
	vec3 calm = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, 0.72) * (0.22 + over / (1.0 + over * 3.0)) / max(top, 0.22);
	c = mix(calm, c, gilt);
	ALBEDO = soaked(c, weather.y);
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = 1.0 - max(plain * 0.85, painted * 0.7);
	ROUGHNESS = mix(mix(0.93, 0.36, gilt), 0.38, weather.y * max(n.y, 0.35));
	METALLIC = gilt * 0.6;
	SPECULAR = 0.3;
	EMISSION = vec3(1.0, 0.46, 0.13) * (1.7 * pane * lit);
}
