extends SceneTree
## Pictures of the page "Levels" (the map) alone, in seconds, without building a land:
##   godot --fixed-fps 24 --resolution 1600x900 -s slice/tests/chapter_shots.gd -- chapter=1,5,8 [done=12] [glide]
## done: so many levels are finished; glide: the way there, frame by frame. Saves shots/moves/chapters/.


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
	for a in OS.get_cmdline_user_args():
		if a.begins_with("chapter="):
			chapters = Array(a.trim_prefix("chapter=").split(","))
		if a.begins_with("done="):
			done = int(a.trim_prefix("done="))
		glide = glide or a == "glide"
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
	for n in chapters:
		menu.journey(int(n))
		RenderingServer.render_loop_enabled = glide
		for i in 96:
			await process_frame
			if glide and i % 5 == 0:
				await _snap("%s%s_%02d.png" % [to, n, i])
		await _snap("%s%s.png" % [to, n])
	quit()


func _snap(file: String) -> void:
	RenderingServer.render_loop_enabled = true
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(file)
