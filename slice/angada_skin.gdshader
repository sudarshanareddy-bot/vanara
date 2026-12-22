shader_type spatial;
// Angada's body. Same Meshy textures, read more clearly: baked contact shadows,
// sharpened colour, and fur, gold and cloth each given their own surface.
// Vertex colour: r = furry skin, g = cloth.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D mr_tex : filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform float uv_per_metre = 0.3;
uniform sampler2D ao_tex : filter_linear_mipmap;

void fragment() {
	vec3 base = texture(albedo_tex, UV).rgb;
	vec3 soft = texture(albedo_tex, UV, 2.5).rgb;
	vec3 c = max(base + (base - soft) * 0.7, base * 0.35);
	// where the one-piece cloth is pulled far apart, show plain silk, not a smear
	float uv_area = length(cross(vec3(dFdx(UV), 0.0), vec3(dFdy(UV), 0.0)));
	float area = length(cross(dFdx(VERTEX), dFdy(VERTEX)));
	float pull = 1.0 - smoothstep(0.25, 0.65, uv_area / max(area * uv_per_metre * uv_per_metre, 1e-9));
	pull *= COLOR.g;
	c = mix(c, vec3(0.30, 0.018, 0.012), pull);
	vec2 mr = texture(mr_tex, UV).gb;
	float ao = texture(ao_tex, UV).r;
	float metal = smoothstep(0.25, 0.7, mr.y) * (1.0 - pull);
	float fur = COLOR.r * (1.0 - metal);
	float cloth = COLOR.g * (1.0 - metal);
	c = mix(c, c * vec3(1.35, 1.27, 1.2), fur);
	c = mix(c, c * vec3(1.1, 0.95, 0.85), cloth);
	c = mix(c, c * vec3(1.25, 1.12, 0.85), metal);
	c *= mix(0.45, 1.0, smoothstep(0.1, 0.85, ao));
	ALBEDO = c;
	METALLIC = metal * 0.95;
	ROUGHNESS = mix(mix(max(mr.x, 0.55), 0.92, max(fur, cloth * 0.7)), clamp(mr.x, 0.24, 0.5), metal);
	SPECULAR = mix(0.45, 0.2, fur) * (1.0 - pull * 0.9);
	ROUGHNESS = mix(ROUGHNESS, 0.95, pull);
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = 1.35 * (1.0 - pull);
	AO = ao;
	AO_LIGHT_AFFECT = 0.35;
	// thin sky-lit edge so he stands clear of the ground at game distance
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = vec3(0.55, 0.62, 0.7) * edge * 0.22 * ao * (1.0 - pull);
}
