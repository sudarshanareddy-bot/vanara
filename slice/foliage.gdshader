shader_type spatial;
render_mode cull_disabled;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/brush.gdshaderinc"
#include "res://slice/wind.gdshaderinc"
// Trees and tall plants. Trunks are always solid, and so are the leaves round
// Angada; leaves between him and the camera fold aside, whole, and the limbs that
// carried them thin away with them, or a bare crown of thorns would be left. Where wood hides
// him, his outline shows through it (angada_outline.gdshader).
// UV2 (slice/leaves.gd): x: 0 deep in the crown, 1 at its skin; y: 0 where a leaf hangs on, 1 at its tip.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float cut = 0.0; // alpha cut-off; 0 for solid wood
uniform float dry = 0.0; // 1: dead and brown on the stem, whatever green its photograph has
uniform float keeps = 0.0; // how much of its colour it keeps when the land sickens
uniform float folds = 0.0; // leaves and twigs: CUSTOM0 = middle of the leaf, a random number; 2: branches, whose every corner knows the heart of the wood beside it
uniform float stirs = 0.0; // leaves and twigs of tall plants: how much the wind moves them
uniform float limb = 0.0; // wood of a tree: CUSTOM0 = the middle of the limb there, and how high above the foot
uniform float dead = 0.0; // a bare burnt tree (level.gd _dead_tree): its corners know no middle, each asks for itself
uniform float shed = 0.0; // a felled tree: how many of its leaves are gone, 0 to 1
uniform vec4 stone = vec4(0.0); // a crown he crosses on like a stepping stone: where his soles are, and how far its leaves still reach; nothing above his feet
uniform float stiff = 1.0; // how far it gives at a touch: 1 a fern, less for a banana stem
uniform float bows = 0.0; // low leafy plants bend when they are brushed against: how far their leaves reach, metres
global uniform vec3 hero_chest;
global uniform float hero_room; // how wide they fold open
global uniform vec4 fight_ring; // a boss's ground, or any fight: middle, radius; no leaf hangs between it and the camera
global uniform vec4 crown_at; // the tree he sits on or leaps out of: where his feet are, and how far its leaves reach
global uniform vec4 crown_give; // how it bends: sideways, down, sideways; w: 1 while its leaves stay closed under him
varying vec3 wp;
varying float sick;
varying float glad;
varying float deep;
varying float gone; // 1: folded away
varying float burnt; // fire went over it

// How far a leaf or a piece of wood with its middle at "mid" folds away so that he is seen: 0 not at all, 1 wholly.
// "mine" comes back as 1 inside the tree he sits in, whose leaves stay closed under him.
float opened(vec3 mid, vec3 eye, float wide, out float mine) {
	vec3 dir = hero_chest - eye;
	float len = max(length(dir), 0.01);
	dir /= len;
	float along = dot(mid - eye, dir);
	mine = crown_give.w * (1.0 - smoothstep(crown_at.w, crown_at.w + 1.0, distance(mid.xz, crown_at.xz)));
	float off = length(mid - eye - dir * along) / mix(hero_room, 0.3, mine) + wide * 0.8;
	float over = smoothstep(0.9, 2.2, len - along) * (1.0 - smoothstep(1.5, 2.7, off));
	// right over his body even the near ones, or he is lost in the crown
	over = max(over, smoothstep(0.35, 1.0, len - along) * (1.0 - smoothstep(1.15, 1.9, off)));
	// and whatever hangs close to the lens: a few leaves there would cover half the land
	float close = min(len, 10.0) * 0.5;
	if (eye.y > hero_chest.y + 1.0) over = max(over, 1.0 - smoothstep(close, close + 1.2, length(mid - eye) + wide * 0.8));
	if (mid.y < crown_at.y + 0.3) over *= 1.0 - mine; // what is lower than his feet hides nothing
	// the camera goes up and down through the crown with him: no leaf fills the picture
	if (crown_at.w > 0.0) over = max(over, 1.0 - smoothstep(3.0, 4.2, length(mid - eye) + wide * 0.8));
	return over;
}

