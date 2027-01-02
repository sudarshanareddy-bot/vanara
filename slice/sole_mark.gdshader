// The soft dark place under a sole that touches the ground (anim/soles.gd): the sun's shadow alone begins a finger's breadth beside the foot, and he seemed to float.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
instance uniform float press = 0.0; // 0: the foot is in the air

void vertex() {
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	v.xyz *= 1.0 - 0.035 / max(length(v.xyz), 1.0); // a little nearer to the eye, so that uneven ground does not cut it
	POSITION = PROJECTION_MATRIX * v;
}

void fragment() {
	vec2 q = (UV - 0.5) * 2.0;
	float d = 1.0 - smoothstep(0.15, 1.0, length(q));
	ALBEDO = vec3(0.02, 0.018, 0.016);
	ALPHA = d * press * 0.72;
}
