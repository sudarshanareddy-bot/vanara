extends RefCounted
## Notes on a level (part=notes, with level=<id>): the short words, then the whole way through real key, mouse and pad
## events: F8, fly, click, tap, type, save, change, delete, the fun score. With the word "shots" and a real picture it
## saves each screen in shots/slice/notes_*.jpg; with "builder" the same from above in the level builder.

var t: Node
var main: Node
var lv: SliceLevel
var notes: SliceNotes


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	main = t.main
	lv = level
	notes = main.notes
	var dir := SliceNotes.folder()
	for f in DirAccess.get_files_at(dir) if DirAccess.dir_exists_absolute(dir) else []:
		DirAccess.remove_absolute(dir.path_join(f))
	if "builder" in OS.get_cmdline_user_args():
		await _above()
		return
	_words()
	await t._frames(200)
	await _one()
	if "land" in OS.get_cmdline_user_args(): # only the pictures of the land
		if "pad" in OS.get_cmdline_user_args():
			await _pad()
		return
	await _pad()
	await _list()
	await _score()


func _words() -> void:
	for q in [["cam far spin! at the bridge", "cam far spin ! at the bridge", "Camera: too far, turns too much. at the bridge. RUINS THE LEVEL"],
			["fun 4", "fun 4", "Fun to play: 4 of 10"], ["cam far, the boat is hidden, obj lost", "cam far the boat is hidden, obj lost", ""],
			["boss easy", "boss easy", "Boss: too easy"], ["more enemies here", "+ enemies here", "More. enemies here"], ["Camera block", "cam block", ""],
			["the water is too loud", "the water is too loud", "the water is too loud"], ["fi + love", "fi + love", ""], ["!", "!", ""], ["", "", ""]]:
		var n := SliceNoteWords.read(q[0])
		t._check(SliceNoteWords.short(n) == q[1] and SliceNoteWords.short(SliceNoteWords.read(q[1])) == q[1], "'%s' is read as '%s'" % [q[0], SliceNoteWords.short(n)])
		t._check(q[2] == "" or SliceNoteWords.says(n) == q[2], "and told as '%s'" % SliceNoteWords.says(n))
	var n := SliceNoteWords.empty()
	for w in ["cam", "far", "spin", "obj", "lost", "!", "spin", "spin"]:
		SliceNoteWords.press(n, w)
	t._check(SliceNoteWords.short(n) == "cam far spin !, obj lost", "buttons write the same: " + SliceNoteWords.short(n))


func _key(code: int, down := true) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = down
	Input.parse_input_event(ev)
	await t._frames(1)


func _tap(code: int) -> void:
	await _key(code)
	await _key(code, false)


func _button(b: int) -> void:
	for down in [true, false]:
		var ev := InputEventJoypadButton.new()
		ev.button_index = b
		ev.pressed = down
		Input.parse_input_event(ev)
		await t._frames(2)


func _click(p: Vector2) -> void:
	var vp := main.get_viewport()
	var mv := InputEventMouseMotion.new()
	mv.position = p
	mv.global_position = p
	vp.push_input(mv, true)
	await t._frames(1)
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.position = p
		ev.global_position = p
		vp.push_input(ev, true)
		await t._frames(1)


func _mid(c: Control) -> Vector2:
	return c.get_global_transform() * (c.size * 0.5)


func _shot(name_: String) -> void:
	if not "shots" in OS.get_cmdline_user_args():
		return
	_draw(true)
	await t._frames(3)
	await RenderingServer.frame_post_draw
	main.get_viewport().get_texture().get_image().save_jpg("res://shots/slice/notes_%s.jpg" % name_)
	_draw(false)


## In the cloud the land is drawn only for a picture: it takes a second each time.
func _draw(yes: bool) -> void:
	main.get_viewport().disable_3d = not yes and "shots" in OS.get_cmdline_user_args()


func _wait(n := 8) -> void:
	await t._frames(n)


