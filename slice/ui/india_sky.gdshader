// The sky over the chapter map: white clouds, the rain of the third chapter, and
// the dark cloud that lies on every land Angada has not reached.
shader_type canvas_item;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec4 cam; // what is seen: from where and how much, in degrees
uniform vec2 dots = vec2(1600.0, 900.0);
uniform float unit = 1.0;
uniform float clock = 0.0;
uniform float south = 0.0; // 1: all land south of Kishkindha is dark until it is reached
uniform float north_rim = -14.0;
uniform vec4 way[11];
uniform vec4 state[11];
uniform vec4 rain; // where, how far, how strong
uniform vec3 calm; // the open chapter, where white clouds keep away: where, how far
uniform vec4 fires; // a red glow behind the dark: where, how far, how strong

float fbm(vec2 p, vec2 wind) {
	float a = texture(noise, p * 0.11 + wind).r;
	float b = texture(noise, p * 0.31 + wind * 1.8).r;
	float c = texture(noise, p * 0.83 + wind * 2.6).r;
	return a * 0.58 + b * 0.28 + c * 0.14;
}

float hash(float n) {
	return fract(sin(n * 127.1) * 43758.55);
}

float beside(vec2 p, vec2 a, vec2 b) {
	vec2 d = b - a;
	return distance(p, a + d * clamp(dot(p - a, d) / max(dot(d, d), 1e-9), 0.0, 1.0));
}

vec4 over(vec4 under, vec3 c, float a) {
	float whole = a + under.a * (1.0 - a);
	return vec4((c * a + under.rgb * under.a * (1.0 - a)) / max(whole, 1e-4), whole);
}

void fragment() {
	vec2 geo = cam.xy + UV * cam.zw;
	vec2 u = geo / unit;
	vec4 sky = vec4(0.0);

	// rain: a grey veil and slanting threads
	float r = 1.0 - smoothstep(0.45, 1.05, distance(geo, rain.xy) / rain.z + (texture(noise, u * 0.4).r - 0.5) * 0.6);
	r *= rain.w;
	if (r > 0.0) {
		float veil = fbm(u * 1.5, vec2(clock * 0.012, 0.0));
		sky = over(sky, mix(vec3(0.22, 0.27, 0.34), vec3(0.50, 0.55, 0.60), veil), r * (0.30 + 0.45 * smoothstep(0.42, 0.62, veil)));
		float blink = fract(clock * 0.17);
		sky.rgb += vec3(0.55, 0.6, 0.75) * exp(-blink * 22.0) * r;
		for (int k = 0; k < 2; k++) {
			float w = k == 0 ? 7.0 : 11.0;
			vec2 q = vec2(UV.x * dots.x + UV.y * dots.y * 0.22, UV.y * dots.y);
			float lane = floor(q.x / w) + float(k) * 311.0;
			float at = fract(q.y / (150.0 + 90.0 * hash(lane)) - clock * (1.5 + hash(lane + 7.0)) + hash(lane + 3.0));
			float thread = smoothstep(0.80, 0.98, at) * step(at, 0.985) * (1.0 - smoothstep(0.10, 0.22, abs(fract(q.x / w) - 0.5)));
			sky = over(sky, vec3(0.80, 0.90, 0.96), thread * r * 0.62);
		}
	}

	// white clouds, lit from the upper left
	vec2 wind = vec2(clock * 0.0045, clock * 0.0012);
	float n = texture(noise, u * 0.11 + wind).r * 0.72 + texture(noise, u * 0.31 + vec2(clock * 0.008, -clock * 0.002)).r * 0.28;
	float edge = texture(noise, u * 1.1 + wind * 3.0).r - 0.5;
	float white = smoothstep(0.585, 0.645, n + edge * 0.09);
	float lit = clamp((n - texture(noise, (u + vec2(0.14, 0.18)) * 0.11 + wind).r * 0.72 - texture(noise, (u + vec2(0.14, 0.18)) * 0.31 + vec2(clock * 0.008, -clock * 0.002)).r * 0.28) * 7.0 + 0.6, 0.0, 1.0);
	white *= smoothstep(0.45, 1.5, distance(geo, calm.xy) / calm.z);
	sky = over(sky, mix(vec3(0.70, 0.76, 0.82), vec3(1.0, 0.985, 0.94), lit), white * 0.78);

	// the dark
	float rough = (texture(noise, u * 0.17 + vec2(clock * 0.0016, 0.0)).r - 0.5) * 0.8 + (texture(noise, u * 0.47).r - 0.5) * 0.25;
	float dark = south * smoothstep(0.0, 1.5, geo.y - north_rim + rough * 5.0) * (1.0 - smoothstep(8.0, 11.0, abs(geo.x - 78.5) + rough * 5.0));
	float clear = 0.0;
	for (int i = 0; i < 11; i++) {
		if (state[i].x > 0.0) {
			float d = beside(geo, way[i].xy, way[i].zw) / state[i].x + rough * 1.5;
			clear = max(clear, (1.0 - smoothstep(0.75, 1.25, d)) * state[i].y);
			if (south < 0.5) {
				dark = max(dark, (1.0 - smoothstep(0.35, 1.0, distance(geo, way[i].zw) / state[i].x + rough * 1.5)) * (1.0 - state[i].y) * 0.95);
			}
		}
	}
	dark *= 1.0 - clear * south;
	if (dark > 0.005) {
		// heaps of cloud: two layers that roll past each other, lit from the upper left
		vec2 roll = vec2(clock * 0.0060, clock * 0.0022);
		float b = texture(noise, u * 0.20 + roll).r * 0.62 + texture(noise, u * 0.55 + roll * 1.9).r * 0.28 + texture(noise, u * 1.4 + roll * 3.0).r * 0.10;
		vec2 v = u + vec2(0.16, 0.22);
		float b2 = texture(noise, v * 0.20 + roll).r * 0.62 + texture(noise, v * 0.55 + roll * 1.9).r * 0.28 + texture(noise, v * 1.4 + roll * 3.0).r * 0.10;
		float up = clamp((b - b2) * 5.5 + 0.40, 0.0, 1.0);
		vec3 c = mix(vec3(0.075, 0.07, 0.125), vec3(0.37, 0.36, 0.47), up * up * 0.75 + 0.25 * smoothstep(0.35, 0.65, b));
		c += vec3(0.75, 0.17, 0.03) * fires.w * exp(-pow(distance(geo, fires.xy) / fires.z, 2.0)) * (0.55 + 0.25 * sin(clock * 1.9) + 0.2 * sin(clock * 4.7)) * smoothstep(0.70, 0.38, b);
		float beat = clock * 0.23;
		vec2 where = vec2(75.5 + 6.0 * hash(floor(beat)), -13.0 + 7.0 * hash(floor(beat) + 40.0));
		c += vec3(0.42, 0.46, 0.70) * exp(-fract(beat) * 26.0) * (1.0 + step(0.03, fract(beat)) * step(fract(beat), 0.06)) * exp(-pow(distance(geo, where) / 1.7, 2.0)) * south;
		sky = over(sky, c, smoothstep(0.12, 0.60, dark + (b - 0.5) * 0.8 * smoothstep(0.0, 0.3, dark) * (1.0 - dark)) * 0.97);
	}
	COLOR = vec4(sky.rgb, sky.a * COLOR.a);
}
