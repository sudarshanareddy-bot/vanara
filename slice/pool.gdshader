shader_type spatial;
// Still water: ponds, stone basins, bowls worn into the rock.
render_mode cull_disabled, shadows_disabled;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/water.gdshaderinc"
uniform float stir = 0.0; // 1: something falls into it
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float sick = blight(wp.xz);
	vec2 s = waves_at(wp.xz * 1.3, vec2(0.04, 0.03), TIME * (0.6 + stir)) * (0.13 + 0.35 * stir) + rings(wp.xz, TIME, max(weather.x, stir * 0.9));
	float deep, path;
	vec3 seen = through(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, VERTEX, wp, s, TIME, deep, path);
	float edge = 1.0 - smoothstep(0.0, 0.16, deep);
	float white = lace(wp.xz * 1.4, vec2(0.05), TIME, clamp(edge * 0.30 + stir * 0.55, 0.0, 0.9)) * 0.75;
	NORMAL = normalize((VIEW_MATRIX * vec4(-s.x, 1.0, -s.y, 0.0)).xyz);
	ALBEDO = mix(drained(own(path), sick * 0.8, vec3(0.9, 0.9, 1.0)), foam_white(wp.xz), white);
	EMISSION = drained(seen, sick * 0.6, vec3(0.9, 0.9, 1.0)) * (1.0 - white * 0.9);
	ROUGHNESS = mix(0.05, 0.8, white);
	SPECULAR = 0.5;
}
