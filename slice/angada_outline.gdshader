shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, shadows_disabled, cull_back;
stencil_mode read, write, compare_not_equal, 1;
// A warm glow of Angada's shape wherever a trunk or a wall hides him, so the
// player never loses him and the world never has to vanish.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
global uniform vec3 hero_chest;
uniform vec4 glow : source_color = vec4(1.0, 0.62, 0.22, 1.0);

void fragment() {
	if (distance(CAMERA_POSITION_WORLD, hero_chest) < 6.9) discard; // in talks and scenes who stands before him simply stands before him
	float raw = texture(depth_tex, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw, 1.0);
	float hidden = (v.z / v.w) - VERTEX.z; // how far in front of him the thing is
	vec3 at = (INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz;
	// his own arms and back, and whatever he touches, do not count as hiding him
	if (hidden < 0.5 || length(at - hero_chest) < 0.8) discard;
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = glow.rgb;
	ALPHA = 0.10 + 0.85 * smoothstep(0.35, 0.85, rim); // a line of gold, and only a breath of it inside
}
