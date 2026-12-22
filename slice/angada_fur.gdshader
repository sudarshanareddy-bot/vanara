shader_type spatial;
render_mode cull_back;
// One layer of fur. The same light mesh is drawn several times, each a little
// further out (layer 0..1); strands thin out towards their tips.
// Vertex colour: r = length (1 = 5 cm), g,b = which way the fur lies.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform float layer = 0.5;
uniform float density = 620.0;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void vertex() {
	float len = COLOR.r * 0.05;
	vec2 f = COLOR.gb * 2.0 - 1.0;
	vec3 lie = TANGENT * f.x + cross(NORMAL, TANGENT) * f.y;
	VERTEX += NORMAL * len * layer * 0.62 + lie * len * layer * layer * 1.1;
	NORMAL = normalize(NORMAL + lie * 0.35 * layer);
}

void fragment() {
	vec2 uv = UV * density;
	vec2 id = floor(uv);
	float px = max(length(dFdx(uv)), length(dFdy(uv)));
	float h = hash(id);
	float clump = hash(floor(uv * 0.22) + 7.0);
	float tall = mix(0.35, 1.0, h) * mix(0.7, 1.0, clump);
	float r = length(fract(uv) - 0.5);
	float strand = step(layer, tall) * step(r, mix(0.75, 0.22, layer / max(tall, 0.01)));
	// far away single strands are smaller than a pixel: use whole tufts instead
	float tuft = step(layer, mix(0.35, 0.95, hash(floor(uv * 0.3))));
	float keep = mix(strand, tuft, smoothstep(0.7, 1.4, px));
	if (keep < 0.5 || COLOR.r < 0.03) {
		discard;
	}
	vec3 c = texture(albedo_tex, UV, 1.0).rgb;
	float tint = mix(0.85, 1.2, h) * mix(0.9, 1.12, clump);
	ALBEDO = c * vec3(1.3, 1.3, 1.28) * tint * mix(0.5, 1.75, layer);
	ROUGHNESS = 0.8;
	SPECULAR = 0.25;
	BACKLIGHT = c * 0.35 * layer;
	// same sky-lit edge as the skin
	EMISSION = vec3(0.5, 0.55, 0.6) * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * 0.12 * layer;
	AO = mix(0.45, 1.0, layer);
	AO_LIGHT_AFFECT = 0.6;
}
