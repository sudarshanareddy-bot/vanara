// Where the earth of a land lies open between its grass: read by the ground and by the grass, so that no blade
// stands on a bare patch. much: 0 none of it, 1 nearly all (realm "soil_much").
float open_soil(sampler2D m, vec2 p, float much) {
	if (much <= 0.0) return 0.0;
	float n = texture(m, p * 0.041 + 0.4).r * 0.62 + texture(m, p * 0.17 + 0.1).r * 0.38;
	float at = mix(0.68, 0.34, much);
	return smoothstep(at - 0.07, at + 0.07, n);
}
