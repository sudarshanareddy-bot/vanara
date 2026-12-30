// One tongue of flame on a card: uv.y 0 at its foot, 1 at its tip. age 0..1, luck 0..1.
// Returns colour and how solid it is. Used by slice/bits_cloud.gdshader and slice/tongue.gdshader.
vec4 flame_tongue(sampler2D noise_, vec2 uv, float age, float luck, vec3 tint) {
	float y = uv.y;
	float px = uv.x * 2.0 - 1.0;
	float sway = texture(noise_, vec2(luck * 5.0, y * 0.22 - age * 0.9 + luck)).r - 0.5;
	float lick = texture(noise_, vec2(px * 0.22 + luck * 9.0, y * 0.30 - age * 1.3)).r;
	float x = abs(px + sway * 1.5 * y);
	float body = 0.62 * pow(max(1.0 - y, 0.0), 0.75) * smoothstep(0.0, 0.22, y) - x * 0.8 + (lick - 0.5) * 0.75 * (0.3 + y);
	body -= age * age * 0.42;
	vec3 c = mix(tint * vec3(0.42, 0.22, 0.2), tint, smoothstep(0.03, 0.17, body));
	c = mix(c, mix(tint, vec3(1.8, 1.55, 1.0), 0.72), smoothstep(0.18, 0.42, body)) * 1.1;
	return vec4(c, smoothstep(0.0, 0.07, body) * (1.0 - smoothstep(0.7, 1.0, age)) * 0.95);
}
