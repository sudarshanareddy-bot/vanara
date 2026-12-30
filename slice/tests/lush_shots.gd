extends Node
## Review stills of the land from the game camera, always from the same places,
## so two builds can be laid side by side (shots/lush/<tag>_<place>.png).
##   godot --rendering-driver vulkan -- --slice-lush [tag=before] [size=1280x720] [only=start,camp]
## Any other spot, as the player sees it: at=x,z_x,z; from a lookout with the wide
## view: look=grove,middle; with the game running, camera and guards alive: live=x,z; from high above: over=x,z,height_x,z,height

const PLACES := {
	"start": Vector3(0, 0, 4), "grove": Vector3(-13, 0, 6), "hall": Vector3(14.5, 0, 24),
	"meadow": Vector3(-12, 0, 46), "shrine": Vector3(5, 0, 46), "tower": Vector3(16, 0, 55.5),
	"camp": Vector3(2, 0, 80), "wall": Vector3(-42.5, 0, 65), "gate": Vector3(-2.5, 0, 100), "bank": Vector3(-74, 0, 58),
}

## Wider looks than the player gets, to judge the land as a whole: eye, target.
const WIDE := {
	"wide_hall": [Vector3(4, 16, 8), Vector3(24, 3, 28)], "wide_tower": [Vector3(2, 14, 44), Vector3(19, 5, 60)],
	"wide_start": [Vector3(-10, 13, -14), Vector3(2, 0, 10)], "wide_wall": [Vector3(-27, 12, 44), Vector3(-42, 2, 60)],
	"wide_bank": [Vector3(-66, 13, 46), Vector3(-90, -3, 62)], "wide_gate": [Vector3(-6, 9, 88), Vector3(-1, 3, 104)],
}


## Lets three pictures be drawn, so that shade, fog and noise have settled, then stops the drawing again.
func _drawn() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await RenderingServer.frame_post_draw
	RenderingServer.render_loop_enabled = false


