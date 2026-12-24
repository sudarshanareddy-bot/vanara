extends Node
## The polygonal skin beside the game as it is: the same places, the same moment.
##   godot --rendering-driver vulkan -- --slice-poly [only=hall,camp] [size=1280x720]
## Pictures go to shots/poly/<place>_before.jpg and _after.jpg.

## where he stands, which way he looks, the camera's eye and aim beside him, and who
## is with him: [kind, x, z, turn] from him
const PLACES := {
	"hall": {"at": [6.5, 25.5], "face": 0.5, "eye": [-2.2, 2.6, 8.6], "aim": [1.6, 1.5, 0.0],
		"with": [["grunt", 3.4, -1.6, -1.6], ["chital", -3.4, -2.6, 1.1], ["peacock", 5.4, 1.6, -0.6]]},
	"hall2": {"at": [8.5, 27.5], "face": -1.9, "eye": [-4.6, 2.6, -3.9], "aim": [2.0, 1.5, 0.5],
		"with": [["grunt", 2.6, 1.0, -2.0], ["chital", -2.6, 1.6, 1.1], ["peacock", 4.4, -1.0, -0.6]]},
	"shrine": {"at": [3.0, 44.0], "face": 2.6, "eye": [1.0, 2.8, -7.0], "aim": [1.0, 1.5, 0.0],
		"with": [["grunt", 2.2, 3.4, -2.6], ["chital", -4.6, 2.6, 1.6], ["elephant", 5.5, 6.0, -2.2]]},
	"near": {"at": [8.5, 27.5], "face": -1.9, "eye": [-2.3, 1.9, -1.75], "aim": [0.35, 1.30, -0.1],
		"with": [["grunt", 2.6, 1.6, -2.0], ["peacock", 4.4, -1.0, -0.6]]},
	"gate": {"at": [-2.0, 91.0], "face": 2.7, "eye": [1.5, 2.8, -7.5], "aim": [0.4, 1.7, 0.0],
		"with": [["grunt", 2.6, 0.2, -1.8], ["archer", -2.8, 1.6, 2.2], ["chital", 5.0, 2.0, -2.0]]},
	"meadow": {"at": [-10.0, 45.0], "face": 2.7, "eye": [2.0, 2.6, -7.5], "aim": [0.4, 1.6, 0.0],
		"with": [["grunt", 2.6, 0.2, -1.8], ["chital", -2.8, 1.6, 2.2], ["elephant", 5.0, 6.0, -2.0]]},
	"play": {"at": [6.5, 25.5], "face": 0.7, "eye": [], "aim": [], "with": [["grunt", 2.6, -0.8, -1.8], ["archer", 4.2, 1.6, -2.0], ["chital", -4.0, -2.0, 1.0]]},
}

var lv: SliceLevel


func _ready() -> void:
	var only := PackedStringArray()
	var size := Vector2i(1280, 720)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			only = a.substr(5).split(",")
		if a.begins_with("size="):
			size = Vector2i(int(a.substr(5).get_slice("x", 0)), int(a.substr(5).get_slice("x", 1)))
	DirAccess.make_dir_recursive_absolute("res://shots/poly")
	get_window().size = size
	var main := get_parent()
	main._begin()
	main.hud.visible = false
	main.hud.fade.color.a = 0.0
	lv = main.level
	lv.hero.input_enabled = false
	lv.set_process(false)
	lv.hero.set_process(false)
	lv.hero.set_physics_process(false)
	for d in lv.demons:
		d.set_process(false)
		d.set_physics_process(false)
	for w in lv.wildlife:
		w.set_process(false)
	print("demons ", lv.demons.map(func(d): return d.kind), " animals ", lv.wildlife.map(func(w): return w.kind))
	var places := Array(only) if not only.is_empty() else PLACES.keys()
	for k in places:
		_stand(PLACES[k])
		await _shot(k + "_before")
	if "before" in OS.get_cmdline_user_args():
		get_tree().quit()
		return
	var t0 := Time.get_ticks_msec()
	PolySkin.dress(lv)
	PolyAngada.wear(lv.hero)
	print("dressed in ", Time.get_ticks_msec() - t0, " ms")
	for k in PolySkin.report:
		print("  ", k, " ", PolySkin.report[k])
	for k in places:
		_stand(PLACES[k])
		await _shot(k + "_after")
	get_tree().quit()


func _stand(p: Dictionary) -> void:
	var h := lv.hero
	var at := Vector3(p.at[0], lv.height_at(p.at[0], p.at[1]), p.at[1])
	h.mover.place(at)
	h.position = at
	h.facing = p.face
	h.rotation.y = p.face
	h.anim.play("Idle")
	h.anim.seek(0.6, true)
	var used := []
	for n in lv.demons:
		n.visible = false
	for w in p.with:
		var list: Array = lv.demons + lv.wildlife
		for n in list:
			if n.kind == w[0] and not n in used:
				used.append(n)
				n.visible = true
				var q := Vector3(at.x + w[1], 0, at.z + w[2])
				q.y = lv.height_at(q.x, q.z)
				n.position = q
				n.facing = w[3]
				n.rotation.y = w[3]
				break
	if p.eye.is_empty():
		lv.snap_camera()
	else:
		lv.cam.look_at_from_position(at + Vector3(p.eye[0], p.eye[1], p.eye[2]), at + Vector3(p.aim[0], p.aim[1], p.aim[2]))
	RenderingServer.global_shader_parameter_set("hero_chest", at + Vector3(0, 1.1, 0))


func _shot(name_: String) -> void:
	for i in 5:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var t := Time.get_ticks_usec()
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/poly/%s.jpg" % name_, 0.93)
	print("shot ", name_, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		" draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " ms a frame here ", (Time.get_ticks_usec() - t) / 3000)

