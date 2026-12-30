shader_type spatial;
// A stone the builder of the gods has raised (SliceWonder.stone_block): old carved temple stone,
// lotus petals under its cap, earth still on its foot, thin gold in the lines while it is new.
#include "res://slice/mood.gdshaderinc"
uniform sampler2D wall : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float glow = 0.0;
varying vec3 at; // UV2: metres under its top, half its width here. UV: metres along the side
varying float under;
varying float half_wide;
void vertex() {
	at = VERTEX;
	under = UV2.x;
	half_wide = UV2.y;
}
void fragment() {
	bool top = under < 0.0;
	vec2 uv = UV;
	vec3 c = texture(wall, uv * 0.45 + 0.13).rgb;
	float grey = dot(c, vec3(0.4, 0.4, 0.2));
	c = mix(vec3(grey), c, 0.45) * vec3(3.0, 2.75, 2.35);
	float n = texture(noise, uv * 0.35).r;
	c *= mix(0.82, 1.12, n);
	float line = 0.0;
	float gold = 0.0;
	if (top) { // a lotus of eight petals cut into the cap, and a border
		vec2 p = uv / half_wide;
		float r = length(p);
		float a = abs(fract(atan(p.y, p.x) / 6.28318 * 8.0) - 0.5) * 2.0;
		float petal = abs(r - mix(0.42, 0.74, pow(1.0 - a, 0.6)));
		line = max(smoothstep(0.035, 0.012, petal), smoothstep(0.03, 0.01, abs(r - 0.22)));
		float edge = max(abs(p.x), abs(p.y));
		line = max(line, smoothstep(0.028, 0.01, abs(edge - 0.86)));
		gold = line;
	} else {
		float x = uv.x;
		float k = (under - 0.20) / 0.20; // petals hang under the cap
		if (k > 0.0 && k < 1.0) {
			float s = abs(fract(x * 3.6) - 0.5) * 2.0;
			line = smoothstep(0.16, 0.04, abs(k - (0.92 - 0.75 * pow(s, 2.2))));
			c *= mix(1.0, 0.72, step(0.92 - 0.75 * pow(s, 2.2), k));
		}
		float course = abs(under - 0.46);
		gold = max(line * 0.7, smoothstep(0.022, 0.008, course));
		line = max(line, smoothstep(0.03, 0.01, course));
		// joints of the courses below
		float row = (under - 0.62) / 0.62;
		if (row > 0.0) {
			float j = min(fract(row), 1.0 - fract(row)) * 0.62;
			float v = abs(fract(x * 0.62 + 0.5 * mod(floor(row), 2.0)) - 0.5) / 0.62;
			line = max(line, max(smoothstep(0.02, 0.006, j), smoothstep(0.02, 0.006, abs(v - 0.0))) * 0.8);
		}
		float foot = smoothstep(0.75, 0.0, at.y + (n - 0.5) * 0.7); // earth that came up with it
		c = mix(c, vec3(0.20, 0.13, 0.08), foot * 0.8);
		gold *= 1.0 - foot;
	}
	c *= 1.0 - 0.55 * line;
	ALBEDO = soaked(c, weather.y);
	EMISSION = vec3(1.5, 0.80, 0.22) * gold * glow;
	ROUGHNESS = 0.9;
}
