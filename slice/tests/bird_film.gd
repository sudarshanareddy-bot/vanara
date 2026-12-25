extends Node
## Films one myna in the real level, a picture every few frames, to judge how it
## takes off, flies, lands and sits: -- --slice-birds [level=<id>]
## Saves shots/slice/bird_<nn>.jpg

func _ready() -> void:
	var main := get_parent()
	get_window().size = Vector2i(480, 270)
	await main._begin()
	main.hud.visible = false
	var lv: SliceLevel = main.level
	lv.hero.input_enabled = false
	lv.set_process(false)
	var a: SliceWildlife = lv.wildlife.filter(func(q): return q.kind == "myna")[0]
	a.set_process(false)
	a.visible = true
	a._rise()
	get_viewport().disable_3d = true
	var n := 0
	var sat := 0.0
	for i in 60 * 40:
		a.tick(1.0 / 60.0)
		if a.state in ["sit", "peck"]:
			sat += 1.0 / 60.0
		var keep: bool = i < 60 and i % 5 == 0 or (a.state == "down" and a.position.distance_to(a._goal) < 1.6 and i % 5 == 0) or (sat > 0.0 and i % 30 == 0)
		if keep and n < 40:
			get_viewport().disable_3d = false
			lv.cam.global_position = a.global_position + Vector3(-1.5, 0.8, -1.1)
			lv.cam.look_at(a.global_position + Vector3(0, 0.1, 0))
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/slice/bird_%02d.jpg" % n)
			get_viewport().disable_3d = true
			n += 1
		if sat > 4.0:
			break
	get_tree().quit()