func _ready() -> void:
	var tag := "now"
	var size := Vector2i(1280, 720)
	var only := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("tag="):
			tag = a.substr(4)
		if a.begins_with("only="):
			only = a.substr(5).split(",")
		if a.begins_with("size="):
			var p := a.substr(5).split("x")
			size = Vector2i(int(p[0]), int(p[1]))
	DirAccess.make_dir_recursive_absolute("res://shots/lush")
	get_window().size = size
	RenderingServer.render_loop_enabled = false # nothing is drawn but the pictures themselves: needs --fixed-fps
	var main := get_parent()
	await main._begin()
	main.hud.visible = false
	main.hud.fade.color.a = 0.0
	var lv: SliceLevel = main.level
	lv.hero.input_enabled = false
	for d in lv.demons:
		d.set_process(false)
		d.set_physics_process(false)
	var spots := {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("at="):
			for q in a.substr(3).split("_"):
				spots["at_" + q.replace(",", "x")] = [q.split_floats(","), 0.0]
		if a.begins_with("look="):
			for l in lv.lookouts.list:
				if l.id in a.substr(5).split(",") or a == "look=all":
					spots["look_" + l.id] = [[l.pos.x, l.pos.z], 1.0]
		if a.begins_with("eye="): # from anywhere to anywhere: eye=x,y,z,x,y,z
			for q in a.substr(4).split("_"):
				spots["eye_" + q.replace(",", "x")] = [q.split_floats(","), 0.0]
		if a.begins_with("over="):
			for q in a.substr(5).split("_"):
				spots["over_" + q.replace(",", "x")] = [q.split_floats(","), 0.0]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("live="): # the same spot with the game running: what the camera does by itself (needs --fixed-fps)
			for q in a.substr(5).split("_"):
				var v := q.split_floats(",")
				for d in lv.demons:
					d.set_process(true)
				lv.hero.mover.place(Vector3(v[0], lv.height_at(v[0], v[1]) + 0.3, v[1]))
				lv.hero.position = lv.hero.mover.pos
				lv.hero.facing = 0.0
				lv.snap_camera()
				RenderingServer.render_loop_enabled = false
				for i in 75:
					await get_tree().process_frame
				RenderingServer.render_loop_enabled = true
				await _drawn()
				get_viewport().get_texture().get_image().save_jpg("res://shots/lush/%s_live_%s.jpg" % [tag, q.replace(",", "x")], 0.92)
				var there: Array = lv.demons.filter(func(d): return not d.dead and d.visible and d.position.distance_to(lv.hero.position) < 34.0)
				print("live ", q, " distance %.1f" % lv.cam_dist, "  guards near ", there.size(), ", in the picture ", there.filter(func(d): return lv.in_picture(d.position)).size(),
					", on to him ", there.filter(func(d): return not d.state in ["guard", "return", "dormant"]).size())
	if Array(OS.get_cmdline_user_args()).any(func(q): return q.begins_with("live=")):
		get_tree().quit()
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("tide="): # the sea at this height
			for w in lv.get_children():
				if w.name == "Water":
					w.position.y = float(a.substr(5))
		if a.begins_with("ground="): # how high the land lies there
			for q in a.substr(7).split("_"):
				print("ground ", q, "  ", lv.height_at(q.split_floats(",")[0], q.split_floats(",")[1]))
	if spots.is_empty() and Array(OS.get_cmdline_user_args()).any(func(q): return q.begins_with("ground=")):
		get_tree().quit()
		return
	for k in spots:
		var q: Array = Array(spots[k][0])
		lv.set_process(false)
		lv.hero.mover.place(Vector3(q[0], lv.height_at(q[0], q[1]) + 0.5, q[1]))
		lv.hero.position = lv.hero.mover.pos
		lv.hero.facing = 0.7
		lv.snap_camera()
		var eye := lv.lookouts.eye(lv._cam_pos, lv._cam_focus, spots[k][1])
		lv.cam.look_at_from_position(eye, lv._cam_focus + Vector3(0, 1.0 + spots[k][1] * SliceLookouts.LIFT, 0))
		RenderingServer.global_shader_parameter_set("hero_chest", lv.hero.position + Vector3(0, 1.1, 0))
		if k.begins_with("eye"):
			lv.hero.position = Vector3(q[3], lv.height_at(q[3], q[5]), q[5])
			lv.cam.look_at_from_position(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]))
		if k.begins_with("over"):
			lv.cam.look_at_from_position(Vector3(q[0] - q[2] * 0.7, q[2], q[1] - q[2] * 0.7), Vector3(q[0] + 10, 0, q[1] + 10))
		await _drawn()
		get_viewport().get_texture().get_image().save_jpg("res://shots/lush/%s_%s.jpg" % [tag, k], 0.92)
		print("shot ", k, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			" draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	if not spots.is_empty():
		get_tree().quit()
		return
	for k in PLACES:
		if not only.is_empty() and not k in only:
			continue
		var p: Vector3 = PLACES[k]
		lv.hero.position = Vector3(p.x, lv.height_at(p.x, p.z), p.z)
		lv.hero.facing = 0.6
		await get_tree().process_frame
		lv.snap_camera()
		await _drawn()
		get_viewport().get_texture().get_image().save_jpg("res://shots/lush/%s_%s.jpg" % [tag, k], 0.92)
		print("shot ", k, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			" draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		if OS.get_cmdline_user_args().has("cost"):
			await _cost(lv, k)
	for k in WIDE:
		if only.is_empty() or not k in only:
			continue
		lv.set_process(false)
		lv.hero.visible = false
		RenderingServer.global_shader_parameter_set("hero_chest", Vector3(0, -1000, 0))
		lv.cam.look_at_from_position(WIDE[k][0], WIDE[k][1])
		await _drawn()
		get_viewport().get_texture().get_image().save_jpg("res://shots/lush/%s_%s.jpg" % [tag, k], 0.92)
		print("shot ", k)
	if "zoo" in only:
		await _zoo(lv, tag)
	get_tree().quit()


## What each kind of thing adds to the picture, in triangles (shadows included).
func _cost(lv: SliceLevel, place: String) -> void:
	var groups := {}
	for n in lv.get_children():
		if n is Node3D:
			var g: String = n.name.rstrip("0123456789") if n.name.begins_with("MM_") or n.name.begins_with("@MM_") else n.get_class() if n.get_script() == null else n.get_script().resource_path.get_file()
			if g == "Node3D":
				g = "%s %s" % [n.name, n.scene_file_path.get_file()]
			if n is MultiMeshInstance3D:
				g = str(n.get_meta("plant", g))
			groups.get_or_add(g, []).append(n)
	var all := await _tris()
	var list := []
	for g in groups:
		for n in groups[g]:
			n.visible = not n.visible
		list.append([all - await _tris(), g])
		for n in groups[g]:
			n.visible = not n.visible
	list.sort()
	list.reverse()
	print("cost ", place, " all ", all, " ", list.slice(0, 14))


func _tris() -> int:
	for i in 2:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)


## Close looks at every kind of animal: standing, feeding, walking, running.
func _zoo(lv: SliceLevel, tag: String) -> void:
	lv.set_process(false)
	lv.hero.visible = false
	var seen := {}
	for a: SliceWildlife in lv.wildlife:
		a.set_process(false)
	for a: SliceWildlife in lv.wildlife:
		if seen.has(a.kind) or a.kind in ["dhole", "kite"]:
			continue
		seen[a.kind] = true
		a.visible = true
		for look in ([[0, 0, 0.0], [0, 1, 0.0], [1, 0, 0.8], [2, 0, 0.8], [2, 0, 3.6]] if a.body and not a.kind in ["myna", "peacock"] else [[0, 0, 0.0], [0, 0, 2.5]]):
			if a.body:
				a.body.set_instance_shader_parameter("gait", float(look[0]))
				a.body.set_instance_shader_parameter("graze", float(look[1]))
				a.body.set_instance_shader_parameter("phase", look[2])
			var far := 7.0 if a.kind == "elephant" else 3.6 if a.kind == "peacock" else 1.4 if a.kind == "myna" else 2.6
			var side := Vector3(cos(a.facing), 0.35, -sin(a.facing)) * far + Vector3(sin(a.facing), 0, cos(a.facing)) * far * (1.2 if a.kind == "peacock" else 0.5)
			var mid := a.position + Vector3(0, far * 0.2, 0)
			lv.cam.look_at_from_position(mid + side, mid)
			for i in 2:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/lush/%s_zoo_%s_%d%d%d.jpg" % [tag, a.kind, look[0], look[1], int(look[2])], 0.92)
		print("shot zoo ", a.kind)
