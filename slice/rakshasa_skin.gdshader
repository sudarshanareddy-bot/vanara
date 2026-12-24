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
uniform float bumps = 1.25; // how deep the skin is carved; people are smooth
uniform float burn = 0.0;
uniform float smoke = 0.0; // 1: a charcoal drawing of himself (Vikata)

void fragment() {
	vec3 c = texture(albedo_tex, UV).rgb * tint * lift;
	float grain = texture(noise_tex, UV * 9.0).r;
	float l = dot(c, vec3(0.3, 0.6, 0.1));
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = bumps;
	ROUGHNESS = clamp(0.7 - l * 0.2 + (grain - 0.5) * 0.4, 0.42, 0.95);
	SPECULAR = 0.26; // more than this and black skin turns chalky in the sun
	// a thin edge of sky light, so that dark skin does not sink into shade
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.5);
	float g = texture(glow_tex, UV).r;
	float pulse = 0.75 + 0.25 * sin(TIME * 2.1 + UV.y * 40.0);
	EMISSION = ember * g * ember_power * pulse + c * edge * 0.35;
	if (smoke > 0.0) {
		// a charcoal drawing of himself: his own lights and darks in grey, hatched
		// where it is dark, chalk where the light strikes, the outline smudged
		float own = dot(c, vec3(0.35, 0.5, 0.15));
		vec3 sky = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
		float lit = clamp(dot(NORMAL, normalize(sky + vec3(-0.45, 0.0, 0.5))) * 0.6 + 0.4, 0.0, 1.0);
		float tone = clamp(lit * lit * (0.35 + 1.5 * sqrt(own)), 0.0, 1.0);
		vec2 sp = FRAGCOORD.xy * 0.012;
		float hatch = texture(noise_tex, vec2((sp.x + sp.y) * 1.7, (sp.x - sp.y) * 0.09)).r;
		float rubbed = texture(noise_tex, UV * 3.0 + vec2(0.0, -TIME * 0.1)).r;
		float shade = tone + (hatch - 0.5) * 0.55 * (1.0 - tone);
		float out_by = 1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0);
		if (smoke * (out_by * 0.8 + rubbed * 0.45) > 1.0) {
			discard;
		}
		vec3 coal = mix(vec3(0.015, 0.014, 0.016), vec3(0.46, 0.45, 0.44), smoothstep(0.12, 0.85, shade)) + vec3(0.22) * pow(out_by, 3.0);
		c = mix(c, vec3(0.012), smoke);
		EMISSION = mix(EMISSION, coal * 0.75 + ember * g * ember_power * 1.4, smoke);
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
