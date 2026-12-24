shader_type canvas_item;
// While the leaves hide him the edges of the picture go soft and cool, and the
// middle stays as sharp as ever.
uniform sampler2D seen : hint_screen_texture, filter_linear_mipmap;
uniform float k = 0.0;

void fragment() {
	vec2 q = (UV - 0.5) * vec2(1.0, 0.92);
	float edge = smoothstep(0.40, 0.68, length(q)) * k;
	vec3 c = textureLod(seen, SCREEN_UV, edge * 2.2).rgb;
	float grey = dot(c, vec3(0.3, 0.59, 0.11));
	c = mix(c, mix(vec3(grey), c, 0.55) * vec3(0.62, 0.84, 0.86), edge * 0.7);
	COLOR = vec4(c, smoothstep(0.0, 0.05, edge));
}
