class_name SliceDome
extends MeshInstance3D
## The sky above the trees for every hour and weather but a plain clear day,
## which has its photograph. A shell round the camera, drawn before everything
## that is see-through: seldom in the picture (the title, Vikata's entrance, low
## cameras), so it costs nothing in play.

const CODE := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, skip_vertex_transform, fog_disabled;
uniform vec4 top : source_color;
uniform vec4 low : source_color;
uniform float cover = 1.0; // hides the photograph
uniform float cloud = 0.0;
uniform float stars = 0.0;
uniform vec3 east = vec3(0.0); // the glow over the place where the sun comes up
uniform vec3 east_way = vec3(0.0, 0.0, 1.0);
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying vec3 way;
void vertex() {
	way = VERTEX;
	VERTEX = mat3(VIEW_MATRIX) * VERTEX * 1000.0;
}
void fragment() {
	vec3 d = normalize(way);
	float up = max(d.y, 0.0);
	vec3 c = mix(low.rgb, top.rgb, pow(up, 0.55));
	vec2 p = d.xz / (up + 0.18);
	float n = texture(noise, p * 0.09 + TIME * 0.0035).r * 0.65 + texture(noise, p * 0.27 - TIME * 0.005).r * 0.35;
	float heavy = smoothstep(0.62 - cloud * 0.45, 0.80 - cloud * 0.15, n) * smoothstep(0.0, 0.12, up);
	vec3 grey = mix(low.rgb * 0.92, top.rgb * 0.72, smoothstep(0.45, 0.75, n));
	if (stars > 0.01) {
		vec2 q = p * 26.0;
		vec2 cell = floor(q);
		vec4 r = fract(sin(vec4(dot(cell, vec2(12.9, 78.2)), dot(cell, vec2(39.3, 11.1)), dot(cell, vec2(73.1, 52.2)), dot(cell, vec2(93.9, 67.3)))) * vec4(43758.5, 22578.1, 19642.3, 31415.9));
		float s = smoothstep(0.09, 0.0, length(fract(q) - 0.2 - r.xy * 0.6)) * step(0.62, r.z) * mix(0.3, 1.6, r.w * r.w);
		c += vec3(0.85, 0.92, 1.0) * s * stars * smoothstep(0.05, 0.3, up) * (0.8 + 0.2 * sin(TIME * 2.0 + r.w * 40.0));
	}
	float near_sun = max(dot(normalize(vec3(d.x, 0.0, d.z)), east_way), 0.0);
	vec3 dawn = east * (pow(near_sun, 2.5) * exp(-up * 3.2) + 0.7 * pow(near_sun, 14.0) * exp(-up * 7.0));
	ALBEDO = mix(c, grey, heavy * min(cloud + 0.35, 1.0)) * (1.0 - 0.6 * clamp(length(dawn), 0.0, 1.0)) + dawn;
	ALPHA = cover;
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


func show_sky(now: Dictionary) -> void:
	visible = now.dome > 0.01
	if visible:
		_mat.set_shader_parameter("cover", now.dome)
		_mat.set_shader_parameter("top", now.top)
		_mat.set_shader_parameter("low", now.fog.darkened(0.28 * now.storm))
		_mat.set_shader_parameter("cloud", now.cloud)
		_mat.set_shader_parameter("east", Vector3(now.east.r, now.east.g, now.east.b))
		_mat.set_shader_parameter("east_way", Basis(Vector3.UP, deg_to_rad(now.from)) * Vector3.BACK)
		_mat.set_shader_parameter("stars", now.stars * (1.0 - now.cloud))
