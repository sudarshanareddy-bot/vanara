shader_type spatial;
// A rakshasa in flat planes: his colours sit on the points. Reads the same
// settings as rakshasa_skin and rakshasa_gear: burning away, smoke, tint, the flare before a blow.
render_mode specular_schlick_ggx;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0);
uniform float rough = 0.82;
uniform float metal = 0.0;
uniform float glow_power = 4.0; // 4 at rest, 16 when a blow is about to fall
uniform float dull = 0.0; // 1: a common soldier: smoke and use have taken the shine
uniform float burn = 0.0;
uniform float fades = 0.0; // a man who lies beaten: he is simply gone after a while, without a glow
uniform float smoke = 0.0;
uniform float painted = 0.0; // 1: his colours are a picture (an artist's model), not on the points
uniform sampler2D skin_tex : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D bump_tex : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 own : source_color = vec4(1.0);
uniform float bump = 0.0;
uniform float parts = 0.0; // 1: a second picture says what is metal and how rough it is
uniform sampler2D metal_tex : repeat_enable, filter_nearest;
uniform float ember = 0.0; // his own glow (eyes, coals), from a third picture
uniform sampler2D ember_tex : source_color, repeat_enable, filter_nearest;
uniform vec4 climber = vec4(0.0); // who climbs on him (the world), and how far what hides him from the eye has gone: 0 all there
varying vec3 at;
varying vec3 wp;

vec3 linear_of(vec3 c) {
	return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}

void vertex() {
	at = VERTEX;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// 0 all there, 1 gone: what stands against the lens, and what lies between it and the climber
float gives_way(vec3 eye) {
	vec3 to = climber.xyz - eye;
	float far = length(to);
	vec3 d = wp - eye;
	float along = dot(d, to / far);
	float beside = length(d - to / far * along);
	float window = (1.0 - smoothstep(0.9, 2.0, beside)) * (1.0 - smoothstep(far - 1.9, far - 1.2, along));
	return max(window, 1.0 - smoothstep(1.8, 3.4, length(d))) * climber.w;
}

void fragment() {
	if (climber.w > 0.0 && !IN_SHADOW_PASS) { // a dotted fade; his shadow stays whole
		float grain = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))));
		if (gives_way(CAMERA_POSITION_WORLD) > grain * 0.98 + 0.01) {
			discard;
		}
	}
	if (fades > 0.0 && fades > fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) * 0.98 + 0.01) {
		discard;
	}
	vec3 skin = linear_of(COLOR.rgb);
	if (painted > 0.0) {
		skin = texture(skin_tex, UV).rgb * own.rgb;
		if (bump > 0.0) {
			NORMAL_MAP = texture(bump_tex, UV).rgb;
			NORMAL_MAP_DEPTH = bump;
		}
	}
	skin = mix(skin, mix(vec3(dot(skin, vec3(0.3, 0.55, 0.15))) * vec3(0.92, 0.94, 1.06), skin, 0.6) * 0.62, dull);
	vec3 c = skin * mix(vec3(1.0), tint * 1.5, step(tint.r + tint.g + tint.b, 2.95) * 0.6);
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float flare = clamp((glow_power - 4.0) / 12.0, 0.0, 1.0);
	// flat planes light up whole, so only those that nearly turn away may: he stays himself, with a burning outline
	float brim = smoothstep(0.62, 0.95, 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0));
	// seen from the height of the game camera a warm light runs along the outline; close by, in talks and scenes, it is gone
	float afar = smoothstep(7.0, 12.0, -VERTEX.z);
	EMISSION = c * (edge * 0.3 + 0.07 * clamp(dot(NORMAL, VIEW), 0.0, 1.0)) + // a breath of light from the eye, so that faces are read in the shade
		 vec3(0.62, 0.50, 0.36) * edge * 0.55 * afar + vec3(1.0, 0.20, 0.03) * flare * (brim * 1.5 + 0.015);
	ROUGHNESS = rough;
	METALLIC = metal;
	if (parts > 0.0) {
		vec3 q = texture(metal_tex, UV).rgb;
		ROUGHNESS = rough * q.g;
		METALLIC = metal * q.b;
	}
	if (ember > 0.0) {
		EMISSION += texture(ember_tex, UV).rgb * ember * (1.0 - dull * 0.5);
	}
	if (smoke > 0.0) { // planes of coal and chalk, gone at the outline
		vec3 sky = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
		float lit = clamp(dot(NORMAL, normalize(sky + vec3(-0.45, 0.0, 0.5))) * 0.6 + 0.4, 0.0, 1.0);
		float rubbed = texture(noise_tex, at.xy * 0.9 + vec2(at.z, -TIME * 0.1)).r;
		if (smoke * ((1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0)) * 0.8 + rubbed * 0.45) > 1.0) {
			discard;
		}
		vec3 coal = mix(vec3(0.030, 0.029, 0.034), vec3(0.24, 0.235, 0.25), lit * lit * (0.3 + 1.4 * sqrt(dot(c, vec3(0.35, 0.5, 0.15)))));
		coal += vec3(1.7, 0.42, 0.08) * smoothstep(0.55, 0.92, 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0)) * (0.35 + 0.65 * rubbed); // embers along his outline
		c = mix(c, vec3(0.012), smoke);
		EMISSION = mix(EMISSION, coal * 0.75, smoke);
		METALLIC *= 1.0 - smoke;
		ROUGHNESS = mix(ROUGHNESS, 1.0, smoke);
	}
	if (burn > 0.0) {
		float eaten = burn * 1.35 - texture(noise_tex, at.xy * 1.1 + at.z * 0.7).r;
		if (eaten > 0.18) {
			discard;
		}
		c = mix(c, vec3(0.012), smoothstep(-0.5, 0.0, eaten));
		EMISSION += vec3(1.0, 0.3, 0.05) * smoothstep(-0.05, 0.12, eaten) * mix(3.0, 0.9, burn); // glowing coal, not sparks of white: what is left last is nearly ash
	}
	ALBEDO = c;
}
