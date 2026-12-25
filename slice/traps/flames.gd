class_name SliceFlames
extends MultiMeshInstance3D
## Low flames over a piece of ground: one tongue for each point, all of them
## turned to the camera and licking in their own time. heat: 0 out, 1 burning.

const CODE := "
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
uniform float heat = 1.0;
uniform float tall = 1.0; // the measure of the whole fire: its low flames are broad and run into one another
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
varying float seed;
varying float big;
void vertex() {
	seed = INSTANCE_CUSTOM.x;
	big = INSTANCE_CUSTOM.y;
	vec3 foot = MODEL_MATRIX[3].xyz;
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = normalize(mix(INV_VIEW_MATRIX[1].xyz, vec3(0.0, 1.0, 0.0), 0.45));
	// every tongue shoots up, sinks and starts again in its own time; the tall ones are slender
	float beat = fract(TIME * (0.55 + seed * 0.7) + seed * 17.0);
	float grow = smoothstep(0.0, 1.0, heat * 1.6 - seed * 0.6) * (0.5 + 0.75 * sin(3.1416 * pow(beat, 0.7))) * (0.92 + 0.08 * sin(TIME * 11.0 + seed * 40.0));
	vec3 p = foot + right * VERTEX.x * big * mix(1.9, 0.85, smoothstep(0.35, 0.9, big / tall)) + up * (VERTEX.y + 0.42) * big * 1.5 * grow + INV_VIEW_MATRIX[2].xyz * 0.15;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
}
void fragment() {
	vec2 u = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	float n = texture(noise, vec2(UV.x * 0.5 + seed * 7.3, UV.y * 0.42 + TIME * 0.75 + seed * 3.1)).r;
	float m = texture(noise, vec2(UV.x * 1.4 - seed * 5.0, UV.y * 1.1 + TIME * 1.4)).r;
	u.x += (n - 0.5) * 1.5 * u.y;
	float wide = 0.95 * sqrt(max(1.0 - u.y, 0.0)) * mix(0.8, 1.0, smoothstep(0.0, 0.2, u.y)); // broad where it stands on the ground
	float f = 1.0 - abs(u.x) / max(wide, 0.02);
	f = f * 1.1 + (n * 0.9 + m * 0.7 - 0.85) * (0.5 + 1.3 * u.y) - u.y * u.y * 0.55;
	float a = smoothstep(0.08, 0.34, f);
	float hot = f - u.y * 0.45;
	vec3 c = mix(vec3(0.42, 0.03, 0.0), vec3(0.85, 0.16, 0.01), smoothstep(-0.1, 0.3, hot));
	c = mix(c, vec3(0.95, 0.42, 0.05), smoothstep(0.3, 0.62, hot));
	c = mix(c, vec3(1.0, 0.76, 0.3), smoothstep(0.65, 1.05, hot));
	ALBEDO = c;
	ALPHA = a * 0.86 * smoothstep(0.0, 0.25, heat) * smoothstep(0.0, 0.16, u.y + (m - 0.5) * 0.12); // and its foot melts into it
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
	f.mat.set_shader_parameter("tall", big)
	var q := QuadMesh.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = points.size()
	for i in points.size():
		mm.set_instance_transform(i, Transform3D(Basis(), points[i] + Vector3(sin(i * 5.1), 0.0, cos(i * 3.7)) * 0.16))
		mm.set_instance_custom_data(i, Color(fposmod(i * 0.61803, 1.0), big * (0.5 + 0.85 * pow(fposmod(i * 0.377, 1.0), 1.5)), 0, 0))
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
