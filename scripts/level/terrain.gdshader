shader_type canvas_item;
// Draws the level ground in the bold-outline flat-colour look.
// kinds: one cell per 4 px, value = kind * 20 (see terrain.gd)
// masks: r = raised (cliff or plateau), g = water, b = mud, a = vine (smooth edges)

uniform sampler2D kinds : filter_nearest;
uniform sampler2D masks : filter_linear;
uniform vec2 wsize = vec2(2400.0, 1800.0);
uniform float ch = 48.0;
uniform float tm = 0.0;

uniform vec4 c_grass : source_color = vec4(0.663, 0.820, 0.200, 1.0);
uniform vec4 c_grass2 : source_color = vec4(0.525, 0.702, 0.161, 1.0);
uniform vec4 c_top : source_color = vec4(0.500, 0.700, 0.150, 1.0);
uniform vec4 c_high : source_color = vec4(0.640, 0.800, 0.240, 1.0);
uniform vec4 c_face : source_color = vec4(0.706, 0.541, 0.369, 1.0);
uniform vec4 c_face2 : source_color = vec4(0.541, 0.392, 0.251, 1.0);
uniform vec4 c_mud : source_color = vec4(0.561, 0.416, 0.263, 1.0);
uniform vec4 c_water : source_color = vec4(0.333, 0.741, 0.902, 1.0);
uniform vec4 c_water2 : source_color = vec4(0.600, 0.860, 0.960, 1.0);
uniform vec4 c_stone : source_color = vec4(0.780, 0.740, 0.680, 1.0);
uniform vec4 c_path : source_color = vec4(0.925, 0.843, 0.612, 1.0);
uniform vec4 c_vine : source_color = vec4(0.330, 0.560, 0.160, 1.0);
uniform vec4 c_ink : source_color = vec4(0.169, 0.114, 0.078, 1.0);

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

vec4 M(vec2 wp) {
	vec2 uv = wp / wsize;
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) return vec4(1.0, 0.0, 0.0, 0.0);
	return texture(masks, uv);
}

int K(vec2 wp) {
	vec2 uv = clamp(wp / wsize, vec2(0.0), vec2(0.9999));
	return int(round(texture(kinds, uv).r * 255.0 / 20.0));
}

void fragment() {
	vec2 wp = UV * wsize;
	// hand-drawn wobble: the outline shifts a little 10 times a second
	float st = floor(tm * 10.0);
	vec2 wob = vec2(sin(wp.y * 0.045 + st * 1.7), cos(wp.x * 0.045 + st * 2.3)) * 0.9;
	vec2 p = wp + wob;

	float topE = M(p + vec2(0.0, ch)).r;
	float hereE = M(p).r;
	vec3 col;
	float ink = 0.0;
	if (topE > 0.5) {
		// raised top surface (drawn shifted up by the cliff height)
		int kt = K(p + vec2(0.0, ch));
		col = (kt == 6) ? c_high.rgb : c_top.rgb;
		float n = hash(floor((wp + vec2(0.0, ch)) / 22.0));
		vec2 cellp = fract((wp + vec2(0.0, ch)) / 22.0);
		if (n > 0.86 && cellp.y > 0.55 && cellp.y < 0.62 && abs(cellp.x - 0.5) < 0.18) col = c_grass2.rgb;
		float fw = fwidth(topE);
		if (topE < 0.5 + 2.6 * fw) ink = 1.0;
	} else if (hereE > 0.5) {
		// cliff face
		col = c_face.rgb;
		float band = mod(wp.y + hash(vec2(floor(wp.x / 30.0), 3.0)) * 10.0, 15.0);
		if (band < 1.6) col = c_face2.rgb;
		float vx = mod(wp.x + floor(wp.y / 15.0) * 13.0, 38.0);
		if (vx < 1.4 && band > 1.6) col = c_face2.rgb;
		if (hereE < 0.5 + 2.6 * fwidth(hereE)) ink = 1.0;
	} else {
		int k = K(p);
		vec4 m = M(p);
		if (k == 4) col = c_stone.rgb;
		else if (k == 7) col = c_path.rgb;
		else col = c_grass.rgb;
		if (k == 4) {
			vec2 tile = fract(wp / vec2(48.0, 32.0) + vec2(floor(wp.y / 32.0) * 0.5, 0.0));
			if (tile.x < 0.03 || tile.y < 0.05) col = mix(col, c_ink.rgb, 0.35);
		}
		if (k == 1) {
			float n = hash(floor(wp / 26.0));
			vec2 cp = fract(wp / 26.0);
			if (n > 0.8 && abs(cp.x - 0.5) < 0.2 && abs(cp.y - 0.5) < 0.04) col = c_grass2.rgb;
		}
		if (m.b > 0.5) {
			col = c_mud.rgb;
			float streak = mod(wp.y * 0.9 + sin(wp.x * 0.05) * 8.0, 26.0);
			if (streak < 2.0) col = mix(col, c_ink.rgb, 0.25);
			if (m.b < 0.5 + 2.4 * fwidth(m.b)) ink = 0.8;
		}
		if (m.a > 0.5) {
			col = c_vine.rgb;
			float vl = mod(wp.x + sin(wp.y * 0.08) * 6.0, 18.0);
			if (vl < 3.0) col = mix(col, c_ink.rgb, 0.45);
		}
		if (m.g > 0.5) {
			col = c_water.rgb;
			float w = sin(wp.x * 0.06 + tm * 1.6 + sin(wp.y * 0.04) * 2.0) + sin(wp.y * 0.11 - tm * 1.2);
			if (w > 1.55) col = c_water2.rgb;
			if (m.g < 0.5 + 2.6 * fwidth(m.g)) ink = 1.0;
			else if (m.g < 0.5 + 9.0 * fwidth(m.g)) col = mix(col, vec3(1.0), 0.35);
		}
		// cast shadow from raised ground
		if (m.g <= 0.5 && M(p + vec2(-10.0, -14.0)).r > 0.5) col *= 0.82;
	}
	COLOR = vec4(mix(col, c_ink.rgb, ink), 1.0);
}
