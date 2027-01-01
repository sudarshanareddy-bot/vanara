shader_type spatial;
// Spilled oil (oil_trail.gd): a flat puddle with an uneven edge. Fresh oil is golden and wet; on the thief's own way a light
// runs along it, drop after drop, the way he went. INSTANCE_CUSTOM.x: metres along the trail, .y: a number of its own.
render_mode depth_draw_opaque;
uniform float fresh = 1.0;
uniform float runs = 0.0;
varying float s;
varying float own;
void vertex() {
	s = INSTANCE_CUSTOM.x;
	own = INSTANCE_CUSTOM.y;
}
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float a = atan(p.y, p.x);
	float edge = 0.80 + 0.10 * sin(a * 3.0 + own * 6.28) + 0.07 * sin(a * 5.0 - own * 11.0);
	float r = length(p);
	if (r > edge) discard;
	float rim = smoothstep(edge * 0.55, edge, r);
	vec3 wet = mix(vec3(0.40, 0.155, 0.010), vec3(0.10, 0.032, 0.003), rim);
	vec3 dull = vec3(0.040, 0.030, 0.021) * (0.85 + 0.3 * fract(own * 7.0));
	ALBEDO = mix(dull, wet, fresh);
	ROUGHNESS = mix(1.0, 0.24, fresh);
	SPECULAR = mix(0.1, 0.45, fresh);
	float wave = pow(0.5 + 0.5 * sin(TIME * 3.2 - s * 0.42), 10.0) * runs;
	EMISSION = vec3(1.0, 0.45, 0.05) * fresh * (0.10 + 1.1 * wave);
}
