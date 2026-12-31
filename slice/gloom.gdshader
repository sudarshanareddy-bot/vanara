shader_type spatial;
render_mode unshaded, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled;
// The dark that lies in a room without a lamp (slice/extras/stepwell.gd). A box as large as the room; for every
// point of the picture it asks how far the eye looks through the room before it meets stone or somebody, and
// darkens by that length. So the dark fills the room to its back wall, is thin at the open front, has no edge
// of its own, and whoever stands in the front of the room is still seen. A lit lamp clears it outwards from itself.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec3 half = vec3(5.0, 1.6, 3.0); // half the room
uniform vec3 colour : source_color = vec3(0.02, 0.016, 0.03);
uniform float thick = 0.32; // how much dark a metre of the room holds
uniform float most = 0.9; // the carvings of the back wall stay faintly seen
uniform float shaft = 1.0; // on which side of x the room opens to the daylight of the shaft: -1 or 1
uniform vec3 lamp = vec3(0.0);
uniform float reach = 0.0; // how far the lamp's light has spread, metres
varying vec3 at;
varying vec3 eye;

void vertex() {
	at = VERTEX;
	eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

void fragment() {
	vec3 dir = normalize(at - eye);
	vec3 inv = 1.0 / (dir + vec3(equal(dir, vec3(0.0))) * 1e-5);
	vec3 a = (-half - eye) * inv;
	vec3 b = (half - eye) * inv;
	vec3 lo = min(a, b);
	vec3 hi = max(a, b);
	float from = max(max(lo.x, lo.y), max(lo.z, 0.0));
	float to = min(hi.x, min(hi.y, hi.z));
	float raw = texture(depth_tex, SCREEN_UV).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(SCREEN_UV, raw) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, raw);
#endif
	vec4 seen = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	to = min(to, length(seen.xyz / seen.w));
	if (to <= from) discard;
	float sum = 0.0;
	for (int i = 0; i < 8; i++) {
		vec3 p = eye + dir * mix(from, to, (float(i) + 0.5) / 8.0);
		float d = smoothstep(0.0, 2.6, half.x - p.x * shaft); // daylight from the shaft
		d *= smoothstep(-0.4, 1.4, p.z + half.z); // and from the open front
		d *= smoothstep(reach - 3.5, reach, distance(p, lamp)); // the lamp's light
		sum += d;
	}
	ALBEDO = colour;
	ALPHA = min(most, 1.0 - exp(-thick * sum * (to - from) / 8.0));
}
