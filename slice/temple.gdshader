shader_type spatial;
render_mode cull_disabled;
// Carved temple stone with its own painted texture, darkened by rain and mossy
// where water sits. Opens up in front of Angada like the ruins and trees do.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D moss : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D patches : filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float age = 1.0; // how far moss and rain have got
global uniform vec3 hero_chest;
varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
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
	vec3 c = texture(albedo_tex, UV).rgb;
	c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))) * vec3(1.06, 1.0, 0.92), c, 0.5) * tint; // sun-greyed granite
	float m = texture(patches, wp.xz * 0.06 + wp.y * 0.05).r;
	float fine = texture(patches, vec2(wp.x + wp.z, wp.y) * 0.31).r;
	// rain runs down the faces in dark streaks
	float streak = texture(patches, vec2((wp.x - wp.z) * 0.35, wp.y * 0.03)).r;
	c *= mix(1.0, 0.55, age * smoothstep(0.45, 0.75, streak) * (1.0 - abs(n.y)));
	float green = age * smoothstep(0.42, 0.72, m * 0.75 + fine * 0.35 + max(n.y, 0.0) * 0.28 - 0.08);
	vec2 uv = abs(n.y) > 0.6 ? wp.xz : (abs(n.x) > abs(n.z) ? wp.zy : wp.xy);
	c = mix(c, texture(moss, uv * 0.5).rgb * vec3(0.34, 0.56, 0.2), green * 0.75);
	ALBEDO = c;
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	ROUGHNESS = 0.93;
	SPECULAR = 0.3;
}
