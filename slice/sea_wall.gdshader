shader_type spatial;
// The two banks of water that stand beside him where the sea has opened.
// UV.x: along his way, 0 to 1; UV.y: from the bed up the face, over the crest, down to the sea behind; UV2.x: which side.
render_mode cull_disabled;
#include "res://slice/sea.gdshaderinc"
#include "res://slice/veil_window.gdshaderinc"
uniform sampler2D water_f : repeat_enable, filter_linear_mipmap;
uniform vec3 deep_col = vec3(0.01, 0.055, 0.085);
uniform vec3 shallow_col = vec3(0.05, 0.2, 0.2);
uniform float water = -1.9;
varying float face; // 0 on the bed, 1 on the crest
varying float back;
varying vec3 wp;

vec3 bank(float m, float v, float side) {
	float g = gap(m);
	vec2 mid = lane.xy + lane.zw * m;
	vec2 out_ = vec2(lane.w, -lane.z) * side;
	float bed = ground_at(mid + out_ * (g + 0.6)).r;
	float deep = max(water - bed, 0.0);
	float open = smoothstep(0.1, 2.0, g);
	float high = water - 0.4 * (1.0 - smoothstep(0.0, 0.5, g)) + open * min(deep * 0.5, 0.95) * (0.85 + 0.22 * sin(m * 0.8 + t * 1.6 + side) + 0.10 * sin(m * 2.3 - t * 2.7));
	float x, y;
	if (v < 0.6) { // the face: hollow, with a crest that leans in over him
		float k = v / 0.6;
		y = mix(bed - 0.15, high, sin(k * 1.5708));
		x = g + 0.34 - 0.42 * pow(k, 3.0) * open + 0.22 * sin(k * 3.14159) + 0.07 * sin(m * 1.9 + t * 2.4 + k * 4.0) * k;
	} else {
		float k = (v - 0.6) / 0.4;
		y = mix(high, water - 0.12, smoothstep(0.0, 1.0, k));
		x = g - 0.08 + 2.0 * k;
	}
	vec2 q = mid + out_ * x;
	return vec3(q.x, y, q.y);
}

void vertex() {
	float m = mix(lane_m.x - 2.0, lane_m.y, UV.x);
	vec3 p = bank(m, UV.y, UV2.x);
	vec3 du = bank(m + 0.2, UV.y, UV2.x) - p;
	vec3 dv = bank(m, min(UV.y + 0.03, 1.0), UV2.x) - bank(m, max(UV.y - 0.03, 0.0), UV2.x);
	NORMAL = normalize(cross(dv, du) * UV2.x + vec3(0.0, 0.0001, 0.0));
	VERTEX = p;
	wp = p;
	face = min(UV.y / 0.6, 1.0);
	back = max((UV.y - 0.6) / 0.4, 0.0);
}

// Fish that swim by inside the wall: dark shapes, each in its own row.
float fishes(vec2 p, float side) {
	float row = floor(p.y / 0.95);
	float r1 = fract(sin(row * 41.3 + side * 7.1) * 437.5);
	float way = r1 > 0.5 ? 1.0 : -1.0;
	float x = p.x * way - t * (0.5 + 0.7 * r1);
	float cell = floor(x / 4.4);
	float r2 = fract(sin(cell * 12.7 + row * 78.2 + side) * 4375.5);
	float r3 = fract(r2 * 57.3);
	vec2 q = vec2(mod(x, 4.4) - 1.3 - 1.8 * r2, mod(p.y, 0.95) - 0.47) / mix(0.6, 1.25, r3);
	q.y += 0.03 * sin(q.x * 9.0 - t * 7.0);
	float body = smoothstep(1.0, 0.72, length(q * vec2(2.7, 7.4)));
	float tail = smoothstep(0.02, -0.02, abs(q.y) - (-0.28 - q.x) * 0.75) * step(-0.52, q.x) * step(q.x, -0.28);
	return max(body, tail) * step(0.35, r2);
}

void fragment() {
	if (veil_at.y < water - 0.9 && veil_open(wp, FRAGCOORD.xy)) discard; // he walks on the bed: the bank between him and the eye opens, no other view is needed
	float m = on_lane(wp.xz).x;
	float run = texture(water_f, vec2(m * 0.22, wp.y * 0.10 - t * 0.10)).r; // it climbs the face without end
	float fine = texture(water_f, vec2(m * 0.9, wp.y * 0.28 - t * 0.33)).r;
	vec3 c = mix(deep_col * 1.5, shallow_col * 1.35 + vec3(0.0, 0.20, 0.17), smoothstep(0.25, 1.0, face) * 0.85);
	c *= 0.72 + 0.7 * smoothstep(0.3, 0.7, run);
	c = mix(c, deep_col * 0.75, 0.62 * fishes(vec2(m, wp.y), UV2.x) * smoothstep(0.12, 0.3, face) * (1.0 - smoothstep(0.62, 0.8, face)));
	float crest = smoothstep(0.80, 0.97, face + (fine - 0.5) * 0.30) * (1.0 - smoothstep(0.05, 0.55, back + (fine - 0.5) * 0.4));
	float foot = (1.0 - smoothstep(0.02, 0.20, face + (fine - 0.5) * 0.18));
	float thread = smoothstep(0.62, 0.80, fine) * 0.30;
	float white = clamp(max(crest * 0.95, max(foot * 0.85, thread)), 0.0, 1.0) ;
	ALBEDO = mix(c, vec3(0.62, 0.71, 0.70), white);
	EMISSION = c * 0.30 * (1.0 - white) * smoothstep(0.1, 0.9, face); // the sun stands behind the water
	ROUGHNESS = 0.40 + 0.4 * white;
	SPECULAR = mix(0.16, 0.10, smoothstep(0.0, 0.3, back)); // its back is the sea again, and no mirror
	ALPHA = mix(0.95, 0.0, smoothstep(0.12, 0.75, back)) * smoothstep(0.03, 0.3, gap(m));
}
