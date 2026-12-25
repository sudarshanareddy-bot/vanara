shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, specular_disabled;
// One piece of slice/bits.gd. Its place and turn follow from its age alone.
//   columns of the instance: velocity | birth, life, size | fall, drag, floor | start
//   custom: chance 0..1, turns a second, stretch, thickness

uniform float now = 0.0;
uniform int shape = 0;
varying vec3 tint;
varying float fade;
varying vec3 round_; // of a puff: away from its middle, as if it were a ball
varying float band; // of a ring: 0 at its rims, 1 on its crest
varying float lit; // dust and foam let the light through, so they are never dark

mat3 turn(vec3 axis, float a) {
	float s = sin(a), c = cos(a), k = 1.0 - c;
	return mat3(vec3(c + axis.x * axis.x * k, axis.y * axis.x * k + axis.z * s, axis.z * axis.x * k - axis.y * s),
		vec3(axis.x * axis.y * k - axis.z * s, c + axis.y * axis.y * k, axis.z * axis.y * k + axis.x * s),
		vec3(axis.x * axis.z * k + axis.y * s, axis.y * axis.z * k - axis.x * s, c + axis.z * axis.z * k));
}

void vertex() {
	vec3 v0 = MODEL_MATRIX[0].xyz;
	float t = now - MODEL_MATRIX[1].x;
	float life = MODEL_MATRIX[1].y;
	float size = MODEL_MATRIX[1].z;
	float fall = MODEL_MATRIX[2].x;
	float drag = max(MODEL_MATRIX[2].y, 0.01);
	float low = MODEL_MATRIX[2].z;
	vec3 at = MODEL_MATRIX[3].xyz;
	float k = t / life;
	float luck = INSTANCE_CUSTOM.x;
	tint = max(COLOR.r, max(COLOR.g, COLOR.b)) > 1.001 ? COLOR.rgb : pow(COLOR.rgb, vec3(2.2)); // light is given as it is, paint as one picks it
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	lit = shape == 0 ? 0.3 : shape == 3 ? 0.2 : shape == 5 ? 0.22 : 0.0;
	fade = 1.0 - smoothstep(0.55, 1.0, k);
	if (t < 0.0 || k >= 1.0) {
		VERTEX = vec3(0.0, 0.0, 10.0); // behind the eye
	} else {
		if (shape == 6) { // lies on the ground, along its way
			n = normalize(MODEL_MATRIX[2].xyz);
			vec3 on = normalize(v0 - n * dot(v0, n));
			p = (cross(n, on) * p.x * INSTANCE_CUSTOM.z + on * p.z) * size;
		} else if (shape == 5) { // a wave over the ground
			float e = 1.0 - pow(1.0 - k, 2.6);
			float wide = size * 0.075 * (1.0 - k) * INSTANCE_CUSTOM.w;
			float r = size * e;
			float crest = p.y > 0.5 && p.y < 1.5 ? 1.0 : 0.0;
			vec3 d = vec3(p.x, 0.0, p.z);
			band = clamp(1.0 - abs(p.y - 1.0), 0.0, 1.0);
			p = d * max(r + (p.y - 1.0) * wide, 0.0) + vec3(0.0, 0.02 + crest * wide * 1.5 - 0.3 * smoothstep(0.5, 0.8, k), 0.0);
			n = normalize(d * (NORMAL.y == 0.0 && VERTEX.y > 1.0 ? 1.0 : 0.3) + vec3(0.0, 1.0, 0.0));
		} else {
			// how far it has come, slowed by the air, and once it is down it bounces a little
			float s = (1.0 - exp(-drag * t)) / drag;
			vec3 way = vec3(v0.x * s, 0.0, v0.z * s);
			float y = v0.y * s - 0.5 * fall * t * t;
			vec3 vel = v0 * exp(-drag * t) - vec3(0.0, fall * t, 0.0);
			if (y < low) {
				float hit = fall > 0.01 ? (v0.y + sqrt(max(v0.y * v0.y - 2.0 * fall * low, 0.0))) / fall : t;
				hit = min(hit, t);
				float up = 0.32 * sqrt(max(v0.y * v0.y - 2.0 * fall * low, 0.0));
				float after = t - hit;
				y = low + max(up * after - 0.5 * fall * after * after, 0.0);
				vel = vec3(vel.x, 0.02, vel.z);
			}
			way.y = y;
			vec3 axis = normalize(vec3(fract(luck * 7.31) - 0.5, fract(luck * 13.7) - 0.4, fract(luck * 29.3) - 0.5));
			float a = luck * 40.0 + INSTANCE_CUSTOM.y * 6.283 * s;
			float big;
			mat3 m = turn(axis, a);
			if (shape == 0) { // puffs swell and then melt away
				big = smoothstep(0.0, 0.22, k) * (0.75 + 0.5 * k) * sqrt(max(1.0 - k * k * k, 0.0)) * (1.0 - smoothstep(0.55, 1.0, k) * 0.75);
				big *= 1.45;
				tint *= mix(1.0, 0.82, k);
			} else if (shape == 4) { // the flash is there at once and shrinks into itself
				big = (k < 0.25 ? mix(0.55, 1.0, k * 4.0) : 1.0 - pow((k - 0.25) / 0.75, 1.5));
				m = turn(axis, luck * 40.0);
				tint = mix(vec3(3.0), tint, clamp(length(p) * 1.6 + k * 0.6, 0.0, 1.0));
			} else {
				big = min(1.0, (1.0 - k) * 3.5);
				if (shape == 3) {
					vec3 up = normalize(vel + vec3(0.0001));
					vec3 side = normalize(cross(up, abs(up.y) < 0.95 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
					m = mat3(side, up, cross(side, up));
					p.y *= 1.0 + INSTANCE_CUSTOM.z * min(length(vel) * 0.35, 6.0);
				}
			}
			big *= smoothstep(0.3, 4.5, distance(at + way, CAMERA_POSITION_WORLD)); // none grows huge before the lens
			p = m * p * size * big + way;
			n = m * n;
			round_ = (VIEW_MATRIX * vec4(m * normalize(VERTEX), 0.0)).xyz;
		}
		vec4 w = VIEW_MATRIX * vec4(at + p, 1.0);
		VERTEX = w.xyz;
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}

void fragment() {
	ALBEDO = tint;
	EMISSION = tint * lit;
	ROUGHNESS = 1.0;
}
