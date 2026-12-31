shader_type spatial;
// Carved Indian stone: photographed masonry or smooth stone, and over it the bands of the carved sheet
// (tools/look/carve_sheet.py). Meshes: slice/carver.gd. UV: place on the carved sheet. UV2.x: 1 = a wall of laid blocks.
// COLOR: red shade in corners, green gold leaf, blue painted plaster (red ochre), alpha 0..1 where a hole of a lattice may be cut.
#include "res://slice/mood.gdshaderinc"
#include "res://slice/veil_window.gdshaderinc"
uniform sampler2D carved_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D carved_h : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D soft : filter_linear_mipmap, repeat_enable;
uniform vec3 tint = vec3(1.0);
uniform vec3 deep_tint = vec3(0.55, 0.42, 0.34); // what gathers in the hollows of the carving
uniform float age = 0.6;
uniform float polish = 0.0;
uniform float mossy = 1.0; // 0: nothing grows on it
uniform vec3 leaf = vec3(0.86, 0.55, 0.17); // the metal: gold, or the brown of bronze
uniform vec3 glow = vec3(0.0); // a light in it (puzzle pieces that have been touched)
uniform vec3 paint = vec3(0.36, 0.085, 0.045);
varying vec3 wp;
varying vec3 wn;
varying vec3 wt;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	wt = normalize(mat3(MODEL_MATRIX) * TANGENT.xyz);
}

vec3 bump(sampler2D t, vec2 uv) { return texture(t, uv).xyz * 2.0 - 1.0; }

void fragment() {
	float grain = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	if (1.0 - smoothstep(0.7, 1.8, length(wp - CAMERA_POSITION_WORLD)) > grain) discard; // against the lens
	if (veil_open(wp, FRAGCOORD.xy)) discard; // and nothing built hides him (veil.gd)
	vec3 n = normalize(wn);
	vec3 t = normalize(wt - n * dot(wt, n));
	vec3 b = cross(t, n); // downwards on the sheet
	vec3 cut = texture(carved_h, UV).rgb;
	if (cut.b * COLOR.a > 0.5) discard;
	vec3 cn = bump(carved_n, UV);
	float near = 1.0 - smoothstep(18.0, 45.0, length(wp - CAMERA_POSITION_WORLD));
	// the stone itself lies on it from the side the face looks to
	vec3 w = pow(abs(n), vec3(6.0));
	w /= w.x + w.y + w.z;
	vec2 px = wp.zy * vec2(1.0, -1.0);
	vec2 pz = wp.xy * vec2(1.0, -1.0);
	const float W = 0.27;
	const float S = 0.45;
	vec3 ca, cb;
	if (UV2.x > 0.5) {
		ca = texture(wall_a, px * W).rgb * w.x + texture(wall_a, wp.xz * W).rgb * w.y + texture(wall_a, pz * W).rgb * w.z;
		cb = bump(wall_n, px * W) * w.x + bump(wall_n, wp.xz * W) * w.y + bump(wall_n, pz * W) * w.z;
	} else {
		ca = texture(stone_a, px * S).rgb * w.x + texture(stone_a, wp.xz * S).rgb * w.y + texture(stone_a, pz * S).rgb * w.z;
		cb = bump(stone_n, px * S) * w.x + bump(stone_n, wp.xz * S) * w.y + bump(stone_n, pz * S) * w.z;
	}
	float lum = dot(ca, vec3(0.33));
	float wide = texture(soft, wp.xz * 0.023 + wp.y * 0.031).b;
	float patchy = texture(soft, vec2(wp.x - wp.z, wp.y) * 0.13).b;
	vec3 c = mix(vec3(lum), ca, 0.55) * tint * mix(0.86, 1.14, wide);
	// painted plaster that has come off in places
	float kept = COLOR.b * smoothstep(0.30, 0.42, patchy + (lum - 0.4) * 0.5);
	c = mix(c, paint * (0.7 + 0.8 * lum), kept * 0.85);
	float hollow = cut.r * COLOR.r;
	c *= mix(deep_tint * 0.55, vec3(1.0), smoothstep(0.30, 0.95, hollow));
	c *= mix(1.0, 1.16, smoothstep(0.35, 0.8, cut.g)); // hands have made the high places bright
	// rain has run down the faces
	float run = texture(soft, vec2((wp.x + wp.z) * 0.19, wp.y * 0.016)).b;
	c *= mix(1.0, 0.62, age * (1.0 - COLOR.g) * smoothstep(0.55, 0.9, run) * (1.0 - abs(n.y)));
	float gilt = COLOR.g * smoothstep(0.10, 0.3, hollow);
	c = mix(c, leaf * (0.62 + 0.5 * lum) * mix(0.55, 1.0, hollow), gilt);
	float moss = age * mossy * smoothstep(0.55, 0.85, patchy * 0.6 + wide * 0.35 + max(n.y, 0.0) * 0.30 + (1.0 - hollow) * 0.25) * (1.0 - gilt);
	c = mix(c, vec3(0.085, 0.135, 0.032) * (0.6 + lum), moss * 0.8);
	// carving first, then the grain of the stone on it
	vec3 wall = normalize(vec3(cn.xy * mix(0.6, 1.25, near), max(cn.z, 0.2)));
	wall.xy += cb.xy * mix(0.9, 0.35, gilt) * near;
	vec3 lit = normalize(t * wall.x + (-b) * wall.y + n * wall.z);
	NORMAL = normalize((VIEW_MATRIX * vec4(lit, 0.0)).xyz);
	ALBEDO = soaked(c, weather.y * (1.0 - gilt));
	AO = mix(0.35, 1.0, hollow);
	AO_LIGHT_AFFECT = 0.35;
	METALLIC = gilt * 0.75;
	ROUGHNESS = mix(mix(mix(0.88, 0.22, polish), 0.34, gilt), 0.34, weather.y * max(n.y, 0.3) * (1.0 - moss));
	SPECULAR = 0.4;
	EMISSION = glow * (0.25 + 0.75 * cut.g) + vec3(0.0001);
}
