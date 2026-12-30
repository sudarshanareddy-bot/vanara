// The granite of the hills round Hampi: grey and rose, worn smooth, streaked
// black where rain runs down, ochre where it stays dry, moss on what lies flat
// in the shade. Shared by the boulders and by every steep piece of land, so
// that they are one rock. Needs `mask`, the soft noise of the ground.
uniform sampler2D stone_a : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D stone_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;

vec3 granite_weights(vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0));
	return w / (w.x + w.y + w.z);
}

uniform sampler2D cliff_a : source_color, repeat_enable, filter_linear_mipmap_anisotropic; // the broad lie of it: cracks and shelves
uniform sampler2D cliff_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float rock_alive = 1.0; // 0: dead grey shale, 1: as it is, 2: running wet and thick with moss
uniform vec4 rock_life = vec4(0.0); // x, z, radius: within it the rock lives, whatever rock_alive says

vec3 granite_look(sampler2D t, vec3 q, vec3 w) {
	return texture(t, q.zy).rgb * w.x + texture(t, q.xz).rgb * w.y + texture(t, q.xy).rgb * w.z;
}

vec3 granite(vec3 p, vec3 n, sampler2D noise, out float moss) {
	vec3 w = granite_weights(n);
	float wide = texture(noise, p.xz * 0.017 + p.y * 0.011).r;
	float patchy = texture(noise, p.zx * 0.061 + p.y * 0.05).r;
	// two sizes of the same cliff, one here, one there: no eye finds the repeat
	float which = smoothstep(0.42, 0.58, texture(noise, vec2(p.x + p.y * 0.7, p.z - p.y * 0.4) * 0.037 + 0.2).r);
	float broad = dot(mix(granite_look(cliff_a, p * 0.21, w), granite_look(cliff_a, p.zyx * vec3(0.093, 0.10, 0.093) + 0.4, w.zyx), which), vec3(0.33));
	float grain = dot(granite_look(stone_a, p * 0.83 + 0.37, w), vec3(0.33));
	float lum = clamp(broad * 1.55 + (grain - 0.42) * 0.8, 0.0, 1.0);
	float crack = smoothstep(0.24, 0.10, broad); // what the photo has black is deep
	vec3 c = mix(vec3(0.50, 0.455, 0.42), vec3(0.62, 0.495, 0.375), smoothstep(0.35, 0.65, wide));
	c = mix(c, vec3(0.455, 0.455, 0.45), smoothstep(0.5, 0.75, patchy) * 0.8);
	c *= mix(0.55, 1.28, smoothstep(0.15, 0.75, lum)) * (1.0 - 0.5 * crack);
	// rain has run down here for a thousand years: broad stains and thin ones, that begin and end where they like
	vec2 wall = vec2(p.z * w.x + p.x * w.z, p.y);
	wall.x += (texture(noise, vec2(wall.x * 0.03, wall.y * 0.09)).r - 0.5) * 1.6;
	float run = texture(noise, vec2(wall.x * 0.19, wall.y * 0.011 + 0.3)).r * 0.62 + texture(noise, vec2(wall.x * 0.71, wall.y * 0.027)).r * 0.38;
	float ends = texture(noise, vec2(wall.x * 0.13 + 0.5, wall.y * 0.075)).r;
	float stain = smoothstep(0.50, 0.66, run) * smoothstep(0.40, 0.62, ends) * smoothstep(0.9, 0.5, n.y);
	c *= mix(vec3(1.0), vec3(0.50, 0.51, 0.52), stain * 0.85);
	float lichen = smoothstep(0.60, 0.72, texture(noise, vec2(p.x + p.z, p.y) * 0.31).r) * smoothstep(0.5, 0.62, patchy);
	c = mix(c, vec3(0.56, 0.57, 0.46), lichen * 0.35);
	float alive = mix(rock_alive, 1.7, smoothstep(rock_life.z, rock_life.z * 0.7 - 0.01, distance(p.xz, rock_life.xy)) * step(0.01, rock_life.z));
	if (alive < 0.99) { // nothing left in it: grey shale in thin beds
		float beds = texture(noise, vec2(p.y * 0.62 + (patchy - 0.5) * 0.3, (p.x + p.z) * 0.012)).r;
		vec3 shale = vec3(0.41, 0.405, 0.40) * mix(0.55, 1.2, smoothstep(0.15, 0.75, lum)) * mix(0.72, 1.12, smoothstep(0.40, 0.60, beds)) * (1.0 - 0.5 * crack);
		c = mix(shale, c, smoothstep(0.0, 1.0, alive));
	}
	float more = max(alive - 1.0, 0.0);
	moss = smoothstep(0.62 - 0.45 * more, 0.95 - 0.45 * more, n.y + (0.5 - lum) * 0.35) * smoothstep(0.47 - 0.14 * more, 0.62 - 0.12 * more, patchy + (0.45 - lum) * 0.25 + crack * 0.15) * min(alive, 1.0);
	c *= 1.0 - 0.30 * more * smoothstep(0.40, 0.55, run); // wet
	c = mix(c, vec3(0.17, 0.23, 0.07) * mix(0.6, 1.3, lum * 1.4), moss * 0.88);
	return (c * c * 0.92 + c * 0.08) * 0.80; // painted in screen colours, lit in linear ones
}

vec3 granite_bumps(vec3 p, vec3 n) {
	vec3 w = granite_weights(n);
	vec3 fine = granite_look(stone_n, p * 0.83 + 0.37, w);
	vec3 b = granite_look(cliff_n, p * 0.21, w);
	return vec3(0.5 + (b.xy - 0.5) * 1.25 + (fine.xy - 0.5) * 0.7, b.z);
}
