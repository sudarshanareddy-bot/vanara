extends Node
## Plays the first fight by itself through the real controls and saves every
## frame, to judge live movement from the game camera. Run with a fixed step:
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-autoplay [secs=9] [poly] [fight] [dir=name]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots/autoplay")
	get_window().size = Vector2i(1280, 720)
	var secs := 9.0
	var args := OS.get_cmdline_user_args()
	var dir := "res://shots/autoplay"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("secs="):
			secs = float(a.substr(5))
		if a.begins_with("dir="): # another folder, so that two films can be made at once
			dir = "res://shots/" + a.substr(4)
	DirAccess.make_dir_recursive_absolute(dir)
	var main := get_parent()
	await main._begin()
	main.hud.fade.color.a = 0.0
	var lv: SliceLevel = main.level
	var h := lv.hero
	if "poly" in args: # in the polygonal skin (trial)
		PolySkin.dress(lv)
		PolyAngada.wear(h)
	h.position = Vector3(0, 0, 9)
	if "poly" in args or "fight" in args: # straight into the fight, without the signs
		h.position = Vector3(1, lv.height_at(1, 24), 24)
		h.mover.place(h.position)
		main.hud.visible = false
	lv._cam_pos = lv._cam_target(h.position)
	for i in int(secs * 24.0):
		lv.using_pad = true
		var goal := Vector3(0, 0, 28)
		var near := 1e9
		for d in lv.demons:
			if is_instance_valid(d) and not d.dead and d.state != "dormant" and d.position.distance_to(h.position) < near:
				near = d.position.distance_to(h.position)
				goal = d.position
		var to := goal - h.position
		to.y = 0
		_steer(to.normalized() if to.length() > 1.6 else to.normalized() * 0.3)
		if near < 2.4:
			Input.action_press("s_attack")
		else:
			Input.action_release("s_attack")
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/%03d.jpg" % [dir, i], 0.92)
		if i == 40:
			print("tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	print("autoplay done, hp ", h.hp, " kills ", h.kills)
	get_tree().quit()


func _steer(d: Vector3) -> void:
	var r := d.dot(Vector3(-1, 0, 1).normalized())
	var f := d.dot(Vector3(1, 0, 1).normalized())
	for p in [["s_right", r], ["s_left", -r], ["s_up", f], ["s_down", -f]]:
		if p[1] > 0.05:
			Input.action_press(p[0], p[1])
		else:
			Input.action_release(p[0])
