shader_type sky;
// The sky over Sita's grove in a scene: clear above, warm at the edge, soft clouds far down, stars at night.
uniform vec3 top = vec3(0.3, 0.5, 0.85);
uniform vec3 edge = vec3(0.8);
uniform vec3 glow = vec3(1.0);
uniform float stars = 0.0;

float h2(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float n2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}

void sky() {
	float up = clamp(EYEDIR.y, 0.0, 1.0);
	vec3 c = mix(edge, top, pow(up, 0.45));
	vec2 q = EYEDIR.xz / (up + 0.18);
	float cl = n2(q * 1.4) * 0.5 + n2(q * 3.1 + 7.0) * 0.3 + n2(q * 6.7) * 0.2;
	float near_sun = LIGHT0_ENABLED ? max(dot(EYEDIR, LIGHT0_DIRECTION), 0.0) : 0.0;
	c = mix(c, mix(edge, glow, 0.4) * 1.05, smoothstep(0.52, 0.80, cl) * 0.55 * (1.0 - stars * 0.7));
	c += glow * (pow(near_sun, 8.0) * 0.25 + pow(near_sun, 900.0) * (stars > 0.5 ? 1.2 : 6.0)) * (stars > 0.5 ? 0.35 : 1.0);
	if (stars > 0.0) {
		vec2 g = q * 38.0;
		vec2 i = floor(g);
		vec2 f = fract(g) - 0.5 - (vec2(h2(i + 3.0), h2(i + 9.0)) - 0.5) * 0.7;
		c += vec3(0.8, 0.88, 1.0) * step(0.93, h2(i)) * smoothstep(0.09, 0.0, length(f)) * smoothstep(0.05, 0.35, up) * stars;
	}
	COLOR = c;
}
