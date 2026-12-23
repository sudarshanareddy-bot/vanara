shader_type spatial;
render_mode cull_disabled;
// Moves animals that came without a skeleton. Legs swing from the hip and fold
// at the knee, the neck bends down to graze, wings beat, a peacock's fan
// shivers. Everything is worked out from where a point sits on the standing
// animal, with +z forwards.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform float painted = 0.0; // 1: colours are stored in the mesh itself
uniform vec3 tint : source_color = vec3(1.0);
uniform float hip = 0.6;
uniform float front = 0.2;
uniform float back = -0.4;
uniform float split = 0.0;
uniform float neck_y = 0.8;
uniform float neck_z = 0.3;
uniform float wing = 0.0; // half width of the body, for birds in flight
uniform float fan = 0.0;
instance uniform float phase = 0.0; // where it is in its step or wing beat
instance uniform float gait = 0.0; // 0 stands, 1 walks, 2 runs
instance uniform float graze = 0.0; // 1: nose in the grass

varying float feather; // 1 on a peacock's raised fan

vec2 turn(vec2 v, float a) {
	return vec2(v.x * cos(a) - v.y * sin(a), v.x * sin(a) + v.y * cos(a));
}

void vertex() {
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	feather = 0.0;
	if (wing > 0.0) {
		float out_x = max(abs(p.x) - wing, 0.0);
		float a = (sin(phase) * 0.75 - 0.45) * smoothstep(0.0, 0.06, out_x);
		a += (sin(phase - 0.9) * 0.35) * smoothstep(0.08, 0.3, out_x); // the tips trail behind
		vec2 v = turn(vec2(abs(p.x) - wing * 0.8, p.y - hip * 1.6), a);
		if (out_x > 0.0) {
			p.x = sign(p.x) * (v.x + wing * 0.8);
			p.y = v.y + hip * 1.6;
		}
		p.y -= sin(phase) * 0.03 * gait;
		// on the ground the wings lie folded along the back
		float shut = 1.0 - clamp(gait, 0.0, 1.0);
		vec3 q = VERTEX;
		float past = max(abs(q.x) - wing, 0.0);
		q.x = sign(q.x) * min(abs(q.x), wing + past * 0.12);
		q.z -= past * 0.75;
		q.y -= past * 0.12;
		p = mix(p, q, shut);
	} else if (fan > 0.0) {
		float high = smoothstep(0.5, 1.6, length(p.xy - vec2(0.0, 0.5))) * step(p.z, 0.25);
		feather = smoothstep(0.55, 0.75, length(p.xy - vec2(0.0, 0.5)));
		p.x += sin(TIME * 11.0 + p.x * 9.0) * 0.012 * high * fan;
		p.z += sin(TIME * 1.3 + p.x * 2.0) * 0.05 * high;
	} else {
		float run = clamp(gait - 1.0, 0.0, 1.0);
		float go = clamp(gait, 0.0, 1.0);
		float fore = step(split, p.z);
		float right = step(0.0, p.x);
		// walking: each leg a quarter apart; running: the pairs gather and stretch
		float beat = phase + mix(fore * 1.57 + right * 3.14, fore * 2.6 + right * 0.5, run);
		float leg = 1.0 - smoothstep(hip * 0.7, hip * 1.08, p.y);
		float hz = mix(back, front, fore);
		float swing = sin(beat) * mix(0.34, 0.75, run) * go;
		float lift = max(cos(beat), 0.0) * mix(0.5, 1.0, run) * go;
		// the knee first, then the whole leg
		float shin = 1.0 - smoothstep(hip * 0.34, hip * 0.56, p.y);
		vec2 k = turn(vec2(p.z - hz, p.y - hip * 0.45), -lift * shin * mix(1.0, -1.0, fore) * -1.0);
		p.z = mix(p.z, k.x + hz, shin);
		p.y = mix(p.y, k.y + hip * 0.45, shin);
		vec2 l = turn(vec2(p.z - hz, p.y - hip), swing * leg);
		p.z = l.x + hz;
		p.y = l.y + hip;
		// neck and head
		float bend = smoothstep(0.0, 0.32, (p.z - neck_z) + max(p.y - neck_y, 0.0) * 0.8) * step(hip * 0.8, p.y);
		float down = bend * (graze * 2.0 + (sin(phase * 2.0) * 0.05 * go) + sin(TIME * 0.7) * 0.03);
		vec2 h = turn(vec2(p.z - neck_z, p.y - neck_y), -down);
		p.z = h.x + neck_z;
		p.y = h.y + neck_y;
		n.zy = turn(n.zy, -down);
		// the body rises and falls, the ribs breathe
		p.y += (abs(sin(phase)) * 0.03 * go + sin(phase) * 0.09 * run) * (1.0 - leg * (1.0 - run));
		p.x *= 1.0 + 0.012 * sin(TIME * 2.2) * (1.0 - leg);
	}
	VERTEX = p;
	NORMAL = n;
}

void fragment() {
	vec3 c = painted > 0.5 ? COLOR.rgb : texture(albedo_tex, UV).rgb;
	c *= tint;
	ALBEDO = mix(c, c * vec3(5.5, 6.5, 4.0) + vec3(0.01, 0.035, 0.02), feather); // the eyes of the fan shine
	ROUGHNESS = painted > 0.5 ? 0.6 : 0.85;
	SPECULAR = 0.25;
}
