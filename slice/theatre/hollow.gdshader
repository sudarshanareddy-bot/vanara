shader_type spatial;
render_mode cull_disabled;
// Old gold outside, darkness inside: armour with nobody in it. Bands and small bosses are beaten into it.
varying vec3 p;

void vertex() {
	p = VERTEX;
}

void fragment() {
	float band = smoothstep(0.38, 0.5, abs(fract(p.y * 9.0) - 0.5));
	float worn = 0.5 + 0.5 * sin(p.x * 23.0 + sin(p.y * 31.0) * 2.0) * sin(p.z * 19.0 + p.y * 13.0);
	ALBEDO = mix(vec3(0.33, 0.18, 0.045), vec3(0.09, 0.045, 0.02), band * 0.75 + worn * 0.2);
	METALLIC = 0.75;
	ROUGHNESS = mix(0.42, 0.66, max(band, worn * 0.6));
	if (!FRONT_FACING) {
		ALBEDO = vec3(0.012, 0.009, 0.008);
		METALLIC = 0.0;
		ROUGHNESS = 1.0;
		SPECULAR = 0.0;
	}
}
