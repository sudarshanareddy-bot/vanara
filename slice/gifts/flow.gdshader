shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never, skip_vertex_transform;
// Brush strokes that run through the air (flow.gd): pale heart, full colour, dark rim, and
// they tear into thin lines behind. NORMAL holds the way the stroke runs, UV2.x half its width.
uniform vec3 tint = vec3(1.0);
uniform float heart = 0.8;  // how pale the middle is
uniform float dark = 0.4;   // of the rim; 1: no rim
uniform float much = 0.9;
uniform float age = 0.0;
uniform float tail = 0.55;  // how long the stroke is, as a share of its way
uniform float torn = 1.0;
uniform float loops = 0.0;  // above 0: it runs for ever, so many times a second
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec2 own; // luck, late

void vertex() {
	own = COLOR.rg;
	vec3 c = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 way = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 side = cross(way, normalize(c));
	float l = length(side);
	float scale = length(MODEL_MATRIX[1].xyz);
	VERTEX = c + (l > 0.02 ? side / l : vec3(1.0, 0.0, 0.0)) * (UV.x * 2.0 - 1.0) * UV2.x * mix(0.55, 1.0, smoothstep(0.0, 0.5, l)) * scale;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	float u = UV.y;
	float edge = abs(UV.x * 2.0 - 1.0);
	float back; // 0 at the head of the stroke, 1 at the end of its tail
	if (loops > 0.0) {
		back = fract(TIME * loops - u + own.r * 5.0);
		back = clamp(back / max(tail, 0.05), 0.0, 1.0);
	} else {
		float head = age * (1.0 + tail + own.g) - own.g;
		back = (head - u) / tail;
	}
	float hair = texture(noise, vec2(UV2.y * 0.045 + own.r * 3.7, UV.x * 0.55 + own.r * 9.1)).r;
	float cut = mix(0.12, 0.74, clamp(back, 0.0, 1.0)) * torn;
	float a = smoothstep(0.0, 0.05, back) * smoothstep(1.0, 0.55, back) * smoothstep(cut - 0.10, cut + 0.10, hair);
	float lean = mix(1.0, 0.35, smoothstep(0.14, 0.0, back)); // it comes to a point in front
	edge /= lean;
	a *= smoothstep(1.0, 0.72, edge) * smoothstep(0.0, 0.05, u) * smoothstep(1.0, 0.93, u);
	vec3 c = mix(tint * dark, tint, smoothstep(0.95, 0.45, edge));
	ALBEDO = mix(c, mix(tint, vec3(1.45), 0.7), smoothstep(0.55, 0.05, edge) * heart * (1.0 - 0.6 * clamp(back, 0.0, 1.0)));
	ALPHA = a * much * smoothstep(1.2, 4.0, -VERTEX.z);
}
