shader_type spatial;
render_mode cull_disabled;
// Old temple stone, painted on from three sides, mossy on top. Opens up when
// it stands between the camera and Angada, like the trees do.
uniform sampler2D wall : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wall_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D patches : filter_linear_mipmap, repeat_enable;
global uniform vec3 hero_chest;
varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	TANGENT = abs(NORMAL.x) > 0.6 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	BINORMAL = cross(NORMAL, TANGENT);
}

void fragment() {
	vec3 line = hero_chest - CAMERA_POSITION_WORLD;
	float len = max(length(line), 0.01);
	vec3 dir = line / len;
	float along = dot(wp - CAMERA_POSITION_WORLD, dir);
	if (along < len - 0.35) {
		float off = length(wp - CAMERA_POSITION_WORLD - dir * along);
		float grain = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		if (off / mix(1.2, 2.5, clamp(along / len, 0.0, 1.0)) < 0.7 + 0.6 * grain) discard;
	}
	vec3 n = normalize(wn);
	vec2 uv = abs(n.y) > 0.6 ? wp.xz : (abs(n.x) > abs(n.z) ? wp.zy * vec2(1.0, -1.0) : wp.xy * vec2(1.0, -1.0));
	uv *= 0.42;
	vec3 c = texture(wall, uv).rgb * vec3(2.5, 2.3, 1.95);
	float m = texture(patches, wp.xz * 0.05 + wp.y * 0.03).r;
	float green = smoothstep(0.35, 0.75, m + max(n.y, 0.0) * 0.35);
	c = mix(c, texture(moss, uv * 1.3).rgb * vec3(0.85, 1.05, 0.6), green * 0.75);
	ALBEDO = c;
	NORMAL_MAP = texture(wall_n, uv).rgb;
	NORMAL_MAP_DEPTH = 0.8;
	ROUGHNESS = 0.92;
}
