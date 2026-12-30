class_name SliceBolt
extends RefCounted
## One stroke of lightning from a to b: a jagged thread, white in its heart and blue round it,
## with thinner branches. It is there at once, flickers, and burns away from its thin ends.

const CODE := """
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
uniform vec3 tint = vec3(0.5, 0.78, 1.7);
uniform float k = 0.0;
void fragment() {
	float side = abs(UV.y * 2.0 - 1.0);
	float thin = mix(0.30, 0.10, k);
	float core = smoothstep(thin, thin * 0.35, side);
	float glow = pow(1.0 - side, 2.2);
	float flick = k < 0.22 || (k > 0.34 && k < 0.5) || k > 0.6 ? 1.0 : 0.35;
	float gone = smoothstep(0.35, 1.0, k + COLOR.r * 0.35);
	ALBEDO = mix(tint * mix(0.35, 1.0, glow), vec3(1.55, 1.7, 1.9), core);
	ALPHA = clamp(core + glow * 0.62, 0.0, 1.0) * flick * (1.0 - gone);
}
"""
static var _shader: Shader


static func strike(lv: Node3D, a: Vector3, b: Vector3, wide: float, secs := 0.35, twigs := 3, tint := Color(0.50, 0.78, 1.7)) -> void:
	var cam := lv.get_viewport().get_camera_3d()
	var eye := cam.global_position if cam else a + Vector3(0, 3, 10)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var long := a.distance_to(b)
	var way := _way(a, b, clampi(int(long / 0.8), 5, 26), long * 0.05)
	_thread(st, way, wide * 2.6, 0.0, eye)
	for i in twigs:
		var j := randi_range(1, way.size() - 2)
		var d := ((b - a).normalized() + Vector3(randf_range(-1, 1), randf_range(-0.5, 0.5), randf_range(-1, 1)) * 0.9).normalized()
		var far := long * randf_range(0.10, 0.24)
		_thread(st, _way(way[j], way[j] + d * far, 5, far * 0.12), wide * 1.2, 0.5, eye)
	if _shader == null:
		_shader = Shader.new()
		_shader.code = CODE
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	var n := SliceGlory.put(lv, st.commit(), m)
	n.global_transform = Transform3D()
	var tw := n.create_tween()
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("k", v), 0.0, 1.0, secs)
	tw.tween_callback(n.queue_free)


## Large bends first, small ones between them, as it is in the sky.
static func _way(a: Vector3, b: Vector3, n: int, off: float) -> PackedVector3Array:
	var out := PackedVector3Array([a])
	var big := []
	for i in 6:
		big.append(Vector3(randf_range(-1, 1), randf_range(-0.3, 0.3), randf_range(-1, 1)))
	for i in range(1, n):
		var u := float(i) / n
		var q := u * 4.0
		var o: Vector3 = (big[int(q)] as Vector3).lerp(big[int(q) + 1], fmod(q, 1.0)) + Vector3(randf_range(-1, 1), randf_range(-0.4, 0.4), randf_range(-1, 1)) * 0.45
		out.append(a.lerp(b, u) + o * off * minf(1.0, minf(u, 1.0 - u) * 6.0))
	out.append(b)
	return out


static func _thread(st: SurfaceTool, way: PackedVector3Array, wide: float, thin: float, eye: Vector3) -> void:
	var was := []
	for i in way.size():
		var d := (way[mini(i + 1, way.size() - 1)] - way[maxi(i - 1, 0)]).normalized()
		var u := float(i) / (way.size() - 1)
		var side := d.cross((way[i] - eye).normalized()).normalized() * wide * 0.5 * (1.0 - u * (0.35 if thin == 0.0 else 0.9))
		var row := [way[i] + side, way[i] - side]
		if i > 0:
			for q in [[was, 0], [was, 1], [row, 1], [was, 0], [row, 1], [row, 0]]:
				st.set_color(Color(maxf(thin, u * 0.3), 0, 0))
				st.set_uv(Vector2(0, q[1]))
				st.add_vertex(q[0][q[1]])
		was = row
