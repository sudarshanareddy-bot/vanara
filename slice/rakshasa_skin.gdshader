shader_type spatial;
// Skin of the rakshasas: painted colour, baked bumps, a wet sheen on the
// raised parts, embers in the cracks, and the burning away when he dies.
render_mode specular_schlick_ggx;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D glow_tex : hint_default_black, filter_linear_mipmap;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 ember : source_color = vec3(1.0, 0.22, 0.03);
uniform float ember_power = 0.0;
uniform float lift = 1.0; // brightness, so that he reads against dark leaves
uniform float burn = 0.0;

void fragment() {
	vec3 c = texture(albedo_tex, UV).rgb * tint * lift;
	float grain = texture(noise_tex, UV * 9.0).r;
	float l = dot(c, vec3(0.3, 0.6, 0.1));
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = 1.25;
	ROUGHNESS = clamp(0.7 - l * 0.2 + (grain - 0.5) * 0.4, 0.42, 0.95);
	SPECULAR = 0.26; // more than this and black skin turns chalky in the sun
	// a thin edge of sky light, so that dark skin does not sink into shade
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.5);
	float g = texture(glow_tex, UV).r;
	float pulse = 0.75 + 0.25 * sin(TIME * 2.1 + UV.y * 40.0);
	EMISSION = ember * g * ember_power * pulse + c * edge * 0.35;
	float eaten = burn * 1.35 - grain;
	if (burn > 0.0) {
		if (eaten > 0.18) {
			discard;
		}
		c = mix(c, vec3(0.012), smoothstep(-0.5, 0.0, eaten));
		EMISSION += vec3(1.0, 0.3, 0.05) * smoothstep(-0.05, 0.12, eaten) * 5.0;
	}
	ALBEDO = c;
}
