shader_type spatial;
// The banners of the host (slice/extras/host.gd). UV2.x: how far from the pole, 0 the pole itself.
render_mode cull_disabled, specular_disabled;
#include "res://slice/host_march.gdshaderinc"
uniform vec3 cloth : source_color = vec3(0.95, 0.42, 0.05);
uniform vec3 hem : source_color = vec3(0.98, 0.75, 0.15);
varying float off;

void vertex() {
	off = UV2.x;
	vec3 at = MODEL_MATRIX[3].xyz;
	vec3 v = VERTEX * (0.85 + 0.3 * INSTANCE_CUSTOM.x);
	float beat = clock * 5.0 + INSTANCE_CUSTOM.x * 40.0;
	v.z += sin(beat - off * 2.6) * 0.16 * off;
	v.y += sin(beat * 0.7 - off * 1.9) * 0.07 * off - off * off * 0.05;
	if (came.w > -99.0) { // the man beside whom it stands carries it
		vec2 p = at.xz;
		vec2 face = vec2(0.0, 1.0);
		float a;
		float c;
		float k;
		march(INSTANCE_CUSTOM.w, p, face, a, c, k);
		at.xz = p;
	}
	at.y = land(at.xz);
	// the wind is the same for all of them
	VERTEX = (inverse(MODEL_MATRIX) * vec4(at + v, 1.0)).xyz;
	NORMAL = normalize(inverse(mat3(MODEL_MATRIX)) * vec3(0.3, 0.5, -0.8));
}

void fragment() {
	float rim = step(0.86, abs(UV.y * 2.0 - 1.0)) + step(0.93, UV.x);
	ALBEDO = off > 0.0 ? mix(cloth, hem, clamp(rim, 0.0, 1.0)) : vec3(0.10, 0.055, 0.03);
	EMISSION = off > 0.0 ? cloth * 0.10 : vec3(0.0);
	ROUGHNESS = 0.9;
}