void vertex() {
	deep = UV2.x;
	gone = 0.0;
	burnt = 0.0;
	bool branch = folds > 1.5; // CUSTOM0.w is how far it is from the limb it grows on
	if (folds > 0.5 || limb > 0.5) {
		float own = branch || limb > 0.5 ? 0.4 : CUSTOM0.w;
		// Wood reaches wider than the leaves: a limb goes when the leaves that hang round it go, or it is left
		// behind in the opening as loose grey pieces.
		float wide = branch || limb > 0.5 ? -1.0 : own;
		// each leaf knows its own middle: it folds away whole, never in dots
		vec3 mid = (MODEL_MATRIX * vec4(CUSTOM0.xyz, 1.0)).xyz;
		vec3 eye = CAMERA_POSITION_WORLD;
		float mine;
		float over = opened(mid, eye, wide, mine);
		if (branch || limb > 0.5) {
			// Wood that has lost the trunk under it hangs in the air: when the stem just over the part that stays
			// is in the opening, all the wood of this tree goes with it.
			float stays;
			vec3 stem = vec3(MODEL_MATRIX[3].x, MODEL_MATRIX[3].y + 3.0 * length(MODEL_MATRIX[1].xyz), MODEL_MATRIX[3].z);
			if (mid.y > stem.y - 0.5) over = max(over, opened(stem, eye, wide, stays));
		}
		// a tree in front of the fight opens from its lower boughs to its top, or a cap of leaves would hang in the
		// air; and wood goes only where the leaves over it go too, or they would hang on nothing
		float crown = MODEL_MATRIX[3].y + 3.5;
		bool before = dot(MODEL_MATRIX[3].xz - fight_ring.xz, eye.xz - fight_ring.xz) > 0.0;
		float y = before ? min(mid.y, max(crown, fight_ring.y + 1.3)) : mid.y;
		if (branch || limb > 0.5) y = max(y, crown);
		if (fight_ring.w > 0.0 && mid.y > fight_ring.y + 1.2 && eye.y > max(mid.y, y) + 0.05) {
			vec3 to = vec3(mid.x, y, mid.z) - eye;
			vec2 lands = eye.xz + to.xz * (eye.y - fight_ring.y - 1.0) / -to.y; // what this leaf would hide
			float past = length(lands - fight_ring.xz) - fight_ring.w - min(fight_ring.w, 1.0) * (5.0 + own * 1.5);
			over = max(over, branch || limb > 0.5 ? 1.0 - smoothstep(0.0, 1.5, past) : step(past, 0.0));
		}
		// the trunk stays, and all the wood of the tree he sits in; higher up the limbs go with the leaves
		float limbs = smoothstep(1.6, 2.5, limb > 0.5 ? CUSTOM0.w * length(MODEL_MATRIX[1].xyz) : mid.y - MODEL_MATRIX[3].y) * (1.0 - mine);
		if (branch) over = smoothstep(0.0, 0.7, over) * max(limbs, smoothstep(0.05, 1.1, CUSTOM0.w)); // a branch thins out to a point, like a twig, and never ends in a stump
		if (limb > 0.5) over *= limbs;
		if (shed > 0.0 && limb < 0.5) over = max(over, branch ? shed : step(own, shed));
		if (stone.w > 0.0 && limb < 0.5) { // cut to a small round crown with an open top (grove.gd, "stones")
			float out_ = distance(mid.xz, stone.xz) - stone.w - (own - 0.5) * 0.9;
			float up = mid.y - stone.y + 0.25 + (own - 0.5) * 0.3;
			if (out_ > 0.0 || up > 0.0) over = 1.0;
		}
		// A leaf folds into its own middle, whole. Wood is not folded: its corners know different middles, and a limb
		// half inside the opening was pulled into grey torn shreds. It stays in its shape and thins out softly instead.
		if (branch || limb > 0.5) {
			gone = smoothstep(0.25, 0.75, over);
		} else {
			VERTEX = mix(VERTEX, CUSTOM0.xyz, over);
			gone = over;
		}
	}
	if (dead > 0.5) { // it gives him free like the living ones; the foot of the trunk stays
		vec3 here = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		vec3 stem = vec3(MODEL_MATRIX[3].x, MODEL_MATRIX[3].y + 3.0, MODEL_MATRIX[3].z);
		float mine;
		float over = opened(here, CAMERA_POSITION_WORLD, -1.0, mine);
		float stays;
		if (here.y > stem.y - 0.5) over = max(over, opened(stem, CAMERA_POSITION_WORLD, -1.0, stays)); // nothing hangs in the air
		gone = smoothstep(0.25, 0.75, over * smoothstep(0.9, 1.8, here.y - MODEL_MATRIX[3].y) * (1.0 - mine));
	}
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	bool moved = false;
	if (stirs > 0.0) { // the crown leans as one, slowly; each leaf flutters in its own time; the limbs stand still
		vec3 mid = (MODEL_MATRIX * vec4(CUSTOM0.xyz, 1.0)).xyz;
		float high = smoothstep(0.0, 7.0, mid.y - MODEL_MATRIX[3].y);
		float gust = gust_at(mid.xz);
		float force = wind_force() * stirs;
		vec3 way = crown_sway(mid, gust) * force * high;
		if (branch) {
			way *= smoothstep(0.0, 1.2, CUSTOM0.w);
		} else {
			float luck = CUSTOM0.w * 6.2832;
			float mine = crown_at.w > 0.0 ? 1.0 - smoothstep(crown_at.w, crown_at.w + 1.0, distance(mid.xz, crown_at.xz)) : 0.0;
			float shaken = mine * clamp((length(crown_give.xyz) - 0.17) * 5.0, 0.0, 1.5); // he landed, or leapt off
			float flap = (0.035 + 0.085 * gust) * force + 0.14 * shaken;
			float quick = 2.6 + 2.2 * CUSTOM0.w;
			vec3 out_ = normalize(mat3(MODEL_MATRIX) * NORMAL);
			vec3 leaf = out_ * sin(TIME * quick + luck) + vec3(-out_.z, 0.35, out_.x) * 0.7 * sin(TIME * quick * 1.37 + luck * 2.0);
			if (shaken > 0.0) leaf += vec3(sin(TIME * 17.0 + luck), cos(TIME * 21.0 + luck * 3.0), sin(TIME * 19.0 + luck * 2.0)) * min(shaken, 1.0) * 0.5;
			way = way * mix(0.45, 1.0, UV2.y) + leaf * flap * UV2.y;
		}
		wp += way;
		moved = true;
	}
	if (crown_at.w > 0.0) { // his weight: deep where he sits, less and less towards the edge and the foot
		float near = 1.0 - smoothstep(0.0, max(crown_at.w, 1.5), distance(wp.xz, crown_at.xz));
		float high = smoothstep(-crown_at.w * 1.6, 0.0, wp.y - crown_at.y);
		wp += crown_give.xyz * near * high;
		moved = true;
	}
	if (bows > 0.0) {
		// his body met its middle or one of its sides: the whole plant leans over, and swings back
		vec3 root = MODEL_MATRIX[3].xyz;
		float luck = own_number(root.xz);
		float wide = bows * length(MODEL_MATRIX[0].xyz) * 0.5;
		vec3 lean = touched(root.xz, luck);
		for (int i = 0; i < (brush_now.w > 0.5 ? 0 : 4); i++) {
			vec2 side = vec2(float(i == 0) - float(i == 1), float(i == 2) - float(i == 3));
			vec3 l = touched(root.xz + side * wide, luck);
			l.xz = normalize(l.xz * 0.6 - side + vec2(0.001)); // away from the side he brushed
			l.y *= 0.6;
			if (abs(l.y) > abs(lean.y)) lean = l;
		}
		float rise = max(wp.y - root.y, 0.0);
		float a = lean.y * mix(0.5, 0.85, luck) * smoothstep(0.0, 0.7, rise) * stiff;
		wp.xz += lean.xz * sin(a) * rise;
		wp.y -= (1.0 - cos(a)) * rise;
		// something heavy lies on it: it is pressed down its own way, and rises slowly. Fire leaves it black and shrunk.
		vec2 lasts = lasting(root.xz);
		burnt = lasts.y;
		float t = luck * 6.2832;
		float laid = max(lasts.x * mix(0.75, 0.35, step(0.001, stirs)), burnt * 0.3);
		wp.xz += vec2(sin(t), cos(t)) * laid * 0.45 * rise;
		wp.y -= laid * rise;
		// rain weighs the leaves down, the more the farther they reach
		wp.y -= weather.y * 0.16 * min(distance(wp.xz, root.xz), 1.0) * smoothstep(0.0, 0.5, rise);
		if (stirs < 0.5) {
			// and the wind goes through it
			float gust = gust_at(root.xz);
			float breath = (0.05 + 0.13 * gust + 0.035 * sin(TIME * (2.2 + luck) + t)) * wind_force() * min(rise, 1.5);
			wp.xz += (WIND_WAY * breath + vec2(sin(TIME * 3.1 + t + wp.z * 6.0), cos(TIME * 2.7 + t + wp.x * 6.0)) * (0.012 + 0.02 * gust) * min(rise * 2.0, 1.0));
			if (cut > 0.0) { // a bush takes the light as one round thing: bright on top and outside, dark at its heart
				vec3 out_way = normalize(VERTEX - vec3(0.0, bows * 0.35, 0.0) + vec3(0.0, 0.3 * bows, 0.0));
				NORMAL = normalize(mix(NORMAL, out_way, 0.7));
				deep = clamp(length(VERTEX.xz) / max(bows, 0.05) * 0.6 + VERTEX.y / max(bows, 0.05) * 0.45, 0.0, 1.0);
			}
		}
		moved = true;
	}
	if (moved) VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
	sick = blight(wp.xz) * (1.0 - keeps);
	glad = wave(wp.xz);
}

