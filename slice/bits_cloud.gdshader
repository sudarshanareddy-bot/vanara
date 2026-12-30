shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, shadows_disabled, specular_disabled, depth_draw_never;
// The soft pieces of slice/bits.gd: dust and smoke (kind 0), a burst that begins as fire and
// ends as smoke (1), a tongue of flame (2). Each is one card that faces the eye and is eaten
// away by noise as it ages, so it tears and thins out and never fades like a blot.
//   columns of the instance: velocity | birth, life, size | fall, drag, floor | start
//   custom: chance 0..1, turns a second, -, thickness

#include "res://slice/flame.gdshaderinc"
uniform float now = 0.0;
uniform int kind = 0;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec3 tint;
varying float age;
varying float luck;
varying float thick;
varying vec3 sky; // up, a little to the eye: a card has no back

void vertex() {
	vec3 v0 = MODEL_MATRIX[0].xyz;
	float t = now - MODEL_MATRIX[1].x;
	float life = MODEL_MATRIX[1].y;
	float size = MODEL_MATRIX[1].z;
	float fall = MODEL_MATRIX[2].x;
	float drag = max(MODEL_MATRIX[2].y, 0.01);
	vec3 at = MODEL_MATRIX[3].xyz;
	age = t / life;
	luck = INSTANCE_CUSTOM.x;
	thick = INSTANCE_CUSTOM.w;
	tint = max(COLOR.r, max(COLOR.g, COLOR.b)) > 1.001 || kind > 0 ? COLOR.rgb : pow(COLOR.rgb, vec3(2.2));
	if (t < 0.0 || age >= 1.0) {
		VERTEX = vec3(0.0, 0.0, 10.0); // behind the eye
	} else {
		float s = (1.0 - exp(-drag * t)) / drag;
		vec3 way = vec3(v0.x * s, max(v0.y * s - 0.5 * fall * t * t, MODEL_MATRIX[2].z), v0.z * s);
		vec4 c = VIEW_MATRIX * vec4(at + way, 1.0);
		float near = smoothstep(0.3, 4.5, length(c.xyz)); // none grows huge before the lens
		vec2 p = VERTEX.xy;
		if (kind == 2) { // it stands along its way, and licks upward
			vec3 vel = v0 * exp(-drag * t) + vec3(0.0, 1.5 - fall * t, 0.0);
			vec2 up = (VIEW_MATRIX * vec4(vel, 0.0)).xy;
			up = length(up) > 0.05 ? normalize(up) : vec2(0.0, 1.0);
			float big = size * smoothstep(0.0, 0.12, age) * mix(1.0, 0.7, age) * near;
			c.xy += (vec2(up.y, -up.x) * p.x * 1.1 + up * (p.y + 0.35) * 1.9) * big;
		} else {
			float a = luck * 40.0 + INSTANCE_CUSTOM.y * 1.2 * s;
			float big = size * 2.6 * mix(0.45, 1.15, 1.0 - pow(1.0 - age, 2.2)) * near;
			c.xy += mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p * big;
			c.xyz -= normalize(c.xyz) * size * 0.45; // out of the ground a little
		}
		VERTEX = c.xyz;
	}
	sky = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz + vec3(0.0, 0.0, 0.35));
	NORMAL = sky;
}

void fragment() {
	NORMAL = sky;
	vec2 p = UV * 2.0 - 1.0;
	vec2 off = vec2(luck * 7.3, luck * 3.1);
	if (kind == 2) {
		vec4 f = flame_tongue(noise, UV, age, luck, tint);
		ALBEDO = vec3(0.0);
		EMISSION = f.rgb;
		ALPHA = f.a;
	} else {
		float big = texture(noise, p * 0.17 + off).r;
		float small = texture(noise, p * 0.42 - off + vec2(0.0, age * 0.12)).r;
		float r = length(p);
		float eaten = mix(0.05, 1.0, age * age);
		float body = (1.0 - r) * 1.25 + (big - 0.5) * 1.7 + (small - 0.5) * 0.8 - eaten;
		float a = smoothstep(0.0, 0.34, body) * smoothstep(1.0, 0.8, r);
		// pale crowns, darker bellies: the lump over this spot against the lump here
		vec2 up = normalize((VIEW_MATRIX * vec4(0.35, 1.0, 0.0, 0.0)).xy + vec2(0.0, 0.0001));
		float crown = clamp(0.5 + (big - texture(noise, (p + up * 0.45) * 0.17 + off).r) * 2.2 + dot(p, up) * 0.35, 0.0, 1.0);
		if (kind == 1) {
			float hot = 1.25 - age * 2.6 + (small - 0.5) * 1.5 + (big - 0.5) * 0.8 - r * 0.35;
			vec3 soot = vec3(0.030, 0.024, 0.022) * mix(0.6, 1.7, crown);
			vec3 c = mix(vec3(0.0), tint * vec3(0.40, 0.18, 0.15), smoothstep(-0.05, 0.22, hot));
			c = mix(c, tint, smoothstep(0.18, 0.48, hot));
			c = mix(c, mix(tint, vec3(1.8, 1.5, 0.95), 0.7), smoothstep(0.62, 1.05, hot));
			ALBEDO = soot * (1.0 - smoothstep(0.0, 0.3, hot));
			EMISSION = c;
			ALPHA = a * mix(0.62, 0.96, smoothstep(0.0, 0.4, hot)) * thick;
		} else {
			ALBEDO = tint * mix(0.22, 0.43, crown); // the sun of this game is strong
			EMISSION = tint * 0.10 * mix(0.5, 1.2, crown); // light goes through it
			ALPHA = a * 0.58 * thick;
		}
	}
	ROUGHNESS = 1.0;
}
