shader_type spatial;
render_mode cull_disabled;
// Painted wood, cut in flat planes. COLOR is the paint; alpha 0 marks the eyes.
uniform float lit = 0.0; // the mask he fights with
uniform float dead = 0.0; // a beaten mask: dark and cracked
uniform float half_of = 0.0; // 1 or -1: only this half is left
varying vec3 p;

void vertex() {
	p = VERTEX;
}

float hash(vec2 q) {
	return fract(sin(dot(q, vec2(41.3, 289.1))) * 43758.5);
}

void fragment() {
	if (p.x * half_of < 0.0) {
		discard;
	}
	vec3 paint = pow(max(COLOR.rgb, vec3(0.0)), vec3(2.2)); // never below 0 (see ashoka_bloom.gdshader)
	float eye = 1.0 - COLOR.a;
	vec2 cell = floor(p.xy * 3.0 + vec2(sin(p.y * 7.0), sin(p.x * 6.0)) * 0.35);
	vec2 next = floor(p.xy * 3.0 + vec2(sin(p.y * 7.0), sin(p.x * 6.0)) * 0.35 + 0.05);
	float crack = dead * step(0.001, abs(hash(cell) - hash(next)));
	vec3 off = vec3(dot(paint, vec3(0.3, 0.6, 0.1))) * 0.22 + 0.012;
	ALBEDO = mix(mix(paint, paint * 0.12, eye * (1.0 - lit)), off, dead) * (1.0 - 0.9 * crack);
	ROUGHNESS = 0.72;
	SPECULAR = 0.3;
	EMISSION = paint * eye * lit * (2.2 + 0.4 * sin(TIME * 4.0));
	if (!FRONT_FACING) {
		ALBEDO = vec3(0.05, 0.03, 0.02);
		EMISSION = vec3(0.0);
		NORMAL = -NORMAL;
	}
}
