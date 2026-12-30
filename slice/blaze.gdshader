shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
// see slice/blaze.gd
instance uniform float age = 0.0; // 0 to 1

void vertex() {
	if (COLOR.r < 0.5) { // the ring runs out fast and slows down
		float r = mix(0.8, 2.0, 1.0 - pow(1.0 - age, 2.6));
		VERTEX.xz = normalize(VERTEX.xz) * (r - (1.0 - UV.x) * mix(0.22, 0.05, age));
	} else {
		VERTEX.xz *= mix(0.8, 1.25, age);
	}
}

void fragment() {
	float edge = abs(UV.x * 2.0 - 1.0);
	float a;
	if (COLOR.r < 0.5) {
		// torn, never a whole hoop
		float bite = 0.5 + 0.5 * sin(UV.y * 31.4) * sin(UV.y * 69.1 + 2.0);
		a = smoothstep(0.0, 0.8, UV.x) * smoothstep(0.85, 0.35, age) * smoothstep(age * 1.1 - 0.35, age * 1.1 + 0.1, bite);
		edge = 1.0 - UV.x;
	} else {
		float t = clamp(age * 1.25 - COLOR.g * 0.12, 0.0, 1.0);
		float front = smoothstep(0.0, 0.45, t) * 1.1; // it grows from its foot
		float foot = smoothstep(0.30, 0.95, t) * 1.1; // and goes out from there too
		a = smoothstep(front, front - 0.15, UV.y) * smoothstep(foot - 0.15, foot, UV.y) * smoothstep(1.0, 0.8, edge);
	}
	ALBEDO = mix(vec3(1.9, 1.4, 0.6), vec3(1.15, 0.45, 0.04), smoothstep(0.05, 0.6, edge));
	ALPHA = a * 0.95;
}
