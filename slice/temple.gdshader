shader_type spatial;
render_mode cull_disabled;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/veil_window.gdshaderinc"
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
uniform float house = 0.0; // 1: limed walls, red earth and tiles where the blue of the corners says so, carved timber for half gold
uniform float leaf = 1.0; // how much of the half gold is gold leaf; the rest is timber
uniform vec3 trim = vec3(1.0); // the stone of a house: foot, pillars, eaves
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
	if (veil_open(wp, FRAGCOORD.xy)) discard; // and nothing built hides him (veil.gd)
	vec3 n = normalize(wn);
	vec3 c = texture(albedo_tex, UV).rgb;
	float daub = 0.72 + 0.75 * dot(c, vec3(0.33));
	c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))) * vec3(1.06, 1.0, 0.92), c, 0.5) * tint; // sun-greyed granite
	float code = COLOR.b * house;
	float limed = step(0.4, code) * step(code, 0.6);
	float earth = step(0.15, code) * step(code, 0.4);
	float tiles = step(0.6, code) * step(code, 0.85);
	float bare = plain * (1.0 - house) + limed * plain;
	vec3 cut = c / max(tint, vec3(0.01));
	c = mix(c, mix(cut, vec3(0.33, 0.315, 0.285), 0.55 * plain) * trim, house * (1.0 - limed)); // dressed stone, evener than a boulder
	c = mix(c, tint * (0.27 + 0.08 * texture(patches, wp.xz * 0.11 + wp.y * 0.17).r), bare);
	if (house > 0.5) {
		float worn = texture(patches, vec2(wp.x + wp.z, wp.y * 1.3) * 0.23).r;
		float cloud = texture(patches, vec2(wp.x - wp.z, wp.y) * 0.07 + 0.4).r;
		// limewash: brushed on in coats, thin where hands and rain have been, the stone coming through
		c = mix(c, c * (0.80 + 0.34 * cloud), limed);
		c = mix(c, trim * (0.20 + 0.32 * dot(texture(albedo_tex, UV).rgb, vec3(0.33))), limed * smoothstep(0.60, 0.68, worn * 0.8 + cloud * 0.25) * 0.75);
		// red earth, and on it a white border of rice paste
		vec3 red = mix(vec3(0.25, 0.062, 0.03), vec3(0.36, 0.105, 0.05), cloud) * (0.8 + 0.4 * worn) * mix(vec3(1.0), trim, 1.0 - plain);
		float along = fract(UV.x * 17.0) - 0.5; // small rice-paste petals side by side
		float soft = clamp(fwidth(UV.x) * 17.0, 0.02, 1.0);
		float petal = 1.0 - smoothstep(0.24, 0.24 + soft, abs(along));
		red = mix(red, tint * 0.27, step(0.27, code) * mix(petal, 0.5, smoothstep(0.3, 0.8, soft)) * 0.85 * plain);
		c = mix(c, red, earth);
		vec2 t = fract(UV * 6.5) - 0.5;
		float joint = smoothstep(0.44, 0.49, max(abs(t.x), abs(t.y)));
		c = mix(c, mix(vec3(0.30, 0.13, 0.07), vec3(0.38, 0.20, 0.12), texture(patches, floor(UV * 6.5) * 0.37).r) * (0.75 + 0.4 * worn) * (1.0 - 0.45 * joint) * mix(trim, vec3(1.0), plain), tiles);
	}
	float half_gold = house * step(0.15, COLOR.g) * step(COLOR.g, 0.85);
	float gilt = COLOR.g * made;
	gilt = mix(gilt, leaf, half_gold);
	c = mix(c, vec3(0.115, 0.052, 0.024) * (0.55 + 1.0 * dot(c, vec3(0.6))), half_gold * (1.0 - leaf));
	c = mix(c, vec3(0.83, 0.55, 0.16) * (0.55 + 0.6 * dot(c, vec3(0.45))), gilt);
	c *= mix(1.0, COLOR.r, made);
	float pane = COLOR.b * made * mix(1.0, step(0.85, COLOR.b), house);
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
	NORMAL_MAP_DEPTH = 1.0 - max(bare * 0.7, painted * 0.7);
	ROUGHNESS = mix(mix(0.93, 0.36, gilt), 0.38, weather.y * max(n.y, 0.35));
	METALLIC = gilt * 0.6;
	SPECULAR = 0.3;
	EMISSION = vec3(1.0, 0.46, 0.13) * (1.7 * pane * lit);
}
