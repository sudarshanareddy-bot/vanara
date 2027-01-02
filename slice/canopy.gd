class_name SliceCanopy
extends Node3D
## The treetops as a road: a lotus of soft light on the tree a jump would bring Angada to, and crowns
## that give under his weight, swing back when he leaves and drop their leaves. Where he can
## leap is worked out in mover.gd (perch_ahead); where one can sit on a tree, in world.gd.

const STIFF := 70.0 ## of the spring a crown is
const DAMP := 5.0

var lv: SliceLevel
var next: SliceWorld.Perch ## the marked one
var _mark: MeshInstance3D
var _light: ShaderMaterial
var _k := 0.0
var _prey: MeshInstance3D ## the same lotus, red as a hibiscus, round the feet of a guard he can drop on
var _prey_k := 0.0
var _prey_at := Vector3.INF
var _prey_on := false
var _marked := {} ## foes whose shape shows through what hides them
static var _shape: ShaderMaterial
var _t := 0.0
var _held := 0.0 ## seconds the marked tree still stays marked when the stick rests
var _tree: SliceWorld.Perch ## the one that moves
var _give := Vector3.ZERO
var _speed := Vector3.ZERO


func setup(level: SliceLevel) -> void:
	lv = level
	_mark = MeshInstance3D.new()
	var flat := PlaneMesh.new()
	flat.size = Vector2(2.5, 2.5)
	_mark.mesh = flat
	_light = ShaderMaterial.new()
	_light.shader = preload("res://slice/lotus_mark.gdshader")
	_mark.material_override = _light
	_mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mark.visible = false
	_mark.set_meta("dressed", true)
	add_child(_mark)
	_prey = _mark.duplicate()
	_prey.material_override = _light.duplicate()
	_prey.material_override.set_shader_parameter("light", Color(1.0, 0.42, 0.30))
	add_child(_prey)
	RenderingServer.global_shader_parameter_set("crown_at", Vector4())
	RenderingServer.global_shader_parameter_set("crown_give", Vector4())


## Is he in the treetops, or on his way there?
func up() -> bool:
	return lv.hero.mover.perch != null or lv.hero.mover.state == "vault"


## Where the guard stands on whom he could drop now, or INF.
func prey_at() -> Vector3:
	return _prey_at if _prey_on else Vector3.INF


## How far the camera steps back, so that the next trees are in the picture.
func back() -> float:
	return 5.0 if _prey_on else 2.0 # and the guard underneath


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
		if _tree and _tree.kind == "stump": # a dead stem does not give
			_speed = Vector3.ZERO
			_give = Vector3.ZERO
		var rest := Vector3(0, -0.16, 0) if m.perch and m.perch == _tree and _tree.kind != "stump" else Vector3.ZERO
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
		SliceRoost.grip(lv.hero, 1.0) # after the crown gave way under him, or he hangs over the bark
		lv.hero._shown = lv.hero.position
	_show(m, dt)


static func shape() -> ShaderMaterial:
	if _shape == null:
		_shape = ShaderMaterial.new()
		_shape.shader = preload("res://slice/prey_outline.gdshader")
	return _shape


## Whoever hunts him or fights him is seen through trees and walls, and the guard he could drop on.
func _outlines(under: SliceDemon) -> void:
	if Engine.get_process_frames() % 4 != 0:
		return
	var play := not lv.in_scene()
	for one in lv.demons:
		if not is_instance_valid(one) or one.flash_mat == null:
			continue
		var d: SliceDemon = one
		var on: bool = play and not d.dead and d.visible and (d == under or not d.unaware() and d.state not in ["dormant", "emerge"])
		if on == _marked.has(d):
			continue
		if on:
			_marked[d] = true
			_line_on(d, true)
		else:
			_marked.erase(d)
			_line_on(d, false)
	for d in _marked.keys():
		if not is_instance_valid(d):
			_marked.erase(d)


func _line_on(d: SliceDemon, on: bool) -> void:
	d.outlined = on
	for q: MeshInstance3D in d.meshes:
		if not is_instance_valid(q):
			continue
		if on and not d._is_lit and (q.material_overlay == null or q.material_overlay == d.flash_mat):
			q.material_overlay = shape()
		elif not on and q.material_overlay == shape():
			q.material_overlay = null


func _show(m: SliceMover, dt: float) -> void:
	var h := lv.hero
	var free: bool = lv.mode == "play" and not h.dead and h.input_enabled and not lv.in_scene() and not h.attacking()
	var prey: Dictionary = h._silent_prey() if free and h.takedown.is_empty() and (m.perch or m.state == "hang") else {}
	_prey_on = not prey.is_empty()
	_outlines(prey.d if _prey_on else null)
	if _prey_on:
		_prey_at = prey.d.position
	_prey_k = move_toward(_prey_k, 0.0 if prey.is_empty() else 1.0, dt * 7.0)
	_prey.visible = _prey_k > 0.01
	if _prey.visible:
		_prey.global_transform = Transform3D(Basis(Vector3.UP, -_t * 0.4).scaled(Vector3.ONE * lerpf(1.0, 0.72, _prey_k)), _prey_at + Vector3(0, 0.12, 0))
		(_prey.material_override as ShaderMaterial).set_shader_parameter("shown", smoothstep(0.0, 1.0, _prey_k))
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
	var size := (1.0 + 0.03 * sin(_t * 3.0)) * lerpf(1.3, 1.0, smoothstep(0.0, 1.0, _k)) * 0.95
	_mark.global_transform = Transform3D(Basis(Vector3.UP, _t * 0.25).scaled(Vector3.ONE * size), next.top + Vector3(0, 0.25, 0))
	_light.set_shader_parameter("shown", smoothstep(0.0, 1.0, _k) * (0.88 + 0.12 * sin(_t * 3.0)))
