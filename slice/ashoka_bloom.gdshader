shader_type spatial;
render_mode cull_disabled;
// Heads of ashoka flowers, on the tree or fallen. On a tree they fold away before the camera with the leaves they
// sit among (as in foliage.gdshader), whole, by shrinking into their twig.
global uniform vec3 hero_chest;
global uniform float hero_room;
global uniform vec4 crown_at;
varying float luck;

void vertex() {
	luck = INSTANCE_CUSTOM.x;
	vec3 mid = MODEL_MATRIX[3].xyz;
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 dir = hero_chest - eye;
	float len = max(length(dir), 0.01);
	dir /= len;
	float along = dot(mid - eye, dir);
	float over = 0.0;
	if (len < 40.0 && mid.y > hero_chest.y + 0.4) {
		float off = length(mid - eye - dir * along) / max(hero_room, 0.3);
		over = smoothstep(0.9, 2.2, len - along) * step(0.0, along) * (1.0 - smoothstep(1.5, 2.7, off + luck * 0.6));
	}
	if (crown_at.w > 0.0) over = max(over, 1.0 - smoothstep(3.0, 4.2, length(mid - eye) + luck * 0.5));
	VERTEX *= 1.0 - over;
}

void fragment() {
	vec3 c = COLOR.rgb;
	c = pow(max(c, vec3(0.0)), vec3(2.2)); // never below 0: at a petal's edge the smoothed picture reads the colour a little outside it, and a negative blue became a white glowing dot
	c = mix(c, c * vec3(0.78, 0.55, 0.6), luck * 0.6);
	ALBEDO = c * vec3(1.0, 0.82, 0.7);
	ROUGHNESS = 0.75;
	SPECULAR = 0.25;
	BACKLIGHT = c * 0.25;
}
