shader_type spatial;
// Everything a rakshasa wears or carries. The colour sits on the points;
// UV.x says what it is made of (KINDS in tools/rakshasa/gear.py), UV.y how far
// along a lock, horn or cloth it lies, UV2 is a flat map for the grain.
render_mode cull_disabled, specular_schlick_ggx;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform vec3 cloth_tint : source_color = vec3(1.0);
uniform float glow_power = 5.0;
uniform float lift = 1.0;
uniform float burn = 0.0;
uniform float smoke = 0.0; // 1: a charcoal drawing of himself (Vikata)
varying float kind;

void vertex() {
	kind = floor(UV.x * 16.0);
}

void fragment() {
	int k = int(kind + 0.5);
	vec3 c = COLOR.rgb * lift;
	float n1 = texture(noise_tex, UV2 * 1.7).r;
	float n2 = texture(noise_tex, UV2 * 7.0 + 0.3).r;
	float rough = 0.85;
	float metal = 0.0;
	vec3 glow = vec3(0.0);
	if (k == 0) { // cloth: a weave, and dirt at the hem
		float weave = 0.8 + 0.4 * texture(noise_tex, vec2(UV2.x * 26.0, UV2.y * 2.0)).r;
		c *= cloth_tint * weave * (0.8 + 0.4 * n1);
		c = mix(c, vec3(0.09, 0.065, 0.045), smoothstep(0.7, 1.05, UV.y + (n2 - 0.5) * 0.35) * 0.55);
		rough = 0.92;
	} else if (k == 1) { // leather
		c *= 0.65 + 0.7 * n2;
		rough = 0.6 + 0.3 * n1;
	} else if (k == 2) { // brass, dark in the hollows
		float worn = smoothstep(0.35, 0.65, n1 * 0.6 + n2 * 0.4);
		c = mix(c * vec3(0.42, 0.4, 0.38), c * 1.25, worn);
		metal = 0.82;
		rough = mix(0.58, 0.3, worn);
	} else if (k == 3) { // iron with rust
		float rust = smoothstep(0.52, 0.72, n1);
		c = mix(c * (0.8 + 0.5 * n2), vec3(0.16, 0.06, 0.025), rust * 0.65);
		metal = mix(0.8, 0.2, rust);
		rough = mix(0.42, 0.85, rust);
	} else if (k == 4) { // bone and horn
		c *= 0.7 + 0.55 * n2;
		rough = 0.5;
	} else if (k == 5) { // matted hair: fine strands along the lock
		float strand = texture(noise_tex, vec2(UV2.x * 9.0 + UV2.y * 1.5, UV.y * 0.35)).r;
		c *= 0.45 + 1.15 * strand;
		rough = 0.68;
	} else if (k == 6) { // eye
		rough = 0.08;
	} else if (k == 7) { // glow
		glow = c * glow_power;
		c *= 0.3;
	} else if (k == 8) { // wood
		c *= 0.6 + 0.8 * texture(noise_tex, vec2(UV2.x * 11.0, UV2.y * 1.1)).r;
		rough = 0.8;
	} else if (k == 9) { // hide with short fur
		c *= 0.7 + 0.6 * texture(noise_tex, vec2(UV2.x * 14.0, UV2.y * 4.0)).r;
		rough = 0.95;
	}
	if (!FRONT_FACING) {
		c *= 0.45;
	}
	float edge = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 3.5);
	EMISSION = glow + c * edge * 0.25;
	SPECULAR = 0.5;
	if (smoke > 0.0) {
		// a charcoal drawing of himself: his own lights and darks in grey, hatched
		// where it is dark, chalk where the light strikes, the outline smudged
		float own = dot(c, vec3(0.35, 0.5, 0.15));
		vec3 sky = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
		float lit = clamp(dot(NORMAL, normalize(sky + vec3(-0.45, 0.0, 0.5))) * 0.6 + 0.4, 0.0, 1.0);
		float tone = clamp(lit * lit * (0.35 + 1.5 * sqrt(own)), 0.0, 1.0);
		vec2 sp = FRAGCOORD.xy * 0.012;
		float hatch = texture(noise_tex, vec2((sp.x + sp.y) * 1.7, (sp.x - sp.y) * 0.09)).r;
		float rubbed = texture(noise_tex, UV2 * 3.0 + vec2(0.0, -TIME * 0.1)).r;
		float shade = tone + (hatch - 0.5) * 0.55 * (1.0 - tone);
		float out_by = 1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0);
		if (smoke * (out_by * 0.8 + rubbed * 0.45) > 1.0) {
			discard;
		}
		vec3 coal = mix(vec3(0.015, 0.014, 0.016), vec3(0.46, 0.45, 0.44), smoothstep(0.12, 0.85, shade)) + vec3(0.22) * pow(out_by, 3.0);
		c = mix(c, vec3(0.012), smoke);
		EMISSION = mix(EMISSION, coal * 0.75 + glow, smoke);
		metal *= 1.0 - smoke;
		rough = mix(rough, 1.0, smoke);
		SPECULAR *= 1.0 - smoke;
	}
	if (burn > 0.0) {
		float eaten = burn * 1.35 - texture(noise_tex, UV2 * 5.0).r;
		if (eaten > 0.18) {
			discard;
		}
		c = mix(c, vec3(0.012), smoothstep(-0.5, 0.0, eaten));
		EMISSION = glow * (1.0 - burn) + vec3(1.0, 0.3, 0.05) * smoothstep(-0.05, 0.12, eaten) * 5.0;
	}
	ALBEDO = c;
	METALLIC = metal;
	ROUGHNESS = rough;
}
