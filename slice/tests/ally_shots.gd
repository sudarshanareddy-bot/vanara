extends "res://slice/tests/fight_shots.gd"
## Films the companions: standing, following, fighting, their calls, on one knee.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-allies scene=stand,follow,fight,call,down who=chapala [near|quick|lame] [every=3] [size=640x360]

var who := "chapala"
var ally: SliceAlly


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("who="):
			who = a.substr(4)
	super()


func _with(at := Vector3(0, 0, 3), side := Vector3(-1.5, 0, 0.4)) -> void:
	if not folder.ends_with(who):
		folder += "_" + who
		DirAccess.make_dir_recursive_absolute("res://shots/moves/" + folder)
	await _spot(at)
	lv.allies.clear()
	SliceManners.lame = "lame" in OS.get_cmdline_user_args() # Laghu as he is after chapter 5
	lv.camps_broken = ["a1", "a2"]
	ally = lv.allies._new(who, lv.world.collide(at + side, 0.45).p)
	ally.facing = PI * 0.25
	ally._set_state("with")
	ally.call_cd = 0.0


func _stand() -> void: # from the front, the side and the back
	await _with()
	ally._set_state("wait")
	await _wait(0.6)
	if "near" in OS.get_cmdline_user_args():
		h.visible = false
		far_off = 3.6
		for i in 3:
			watch = ally.position + Vector3(0, 0.95, 0)
			var turn: float = [0.3, 1.6, PI + 0.4][i]
			look_at_side = Vector3(sin(ally.rotation.y + turn), 0.12, cos(ally.rotation.y + turn)).normalized()
			await _wait(0.1)
			await _still("%d" % i)
		h.visible = true
		watch = Vector3.ZERO
	else:
		await _still("all")


func _follow() -> void:
	await _with()
	if "near" in OS.get_cmdline_user_args(): # the camera goes along beside him
		far_off = 4.2
		look_at_side = Vector3(1, 0.12, -0.3).normalized()
		var t := get_tree().create_timer(3.0)
		var keep := func() -> void:
			if t.time_left > 0.0 and is_instance_valid(ally):
				watch = ally.position + Vector3(0, 0.9, 0)
		get_tree().process_frame.connect(keep)
		await _hold(Vector3(0.5, 0, 1), 2.4)
		await _wait(0.8)
		get_tree().process_frame.disconnect(keep)
		watch = Vector3.ZERO
		return
	await _hold(Vector3(0.5, 0, 1), 2.4)
	await _wait(0.8)


func _fight() -> void:
	await _with()
	foe = _foe(Vector3(1.4, 0, 6.4), 500.0)
	if "near" in OS.get_cmdline_user_args():
		h.position = Vector3(5.0, 0, 5.0)
		h.mover.place(h.position)
		for i in 26: # the camera keeps the two of them in the picture
			if not is_instance_valid(ally) or not is_instance_valid(foe):
				print("GONE ", i, " ally ", is_instance_valid(ally), " foe ", is_instance_valid(foe))
				break
			watch = ally.position.lerp(foe.position, 0.35) + Vector3(0, 1.0, 0)
			far_off = clampf(ally.position.distance_to(foe.position) * 0.8 + 2.6, 4.0, 9.0)
			await _wait(0.25)
	else:
		_foe(Vector3(3.4, 0, 6.6), 500.0, false)
		await _wait(6.5)
	watch = Vector3.ZERO
	foe = null


func _call() -> void:
	await _with()
	foe = _foe(Vector3(2.4, 0, 9.0), 160.0)
	_foe(Vector3(3.8, 0, 8.4), 160.0)
	if "near" in OS.get_cmdline_user_args():
		far_off = 6.5
	await _wait(0.2)
	await _press("s_ally")
	await _wait(3.4)
	foe = null


func _down() -> void:
	await _with()
	_foe(Vector3(9.0, 0, 9.0))
	ally.ward.hit(9999.0)
	await _wait(1.6)
	await _press("s_interact")
	await _wait(2.6)


func _still(what: String) -> void:
	RenderingServer.render_loop_enabled = true
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://shots/moves/%s/%s.png" % [folder, what])
	print("snap ", what)
