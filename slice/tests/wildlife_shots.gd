extends Node
## Review shots of the jungle animals in the real level (shots/slice/wl_*.png).
##   godot --rendering-driver vulkan -- --slice-wildlife
## Animals are moved by hand between shots, so slow machines give the same pictures.

var main: Node


func _ready() -> void:
	main = get_parent()
	DirAccess.make_dir_recursive_absolute("res://shots/slice")
	get_window().size = Vector2i(1600, 900)
	await main._begin()
	main.hud.visible = false
	var lv: SliceLevel = main.level
	var h := lv.hero
	h.input_enabled = false
	for a in lv.wildlife:
		a.set_process(false)
	h.position = Vector3(0, 0, 3)
	await _look(lv, 0.4)
	await _shot(lv, "wl_1_start")
	h.position = Vector3(-0.5, 0, 4.5)
	lv.cam_dist = 11.0
	await _look(lv, 1.6)
	await _shot(lv, "wl_2_watched")
	h.position = Vector3(1.0, 0, 6.0)
	await _look(lv, 0.5)
	await _shot(lv, "wl_3_bolt")
	lv.cam_dist = SliceLevel.CAM_DIST
	lv.stage = "shrine"
	h.position = Vector3(5.0, 0, 44.5)
	await _look(lv, 0.5)
	await _shot(lv, "wl_4_perched")
	h.position = lv.ground(lv.plan.lamp("shrine").at) + Vector3(-1, 0, -4)
	await _look(lv, 0.9)
	await _shot(lv, "wl_5_takeoff")
	await _look(lv, 5.0)
	await _shot(lv, "wl_6_circling")
	get_tree().quit()


func _look(lv: SliceLevel, secs: float) -> void:
	for i in int(secs * 60):
		for a in lv.wildlife:
			if a.anim:
				a.anim.advance(1.0 / 60.0)
			a.tick(1.0 / 60.0)
	lv._cam_pos = lv._cam_target(lv.hero.global_position)
	for i in 3:
		await get_tree().process_frame


func _shot(lv: SliceLevel, n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://shots/slice/%s.png" % n)
	print("shot ", n, " ", lv.wildlife.map(func(a): return [a.kind, a.state, a.position.snappedf(0.1)]))
