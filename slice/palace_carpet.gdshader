shader_type spatial;
// A woven runner: border, lotus medallions.
uniform vec3 dye : source_color = vec3(0.45, 0.04, 0.05);

void fragment() {
	vec2 p = vec2(UV.x - 0.5, fract(UV.y) - 0.5);
	float side = 0.5 - abs(p.x);
	vec3 gold = vec3(0.5, 0.23, 0.035);
	vec3 dark = vec3(0.012, 0.007, 0.016);
	float a = atan(p.y, p.x);
	float petal = 0.26 + 0.07 * abs(sin(a * 6.0));
	float r = length(p);
	vec3 c = dye;
	if (r < petal) c = gold;
	if (r < petal - 0.035) c = dark;
	if (r < 0.17 + 0.03 * abs(sin(a * 4.0))) c = dye * 1.4;
	if (r < 0.06) c = gold;
	if (side < 0.13) c = dark;
	if (side < 0.13 && abs(fract(UV.y * 9.0) - 0.5) + abs(side - 0.075) * 9.0 < 0.38) c = gold;
	if (side < 0.022 || abs(side - 0.13) < 0.009) c = gold;
	float weave = 0.86 + 0.14 * sin(UV.x * 520.0) * sin(UV.y * 900.0);
	ALBEDO = c * weave;
	ROUGHNESS = 0.95;
	SPECULAR = 0.15;
}
