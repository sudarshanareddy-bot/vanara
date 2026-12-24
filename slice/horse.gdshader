shader_type spatial;
render_mode cull_disabled;
// A horse without bones: the legs, neck, tail are bent here, joint by joint.
// All places are in metres in the resting body, facing +z.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float hair = 0.0;
uniform float beat = 0.0; // where in the stride, in turns
uniform float gait = 0.0; // 0 stands, 1 full gallop
varying vec3 rest;

void hinge(inout vec3 p, inout vec3 n, vec2 at, float a) {
	float c = cos(a);
	float s = sin(a);
	p.yz = at + mat2(vec2(c, s), vec2(-s, c)) * (p.yz - at);
	n.yz = mat2(vec2(c, s), vec2(-s, c)) * n.yz;
}

void vertex() {
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	rest = p;
	float side = step(0.0, p.x);
	bool fore = p.z > -0.1;
	float ph = fore ? 0.5 + side * 0.13 : side * 0.12;
	float x = TAU * (beat + ph);
	float fwd = max(0.0, -cos(x)); // while the hoof is in the air, coming forward
	if (hair < 0.5) {
		float inner = smoothstep(0.0, 0.14, abs(p.x));
		if (fore) {
			float w = smoothstep(1.5, 1.0, p.y) * inner * smoothstep(0.1, 0.35, p.z);
			hinge(p, n, vec2(0.27, 0.5), smoothstep(0.34, 0.2, rest.y) * fwd * 1.1 * gait);
			hinge(p, n, vec2(0.77, 0.6), smoothstep(0.86, 0.68, rest.y) * fwd * 1.5 * gait);
			hinge(p, n, vec2(1.5, 0.66), w * (sin(x) * 0.62 - 0.12) * gait);
		} else {
			float w = smoothstep(1.55, 1.0, p.y) * inner * smoothstep(-0.25, -0.5, p.z);
			hinge(p, n, vec2(0.25, -0.67), smoothstep(0.32, 0.18, rest.y) * fwd * 1.0 * gait);
			hinge(p, n, vec2(0.7, -0.84), smoothstep(0.8, 0.6, rest.y) * (0.25 * sin(x) - fwd * 0.75) * gait);
			hinge(p, n, vec2(1.45, -0.72), w * (sin(x) * 0.6 + fwd * 0.25) * gait);
		}
	}
	// the neck stretches forward at a gallop and nods with the stride
	float neck = smoothstep(0.75, 1.45, rest.z) * smoothstep(1.2, 1.7, rest.y);
	hinge(p, n, vec2(1.6, 0.85), neck * mix(sin(TIME * 0.9) * 0.05, -0.22 + sin(TAU * beat) * 0.12, gait));
	if (hair > 0.5) {
		float down = clamp(1.95 - rest.y, 0.0, 1.8);
		if (rest.z < -0.9) { // the tail streams behind
			hinge(p, n, vec2(1.9, -1.1), smoothstep(0.0, 0.5, down) * (gait * 0.85 + sin(TAU * beat - down * 2.0) * 0.14 * gait));
			p.x += sin(TIME * 1.7 - down * 1.6) * 0.09 * down;
		} else { // the mane lifts
			float hang = smoothstep(0.0, 0.25, abs(rest.x));
			p.x += rest.x * hang * gait * (0.35 + 0.25 * sin(TAU * beat + rest.z * 4.0));
			p.z -= hang * gait * 0.12;
		}
	}
	VERTEX = p;
	NORMAL = n;
}

void fragment() {
	vec4 t = texture(tex, UV);
	vec3 c = t.rgb * tint;
	ROUGHNESS = 0.62;
	if (hair > 0.5) {
		ALPHA = t.a;
		ALPHA_SCISSOR_THRESHOLD = 0.4;
		ROUGHNESS = 0.8;
	} else {
		// red war cloth with a gold hem, a breast strap and a bridle
		float low = 1.02 + 0.05 * abs(fract(rest.z * 7.0) - 0.5);
		float in_z = 0.5 - abs(rest.z + 0.12);
		float edge = min(in_z, rest.y - low);
		if (edge > 0.0) {
			bool hem = edge < 0.05 || (edge > 0.07 && edge < 0.085);
			c = hem ? vec3(0.85, 0.52, 0.12) : vec3(0.32, 0.025, 0.02) * (0.8 + 0.35 * step(0.5, fract((rest.z + rest.y) * 9.0)) * step(0.5, fract((rest.z - rest.y) * 9.0)));
			METALLIC = hem ? 0.7 : 0.0;
			ROUGHNESS = hem ? 0.38 : 0.85;
		}
		float strap = abs(rest.y - 1.42 + (rest.z - 0.4) * 0.12);
		float band = min(strap, abs(rest.z - 1.72 - (rest.y - 1.95) * 0.2));
		if (rest.z > 0.36 && (strap < 0.028 && rest.z < 1.2 || rest.z > 1.5 && band < 0.02 && rest.y > 1.5)) {
			c = vec3(0.85, 0.52, 0.12);
			METALLIC = 0.7;
			ROUGHNESS = 0.38;
		}
	}
	ALBEDO = c;
	SPECULAR = 0.35;
}
