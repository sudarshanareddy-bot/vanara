shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never, skip_vertex_transform;
// The flames of every fire that burns in one place or is carried (SliceFx.fire): a card a tongue, upright.
#include "res://slice/flame.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint = vec3(1.55, 0.50, 0.07);
varying vec2 q;
void vertex() {
	q = vec2(INSTANCE_CUSTOM.y, fract(float(INSTANCE_ID) * 0.61803));
	vec4 c = MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0);
	vec2 up = normalize((VIEW_MATRIX * vec4(sin(q.y * 40.0) * 0.18, 1.0, 0.0, 0.0)).xy + vec2(0.0, 0.0001));
	float s = length(MODEL_MATRIX[1].xyz);
	c.xy += (vec2(up.y, -up.x) * VERTEX.x + up * (VERTEX.y * 1.25)) * s;
	VERTEX = c.xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	vec4 f = flame_tongue(noise, vec2(UV.x, 1.0 - UV.y), q.x, q.y, tint);
	ALBEDO = f.rgb;
	ALPHA = f.a;
}
