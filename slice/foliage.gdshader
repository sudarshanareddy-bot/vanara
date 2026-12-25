shader_type spatial;
render_mode cull_disabled;
#include "res://slice/mood.gdshaderinc"
// Trees and tall plants. Wood is always solid, and so are the leaves round
// Angada; leaves between him and the camera fold aside, whole. Where wood hides him, his
// outline shows through it (angada_outline.gdshader).
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float cut = 0.0; // alpha cut-off; 0 for solid wood
uniform float keeps = 0.0; // how much of its colour it keeps when the land sickens
uniform float folds = 0.0; // leaves and twigs: CUSTOM0 = middle of the leaf, a random number; 2: branches
uniform float bows = 0.0; // low leafy plants: they are trodden aside
global uniform vec3 hero_chest;
global uniform float hero_treads; // 1 he stands and fights, 0 he hides among them
global uniform float hero_room; // how wide they fold open
global uniform vec4 fight_ring; // a boss's ground: middle, radius; no leaf hangs between it and the camera
varying vec3 wp;
varying float sick;
varying float glad;

void vertex() {
	if (folds > 0.5) {
		// each leaf knows its own middle: it folds away whole, never in dots
		vec3 mid = (MODEL_MATRIX * vec4(CUSTOM0.xyz, 1.0)).xyz;
		vec3 eye = CAMERA_POSITION_WORLD;
		vec3 dir = hero_chest - eye;
		float len = max(length(dir), 0.01);
		dir /= len;
		float along = dot(mid - eye, dir);
		float off = length(mid - eye - dir * along) / hero_room + CUSTOM0.w * 0.8;
		float over = smoothstep(0.9, 2.2, len - along) * (1.0 - smoothstep(1.5, 2.7, off));
		// right over his body even the near ones, or he is lost in the crown
		over = max(over, smoothstep(0.35, 1.0, len - along) * (1.0 - smoothstep(1.15, 1.9, off)));
		if (fight_ring.w > 0.0 && mid.y > fight_ring.y + 1.2 && eye.y > mid.y + 0.05) {
			vec3 to = mid - eye;
			vec2 lands = eye.xz + to.xz * (eye.y - fight_ring.y - 1.0) / -to.y; // what this leaf would hide
			over = max(over, step(length(lands - fight_ring.xz), fight_ring.w + 5.0 + CUSTOM0.w * 1.5));
		}
		if (folds > 1.5) over = smoothstep(0.0, 0.25, over); // a length of branch is there or gone, never crumpled
		VERTEX = mix(VERTEX, CUSTOM0.xyz, over);
		// in more than a mild wind the crown stirs, each leaf in its own time
		float stir = max(weather.z - 1.0, 0.0);
		if (stir > 0.01 && folds < 1.5) {
			float gust = 0.6 + 0.4 * sin(TIME * 0.9 + mid.x * 0.11 + mid.z * 0.07);
			vec3 sway = vec3(sin(TIME * 2.1 + mid.x * 0.5) + 0.5 * sin(TIME * 6.3 + CUSTOM0.w * 6.28), 0.5 * sin(TIME * 5.1 + CUSTOM0.w * 9.0), cos(TIME * 1.8 + mid.z * 0.5)) * stir * gust * 0.035;
			VERTEX += (inverse(MODEL_MATRIX) * vec4(sway, 0.0)).xyz;
		}
	}
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (bows > 0.5 && hero_treads > 0.01) {
		// down and away from his legs, and from the side the camera looks from
		float foot = hero_chest.y - 1.1;
		vec2 off = wp.xz - hero_chest.xz;
		vec2 front = normalize(CAMERA_POSITION_WORLD.xz - hero_chest.xz + vec2(0.001)) * 0.75;
		float near = 1.0 - smoothstep(0.7, 1.7, min(length(off), length(off - front)));
		near *= hero_treads * step(foot - 0.5, wp.y) * (1.0 - smoothstep(1.6, 2.2, wp.y - foot));
		float rise = max(wp.y - foot, 0.0);
		wp.y -= rise * near * 0.78;
		wp.xz += normalize(off + vec2(0.001)) * near * rise * 0.45;
		VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
	}
	sick = blight(wp.xz) * (1.0 - keeps);
	glad = wave(wp.xz);
}

void fragment() {
	vec4 t = texture(albedo_tex, UV);
	if (cut > 0.0 && t.a < cut) discard;
	// a branch pressed against the lens
	float grain = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	if (1.0 - smoothstep(0.7, 1.8, length(wp - CAMERA_POSITION_WORLD)) > grain) discard;
	vec3 c = t.rgb * tint.rgb;
	ALBEDO = cut > 0.0 ? drained(c, sick * 0.62, vec3(1.0, 0.88, 0.62)) * mix(1.0, 0.85, sick) : drained(c, sick * 0.4, vec3(1.0, 0.97, 0.94));
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	ROUGHNESS = max(texture(orm_tex, UV).g, cut > 0.0 ? 0.62 : 0.0); // damp leaves, not glass
	SPECULAR = cut > 0.0 ? 0.3 : 0.5;
	METALLIC = 0.0;
	ALBEDO = soaked(ALBEDO, weather.y * (cut > 0.0 ? 0.45 : 0.8));
	ROUGHNESS = mix(ROUGHNESS, cut > 0.0 ? 0.36 : 0.45, weather.y * 0.8);
	if (cut > 0.0) {
		BACKLIGHT = drained(t.rgb, sick * 0.8, vec3(0.9, 0.85, 0.75)) * mix(0.35, 0.2, sick);
		EMISSION = c * vec3(0.9, 1.1, 0.4) * glad * 0.8;
	}
}
