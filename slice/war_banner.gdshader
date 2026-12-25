shader_type spatial;
render_mode cull_disabled;
// The cloth of a standard: it stands off the pole at UV.x = 0 and flies in the wind.
// sign 1: Rama's, saffron with the sun of his house. 2: Lanka's, a skull; the end is in rags.
uniform vec3 cloth : source_color = vec3(0.9, 0.38, 0.04);
uniform vec3 hem : source_color = vec3(1.0, 0.74, 0.24);
uniform int sign_ = 1;
uniform float wide = 1.7; // over high
uniform float own = 0.0; // so that no two fly alike
uniform float torn = 0.0;

float at(float u, float v) {
	float t = TIME * 4.2 + own;
	return (sin(u * 6.0 - t + v * 1.3) * 0.17 + sin(u * 11.0 - t * 1.7 + v * 3.0 + own) * 0.05) * u;
}

void vertex() {
	float u = UV.x;
	float v = UV.y;
	VERTEX.z += at(u, v);
	VERTEX.y -= 0.16 * u * u + 0.03 * sin(TIME * 2.3 + own + u * 4.0) * u;
	VERTEX.x *= 0.97;
	float slope = (at(u + 0.02, v) - at(u - 0.02, v)) / 0.06;
	NORMAL = normalize(vec3(-slope, 0.12, 1.0));
}

float line(vec2 p, vec2 a, vec2 b) {
	vec2 d = b - a;
	return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0));
}

void fragment() {
	float u = UV.x;
	float v = UV.y;
	float mid = abs(v - 0.5) * 2.0;
	float end = 1.0 - 0.3 * (1.0 - mid); // two tails
	float rag = torn * (0.10 * sin(v * 31.0 + own * 7.0) + 0.07 * sin(v * 71.0 + own * 3.0) + 0.07);
	if (u > end - max(rag, 0.0)) discard;
	vec2 p = vec2((u - 0.36) * wide, 0.5 - v);
	if (torn > 0.5 && length((p - vec2(0.36, -0.3 + 0.1 * sin(own))) * vec2(1.0, 1.7)) < 0.075) discard;
	bool band = mid > 0.86 || (torn < 0.5 && u > end - 0.055);
	vec3 c = band ? hem : cloth;
	if (sign_ == 1) {
		float r = length(p);
		float a = atan(p.y, p.x);
		float ray = abs(fract(a / 6.28318 * 12.0) - 0.5) * 2.0;
		if (r < 0.15 || (r > 0.18 && r < 0.18 + 0.15 * ray)) c = hem;
		if (r < 0.115 && r > 0.095) c = cloth;
	} else {
		vec2 q = vec2(abs(p.x), p.y);
		bool head = length((q - vec2(0.0, 0.07)) * vec2(1.0, 1.05)) < 0.19;
		bool jaw = q.x < 0.105 && q.y < -0.04 && q.y > -0.23;
		bool horn = line(q, vec2(0.15, 0.17), vec2(0.3, 0.25)) < 0.035 || line(q, vec2(0.3, 0.25), vec2(0.31, 0.38)) < 0.02;
		bool eye = length((q - vec2(0.08, 0.04)) * vec2(1.0, 1.3)) < 0.055;
		bool nose = q.x < 0.022 && q.y < -0.02 && q.y > -0.08;
		bool teeth = q.y < -0.13 && q.y > -0.2 && fract(q.x / 0.052 + 0.5) < 0.22;
		if ((head || jaw || horn) && !eye && !nose && !teeth) c = hem;
	}
	ALBEDO = c * (0.9 + 0.35 * at(u, v) / 0.17);
	ROUGHNESS = 0.85;
	BACKLIGHT = c * 0.35;
}
