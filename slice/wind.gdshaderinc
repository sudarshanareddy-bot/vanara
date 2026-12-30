// The wind in leaves: every plant asks the same air, so a gust is seen to run through the wood.
// weather.z is the wind of the sky (1 = a mild day); needs mood.gdshaderinc before it.
const vec2 WIND_WAY = vec2(0.80, 0.60);

float wind_force() {
	return 0.5 + 0.5 * weather.z; // the air never stands quite still
}

// 0: a lull, 1: the gust is here. Fronts some 35 m apart, bent and uneven, that walk with the wind.
float gust_at(vec2 p) {
	float along = dot(p, WIND_WAY);
	float across = dot(p, vec2(-WIND_WAY.y, WIND_WAY.x));
	float front = sin(along * 0.18 - TIME * 1.25 + 1.4 * sin(across * 0.13 + TIME * 0.21));
	return smoothstep(-0.35, 1.0, front) * (0.75 + 0.25 * sin(TIME * 0.37 + across * 0.05));
}

// How far a bough at p leans in metres, for a weight of 1 (the top of a tall crown).
vec3 crown_sway(vec3 p, float gust) {
	float slow = sin(TIME * 1.15 + p.x * 0.21 + p.z * 0.17);
	float other = sin(TIME * 0.83 + p.z * 0.33 - p.x * 0.12 + p.y * 0.2);
	vec2 lean = WIND_WAY * (gust * 0.24 + slow * (0.05 + 0.06 * gust)) + vec2(-WIND_WAY.y, WIND_WAY.x) * other * (0.04 + 0.05 * gust);
	return vec3(lean.x, -0.05 * gust + 0.04 * other, lean.y);
}
