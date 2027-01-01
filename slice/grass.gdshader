shader_type spatial;
render_mode cull_disabled, specular_disabled, skip_vertex_transform;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/brush.gdshaderinc"
#include "res://slice/wind.gdshaderinc"
#include "res://slice/soil.gdshaderinc"
// Meadow grass. Each clump takes its root colour from the same map as the
// ground shader, so grass and earth read as one surface. It sways in the wind
// and bends where somebody treads on it.
uniform sampler2D mask : repeat_enable, filter_linear_mipmap;
uniform vec3 low_a : source_color = vec3(0.15, 0.24, 0.07);
uniform vec3 low_b : source_color = vec3(0.29, 0.37, 0.11);
uniform float soil_much = 0.0; // how much of the land is open earth
uniform float regrow = 0.0; // 1: grows only once the rakshasas have gone
uniform float bloom = 0.0; // 1: meadow flowers
varying vec3 tone;
varying float up;
varying float sick;
varying float glad;
varying float petal;
varying float burnt;
varying float laid;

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
	grown *= 1.0 - 0.97 * smoothstep(0.35, 0.8, open_soil(mask, root.xz, soil_much)) * (1.0 - alive(root.xz));
	float live = alive(root.xz); // where water has come back it stands tall
	w = root + (w - root) * (grown + glad * 0.35 + live * 0.9);
	float tall = w.y - root.y;
	// wind: long slow gusts over the meadow, a quick flutter at the tips
	// wind: the same gusts that run through the trees, each clump a little late in its own way, a flutter at the tips
	float luck = own_number(root.xz);
	float gust = gust_at(root.xz - WIND_WAY * luck * 2.0);
	float flut = sin(TIME * (2.2 + luck) + root.x * 1.7 + root.z * 2.3 + UV.x * 6.0);
	vec2 lean = WIND_WAY * (gust * 0.62 - 0.08 + flut * (0.04 + 0.05 * gust)) * min(wind_force(), 1.6) * up * up * 0.5;
	// a clump somebody treads on goes over the way he went, and swings back
	vec3 trod = touched(root.xz, luck);
	lean += trod.xz * trod.y * mix(0.45, 0.85, luck) * up;
	// under something heavy it lies flat, each clump its own way, and rises slowly; rain weighs it down; fire leaves stubble
	vec2 lasts = lasting(root.xz);
	burnt = lasts.y;
	laid = lasts.x;
	float a = luck * 6.2832;
	lean += vec2(sin(a), cos(a)) * lasts.x * 0.55 * up;
	w.y -= max(tall, 0.0) * max(max(lasts.x * 0.72, weather.y * 0.16), burnt * 0.55);
	tall = w.y - root.y;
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
	c = mix(c, vec3(0.035, 0.03, 0.025), burnt * 0.92);
	c = mix(c, c * 1.45 + vec3(0.035, 0.035, 0.0), laid * 0.6); // grass that lies flat shows its pale side
	ALBEDO = petal > 0.5 ? c : c * mix(0.52, 1.75, up * up);
	BACKLIGHT = c * 0.45 * up;
	EMISSION = vec3(0.30, 0.42, 0.06) * glad * up * 0.6;
	ROUGHNESS = 0.9;
}
