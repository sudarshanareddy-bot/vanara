shader_type spatial;
// The nine lines the gods leave in the metal of the mace (mace_lines.gd), cut into a band round
// its head: two thin ones, a jagged one, a curved one, a drop, a circle, a flame, a wave, a wing,
// and a straight one like the edge of a stone. There: it is cut in. Lit: the god's light is in it.
uniform float there[9];
uniform float lit[9];
uniform vec3 light[9];

float seg(vec2 p, vec2 a, vec2 b) {
	vec2 d = b - a;
	return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0));
}
float glyph(int i, vec2 p) { // p: -1 to 1
	if (i == 0) return min(seg(p, vec2(-0.22, -0.8), vec2(-0.22, 0.8)), seg(p, vec2(0.22, -0.8), vec2(0.22, 0.8)));
	if (i == 1) return min(min(seg(p, vec2(0.35, 0.85), vec2(-0.3, 0.1)), seg(p, vec2(-0.3, 0.1), vec2(0.28, 0.02))), seg(p, vec2(0.28, 0.02), vec2(-0.3, -0.85)));
	if (i == 2) { float r = length(p - vec2(-0.05, 0.0)); float a = atan(p.y, p.x + 0.05); return min(abs(r - (0.30 + 0.075 * (a + 3.1416))), 9.0); }
	if (i == 3) { vec2 q = p + vec2(0.0, 0.25); float w = 0.5 * sqrt(max(0.0, 1.0 - q.y * q.y / 0.25)); return q.y < 0.0 ? abs(length(q) - 0.5) : min(seg(vec2(abs(p.x), p.y), vec2(0.5, -0.25), vec2(0.0, 0.88)), 9.0); }
	if (i == 4) return abs(length(p) - 0.6);
	if (i == 5) return min(abs(length(p - vec2(-0.35, -0.2)) - 0.72) + step(p.x, -0.1) * 9.0, abs(length(p - vec2(0.45, -0.35)) - 0.72) + step(0.05, p.x) * 9.0);
	if (i == 6) return abs(p.y - 0.32 * sin(p.x * 4.6)) * 0.75;
	if (i == 7) return min(min(seg(p, vec2(-0.8, -0.35), vec2(0.8, 0.6)), seg(p, vec2(-0.45, -0.5), vec2(0.6, 0.15))), seg(p, vec2(-0.1, -0.6), vec2(0.4, -0.25)));
	return min(seg(p, vec2(-0.75, 0.0), vec2(0.75, 0.0)), seg(p, vec2(0.75, 0.0), vec2(0.75, -0.6)));
}
void fragment() {
	float x = UV.x * 9.0;
	int i = int(clamp(floor(x), 0.0, 8.0));
	vec2 p = (vec2(fract(x), 1.0 - UV.y) * 2.0 - 1.0) * vec2(1.35, 1.25);
	float d = glyph(i, p);
	float cut = smoothstep(0.21, 0.12, d) * there[i];
	float rim = smoothstep(0.90, 1.0, abs(UV.y * 2.0 - 1.0));
	ALBEDO = mix(vec3(0.36, 0.19, 0.045) * (1.0 + 0.5 * rim), vec3(0.05, 0.025, 0.01), cut);
	METALLIC = 0.9 * (1.0 - cut);
	ROUGHNESS = 0.55;
	EMISSION = light[i] * lit[i] * (cut * 1.1 + smoothstep(0.55, 0.0, d) * 0.35 * there[i]);
}
