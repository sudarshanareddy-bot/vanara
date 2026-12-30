shader_type spatial;
// The lawn of Sita's grove in a scene: grass, bare earth with old leaves round the tree, white slabs along the way.
uniform sampler2D grass_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D earth_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D slab_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec2 p;

float h2(vec2 q) { return fract(sin(dot(q, vec2(41.3, 289.1))) * 43758.5); }
float n2(vec2 q) {
	vec2 i = floor(q);
	vec2 f = fract(q);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}
void vertex() { p = VERTEX.xz; }
void fragment() {
	float n = n2(p * 0.7) * 0.6 + n2(p * 2.3) * 0.4;
	vec3 g = texture(grass_a, p / 2.6).rgb * mix(vec3(0.62, 0.86, 0.40), vec3(0.86, 0.98, 0.50), n2(p * 0.16));
	vec3 e = texture(earth_a, p / 2.2).rgb * vec3(0.92, 0.80, 0.64);
	float bare = 1.0 - smoothstep(1.6, 4.8, length(p) + n * 2.2);
	vec3 c = mix(g, e, clamp(bare, 0.0, 0.85));
	// the way: slabs with grass in their joints
	float side = p.y < 0.0 ? 1.25 : 1.05;
	float on = step(abs(p.x), side) * step(6.7, abs(p.y)) * step(p.y, 21.6) * step(-37.0, p.y);
	on = max(on, step(abs(p.y), 1.0) * step(6.7, p.x) * step(p.x, 9.6));
	vec2 u = abs(p.y) < 1.0 && p.x > 6.7 ? p.yx : p;
	vec2 cell = vec2(u.x / 1.25 + 0.5 * mod(floor(u.y / 0.9), 2.0), u.y / 0.9);
	vec2 f = abs(fract(cell) - 0.5);
	float joint = max(smoothstep(0.452, 0.478, f.x), smoothstep(0.435, 0.470, f.y));
	float k = on * (1.0 - joint * 0.95) * (1.0 - 0.7 * smoothstep(0.62, 0.78, n));
	vec3 s = texture(slab_a, u / 2.0 + h2(floor(cell))).rgb * mix(0.82, 1.0, h2(floor(cell) + 5.0));
	c = mix(c, s, k);
	ALBEDO = c;
	NORMAL_MAP = mix(texture(grass_n, p / 2.6).rgb, vec3(0.5, 0.5, 1.0), k);
	NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = mix(0.95, 0.42, k);
	SPECULAR = mix(0.2, 0.5, k);
}
