shader_type spatial;
// The Ocean's Hold: a wave rises behind his foes, leans over them and stands,
// with them on its hollow face, until it falls and runs out over the ground.
// UV.x goes along it, 0.5 in its middle (towards -z); UV.y from the ground behind,
// up its back, over the crest, down the hollow face and out over the broken water before it.
render_mode cull_disabled;
uniform sampler2D foam : repeat_enable, filter_linear_mipmap;
uniform float t = 0.0;
uniform float left = 4.0;  // seconds until it lets go
uniform float r = 3.4;
varying float v;
varying float along;
varying float up;
varying float arm;

vec3 place(vec2 uv) {
	float b = (uv.x - 0.5) * 4.4; // 0: the middle of the wave
	float rise = smoothstep(0.0, 0.5, t);
	float fall = 1.0 - smoothstep(-0.12, 0.42, left); // the crest comes down
	float gone = 1.0 - smoothstep(-0.75, -0.1, left);
	float side = 1.0 - pow(abs(uv.x - 0.5) * 2.0, 2.6);
	float high = 3.5 * rise * side * mix(1.0, 0.20, fall) * (1.0 - 0.8 * gone);
	high *= 1.0 + 0.05 * sin(b * 4.0 + t * 2.2) + 0.03 * sin(b * 9.0 - t * 3.7);
	float curl = (0.5 + 0.95 * smoothstep(0.15, 0.75, t) + 0.10 * sin(t * 1.9 + b) + 1.5 * fall) * side;
	float out_ = r - 0.2 + 0.9 * (1.0 - rise);
	float x, y;
	if (uv.y < 0.3) { // its long back
		float k = uv.y / 0.3;
		x = out_ + 1.7 * (1.0 - k) * (0.35 + 0.65 * side);
		y = high * (1.0 - pow(1.0 - k, 1.8));
	} else if (uv.y < 0.45) { // the lip reaches over
		float k = (uv.y - 0.3) / 0.15;
		x = out_ - curl * k;
		y = high * (1.0 + 0.05 * sin(k * 3.14159) - 0.30 * k * k);
	} else if (uv.y < 0.75) { // under the lip and down the hollow face
		float k = (uv.y - 0.45) / 0.30;
		x = out_ - curl * (1.0 - sin(min(k * 1.5, 1.0) * 1.5708) * 0.88) - 1.5 * pow(max(k - 0.45, 0.0) / 0.55, 2.0) * side;
		y = mix(high * 0.70, min(0.30, high), pow(k, 0.85));
	} else { // broken water, out to its edge before them
		float k = (uv.y - 0.75) / 0.25;
		x = mix(out_ - curl * 0.12 - 1.5 * side, -r * (0.55 + 0.75 * gone) * side + 1.0 * (1.0 - side), k);
		y = min(0.30, high) * (1.0 - k * k) + 0.05 * sin(b * 5.0 + k * 8.0 - t * 5.0) * (1.0 - k) * rise - 0.03 * k;
	}
	// a shallow arc, its arms a little towards him
	float turn = b * 0.42;
	vec2 c = vec2(sin(turn), -cos(turn)) * (x + 3.6) + vec2(0.0, 3.6);
	return vec3(c.x, y, c.y);
}

void vertex() {
	vec3 p = place(UV);
	vec3 du = place(UV + vec2(0.004, 0.0)) - place(UV - vec2(0.004, 0.0));
	vec3 dv = place(vec2(UV.x, min(UV.y + 0.012, 1.0))) - place(vec2(UV.x, max(UV.y - 0.012, 0.0)));
	vec3 n = cross(dv, du);
	n = length(n) > 0.00001 ? normalize(n) : vec3(0.0, 1.0, 0.0);
	NORMAL = UV.y > 0.45 && UV.y < 0.75 || n.y > 0.0 ? n : -n;
	VERTEX = p;
	v = UV.y;
	along = UV.x;
	up = p.y;
	arm = 1.0 - pow(abs(UV.x - 0.5) * 2.0, 2.6);
}

void fragment() {
	float flat_ = smoothstep(0.70, 0.80, v);
	// up the back, up the hollow face and over, and to and fro in the broken water
	float dir = v < 0.45 ? -1.0 : 1.0;
	float rush = mix(v * 1.2 + dir * t * 0.55, v * 1.5 + 0.10 * sin(t * 1.3), flat_);
	float a = texture(foam, vec2(along * 1.9, rush)).r;
	float b = texture(foam, vec2(along * 3.7 + 0.2, rush * 1.9)).r;
	float net = 1.0 - smoothstep(0.02, 0.10, abs(a - b));
	vec3 c = mix(vec3(0.010, 0.085, 0.115), vec3(0.04, 0.31, 0.32), clamp(up * 0.26 + 0.10, 0.0, 1.0)) * (0.8 + 0.5 * smoothstep(0.3, 0.7, a));
	float claw = texture(foam, vec2(along * 5.0, 0.3 + t * 0.03)).r; // it hangs down in fingers
	float crest = smoothstep(0.35, 0.41, v + (b - 0.5) * 0.10) * (1.0 - smoothstep(0.0, 0.05, v - 0.41 - 0.11 * smoothstep(0.45, 0.70, claw)));
	crest = max(crest * mix(0.40, 1.0, smoothstep(0.38, 0.60, a)), smoothstep(0.12, 0.34, v) * (1.0 - smoothstep(0.34, 0.42, v)) * net * 0.7);
	float veins = smoothstep(0.45, 0.55, v) * (1.0 - flat_) * net * 0.55;
	float churn = flat_ * max(net * 0.75, smoothstep(0.50, 0.66, b));
	float foot = (1.0 - smoothstep(0.02, 0.12, v)) * smoothstep(0.35, 0.55, b);
	float ends = 1.0 - smoothstep(0.02, 0.24, arm + (b - 0.5) * 0.35);
	float over = 1.0 - smoothstep(-0.2, 0.3, left); // it runs out as foam
	float white = clamp(max(max(crest, veins), max(max(churn, foot * 0.8), max(ends, over * smoothstep(0.36, 0.52, b)))), 0.0, 1.0);
	ALBEDO = mix(c, vec3(0.62, 0.71, 0.70), white);
	ROUGHNESS = 0.12 + 0.6 * white;
	SPECULAR = 0.45;
	float edge = (1.0 - smoothstep(0.90, 1.0, v + (b - 0.5) * 0.12)) * smoothstep(0.0, 0.05, v) * smoothstep(0.0, 0.16, arm + (b - 0.5) * 0.10);
	ALPHA = mix(0.88, 0.97, white) * edge * (1.0 - smoothstep(0.1, 0.8, -left));
}
