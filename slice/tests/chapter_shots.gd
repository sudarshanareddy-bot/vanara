extends SceneTree
## Pictures of the page "Levels" (the map) alone, in seconds, without building a land:
##   godot --fixed-fps 24 --resolution 1600x900 -s slice/tests/chapter_shots.gd -- chapter=1,5,8 [done=12] [glide]
## done: so many levels are finished; glide: the way there, frame by frame. Saves shots/moves/chapters/.
## film=<seconds>: every frame of the first chapter, then the others, at 24 a second; bare: without the leaves;
## steps: six pictures while it is zoomed. near=<times>: zoomed in on its first level. before=<levels>: the page was last seen with so many finished, so the land changes; hold=<frames> before a picture.


class Stage extends Node:
	var level := Level.new()
	var notes: Node = null

	func begin_from(_place: String, _level := "") -> void:
		pass


class Level:
	var progress: Object = load("res://slice/progress.gd").new(null)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var chapters := [1]
	var done := 0
	var glide := false
	var bare := false
	var film := 0.0
	var before := -1
	var hold := 96
	var near := 0.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("chapter="):
			chapters = Array(a.trim_prefix("chapter=").split(","))
		if a.begins_with("done="):
			done = int(a.trim_prefix("done="))
		if a.begins_with("film="):
			film = float(a.trim_prefix("film="))
		if a.begins_with("before="):
			before = int(a.trim_prefix("before="))
		if a.begins_with("near="): # brought nearer so many times, over the first level of the chapter
			near = float(a.trim_prefix("near="))
		if a.begins_with("hold="):
			hold = int(a.trim_prefix("hold="))
		glide = glide or a == "glide"
		bare = bare or a == "bare"
	var to := "res://shots/moves/chapters/"
	DirAccess.make_dir_recursive_absolute(to)
	var save: GDScript = load("res://slice/save.gd")
	save.dir = "user://shots_only/" # never the player's own journey
	var records := {}
	for l in load("res://slice/campaign.gd").all().slice(0, done):
		records[l.id] = {"done": 1, "best": 600.0}
	save.data = {"levels": records, "run": {}}
	var stage := Stage.new()
	root.add_child(stage)
	var menu: CanvasLayer = load("res://slice/ui/menu.gd").new()
	menu.main = stage
	root.add_child(menu)
	if before >= 0:
		save.data.levels = {}
		for l in load("res://slice/campaign.gd").all().slice(0, before):
			save.data.levels[l.id] = records[l.id]
		menu.journey(int(chapters[0]))
		save.data.levels = records
	if film > 0.0:
		var f := 0
		menu.journey(int(chapters[0]))
		for i in chapters.size():
			if i > 0:
				menu._tabs[int(chapters[i]) - 1].grab_focus()
			for k in int(film * 24.0):
				await _snap("%sf%04d.jpg" % [to, f])
				f += 1
		return quit()
	for n in chapters:
		menu.journey(int(n))
		RenderingServer.render_loop_enabled = glide
		if bare:
			menu._root.get_child(1).bare.emit()
		for i in hold:
			await process_frame
			if glide and i % 5 == 0:
				await _snap("%s%s_%02d.png" % [to, n, i])
		if near > 0.0:
			var map: Control = menu._root.get_child(1)
			var l: Array = load("res://slice/chapters.gd").ALL[int(n) - 1].levels[0].at
			map.zoom_at(near, map.spot(l[0], l[1]))
			for i in 40:
				await process_frame
		await _snap("%s%s.png" % [to, n])
		if "steps" in OS.get_cmdline_user_args(): # six pictures, each 2 % nearer than the one before: does anything race over the land?
			var map: SliceIndia = menu._root.get_child(1)
			map.set_process(false)
			map._ink.visible = false
			for i in 6:
				map.cam = Rect2(map.cam.position + map.cam.size * 0.01, map.cam.size * 0.98)
				await process_frame
				await _snap("%szoom_%s_%d.png" % [to, n, i])
	quit()


func _snap(file: String) -> void:
	RenderingServer.render_loop_enabled = true
	await process_frame
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	if file.ends_with("jpg"):
		im.save_jpg(file, 0.92)
	else:
		im.save_png(file)
