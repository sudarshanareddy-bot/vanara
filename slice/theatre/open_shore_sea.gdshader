shader_type spatial;
// The ocean of open_shore.gd: turquoise over the sand, deep blue far out, low waves that run up the beach with a white edge.
render_mode cull_disabled, specular_schlick_ggx;
uniform float beach = 7.0;
varying vec3 w;
varying float crest;

float swell(vec2 p, float t) {
	float far = smoothstep(beach, beach + 30.0, p.y);
	float a = sin(p.y * 0.55 + t * 0.9 + sin(p.x * 0.11) * 1.4) * mix(0.10, 0.34, far);
	float b = sin(p.y * 0.23 + p.x * 0.09 + t * 0.55) * mix(0.03, 0.30, far);
	return a + b + sin(p.x * 0.9 - p.y * 1.3 + t * 1.6) * 0.03;
}
void vertex() {
	vec3 o = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 p = VERTEX.xz + vec2(0.0, 84.0);
	float h = swell(p, TIME);
	VERTEX.y += h;
	NORMAL = normalize(vec3(swell(p - vec2(0.4, 0.0), TIME) - swell(p + vec2(0.4, 0.0), TIME), 0.8, swell(p - vec2(0.0, 0.4), TIME) - swell(p + vec2(0.0, 0.4), TIME)));
	w = vec3(p.x, h, p.y);
	crest = h;
}
void fragment() {
	float out_ = w.z - beach + sin(w.x * 0.35) * 0.7 + sin(w.x * 1.1 + 1.0) * 0.25;
	vec3 near = vec3(0.20, 0.62, 0.60);
	vec3 mid = vec3(0.05, 0.36, 0.52);
	vec3 deep = vec3(0.02, 0.17, 0.36);
	vec3 c = mix(mix(near, mid, smoothstep(1.0, 14.0, out_)), deep, smoothstep(12.0, 60.0, out_));
	float run = sin(TIME * 0.7) * 0.6;
	float foam = smoothstep(0.55, 0.0, abs(out_ + 0.4 - run));
	foam += smoothstep(0.35, 0.0, abs(out_ - 2.6 - run * 1.6 + sin(w.x * 0.8 + TIME * 0.3) * 0.3)) * 0.7;
	foam += smoothstep(0.24, 0.42, crest) * smoothstep(60.0, 8.0, out_) * 0.35;
	ALBEDO = mix(c, vec3(0.95, 0.98, 1.0), clamp(foam, 0.0, 1.0));
	ROUGHNESS = mix(0.16, 0.7, clamp(foam, 0.0, 1.0));
	SPECULAR = 0.5;
	ALPHA = clamp(smoothstep(run - 1.0, run - 0.6, out_) * mix(0.72, 1.0, smoothstep(0.0, 7.0, out_)) + foam * 0.4, 0.0, 1.0) * smoothstep(run - 1.05, run - 0.75, out_);
}
