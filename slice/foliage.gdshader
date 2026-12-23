shader_type spatial;
render_mode cull_disabled;
// Trees and tall plants. Whatever stands between the camera and Angada opens
// up in a soft hole, so he is never lost behind leaves or trunks.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float cut = 0.0; // alpha cut-off; 0 for solid wood
uniform float see_through = 1.0;
global uniform vec3 hero_chest;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec4 t = texture(albedo_tex, UV);
	if (cut > 0.0 && t.a < cut) discard;
	vec3 line = hero_chest - CAMERA_POSITION_WORLD;
	float len = max(length(line), 0.01);
	vec3 dir = line / len;
	float along = dot(wp - CAMERA_POSITION_WORLD, dir);
	if (see_through > 0.5 && along < len - 0.35) {
		float off = length(wp - CAMERA_POSITION_WORLD - dir * along);
		float hole = mix(1.2, 2.5, clamp(along / len, 0.0, 1.0));
		float grain = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		if (off / hole < 0.7 + 0.6 * grain) discard;
	}
	// and no leaf hangs right in his face
	if (see_through > 0.5 && cut > 0.0 && length(wp - hero_chest) < 1.15) discard;
	ALBEDO = t.rgb * tint.rgb;
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	ROUGHNESS = texture(orm_tex, UV).g;
	METALLIC = 0.0;
	if (cut > 0.0) BACKLIGHT = t.rgb * 0.35;
}
