// What somebody's body has brushed against, and how long ago (slice/brush.gd).
// One small square of ground each: x: brushed last, y: first, z: the way he
// went, w: how hard. A plant bends only when it was touched, all of it at once,
// and then swings back. Nothing here depends on how far away he stands.
global uniform sampler2D brushed : filter_nearest, repeat_disable;
global uniform sampler2D pressed : filter_nearest, repeat_disable; // what lasts, in squares of half a metre: x: flat until, y: how flat, z: scorched when, w: which 32 m of land
global uniform vec4 brush_now; // his place (x, z), the time, 1: Low (one square a plant)

const float SQUARE = 0.25;
const int SQUARES = 64;

float own_number(vec2 root) {
	return fract(sin(dot(floor(root * 20.0), vec2(12.9898, 78.233))) * 43758.5453);
}

// xz: which way and how far it leans (0 to 1), y: how much of that is left
vec3 touched(vec2 at, float luck) {
	ivec2 q = ivec2(floor(at / SQUARE)) & ivec2(SQUARES - 1);
	vec4 b = texelFetch(brushed, q, 0);
	float ago = brush_now.z - b.x;
	if (b.w <= 0.0 || ago > 2.6) return vec3(0.0);
	float reach = max(abs(at.x - brush_now.x), abs(at.y - brush_now.y)); // the squares repeat every 16 m
	float bent = (1.0 - exp(-(b.x - b.y) * 13.0)) * b.w * (1.0 - smoothstep(6.6, 7.6, reach));
	float springs = exp(-ago * (2.1 + luck)) * cos(ago * (6.5 + 3.5 * luck));
	float way = b.z + (luck - 0.5) * 1.5;
	return vec3(sin(way), bent * springs, cos(way));
}

// x: how flat it lies under something heavy (0 to 1), y: how black the fire left it (0 to 1)
vec2 lasting(vec2 at) {
	ivec2 s = ivec2(floor(at / 0.5));
	vec4 b = texelFetch(pressed, s & ivec2(SQUARES - 1), 0);
	ivec2 t = s >> 6;
	int land = (t.x * 7 + t.y * 13) % 61;
	if (land < 0) land += 61;
	if (b.w != float(land + 1)) return vec2(0.0);
	float reach = max(abs(at.x - brush_now.x), abs(at.y - brush_now.y));
	float here = 1.0 - smoothstep(13.5, 15.0, reach);
	float laid = b.y * (1.0 - smoothstep(0.0, 14.0, brush_now.z - b.x));
	float burnt = b.z > 0.0 ? 1.0 - smoothstep(12.0, 40.0, brush_now.z - b.z) : 0.0;
	return vec2(laid, burnt) * here;
}
