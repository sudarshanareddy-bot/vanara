// How sick the land is at a point: SliceMood (mood.gd) tells the shaders where
// the rakshasas are. Each of the five is x, z, how far it reaches, and how far
// the healing has run out from its middle (below -3: not at all).
global uniform vec4 blight_0;
global uniform vec4 blight_1;
global uniform vec4 blight_2;
global uniform vec4 blight_3;
global uniform vec4 blight_4;
// What the sky does (weather/weather.gd): rain falling 0..1, how wet everything
// is 0..1, wind (1 = a mild day), night 0..1.
global uniform vec4 weather;

// Where water has brought life back to a dead land (life.gd): 0 as it was, 1 green. Its edge is uneven.
global uniform sampler2D life_map : filter_linear, repeat_disable;
global uniform vec4 life_box; // corner x, z and 1 / metres

float alive(vec2 p) {
	if (life_box.z <= 0.0) return 0.0;
	vec2 q = p + vec2(sin(p.y * 0.9) + sin(p.y * 2.3 + p.x), sin(p.x * 1.1) + sin(p.x * 2.1 - p.y)) * 0.28;
	return textureLod(life_map, (q - life_box.xy) * life_box.zw, 0.0).r;
}

float blight_one(vec2 p, vec4 b) {
	if (b.z <= 0.1) return 0.0;
	float d = distance(p, b.xy);
	return (1.0 - smoothstep(b.z * 0.55, b.z, d)) * smoothstep(b.w - 3.0, b.w, d);
}

// 0: the living jungle, 1: under the rakshasas' shadow. Its edge is uneven.
float blight(vec2 p) {
	vec2 q = p + vec2(sin(p.y * 0.55) + sin(p.y * 1.3 + p.x * 0.4), sin(p.x * 0.6) + sin(p.x * 1.1 - p.y * 0.5)) * 0.8;
	float s = max(blight_one(q, blight_0), blight_one(q, blight_1));
	s = max(s, max(blight_one(q, blight_2), blight_one(q, blight_3)));
	return max(s, blight_one(q, blight_4));
}

float wave_one(vec2 p, vec4 b) {
	if (b.z <= 0.1 || b.w < 0.0) return 0.0;
	float d = distance(p, b.xy) - b.w + 1.0;
	return exp(-d * d * 0.35) * (1.0 - smoothstep(b.z * 0.7, b.z, b.w));
}

// 1 where life is just running back over the land
float wave(vec2 p) {
	return min(wave_one(p, blight_0) + wave_one(p, blight_1) + wave_one(p, blight_2) + wave_one(p, blight_3), 1.0);
}

// A living colour, drained: ashen, but no darker, so that figures stand out.
vec3 drained(vec3 c, float s, vec3 ash) {
	float l = dot(c, vec3(0.3, 0.59, 0.11));
	return mix(c, ash * (l * 1.15 + 0.012), s);
}

// Wet things are darker and fuller in colour.
vec3 soaked(vec3 c, float much) {
	float l = dot(c, vec3(0.3, 0.59, 0.11));
	return max(mix(vec3(l), c, 1.0 + 0.22 * much), vec3(0.0)) * (1.0 - 0.34 * much);
}
