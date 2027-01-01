extends RefCounted
## part=chain level=<id> take=<step>,<step>,...: great moments one right after the other, as the level itself plays them, with a picture
## of the first four shots and how bright it is: a black or empty picture after another scene shows itself here (needs a picture, --fixed-fps 60).

func run(t: Node, lv: SliceLevel) -> void:
	var take := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("take="):
			take = a.substr(5).split(",")
	RenderingServer.render_loop_enabled = false
	DirAccess.make_dir_recursive_absolute("res://shots/chain")
	lv.progress.keeps = false
	lv.start_play("start")
	t.main.menu.close()
	t.main.hud.fade.color.a = 0.0
	for m in lv.missions: # only the named ones are played
		if m.id in take:
			m.d.after = "its turn" # else two of them begin at once
		else:
			m.done = true
	for d in lv.demons.duplicate():
		d.queue_free()
		lv.demons.erase(d)
	for id in take:
		var m: SliceTask = lv.missions.filter(func(q): return q.id == id)[0]
		m.d.after = "" # some wait for the boss, who isn't fought here
		for i in 2400:
			if m.get("_scene") != null or m.done:
				break
			if i % 60 == 20:
				lv.stand_at(m._at(m.d.area))
			await t.get_tree().process_frame
		var dark := 0
		var shot := -1
		var part: SliceScene = null
		while is_instance_valid(m._scene) and not m.done:
			var s: SliceScene = m._scene
			if s != part: # a step may play several, each counts anew
				if part != null:
					shot = -1
				part = s
			if s._ending < 0.0 and s._i != shot and s._t > minf(1.6, float(s.d.shots[s._i].secs) * 0.6):
				shot = s._i
				if shot > 3: # the first four tell whether it is black; the rest only costs time
					continue
				RenderingServer.render_loop_enabled = true
				for i in 4:
					await RenderingServer.frame_post_draw
				var pic: Image = t.get_viewport().get_texture().get_image()
				RenderingServer.render_loop_enabled = false
				pic.save_jpg("res://shots/chain/%s_%s_%d_%02d.jpg" % [lv.plan.id, id, int(lv.elapsed), shot], 0.85)
				pic.crop(pic.get_width(), int(pic.get_height() * 0.8))
				pic.resize(24, 12, Image.INTERPOLATE_LANCZOS)
				var sum := 0.0
				var far := 0.0
				for q in 288:
					var v: float = pic.get_pixel(q % 24, q / 24).v
					sum += v
					far = maxf(far, v)
				print("    %s shot %d: bright %.2f, most %.2f, camera sees %.0f m" % [id, shot, sum / 288.0, far, lv.cam.far])
				dark += 1 if far < 0.08 else 0
			await t.get_tree().process_frame
		t._check(m.done and dark == 0 and shot >= 0, "%s is seen (%d dark pictures)" % [id, dark])
