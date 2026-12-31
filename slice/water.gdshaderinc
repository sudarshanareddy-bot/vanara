// What all water of the game has in common: rivers, sea, ponds, bowls, streams and falls (slice/water.gd dresses them).
// One looks into it: the ground below is bent by the waves, takes the colour of the depth and carries moving light.
// Needs mood.gdshaderinc for `weather`. The pictures come from tools/look/water_sheet.py.
uniform sampler2D water_n : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D water_f : repeat_enable, filter_linear_mipmap_anisotropic; // foam, light on the bottom, soft clouds
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform vec3 drinks = vec3(0.62, 0.17, 0.15); // how much of each colour a metre of it swallows
uniform vec3 body = vec3(0.012, 0.075, 0.068); // its own colour where it is deep
uniform float milky = 0.28; // how soon one no longer sees the bottom

vec2 bumps_at(vec2 p) { vec3 n = texture(water_n, p).rgb; return (n.xy * 2.0 - 1.0); }

// The slope of the waves, carried along by the current without ever being torn out of shape.
vec2 waves_at(vec2 p, vec2 flow, float t) {
	float a = fract(t * 0.35);
	float b = fract(t * 0.35 + 0.5);
	vec2 pa = p - flow * (a - 0.5) / 0.35;
	vec2 pb = p - flow * (b - 0.5) / 0.35 + 0.37;
	vec2 one = bumps_at(pa * 0.21 + t * vec2(0.021, 0.013)) * 0.75 + bumps_at(pa.yx * 0.071 - t * vec2(0.008, 0.011)) * 0.8;
	vec2 two = bumps_at(pb * 0.21 + t * vec2(0.021, 0.013)) * 0.75 + bumps_at(pb.yx * 0.071 - t * vec2(0.008, 0.011)) * 0.8;
	return mix(one, two, abs(a * 2.0 - 1.0));
}

// How much lace of foam lies here: thin threads for a small `much`, a full white for 1.
float lace(vec2 p, vec2 flow, float t, float much) {
	float a = fract(t * 0.35);
	float b = fract(t * 0.35 + 0.5);
	float one = texture(water_f, (p - flow * (a - 0.5) / 0.35) * 0.23).r;
	float two = texture(water_f, (p - flow * (b - 0.5) / 0.35) * 0.23 + 0.41).r;
	float f = mix(one, two, abs(a * 2.0 - 1.0));
	return smoothstep(1.0 - much, 1.0 - much + 0.12 + 0.3 * much, f) * smoothstep(0.0, 0.08, much);
}

// Drops of rain draw rings on it.
vec2 rings(vec2 p, float t, float rain) {
	vec2 sum = vec2(0.0);
	if (rain < 0.02) return sum;
	for (int l = 0; l < 3; l++) {
		vec2 q = p * (1.5 + 0.55 * float(l)) + float(l) * vec2(3.7, 1.9);
		vec2 c = floor(q);
		float beat = t * 1.15 + fract(sin(dot(c, vec2(41.3, 289.1))) * 43758.5);
		vec3 r = fract(sin(vec3(dot(c, vec2(127.1, 311.7)), dot(c, vec2(269.5, 183.3)), dot(c, vec2(419.2, 371.9))) + floor(beat) * 1.7) * 43758.5);
		if (r.z > rain * 1.1) continue;
		float age = fract(beat);
		vec2 d = q - c - 0.3 - 0.4 * r.xy;
		float far = length(d) + 1e-4;
		float x = far - age * 0.42;
		sum += d / far * sin(x * 46.0) * exp(-x * x * 260.0) * (1.0 - age) * smoothstep(0.5, 0.36, far);
	}
	return sum * 0.75;
}

// The old way of drawing (machines without Vulkan, the cloud's pictures) counts depth from -1 to 1: without this all water is black there.
float depth_ndc(float z) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return z * 2.0 - 1.0;
#else
	return z;
#endif
}

// What one sees through it. deep: metres from the surface straight down; path: metres the look goes through water.
vec3 through(vec2 suv, mat4 inv_proj, mat4 inv_view, vec3 vertex, vec3 at, vec2 slope, float t, out float deep, out float path) {
	vec4 v = inv_proj * vec4(suv * 2.0 - 1.0, depth_ndc(texture(depth_tex, suv).r), 1.0);
	path = max(vertex.z - v.z / v.w, 0.0);
	vec2 bent = suv + slope * clamp(path * 0.5, 0.0, 1.0) * 0.55 / max(-vertex.z, 2.0);
	vec4 w = inv_proj * vec4(bent * 2.0 - 1.0, depth_ndc(texture(depth_tex, bent).r), 1.0);
	if (vertex.z - w.z / w.w > 0.02) { v = w; } else { bent = suv; } // never what stands before the water
	vec3 bottom = (inv_view * vec4(v.xyz / v.w, 1.0)).xyz;
	path = distance(vertex, v.xyz / v.w);
	deep = max(at.y - bottom.y, 0.0);
	vec3 seen = textureLod(screen_tex, bent, 0.0).rgb;
	vec2 q = bottom.xz + slope * 0.15;
	float rays = min(texture(water_f, q * 0.26 + t * vec2(0.021, 0.012)).g, texture(water_f, q.yx * 0.23 - t * vec2(0.015, 0.023)).g);
	seen *= 1.0 + (rays * rays * 14.0 - 0.18) * smoothstep(0.03, 0.35, deep) * exp(-deep * 0.55) * (1.0 - 0.9 * weather.w) * (1.0 - 0.8 * weather.x);
	return seen * exp(-drinks * path);
}

// The own colour of the water over so much depth.
vec3 own(float path) { return body * (1.0 - exp(-path * milky * 3.0)); }

vec3 foam_white(vec2 p) { return vec3(0.80, 0.86, 0.85) * (0.82 + 0.18 * texture(water_f, p * 0.9).r); }
