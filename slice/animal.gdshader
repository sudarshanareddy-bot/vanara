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
uniform vec2 splits = vec2(-99.0); // the same for the left and the right side, when its feet stand unevenly
uniform vec4 stride = vec4(0.0); // how far each leg already leans: left hind, left fore, right hind, right fore
uniform float cross_z = 99.0; // a left hand that reaches over the middle, in front of this
uniform vec2 nape = vec2(1.0, 0.45); // y and z where the head sits on the neck
uniform float neck_y = 0.8;
uniform float neck_z = 0.3;
uniform float wing = 0.0; // half width of the body, for birds in flight
uniform float fan = 0.0;
instance uniform float phase = 0.0; // where it is in its step or wing beat
instance uniform float gait = 0.0; // 0 stands, 1 walks, 2 runs
instance uniform float graze = 0.0; // 1: nose in the grass; for a bird, how hard it beats its wings

varying float feather; // 1 on a peacock's raised fan

vec2 turn(vec2 v, float a) {
	return vec2(v.x * cos(a) - v.y * sin(a), v.x * sin(a) + v.y * cos(a));
}

void vertex() {
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	feather = 0.0;
	if (wing > 0.0) {
		// the model stands with its wings raised by about 55 degrees, so "level" is a turn of -0.95.
		// graze is how hard it beats: 0 glides on level wings, 1 is a full stroke
		vec2 joint = vec2(wing * 0.8, hip * 1.6);
		float past = max(abs(p.x) - wing, 0.0);
		float s = length(vec2(abs(p.x), p.y) - joint) * step(0.0001, past); // how far out along the wing
		float up = sin(phase);
		float a = -0.95 + mix(0.12, 0.14 + up * 0.62, graze);
		vec2 v = turn(vec2(abs(p.x), p.y) - joint, a * smoothstep(0.0, 0.02, past));
		// the hand trails behind the arm, and is drawn in a little on the way up
		float hand = smoothstep(0.07, 0.2, s);
		vec2 w = turn(v - vec2(0.07, 0.0), sin(phase - 1.0) * 0.3 * graze * hand) + vec2(0.07, 0.0);
		v = mix(v, w, hand);
		v.x *= 1.0 - 0.22 * hand * max(cos(phase), 0.0) * graze;
		vec3 fly = p;
		if (past > 0.0) {
			fly.x = sign(p.x) * (v.x + joint.x);
			fly.y = v.y + joint.y;
			fly.z -= s * (0.12 + 0.35 * max(cos(phase), 0.0) * graze) - 0.01; // swept back on the way up
			fly.y -= (p.z - 0.02) * cos(phase) * -0.25 * graze * smoothstep(0.02, 0.12, s); // and twisted
		}
		if (past <= 0.0) { // the feet are drawn up under the tail
			float foot = (1.0 - smoothstep(0.03, 0.085, p.y)) * smoothstep(-0.095, -0.075, p.z);
			fly.y += foot * 0.05;
			fly.z -= foot * 0.075;
		}
		fly.y -= up * 0.012 * graze;
		// on the ground or a bough the wings lie folded along its sides
		vec3 sit = p;
		if (past > 0.0) {
			sit.x = sign(p.x) * (wing * 0.95 + 0.004 - s * 0.06);
			sit.y = joint.y - 0.022 + (p.z - 0.03) * 0.3 - s * 0.1;
			sit.z = 0.03 + (p.z - 0.03) * 0.35 - s * 0.75;
			n = normalize(vec3(sign(p.x), 0.35, 0.0));
		}
		p = mix(sit, fly, clamp(gait, 0.0, 1.0));
	} else if (fan > 0.0) {
		float high = smoothstep(0.5, 1.6, length(p.xy - vec2(0.0, 0.5))) * step(p.z, 0.25);
		feather = smoothstep(0.55, 0.75, length(p.xy - vec2(0.0, 0.5)));
		p.x += sin(TIME * 11.0 + p.x * 9.0) * 0.012 * high * fan;
		p.z += sin(TIME * 1.3 + p.x * 2.0) * 0.05 * high;
	} else {
		float run = clamp(gait - 1.0, 0.0, 1.0);
		float go = clamp(gait, 0.0, 1.0);
		float right = step(0.0, p.x) * (1.0 - step(cross_z, p.z) * step(p.y, hip * 0.6));
		float cut = splits.x < -98.0 ? split : mix(splits.x, splits.y, right) - (splits.x < -98.0 ? 0.0 : (p.y / hip) * mix(0.14, 0.02, right));
		float fore = step(cut, p.z);
		float lean = mix(mix(stride.x, stride.y, fore), mix(stride.z, stride.w, fore), right);
		// walking: each leg a quarter apart; running: the pairs gather and stretch
		float beat = phase + mix(fore * 1.57 + right * 3.14, fore * 2.6 + right * 0.5, run);
		float leg = 1.0 - smoothstep(hip * 0.7, hip * 1.08, p.y);
		leg *= 1.0 - smoothstep(hip * 0.42, hip * 0.7, abs(p.z - (fore > 0.5 ? front : back))) * smoothstep(hip * 0.6, hip * 0.85, p.y); // the belly is no leg
		float hz = mix(back, front, fore);
		float swing = sin(beat) * mix(0.34, 0.75, run) * go - lean * go;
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
		float nod = bend * ((sin(phase * 2.0) * 0.05 * go) + sin(TIME * 0.7) * 0.03);
		// grazing: the neck reaches down and forward, the head bends back up from it
		float g = smoothstep(0.0, 1.0, graze);
		vec2 base = vec2(neck_z, neck_y);
		vec2 top = nape.yx;
		vec2 along = normalize(top - base);
		float head = smoothstep(-0.07, 0.08, dot(vec2(p.z, p.y) - top, along)) * step(0.001, bend);
		vec2 h = vec2(p.z, p.y);
		h = mix(h, turn(h - top, 1.15 * g) + top, head);
		h = base + (h - base) + along * clamp(dot(h - base, along), 0.0, 0.3) * 0.75 * g * bend;
		float down = bend * 2.0 * g + nod;
		h = turn(h - base, -down) + base;
		p.z = h.x;
		p.y = h.y;
		n.zy = turn(n.zy, -down + 1.15 * g * head);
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
