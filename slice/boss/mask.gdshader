shader_type spatial;
render_mode cull_disabled;
// Painted wood. COLOR is the paint; its alpha says where the mask's own colour shows.
uniform vec3 base : source_color = vec3(0.6, 0.1, 0.05);
uniform float lit = 0.0; // the mask he fights with
uniform float dead = 0.0; // a beaten mask: dark and cracked
varying vec3 p;

void vertex() {
	p = VERTEX;
}

float hash(vec2 q) {
	return fract(sin(dot(q, vec2(41.3, 289.1))) * 43758.5);
}

void fragment() {
	vec3 paint = mix(COLOR.rgb, base, step(0.5, COLOR.a));
	bool gold = COLOR.a < 0.5 && COLOR.r > 0.9 && COLOR.b < 0.3;
	float grain = 0.88 + 0.12 * sin(p.y * 60.0 + sin(p.x * 9.0) * 3.0);
	float glow = lit * (0.75 + 0.25 * sin(TIME * 5.0));
	vec2 cell = floor(p.xy * 3.0 + vec2(sin(p.y * 7.0), sin(p.x * 6.0)) * 0.35);
	vec2 next = floor(p.xy * 3.0 + vec2(sin(p.y * 7.0), sin(p.x * 6.0)) * 0.35 + 0.045);
	float crack = dead * step(0.001, abs(hash(cell) - hash(next)));
	ALBEDO = mix(paint * grain, vec3(0.05, 0.045, 0.045) + paint * 0.12, dead) * (1.0 - crack);
	METALLIC = gold ? 0.7 * (1.0 - dead) : 0.0;
	ROUGHNESS = gold ? 0.35 : 0.5 + 0.4 * dead;
	EMISSION = (paint * 0.75 + vec3(0.25, 0.08, 0.01)) * glow * 0.9;
	if (!FRONT_FACING) {
		ALBEDO = vec3(0.12, 0.07, 0.04);
		EMISSION = vec3(0.0);
		METALLIC = 0.0;
		NORMAL = -NORMAL;
	}
}
