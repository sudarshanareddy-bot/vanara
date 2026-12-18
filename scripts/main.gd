extends Node
## Top of the game: title screen, level list, playing a level, the level
## editor, cutscenes and the lore card shown after each level.

const WorldScript := preload("res://scripts/level/world.gd")
const HudScript := preload("res://scripts/ui/hud.gd")
const LevelEditorScript := preload("res://scripts/editor/level_editor.gd")
const CutsceneScript := preload("res://scripts/ui/cutscene.gd")
const MenuScript := preload("res://scripts/ui/menu.gd")

var world: World
var hud: Hud
var editor: CanvasLayer
var menu: CanvasLayer
var cutscene: CanvasLayer
var current_file := ""
var current_level := {}


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if "--run-tests" in args:
		var t: Node = load("res://tests/test_runner.gd").new()
		add_child(t)
		return
	if "--screenshots" in args:
		var s: Node = load("res://tests/screenshots.gd").new()
		add_child(s)
		return
	show_menu()


func _clear() -> void:
	for n in [world, hud, editor, menu, cutscene]:
		if n and is_instance_valid(n):
			n.queue_free()
	world = null
	hud = null
	editor = null
	menu = null
	cutscene = null


func show_menu(page := "title") -> void:
	_clear()
	menu = MenuScript.new()
	menu.main = self
	add_child(menu)
	menu.open(page)


func play_level(file: String, skip_intro := false) -> void:
	var data: Variant = Game.load_level(file)
	if not (data is Dictionary):
		push_error("Cannot load level " + file)
		show_menu("levels")
		return
	current_file = file
	current_level = data
	var before := str(data.get("cutscene_before", ""))
	if before != "" and not skip_intro and Game.cutscenes.has(before):
		play_cutscene(before, func(): _start_play())
	else:
		_start_play()


func _start_play() -> void:
	_clear()
	world = WorldScript.new()
	add_child(world)
	hud = HudScript.new()
	add_child(hud)
	world.hud = hud
	hud.world = world
	world.load_level(current_level.duplicate(true), current_file, false)
	var has_boss := false
	for e in current_level.get("entities", []):
		if str(e.get("type", "")) == "boss":
			has_boss = true
	Sfx.play_music("boss" if has_boss else "level")
	world.level_won.connect(_on_won)
	world.request_cutscene.connect(func(id): pass)
	hud.pause_action.connect(_on_pause_action)
	var intro := str(current_level.get("intro", ""))
	if intro != "":
		hud.toast(intro, 5.0)


func _on_pause_action(what: String) -> void:
	match what:
		"restart": play_level(current_file, true)
		"editor": open_editor(current_file)
		"menu": show_menu("title")


func _on_won() -> void:
	Game.progress.done[current_file] = true
	var num := int(current_level.get("number", 0))
	Game.progress.unlocked = maxi(int(Game.progress.unlocked), num + 1)
	Game.save_progress()
	await get_tree().create_timer(1.6).timeout
	if world == null:
		return
	var lore: Dictionary = current_level.get("lore", {})
	var lines := []
	if lore.get("text", "") != "":
		lines.append(str(lore.text))
	var src := str(current_level.get("source", ""))
	if src != "":
		lines.append("Source: " + src + ". " + str(Game.catalog.get("sources", {}).get(src, "")))
	if lines.is_empty():
		lines.append("Well done, Angada.")
	hud.show_dialog("Lore: " + str(lore.get("title", current_level.get("name", ""))), lines, func(): _after_win())


func _after_win() -> void:
	var after := str(current_level.get("cutscene_after", ""))
	if after != "" and Game.cutscenes.has(after):
		play_cutscene(after, func(): _next_level())
	else:
		_next_level()


func _next_level() -> void:
	var idx := -1
	for i in Game.levels.size():
		if Game.levels[i].file == current_file:
			idx = i
	if idx >= 0 and idx + 1 < Game.levels.size():
		play_level(Game.levels[idx + 1].file)
	else:
		show_menu("levels")


func play_cutscene(id: String, then: Callable) -> void:
	_clear()
	cutscene = CutsceneScript.new()
	add_child(cutscene)
	cutscene.play(Game.cutscenes[id], then)


func open_editor(file: String) -> void:
	_clear()
	var data: Variant = Game.load_level(file) if file != "" else null
	if not (data is Dictionary):
		data = LevelEditorScript.new_level_data()
		file = ""
	world = WorldScript.new()
	add_child(world)
	world.load_level(data, file, true)
	editor = LevelEditorScript.new()
	editor.main = self
	editor.world = world
	add_child(editor)
	editor.begin(file)


func playtest_from_editor(data: Dictionary, file: String) -> void:
	## Play the level as it is in the editor right now (even unsaved).
	current_file = file
	current_level = data.duplicate(true)
	_start_play()
	hud.toast("Playtest: press F2 to go back to the editor", 4.0)
	_playtesting = true


var _playtesting := false


func _unhandled_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("toggle_editor") and world and not world.edit_mode:
		get_viewport().set_input_as_handled()
		if _playtesting and editor_return_data.size() > 0:
			var d := editor_return_data
			_playtesting = false
			_clear()
			world = WorldScript.new()
			add_child(world)
			world.load_level(d, current_file, true)
			editor = LevelEditorScript.new()
			editor.main = self
			editor.world = world
			add_child(editor)
			editor.begin(current_file, true)
		else:
			open_editor(current_file)


var editor_return_data := {}
