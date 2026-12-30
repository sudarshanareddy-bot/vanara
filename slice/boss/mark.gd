class_name SliceMark
extends MeshInstance3D
## A warning on the ground, drawn as if with charcoal and lit by embers. It
## fills up until the blow lands. Lies on the land, hills and all.
## Shapes: ring (far), fan (far, arc in degrees), lane (far, wide).

const CODE := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D noise_tex : repeat_enable;
uniform int shape = 0;
uniform float far = 4.0;
uniform float half_arc = 1.5;
uniform float wide = 2.0;
uniform float turn = 0.0;
uniform float fill = 0.0;
uniform float shown = 1.0;
uniform bool shade = false; // no blow but something that falls: its shadow, growing darker and sharper
void fragment() {
	float c = cos(turn);
	float s = sin(turn);
	vec2 p = vec2(UV.x * c - UV.y * s, UV.x * s + UV.y * c); // y runs ahead of him
	float grain = texture(noise_tex, UV * 0.23).r;
	float fine = texture(noise_tex, UV * vec2(1.1, 0.35)).r;
	float r = length(p);
	float in_by; // metres inside the edge
	float along; // 0 where the blow starts, 1 at the edge
	if (shape == 2) {
		in_by = min(wide * 0.5 - abs(p.x), min(p.y, far - p.y));
		along = p.y / far;
	} else {
		in_by = far - r;
		along = r / far;
		if (shape == 1 && half_arc < 3.1) {
			float a = abs(atan(p.x, p.y));
			in_by = min(in_by, (half_arc - a) * r);
		}
	}
	in_by += (grain - 0.5) * 0.22;
	float inside = smoothstep(0.0, 0.05, in_by);
	float line = inside * (1.0 - smoothstep(0.1, 0.24, in_by));
	float full = inside * step(along, fill) * (0.3 + 0.7 * smoothstep(0.35, 0.7, fine));
	float front = inside * smoothstep(0.1, 0.0, abs(along - fill));
	float smudge = inside * (0.3 + 0.35 * smoothstep(0.3, 0.7, grain));
	vec3 ember = mix(vec3(0.85, 0.07, 0.015), vec3(2.0, 0.42, 0.06), fill * fill);
	float hot = clamp(line + full * 0.32 + front * 0.45, 0.0, 1.0);
	if (shade) {
		float soft = mix(far * 0.75, 0.16, fill * fill);
		float dark = smoothstep(0.0, soft, far * mix(0.55, 1.0, fill) - r + (grain - 0.5) * 0.12);
		float rim = inside * (1.0 - smoothstep(0.03, 0.12, in_by)) * (0.45 + 0.55 * step(0.45, fine)); // dust that already trembles
		ALBEDO = mix(vec3(0.015, 0.012, 0.01), vec3(0.62, 0.50, 0.34), rim * (1.0 - dark * 0.6));
		ALPHA = clamp(dark * mix(0.35, 0.82, fill) + rim * 0.55, 0.0, 0.9) * shown;
	} else {
	ALBEDO = mix(vec3(0.02), ember, hot);
	ALPHA = clamp(smudge + hot, 0.0, 0.92) * shown;
	}
}
"""
static var _shader: Shader

var level: Node3D
var mat: ShaderMaterial
var reach := 5.0
var _laid := Vector3.INF


func lay(lv: Node3D, shape: String, at: Vector3, yaw: float, size: Dictionary) -> void:
	level = lv
	if _shader == null:
		_shader = Shader.new()
		_shader.code = CODE
	mat = ShaderMaterial.new()
	mat.shader = _shader
	mat.set_shader_parameter("noise_tex", SliceRakshasa.noise())
	mat.set_shader_parameter("shape", ["ring", "fan", "lane"].find(shape))
	mat.set_shader_parameter("far", size.far)
	mat.set_shader_parameter("half_arc", deg_to_rad(size.get("arc", 360.0)) * 0.5)
	mat.set_shader_parameter("wide", size.get("wide", 1.0))
	mat.set_shader_parameter("shade", size.get("shade", false))
	reach = size.far + 0.3
	material_override = mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	turn(at, yaw)


func turn(at: Vector3, yaw: float) -> void:
	mat.set_shader_parameter("turn", yaw)
	if at.distance_to(_laid) > 0.12:
		_drape(at)


func fill(k: float) -> void:
	mat.set_shader_parameter("fill", k)


func _drape(at: Vector3) -> void:
	_laid = at
	global_position = Vector3(at.x, 0, at.z)
	var n := 24 if reach < 8.0 else 40
	var st := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	for j in n + 1:
		for i in n + 1:
			var x := lerpf(-reach, reach, float(i) / n)
			var z := lerpf(-reach, reach, float(j) / n)
			st.append(Vector3(x, level.height_at(at.x + x, at.z + z) + 0.09, z))
			uv.append(Vector2(x, z))
			if i < n and j < n:
				var k := j * (n + 1) + i
				ix.append_array([k, k + 1, k + n + 1, k + 1, k + n + 2, k + n + 1])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = st
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	mesh = m


func fade() -> void:
	var tw := create_tween().set_ignore_time_scale() # gone at once, also while a parry holds time still
	tw.tween_method(func(v): mat.set_shader_parameter("shown", v), 1.0, 0.0, 0.18)
	tw.tween_callback(queue_free)
