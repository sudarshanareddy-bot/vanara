shader_type spatial;
// Water that runs over the land: a brook where it is flat, white where it is steep, a fall where there is nothing under
// it (meshes: slice/water.gd). UV: across 0..1, metres along. UV2: how wide here, how steep 0..1. COLOR: which way it runs.
render_mode cull_disabled, shadows_disabled;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/water.gdshaderinc"
uniform float full = 1.0; // how far along it has run
uniform float long = 1.0;
uniform float gone = 0.0; // how far along it has run dry from above, 0 to 1
uniform float veil = 0.0; // 1: the thin outer curtain of a fall
uniform float pace = 1.0;
varying vec3 wp;
varying vec3 way;
void vertex() {
	way = COLOR.rgb * 2.0 - 1.0;
	float steep = UV2.y;
	float t = TIME * pace;
	// the sheet of a fall swells and shivers
	VERTEX += NORMAL * steep * (sin(UV.y * 1.3 - t * 6.0 + UV.x * 9.0) * 0.05 + sin(UV.y * 2.9 - t * 11.0 - UV.x * 17.0) * 0.03);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float wide = UV2.x;
	float steep = UV2.y;
	float t = TIME * pace;
	float x = UV.x * wide;
	float soft = texture(water_f, vec2(x, UV.y - t * 1.2) * 0.09).b;
	// the head of the water feels its way forward
	float head = full * (long + 1.6) - UV.y + (soft - 0.5) * 1.2 - 0.6 * abs(UV.x - 0.5);
	float tail = UV.y - gone * (long + 1.6) + (soft - 0.5) * 2.0;
	if (head < 0.0 || (gone > 0.0 && tail < 0.0)) discard;
	float bank = min(UV.x, 1.0 - UV.x) * wide;
	float fray = texture(water_f, vec2(x * 0.22, UV.y * 0.045 - t * 0.30)).r;
	// threads that are drawn out longer the faster it falls
	float run = t * mix(1.1, 6.5, steep);
	float threads = texture(water_f, vec2(x * 0.34 + soft * 0.05, (UV.y - run) * mix(0.20, 0.048, steep))).r;
	float fine = texture(water_f, vec2(x * 0.95 + 0.3, (UV.y - run * 1.18) * mix(0.42, 0.10, steep))).r;
	float foamy = threads * 0.62 + fine * 0.38;
	vec2 flow = normalize(way.xz + vec2(1e-4)) * 1.1;
	vec2 s = waves_at(wp.xz * 1.5, flow * 1.5, t) * 0.55 + rings(wp.xz, TIME, weather.x);
	s += (vec2(dFdx(foamy), dFdy(foamy))) * steep * 1.5;
	float deep, path;
	vec3 seen = through(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, VERTEX, wp, s, t, deep, path);
	float calm = lace(wp.xz * 1.35, flow * 1.35, t, clamp(0.16 + 0.5 * smoothstep(0.45, 0.0, bank) + 0.55 * smoothstep(1.2, 0.0, head), 0.0, 0.9)) * 0.9;
	float wild = smoothstep(0.60 - 0.42 * steep, 0.98 - 0.30 * steep, foamy);
	float white = mix(calm, wild, smoothstep(0.08, 0.5, steep));
	float gaps = smoothstep(0.30, 0.62, foamy);
	float cover = smoothstep(0.0, 0.16, bank - (fray - 0.35) * mix(0.10, 0.75, steep)) * smoothstep(0.0, 0.35, head);
	cover *= mix(1.0, mix(0.55 + 0.45 * gaps, gaps * 0.75, veil), smoothstep(0.25, 0.8, steep));
	vec3 tone = own(max(path, 0.25)) * 1.3 + vec3(0.03, 0.075, 0.075) * steep;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(-s.x, 0.0, -s.y, 0.0)).xyz * (1.0 - 0.6 * steep));
	ALBEDO = mix(tone, vec3(0.80, 0.87, 0.88) * (0.72 + 0.35 * fine), white);
	EMISSION = seen * (1.0 - white) * mix(1.0, 0.72, steep) * (1.0 - veil * 0.4);
	BACKLIGHT = vec3(0.20, 0.27, 0.27) * steep; // the sun shines through a fall
	ROUGHNESS = mix(0.07, 0.75, white);
	SPECULAR = 0.5;
	float begin = UV.y - 0.9 * fray; // it wells up from the ground with a ragged edge, never with a straight one
	cover *= smoothstep(0.0, 0.5, begin);
	ALPHA = cover;
}
