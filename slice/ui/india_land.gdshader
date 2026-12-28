// The painted land of the chapter map: the sea and the rivers move, land that
// the rakshasas hold lies ashen, land that is free again is fresh and green.
shader_type canvas_item;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec4 ground; // the picture: where it begins and how large it is, in degrees
uniform vec4 whole; // the land it is a piece of: its rim is soft, the seams between pieces are not
uniform float blur = 3.0;
uniform float unit = 1.0; // degrees to one step of the pattern
uniform float clock = 0.0;
uniform float here = 1.0; // how far this picture has come up over the one below
uniform float rim = 0.0; // how broad its soft edge is
uniform vec4 way[11]; // the road to a chapter: from, to
uniform vec4 state[11]; // how far the chapter reaches, open 0-1, freed 0-1, unused

float cloud(vec2 u) {
	float a = texture(noise, u * 0.11 + vec2(clock * 0.0045, clock * 0.0012)).r;
	float b = texture(noise, u * 0.31 + vec2(clock * 0.008, -clock * 0.002)).r;
	return smoothstep(0.54, 0.72, a * 0.72 + b * 0.28);
}

void fragment() {
	vec2 geo = ground.xy + UV * ground.zw;
	vec2 u = geo / unit;
	vec3 soft = textureLod(TEXTURE, UV, blur).rgb;
	float sea = smoothstep(0.07, 0.17, soft.b - soft.r);
	float n1 = texture(noise, u * 0.55 + vec2(clock * 0.012, clock * 0.007)).r;
	float n2 = texture(noise, u * 0.61 - vec2(clock * 0.010, clock * 0.013)).r;
	vec2 push = (vec2(n1, n2) - 0.5) * 0.035 * unit / ground.zw * sea;
	vec3 c = texture(TEXTURE, UV + push).rgb;
	float net = (1.0 - abs(n1 * 2.0 - 1.0)) * (1.0 - abs(n2 * 2.0 - 1.0));
	c += vec3(0.55, 0.72, 0.68) * smoothstep(0.86, 0.985, net) * sea * 0.22;
	c *= 1.0 - sea * 0.16 * smoothstep(0.5, 0.2, n1);

	float grain = texture(noise, u * 0.9).r - 0.5;
	float sick = 0.0;
	float well = 0.0;
	for (int i = 0; i < 11; i++) {
		if (state[i].x > 0.0) {
			float near = 1.0 - smoothstep(0.6, 1.15, distance(geo, way[i].zw) / state[i].x + grain * 0.9);
			sick = max(sick, near * (1.0 - state[i].z));
			well = max(well, near * state[i].z);
		}
	}
	float g = dot(c, vec3(0.3, 0.55, 0.15));
	vec3 ash = mix(vec3(g), c, 0.25) * vec3(0.92, 0.72, 0.72);
	float crack = 1.0 - abs(texture(noise, u * 1.7).r * 2.0 - 1.0);
	ash += vec3(0.75, 0.20, 0.03) * smoothstep(0.93, 1.0, crack) * (0.45 + 0.3 * sin(clock * 1.3 + u.x * 4.0));
	c = mix(c, ash, sick * (0.86 - 0.5 * sea));
	c = mix(c, mix(vec3(g), c, 1.32) * vec3(1.03, 1.10, 0.98), well * (1.0 - sea));
	c *= 1.0 - 0.26 * cloud(u + vec2(-0.22, -0.32));
	float a = here;
	if (rim > 0.0) {
		vec2 q = (geo - whole.xy) / whole.zw;
		vec2 e = min(q, 1.0 - q) * vec2(1.0, 0.62);
		a *= smoothstep(0.0, rim, min(e.x, e.y) + grain * rim * 0.5);
	}
	COLOR = vec4(c, COLOR.a * a);
}
