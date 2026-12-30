shader_type spatial;
// A pillar of the sea that bears what lies on it. UV.x goes round, UV.y from the foot (0) up the side (0.8) and over the crown to its middle (1).
render_mode cull_disabled;
uniform sampler2D foam : repeat_enable, filter_linear_mipmap;
uniform float t = 0.0;
uniform float high = 5.0;
uniform float r = 2.3;
varying float v;
varying float up;
vec3 place(vec2 q) {
	float a = q.x * 6.28318;
	float k = clamp(q.y / 0.8, 0.0, 1.0);
	float y = k * high;
	float w = r * (0.90 + 0.30 * exp(-y * 1.8) + 0.05 * smoothstep(high - 0.7, high, y));
	w *= 1.0 + 0.05 * sin(a * 5.0 + y * 1.3 - t * 3.0) + 0.03 * sin(a * 11.0 - y * 2.1 + t * 4.6);
	if (q.y > 0.8) {
		float c = (q.y - 0.8) / 0.2;
		w *= 1.0 - c;
		y = high - 0.06 + 0.10 * sin(c * 9.0 - t * 4.0) * (1.0 - c);
	}
	return vec3(sin(a) * w, y, cos(a) * w);
}
void vertex() {
	vec3 p = place(UV);
	vec3 n = cross(place(UV + vec2(0.01, 0.0)) - p, place(UV + vec2(0.0, 0.01)) - p);
	NORMAL = length(n) > 0.00001 ? normalize(-n) : vec3(0.0, 1.0, 0.0);
	if (dot(NORMAL, vec3(p.x, p.y > high - 0.2 ? r : 0.0, p.z)) < 0.0) NORMAL = -NORMAL;
	VERTEX = p;
	v = UV.y;
	up = p.y;
}
void fragment() {
	float side = 1.0 - smoothstep(0.78, 0.84, v);
	float run = texture(foam, vec2(UV.x * 2.0, up * 0.11 - t * 0.55)).r;
	float fine = texture(foam, vec2(UV.x * 5.0 + 0.3, up * 0.30 - t * 1.05)).r;
	float ring = texture(foam, vec2(UV.x * 3.0, v * 6.0 + t * 0.25)).r;
	vec3 c = mix(vec3(0.0, 0.20, 0.20), vec3(0.02, 0.52, 0.46), clamp(up / max(high, 0.5), 0.0, 1.0)) * (0.75 + 0.7 * smoothstep(0.3, 0.7, run));
	float white = side * max(smoothstep(0.52, 0.66, fine) * 0.75, smoothstep(0.55, 0.62, run) * 0.6);
	white = max(white, (1.0 - smoothstep(0.1, 1.5, up + (fine - 0.5) * 2.6)) * 0.95);
	white = max(white, (1.0 - smoothstep(0.0, 0.55, abs(high - up) + (run - 0.5) * 0.9)) * side);
	white = max(white, (1.0 - side) * smoothstep(0.44, 0.56, ring) * 0.85);
	ALBEDO = mix(c, vec3(0.64, 0.73, 0.72), clamp(white, 0.0, 1.0));
	EMISSION = c * 0.5 * (1.0 - white); // light comes through it
	ROUGHNESS = 0.45 + 0.4 * white;
	SPECULAR = 0.05;
	ALPHA = mix(0.88, 0.98, white) * smoothstep(0.15, 0.7, up + (fine - 0.5) * 1.6); // its foot is lost in the sea
}
