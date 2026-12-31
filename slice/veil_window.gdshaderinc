// Nothing hides him: a round window opens softly in whatever is built and stands between the camera and Angada.
// In fragment(): if (veil_open(world position, FRAGCOORD.xy)) discard;   veil.gd sets the two globals every frame.
global uniform vec3 veil_eye;
global uniform vec4 veil_at; // his chest; w: how wide the window is, metres (0: none)

bool veil_open(vec3 p, vec2 px) {
	vec3 d = veil_at.xyz - veil_eye;
	float l = max(length(d), 0.01);
	d /= l;
	float a = dot(p - veil_eye, d);
	float o = smoothstep(0.7, 1.9, l - a) * smoothstep(0.0, 0.6, a) * (1.0 - smoothstep(max(veil_at.w * 0.45, veil_at.w - 1.4), veil_at.w, length(p - veil_eye - d * a)));
	o *= smoothstep(-0.9, -0.3, p.y - veil_at.y); // the floor he stands on stays
	return o > 0.0 && fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715)))) < o * mix(0.93, 1.0, smoothstep(2.0, 5.0, veil_at.w)); // wide open nothing of the wall is left to flicker
}
