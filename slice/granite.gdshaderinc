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

vec3 granite(vec3 p, vec3 n, sampler2D noise, out float moss) {
	vec3 w = granite_weights(n);
	vec3 q = p * 0.16;
	vec3 photo = texture(stone_a, q.zy).rgb * w.x + texture(stone_a, q.xz).rgb * w.y + texture(stone_a, q.xy).rgb * w.z;
	vec3 g = p * 0.83 + 0.37; // and again five times finer: the grain one sees from near
	float grain = dot(texture(stone_a, g.zy).rgb * w.x + texture(stone_a, g.xz).rgb * w.y + texture(stone_a, g.xy).rgb * w.z, vec3(0.33));
	float lum = clamp(dot(photo, vec3(0.33)) + (grain - 0.42) * 0.75, 0.0, 1.0);
	float wide = texture(noise, p.xz * 0.017 + p.y * 0.011).r;
	float patchy = texture(noise, p.zx * 0.061 + p.y * 0.05).r;
	vec3 c = mix(vec3(0.60, 0.54, 0.50), vec3(0.70, 0.56, 0.43), smoothstep(0.35, 0.65, wide));
	c = mix(c, vec3(0.52, 0.51, 0.50), smoothstep(0.5, 0.75, patchy) * 0.7);
	c *= mix(0.62, 1.14, smoothstep(0.12, 0.62, lum));
	// rain has run down here for a thousand years
	float run = texture(noise, vec2(p.z * 0.23, p.y * 0.007 + 0.3)).r * w.x + texture(noise, vec2(p.x * 0.23, p.y * 0.007)).r * w.z;
	// in some places only: a wall striped from end to end looks like wallpaper
	float where = texture(noise, vec2(p.x + p.z, p.x - p.z) * 0.0067 + 0.4).r;
	c *= mix(1.0, 0.6, smoothstep(0.48, 0.72, run) * smoothstep(0.9, 0.5, n.y) * smoothstep(0.42, 0.60, where));
	moss = smoothstep(0.62, 0.95, n.y) * smoothstep(0.47, 0.62, patchy + (lum - 0.4) * 0.3);
	c = mix(c, vec3(0.17, 0.23, 0.07) * mix(0.6, 1.3, lum * 1.6), moss * 0.85);
	return (c * c * 0.92 + c * 0.08) * 0.74; // painted in screen colours, lit in linear ones
}

vec3 granite_bumps(vec3 p, vec3 n) {
	vec3 w = granite_weights(n);
	vec3 q = p * 0.16;
	vec3 g = p * 0.83 + 0.37;
	vec3 fine = texture(stone_n, g.zy).rgb * w.x + texture(stone_n, g.xz).rgb * w.y + texture(stone_n, g.xy).rgb * w.z;
	vec3 b = texture(stone_n, q.zy).rgb * w.x + texture(stone_n, q.xz).rgb * w.y + texture(stone_n, q.xy).rgb * w.z;
	return vec3(b.xy + (fine.xy - 0.5) * 0.8, b.z);
}
