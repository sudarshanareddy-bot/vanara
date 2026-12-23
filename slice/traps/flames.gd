class_name SliceFlames
extends MultiMeshInstance3D
## Low flames over a piece of ground: one tongue for each point, all of them
## turned to the camera and licking in their own time. heat: 0 out, 1 burning.

const CODE := "
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
uniform float heat = 1.0;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying float seed;
varying float big;
void vertex() {
	seed = INSTANCE_CUSTOM.x;
	big = INSTANCE_CUSTOM.y;
	vec3 foot = MODEL_MATRIX[3].xyz;
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = normalize(mix(INV_VIEW_MATRIX[1].xyz, vec3(0.0, 1.0, 0.0), 0.45));
	float grow = smoothstep(0.0, 1.0, heat) * (0.85 + 0.15 * sin(TIME * 7.0 + seed * 40.0));
	vec3 p = foot + right * VERTEX.x * big * 0.95 + up * (VERTEX.y + 0.42) * big * 1.5 * grow + INV_VIEW_MATRIX[2].xyz * 0.15;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
}
void fragment() {
	vec2 u = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	float n = texture(noise, vec2(UV.x * 0.55 + seed * 7.3, UV.y * 0.5 + TIME * 0.85 + seed * 3.1)).r;
	float m = texture(noise, vec2(UV.x * 1.3 - seed * 5.0, UV.y * 0.9 + TIME * 1.5)).r;
	u.x += (n - 0.5) * 0.9 * u.y;
	float body = 1.0 - smoothstep(0.0, 1.0, length(vec2(u.x * 1.25, (u.y - 0.24) * (u.y > 0.24 ? 1.3 : 3.6))));
	float f = body * 1.55 + (n * 0.75 + m * 0.45 - 0.62) * (0.35 + u.y) - u.y * 0.2;
	float a = smoothstep(0.2, 0.42, f);
	vec3 c = mix(vec3(0.62, 0.07, 0.01), vec3(1.0, 0.34, 0.03), smoothstep(0.22, 0.52, f));
	c = mix(c, vec3(1.0, 0.72, 0.2), smoothstep(0.55, 0.95, f));
	c = mix(c, vec3(1.0, 0.93, 0.62), smoothstep(1.0, 1.4, f));
	ALBEDO = c * 1.25;
	ALPHA = a * 0.94 * smoothstep(0.0, 0.25, heat);
}
"

static var _shader: Shader
static var _noise: NoiseTexture2D

var mat: ShaderMaterial
var heat := 0.0:
	set(v):
		heat = v
		visible = v > 0.01
		mat.set_shader_parameter("heat", v)


## points in the world; big: how tall, more or less, in metres.
static func over(points: Array, big: float) -> SliceFlames:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = CODE
		_noise = NoiseTexture2D.new()
		_noise.width = 128
		_noise.height = 128
		_noise.seamless = true
		_noise.noise = FastNoiseLite.new()
		_noise.noise.frequency = 0.035
	var f := SliceFlames.new()
	f.mat = ShaderMaterial.new()
	f.mat.shader = _shader
	f.mat.set_shader_parameter("noise", _noise)
	var q := QuadMesh.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = points.size()
	for i in points.size():
		mm.set_instance_transform(i, Transform3D(Basis(), points[i]))
		mm.set_instance_custom_data(i, Color(fposmod(i * 0.61803, 1.0), big * (0.8 + 0.4 * fposmod(i * 0.377, 1.0)), 0, 0))
	f.multimesh = mm
	f.material_override = f.mat
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.top_level = true
	f.extra_cull_margin = big * 2.0
	f.heat = 1.0
	return f


static func light(big: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.5, 0.16)
	l.light_energy = 2.2
	l.omni_range = 4.5 * big
	l.shadow_enabled = false
	return l
