class_name SliceDome
extends MeshInstance3D
## The sky above the trees for every hour and weather but a plain clear day,
## which has its photograph. A shell round the camera, drawn before everything
## that is see-through: seldom in the picture (the title, Vikata's entrance, low
## cameras), so it costs nothing in play.

const CODE := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
uniform vec4 top : source_color;
uniform vec4 low : source_color;
uniform float cover = 1.0; // hides the photograph
uniform float cloud = 0.0;
uniform float stars = 0.0;
uniform vec3 east = vec3(0.0); // the glow over the place where the sun comes up
uniform vec3 sun_way = vec3(0.0, 0.7, 0.7); // where the sun (at night the moon) stands
uniform vec3 sun = vec3(1.0); // its colour, black: none to be seen
uniform float night = 0.0;
uniform float ridges = 0.0; // blue mountains all round, beyond everything that is built
uniform vec3 open_way = vec3(0.0); // x, z: that side is open sea; z 1: there is one
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec3 way;
void vertex() {
	way = VERTEX;
	vec4 at = PROJECTION_MATRIX * vec4(mat3(VIEW_MATRIX) * VERTEX * 100.0, 1.0);
	at.z = at.w * 1e-6; // behind everything, however near the camera's end is
	POSITION = at;
}
float heap(vec2 p) {
	float slow = textureLod(noise, p * 0.05 + TIME * 0.0009, 0.0).r;
	float mid = texture(noise, p * 0.135 + slow * 0.12 + TIME * 0.0016).r;
	return slow * 0.52 + mid * 0.33 + texture(noise, p * 0.47 - TIME * 0.002).r * 0.15;
}
void fragment() {
	vec3 d = normalize(way);
	float up = max(d.y, 0.0);
	vec3 c = mix(low.rgb, top.rgb, pow(up, 0.46));
	float at_sun = max(dot(d, sun_way), 0.0);
	float level_sun = max(dot(normalize(vec3(d.x, 0.0, d.z)), normalize(vec3(sun_way.x, 0.0, sun_way.z))), 0.0);
	float open = 1.0 - smoothstep(0.1, 0.9, cloud);
	// the air round the sun shines, most of it low over the land
	c += sun * (0.06 * pow(at_sun, 6.0) + 0.22 * pow(at_sun, 48.0) + 0.05 * pow(level_sun, 5.0) * exp(-up * 5.0)) * (0.25 + 0.75 * open) * (1.0 - 0.75 * night);
	vec2 p = d.xz / (up + 0.18);
	if (stars > 0.01) {
		vec2 q = p * 26.0;
		vec2 cell = floor(q);
		vec4 r = fract(sin(vec4(dot(cell, vec2(12.9, 78.2)), dot(cell, vec2(39.3, 11.1)), dot(cell, vec2(73.1, 52.2)), dot(cell, vec2(93.9, 67.3)))) * vec4(43758.5, 22578.1, 19642.3, 31415.9));
		float s = smoothstep(0.09, 0.0, length(fract(q) - 0.2 - r.xy * 0.6)) * step(0.62, r.z) * mix(0.3, 1.6, r.w * r.w);
		c += vec3(0.85, 0.92, 1.0) * s * stars * smoothstep(0.05, 0.3, up) * (0.8 + 0.2 * sin(TIME * 2.0 + r.w * 40.0));
	}
	float disc = smoothstep(mix(0.99985, 0.99965, night), mix(0.99992, 0.99972, night), dot(d, sun_way));
	c += sun * disc * mix(9.0, 1.3, night) * open;
	// clouds heap up: bright where they face the sun, grey-blue beneath, a burning edge before it
	float n = heap(p);
	float toward = heap(p + sun_way.xz * 0.16);
	float need = mix(0.555, 0.30, cloud);
	float thick = smoothstep(need, need + mix(0.20, 0.34, cloud), n);
	float cloudy = smoothstep(need, need + mix(0.07, 0.20, cloud), n) * smoothstep(0.0, 0.10, up);
	float lit = clamp(0.62 + (n - toward) * 5.0 - thick * 0.30, 0.0, 1.0);
	vec3 dim = mix(low.rgb, top.rgb, 0.55) * mix(0.92, 0.80, cloud);
	vec3 bright = mix(low.rgb * 1.1 + sun * 0.28, low.rgb * 1.02, cloud) * mix(1.0, 0.75, night);
	vec3 puff = mix(dim, bright, lit);
	puff += sun * pow(at_sun, 9.0) * (1.0 - thick) * 0.55 * open * (1.0 - night);
	puff = mix(puff, c, 0.45 * exp(-up * 7.0)); // the far ones sink into the haze
	c = mix(c, puff, cloudy * mix(0.88, 1.0, cloud));
	vec3 dawn = east * (pow(level_sun, 2.5) * exp(-up * 3.2) + 0.7 * pow(level_sun, 14.0) * exp(-up * 7.0));
	c = c * (1.0 - 0.6 * clamp(length(dawn), 0.0, 1.0)) + dawn;
	float seen = cover;
	if (ridges > 0.01 && d.y < 0.3) {
		vec2 round_ = normalize(d.xz);
		float land = ridges * (1.0 - open_way.z * smoothstep(-0.45, 0.25, dot(round_, open_way.xy)));
		for (int i = 0; i < 3; i++) {
			float f = float(i);
			vec2 q = round_ * (0.42 + 0.17 * f) + f * vec2(0.37, 0.61);
			float big = textureLod(noise, q, 1.0).r;
			float fine = textureLod(noise, q * 3.7, 0.0).r;
			float high = (max(big - 0.30, 0.0) * (0.25 - 0.055 * f) + (fine - 0.5) * 0.020 + 0.014 - 0.006 * f) * land;
			float in_ = smoothstep(0.0, 0.0022, high - d.y) * smoothstep(0.004, 0.016, high);
			vec2 fold = q * (3.7 + d.y * 5.0) + d.y * 0.4;
			float face = textureLod(noise, fold + sun_way.xz * 0.02, 0.5).r - textureLod(noise, fold, 0.5).r; // the slopes that look at the sun
			vec3 blue = mix(low.rgb * 0.86, top.rgb * vec3(0.36, 0.52, 0.50), 0.48 + 0.18 * f);
			blue += sun * clamp(face * 0.9, -0.05, 0.08) * (1.0 - night) * open;
			blue = mix(low.rgb, blue, smoothstep(-0.02, max(high, 0.02) * 0.9, d.y) * 0.75 + 0.25); // mist lies in the valleys
			blue += dawn * 0.35;
			c = mix(c, blue, in_);
			seen = max(seen, in_);
		}
	}
	ALBEDO = c;
	ALPHA = seen;
}
"""

var _mat := ShaderMaterial.new()


func _ready() -> void:
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	mesh = ball
	var sh := Shader.new()
	sh.code = CODE
	_mat.shader = sh
	_mat.render_priority = -128
	var t := NoiseTexture2D.new()
	t.noise = FastNoiseLite.new()
	t.noise.frequency = 0.012
	t.noise.fractal_octaves = 5
	t.seamless = true
	t.generate_mipmaps = true
	_mat.set_shader_parameter("noise", t)
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3.ONE * -50000.0, Vector3.ONE * 100000.0) # wherever he flies: with 1500 m the sky went out over the open sea


## Which sides have mountains far off: none by the open sea, in a cave or on an island.
func stand_in(land: SliceCountry) -> void:
	var much := 0.0 if land.walls > 0.0 or not land.road.is_empty() or land.water == "isle" else clampf(land.steep_hills, 0.35, 1.0)
	_ridges = much
	var side := {"-x": Vector2(-1, 0), "x": Vector2(1, 0), "z": Vector2(0, 1), "-z": Vector2(0, -1)}
	var way: Vector2 = side.get(land.plan.realm.get("side", "-x"), Vector2(-1, 0))
	_mat.set_shader_parameter("open_way", Vector3(way.x, way.y, 1.0 if land.water == "sea" else 0.0))


var _ridges := 0.0


func show_sky(now: Dictionary) -> void:
	var far: float = _ridges * (1.0 - float(now.get("roof", 0.0)))
	visible = now.dome > 0.01 or far > 0.01
	if visible:
		_mat.set_shader_parameter("cover", now.dome)
		_mat.set_shader_parameter("top", now.top)
		_mat.set_shader_parameter("low", now.fog.darkened(0.28 * now.storm))
		_mat.set_shader_parameter("cloud", now.cloud)
		_mat.set_shader_parameter("east", Vector3(now.east.r, now.east.g, now.east.b))
		_mat.set_shader_parameter("sun_way", Basis.from_euler(Vector3(-deg_to_rad(now.high), deg_to_rad(now.from), 0)) * Vector3.BACK)
		var s: Color = now.sun * (1.0 - float(now.get("roof", 0.0)))
		_mat.set_shader_parameter("sun", Vector3(s.r, s.g, s.b))
		_mat.set_shader_parameter("night", now.night)
		_mat.set_shader_parameter("ridges", far * (1.0 - 0.6 * now.low_mist))
		_mat.set_shader_parameter("stars", now.stars * (1.0 - now.cloud))
