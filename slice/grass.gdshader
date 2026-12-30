shader_type spatial;
render_mode cull_disabled, specular_disabled, skip_vertex_transform;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/brush.gdshaderinc"
// Meadow grass. Each clump takes its root colour from the same map as the
// ground shader, so grass and earth read as one surface. It sways in the wind
// and bends where somebody treads on it.
uniform sampler2D mask : repeat_enable, filter_linear_mipmap;
uniform vec3 low_a : source_color = vec3(0.15, 0.24, 0.07);
uniform vec3 low_b : source_color = vec3(0.29, 0.37, 0.11);
uniform float regrow = 0.0; // 1: grows only once the rakshasas have gone
uniform float bloom = 0.0; // 1: meadow flowers
varying vec3 tone;
varying float up;
varying float sick;
varying float glad;
varying float petal;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = UV.y;
	// close to the camera (cliff tops) blades sink away instead of looming
	float loom = smoothstep(4.0, 9.0, distance(root, INV_VIEW_MATRIX[3].xyz));
	w = root + (w - root) * mix(0.15, 1.0, loom);
	sick = blight(root.xz);
	glad = wave(root.xz);
	// under the shadow it droops and thins; burnt ground bears nothing; flowers close
	float grown = mix(1.0, 0.8, sick);
	if (regrow > 0.5 || bloom > 0.5) grown = 1.0 - smoothstep(0.05, 0.6, sick);
	float live = alive(root.xz); // where water has come back it stands tall
	w = root + (w - root) * (grown + glad * 0.35 + live * 0.9);
	float tall = w.y - root.y;
	// wind: long slow gusts over the meadow, a quick flutter at the tips
	float gust = texture(mask, root.xz * 0.018 + vec2(TIME * 0.022, TIME * 0.013)).r - 0.35;
	float flut = sin(TIME * 2.6 + root.x * 1.7 + root.z * 2.3 + UV.x * 6.0);
	vec2 lean = vec2(0.8, 0.6) * (gust * 0.9 + flut * 0.05) * min(weather.z, 2.2) * up * up * 0.5;
	// a clump he treads on goes over the way he went, and swings back
	float luck = own_number(root.xz);
	vec3 trod = touched(root.xz, luck);
	lean += trod.xz * trod.y * mix(0.45, 0.85, luck) * up;
	w.xz += lean * max(tall, 0.0) * 1.6;
	w.y -= (dot(lean, lean) * 0.5 + abs(trod.y) * 0.3 * up) * max(tall, 0.0);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	// lit like the ground it stands on, so the meadow never glitters
	NORMAL = normalize((VIEW_MATRIX * vec4(mix(vec3(0.0, 1.0, 0.0), normalize(vec3(NORMAL.x, 0.6, NORMAL.z)), 0.25), 0.0)).xyz);
	float m = texture(mask, root.xz * 0.03).r;
	tone = mix(low_a, low_b, smoothstep(0.3, 0.7, m)) * mix(0.85, 1.15, COLOR.r);
	tone = mix(tone, mix(vec3(0.045, 0.105, 0.018), vec3(0.13, 0.21, 0.035), smoothstep(0.3, 0.7, m)) * mix(0.8, 1.3, COLOR.r), live);
	petal = bloom * COLOR.b;
	if (petal > 0.5) tone = INSTANCE_CUSTOM.rgb * mix(0.8, 1.0, COLOR.r);
	if (COLOR.g > 0.5) tone = vec3(0.75, 0.45, 0.05);
}

void fragment() {
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	vec3 c = drained(tone, sick * 0.68, vec3(1.0, 0.90, 0.66));
	c = soaked(c, weather.y * 0.45);
	ALBEDO = petal > 0.5 ? c : c * mix(0.52, 1.75, up * up);
	BACKLIGHT = c * 0.45 * up;
	EMISSION = vec3(0.30, 0.42, 0.06) * glad * up * 0.6;
	ROUGHNESS = 0.9;
}
