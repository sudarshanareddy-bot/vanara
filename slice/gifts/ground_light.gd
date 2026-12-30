class_name SliceGround
extends RefCounted
## Light, water or shadow that runs over the ground like a stain, hills and all: it follows
## the land, its front is ragged and bright, and it sinks away.

const CODE := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 tint = vec3(1.4, 0.8, 0.25);
uniform float r = 6.0;
uniform float front = 0.0; // 0 to 1
uniform float gone = 0.0;
uniform bool fine = false; // a thin bright line, and a glow that follows it
uniform float broad = 1.0; // of the thin line and its glow
uniform float body = 0.2;  // how much of it stays behind the front
void fragment() {
	float d = length(UV);
	float a = texture(noise, UV * 0.11).r;
	float b = texture(noise, UV.yx * 0.31 + 0.3).r;
	float in_by = r * front - d + (a - 0.5) * 2.2 + (b - 0.5) * 0.8;
	float line = smoothstep(0.0, 0.10, in_by) * smoothstep(1.1, 0.12, in_by);
	float veins = 1.0 - smoothstep(0.02, 0.10, abs(a - b)); // it lies in fine threads
	float inside = smoothstep(0.0, 0.3, in_by);
	if (fine) {
		in_by = (r * front - d + (a - 0.5) * 0.7) / broad;
		line = max(smoothstep(0.0, 0.05, in_by) * smoothstep(0.20, 0.08, in_by), smoothstep(-0.05, 0.05, in_by) * smoothstep(1.5, 0.0, in_by) * 0.30);
		veins = 0.0;
		inside = smoothstep(0.0, 0.3, in_by) * smoothstep(4.0, 0.5, in_by);
	}
	float hot = line * smoothstep(1.0, 0.75, front) + veins * inside * body * 2.0;
	ALBEDO = mix(tint * 0.6, tint, clamp(hot, 0.0, 1.0));
	float crack = 0.0;
	if (broad > 1.5) { // the earth is torn: black in front and behind, fire only in the middle
		crack = smoothstep(-0.12, 0.0, in_by) * smoothstep(0.42, 0.16, in_by) * (0.55 + 0.45 * smoothstep(0.35, 0.6, b));
		hot = smoothstep(0.02, 0.07, in_by) * smoothstep(0.16, 0.09, in_by) * smoothstep(0.3, 0.55, texture(noise, UV * 0.7).r);
		ALBEDO = mix(vec3(0.03, 0.02, 0.015), tint, hot);
		crack = max(crack, inside * 0.22);
	}
	ALPHA = clamp(max(crack, hot * 0.85 + inside * body * 0.7), 0.0, 0.9) * (1.0 - gone) * smoothstep(r, r * 0.86, d);
}
"""
static var _shader: Shader


static func paint() -> ShaderMaterial:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = CODE
	var m := ShaderMaterial.new()
	m.shader = _shader
	return m


## It lies there and is moved by hand: shader parameters front (0 to 1) and gone.
static func lay(lv: SliceLevel, at: Vector3, r: float, tint: Color, body := 0.2, fine := false, broad := 1.0) -> MeshInstance3D:
	var m := paint()
	m.render_priority = -1
	m.set_shader_parameter("noise", SliceArena._smoke())
	m.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	m.set_shader_parameter("r", r)
	m.set_shader_parameter("body", body)
	m.set_shader_parameter("fine", fine)
	m.set_shader_parameter("broad", broad)
	var n := SliceGlory.put(lv, SliceDownpour._drape(lv, at, r), m)
	n.global_position = Vector3(at.x, 0, at.z)
	return n


## runs: seconds until it is r metres wide. stays: seconds until it has sunk away after that.
static func spread(lv: SliceLevel, at: Vector3, r: float, tint: Color, runs := 0.6, stays := 1.0, body := 0.2, fine := false) -> MeshInstance3D:
	var n := lay(lv, at, r, tint, body, fine)
	var m: ShaderMaterial = n.material_override
	var tw := n.create_tween()
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("front", v), 0.0, 1.0, runs).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("gone", v), 0.0, 1.0, stays)
	tw.tween_callback(n.queue_free)
	return n