func _one() -> void:
	var h := lv.hero
	var cam := main.get_viewport().get_camera_3d()
	await _shot("0_game")
	var was := [h.position, h.hp, lv.elapsed, cam.global_transform, main.hud.visible]
	_draw(true)
	_draw(true)
	await _tap(KEY_F8)
	await _wait(4)
	t._check(notes.open and notes.eye != null and t.get_tree().paused, "F8 stops the game and the camera is free")
	t._check(not main.hud.visible, "health and map are put away")
	await _shot("1_begin")
	var at := notes.eye.cam.global_position
	await _key(KEY_D)
	await t._frames(30)
	await _key(KEY_D, false)
	t._check(notes.eye.cam.global_position.distance_to(at) > 2.0, "D flies to the right (%.1f m)" % notes.eye.cam.global_position.distance_to(at))
	notes.eye.home()
	t._check(notes.eye.cam.global_position.distance_to(was[3].origin) < 0.01, "and there is a way back to the game's view")
	var on: Vector2 = notes.eye.cam.unproject_position(h.global_position + Vector3(0, 0.9, 0))
	await _click(on)
	t._check(notes.pin.get("thing", "") == "Angada", "a click on Angada is a pin on him (%s)" % str(notes.pin))
	await _click(main.get_viewport().get_visible_rect().size * Vector2(0.25, 0.6))
	t._check(not notes.pin.is_empty() and notes.pin.at.distance_to(h.global_position) < 80.0, "another click moves it: %s" % str(notes.pin))
	for w in ["cam", "far", "!"]:
		await _click(_mid(notes.page._chips[w]))
	t._check(notes.page._line.text == "cam far !", "three taps write '%s'" % notes.page._line.text)
	await _click(_mid(notes.page._line))
	for c in " slow":
		var ev := InputEventKey.new()
		ev.unicode = c.unicode_at(0)
		ev.keycode = OS.find_keycode_from_string(c.to_upper()) if c != " " else KEY_SPACE
		ev.pressed = true
		Input.parse_input_event(ev)
		await t._frames(1)
	t._check(notes.page._line.text == "cam far ! slow", "and one can go on typing: '%s'" % notes.page._line.text)
	t._check(notes.eye.cam.global_position.distance_to(was[3].origin) < 0.01, "typing does not fly")
	notes.eye.fly(Vector3(0, 1, -1), Vector2(0, -0.1), 0.4)
	_draw(true)
	await _click(_mid(notes.page._want))
	await _wait(4)
	t._check(notes.wanted.has("away"), "'I want it like this' keeps the camera: %s" % str(notes.wanted))
	await _shot("2_filled")
	_draw(true)
	await _tap(KEY_ENTER)
	await _wait(8)
	_draw(false)
	t._check(not notes.open and not t.get_tree().paused, "Enter saves and the game goes on")
	t._check(main.hud.visible == was[4] and main.get_viewport().get_camera_3d() == cam, "with its own camera and signs")
	t._check(h.position.distance_to(was[0]) < 0.6 and h.hp == was[1] and lv.elapsed - was[2] < 1.0, "he stands where he stood")
	var all := SliceNoteWords.all(SliceNotes.folder())
	t._check(all.size() == 1 and all[0].typed == "cam far ! slow" and all[0].has("pin") and all[0].has("camera") and all[0].has("camera_wanted") and all[0].level == lv.plan.id, "one note on the disk: %s" % JSON.stringify(all[0] if all else {}))
	t._check("RUINS" in FileAccess.get_file_as_string(SliceNotes.folder().path_join("My notes.txt")), "and in the text to read")
	if "shots" in OS.get_cmdline_user_args():
		t._check(FileAccess.file_exists(SliceNotes.folder().path_join(all[0].picture)) and FileAccess.file_exists(SliceNotes.folder().path_join(all[0].camera_wanted.picture)), "with its pictures")
		for k in [[all[0].picture, "3_kept"], [all[0].camera_wanted.picture, "4_wanted"]]:
			DirAccess.copy_absolute(SliceNotes.folder().path_join(k[0]), "res://shots/slice/notes_%s.jpg" % k[1])


