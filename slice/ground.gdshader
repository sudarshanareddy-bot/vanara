shader_type spatial;
// The land: grass or bare earth or sand, slabs where it is paved, scorched where rakshasas camp, granite wherever it is
// steep, wet in the rain (material: level.gd _ground_material; the colours come from the realm).
#include "res://slice/mood.gdshaderinc"
uniform sampler2D ga : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D gn : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D pa : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D pn : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D ba : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D bn : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D mask : repeat_enable, filter_linear_mipmap;
uniform sampler2D litter : source_color, repeat_enable, filter_linear_mipmap_anisotropic; // fallen leaves
#include "res://slice/granite.gdshaderinc"
uniform sampler2D grit : source_color, repeat_enable, filter_linear_mipmap_anisotropic; // the grain of sand
uniform float litter_much = 1.0; // fallen leaves: none on a beach
uniform vec3 soil : source_color = vec3(0.2, 0.15, 0.1); // the open earth of this land, where its grass leaves it bare
uniform float soil_much = 0.0;
uniform float bare = 0.0; // 1 under the earth: naked rock
uniform vec3 low_a : source_color = vec3(0.15, 0.24, 0.07); // the same greens as grass.gdshader
uniform vec3 low_b : source_color = vec3(0.29, 0.37, 0.11);
uniform vec3 earth_tint = vec3(1.0);
uniform float parched = 0.0; // 1: a land that has not seen rain for years, clay split by the sun
uniform vec3 sand_col : source_color = vec3(0.62, 0.5, 0.33);
uniform float paved = 0.0; // 1: the paths are laid with slabs, 2: everything is
uniform vec3 slab : source_color = vec3(0.5, 0.45, 0.37);
uniform float sand = -99.0; // ground lower than this is beach
uniform float tide = -9999.0; // how high the sea stands: the sand is wet as far as the waves run
uniform float landfall = 9999.0; // south of this the bridge has reached the land: red sand
uniform vec4 courts[4]; // squares laid with slabs, whatever the rest is: middle x, z, half x, z
uniform int court_count = 0;
#include "res://slice/soil.gdshaderinc"
varying vec3 wp;
varying vec3 wn;
varying vec3 pc;
varying float sick;
varying float laid; // a road of stone
varying float dug; // the walls of a pit are earth
varying float crag; // split granite: rock whichever way its faces look
// Pebbles pressed into the earth: how much of one is here, its own number, and which way its side leans.
vec4 pebbles(vec2 p, float many) {
	vec2 c = floor(p);
	vec4 best = vec4(0.0);
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 id = c + vec2(float(i), float(j));
			vec3 h = fract(sin(vec3(dot(id, vec2(127.1, 311.7)), dot(id, vec2(269.5, 183.3)), dot(id, vec2(113.5, 271.9)))) * 43758.5453);
			if (h.z > many) continue;
			vec2 d = p - id - 0.2 - 0.6 * h.xy;
			float turn = h.x * 6.28;
			d = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * d * vec2(1.0, 1.45);
			float r = 0.14 + 0.30 * fract(h.z * 57.3) * fract(h.x * 91.7);
			float k = 1.0 - length(d) / r;
			if (k > best.x) best = vec4(k, fract(h.y * 77.7), d / r);
		}
	}
	return best;
}
void vertex() { wp = VERTEX; wn = NORMAL; pc = COLOR.rgb; crag = 1.0 - COLOR.a; dug = UV.x; laid = UV.y; sick = blight(wp.xz); }
void fragment() {
	vec2 uv = wp.xz * 0.22;
	float m = texture(mask, wp.xz * 0.03).r;
	// lush grass outside, red laterite earth on the trail with grass creeping in
	float regrown = pc.y * (1.0 - smoothstep(0.1, 0.7, sick)); // a camp that is no more
	float path = smoothstep(0.3, 0.7, pc.x * (1.0 - regrown * 0.8) - pc.z * 0.62 * (1.0 - pc.y) - smoothstep(0.42, 0.72, texture(mask, wp.zx * 0.052 + 0.3).r) * 0.75 * (1.0 - 0.85 * pc.x * pc.x) * (1.0 - pc.y) + (m - 0.5) * 0.9 + (texture(mask, wp.xz * 0.21).r - 0.5) * 0.5);
	// fine speckle turns to static at this height, so the photos only shade a painted colour
	float g_lum = dot(texture(ga, uv, 1.2).rgb, vec3(0.33));
	vec3 green = mix(low_a, low_b, smoothstep(0.3, 0.7, m)) * mix(0.5, 1.0, smoothstep(0.03, 0.3, g_lum)) * mix(1.0, g_lum * 2.6, bare);
	float live = alive(wp.xz); // a dead land that has water again
	green = mix(green, mix(vec3(0.045, 0.105, 0.018), vec3(0.13, 0.20, 0.035), smoothstep(0.3, 0.7, m)) * mix(0.55, 1.1, smoothstep(0.03, 0.3, g_lum)), live);
	float open_ = open_soil(mask, wp.xz, soil_much) * (1.0 - live);
	float grain_ = soil_much > 0.0 || sand > -50.0 ? dot(texture(grit, wp.xz * 0.35).rgb, vec3(0.45)) + dot(texture(grit, wp.xz * 1.9).rgb, vec3(0.3)) : 0.5;
	green = mix(green, soil * mix(0.72, 1.22, smoothstep(0.3, 0.7, texture(mask, wp.xz * 0.09 + 0.5).r)) * mix(0.6, 1.3, grain_), open_);
	path *= 1.0 - 0.85 * smoothstep(0.25, 0.75, live + (texture(mask, wp.xz * 0.17).r - 0.5) * 0.9);
	float split_on = 0.0;
	if (parched > 0.0) {
		vec2 q = wp.xz * 0.95 + (texture(mask, wp.xz * 0.11).rg - 0.5) * 1.5;
		float cr = 0.0;
		float plate = 0.0;
		for (int o = 0; o < 2; o++) { // great plates, and each split again
			vec2 cell = floor(q);
			float one = 9.0;
			float two = 9.0;
			float id = 0.0;
			for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
				vec2 c = cell + vec2(float(i), float(j));
				vec2 at = c + 0.5 + 0.42 * sin(6.28 * fract(sin(vec2(dot(c, vec2(127.1, 311.7)), dot(c, vec2(269.5, 183.3)))) * 43758.5));
				float d = distance(q, at);
				if (d < one) { two = one; one = d; id = fract(sin(dot(c, vec2(12.9, 78.2))) * 4375.85); } else two = min(two, d);
			}
			cr = max(cr, (1.0 - smoothstep(0.02, o == 0 ? 0.13 : 0.10, two - one)) * (o == 0 ? 1.0 : 0.6));
			plate += id * (o == 0 ? 0.65 : 0.35);
			q = q * 2.3 + 7.7;
		}
		float where = smoothstep(0.34, 0.60, texture(mask, wp.xz * 0.021 + 0.2).r + 0.10); // elsewhere dust has blown over it
		cr *= where;
		float dust = texture(mask, wp.xz * 0.052).r;
		vec3 clay = mix(vec3(0.255, 0.198, 0.140), vec3(0.40, 0.335, 0.250), smoothstep(0.3, 0.7, dust)) * mix(1.0, mix(0.80, 1.12, plate), where) * mix(0.72, 1.12, smoothstep(0.05, 0.42, g_lum));
		clay = mix(clay, vec3(0.055, 0.040, 0.030), cr * 0.86);
		green = mix(green, clay, parched * (1.0 - live));
		split_on = parched * (1.0 - live);
	}
	path *= 1.0 - 0.8 * split_on; // where nothing grows a path hardly shows
	vec3 pt = texture(pa, uv * 0.6, 1.0).rgb;
	// trodden earth: broad patches of red and ochre, paler where many feet have gone, darker and damp towards the grass
	float broad = texture(mask, wp.xz * 0.021 + 0.6).r;
	float near = texture(mask, wp.xz * 0.12).r;
	float pl = dot(pt, vec3(0.33));
	float worn = smoothstep(0.55, 1.0, pc.x + (near - 0.5) * 0.7);
	vec3 earth = mix(vec3(0.150, 0.066, 0.036), vec3(0.235, 0.135, 0.072), smoothstep(0.34, 0.66, broad + (near - 0.5) * 0.35));
	earth = mix(earth * 0.72, earth * 1.22 + vec3(0.018, 0.014, 0.008), worn) * mix(0.55, 1.5, smoothstep(0.05, 0.32, pl));
	earth *= mix(0.80, 1.08, smoothstep(0.38, 0.60, texture(mask, wp.xz * 0.37 + 0.2).r));
	earth *= earth_tint;
	float bump_x = 0.0, bump_y = 0.0;
	if (path > 0.05 && bare < 0.5) {
		// pebbles lie together, washed into the low places and to the sides
		float heap = smoothstep(0.50, 0.72, near * 0.6 + texture(mask, wp.xz * 0.045 + 0.35).r * 0.4 + 0.12 * (1.0 - worn));
		vec4 pb = pebbles(wp.xz * 4.2, 0.10 + 0.75 * heap);
		vec4 gr = pebbles(wp.xz * 11.0 + 3.3, 0.12 + 0.70 * heap);
		vec3 hue = mix(vec3(0.105, 0.088, 0.074), vec3(0.215, 0.155, 0.108), pb.y);
		float on = smoothstep(0.02, 0.22, pb.x);
		earth *= 1.0 - 0.45 * smoothstep(-0.25, 0.02, pb.x) * (1.0 - on) * step(0.001, pb.y); // its shadow on the ground
		earth = mix(earth, mix(vec3(0.10, 0.074, 0.056), vec3(0.19, 0.135, 0.092), gr.y), smoothstep(0.05, 0.3, gr.x) * 0.8);
		earth = mix(earth, hue * mix(0.62, 1.1, clamp(pb.x * 1.6, 0.0, 1.0)), on);
		bump_x = pb.z * on * 0.45 + gr.z * step(0.05, gr.x) * 0.3 * (1.0 - on);
		bump_y = pb.w * on * 0.45 + gr.w * step(0.05, gr.x) * 0.3 * (1.0 - on);
	}
	vec3 a = mix(green, earth, path);
	// leaves that have blown together along the edges, the highest ones first
	float drift = smoothstep(0.05, 0.45, path) * smoothstep(1.15, 0.5, path) * 0.75 + 0.35 * (1.0 - worn);
	vec3 leaf = texture(litter, wp.xz * 0.42).rgb;
	float leafy = dot(leaf, vec3(0.45, 0.35, 0.2));
	float lies_there = smoothstep(0.02, 0.10, leafy - 0.55 + 0.66 * drift * smoothstep(0.42, 0.66, texture(mask, wp.xz * 0.058 + 0.15).r + (near - 0.5) * 0.4)) * (1.0 - bare) * smoothstep(0.02, 0.2, path) * litter_much;
	a = mix(a * (1.0 - 0.25 * lies_there), leaf * vec3(0.62, 0.42, 0.24), lies_there);
	// where the grass ends its roots hold a dark lip of soil
	a *= 1.0 - 0.34 * smoothstep(0.0, 0.35, path) * smoothstep(0.85, 0.35, path) * (1.0 - bare);
	float beach = smoothstep(sand + 0.7, sand - 0.5, wp.y + (m - 0.5) * 1.6);
	if (beach > 0.0) a = mix(a, sand_col * mix(0.72, 1.24, grain_) * mix(0.86, 1.05, texture(mask, wp.xz * 0.3).r) * mix(0.62, 1.0, smoothstep(-2.1, -1.2, wp.y)), beach);
	vec3 n = mix(texture(gn, uv).rgb, texture(pn, uv * 0.8).rgb, path);
	n.xy += vec2(bump_x, bump_y) * path * 0.5;
	if (beach > 0.0) { // the wind has drawn ripples in it, here clear, there trodden away
		float bend = texture(mask, wp.xz * 0.035).r * 26.0 + texture(mask, wp.xz * 0.16).r * 5.0;
		float wave_at = wp.x * 6.5 + wp.z * 3.6 + bend;
		float seen = beach * smoothstep(0.40, 0.62, texture(mask, wp.xz * 0.045 + 0.7).r) * smoothstep(-1.2, -0.5, wp.y);
		a *= 1.0 + 0.10 * seen * sin(wave_at);
		n = mix(n, vec3(0.5 + 0.11 * cos(wave_at), 0.5 + 0.06 * cos(wave_at), 0.99), seen * 0.8);
	}
	float tiled = 0.0;
	float court = 0.0;
	for (int i = 0; i < court_count; i++) {
		vec2 in_it = courts[i].zw - abs(wp.xz - courts[i].xy) + (m - 0.5) * 1.6;
		court = max(court, smoothstep(-0.2, 0.25, min(in_it.x, in_it.y)));
	}
	court = max(court, smoothstep(0.42, 0.58, laid + (m - 0.5) * 0.35));
	if (paved > 0.5 || court > 0.0) {
		// hewn slabs, laid in rows, each a little different; the big ones of the bridge are rough
		tiled = paved > 1.5 ? 1.0 - smoothstep(-0.35, 0.35, (wp.z - landfall) * 0.35 + (m - 0.5) * 5.0 + (texture(mask, wp.xz * 0.12).r - 0.5) * 2.0) : paved > 0.5 ? smoothstep(0.35, 0.6, path) : 0.0;
		if (paved < 1.5) tiled *= 1.0 - smoothstep(0.25, 0.7, beach); // sand lies over the last slabs
		tiled = max(tiled, court);
		if (paved > 1.5 && tiled < 1.0) { // wind-blown, in low ripples, darker where it lies thin on the stone
			float ripple = sin(wp.z * 5.2 + texture(mask, wp.xz * 0.06).r * 22.0);
			a = vec3(0.33, 0.125, 0.065) * mix(0.72, 1.12, smoothstep(0.25, 0.75, texture(mask, wp.xz * 0.09).r)) * (0.94 + 0.07 * ripple) * mix(0.6, 1.0, smoothstep(0.7, 0.0, tiled));
			n = vec3(0.5, 0.5 + 0.07 * cos(wp.z * 5.2 + texture(mask, wp.xz * 0.06).r * 22.0), 0.99);
		}
		vec2 size = paved > 1.5 ? vec2(2.7, 1.9) : vec2(1.5, 1.5);
		vec2 q = wp.xz / size + (texture(mask, wp.xz * 0.11).rg - 0.5) * (paved > 1.5 ? 0.11 : 0.05);
		q.x += 0.5 * mod(floor(q.y), 2.0);
		vec2 id = floor(q);
		vec2 f = fract(q);
		float edge = min(min(f.x, 1.0 - f.x) * size.x, min(f.y, 1.0 - f.y) * size.y);
		float one = fract(sin(dot(id, vec2(12.99, 78.23))) * 43758.5);
		float joint = smoothstep(0.02, 0.09, edge);
		float grain = dot(texture(stone_a, wp.xz * 0.35 + one * 3.1).rgb, vec3(0.33));
		vec3 stone = slab * mix(0.72, 1.18, one) * mix(0.6, 1.45, grain) * mix(vec3(1.0), vec3(1.04, 0.98, 0.9), step(0.6, one));
		stone = mix(slab * 0.16, stone * mix(0.75, 1.0, smoothstep(0.05, 0.3, edge)), joint);
		a = mix(a, stone, tiled);
		vec2 tilt = (vec2(fract(one * 7.0), fract(one * 13.0)) - 0.5) * 0.12;
		n = mix(n, vec3(0.5 + tilt, 0.98), tiled * 0.8);
	}
	// scorched earth only in the rakshasa clearings
	float burn = smoothstep(0.2, 0.7, pc.y * smoothstep(0.0, 0.6, sick) + (m - 0.5) * 0.6);
	a = drained(a, sick * mix(0.65, 0.4, path), vec3(0.98, 0.90, 0.74));
	// pale, even ash: the dark rakshasas must stand out on it, in the shade of a tree too
	float patch_ = smoothstep(0.34, 0.66, texture(mask, wp.xz * 0.075 + 0.37).r); // ash lies in drifts, with trodden earth and charred places between
	vec3 ash = mix(vec3(0.165, 0.128, 0.098) * mix(0.55, 1.3, m), texture(ba, uv * 0.7).rgb * vec3(1.0, 0.9, 0.78), 0.38);
	ash = mix(ash * 0.5, ash * 1.05, patch_);
	a = mix(a, ash, burn * mix(0.5, 0.9, patch_)); // warm, and uneven at its rim: a round grey sheet looked like concrete
	n = mix(n, texture(bn, uv * 0.7).rgb, burn);
	// rock wherever it is steep, painted on from the side the face looks to
	float slope = max(smoothstep(0.2, 0.42, 1.0 - wn.y + (m - 0.5) * 0.25), smoothstep(0.35, 0.65, crag + (m - 0.5) * 0.4));
	if (dug > 0.01) { // red earth, darker the deeper, with a root or a stone in it
		slope *= 1.0 - dug;
		float side = dug * smoothstep(0.93, 0.72, wn.y);
		vec2 wall = abs(wn.x) > abs(wn.z) ? wp.zy : wp.xy;
		a = mix(a, earth_tint * vec3(0.20, 0.105, 0.055) * mix(0.55, 1.35, texture(mask, wall * 0.35).r) * mix(0.8, 1.15, dot(texture(pa, wall * 0.4).rgb, vec3(0.6))), side);
		n = mix(n, texture(pn, wall * 0.4).rgb, side);
	}
	float moss = 0.0;
	if (slope > 0.01) {
		vec3 face = normalize(wn);
		vec3 rock = drained(granite(wp, face, mask, moss), sick * 0.5, vec3(0.98, 0.95, 0.92));
		if (live > 0.01) { // moss and small ferns take hold of wet rock, first in its seams and on its shelves
			float hold = texture(mask, vec2(wp.x + wp.z, wp.y) * 0.13).r * 0.6 + texture(mask, wp.zy * 0.31 + wp.x * 0.1).r * 0.4;
			float clad = smoothstep(0.62, 0.42, hold + 0.35 * (1.0 - live) - 0.12 * face.y) * live;
			rock = mix(rock * mix(1.0, 0.72, live), mix(vec3(0.030, 0.075, 0.012), vec3(0.115, 0.185, 0.030), texture(mask, vec2(wp.x - wp.z, wp.y) * 0.45).r) * mix(0.6, 1.5, dot(rock, vec3(1.2))), clad * 0.88);
		}
		// earth and roots gather in the seams at its foot and shoulder
		rock *= mix(0.55, 1.0, smoothstep(0.15, 0.7, slope));
		a = mix(a, rock, slope);
		n = mix(n, granite_bumps(wp, face), slope);
	}
	// rain: the earth darkens, then water stands in the hollows of the trail
	float rough = 0.92;
	vec3 sky_in = vec3(0.0);
	if (weather.y > 0.01) {
		float hollow = texture(mask, wp.xz * 0.085 + 0.13).r + (texture(mask, wp.xz * 0.4).r - 0.5) * 0.12;
		// on laid stone the water is a thin clear skin in broad shallow sheets, with the slabs seen through it
		hollow = mix(hollow, texture(mask, wp.xz * 0.075 + 0.13).r + (texture(mask, wp.xz * 0.19).r - 0.5) * 0.20, tiled);
		float lies = smoothstep(0.75, 1.0, path) * smoothstep(0.975, 0.995, wn.y) * smoothstep(0.35, 0.95, weather.y) * (1.0 - 0.8 * burn);
		float pool = smoothstep(0.585 - 0.055 * tiled, 0.66 - 0.01 * tiled, hollow) * lies;
		a = soaked(a, weather.y * mix(0.45, 1.1, path));
		a *= 1.0 - mix(0.45, 0.22, tiled) * smoothstep(0.0, 0.3, pool);
		if (pool > 0.02) {
			// what stands above it is seen in it, shivering, and slides as the eye moves: bright gaps in the clouds, dark leaves
			vec3 to_eye = normalize(CAMERA_POSITION_WORLD - wp);
			vec2 shiver = (texture(mask, wp.xz * 0.9 + TIME * vec2(0.11, 0.07)).rg - 0.5) * 0.10 * weather.x;
			vec2 up = (wp.xz * 0.35 - to_eye.xz / max(to_eye.y, 0.2) * 0.9 + shiver * 3.0) * 0.13;
			float gap = smoothstep(0.40, 0.66, texture(mask, up).r + (texture(mask, up * 3.7).r - 0.5) * 0.3);
			float glaze = 0.35 + 0.65 * pow(1.0 - to_eye.y, 2.0);
			sky_in = mix(mix(vec3(0.010, 0.018, 0.014), vec3(0.10, 0.135, 0.145), tiled), mix(vec3(0.30, 0.35, 0.36), vec3(0.34, 0.40, 0.42), tiled), gap) * glaze * pool * (1.0 + 1.1 * tiled) * (1.0 - 0.85 * weather.w);
			a = mix(a, vec3(0.035, 0.022, 0.014), pool * pool * mix(0.85, 0.12, tiled)); // brown rainwater
		}
		n = mix(n, vec3(0.5, 0.5, 1.0), pool * 0.97);
		rough = mix(mix(0.92, 0.62, weather.y * max(path, slope)), 0.07, pool);
		SPECULAR = mix(mix(0.5, 0.1, weather.y), 0.5, pool); // against a low sun wet earth gleams, it does not turn to snow
	}
	float washed = smoothstep(tide + 0.62, tide + 0.28, wp.y + (m - 0.5) * 0.25) * (1.0 - tiled);
	a *= 1.0 - 0.42 * washed;
	rough = mix(rough, 0.38, washed);
	n = mix(n, vec3(0.5, 0.5, 1.0), washed * 0.6);
	ALBEDO = a;
	EMISSION = (a * 0.8 + vec3(0.05, 0.07, 0.012)) * wave(wp.xz) * 0.5 + sky_in; // the land breathes in, it is not painted
	NORMAL_MAP = n;
	ROUGHNESS = rough;
}
