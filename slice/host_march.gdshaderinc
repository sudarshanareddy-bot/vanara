// The march of the host: each man (host.gdshader) and each banner (host_flag.gdshader) goes his own straight way.
// The same sums stand in slice/extras/host.gd, where(): change both together.
uniform sampler2D near_land : filter_linear, repeat_disable; // heights, one a metre
uniform sampler2D far_land : filter_linear, repeat_disable;
uniform vec4 near_at; // x, z, wide, deep
uniform vec4 far_at;
uniform float clock = 0.0;
instance uniform vec4 how = vec4(-100.0, -1000.0, 0.0, 0.0); // x: when the change began, y: the lowest floor under them (a wall, a bridge), z: length of a stream, w: their speed
instance uniform vec4 came = vec4(0.0, 0.0, 0.0, -100.0); // a march: x, z from where, z: how the troop was turned against now, w: when it began. Led: x metres gone, y how much they step
instance uniform vec4 goes = vec4(0.0); // x, z: the middle of the front rank where they go; z, w: sine and cosine of came.z

float land(vec2 p) {
	vec2 u = (p - near_at.xy) / near_at.zw;
	float y;
	if (u.x > 0.0 && u.y > 0.0 && u.x < 1.0 && u.y < 1.0) {
		y = textureLod(near_land, (u * near_at.zw + 0.5) / vec2(textureSize(near_land, 0)), 0.0).r;
	} else {
		y = textureLod(far_land, (p - far_at.xy) / far_at.zw, 0.0).r;
	}
	return max(y, how.y);
}

vec2 toward(vec2 a, vec2 b, float k) { // turns from one way to the other
	vec2 v = mix(a, b, k);
	return normalize(v + vec2(a.y, -a.x) * (1.0 - abs(2.0 * k - 1.0)) * max(0.0, -dot(a, b)) * 0.5);
}

// own: his pace. at, face: where he belongs, then where he is. legs: how much of him runs, trod: metres gone, k: 1 when he does the new thing
void march(float own, inout vec2 at, inout vec2 face, inout float legs, inout float trod, inout float k) {
	vec2 off = at - goes.xy;
	vec2 from = came.xy + vec2(off.x * goes.w + off.y * goes.z, off.y * goes.w - off.x * goes.z);
	vec2 way = at - from;
	float far = length(way);
	if (far < 0.3) {
		return;
	}
	vec2 dir = way / far;
	vec2 first = vec2(face.x * goes.w + face.y * goes.z, face.y * goes.w - face.x * goes.z);
	float v = min(how.w * (0.92 + 0.16 * fract(own * 5.3)), far / 0.7);
	float all = far / v + 0.7;
	float t = clock - came.w - own * 0.9;
	trod = t <= 0.0 ? 0.0 : (t < 0.7 ? v * t * t / 1.4 : (t < all - 0.7 ? v * (t - 0.35) : (t < all ? far - v * (all - t) * (all - t) / 1.4 : far)));
	at = from + dir * trod;
	legs = smoothstep(0.0, 0.25, t) * (1.0 - smoothstep(all - 0.2, all + 0.15, t));
	k = step(0.3, t);
	face = t < all * 0.5 ? toward(first, dir, smoothstep(0.0, 0.4, t)) : toward(dir, face, smoothstep(all - 0.25, all + 0.2, t));
}
