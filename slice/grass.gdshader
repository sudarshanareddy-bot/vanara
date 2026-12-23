shader_type spatial;
render_mode cull_disabled, specular_disabled, skip_vertex_transform;
// Meadow grass. Each clump takes its root colour from the same map as the
// ground shader, so grass and earth read as one surface. It sways in the wind
// and parts around Angada.
uniform sampler2D mask : repeat_enable, filter_linear_mipmap;
uniform vec3 low_a : source_color = vec3(0.15, 0.24, 0.07);
uniform vec3 low_b : source_color = vec3(0.29, 0.37, 0.11);
global uniform vec3 hero_chest;
varying vec3 tone;
varying float up;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = UV.y;
	// close to the camera (cliff tops) blades sink away instead of looming
	float loom = smoothstep(4.0, 9.0, distance(root, INV_VIEW_MATRIX[3].xyz));
	w = root + (w - root) * mix(0.15, 1.0, loom);
	float tall = w.y - root.y;
	// wind: long slow gusts over the meadow, a quick flutter at the tips
	float gust = texture(mask, root.xz * 0.018 + vec2(TIME * 0.022, TIME * 0.013)).r - 0.35;
	float flut = sin(TIME * 2.6 + root.x * 1.7 + root.z * 2.3 + UV.x * 6.0);
	vec2 lean = vec2(0.8, 0.6) * (gust * 0.9 + flut * 0.05) * up * up * 0.5;
	// and it bends away from his legs
	vec2 off = root.xz - hero_chest.xz;
	float near = 1.0 - smoothstep(0.25, 1.0, length(off));
	near *= 1.0 - smoothstep(1.4, 2.2, abs(hero_chest.y - 1.1 - root.y));
	lean += normalize(off + vec2(0.001)) * near * 0.55 * up;
	w.xz += lean * max(tall, 0.0) * 1.6;
	w.y -= (dot(lean, lean) * 0.5 + near * 0.45 * up) * max(tall, 0.0);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	// lit like the ground it stands on, so the meadow never glitters
	NORMAL = normalize((VIEW_MATRIX * vec4(mix(vec3(0.0, 1.0, 0.0), normalize(vec3(NORMAL.x, 0.6, NORMAL.z)), 0.25), 0.0)).xyz);
	float m = texture(mask, root.xz * 0.03).r;
	tone = mix(low_a, low_b, smoothstep(0.3, 0.7, m)) * mix(0.85, 1.15, COLOR.r);
}

void fragment() {
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	ALBEDO = tone * mix(0.62, 1.5, up * up);
	BACKLIGHT = tone * 0.45 * up;
	ROUGHNESS = 0.9;
}
