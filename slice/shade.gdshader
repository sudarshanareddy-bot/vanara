shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, shadows_disabled;
// Laid over Angada while he is hidden: his colours sink into the shade of the
// leaves, dark and cool, and only a thin line of light keeps his outline.
uniform float k = 0.0;

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	vec3 shade = mix(vec3(0.34, 0.54, 0.58), vec3(0.85, 1.1, 1.05), rim);
	ALBEDO = mix(vec3(1.0), shade, k);
}
