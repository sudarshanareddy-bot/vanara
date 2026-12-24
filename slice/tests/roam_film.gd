extends Node
## Films the animals of SliceRoamer living in a real level, beside the hero, as the player sees
## them (top row) and close up (lower row), and measures how much their feet slide:
##   -- --slice-roam only=horse,crow [level=<id>] [secs=12] [quiet: only the measuring, works with --headless]
## Saves shots/roam/<kind>.jpg

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots/roam")
	var main := get_parent()
	var only := "horse"
	var secs := 12.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			only = a.substr(5)
		if a.begins_with("secs="):
			secs = float(a.substr(5))
	get_window().size = Vector2i(400, 300)
	main._begin()
	main.hud.visible = false
	var lv: SliceLevel = main.level
	lv.hero.input_enabled = false
	lv.set_process(false)
	for w in lv.wildlife:
		w.visible = false
		w.process_mode = Node.PROCESS_MODE_DISABLED
	var spot := Vector2(lv.hero.position.x + 7.0, lv.hero.position.z + 7.0)
	var eye := Vector3(-8.0, 9.5, -8.0) # as the game's camera stands
	for kind in only.split(","):
		if "sea" in SliceRoamer.WAYS.get(kind, {}): # the nearest deep water
			for i in 6000:
				var q := Vector2(lv.hero.position.x, lv.hero.position.z) + Vector2.from_angle(i * 2.4) * sqrt(i) * 1.5
				if lv.height_at(q.x, q.y) < SliceCountry.WATER - 2.0:
					spot = q
					break
		var a: SliceRoamer = lv._animal({"kind": kind, "at": [spot.x, spot.y]})
		a.set_process(false)
		a.body_.set_process(false)
		a.body_.anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		lv.hero.position.x = spot.x - 30.0 # out of its way
		if "walk" in a.way:
			a._goal = a.home + Vector3(6, 0, 4)
			a.state = "go"
			a._t = 0.0
		elif a.way.get("sits", false):
			a._t = 13.5
		var out := Image.create(400 * 5, 600, false, Image.FORMAT_RGB8)
		var shots := 0
		var tracks := {}
		var fly := {}
		var steps := int(secs * 60.0)
		get_viewport().disable_3d = true
		for i in steps:
			a.tick(1.0 / 60.0)
			a.body_._process(1.0 / 60.0)
			a.body_.anim.advance(1.0 / 60.0)
			fly[a.body_.anim.current_animation] = fly.get(a.body_.anim.current_animation, 0) + 1
			if i % 2 == 0 and a._speed > 0.2:
				for s: Skeleton3D in a.find_children("*", "Skeleton3D", true, false):
					for b in s.get_bone_count():
						if s.get_bone_name(b).begins_with("D"): # Dust and Dirt: bones of the chariot that move nothing now
							continue
						var p := a.global_transform.affine_inverse() * s.global_transform * s.get_bone_global_pose(b).origin
						if not tracks.has(b):
							tracks[b] = []
						tracks[b].append([p.y, p, a._speed, i])
			if i % int(steps / 5.0) == int(steps / 10.0) or (kind in ["crow", "parrot", "great_eagle", "garuda", "dolphin"] and i > steps / 2.0 and i % 8 == 0):
				if shots > 4 or OS.get_cmdline_user_args().has("quiet"):
					continue
				get_viewport().disable_3d = false
				var mid: Vector3 = a.global_position + Vector3(0, SliceCreature.facts(kind).size[1] * 0.45, 0)
				var big: float = SliceCreature.facts(kind).size.max()
				for v in 2:
					lv.cam.global_position = mid + (eye if v == 0 else Vector3(-1.1, 0.35, 0.8).normalized() * big * 2.1)
					lv.cam.look_at(mid)
					for k in 2:
						await get_tree().process_frame
					await RenderingServer.frame_post_draw
					var img := get_viewport().get_texture().get_image()
					img.convert(Image.FORMAT_RGB8)
					out.blit_rect(img, Rect2i(0, 0, 400, 300), Vector2i(shots * 400, v * 300))
				shots += 1
				get_viewport().disable_3d = true
		if shots:
			out.save_jpg("res://shots/roam/%s.jpg" % kind, 0.9)
		# a foot stands while it is lowest: how far does it go then, for each metre the animal goes?
		var slip := []
		var tall: float = SliceCreature.facts(kind).size[1]
		for b in tracks:
			var ys: Array = tracks[b].map(func(q): return q[0])
			if ys.min() > tall * 0.12 or ys.max() - ys.min() < tall * 0.03:
				continue
			for k in range(1, ys.size()):
				if maxf(ys[k], ys[k - 1]) < ys.min() + (ys.max() - ys.min()) * 0.15 and tracks[b][k][3] - tracks[b][k - 1][3] == 2:
					var d: Vector3 = tracks[b][k][1] - tracks[b][k - 1][1]
					var ahead: Vector3 = Vector3(a._side, 0, 0) if a.way.get("sideways", false) else Vector3(0, 0, 1)
					slip.append((d * 30.0 / tracks[b][k][2] + ahead).slide(Vector3.UP).length())
		slip.sort()
		print("roam ", kind, " foot slip ", ("%d%% of its speed" % int(slip[slip.size() / 2] * 100.0)) if slip.size() > 4 else "-", " movements ", fly)
		a.queue_free()
		lv.wildlife.erase(a)
	get_tree().quit()