void fragment() {
	vec4 t = texture(albedo_tex, UV);
	float grain = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	bool wood = folds > 1.5 || limb > 0.5 || dead > 0.5; // limbs, bark and branches go as a fine mist of points, all of the limb at once
	if (cut > 0.0 && t.a < cut || gone > (wood ? grain : 0.96)) discard; // what is folded leaves no slivers
	// a branch pressed against the lens
	if (1.0 - smoothstep(0.7, 1.8, length(wp - CAMERA_POSITION_WORLD)) > grain) discard;
	float live = alive(wp.xz);
	vec3 c = t.rgb * mix(tint.rgb, vec3(1.0), live);
	c = mix(c, vec3(0.86, 0.50, 0.24) * dot(t.rgb, vec3(0.42, 0.45, 0.13)) * 0.95, dry * (1.0 - live));
	ALBEDO = cut > 0.0 ? drained(c, sick * 0.62, vec3(1.0, 0.88, 0.62)) * mix(1.0, 0.85, sick) : drained(c, sick * 0.4, vec3(1.0, 0.97, 0.94));
	if (stirs <= 0.0 && bows > 0.0 && cut > 0.0) ALBEDO *= mix(0.5, 1.1, deep);
	ALBEDO = mix(ALBEDO, vec3(0.03, 0.026, 0.022), burnt * 0.9);
	if (stirs > 0.0 && cut > 0.0) {
		if (!FRONT_FACING) NORMAL = -NORMAL; // a crown takes the light as one round thing, whichever way a leaf is turned
		ALBEDO *= mix(0.42, 1.08, deep);
	}
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	ROUGHNESS = max(texture(orm_tex, UV).g, cut > 0.0 ? 0.62 : 0.0); // damp leaves, not glass
	SPECULAR = cut > 0.0 ? 0.3 : 0.5;
	METALLIC = 0.0;
	ALBEDO = soaked(ALBEDO, weather.y * (cut > 0.0 ? 0.45 : 0.8));
	ROUGHNESS = mix(ROUGHNESS, cut > 0.0 ? 0.36 : 0.45, weather.y * 0.8);
	if (cut > 0.0) {
		BACKLIGHT = drained(t.rgb, sick * 0.8, vec3(0.9, 0.85, 0.75)) * mix(0.35 + 0.2 * step(0.001, stirs) * deep, 0.2, sick);
		EMISSION = c * vec3(0.9, 1.1, 0.4) * glad * 0.8;
	}
}