func _pad() -> void:
	_draw(true) # from the pause page the game itself switches the land off and on
	main.toggle_pause()
	await _wait(20)
	await _shot("5_pause")
	t._check(main.menu.page == "pause", "the pause page")
	await _button(JOY_BUTTON_DPAD_DOWN)
	await _button(JOY_BUTTON_A)
	await _wait()
	t._check(notes.open and notes.eye != null and main.menu.page == "", "the second line of the pause menu begins a note with the pad")
	await _button(JOY_BUTTON_X)
	t._check(not notes.pin.is_empty(), "X sets the pin")
	await _button(JOY_BUTTON_DPAD_RIGHT)
	await _button(JOY_BUTTON_A)
	t._check(notes.page._line.text == "cut", "the cross of buttons goes through the words, A taps (%s)" % notes.page._line.text)
	await _shot("6_pad")
	await _button(JOY_BUTTON_B)
	await _wait(12)
	t._check(not notes.open and main.menu.page == "pause", "B goes back to the pause page")
	await _button(JOY_BUTTON_DPAD_DOWN)
	await _button(JOY_BUTTON_A)
	await _wait()
	await _button(JOY_BUTTON_DPAD_DOWN)
	await _button(JOY_BUTTON_A)
	await _button(JOY_BUTTON_START)
	await _wait(16)
	t._check(not notes.open and not main.paused and not t.get_tree().paused and main.menu.page == "" and main.hud.board.visible, "Start saves, and the game goes on at once")
	t._check(SliceNotes.count() == 2, "two notes")
	if "shots" in OS.get_cmdline_user_args():
		var img := Image.load_from_file(SliceNotes.folder().path_join(SliceNoteWords.all(SliceNotes.folder())[0].picture))
		var seen := {}
		for x in 12: # the middle of the picture, where no signs stand
			for y in 8:
				seen[img.get_pixel(int(img.get_width() * (0.3 + x * 0.03)), int(img.get_height() * (0.3 + y * 0.04))).to_html()] = true
		t._check(seen.size() > 30, "the picture of a note begun on the pause page shows the land (%d colours)" % seen.size())
	_draw(false)


func _list() -> void:
	main.toggle_pause()
	await _wait(4)
	main.menu.feedback(main.menu.pause)
	await _wait(20)
	await _shot("7_list")
	var rows: Array = main.menu._root.find_children("*", "", true, false).filter(func(r): return r is SliceRow)
	t._check(rows.size() == 2, "both are in the list")
	rows[0].on_press.call()
	await _wait(6)
	t._check(notes.open and notes.eye == null, "one is opened again")
	await _click(_mid(notes.page._chips["love"]))
	await _shot("8_change")
	await _tap(KEY_ENTER)
	await _wait(12)
	t._check("love" in SliceNoteWords.all(SliceNotes.folder())[0].typed and main.menu.page == "feedback", "changed, and back in the list")
	rows = main.menu._root.find_children("*", "", true, false).filter(func(r): return r is SliceRow)
	rows[0].on_press.call()
	await _wait(6)
	await _click(_mid(notes.page._drop))
	t._check(notes.open, "delete asks once more")
	await _click(_mid(notes.page._drop))
	await _wait(12)
	t._check(SliceNotes.count() == 1 and main.menu.page == "feedback", "deleted")
	main.toggle_pause()
	await _wait(6)


