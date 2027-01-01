shader_type spatial;
// Rocks, torn trees and arrows over a battlefield (slice/extras/host.gd): each flies its bow again and again.
// INSTANCE_CUSTOM: x, y, z from where it leaves to where it comes down; w when
render_mode specular_schlick_ggx;
uniform float clock = 0.0;
uniform float every = 3.07; // seconds from one throw to the next
uniform float secs = 1.9; // in the air
uniform float high = 7.0;
uniform float leaves = 0.55; // seconds into the throw at which it leaves the hand
uniform float spin = 4.0; // 0: an arrow, it points where it flies
uniform float share = 1.0; // how many of them fly
uniform vec3 tint : source_color = vec3(0.42, 0.38, 0.33);
varying float shade;

void vertex() {
	float t = fract(clock / every + INSTANCE_CUSTOM.w) * every - leaves;
	float u = clamp(t / secs, 0.0, 1.0);
	float on = (t > 0.0 && t < secs && fract(INSTANCE_CUSTOM.w * 9.7) <= share) ? 1.0 : 0.0;
	vec3 to = INSTANCE_CUSTOM.xyz;
	vec3 at = MODEL_MATRIX[3].xyz + to * u + vec3(0.0, high * 4.0 * u * (1.0 - u), 0.0);
	mat3 turn = mat3(MODEL_MATRIX);
	if (spin > 0.0) {
		float a = t * spin;
		turn = turn * mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(a), sin(a)), vec3(0.0, -sin(a), cos(a)));
	} else {
		vec3 z = normalize(to + vec3(0.0, high * 4.0 * (1.0 - 2.0 * u), 0.0));
		vec3 x = normalize(cross(vec3(0.0, 1.0, 0.0), z));
		turn = mat3(x, cross(z, x), z);
	}
	VERTEX = (inverse(MODEL_MATRIX) * vec4(at + turn * VERTEX * on, 1.0)).xyz;
	NORMAL = normalize(inverse(mat3(MODEL_MATRIX)) * (turn * NORMAL));
	shade = 0.8 + 0.4 * fract(INSTANCE_CUSTOM.w * 5.1);
}

void fragment() {
	ALBEDO = tint * shade;
	ROUGHNESS = 0.95;
}
