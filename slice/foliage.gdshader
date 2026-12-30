shader_type spatial;
render_mode cull_disabled;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/brush.gdshaderinc"
// Trees and tall plants. Wood is always solid, and so are the leaves round
// Angada; leaves between him and the camera fold aside, whole. Where wood hides him, his
// outline shows through it (angada_outline.gdshader).
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float cut = 0.0; // alpha cut-off; 0 for solid wood
uniform float dry = 0.0; // 1: dead and brown on the stem, whatever green its photograph has
uniform float keeps = 0.0; // how much of its colour it keeps when the land sickens
uniform float folds = 0.0; // leaves and twigs: CUSTOM0 = middle of the leaf, a random number; 2: branches, whose every corner knows the heart of the wood beside it
uniform float bows = 0.0; // low leafy plants bend when they are brushed against: how far their leaves reach, metres
global uniform vec3 hero_chest;
global uniform float hero_room; // how wide they fold open
global uniform vec4 fight_ring; // a boss's ground, or any fight: middle, radius; no leaf hangs between it and the camera
global uniform vec4 crown_at; // the tree he sits on or leaps out of: where his feet are, and how far its leaves reach
global uniform vec4 crown_give; // how it bends: sideways, down, sideways; w: 1 while its leaves stay closed under him
varying vec3 wp;
varying float sick;
varying float glad;

void vertex() {
	if (folds > 0.5) {
		bool branch = folds > 1.5; // CUSTOM0.w is how far it is from the limb it grows on
		float own = branch ? 0.4 : CUSTOM0.w;
		// each leaf knows its own middle: it folds away whole, never in dots
		vec3 mid = (MODEL_MATRIX * vec4(CUSTOM0.xyz, 1.0)).xyz;
		vec3 eye = CAMERA_POSITION_WORLD;
		vec3 dir = hero_chest - eye;
		float len = max(length(dir), 0.01);
		dir /= len;
		float along = dot(mid - eye, dir);
		float mine = crown_give.w * (1.0 - smoothstep(crown_at.w, crown_at.w + 1.0, distance(mid.xz, crown_at.xz)));
		float off = length(mid - eye - dir * along) / mix(hero_room, 0.3, mine) + own * 0.8;
		float over = smoothstep(0.9, 2.2, len - along) * (1.0 - smoothstep(1.5, 2.7, off));
		// right over his body even the near ones, or he is lost in the crown
		over = max(over, smoothstep(0.35, 1.0, len - along) * (1.0 - smoothstep(1.15, 1.9, off)));
		// and whatever hangs close to the lens: a few leaves there would cover half the land
		float close = min(len, 10.0) * 0.5;
		if (eye.y > hero_chest.y + 1.0) over = max(over, 1.0 - smoothstep(close, close + 1.2, length(mid - eye) + own * 0.8));
		if (mid.y < crown_at.y + 0.3) over *= 1.0 - mine; // what is lower than his feet hides nothing
		// the camera goes up and down through the crown with him: no leaf fills the picture
		if (crown_at.w > 0.0) over = max(over, 1.0 - smoothstep(3.0, 4.2, length(mid - eye) + own * 0.8));
		if (fight_ring.w > 0.0 && mid.y > fight_ring.y + 1.2 && eye.y > mid.y + 0.05) {
			vec3 to = mid - eye;
			vec2 lands = eye.xz + to.xz * (eye.y - fight_ring.y - 1.0) / -to.y; // what this leaf would hide
			float past = length(lands - fight_ring.xz) - fight_ring.w - min(fight_ring.w, 1.0) * (5.0 + own * 1.5);
			over = max(over, branch ? 1.0 - smoothstep(0.0, 1.5, past) : step(past, 0.0));
		}
		if (branch) over = smoothstep(0.0, 0.7, over) * smoothstep(0.05, 1.1, CUSTOM0.w); // a branch thins out to a point, like a twig, and never ends in a stump
		VERTEX = mix(VERTEX, CUSTOM0.xyz, over);
		// in more than a mild wind the crown stirs, each leaf in its own time
		float stir = max(weather.z - 1.0, 0.0);
		if (stir > 0.01 && !branch) {
			float gust = 0.6 + 0.4 * sin(TIME * 0.9 + mid.x * 0.11 + mid.z * 0.07);
			vec3 sway = vec3(sin(TIME * 2.1 + mid.x * 0.5) + 0.5 * sin(TIME * 6.3 + CUSTOM0.w * 6.28), 0.5 * sin(TIME * 5.1 + CUSTOM0.w * 9.0), cos(TIME * 1.8 + mid.z * 0.5)) * stir * gust * 0.035;
			VERTEX += (inverse(MODEL_MATRIX) * vec4(sway, 0.0)).xyz;
		}
	}
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (crown_at.w > 0.0) { // his weight: deep where he sits, less and less towards the edge and the foot
		float near = 1.0 - smoothstep(0.0, max(crown_at.w, 1.5), distance(wp.xz, crown_at.xz));
		float high = smoothstep(-crown_at.w * 1.6, 0.0, wp.y - crown_at.y);
		wp += crown_give.xyz * near * high;
		VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
	}
	if (bows > 0.0) {
		// his body met its middle or one of its sides: the whole plant leans over, and swings back
		vec3 root = MODEL_MATRIX[3].xyz;
		float luck = own_number(root.xz);
		float wide = bows * length(MODEL_MATRIX[0].xyz) * 0.5;
		vec3 lean = touched(root.xz, luck);
		for (int i = 0; i < 4; i++) {
			vec2 side = vec2(float(i == 0) - float(i == 1), float(i == 2) - float(i == 3));
			vec3 l = touched(root.xz + side * wide, luck);
			l.xz = normalize(l.xz * 0.6 - side + vec2(0.001)); // away from the side he brushed
			l.y *= 0.6;
			if (abs(l.y) > abs(lean.y)) lean = l;
		}
		float rise = max(wp.y - root.y, 0.0);
		float a = lean.y * mix(0.5, 0.85, luck) * smoothstep(0.0, 0.7, rise);
		wp.xz += lean.xz * sin(a) * rise;
		wp.y -= (1.0 - cos(a)) * rise;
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
	float live = alive(wp.xz);
	vec3 c = t.rgb * mix(tint.rgb, vec3(1.0), live);
	c = mix(c, vec3(0.86, 0.50, 0.24) * dot(t.rgb, vec3(0.42, 0.45, 0.13)) * 0.95, dry * (1.0 - live));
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
