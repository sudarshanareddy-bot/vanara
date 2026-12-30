shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
// see slice/gold_arc.gd
uniform float heart_ = 1.0;
uniform vec3 tint = vec3(1.45, 0.68, 0.08);

float dice(float x) { return fract(sin(x * 127.1) * 43758.5); }
float grain(float x) { float i = floor(x); return mix(dice(i), dice(i + 1.0), smoothstep(0.0, 1.0, fract(x))); }

void fragment() {
	float u = UV.x;
	float life = COLOR.a;
	// hairs that run along the way of the blow, a little uneven along their length
	float hair = grain(u * 9.0 + 3.0) * 0.6 + grain(u * 25.0) * 0.4 + (grain(UV.y * 2.2 + floor(u * 9.0) * 7.0) - 0.5) * 0.25;
	float gone = 1.0 - life;
	float torn = smoothstep(gone * 1.25 - 0.30, gone * 1.25 + 0.02, hair);
	float shape = smoothstep(0.0, 0.45, u) * smoothstep(1.0, 0.95, u);
	float heart = exp(-pow((u - 0.84) / 0.085, 2.0)) * smoothstep(0.35, 1.0, life);
	vec3 amber = tint * tint * vec3(0.30, 0.42, 0.5);
	vec3 gold = tint;
	vec3 pale = mix(tint * 1.35, tint + vec3(0.55, 0.92, 0.77), heart_);
	float rich = clamp(shape * (0.35 + 0.65 * hair) * (0.45 + 0.55 * life) * 1.25, 0.0, 1.0);
	ALBEDO = mix(mix(amber, gold, rich), pale, heart);
	ALPHA = clamp(shape * torn * mix(0.55, 0.95, smoothstep(0.3, 0.8, u)) * smoothstep(0.0, 0.25, life), 0.0, 1.0);
}
