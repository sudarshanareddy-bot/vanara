// The whole picture painted in dabs (slice/fx/paint_memory.gd): broad ones underneath, small ones on
// top, each with the colour the world has at its middle. It spreads from `heart`, dab by dab.
shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform float amount = 0.0; // 0: the world as it is, 1: all of it painted
uniform vec2 heart = vec2(0.5); // where it begins, in the picture (0..1)
uniform float dots = 190.0; // small dabs from top to bottom
uniform float shows = 0.36; // how much of the true picture shows through the paint
uniform float glow = 0.10; // the remembered world is a little warmer and fuller

float h1(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

vec2 h2(vec2 p) {
	return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453);
}

// The nearest dab of a layer: its colour, how far inside it we are (1 middle, 0 rim), how far it lies from the heart.
vec3 dab(vec2 uv, float n, float aspect, float t, out float inside, out float reach) {
	vec2 p = uv * vec2(aspect, 1.0) * n + 0.37;
	vec2 c = floor(p);
	float best = 9.0;
	vec2 at = c;
	vec2 id = c;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 k = c + vec2(float(i), float(j));
			vec2 o = h2(k);
			vec2 q = k + 0.5 + (o - 0.5) * 0.8 + 0.05 * sin(t * 0.5 + o.yx * 6.2831);
			float d = distance(p, q);
			if (d < best) {
				best = d;
				at = q;
				id = k;
			}
		}
	}
	vec2 cuv = (at - 0.37) / n / vec2(aspect, 1.0);
	float r = h1(id + 7.0);
	vec3 col = texture(screen, cuv).rgb * (0.94 + 0.12 * r);
	inside = smoothstep(0.56 + 0.10 * r, 0.44 + 0.10 * r, best);
	reach = distance(cuv * vec2(aspect, 1.0), heart * vec2(aspect, 1.0)) + (h1(id + 3.0) - 0.5) * 0.22;
	return col;
}

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec3 here = texture(screen, SCREEN_UV).rgb;
	float in_u;
	float reach_u;
	float in_t;
	float reach_t;
	vec3 under = dab(SCREEN_UV, dots * 0.42, aspect, TIME, in_u, reach_u);
	vec3 top = dab(SCREEN_UV, dots, aspect, TIME + 9.0, in_t, reach_t);
	float spread = amount * (aspect + 0.6);
	vec3 c = mix(here, under * 0.96, step(reach_u, spread - 0.08) * (0.55 + 0.45 * in_u));
	c = mix(c, top, in_t * step(reach_t, spread));
	float painted = step(reach_u, spread - 0.08);
	float grey = dot(c, vec3(0.299, 0.587, 0.114));
	vec3 full = mix(vec3(grey), c, 1.0 + glow * 2.0) * vec3(1.0 + glow * 0.5, 1.0, 1.0 - glow * 0.5);
	c = mix(c, full, painted);
	c = mix(c, here, shows * painted);
	COLOR = vec4(mix(here, c, step(0.0005, amount)), 1.0);
}
