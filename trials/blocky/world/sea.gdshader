shader_type spatial;
render_mode cull_disabled;
// A faceted sea: every triangle is one flat colour, with stepped foam where
// water meets stone or sand.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec3 deep : source_color = vec3(0.13, 0.30, 0.36);
uniform vec3 shallow : source_color = vec3(0.30, 0.55, 0.55);
uniform vec3 foam : source_color = vec3(1.0, 0.95, 0.86);
uniform float shine = 0.6;
uniform float hole = 0.0;
varying vec3 wp;
float wave(vec2 p, float t) {
	return 0.13 * sin(p.x * 0.10 + t * 0.9) + 0.12 * sin(p.y * 0.24 + p.x * 0.05 - t * 1.1)
		+ 0.05 * sin(p.x * 0.31 - p.y * 0.62 + t * 1.6) + 0.03 * sin(p.y * 1.1 + p.x * 0.4 + t * 1.3);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 j = vec2(sin(wp.x * 12.9 + wp.z * 78.2), sin(wp.x * 39.3 + wp.z * 11.1)) * 0.45;
	VERTEX.xz += j;
	wp.xz += j;
	float h = wave(wp.xz, TIME);
	VERTEX.y += h;
	wp.y += h;
}
void fragment() {
	if (hole > 0.0 && abs(wp.x) < hole && abs(wp.z + 40.0) < hole) discard;
	vec3 n = normalize(cross(dFdx(wp), dFdy(wp)));
	if (n.y < 0.0) n = -n;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	vec2 px = 2.0 / VIEWPORT_SIZE;
	// the farthest of the neighbours: no false foam round people standing in front
	float d = min(min(texture(depth_tex, SCREEN_UV + px).r, texture(depth_tex, SCREEN_UV - px).r), min(texture(depth_tex, SCREEN_UV + vec2(px.x, -px.y)).r, texture(depth_tex, SCREEN_UV + vec2(-px.x, px.y)).r));
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	float thick = max(0.0, -(v.z / v.w) + VERTEX.z);
	float up = max(0.15, dot(normalize(CAMERA_POSITION_WORLD - wp), vec3(0.0, 1.0, 0.0)));
	float depth = thick * up;
	vec3 c = mix(shallow, deep, smoothstep(0.1, 3.2, depth));
	float edge = 0.20 + 0.10 * sin(TIME * 1.1 + wp.x * 0.5 + wp.z * 0.4) + 0.07 * sin(wp.x * 2.3 + wp.z * 1.7);
	float f = step(depth, edge) + 0.4 * step(depth, edge * 2.4) * step(edge, depth);
	f = max(f, step(0.27, wp.y) * 0.12);
	ALBEDO = mix(c, foam, clamp(f, 0.0, 1.0) * 0.9);
	ROUGHNESS = mix(0.14, 0.9, clamp(f, 0.0, 1.0));
	SPECULAR = shine;
	ALPHA = mix(0.90, 1.0, max(clamp(f, 0.0, 1.0), smoothstep(0.5, 3.0, depth)));
}
