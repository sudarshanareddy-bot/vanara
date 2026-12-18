extends Node
## Saves screenshots of key screens to the shots/ folder for visual review.
##   godot --path . -- --screenshots

var main: Node
var out := ""


func _ready() -> void:
	Game.testing = true
	Game.progress.settings.sound = false
	out = ProjectSettings.globalize_path("res://").path_join("shots")
	DirAccess.make_dir_recursive_absolute(out)
	main = get_parent()
	await _wait(5)
	main.show_menu()
	await _wait(20)
	await _shot("01_title")
	main.menu.open("levels")
	await _wait(10)
	await _shot("02_levels")
	main.menu.open("chapter:1")
	await _wait(10)
	await _shot("02b_chapter1")
	main.menu.open("title")
	main.menu.root.add_child(Options.make(Callable()))
	await _wait(10)
	await _shot("02c_options")
	Game.progress.gear = {"sling": true, "bow": true, "salgada": true}
	Game.progress.weapon = "salgada"
	var f15 := _file(15)
	main.play_level(f15, true)
	await _wait(30)
	await _shot("03_valley_start")
	var npc: Node = _tag("jambavan")
	npc.interact()
	await _wait(80)
	await _shot("04_dialog")
	main.hud.dialog = {}
	npc.on_talk_done()
	_move_to(Vector2(760, 900))
	await _wait(40)
	await _shot("05_mud_slide")
	_move_to(Vector2(870, 1120))
	await _wait(40)
	await _shot("06_river_stones")
	_move_to(Vector2(1150, 1480))
	await _wait(60)
	await _shot("07_spies")
	_move_to(Vector2(2260, 960))
	main.world.story_event("reach", "temple_yard")
	main.world.step = 3
	await _wait(60)
	await _shot("08_boss")
	main.open_editor(f15)
	await _wait(30)
	await _shot("09_editor")
	main.editor._inspect(main.world.ents[3])
	main.editor._story_dialog()
	await _wait(10)
	await _shot("10_editor_story")
	main.play_cutscene("opening", func(): pass)
	await _wait(150)
	await _shot("11_cutscene")
	for n in [1, 5, 20, 25, 28, 40, 55, 65, 77, 99]:
		main.play_level(_file(n), true)
		await _wait(40)
		await _shot("lv_%03d" % n)
	get_tree().quit()


func _file(n: int) -> String:
	for lv in Game.levels:
		if lv.number == n:
			return lv.file
	return Game.levels[0].file


func _tag(t: String) -> Node:
	for e in main.world.ents:
		if e.tag == t:
			return e
	return null


func _move_to(p: Vector2) -> void:
	var pl: Player = main.world.player
	pl.position = p
	pl.elev = main.world.terrain.elev(p)
	main.world.cam.position = p
	main.world.cam.reset_smoothing()


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_jpg(out.path_join(name + ".jpg"), 0.85)
	print("shot ", name)
