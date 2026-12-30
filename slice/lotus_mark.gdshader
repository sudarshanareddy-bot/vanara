shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_test_disabled, shadows_disabled, fog_disabled;
// The tree a jump would bring him to: a lotus of soft light lying on its leaves (canopy.gd).
uniform float shown = 0.0;
uniform vec4 light : source_color = vec4(1.0, 0.87, 0.58, 1.0);

// How far a point lies outside (above zero) one of eight petals between the two radii.
float petals(vec2 p, float turn, float from, float to, float wide) {
	float a = atan(p.y, p.x) + turn;
	float slice = TAU / 8.0;
	a = abs(mod(a + slice * 0.5, slice) - slice * 0.5);
	float r = length(p);
	float u = clamp((r - from) / (to - from), 0.0, 1.0);
	float half_wide = wide * sin(pow(u, 0.8) * PI);
	return max(a * r - half_wide, max(from - r, r - to));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float outer = petals(p, 0.0, 0.40, 0.92, 0.155);
	float inner = petals(p, TAU / 16.0, 0.36, 0.70, 0.10);
	float line = 1.0 - smoothstep(0.0, 0.035, abs(outer));
	float fill = 1.0 - smoothstep(-0.06, 0.01, outer);
	float heart = 1.0 - smoothstep(0.0, 0.03, abs(inner));
	float glow = exp(-pow((length(p) - 0.62) * 4.2, 2.0)) * 0.20;
	ALBEDO = mix(light.rgb, vec3(1.0, 0.97, 0.86), line * 0.5);
	ALPHA = clamp(line * 0.50 + fill * 0.15 + heart * 0.22 + glow, 0.0, 0.62) * shown * (1.0 - smoothstep(0.93, 1.0, length(p)));
}
