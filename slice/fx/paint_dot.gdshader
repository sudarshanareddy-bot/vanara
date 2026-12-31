// One dab of paint of a remembered person (slice/fx/paint_memory.gd). It knows its place on him
// (where its bone carries it) and finds its own way there out of the grass, and away again.
shader_type spatial;
render_mode unshaded, cull_disabled, skip_vertex_transform, shadows_disabled;

uniform float come = 0.0; // 0: nothing yet, 1: all are on him
uniform float go = 0.0; // 0: on him, 1: all gone
uniform float fine = 0.0; // 0: broad dabs that hide him, 1: a few small flecks on his own body
uniform vec3 mid = vec3(0.0); // where he stands, on the ground
uniform vec3 away = vec3(0.7, 0.55, -0.4);
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 first_0 : source_color = vec3(0.42, 0.62, 0.22);
uniform vec3 first_1 : source_color = vec3(0.80, 0.72, 0.30);
uniform vec3 first_2 : source_color = vec3(0.93, 0.50, 0.30);
uniform vec3 gold : source_color = vec3(1.0, 0.78, 0.42);
uniform float broad = 0.062;
uniform float fleck = 0.012;
uniform float kept = 0.45;
uniform float left = 0.3; // of those, how many stay on him as flecks once he is clear // how many stay as flecks

varying vec3 col;
varying float seed;

float h(float n) {
	return fract(sin(n * 91.345) * 47453.5453);
}

void vertex() {
	float s = INSTANCE_CUSTOM.x;
	float high = INSTANCE_CUSTOM.y; // 0 his feet, 1 his crown
	float s2 = INSTANCE_CUSTOM.z;
	float s3 = INSTANCE_CUSTOM.w;
	seed = s;
	vec3 home = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	// coming: feet first, the face last
	float d = high * 0.40 + s * 0.16;
	float born = smoothstep(d, d + 0.04, come);
	float rise = smoothstep(d, d + 0.18, come);
	float fly = smoothstep(d + 0.10, d + 0.44, come);
	float ang = s2 * 6.2831;
	float rad = mix(0.7, 3.4, sqrt(s3));
	bool leaf = h(s + 0.37) > 0.74;
	vec3 start = mid + vec3(cos(ang) * rad, leaf ? mix(1.7, 3.4, h(s2 + 0.11)) : 0.04 + 0.22 * h(s2 + 0.5), sin(ang) * rad);
	vec3 sway = vec3(sin(TIME * 0.9 + s * 40.0), sin(TIME * 0.7 + s2 * 40.0), cos(TIME * 0.8 + s3 * 40.0));
	vec3 hover = start + vec3(0.0, (leaf ? -0.3 : 0.5 + 0.6 * h(s3 + 0.2)) * rise, 0.0) + 0.10 * sway * rise;
	vec3 p = mix(hover, home, fly);
	float arc = sin(fly * 3.14159);
	float turn = arc * (0.55 + 0.5 * s) * (h(s3 + 0.9) > 0.5 ? 1.0 : -1.0) * 0.8;
	vec2 r = p.xz - mid.xz;
	p.xz = mid.xz + vec2(r.x * cos(turn) - r.y * sin(turn), r.x * sin(turn) + r.y * cos(turn));
	p.y += arc * 0.30;
	p += 0.004 * sway * fly; // on him they still breathe a little
	// going: the feet first, his face stays longest
	float dg = high * 0.42 + s * 0.16;
	float leave = smoothstep(dg, dg + 0.50, go);
	float far = leave * leave;
	vec3 own_way = normalize(vec3(h(s + 0.1) - 0.5, h(s2 + 0.3) - 0.2, h(s3 + 0.7) - 0.5));
	p += (normalize(away) * (0.5 + 1.5 * s2) + own_way * (0.5 + 0.9 * s3)) * far + 0.25 * sway * far;
	// how big
	float keep = step(h(s * 7.3 + 0.2), kept);
	float size = mix(0.011 + 0.008 * s3, broad * (0.65 + 0.7 * s3), fly * fly);
	size *= mix(smoothstep(0.7, 1.0, fly), 1.0, keep); // on the way only some are to be seen; the rest fill him in as they land
	size = mix(size, fleck * (0.6 + 0.8 * s3) * keep * step(h(s * 3.1 + 0.4), left), fine * fly);
	size *= born * (1.0 - smoothstep(0.6, 1.0, leave)) * mix(1.0, 0.4, smoothstep(0.0, 0.6, leave));
	// which colour: of the grass, then his own, then of the evening
	vec3 f = s2 < 0.5 ? first_0 : (s2 < 0.8 ? first_1 : first_2);
	f *= 0.8 + 0.4 * s3;
	vec3 own = pow(COLOR.rgb, vec3(2.2)) * tint * (0.9 + 0.2 * h(s + 0.6));
	col = mix(f, own, smoothstep(0.25, 0.9, fly));
	col = mix(col, gold, leave * 0.75);
	vec4 vp = VIEW_MATRIX * vec4(p, 1.0);
	vp.xyz += normalize(-vp.xyz) * 0.03 * fly; // in front of his own skin
	float a = s * 6.2831;
	vec2 q = vec2(VERTEX.x * cos(a) - VERTEX.y * sin(a), VERTEX.x * sin(a) + VERTEX.y * cos(a));
	vp.xy += q * size * 2.0 * vec2(1.0, 0.8 + 0.4 * s2);
	VERTEX = vp.xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float a = atan(q.y, q.x);
	float r = length(q);
	float edge = 0.80 + 0.13 * sin(a * 3.0 + seed * 30.0) + 0.06 * sin(a * 7.0 + seed * 70.0);
	if (r > edge) {
		discard;
	}
	// thick paint: a darker rim, a stroke across
	ALBEDO = col * (1.0 - 0.22 * smoothstep(edge - 0.3, edge, r)) * (0.95 + 0.07 * sin(q.x * 7.0 + q.y * 3.0 + seed * 20.0));
}
