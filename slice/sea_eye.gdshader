shader_type spatial;
// A large quiet animal's eye: dark, a brown ring, a long pupil. "to": where it looks.
uniform float r = 0.19;
uniform vec2 to = vec2(0.0);
varying vec3 at;
void vertex() { at = VERTEX / r; }
void fragment() {
	vec2 p = at.xy - to * 0.7;
	float d = length(p);
	vec3 c = mix(vec3(0.16, 0.075, 0.025), vec3(0.34, 0.19, 0.06), smoothstep(0.25, 0.55, d));
	c = mix(c, vec3(0.035, 0.028, 0.025), smoothstep(0.62, 0.78, d));
	c = mix(c, vec3(0.004), smoothstep(0.34, 0.27, length(p * vec2(0.62, 1.0))));
	ALBEDO = c;
	EMISSION = vec3(0.8, 0.85, 0.85) * smoothstep(0.13, 0.08, length(at.xy - vec2(0.22, 0.34))) * step(0.0, at.z);
	ROUGHNESS = 0.06;
}
