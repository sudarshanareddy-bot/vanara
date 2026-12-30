shader_type spatial;
// Water that falls free (mesh: SliceWater.Fall). What drops together stays together: the pattern is laid out along the TIME
// each drop has been falling, not along metres, so it is glassy at the lip, stretches as it speeds up, tears and turns white.
// UV: across 0..1, metres along; UV2: how wide here, how far it has dropped.
render_mode cull_disabled, shadows_disabled;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/water.gdshaderinc"
uniform float full = 1.0;
uniform float long = 1.0;
uniform float lip = 1.2; // metres it runs over the rock before it drops
uniform float shred = 0.0; // 0: the body of it, 1: what has torn loose in front
uniform float seed = 0.0;
uniform float tears = 4.0; // metres until it is torn right through
uniform vec4 parts[2]; // rocks at the edge that part it: where across, half as wide, metres until it has closed again
varying vec3 wp;
varying float torn;
varying float lx; // the streaks fall straight, whatever the edges do
float falling(float along, float down) { // seconds since it passed the lip
	const float v0 = 1.1;
	return min(along - lip, 0.0) / 1.5 + (sqrt(v0 * v0 + 19.6 * max(down, 0.0)) - v0) / 9.8;
}
void vertex() {
	float down = UV2.y;
	float q = falling(UV.y, down) - TIME * 0.82;
	torn = smoothstep(0.1, 1.0, down / tears);
	float lump = textureLod(water_f, vec2(UV.x * UV2.x * 0.10 + seed, q * 0.42), 2.0).b;
	float small = textureLod(water_f, vec2(UV.x * UV2.x * 0.31 - seed, q * 0.85 + 0.4), 1.0).b;
	VERTEX += NORMAL * ((lump - 0.45) * 1.0 + (small - 0.45) * 0.45) * (0.05 + 0.55 * torn) * smoothstep(0.0, 0.25, min(UV.x, 1.0 - UV.x) + 0.08);
	// it never hangs as a ruler: the whole of it wanders a little, its edges draw in and spread again
	float w = UV2.x;
	float lost = textureLod(water_f, vec2(seed + 0.13, UV.y * 0.055), 2.0).b - 0.5;
	float left = textureLod(water_f, vec2(seed + 0.41, UV.y * 0.085), 1.0).b;
	float right = textureLod(water_f, vec2(seed + 0.77, UV.y * 0.085), 1.0).b;
	VERTEX.x += (lost * min(0.8, 0.5 / w + 0.2) + mix(left, -right, UV.x) * w * 0.24) * smoothstep(0.0, 2.5, UV2.y);
	lx = VERTEX.x;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
// Lumps of water that dropped together: a pointed head, a tail drawn out behind it.
float lumps(float x, float q, float wide, float often) {
	float sum = 0.0;
	for (int i = 0; i < 2; i++) {
		float c = x / wide + 0.5 * float(i);
		float id = floor(c);
		vec2 h = fract(sin(vec2(id * 12.99 + float(i) * 7.7 + seed * 31.0, id * 78.23 + seed * 17.0 + float(i) * 3.1)) * 43758.5453);
		float run = q * often * (0.8 + 0.4 * h.y) + h.x;
		float n = fract(sin(dot(vec2(floor(run), id), vec2(41.3, 289.1))) * 9173.7);
		float p = fract(run);
		float o = (fract(c) - 0.5 + (n - 0.5) * 0.45) / (0.08 + 0.42 * sqrt(1.0 - p));
		sum += exp(-o * o * 3.0) * p * p * smoothstep(1.0, 0.93, p) * (0.35 + 0.65 * n);
	}
	return sum;
}
float thick(float x, float q, out float big, out float fine) {
	big = texture(water_f, vec2(x * 0.085 + seed, q * 0.40)).b;
	float mid = texture(water_f, vec2(x * 0.19 - seed + (big - 0.5) * 0.08 * torn, q * 0.75 + 0.3)).b;
	float x2 = x + (mid - 0.5) * 0.35 * torn;
	fine = texture(water_f, vec2(x2 * 0.60, q * 1.5 + big)).b * 0.55 + texture(water_f, vec2(x2 * 1.3, q * 2.1 + mid)).r * 0.45;
	return big * 0.46 + mid * 0.30 + (lumps(x2, q, 0.85, 1.6) * 0.50 + lumps(x2 + 0.3, q + 0.4, 0.33, 2.7) * 0.34 + fine * 0.20) * (0.15 + 0.85 * torn);
}
void fragment() {
	float wide = UV2.x;
	float down = UV2.y;
	float x = lx;
	float head = full * (long + 1.6) - UV.y + (texture(water_f, vec2(x * 0.13, TIME * 0.2)).b - 0.5) * 1.6;
	if (head < 0.0) discard;
	float q = falling(UV.y, down) - TIME * 0.82;
	float big, fine, b2, f2;
	float d = thick(x, q, big, fine);
	float dx = thick(x + 0.05, q, b2, f2) - d;
	float dy = thick(x, q + 0.02, b2, f2) - d;
	float bank = min(UV.x, 1.0 - UV.x) * wide;
	float side = smoothstep(0.0, mix(0.10, 1.0, torn) * min(1.0, wide * 0.5), bank);
	float mass = d + 0.30 * side - 0.30;
	// how much of it is still one sheet
	float thin = smoothstep(1.2, 0.3, wide);
	float need = mix(0.05 + 0.25 * thin, mix(0.41, 0.62, shred) + 0.17 * thin, torn);
	float cover = smoothstep(need, need + mix(0.06, 0.17, torn), mass) * smoothstep(0.0, 0.5, head) * smoothstep(0.0, 0.06, bank) * smoothstep(0.1, 0.7, UV.y);
	float ahead = lip - UV.y; // metres before the edge
	float cut = 1.0; // the lee of the rocks
	float rim = 0.0;
	for (int i = 0; i < 2; i++) {
		float shut = 1.0 - clamp(down / parts[i].z, 0.0, 1.0);
		float off = abs(x - parts[i].x) - parts[i].y * sqrt(shut) + (big - 0.5) * 0.9 * torn + (texture(water_f, vec2(seed + parts[i].x, down * 0.11)).b - 0.5) * 0.7 * smoothstep(0.0, 1.0, down);
		float on = step(ahead, 0.1) * step(0.01, shut) * step(0.01, parts[i].y);
		cut = min(cut, mix(1.0, smoothstep(0.0, 0.16, off), on));
		rim = max(rim, on * smoothstep(0.55, 0.05, off) * shut);
	}
	cover *= cut;
	cover *= mix(1.0, smoothstep(0.02, 0.35, torn), shred);
	// air in it: none at the lip, first in the thick ropes and at the edges, then everywhere
	float white = smoothstep(1.02 - 0.80 * smoothstep(0.0, 0.75, torn), 1.22 - 0.62 * torn, d + 0.30 * (1.0 - side) + 0.10 * fine);
	white = max(white, smoothstep(0.15, 0.8, torn) * mix(0.12, 0.85, smoothstep(0.40, 0.80, d)));
	// it gathers and tears at once where the bed is rough: streaks begin before the edge
	float hurry = smoothstep(2.2, -0.3, ahead);
	white = max(white, hurry * smoothstep(0.66 - 0.22 * hurry - 0.2 * rim, 0.95 - 0.2 * rim, fine * 0.6 + big * 0.5));
	white = max(white, rim * smoothstep(0.35, 0.7, fine + 0.15));
	vec2 bump = vec2(-dx * 2.6, dy * 1.2) * (0.30 + torn);
	vec3 seen = textureLod(screen_tex, SCREEN_UV + bump * 0.05, 1.0).rgb * exp(-drinks * 0.35);
	vec3 across = normalize(cross(vec3(0.0, 1.0, 0.0), NORMAL) + vec3(1e-4));
	NORMAL = normalize((FRONT_FACING ? NORMAL : -NORMAL) + across * bump.x + vec3(0.0, bump.y, 0.0));
	float hollow = smoothstep(0.42, 0.98, d); // between the ropes it is darker and bluer
	vec3 foam = mix(vec3(0.13, 0.25, 0.28), vec3(0.56, 0.63, 0.65), hollow * (0.55 + 0.45 * smoothstep(0.30, 0.60, fine))) * (0.80 + 0.30 * fine);
	vec3 glass = own(0.12);
	glass += vec3(0.012, 0.055, 0.060) * torn; // blue-green where it is still whole
	ALBEDO = mix(glass, foam, white);
	EMISSION = seen * (1.0 - white) * vec3(0.72, 0.84, 0.82);
	BACKLIGHT = vec3(0.16, 0.21, 0.21) * (1.0 - hollow * 0.6);
	ROUGHNESS = mix(0.06, 0.85, white);
	SPECULAR = mix(0.5, 0.2, white);
	if (ahead > -0.4) { // the brook before the edge: one sees its bed; foam where it meets rock
		float brook = smoothstep(-0.4, 0.5, ahead);
		vec3 dir = normalize((MODEL_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz);
		vec2 flow = dir.xz * mix(2.6, 0.7, smoothstep(0.0, 3.0, ahead));
		vec2 s = waves_at(wp.xz * 1.6, flow * 1.6, TIME) * mix(0.9, 0.5, smoothstep(0.0, 3.0, ahead)) + rings(wp.xz, TIME, weather.x);
		float deep, path;
		vec3 below = through(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, VERTEX, wp, s, TIME, deep, path);
		float shore = smoothstep(0.22, 0.0, deep);
		float f = lace(wp.xz * 1.5, flow * 1.5, TIME, clamp(0.12 + 0.45 * shore + 0.55 * hurry * hurry, 0.0, 0.85));
		f = max(f * 0.9, white * hurry);
		vec3 up = normalize((VIEW_MATRIX * vec4(-s.x, 1.0, -s.y, 0.0)).xyz);
		NORMAL = normalize(mix(NORMAL, up, brook * 0.8));
		ALBEDO = mix(ALBEDO, mix(own(max(path, 0.2)), foam, f), brook);
		EMISSION = mix(EMISSION, below * (1.0 - f), brook);
		ROUGHNESS = mix(ROUGHNESS, mix(0.08, 0.8, f), brook);
		BACKLIGHT *= 1.0 - brook;
		cover = mix(cover, smoothstep(0.0, 0.05, deep) * smoothstep(0.0, 0.5, head) * (1.0 - shred), brook);
	}
	ALPHA = cover * mix(1.0, 0.80, shred) * mix(1.0, 0.72, smoothstep(1.0, 0.4, wide));
}
