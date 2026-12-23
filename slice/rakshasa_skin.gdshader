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
uniform float smoke = 0.0; // 1: a charcoal drawing of himself (Vikata)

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
	if (smoke > 0.0) {
		// charcoal on paper, rubbed with a thumb: dark mass, strokes that follow
		// the light, grey smudges, and an outline that drifts away
		vec2 sp = FRAGCOORD.xy * 0.004;
		vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
		float tone = clamp(dot(NORMAL, normalize(up + vec3(-0.5, 0.0, 0.6))) * 0.5 + 0.5, 0.0, 1.0);
		float s1 = texture(noise_tex, vec2(sp.x + sp.y, (sp.x - sp.y) * 0.12) * 5.0).r;
		float s2 = texture(noise_tex, UV * 2.0 + vec2(0.0, -TIME * 0.12)).r;
		float chalk = smoothstep(0.62 - tone * 0.35, 0.8 - tone * 0.35, s1) * tone;
		float rim2 = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
		if (smoke * (rim2 * 0.95 + s2 * 0.55) > 0.98) {
			discard;
		}
		vec3 coal = mix(vec3(0.012), vec3(0.34, 0.335, 0.33), chalk * 0.75) + vec3(0.05) * s2;
		c = mix(c, vec3(0.01), smoke);
		EMISSION = mix(EMISSION, coal * 0.8 + ember * g * ember_power * 1.4, smoke);
		ROUGHNESS = mix(ROUGHNESS, 1.0, smoke);
		SPECULAR *= 1.0 - smoke;
	}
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
