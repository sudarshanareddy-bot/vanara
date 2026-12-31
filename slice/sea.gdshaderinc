// The sea near a shore: slice/sea.gd works out the same waves for whatever floats.
uniform sampler2D land : filter_linear, repeat_disable; // r: how high the ground is, g: metres to dry land, less than 0 on it
uniform vec2 land_at = vec2(0.0);   // the corner of that map
uniform vec2 land_size = vec2(100.0);
uniform float t = 0.0;
uniform float swell = 1.0;          // 0: a lagoon, no waves come in
uniform vec4 lane = vec4(0.0);      // where he parts it: a place, and which way he goes
uniform vec4 lane_m = vec4(0.0, 0.0, 99.0, 0.0); // from this metre to that, how long ago, how wide

uniform float lane_half = 2.7;        // half as wide as it opens
uniform float lane_back = 0.0;        // 1: it shuts from its far end

const float LONG = 10.0; // metres from wave to wave
const float SECS = 5.2;  // seconds from wave to wave

vec2 ground_at(vec2 p) {
	vec2 g = textureLod(land, (p - land_at + 0.5) / (land_size + 1.0), 0.0).rg;
	return g + vec2(0.0, length(max(max(land_at - p, p - land_at - land_size), 0.0))); // past the end of the land the shore lies ever farther off
}

float phase(vec2 p, float off) {
	return off / LONG + t / SECS + 0.55 * sin(p.x * 0.05 + 2.0 * sin(p.y * 0.031)) + 0.42 * sin(p.y * 0.067 + 1.3) + 0.12 * sin(p.x * 0.21 - p.y * 0.17);
}

// how big the wave is that is passing here
float might(vec2 p, float off, float th) {
	float one = fract(sin(floor(th + 0.5) * 12.9898) * 43758.5453);
	float along = 0.8 + 0.2 * sin(p.x * 0.11 + p.y * 0.13 + floor(th + 0.5) * 2.4);
	return swell * mix(0.62, 1.15, one) * along * mix(0.46, 0.13, smoothstep(7.0, 24.0, off));
}

// steep in front, long behind; 1 on the crest
float shape(float f) { return f > 0.8 ? smoothstep(0.8, 1.0, f) : 1.0 - smoothstep(0.0, 0.5, f); }

// half the width of the opening in the water, so many metres along his way
float gap(float m) {
	float late = lane_m.z - max(m - lane_m.x, 0.0) / 26.0;
	float shut = lane_m.z - lane_m.w - max(mix(m - lane_m.x, lane_m.y - m, lane_back), 0.0) / 9.0;
	return lane_half * smoothstep(0.0, 0.5, late) * (1.0 - smoothstep(0.0, 0.9, shut)) * smoothstep(-1.6, 0.0, m - lane_m.x) * smoothstep(lane_m.y, lane_m.y - 2.4, m);
}
vec2 on_lane(vec2 p) { vec2 q = p - lane.xy; return vec2(dot(q, lane.zw), dot(q, vec2(lane.w, -lane.z))); }
