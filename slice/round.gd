class_name SliceRound
extends Node
## One full round of the level builder that a finished build does by itself, with mouse and key events, as a
## person would: to see that the build works and that a level is still there after the game was closed.
##   "Vanara ... .exe" -- round=make out=C:/tmp     then     -- round=again out=C:/tmp     (and round=playground: the start, the cave)
## It writes into the real "My levels": a level called "Round check". Delete that afterwards. What it saw: <out>/round_<leg>.txt

const NAME := "Round check"
static var _leg := 0
static var _said: PackedStringArray = []

var main: Node
var o := {"round": "make", "out": "user://"}


static func wanted() -> bool:
	return Array(OS.get_cmdline_user_args()).any(func(a): return a.begins_with("round="))


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	main = get_parent()
	for a: String in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	_leg += 1
	get_tree().create_timer(240.0).timeout.connect(func() -> void:
		_say("STOPPED: took too long")
		get_tree().quit())
	await _wait(3.0)
	if o.round == "make":
		match _leg:
			1: await _title()
			2: await _build()
			3: await _play()
			_: await _hand()
	elif o.round == "playground":
		await _playground()
	elif _leg == 1:
		await _again()
	else:
		await _still()


func _say(s: String) -> void:
	_said.append(s)
	print("ROUND ", s)
	var f := FileAccess.open("%s/round_%s.txt" % [o.out, o.round], FileAccess.WRITE)
	if f:
		f.store_string("\n".join(_said))


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _shot(what: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s_%s.jpg" % [o.out, o.round, what], 0.88)


func _mouse(p: Vector2, down: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	ev.pressed = down
	ev.position = p
	ev.global_position = p
	get_viewport().push_input(ev, true)


func _move(p: Vector2, held := false) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = p
	ev.global_position = p
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	get_viewport().push_input(ev, true)


func _click(p: Vector2) -> void:
	_move(p)
	await _wait(0.08)
	_mouse(p, true)
	await _wait(0.08)
	_mouse(p, false)
	await _wait(0.25)


func _key(k: Key, letter := 0) -> void:
	for down in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.physical_keycode = k
		ev.unicode = letter if down else 0
		ev.pressed = down
		get_viewport().push_input(ev, true)
		await get_tree().process_frame


func _type(s: String) -> void:
	for c in s:
		await _key(KEY_NONE, c.unicode_at(0))


## The button with these words on it, and a click on it.
func _press(words: String) -> bool:
	for c: Control in get_tree().root.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree() or c is Label:
			continue
		var says := ""
		for what in ["text", "words", "label"]:
			if c.get(what) is String and c.get(what) != "":
				says = c.get(what)
				break
		if says.strip_edges() != words:
			continue
		var up := c.get_parent()
		while up and not up is ScrollContainer:
			up = up.get_parent()
		if up:
			(up as ScrollContainer).ensure_control_visible(c)
			await _wait(0.1)
		await _click(c.get_global_rect().get_center())
		return true
	_say("NOT FOUND: the button \"%s\"" % words)
	await _shot("missing")
	return false


func _ed() -> SliceEditor:
	for c in main.get_children():
		if c is SliceEditor:
			return c
	return null


func _place(group: String, thing: String, at: Vector2) -> void:
	var ed := _ed()
	if not ed.panel._groups[group][1].visible:
		await _press(group)
	await _press(thing)
	ed.focus = at
	await _wait(0.9)
	await _click(ed._on_board(at))
	await _wait(1.6)
	if ed.tool != "":
		await _key(KEY_ESCAPE)


func _title() -> void:
	await _shot("title")
	_say("version %s, levels are kept in %s" % [ProjectSettings.get_setting("application/config/version"), SlicePlan.dir])
	await _press("Level builder")
	await _wait(0.8)
	await _shot("levels")
	await _press("A new level")


func _build() -> void:
	var ed := _ed()
	if ed == null:
		return _say("FAIL the builder did not open")
	await _shot("name")
	await _type(NAME)
	await _press("Save")
	await _wait(1.0)
	if not ed.panel._groups["Shape the ground"][1].visible:
		await _press("Shape the ground")
	await _press("Raise")
	ed.focus = Vector2(10, 10)
	await _wait(1.0)
	var a := ed._on_board(Vector2(6, 6))
	var b := ed._on_board(Vector2(13, 13))
	var was: float = ed.lv.world.height(9.5, 9.5)
	_move(a)
	_mouse(a, true)
	for i in 14:
		_move(a.lerp(b, i / 13.0), true)
		await _wait(0.05)
	_mouse(b, false)
	await _wait(3.0)
	_say("raised ground: %d strokes, %.1f m, then %.1f m" % [ed.d.get("shape", []).size(), was, ed.lv.world.height(9.5, 9.5)])
	await _key(KEY_ESCAPE)
	await _place("Rakshasas", "Archer", Vector2(-7, 14))
	await _place("Rakshasas", "Warrior", Vector2(-4, 16))
	await _place("Friends", "Rama", Vector2(4, 3))
	await _place("Companions", "Hanuman, mace", Vector2(-4, 3))
	await _place("Caves", "Cave entrance", Vector2(-12, 5))
	await _place("Rakshasas", "Boss battle", Vector2(0, 28))
	await _press("Notebook")
	await _wait(0.4)
	for c: Control in get_tree().root.find_children("*", "TextEdit", true, false):
		if c.is_visible_in_tree():
			await _click(c.get_global_rect().get_center())
			await _type("A bridge that falls")
			break
	await _shot("notebook")
	await _press("Close")
	await _wait(3.0)
	ed.focus = Vector2(0, 14)
	ed._want_far = 60.0
	await _wait(1.5)
	await _shot("built")
	_say("placed: %d camp guards, friends %s, companions %s, boss %s, notebook %s" % [ed.d.get("camps", []).reduce(func(n, c): return n + c.guards.size(), 0), ed.d.get("folk", []), ed.d.get("allies", []), ed.d.has("boss"), ed.d.get("notebook", {})])
	await _press("Play")
	await _wait(1.0)
	if is_inside_tree() and is_instance_valid(ed) and ed.panel.page != "": # it warns of something first
		_say("it asks before playing: %s" % ed.panel.page)
		await _shot("warns")
		await _press("Play it all the same")


func _play() -> void:
	var lv: SliceLevel = main.level
	await _wait(4.0)
	_say("playing: mode %s, %d enemies, companions %d, graphics %d" % [lv.mode, lv.demons.size(), lv.allies.band.size(), SliceLevel.quality])
	await _shot("play")
	lv.hero.mover.place(Vector3(-4, lv.height_at(-4, 9), 9)) # to the archer, without the walk
	await _wait(5.0)
	await _shot("archer")
	await _key(KEY_F7)
	await _wait(8.0)
	_say("boss there: %s, his life %.0f, stage %s" % [lv.boss != null, lv.boss.hp if lv.boss else 0.0, lv.stage])
	await _shot("boss")
	await _key(KEY_F5)


func _hand() -> void:
	var ed := _ed()
	_say("back in the builder: %s" % (ed != null))
	if ed == null:
		return get_tree().quit()
	await _press("Ready for Claude")
	await _wait(4.0)
	await _shot("ready")
	var to := SlicePlan.dir + "Ready for Claude/"
	for d in DirAccess.get_directories_at(to):
		_say("handed over: %s: %s" % [d, ", ".join(DirAccess.get_files_at(to + d))])
	await _wait(2.0)
	_say("closed by itself")
	get_tree().quit()


func _again() -> void:
	await _press("Level builder")
	await _wait(0.8)
	await _shot("list")
	await _press(NAME)


func _still() -> void:
	var ed := _ed()
	_say("opened again: %s" % (ed != null))
	if ed:
		await _wait(1.5)
		_say("name %s, %d strokes, %d camp guards, boss %s, notebook %s" % [ed.d.name, ed.d.get("shape", []).size(), ed.d.get("camps", []).reduce(func(n, c): return n + c.guards.size(), 0), ed.d.has("boss"), ed.d.get("notebook", {})])
		await _shot("there")
	get_tree().quit()


func _playground() -> void:
	if main.level.plan.id != "playground":
		await _press("Powers playground")
		await _wait(4.0)
		if not is_inside_tree():
			return
	var lv: SliceLevel = main.level
	await _wait(3.0)
	_say("playground: level %s, mode %s, graphics %d" % [lv.plan.id, lv.mode, SliceLevel.quality])
	await _shot("start")
	for q in [[25, -4, "cave_mouth"], [42, 8, "cave_inside"], [2, 2, "out_again"]]:
		lv.hero.mover.place(Vector3(q[0], lv.height_at(q[0], q[1]) + 0.2, q[1]))
		await _wait(5.0)
		await _shot(q[2])
		_say("%s: inside %s, sky %s, %d pictures a second" % [q[2], lv.find_children("*", "SliceCaveMouth", true, false).any(func(c): return c.inside), lv.weather.time if "time" in lv.weather else "", Engine.get_frames_per_second()])
	get_tree().quit()
