shader_type spatial;
render_mode unshaded, blend_add, cull_back, shadows_disabled;
// The moment a blow lands: light runs along his edges, and the body itself only warms.
// He keeps his shape; he never turns into a pale paper figure.
uniform float amount = 0.0;

void fragment() {
	// a steep curve: bodies of flat planes would light up whole planes at a time
	float edge = smoothstep(0.55, 0.95, 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0));
	ALBEDO = vec3(1.0, 0.68, 0.42);
	ALPHA = amount * mix(0.05, 0.9, edge);
}
