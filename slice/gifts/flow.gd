class_name SliceFlow
extends RefCounted
## Brush strokes that run through the air or over the ground: wind, water, light, fire-dust.
## Many strokes are one mesh and one draw call; flow.gdshader moves them. The same style as
## the arc of the mace (slice/gold_arc.gd): pale heart, full colour, dark rim, torn tail.
##   var s := SliceFlow.new(); s.line(points, 0.2); s.coil(...); s.lay(level, at, colour, 0.8, {...})

const SHADER := preload("res://slice/gifts/flow.gdshader")

var _st := SurfaceTool.new()
var _n := 0
var _lo := Vector3.INF
var _hi := -Vector3.INF


func _init() -> void:
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)


## One stroke through these points. wide: half its width in the middle. late: 0 to 1, how much later it sets off.
func line(way: PackedVector3Array, wide: float, late := 0.0, luck := -1.0) -> SliceFlow:
	if luck < 0.0:
		luck = randf()
	var n := way.size()
	var long := 0.0
	var c := Color(luck, late, 0)
	for i in n:
		if i > 0:
			long += way[i].distance_to(way[i - 1])
		var u := float(i) / (n - 1)
		var along := (way[mini(i + 1, n - 1)] - way[maxi(i - 1, 0)]).normalized()
		var w := wide * (0.12 + 0.88 * pow(sin(PI * clampf(u * 0.92 + 0.04, 0.0, 1.0)), 0.7))
		for s in 2:
			_st.set_color(c)
			_st.set_normal(along)
			_st.set_uv(Vector2(s, u))
			_st.set_uv2(Vector2(w, long))
			_st.add_vertex(way[i])
		if i > 0:
			for k in [0, 1, 3, 0, 3, 2]:
				_st.add_index(_n + (i - 1) * 2 + k)
		_lo = _lo.min(way[i])
		_hi = _hi.max(way[i])
	_n += n * 2
	return self


## A stroke that winds round the y axis from radius r0 at height y0 to r1 at y1.
func coil(r0: float, y0: float, r1: float, y1: float, turns: float, from: float, wide: float, late := 0.0) -> SliceFlow:
	var way := PackedVector3Array()
	var n := maxi(10, int(absf(turns) * 22))
	for i in n + 1:
		var u := float(i) / n
		var a := from + turns * TAU * u
		way.append(Vector3(cos(a) * lerpf(r0, r1, u), lerpf(y0, y1, u), sin(a) * lerpf(r0, r1, u)))
	return line(way, wide, late)


## Puts it into the world. secs <= 0: it stays and runs in loops until end().
##   heart, dark, much, tail, torn: see the shader. loops: runs a second. turn: Basis
func lay(on: Node3D, at: Vector3, tint: Color, secs: float, h := {}) -> MeshInstance3D:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.render_priority = -1
	m.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	m.set_shader_parameter("noise", SliceArena._smoke())
	for k in ["heart", "dark", "much", "tail", "torn"]:
		if h.has(k):
			m.set_shader_parameter(k, h[k])
	var n := MeshInstance3D.new()
	n.mesh = _st.commit()
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("dressed", true)
	n.custom_aabb = AABB(_lo - Vector3.ONE, _hi - _lo + Vector3.ONE * 2.0)
	on.add_child(n)
	n.global_transform = Transform3D(h.get("turn", Basis()), at)
	if secs > 0.0:
		n.create_tween().tween_method(func(v: float) -> void: m.set_shader_parameter("age", v), 0.0, 1.0, secs)
		var tw := n.create_tween()
		tw.tween_interval(secs)
		tw.tween_callback(n.queue_free)
	else:
		m.set_shader_parameter("loops", h.get("loops", 0.8))
		var full: float = h.get("much", 0.9)
		n.create_tween().tween_method(func(v: float) -> void: m.set_shader_parameter("much", v), 0.0, full, h.get("begins", 0.5))
	return n


## A looping one goes out.
static func end(n: MeshInstance3D, secs := 0.6) -> void:
	if not is_instance_valid(n):
		return
	var m := n.material_override as ShaderMaterial
	var tw := n.create_tween()
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("much", v), float(m.get_shader_parameter("much")), 0.0, secs)
	tw.tween_callback(n.queue_free)
