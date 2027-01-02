shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, shadows_disabled, cull_back;
stencil_mode read, write, compare_not_equal, 2;
// A foe who hunts Angada or fights him, seen through trees, rocks and walls: a red line round his shape, only where
// something hides him (canopy.gd). Whoever has noticed nothing stays hidden.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
global uniform vec3 hero_chest;
uniform vec4 glow : source_color = vec4(1.0, 0.13, 0.07, 1.0);

void fragment() {
	if (distance(CAMERA_POSITION_WORLD, hero_chest) < 6.9) discard; // not in talks and scenes
	float raw = texture(depth_tex, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw, 1.0);
	if (v.z / v.w - VERTEX.z < 1.3) discard; // his own arms, or the man beside him, do not hide him
	vec3 at = (INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz;
	if (length(at - hero_chest) < 1.5) discard; // Angada in front of him is no wall
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = glow.rgb;
	ALPHA = 0.10 + 0.85 * smoothstep(0.35, 0.85, rim);
}
