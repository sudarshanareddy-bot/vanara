class_name SliceActor
extends Node3D
## Base for the hero and the rakshasas: a skinned model with clip playback,
## the procedural attack layer, hit flash and health.

signal died(actor)

var outlined := false ## his red line shows through what hides him (canopy.gd)
var level: Node3D
var model: Node3D
var skel: Skeleton3D
var anim: AnimationPlayer
var mod: SwingMod
var meshes: Array[MeshInstance3D] = []
var flash_mat: ShaderMaterial
var hp := 100.0
var max_hp := 100.0
var radius := 0.45
var dead := false
var facing := 0.0 ## yaw, radians; 0 looks down +Z
var vel := Vector3.ZERO
var anim_names := {"idle": "idle", "walk": "walk", "run": "run"}
var _clip := ""
var _flash := 0.0
var _is_lit := true
var last_hit := -100.0


var action := "" ## one-shot clip currently playing (attack, hit, roll, death)
var action_left := 0.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_READY:
		add_to_group("bodies") # SliceDrawn sets their soles on the ground


func load_model(path: String, scale_v: float) -> void:
	model = (load(path) as PackedScene).instantiate()
	if path == AnimLib.BASE:
		AnimLib.prepare(model)
	else:
		AnimLib.attach(model)
	model.scale = Vector3.ONE * scale_v
	add_child(model)
	skel = _find(model, "Skeleton3D")
	anim = _find(model, "AnimationPlayer")
	for m in _all(model, "MeshInstance3D"):
		meshes.append(m)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if skel:
		mod = SwingMod.new()
		skel.add_child(mod)
		mod.to_sk = (skel.global_transform.basis.inverse() * global_transform.basis).orthonormalized() if is_inside_tree() else Basis()
	flash_mat = ShaderMaterial.new()
	flash_mat.shader = preload("res://slice/flash.gdshader")
	for m in meshes:
		m.material_overlay = flash_mat


func refresh_space() -> void:
	if mod and skel and is_inside_tree():
		var rel := global_transform.basis.orthonormalized().inverse() * skel.global_transform.basis.orthonormalized()
		mod.to_sk = rel.inverse()


func set_skin(mat: Material, index := -1) -> void:
	for m in meshes:
		if index < 0:
			for s in m.mesh.get_surface_count():
				m.set_surface_override_material(s, mat)
		elif index < m.mesh.get_surface_count():
			m.set_surface_override_material(index, mat)


func play_action(clip: String, speed := 1.0, blend := 0.08) -> float:
	## Plays a one-shot clip; returns how long it lasts at that speed.
	if anim == null or not anim.has_animation(clip):
		return 0.0
	action = clip
	_clip = clip
	anim.speed_scale = 1.0
	anim.play(clip, blend, speed)
	anim.seek(0.0, true)
	action_left = anim.get_animation(clip).length / maxf(speed, 0.01)
	return action_left


func stop_action() -> void:
	action = ""
	action_left = 0.0


func play_clip(key: String, blend := 0.2, speed := 1.0) -> void:
	if anim == null or action != "":
		return
	var n: String = anim_names.get(key, key)
	if not anim.has_animation(n):
		return
	if n == _clip and anim.is_playing():
		anim.speed_scale = speed
		return
	_clip = n
	anim.speed_scale = speed
	anim.play(n, blend)


func flash(strength := 0.9) -> void:
	_flash = strength
	_lit(true)


## The light lies over him only while he is struck: a second skin that shows nothing
## would still be drawn, and there are many of them in a camp.
func _lit(on: bool) -> void:
	if self is SliceHero or on == _is_lit:
		return
	_is_lit = on
	for m in meshes:
		if is_instance_valid(m):
			m.material_overlay = flash_mat if on else SliceCanopy.shape() if outlined else null


func tick_common(dt: float) -> void:
	if action != "":
		action_left -= dt
		if action_left <= 0.0 and not dead:
			action = ""
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - dt * 7.0)
		flash_mat.set_shader_parameter("amount", _flash)
		if _flash <= 0.0:
			_lit(false)
	elif _is_lit:
		_lit(false)
	if mod:
		mod.flinch = maxf(0.0, mod.flinch - dt * 5.0)
	rotation.y = facing


func turn_towards(dir: Vector3, dt: float, rate := 14.0) -> void:
	if dir.length_squared() < 0.0001:
		return
	var target := atan2(dir.x, dir.z)
	facing = lerp_angle(facing, target, clampf(rate * dt, 0, 1))


func forward() -> Vector3:
	return Vector3(sin(facing), 0, cos(facing))


static func _find(n: Node, cls: String) -> Node:
	if n.is_class(cls):
		return n
	for c in n.get_children():
		var r := _find(c, cls)
		if r:
			return r
	return null


static func _all(n: Node, cls: String, out: Array = []) -> Array:
	if n.is_class(cls):
		out.append(n)
	for c in n.get_children():
		_all(c, cls, out)
	return out
