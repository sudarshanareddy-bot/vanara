extends Node
## Films the land sickening and healing, from the game camera (shots/mood/).
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-mood scene=near|heal|hunt|life [size=] [every=12]
## near: walks from the start into the first camp. heal: the camp falls and
## life returns. hunt: they chase him through the meadow. life: stands in a
## calm place or several (at=x,z_x,z) and lets the animals be.

var lv: SliceLevel
var _n := 0
var _scene := "near"
var _every := 12


func _ready() -> void:
	var size := Vector2i(960, 540)
	var at := Vector2(-6, 46)
	var spots: Array[Vector2] = []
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
			for q in a.substr(3).split("_"):
				spots.append(Vector2(float(q.split(",")[0]), float(q.split(",")[1])))
			at = spots[0]
	DirAccess.make_dir_recursive_absolute("res://shots/mood")
	get_window().size = size
	var main := get_parent()
	await main._begin()
	main.hud.visible = false
	main.hud.fade.color.a = 0.0
	lv = main.level
	lv.hero.input_enabled = false
	lv.hero.max_hp = 1e6
	lv.hero.hp = 1e6
	match _scene:
		"walk": # no pictures: where the elephants go and where the monkeys sit
			RenderingServer.render_loop_enabled = false
			_stand(Vector2(1.5, 50))
			for a: SliceWildlife in lv.wildlife:
				if a.high:
					a.tick(0.01)
					print("monkey ", a.position, " above ground %.1f" % (a.position.y - lv.height_at(a.position.x, a.position.z)), " on a bough" if a.limb else "")
			for i in int(secs * 24.0):
				await get_tree().process_frame
				if i % 96 == 0:
					for a: SliceWildlife in lv.wildlife:
						if a.kind == "elephant":
							a.visible = true
							a.tick(4.0 / 24.0) # the far one too
							var hit := 0.0
							for l: SliceWorld.Lump in lv.world.near_lumps(a.position):
								hit = maxf(hit, l.top(a.position.x, a.position.z) - a.position.y)
							var wood: Vector3 = lv.world.clear_wood(a.position + Vector3(0, 1.0, 0), 0.7) - a.position - Vector3(0, 1.0, 0)
							print(i / 24, "s ", a.state, " %.1f %.1f %.1f" % [a.position.x, a.position.y, a.position.z], " stone %.2f wood %.2f" % [hit, wood.length()])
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
			for d in lv.demons:
				d.queue_free()
			lv.demons.clear()
			lv.camps_broken = lv.plan.camps.keys()
			for q in spots:
				_stand(q)
				await _run(secs)
	get_tree().quit()


func _stand(p: Vector2) -> void:
	lv.hero.mover.place(Vector3(p.x, lv.height_at(p.x, p.y), p.y))
	lv.hero.position = lv.hero.mover.pos
	lv.snap_camera()


func _run(secs: float) -> void:
	for i in int(secs * 24.0):
		# drawing is slow without a graphics card: only one frame in six is drawn
		RenderingServer.render_loop_enabled = _n % _every >= _every - 2 or _n % 6 == 0
		await get_tree().process_frame
		_n += 1
		if _n % _every == 0:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/mood/%s_%04d.jpg" % [_scene, _n], 0.9)
			print("shot ", _n, " air %.2f" % lv.mood.air, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))

