shader_type spatial;
// Salt water with a shore: swells roll in, stand up, break and run up the sand.
render_mode cull_disabled;
#include "res://slice/sea.gdshaderinc"
uniform sampler2D ripple : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D foam : repeat_enable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
global uniform vec3 hero_chest;
uniform float walled = 0.0; // 1: the shore is a wall of blocks; no wave runs up over it
uniform float under_him = 0.0;
uniform vec3 deep_col = vec3(0.01, 0.055, 0.085);
uniform vec3 shallow_col = vec3(0.05, 0.2, 0.2);
varying vec3 wp;
varying float up; // how far the wave lifts the water here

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
	if (far > 0.0) {
		up = lift(p, far);
		NORMAL = normalize(vec3(up - lift(p + vec2(0.5, 0.0), far), 0.5, up - lift(p + vec2(0.0, 0.5), far)));
		TANGENT = normalize(cross(vec3(0.0, 0.0, 1.0), NORMAL)); // so that the ripples lie on the swell
		BINORMAL = cross(NORMAL, TANGENT);
	}
	VERTEX.y += up;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (lane_m.w > 0.0) {
		vec2 q = on_lane(wp.xz);
		float g = gap(q.x);
		if (g > 0.05 && abs(q.y) < g + 0.35) discard;
	}
	vec2 flow = vec2(0.10, 0.05) * t;
	vec3 n1 = texture(ripple, wp.xz * 0.07 - flow * 0.35).rgb;
	vec3 n2 = texture(ripple, wp.zx * 0.17 + flow * 0.8).rgb;
	float raw = texture(depth_tex, SCREEN_UV).r;
	vec4 vp = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw, 1.0);
	float thick = max(VERTEX.z - vp.z / vp.w, 0.0);
	float known = max(clamp(thick / 5.0, 0.0, 1.0), clamp(under_him / 4.2, 0.0, 1.0) * (1.0 - smoothstep(0.9, 2.8, distance(wp.xz, hero_chest.xz))));

	float off = max(ground_at(wp.xz).g, 0.0);
	float th = phase(wp.xz, off);
	float f = fract(th);
	float big = might(wp.xz, off, th) * 2.2;
	// a net of foam, torn by two slow drifts
	float a = texture(foam, wp.xz * 0.16 + vec2(t * 0.010, 0.0)).r;
	float b = texture(foam, wp.zx * 0.23 - vec2(0.0, t * 0.013)).r;
	float net = 1.0 - smoothstep(0.02, 0.085, abs(a - b));
	float clot = smoothstep(0.40, 0.66, texture(foam, wp.xz * 0.45 + t * 0.02).r);
	float breaks = (1.0 - smoothstep(5.0, 12.0, off)) * smoothstep(0.35, 0.75, big);
	float ahead = smoothstep(0.90, 0.975, f + (clot - 0.5) * 0.03) + (f < 0.5 ? 1.0 - smoothstep(0.0, 0.09, f + (a - 0.5) * 0.12) : 0.0);
	float behind = f < 0.8 ? 1.0 - smoothstep(0.05, 0.62, f) : 0.0;
	float white = breaks * max(ahead * mix(0.55, 1.0, clot), behind * max(net * 0.75, clot * 0.45 * (1.0 - smoothstep(0.0, 0.25, f))));
	// far out only a cap here and there
	white = max(white, (1.0 - breaks) * ahead * smoothstep(0.56, 0.72, a) * 0.45 * step(0.8, big + 0.3 * swell));
	// the lace where it ends on the sand or against a rock
	float lip = 1.0 - smoothstep(0.02, 0.24 + 0.10 * a, thick);
	white = max(white, lip * mix(0.45, 0.95, clot));
	white = max(white, (1.0 - smoothstep(0.1, 0.7, thick)) * net * 0.35);
	white = clamp(white, 0.0, 1.0);

	vec3 water = mix(shallow_col, deep_col, known);
	water += vec3(0.03, 0.17, 0.14) * smoothstep(0.08, 0.42, up) * (1.0 - white); // light comes through a wave that stands up
	ALBEDO = mix(water, vec3(0.62, 0.70, 0.69), white);
	NORMAL_MAP = mix(n1, n2, 0.5);
	NORMAL_MAP_DEPTH = 0.55 * (1.0 - 0.6 * white);
	ROUGHNESS = 0.14 + white * 0.6;
	SPECULAR = 0.4;
	ALPHA = clamp(max(mix(0.42 * smoothstep(0.0, 0.25, thick), 0.97, smoothstep(0.0, 0.62, known)), white * smoothstep(0.0, 0.03, thick) * 0.95), 0.0, 1.0);
}
