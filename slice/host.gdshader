shader_type spatial;
// A soldier of the host (slice/extras/host.gd): one mesh drawn many times. Each corner knows two bones, and the picture
// "bones" holds every pose of every movement, one line a moment. Nothing of him is worked out by the game itself.
// The same sums stand in host.gd, where() and act(), for the check crowd:<level id>: change both together.
// INSTANCE_CUSTOM: x his own beat (0..1), y below the point: which of the four movements of his troop he does; before it: when a blow of Angada's felled him
// (clock x 20), z how tall and how dark, w his own pace, and how late he starts
render_mode specular_schlick_ggx;
uniform sampler2D bones : filter_nearest, repeat_disable;
uniform vec2 ready = vec2(90.0, 26.0); // the movement "ready"
uniform vec4 makes_way[10]; // x, z, how wide they keep away, how fast that one moves
uniform float fps = 15.0;
instance uniform vec4 m0 = vec4(0.0, 90.0, 0.0, 90.0); // four movements: first line, how many
instance uniform vec4 m1 = vec4(0.0, 90.0, 0.0, 90.0);
instance uniform vec4 was0 = vec4(0.0, 90.0, 0.0, 90.0); // what they did before, while they change over
instance uniform vec4 was1 = vec4(0.0, 90.0, 0.0, 90.0);
instance uniform vec4 more = vec4(0.0); // the movement in which they fall: first line, how many; and the one in which they get up
instance uniform vec4 gait = vec4(0.0, 10.0, 3.0, 0.0); // running: first line, how many, metres in one round; w: 1 somebody is near for whom they step aside, 2 they fight in pairs, 4 led by another
instance uniform vec4 dress = vec4(0.0); // the colour of their cloth instead of saffron; w: how much
uniform float shy = 1.0; // how much they give way
varying float dark;
#include "res://slice/host_march.gdshaderinc"

vec3 linear_of(vec3 c) {
	return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}

mat4 bone(int b, int row) {
	vec4 x = texelFetch(bones, ivec2(b * 3, row), 0);
	vec4 y = texelFetch(bones, ivec2(b * 3 + 1, row), 0);
	vec4 z = texelFetch(bones, ivec2(b * 3 + 2, row), 0);
	return transpose(mat4(x, y, z, vec4(0.0, 0.0, 0.0, 1.0)));
}

// f: which line of the movement, with its fraction; round: after the last comes the first
mat4 pose(vec2 b, vec2 w, vec2 mv, float f, bool round_) {
	int n = int(mv.y);
	int a = min(int(f), n - 1);
	int c = round_ ? (a + 1) % n : min(a + 1, n - 1);
	a += int(mv.x);
	c += int(mv.x);
	float k = fract(f);
	mat4 m = (bone(int(b.x), a) * (1.0 - k) + bone(int(b.x), c) * k) * w.x;
	if (w.y > 0.02) {
		m += (bone(int(b.y), a) * (1.0 - k) + bone(int(b.y), c) * k) * w.y;
	}
	return m;
}

vec2 pick(vec4 a, vec4 b, float y) {
	return y < 0.25 ? a.xy : (y < 0.5 ? a.zw : (y < 0.75 ? b.xy : b.zw));
}

float beat_of(vec2 mv, float beat) {
	return fract(clock * fps / mv.y + beat) * mv.y;
}

// what he does at his place. Who falls lies a while and gets up again, so that nobody comes from nowhere. down: 1 while he lies
mat4 act(vec2 b, vec2 w, vec4 a, vec4 c, vec4 own, out float down) {
	float y = fract(own.y);
	float since = own.y >= 1.0 ? clock - floor(own.y) / 20.0 : 1000.0; // after a blow of Angada's
	vec2 mv = pick(a, c, y);
	down = 0.0;
	float fall = more.y / fps;
	float rise = more.w / fps;
	float lies = 2.5 + 3.0 * fract(own.w * 7.7);
	float all = fall + lies + rise;
	bool pair = (int(gait.w) & 2) != 0;
	bool falls = c.zw == more.xy;
	if (since >= all && falls && (y >= 0.75 || (pair && y >= 0.25 && y < 0.5))) { // now and then he falls, or the one before him
		float long_ = all + 6.0 + 7.0 * fract(own.w * 3.3);
		float u = mod(own.y >= 1.0 ? since : clock + own.w * 50.0, long_);
		if (y >= 0.75) {
			since = u;
		} else if (u > 0.5 && u < all) { // he waits until the other is up again
			float k = smoothstep(0.5, 1.0, u) * (1.0 - smoothstep(all - 0.5, all, u));
			mat4 m = pose(b, w, ready, beat_of(ready, own.x), true);
			return k >= 1.0 ? m : m * k + pose(b, w, mv, beat_of(mv, own.x), true) * (1.0 - k);
		}
	}
	if (mv == more.xy) {
		mv = c.xy;
	}
	if (since >= all) {
		return pose(b, w, mv, beat_of(mv, own.x), true);
	}
	down = smoothstep(0.3, 0.8, since) * (1.0 - smoothstep(all - 0.5, all, since));
	mat4 m = since < fall + lies ? pose(b, w, more.xy, min(since * fps, more.y - 1.0), false) : pose(b, w, more.zw, min((since - fall - lies) * fps, more.w - 1.0), false);
	float k = smoothstep(0.0, 0.15, since) * (1.0 - smoothstep(all - 0.3, all, since));
	if (k < 1.0) {
		m = m * k + pose(b, w, mv, beat_of(mv, own.x), true) * (1.0 - k);
	}
	return m;
}