func _score() -> void:
	main._testing = false
	SlicePassage.of(lv).played = 30.0
	await notes.ask(false)
	t._check(not notes.open, "who leaves after half a minute is not asked")
	SlicePassage.of(lv).played = 400.0
	notes.ask(false)
	await _wait(4)
	t._check(notes.open and notes._fun != null, "who has played is asked")
	await _tap(KEY_7)
	t._check(notes.open, "a key pressed at once by mistake does not count")
	await t.get_tree().create_timer(1.0, true, false, true).timeout
	await _wait(40)
	await _shot("9_fun")
	await _tap(KEY_7)
	await _wait()
	var all := SliceNoteWords.all(SliceNotes.folder())
	t._check(not notes.open and all.any(func(n): return int(n.get("fun", 0)) == 7 and n.stage == "score"), "7 is kept")
	await notes.ask(false)
	t._check(not notes.open, "and he is not asked again in this version")
	notes.ask(true)
	await t.get_tree().create_timer(1.2, true, false, true).timeout
	await _wait(60)
	await _button(JOY_BUTTON_B)
	await _wait()
	t._check(not notes.open and SliceNotes.count() == 2, "at the end he is, and B skips")
	main._on_finished({"time": 400.0, "kills": 3, "deaths": 0})
	await _wait(3)
	if main.film.playing(): # a closing film: a note may be made in it, and it waits
		await _tap(KEY_F8)
		await _wait(4)
		var page: int = main.film.at
		await _wait(700)
		t._check(notes.open and notes.eye == null and main.film.at == page, "a film waits for the note")
		await _tap(KEY_ESCAPE)
		await _wait(6)
		t._check(not notes.open and main.film.playing() and t.get_tree().paused, "and goes on after it")
		main.film._end()
	await t.get_tree().create_timer(1.2, true, false, true).timeout
	await _wait(60)
	t._check(notes._fun != null and main.menu.page == "", "the level ends: first the question")
	await _tap(KEY_8)
	await _wait(12)
	t._check(main.menu.page == "finished" and int(SliceNoteWords.all(SliceNotes.folder())[0].get("fun", 0)) == 8, "then the last page (%s)" % main.menu.page)
	main.menu.close()
	for n in SliceNoteWords.all(SliceNotes.folder()):
		SliceNoteWords.drop(SliceNotes.folder(), n.id)
	notes._skipped.clear()
	lv.mode = "play"
	main.toggle_pause()
	await _wait(4)
	main.leave()
	await t.get_tree().create_timer(1.2, true, false, true).timeout
	await _wait(60)
	t._check(notes._fun != null, "he leaves: the question")
	await _tap(KEY_ESCAPE)
	await _wait(12)
	t._check(notes._fun == null and main.menu.page == "title", "skipped, and the home screen comes (%s)" % main.menu.page)
	main._testing = true


## In the level builder: a copy of this level shows the notes made on the level itself, and F8 pins from above.
func _above() -> void:
	var id := lv.plan.id
	SliceNoteWords.put(SliceNotes.folder(), {"id": "note_20270101_000001", "level": id, "level_name": lv.plan.title, "verdict": "Bad", "ruins": true, "fun": 0,
		"about": [{"what": "cam", "wrong": ["far"], "words": "at the start"}], "pin": [lv.plan.start.x + 3.0, lv.height_at(lv.plan.start.x + 3.0, lv.plan.start.z + 2.0), lv.plan.start.z + 2.0]})
	SlicePlan.dir = "user://notes_levels/"
	SliceDesk.by_itself = false
	SliceDesk.open(id)
	t._check(SliceDesk.now().get("from", "") == id, "a copy knows which level it was")
	lv.plan = SliceDesk.plan()
	main.menu.close()
	var ed := SliceEditor.new()
	main.add_child(ed)
	await t._frames(3)
	ed.panel.close_page()
	notes.look_up()
	await t._frames(3)
	t._check(notes.pins.size() == 1 and notes._above.visible, "the note on the level is seen in the builder")
	var cam := ed.cam
	await _shot("b0_builder")
	_draw(true)
	await _tap(KEY_F8)
	await _wait(4)
	t._check(notes.open and notes.eye != null and notes.eye.building, "F8 begins a note in the builder")
	t._check(not (ed.panel.get_parent() as CanvasLayer).visible, "the builder's pages make room")
	await _click(main.get_viewport().get_visible_rect().size * Vector2(0.3, 0.5))
	t._check(not notes.pin.is_empty(), "a click from above is a pin: %s" % str(notes.pin))
	for w in ["env", "small"]:
		await _click(_mid(notes.page._chips[w]))
	await _shot("b1_note")
	_draw(true)
	await _tap(KEY_ENTER)
	await _wait(8)
	t._check(not notes.open and (ed.panel.get_parent() as CanvasLayer).visible and main.get_viewport().get_camera_3d() == cam and not t.get_tree().paused, "saved, and the builder is as it was")
	t._check(notes.pins.size() == 2, "both pins are seen")
	var all := SliceNoteWords.all(SliceNotes.folder())
	t._check(all.any(func(n): return n.get("stage", "") == "builder" and n.typed == "env small"), "the note says it was made in the builder")
	t._check(not SliceDesk.changed() or SliceDesk.id == "", "the level itself is not changed by it")
	await _shot("b2_pins")
	SliceDesk.close()
