shader_type spatial;
// A soldier of the host (slice/extras/host.gd): one mesh drawn many times. Each corner knows two bones, and the picture
// "bones" holds every pose of every movement, one line a moment. Nothing of him is worked out by the game itself.
// INSTANCE_CUSTOM: x his own beat (0..1), y which of the four movements of his troop he does (0..1), z how tall and how dark, w how far he lags in a march
render_mode specular_schlick_ggx;
uniform sampler2D bones : filter_nearest, repeat_disable;
uniform sampler2D near_land : filter_linear, repeat_disable; // heights, one a metre
uniform sampler2D far_land : filter_linear, repeat_disable;
uniform vec4 near_at; // x, z, wide, deep
uniform vec4 far_at;
uniform float clock = 0.0;
uniform vec4 makes_way[6]; // x, z, how wide they keep away, 1 on
uniform float fps = 15.0;
instance uniform vec4 m0 = vec4(0.0, 90.0, 0.0, 90.0); // four movements: first line, how many
instance uniform vec4 m1 = vec4(0.0, 90.0, 0.0, 90.0);
instance uniform vec4 was0 = vec4(0.0, 90.0, 0.0, 90.0); // what they did before, while they change over
instance uniform vec4 was1 = vec4(0.0, 90.0, 0.0, 90.0);
instance uniform vec4 how = vec4(1.0, -1000.0, 0.0, 0.0); // x: 0 as before .. 1 the new, y: the floor they stand on (-1000: the land), z: length of a stream, w: its speed
instance uniform vec4 more = vec4(0.0); // x: the line from which on a movement is the one in which they fall, y: its length, z: 0..1 how strung out a march is, w: how many of them have gone (0..1)
instance uniform vec4 dress = vec4(0.0); // the colour of their cloth instead of saffron; w: how much
uniform float shy = 1.0; // how much they give way
varying float dark;

vec3 linear_of(vec3 c) {
	return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}

float land(vec2 p) {
	vec2 u = (p - near_at.xy) / near_at.zw;
	if (u.x > 0.0 && u.y > 0.0 && u.x < 1.0 && u.y < 1.0) {
		return textureLod(near_land, (u * near_at.zw + 0.5) / vec2(textureSize(near_land, 0)), 0.0).r;
	}
	return textureLod(far_land, (p - far_at.xy) / far_at.zw, 0.0).r;
}

mat4 bone(int b, int row) {
	vec4 x = texelFetch(bones, ivec2(b * 3, row), 0);
	vec4 y = texelFetch(bones, ivec2(b * 3 + 1, row), 0);
	vec4 z = texelFetch(bones, ivec2(b * 3 + 2, row), 0);
	return transpose(mat4(x, y, z, vec4(0.0, 0.0, 0.0, 1.0)));
}

mat4 pose(vec2 b, vec2 w, vec2 mv, float beat) {
	float f = fract(clock * fps / mv.y + beat) * mv.y;
	int a = int(mv.x) + int(f);
	int c = int(mv.x) + int(mod(floor(f) + 1.0, mv.y));
	float k = fract(f);
	if (mv.x == more.x && int(f) + 1 >= int(mv.y)) { // who has fallen does not glide up again
		k = 0.0;
	}
	mat4 m = (bone(int(b.x), a) * (1.0 - k) + bone(int(b.x), c) * k) * w.x;
	if (w.y > 0.01) {
		m += (bone(int(b.y), a) * (1.0 - k) + bone(int(b.y), c) * k) * w.y;
	}
	return m;
}

vec2 pick(vec4 a, vec4 b, float y) {
	return y < 0.25 ? a.xy : (y < 0.5 ? a.zw : (y < 0.75 ? b.xy : b.zw));
}

void vertex() {
	float beat = INSTANCE_CUSTOM.x;
	vec2 b = CUSTOM0.xy;
	vec2 w = CUSTOM0.zw;
	vec2 mv = pick(m0, m1, INSTANCE_CUSTOM.y);
	mat4 m = pose(b, w, mv, beat);
	float k = clamp(how.x * 1.6 - beat * 0.6, 0.0, 1.0); // they change over one after the other
	if (k < 1.0) {
		m = m * k + pose(b, w, pick(was0, was1, INSTANCE_CUSTOM.y), beat) * (1.0 - k);
	}
	vec3 v = (m * vec4(VERTEX, 1.0)).xyz;
	vec3 n = mat3(m) * NORMAL;
	float size = 0.93 + 0.14 * INSTANCE_CUSTOM.z;
	v *= size;
	vec3 at = MODEL_MATRIX[3].xyz; // where he stands
	mat3 turn = mat3(MODEL_MATRIX);
	vec3 ahead = turn[2];
	at -= ahead * more.z * (INSTANCE_CUSTOM.w - 0.5) * 7.0;
	float gone = step(INSTANCE_CUSTOM.w + 0.001, more.w);
	if (how.z > 0.0) { // a stream: he runs its length again and again
		float u = fract(clock * how.w / how.z + beat * 7.31 + INSTANCE_CUSTOM.w);
		at += ahead * (u - 0.5) * how.z;
		gone = max(gone, 1.0 - smoothstep(0.0, 0.02, u) * smoothstep(0.0, 0.02, 1.0 - u));
	}
	float sunk = 0.0;
	if (mv.x == more.x && more.y > 0.0) { // he has fallen: the earth takes him, and another comes from behind
		float u = fract(clock * fps / mv.y + beat) * mv.y / fps;
		float all = mv.y / fps;
		sunk = smoothstep(all - 1.3, all, u) * 0.6;
		at -= ahead * (1.0 - smoothstep(0.0, 0.8, u)) * 2.2;
	}
	for (int i = 0; i < 6; i++) { // they step aside for him and give room to whoever fights him
		vec2 off = at.xz - makes_way[i].xy;
		float far = length(off) / shy;
		if (makes_way[i].w > 0.0 && far < makes_way[i].z * 1.6) {
			at.xz += off / max(length(off), 0.05) * shy * max(0.0, makes_way[i].z - far * 0.625) * makes_way[i].w;
		}
	}
	at.y = (how.y > -999.0 ? how.y : land(at.xz)) - sunk;
	vec3 wpos = at + turn * v * (1.0 - gone);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wpos, 1.0)).xyz;
	NORMAL = normalize(n);
	dark = 0.78 + 0.34 * fract(INSTANCE_CUSTOM.z * 7.7);
	COLOR.rgb *= mix(vec3(1.0), vec3(1.06, 0.97, 0.86), fract(INSTANCE_CUSTOM.z * 3.3));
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