void vertex() {
	vec4 own = INSTANCE_CUSTOM;
	vec2 b = CUSTOM0.xy;
	vec2 w = CUSTOM0.zw;
	vec3 at = MODEL_MATRIX[3].xyz; // where he stands
	vec2 face = normalize(MODEL_MATRIX[2].xz);
	int flag = int(gait.w);
	float legs = 0.0; // how much of him runs
	float trod = 0.0; // metres he has gone
	float shown = 1.0;
	float k = clamp((clock - how.x) * 2.2 - own.x * 0.9, 0.0, 1.0); // they change over one after the other
	if (how.z > 0.0) { // a stream: he runs its length again and again; both ends must be out of sight
		float u = fract(clock * how.w / how.z + own.x * 7.31 + own.w);
		at.xz += face * (u - 0.5) * how.z;
		trod = u * how.z;
		legs = 1.0;
		shown = step(0.01, u) * step(u, 0.99);
	} else if ((flag & 4) != 0) {
		trod = came.x;
		legs = came.y;
	} else if (came.w > -99.0) { // a march: each on his own straight way, legs as fast as the ground goes by
		vec2 p = at.xz;
		march(own.w, p, face, legs, trod, k);
		at.xz = p;
	}
	float down = 0.0;
	mat4 m = mat4(0.0);
	float phase = fract(trod / gait.z + own.x) * gait.y;
	if (legs < 1.0) {
		if (k > 0.0) {
			m = act(b, w, m0, m1, own, down);
		}
		if (k < 1.0) {
			float down2;
			m = m * k + act(b, w, was0, was1, own, down2) * (1.0 - k);
			down = mix(down2, down, k);
		}
	}
	float aside = 0.0;
	if ((flag & 1) != 0) { // they step aside for him and give room to whoever fights him
		vec2 to = vec2(0.0);
		for (int i = 0; i < 10; i++) {
			vec2 off = at.xz - makes_way[i].xy;
			float wide = makes_way[i].z * shy;
			float far = length(off);
			if (far < wide * 1.6) {
				vec2 side = vec2(face.y, -face.x); // who runs goes round on the side on which he passes
				float by = dot(off, side);
				float along = dot(off, face) / (wide * 1.6);
				vec2 runs = side * clamp(by * 2.5, -1.0, 1.0) * max(0.0, wide * (1.0 - along * along) - abs(by));
				to += mix(off / max(far, 0.05) * max(0.0, wide - far * 0.625), runs, legs);
				aside = max(aside, min(makes_way[i].w, 1.0) * smoothstep(0.0, 0.25, wide - far * 0.625));
			}
		}
		at.xz += to * (1.0 - down);
		aside *= (1.0 - down) * (1.0 - legs);
	}
	if (aside > 0.01) {
		m = m * (1.0 - aside) + pose(b, w, gait.xy, beat_of(gait.xy, own.x), true) * aside;
	}
	if (legs > 0.0) {
		m = m * (1.0 - legs) + pose(b, w, gait.xy, phase, true) * legs;
	}
	vec3 v = (m * vec4(VERTEX, 1.0)).xyz * ((0.93 + 0.14 * own.z) * shown);
	vec3 n = mat3(m) * NORMAL;
	at.y = land(at.xz);
	mat3 turn = mat3(vec3(face.y, 0.0, -face.x), vec3(0.0, 1.0, 0.0), vec3(face.x, 0.0, face.y));
	mat3 back = transpose(mat3(MODEL_MATRIX)); // he is only turned, never stretched
	VERTEX = back * (at + turn * v - MODEL_MATRIX[3].xyz);
	NORMAL = back * (turn * normalize(n));
	dark = 0.78 + 0.34 * fract(own.z * 7.7);
	COLOR.rgb *= mix(vec3(1.0), vec3(1.06, 0.97, 0.86), fract(own.z * 3.3));
}

void fragment() {
	vec3 c = COLOR.rgb;
	float cloth = smoothstep(0.45, 0.65, c.r) * smoothstep(0.35, 0.55, (c.r - c.b) / max(c.r, 0.01)) * smoothstep(0.02, 0.10, c.r - c.g) * dress.w;
	c = mix(c, dress.rgb * (0.45 + 0.75 * max(c.r, max(c.g, c.b))), cloth);
	c = linear_of(c) * dark;
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = c;
	EMISSION = c * (edge * 0.3 + 0.07) + vec3(0.62, 0.50, 0.36) * edge * 0.35 * smoothstep(7.0, 12.0, -VERTEX.z) * clamp(1.0 - (-VERTEX.z) / 90.0, 0.0, 1.0);
	ROUGHNESS = 0.85;
}
