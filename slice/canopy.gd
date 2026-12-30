class_name SliceCanopy
extends Node3D
## The treetops as a road: a golden lotus on the tree a jump would bring Angada to, and crowns
## that give under his weight, swing back when he leaves and drop their leaves. Where he can
## leap is worked out in mover.gd (perch_ahead); where one can sit on a tree, in world.gd.

const STIFF := 70.0 ## of the spring a crown is
const DAMP := 5.0

var lv: SliceLevel
var next: SliceWorld.Perch ## the marked one
var _mark: MeshInstance3D
var _k := 0.0
var _t := 0.0
var _held := 0.0 ## seconds the marked tree still stays marked when the stick rests
var _tree: SliceWorld.Perch ## the one that moves
var _give := Vector3.ZERO
var _speed := Vector3.ZERO


func setup(level: SliceLevel) -> void:
	lv = level
	_mark = MeshInstance3D.new()
	_mark.mesh = _lotus()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = true
	m.disable_fog = true
	_mark.material_override = m
	_mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mark.visible = false
	_mark.set_meta("dressed", true)
	add_child(_mark)
	RenderingServer.global_shader_parameter_set("crown_at", Vector4())
	RenderingServer.global_shader_parameter_set("crown_give", Vector4())


## Eight petals round an open middle, a line of gold round each.
static func _lotus() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8:
		var turn := Basis(Vector3.UP, TAU * i / 8.0)
		for ring in [[1.0, Color(0.62, 0.24, 0.02, 0.95)], [0.8, Color(1.0, 0.58, 0.06, 0.95)], [0.42, Color(0.72, 0.10, 0.04, 0.95)]]:
			var s: float = ring[0]
			var y := (1.0 - s) * 0.05
			var line: Array[Vector3] = []
			for k in 9: # one side out, the other back
				var u := k / 4.0 if k <= 4 else (8 - k) / 4.0
				var w := sin(pow(u, 0.75) * PI) * 0.24 * s * (1.0 if k <= 4 else -1.0)
				line.append(turn * Vector3(w, y, 0.62 + (u - 0.5) * 0.62 * s + 0.06))
			for k in range(1, 8):
				for p in [line[0], line[k], line[k + 1]]:
					st.set_color(ring[1])
					st.add_vertex(p)
	return st.commit()


## Is he in the treetops, or on his way there?
func up() -> bool:
	return lv.hero.mover.perch != null or lv.hero.mover.state == "vault"


## How far the camera steps back, so that the next trees are in the picture.
func back() -> float:
	return 2.0


func leave(m: SliceMover) -> void:
	if m.perch == null and m.bound_for: # he is off already: from a tree, or up into one
		if _tree == null or _tree.top.distance_to(m.pos) > 2.0:
			_tree = m.bound_for
			_give = Vector3.ZERO
	elif m.perch:
		_tree = m.perch
	_speed += Vector3(0, -2.2, 0) - m.face * 1.6
	lv.rustle(m.pos, 1.2)


func land(m: SliceMover) -> void:
	_tree = m.perch
	_give = Vector3.ZERO
	_speed = m.face * 2.0 + Vector3(0, -5.0, 0)
	lv.perch_hints -= 1
	lv.rustle(m.pos, 2.0)
	lv.audio.play_at("step", m.pos, -3.0, 0.6)


## After the hero has moved, before the picture is taken.
func tick(dt: float) -> void:
	var m := lv.hero.mover
	_t += dt
	var left := minf(dt, 0.1)
	while left > 0.0:
		var h := minf(left, 1.0 / 90.0)
		left -= h
		var rest := Vector3(0, -0.16, 0) if m.perch and m.perch == _tree else Vector3.ZERO
		_speed += ((rest - _give) * STIFF - _speed * DAMP) * h
		_give += _speed * h
	_give = _give.limit_length(0.8)
	if m.perch and m.perch != _tree: # he came here some other way
		_tree = m.perch
	var closed := 1.0 if up() else 0.0
	if _tree:
		RenderingServer.global_shader_parameter_set("crown_at", Vector4(_tree.top.x, _tree.top.y, _tree.top.z, _tree.wide))
	RenderingServer.global_shader_parameter_set("crown_give", Vector4(_give.x, _give.y, _give.z, closed))
	if m.perch and m.perch == _tree: # his body goes with it
		lv.hero.position = m.perch.top + _give
		lv.hero._shown = lv.hero.position
	_show(m, dt)


func _show(m: SliceMover, dt: float) -> void:
	var h := lv.hero
	var free: bool = lv.mode == "play" and not h.dead and h.input_enabled and not lv.in_scene() and not h.attacking()
	var to: SliceWorld.Perch = m.perch_ahead(lv.views.way(h._stick())) if free else null
	if m.state == "vault" and m.flown() < 0.35: # then he covers it himself
		to = m.bound_for
	if to:
		if to != next:
			_k = 0.0
		next = to
		_held = 0.12
	else:
		_held -= dt
	_k = move_toward(_k, 1.0 if to or _held > 0.0 else 0.0, dt * 7.0)
	_mark.visible = next != null and _k > 0.01
	if not _mark.visible:
		next = null
		return
	var size := (1.0 + 0.06 * sin(_t * 5.0)) * lerpf(1.6, 1.0, smoothstep(0.0, 1.0, _k)) * 0.95
	_mark.global_transform = Transform3D(Basis(Vector3.UP, _t * 0.5).scaled(Vector3.ONE * size), next.top + Vector3(0, 0.25, 0))
	_mark.transparency = 1.0 - _k
