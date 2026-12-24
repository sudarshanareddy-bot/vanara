shader_type spatial;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/granite.gdshaderinc"
uniform sampler2D mask : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
varying vec3 wn;
varying float low;
varying float sick;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	low = VERTEX.y;
	sick = blight(wp.xz);
	TANGENT = normalize(cross(vec3(0.0, 1.0, 0.001), NORMAL));
	BINORMAL = cross(NORMAL, TANGENT);
}

void fragment() {
	float moss;
	vec3 n = normalize(wn);
	vec3 c = granite(wp, n, mask, moss);
	c *= mix(0.45, 1.0, smoothstep(-0.25, 0.3, low)); // the damp foot of it
	c = drained(c, sick * 0.5, vec3(0.98, 0.95, 0.92));
	ALBEDO = soaked(c, weather.y * 0.9);
	NORMAL_MAP = granite_bumps(wp, n);
	NORMAL_MAP_DEPTH = 0.9;
	ROUGHNESS = mix(0.86, 0.42, weather.y * (1.0 - moss * 0.6));
	EMISSION = vec3(0.22, 0.34, 0.05) * wave(wp.xz) * 0.3 * moss;
}
