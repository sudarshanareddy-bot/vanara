extends Node
## Films the land sickening and healing, from the game camera (shots/mood/).
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-mood scene=near|heal|hunt|life [size=] [every=12]
## near: walks from the start into the first camp. heal: the camp falls and
## life returns. hunt: they chase him through the meadow. life: stands in a
## calm place (at=x,z) and lets the animals be.

var lv: SliceLevel
var _n := 0
var _scene := "near"
var _every := 12


func _ready() -> void:
	var size := Vector2i(960, 540)
	var at := Vector2(-6, 46)
	var secs := 10.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("scene="):
			_scene = a.substr(6)
		if a.begins_with("every="):
			_every = int(a.substr(6))
		if a.begins_with("secs="):
			secs = float(a.substr(5))
		if a.begins_with("size="):
			size = Vector2i(int(a.substr(5).split("x")[0]), int(a.substr(5).split("x")[1]))
		if a.begins_with("at="):
			at = Vector2(float(a.substr(3).split(",")[0]), float(a.substr(3).split(",")[1]))
	DirAccess.make_dir_recursive_absolute("res://shots/mood")
	get_window().size = size
	var main := get_parent()
	main._begin()
	main.hud.visible = false
	main.hud.fade.color.a = 0.0
	lv = main.level
	lv.hero.input_enabled = false
	lv.hero.max_hp = 1e6
	lv.hero.hp = 1e6
	match _scene:
		"near":
			for i in 6:
				_stand(Vector2(0, 4.0 + i * 4.0))
				await _run(1.6)
		"heal":
			_stand(Vector2(3, 24))
			await _run(3.0)
			for d in lv.demons.duplicate():
				if d.group == "a1":
					d.die(Vector3.FORWARD)
			await _run(secs)
		"hunt":
			_stand(at)
			await _run(2.5)
			for i in 4:
				var d := lv._spawn("grunt", Vector3(at.x + 7 + i, 0, at.y - 4 + i * 2), "extra")
				d.hp = 1e6
			await _run(secs * 0.6)
			for d in lv.demons.duplicate():
				if d.group == "extra":
					d.group = "none"
					d.hp = 1.0
					d.die(Vector3.FORWARD)
			await _run(secs * 0.8)
		"life":
			_stand(at)
			await _run(secs)
	get_tree().quit()


func _stand(p: Vector2) -> void:
	lv.hero.mover.place(Vector3(p.x, lv.height_at(p.x, p.y), p.y))
	lv.hero.position = lv.hero.mover.pos
	lv.snap_camera()


func _run(secs: float) -> void:
	for i in int(secs * 24.0):
		await get_tree().process_frame
		_n += 1
		if _n % _every == 0:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/mood/%s_%04d.jpg" % [_scene, _n], 0.9)
			print("shot ", _n, " air %.2f" % lv.mood.air, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
