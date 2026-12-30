shader_type spatial;
// Where a fall lands: water that boils up white and runs outward in rings and torn lace (SliceWater.Fall lays it level).
render_mode cull_disabled, shadows_disabled;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/water.gdshaderinc"
uniform vec2 half = vec2(1.5, 1.0); // half the width of the fall, how far the boil reaches
uniform float full = 1.0;
varying vec3 wp;
varying vec2 lp;
void vertex() {
	lp = VERTEX.xz;
	float r = length(vec2(max(abs(lp.x) - half.x, 0.0), lp.y));
	VERTEX.y += (textureLod(water_f, lp * 0.22 + TIME * vec2(0.11, 0.31), 1.0).b - 0.4) * 0.55 * smoothstep(half.y * 0.6, 0.0, r) * full;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 near = vec2(clamp(lp.x, -half.x, half.x), 0.0);
	vec2 off = lp - near;
	float r = length(off);
	vec2 dir = off / max(r, 0.01);
	float k = clamp(r / (half.y * 2.0), 0.0, 1.0);
	// two sheets of the pattern run outward in turn, so that neither is ever drawn out
	float t = TIME * 0.7;
	float white = 0.0;
	for (int i = 0; i < 2; i++) {
		float ph = fract(t + 0.5 * float(i));
		vec2 at = lp - dir * ph * 1.3 + float(i) * 3.7;
		float f = texture(water_f, at * 0.21).r * 0.6 + texture(water_f, at * 0.55).r * 0.4;
		white += smoothstep(0.18 + 0.60 * k, 0.42 + 0.62 * k, f) * (1.0 - abs(ph * 2.0 - 1.0));
	}
	float wave = sin(r * 7.0 - TIME * 8.0 + texture(water_f, lp * 0.08).b * 5.0) * exp(-r * 0.7);
	vec2 s = dir * wave * 0.35;
	float deep, path;
	vec3 seen = through(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, VERTEX, wp, s, TIME, deep, path);
	NORMAL = normalize((VIEW_MATRIX * vec4(-s.x, 1.0, -s.y, 0.0)).xyz);
	float lump = texture(water_f, lp * 0.3 + TIME * vec2(0.11, 0.31)).b;
	ALBEDO = mix(own(0.6), vec3(0.62, 0.71, 0.73) + 0.26 * lump, white);
	EMISSION = seen * (1.0 - white);
	ROUGHNESS = mix(0.07, 0.85, white);
	SPECULAR = 0.4;
	ALPHA = clamp(max(white, 0.45), 0.0, 1.0) * smoothstep(half.y * 2.0, half.y * 1.0, r) * smoothstep(0.0, 0.12, deep) * full;
}
