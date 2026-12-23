shader_type spatial;
render_mode cull_back;
// One layer of a vanara's fur (see angada_fur.gdshader for the idea). The fur
// falls the way hair falls: down along the body, whatever he is doing.
// Vertex colour: r = length (1 = 5 cm). tail > 0: the mesh is a tail, bent here.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0);
uniform float layer = 0.5; // 0 skin .. 1 tips
uniform float density = 900.0;
uniform float tail = 0.0; // how long, metres
uniform vec3 tail_col : source_color = vec3(0.2, 0.08, 0.03);
uniform float phase = 0.0;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void vertex() {
	if (tail > 0.0) {
		// UV.y runs from root to tip: hangs back and down, and curls up at the end
		vec3 at = vec3(0.0);
		vec3 dir = vec3(0.0, 0.0, -1.0);
		float s = 0.0;
		for (int i = 0; i < 16; i++) {
			if (s >= UV.y) {
				break;
			}
			float d = min(1.0 / 16.0, UV.y - s);
			s += d;
			float up = mix(-1.15, 1.35, smoothstep(0.0, 1.0, s)) + 0.10 * sin(TIME * 1.4 + phase + s * 3.0);
			float side = s * (0.5 * sin(TIME * 0.8 + phase - s * 2.2) + 0.25);
			dir = vec3(sin(side) * cos(up), sin(up), -cos(side) * cos(up));
			at += dir * d * tail;
		}
		vec3 right = normalize(cross(dir, vec3(0.0, 1.0, 0.01)));
		vec3 over = cross(right, dir);
		NORMAL = right * VERTEX.x + over * VERTEX.y;
		VERTEX = at + NORMAL * VERTEX.z;
	}
	float len = COLOR.r * 0.05;
	vec3 down = normalize((vec4(0.0, -1.0, 0.0, 0.0) * MODEL_MATRIX).xyz);
	vec3 lie = down - NORMAL * dot(down, NORMAL);
	VERTEX += NORMAL * len * layer * 0.6 + lie * len * layer * layer * 0.95;
	NORMAL = normalize(NORMAL + lie * 0.35 * layer);
}

void fragment() {
	vec2 uv = tail > 0.0 ? vec2(UV.x * 60.0, UV.y * tail * 300.0) : UV * density;
	vec2 id = floor(uv);
	float px = max(length(dFdx(uv)), length(dFdy(uv)));
	float h = hash(id);
	float clump = hash(floor(uv * 0.22) + 7.0);
	float tall = mix(0.35, 1.0, h) * mix(0.7, 1.0, clump);
	float r = length(fract(uv) - 0.5);
	float strand = step(layer, tall) * step(r, mix(0.78, 0.22, layer / max(tall, 0.01)));
	// far away single strands are smaller than a pixel: use whole tufts instead
	float tuft = step(layer, mix(0.35, 0.95, hash(floor(uv * 0.3))));
	float keep = mix(strand, tuft, smoothstep(0.7, 1.4, px));
	if (layer > 0.0 && (keep < 0.5 || COLOR.r < 0.03)) {
		discard;
	}
	vec3 c = tail > 0.0 ? mix(tail_col, tail_col * 0.35, smoothstep(0.72, 0.95, UV.y)) : texture(albedo_tex, UV, 1.0).rgb;
	c *= tint;
	ALBEDO = c * mix(0.85, 1.2, h) * mix(0.88, 1.12, clump) * mix(0.6, 1.7, layer);
	ROUGHNESS = 0.82;
	SPECULAR = 0.22;
	BACKLIGHT = c * 0.35 * layer;
	EMISSION = vec3(0.5, 0.55, 0.6) * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * 0.1 * layer;
	AO = mix(0.5, 1.0, layer);
	AO_LIGHT_AFFECT = 0.6;
}
