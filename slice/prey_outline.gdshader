shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, shadows_disabled, cull_back;
// The guard under Angada's tree, seen through leaves and boughs: a red shape, brightest at
// its rim, only where something hides him (canopy.gd).
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec4 glow : source_color = vec4(1.0, 0.30, 0.20, 1.0);

void fragment() {
	float raw = texture(depth_tex, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw, 1.0);
	if (v.z / v.w - VERTEX.z < 0.6) discard; // his own arms do not hide him
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = glow.rgb;
	ALPHA = 0.3 + 0.6 * rim;
}
