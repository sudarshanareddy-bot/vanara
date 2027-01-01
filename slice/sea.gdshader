shader_type spatial;
// Salt water with a shore: swells roll in, stand up, break and run up the sand.
render_mode cull_disabled;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/water.gdshaderinc"
#include "res://slice/sea.gdshaderinc"
#include "res://slice/veil_window.gdshaderinc"
uniform float walled = 0.0; // 1: the shore is a wall of blocks; no wave runs up over it
varying vec3 wp;
varying float up; // how far the wave lifts the water here
varying vec2 lean; // the slope of the swell

float lift(vec2 p, float far) {
	float shore = ground_at(p).g;
	float off = max(shore, 0.0);
	far *= walled > 0.0 ? smoothstep(0.0, 1.0, shore) : smoothstep(-5.0, -2.5, shore); // it runs up the sand, and no farther
	float th = phase(p, off);
	vec2 q = on_lane(p);
	float calm = lane_m.w > 0.0 ? mix(1.0, smoothstep(3.0, 6.0, abs(q.y)), smoothstep(-6.0, -2.0, q.x - lane_m.x) * smoothstep(6.0, 2.0, q.x - lane_m.y)) : 1.0;
	return (shape(fract(th)) * might(p, off, th) - 0.05) * far * calm;
}

void vertex() {
	vec2 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	float far = 1.0 - smoothstep(34.0, 44.0, max(abs(VERTEX.x), abs(VERTEX.z)));
	up = 0.0;
	lean = vec2(0.0);
	if (far > 0.0) {
		up = lift(p, far);
		lean = vec2(lift(p + vec2(0.5, 0.0), far) - up, lift(p + vec2(0.0, 0.5), far) - up) * 2.0;
	}
	VERTEX.y += up;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (lane_m.w > 0.0) {
		vec2 q = on_lane(wp.xz);
		float g = gap(q.x);
		if (g > 0.05 && abs(q.y) < g + 0.35) discard;
		if (veil_at.y < wp.y - 0.9 && veil_open(wp, FRAGCOORD.xy)) discard; // he walks on the bed between the banks: the sea opens over him too
	}
	float off = max(ground_at(wp.xz).g, 0.0);
	float th = phase(wp.xz, off);
	float f = fract(th);
	float big = might(wp.xz, off, th) * 2.2;
	float soft = texture(water_f, wp.xz * 0.017 + t * vec2(0.003, 0.002)).b;
	float gone = smoothstep(30.0, 160.0, length(VERTEX)); // far out the small waves are only a shimmer
	vec2 s = lean * 0.8 + waves_at(wp.xz * 0.8, vec2(0.22, 0.12), t) * mix(0.42 + 0.30 * soft, 0.22, gone) + rings(wp.xz, t, weather.x);
	float deep, path;
	vec3 seen = through(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, VERTEX, wp, s, t, deep, path);

	// a wave turns white where it stands up, and leaves a net of foam behind it that thins out until the next
	float breaks = (1.0 - smoothstep(4.0, 11.0, off)) * smoothstep(0.35, 0.75, big);
	float front = smoothstep(0.86, 0.985, f + (soft - 0.5) * 0.05) + (f < 0.5 ? 1.0 - smoothstep(0.0, 0.10, f) : 0.0);
	float wake = f < 0.86 ? pow(1.0 - smoothstep(0.02, 0.80, f), 1.6) : 0.0;
	float much = breaks * max(front * 1.0, wake * 0.72);
	much = max(much, (1.0 - breaks) * front * smoothstep(0.55, 0.85, soft) * 0.42 * step(0.8, big + 0.3 * swell)); // far out only a cap here and there
	much = max(much, (1.0 - smoothstep(0.05, 0.42 + 0.2 * soft, deep)) * 0.62); // the lace where it ends on the sand or against a rock
	much = max(much, 0.10 * smoothstep(0.5, 0.9, soft));
	float white = max(lace(wp.xz * 0.8, vec2(0.05, 0.02), t, clamp(much, 0.0, 0.93)), breaks * smoothstep(0.75, 1.3, front) * 0.85);
	white *= smoothstep(0.0, 0.03, deep) * (1.0 - 0.6 * gone);

	vec3 water = own(path) * (0.85 + 0.35 * soft);
	water += vec3(0.02, 0.15, 0.12) * smoothstep(0.08, 0.42, up) * (1.0 - white); // light comes through a wave that stands up
	NORMAL = normalize((VIEW_MATRIX * vec4(-s.x, 1.0, -s.y, 0.0)).xyz);
	ALBEDO = mix(water, foam_white(wp.xz), white);
	EMISSION = seen * (1.0 - white * 0.9);
	ROUGHNESS = mix(0.07 + 0.12 * gone, 0.8, white);
	SPECULAR = mix(0.5, 0.2, white);
}
