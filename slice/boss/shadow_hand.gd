class_name SliceShadowHand
extends MeshInstance3D
## Angada's shadow, drawn out long over the ground by her who seizes shadows (arts.gd, seize):
## where it runs towards her it frays into fingers and her light runs in it; turned away by a
## fire it is only a shadow, with a warm edge.

const N := 26
const CODE := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint = vec3(0.3, 0.95, 0.8);
uniform float hers = 1.0; // 1: it runs to her
uniform float long = 5.0;
void fragment() {
	float x = UV.x * 2.0 - 1.0;
	float y = UV.y; // 0 at his feet
	float m = y * long;
	float n1 = texture(noise, vec2(x * 0.16, m * 0.10 - TIME * 0.35 * hers)).r;
	float n2 = texture(noise, vec2(x * 0.42 + 0.3, m * 0.16 - TIME * 0.8 * hers)).r;
	float half_ = mix(0.34, 0.62, smoothstep(0.0, 0.35, y)) * mix(1.0, 0.85, y);
	float sway = x + 0.10 * sin(m * 1.7 - TIME * 3.0) * y * hers;
	float in_by = half_ - abs(sway) + (n1 - 0.5) * 0.45;
	float f = abs(fract(sway * 3.2) - 0.5) * 2.0; // the end frays into fingers
	in_by -= smoothstep(0.62, 1.0, y) * f * 0.95 * mix(0.35, 1.0, hers);
	float body = smoothstep(0.0, mix(0.22, 0.10, hers), in_by) * smoothstep(1.0, 0.9, y);
	float thread = (1.0 - smoothstep(0.02, 0.085, abs(n1 - n2))) * body;
	float rim = body * smoothstep(0.24, 0.05, in_by);
	vec3 warm = vec3(1.4, 0.62, 0.18);
	ALBEDO = mix(vec3(0.008, 0.008, 0.02), mix(warm, tint, hers), clamp(rim * mix(0.45, 0.75, hers) + thread * 0.8 * hers, 0.0, 1.0));
	ALPHA = clamp(body * mix(0.5, 0.86, hers) + rim * 0.2, 0.0, 0.92) * smoothstep(0.0, 0.03, y);
}
"""
static var _shader: Shader
var _m: ShaderMaterial
var _hers := 1.0
var _was := 0


func _init() -> void:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = CODE
	_m = ShaderMaterial.new()
	_m.shader = _shader
	_m.render_priority = -1
	_m.set_shader_parameter("noise", SliceArena._smoke())
	material_override = _m
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true


## From his feet, so far along way. hers: it runs to her.
func reach(lv: Node3D, feet: Vector3, way: Vector3, long: float, hers: bool, tint: Color) -> void:
	var now := Time.get_ticks_msec()
	_hers = move_toward(_hers, 1.0 if hers else 0.0, minf((now - _was) * 0.001, 0.05) * 5.0)
	_was = now
	_m.set_shader_parameter("hers", _hers)
	_m.set_shader_parameter("long", long)
	_m.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	var side := way.cross(Vector3.UP).normalized() * 0.85
	var st := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	for i in N + 1:
		var u := float(i) / N
		for k in 3:
			var p := feet + way * long * u + side * (k - 1)
			st.append(Vector3(p.x, lv.height_at(p.x, p.z) + 0.08, p.z))
			uv.append(Vector2(k * 0.5, u))
			if i < N and k < 2:
				var j := i * 3 + k
				ix.append_array([j, j + 1, j + 3, j + 1, j + 4, j + 3])
	mesh = SliceAim._mesh(st, uv, ix)
	global_transform = Transform3D.IDENTITY
