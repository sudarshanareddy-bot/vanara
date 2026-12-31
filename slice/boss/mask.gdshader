shader_type spatial;
render_mode cull_disabled;
// Old carved wood or metal. COLOR is the paint; alpha 0 marks the eyes. Lines are cut into it: rings round the
// eyes, furrows on the brow and cheeks; soot lies in them, and gold is left on what stands out.
uniform float lit = 0.0; // the mask he fights with
uniform float dead = 0.0; // a beaten mask: dark and cracked
uniform float half_of = 0.0; // 1 or -1: only this half is left
uniform float metal = 0.05;
uniform float cut = 1.0; // how much of a grimace is carved into it
uniform float seed = 0.0;
varying vec3 p;

void vertex() {
	p = VERTEX;
}

float hash(vec2 q) {
	return fract(sin(dot(q, vec2(41.3, 289.1))) * 43758.5);
}

float noise(vec2 q) {
	vec2 i = floor(q);
	vec2 f = fract(q);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

// how high the carved surface stands, 0 in a furrow, 1 on a ridge
float carved(vec3 q) {
	vec2 s = vec2(abs(q.x), q.y);
	float round_eye = length((s - vec2(0.39, 0.12)) * vec2(0.8, 1.2));
	float rings = 0.5 + 0.5 * cos(round_eye * 46.0);
	float brow = 0.5 + 0.5 * cos((s.y - s.x * 0.5) * 44.0);
	float low = 0.5 + 0.5 * cos((s.x + s.y * 0.35) * 40.0);
	float h = mix(low, rings, smoothstep(0.62, 0.42, round_eye));
	h = mix(h, brow, smoothstep(0.44, 0.52, s.y));
	return mix(1.0, smoothstep(0.08, 0.55, h), cut);
}

void fragment() {
	if (p.x * half_of < 0.0) {
		discard;
	}
	vec3 paint = pow(max(COLOR.rgb, vec3(0.0)), vec3(2.2)); // never below 0 (see ashoka_bloom.gdshader)
	float eye = 1.0 - COLOR.a;
	float near_ = clamp(1.0 - length(fwidth(p.xy)) * 14.0, 0.0, 1.0); // from afar the lines would only flicker
	float h = mix(0.8, carved(p), near_);
	float grain = noise(vec2(p.x * 9.0 + seed, p.y * 34.0)) * 0.6 + noise(p.xy * 60.0) * 0.4;
	float wear = noise(p.xy * 5.0 + seed);
	vec2 cell = floor(p.xy * 3.0 + vec2(sin(p.y * 7.0), sin(p.x * 6.0)) * 0.35);
	vec2 next = floor(p.xy * 3.0 + vec2(sin(p.y * 7.0), sin(p.x * 6.0)) * 0.35 + 0.05);
	float crack = dead * step(0.001, abs(hash(cell) - hash(next)));
	float deep = smoothstep(0.55, 0.12, p.z) * 0.55; // what lies further back is blacker
	float gilt = smoothstep(0.55, 0.95, h) * smoothstep(0.42, 0.62, wear) * smoothstep(0.30, 0.55, p.z) * 0.62 * (1.0 - dead);
	vec3 body = paint * (1.25 + 1.2 * grain) * mix(0.18, 1.0, h) * (1.0 - deep);
	body = mix(body, vec3(0.36, 0.19, 0.045) * (0.7 + 0.5 * grain), gilt);
	vec3 off = vec3(dot(paint, vec3(0.3, 0.6, 0.1))) * 0.16 * mix(0.4, 1.0, h) + 0.006;
	ALBEDO = mix(mix(body, paint * 0.05, eye * (1.0 - lit)), off, dead) * (1.0 - 0.9 * crack);
	METALLIC = max(metal, gilt * 0.9) * (1.0 - eye) * (1.0 - 0.7 * dead);
	ROUGHNESS = mix(0.78, 0.42, max(gilt, metal * h)) + 0.12 * grain;
	SPECULAR = 0.3;
	vec3 lean = vec3(dFdx(h), dFdy(h), 0.0) * 0.55 * (1.0 - eye);
	EMISSION = paint * eye * lit * (3.0 + 0.7 * sin(TIME * 3.0 + p.x * 4.0));
	if (!FRONT_FACING) {
		ALBEDO = vec3(0.012, 0.008, 0.006);
		EMISSION = vec3(0.0);
		METALLIC = 0.0;
		NORMAL = -NORMAL;
	} else {
		NORMAL = normalize(NORMAL - vec3(clamp(lean.x, -0.7, 0.7), clamp(lean.y, -0.7, 0.7), 0.0));
	}
}
