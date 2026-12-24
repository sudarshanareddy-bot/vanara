shader_type sky;
uniform vec3 top : source_color = vec3(0.40, 0.62, 0.74);
uniform vec3 mid : source_color = vec3(0.62, 0.77, 0.80);
uniform vec3 low : source_color = vec3(0.93, 0.79, 0.62);
uniform vec3 glow : source_color = vec3(1.0, 0.52, 0.18);
void sky() {
	float h = max(EYEDIR.y, 0.0);
	vec3 c = mix(low, mid, smoothstep(0.0, 0.20, h));
	c = mix(c, top, smoothstep(0.12, 0.75, h));
	float s = max(dot(EYEDIR, LIGHT0_DIRECTION), 0.0);
	c += glow * pow(s, 6.0) * 0.18 * (1.0 - h);
	c += vec3(1.0, 0.75, 0.4) * pow(s, 60.0) * 0.6;
	if (!AT_CUBEMAP_PASS) c = mix(c, vec3(3.0, 2.3, 1.3), smoothstep(0.9985, 0.9990, s));
	COLOR = c;
}
