shader_type spatial;
// The hide of the great fish of the sea (sea_beast.gd): pale stars on a dark back, folds under the throat, wet. The spine
// bends here: the wave of a swimming whale runs from the shoulders to the tail.
render_mode cull_disabled;
uniform float amp = 0.0;
uniform float phase = 0.0;
uniform float turn = 0.0;
uniform float arch = 0.0;
uniform float breath = 0.0;
uniform float sore = -99.0; // where the ring has rubbed
uniform float stars = 1.0;
varying vec3 at;
void vertex() {
	at = VERTEX;
	float k = max(1.6 - VERTEX.z, 0.0);
	float w = min(k / 7.9, 1.0);
	VERTEX.xy *= 1.0 + breath * 0.045 * smoothstep(-4.0, -0.5, VERTEX.z) * smoothstep(2.6, 0.8, VERTEX.z);
	VERTEX.y += amp * w * w * sin(phase + VERTEX.z * 0.42) * 2.2 - arch * k * k * 0.05;
	VERTEX.x += turn * k * k * 0.05;
}
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
void fragment() {
	NORMAL = normalize(cross(dFdy(VERTEX), dFdx(VERTEX)));
	vec3 c = pow(COLOR.rgb, vec3(2.2));
	float under = COLOR.a;
	vec2 q = vec2(UV.x * 26.0, at.z * 2.1);
	vec2 cell = floor(q);
	vec2 mid = vec2(hash(cell), hash(cell + 7.7)) * 0.5 + 0.25;
	float big = 0.10 + 0.17 * hash(cell + 3.1);
	c = mix(c, vec3(0.42, 0.55, 0.52), stars * (1.0 - under) * 0.75 * smoothstep(big, big - 0.07, length(fract(q) - mid)) * step(0.35, hash(cell + 1.3)));
	float fold = smoothstep(0.30, 0.46, abs(fract(UV.x * 34.0) - 0.5));
	c *= mix(1.0, 0.55, stars * fold * smoothstep(0.75, 1.0, under) * smoothstep(-1.2, 0.2, at.z));
	c *= 0.86 + 0.28 * hash(floor(vec2(UV.x * 60.0, at.z * 5.0)));
	c = mix(c, vec3(0.23, 0.045, 0.035), 0.75 * smoothstep(0.34, 0.10, abs(at.z - sore) + 0.08 * sin(UV.x * 60.0)));
	ALBEDO = c;
	ROUGHNESS = 0.42;
	SPECULAR = 0.45;
}
