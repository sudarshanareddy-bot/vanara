extends RefCounted
## Checks the menus, the buttons and the lessons through real key, mouse and
## pad events: -- --slice-tests part=ui

var t: Node
var main: Node
var lv: SliceLevel
var h: SliceHero


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	main = t.main
	lv = level
	h = lv.hero
	SliceCoach.learned.clear()
	SliceKeys.reset()
	_words()
	await _picture_key()
	await _title_and_play()
	await _pause_pages()
	await _pad()
	await _rebind()
	await _wheel()
	await _sticks()
	await _restart()
	await _lessons()
	await _places()


func _ev(ev: InputEvent) -> void:
	Input.parse_input_event(ev)
	await t._frames(3)


func _key(k: int) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = k as Key
		e.keycode = k as Key
		e.pressed = down
		await _ev(e)


func _button(b: int) -> void:
	for down in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = b as JoyButton
		e.pressed = down
		e.pressure = 1.0 if down else 0.0
		await _ev(e)


func _focus() -> String:
	var c := main.get_viewport().gui_get_focus_owner() as Control
	return c.words if c else ""


func _words() -> void:
	SliceKeys.pad = false
	t._check(SliceUi.plain("Hold [s_interact]  Untie") == "Hold E  Untie", "hints name the key")
	t._check(SliceHud._titled("THE FALL OF KUMBHAKARNA") == "The Fall of Kumbhakarna" and SliceHud._titled("VIKATA, THE SMOKE CAPTAIN") == "Vikata, The Smoke Captain", "titles are written as in a book")
	SliceKeys.pad = true
	t._check(SliceUi.plain("Hold [s_interact]  Untie") == "Hold Y  Untie", "and the pad button on a pad")
	SliceKeys.pad = false
	var seen := {}
	for a in SliceKeys.ACTIONS:
		for on_pad in [false, true]:
			var c := SliceKeys.standard(a[0], on_pad)
			var key := "%s%s" % [on_pad, c]
			t._check(c == "" or not seen.has(key) or on_pad and SliceKeys.may_share(a[0], seen[key]), "no button does two things (%s, %s)" % [a[0], c])
			seen[key] = a[0]


func _title_and_play() -> void:
	main.show_title()
	await t._frames(12)
	t._check(main.menu.page == "title" and _focus() == "Play", "the title opens on Play")
	await _key(KEY_DOWN)
	if PolyGame.on and not PolyGame.old_land(): # the test level stands between them
		t._check(_focus() == "Test level", "down goes to the test level")
		await _key(KEY_DOWN)
	t._check(_focus() == "Levels", "down goes to Levels")
	await _key(KEY_ENTER)
	await t._frames(8)
	t._check(main.menu.page == "journey" and _focus() == SliceCampaign.title(SliceCampaign.all()[0].id), "Levels opens on the level that comes next (%s)" % _focus())
	var files := SlicePlan.list().filter(func(f): return not f.begins_with("my_") and int(SlicePlan.open(f).d.number) > 0)
	t._check(files.size() == SliceCampaign.all().size() and files.all(SliceCampaign.has), "every level's file has its place in one chapter (%d of %d) %s" % [SliceCampaign.all().size(), files.size(), files.filter(func(x): return not SliceCampaign.has(x))])
	for c in SliceChapters.ALL: # a level that is still made of several files
		for q in c.levels:
			var parts: Array = q.get("parts", [])
			if parts.size() > 1:
				t._check(SliceCampaign.goes_on(parts[0]) == parts[1] and SliceCampaign.goes_on(parts[-1]) == "", "%s: several files, played one after the other" % q.name)
				t._check(SlicePlan.open(parts[1]).title == q.name, "and they all bear its name")
	t._check(SlicePlan.open("rw_ravanas_court").d.kicker == "CHAPTER NINE", "and knows its chapter")
	await _key(KEY_E)
	await t._frames(3)
	var one: Array = SliceChapters.ALL[1].levels
	var told := func(k: int) -> Array: return [one[k].name, SliceChapters.HIDDEN] # its name is kept secret until the story comes there
	t._check(_focus() in told.call(0), "E turns to the next chapter, to its first level (%s)" % _focus())
	var leaks: Array = main.menu.find_children("*", "Label", true, false).filter(func(q): return q.is_visible_in_tree() and not q.is_queued_for_deletion() and (SliceChapters.ALL[2].name in q.text or one[1].name in q.text)).map(func(q): return q.text)
	t._check(leaks.is_empty(), "nothing on the page gives away what is still to come %s" % [leaks])
	await _key(KEY_DOWN)
	t._check(_focus() in told.call(1), "down goes to the next (%s)" % _focus())
	await _key(KEY_RIGHT)
	t._check(_focus() == "Play", "right of a level never played is Play (%s)" % _focus())
	await _key(KEY_LEFT)
	t._check(_focus() in told.call(1), "and left goes back to it (%s)" % _focus())
	await _key(KEY_ESCAPE)
	await t._frames(8)
	t._check(main.menu.page == "title", "Esc goes back")
	SliceCampaign.opens = "prologue" # the checks that follow stand on the old first level
	await _key(KEY_ENTER)
	await t._frames(12)
	t._check(lv.mode == "play" and main.menu.page == "", "Play starts the game")
	t._check(h.mover.grounded() and not h.attacking(), "the press that chose Play does nothing in the game")
	_old_news()


func _pause_pages() -> void:
	await _key(KEY_ESCAPE)
	t._check(main.paused and main.get_tree().paused and main.menu.page == "pause", "Esc pauses")
	for i in 3: # Resume, Add a note, Map, Satchel
		await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	t._check(main.menu.page == "satchel", "Satchel opens from pause")
	await _key(KEY_ESCAPE)
	await t._frames(4)
	t._check(main.menu.page == "pause", "and Esc goes back to pause")
	for i in 4: # the menu forgets where one was, and begins at the top
		await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	t._check(main.menu.page == "ways", "Your way opens from pause (%s)" % main.menu.page)
	await _key(KEY_ESCAPE)
	await t._frames(4)
	for i in 5:
		await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	t._check(main.menu.page == "bhakti", "Bhakti opens from pause (%s)" % main.menu.page)
	await _key(KEY_ESCAPE)
	await t._frames(4)
	for i in 7:
		await _key(KEY_DOWN)
	await _key(KEY_ENTER)
	await _key(KEY_ENTER)
	t._check(main.menu.page == "moves", "How to play opens from pause (%s)" % main.menu.page)
	await _key(KEY_ESCAPE)
	t._check(main.menu.page == "more", "Esc goes back one page")
	await _key(KEY_ESCAPE)
	t._check(main.menu.page == "pause" and main.get_tree().paused and lv.mode == "play", "back to pause, still paused")
	await _key(KEY_ESCAPE)
	await t._frames(6)
	t._check(not main.paused and not main.get_tree().paused and main.menu.page == "", "Esc again resumes")
	await _key(KEY_H)
	t._check(main.menu.page == "moves" and main.paused, "H shows the moves at once")
	await _key(KEY_H)
	await t._frames(6)
	t._check(not main.paused, "H closes them")
	await _key(KEY_M)
	t._check(main.menu.page == "map" and main.paused, "M opens the map")
	await _key(KEY_M)
	await t._frames(6)
	t._check(not main.paused and main.hud.board.visible, "M closes it, and the signs are back")
	main._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	t._check(not main.paused, "a filmed game does not pause by itself")


func _pad() -> void:
	await _button(JOY_BUTTON_START)
	t._check(SliceKeys.pad and lv.using_pad and main.paused, "Start pauses, and the signs turn to the pad")
	for b in [JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_A]:
		await _button(b)
	t._check(main.menu.page == "settings", "the pad opens Settings")
	await _button(JOY_BUTTON_RIGHT_SHOULDER)
	t._check(_focus() == "Buttons", "RB turns the page")
	await _button(JOY_BUTTON_B)
	await _button(JOY_BUTTON_B)
	await t._frames(6)
	t._check(not main.paused and h.dodge_t <= 0.0, "B goes back and out, without a dodge")
	await _key(KEY_CTRL)
	t._check(not SliceKeys.pad, "a key turns the signs back")
	h.crouch(false)


func _rebind() -> void:
	t._check(SliceKeys.rebind("s_jump", "k:%d" % KEY_E, false) == "s_interact", "a button in use changes places")
	t._check(SliceKeys.words("s_jump", false) == "E" and SliceKeys.words("s_interact", false) == "Space", "both have a button")
	await _key(KEY_E)
	t._check(h.mover.state == "air", "the new key jumps")
	t._check(SliceKeys.rebind("s_jump", "k:%d" % KEY_ESCAPE, false) == "no", "Esc stays Pause")
	t._check(SliceKeys.rebind("s_weapon1", "b:0", true) == "no" and SliceKeys.words("s_jump", true) == "A", "no move is left without a pad button")
	SliceKeys.reset()
	t._check(SliceKeys.words("s_jump", false) == "Space", "all back as they were")
	_layouts()
	for i in 90:
		await t._frames(1)
	# through the page itself
	main.toggle_pause()
	main.menu.settings(main.menu.pause, 1)
	await t._frames(20)
	var row: SliceRow = null
	for r in main.menu._scroll.get_child(0).get_children():
		if r is SliceRow and r.value is String and r.value == "s_heal":
			row = r
	t._check(row != null, "the salve is on the page")
	if row:
		row.grab_focus()
		await _key(KEY_ENTER)
		t._check(row.waiting, "it waits for a button")
		for i in 40:
			await t._frames(1)
		await _key(KEY_G) # the companions have it: a second press swaps
		await t._frames(20)
		await _key(KEY_G)
		t._check(SliceKeys.words("s_heal", false) == "G" and not row.waiting, "G is the salve now")
		await _swap_asks(row)
	SliceKeys.reset()
	main.toggle_pause()
	await t._frames(6)


## Two moves on one button that may not share it: "" if there are none.
func _clash(on_pad: bool) -> String:
	for a in SliceKeys.ACTIONS:
		var c := SliceKeys.bound(a[0], on_pad)
		if c == "":
			if SliceKeys.standard(a[0], on_pad) != "":
				return a[0] + " has none"
			continue
		for b in SliceKeys.ACTIONS:
			if a[0] < b[0] and SliceKeys.bound(b[0], on_pad) == c and not (on_pad and SliceKeys.may_share(a[0], b[0])):
				return "%s and %s on %s" % [a[0], b[0], c]
	return ""


## Every layout is sound, and stays so whatever is put on whatever.
func _layouts() -> void:
	for on_pad in [false, true]:
		var kind := "pad" if on_pad else "kb"
		var codes := {"b:20": 1} if on_pad else {"k:%d" % KEY_P: 1, "m:8": 1}
		for a in SliceKeys.ACTIONS:
			codes[SliceKeys.standard(a[0], on_pad)] = 1
		codes.erase("")
		for n in SliceKeys.LAYOUTS[kind].size():
			SliceKeys.choose(n, on_pad)
			var bad := _clash(on_pad)
			for a in SliceKeys.ACTIONS:
				for c in codes:
					if not a[4] or bad != "":
						continue
					SliceKeys.own.clear()
					SliceKeys.rebind(a[0], c, on_pad)
					bad = _clash(on_pad)
					if bad != "":
						bad += " after %s on %s" % [a[0], c]
			t._check(bad == "", "layout %s: no two moves on one button, whatever is changed %s" % [SliceKeys.LAYOUTS[kind][n].name, bad])
			SliceKeys.own.clear()
	SliceKeys.reset()
	SliceKeys.choose(1, true)
	SliceKeys.rebind("s_jump", "b:1", true)
	var kept: Dictionary = str_to_var(var_to_str(SliceKeys.to_keep()))
	SliceKeys.choose(0, true)
	t._check(SliceKeys.words("s_jump", true) == "A" and SliceKeys.words("s_attack", true) == "RB", "the standard layout is untouched")
	SliceKeys.reset()
	SliceKeys.take_back(kept)
	t._check(SliceKeys.words("s_jump", true) == "B" and SliceKeys.words("s_attack", true) == "X", "the chosen layout and its changes are kept")
	SliceKeys.take_back({}, {"s_jump/kb": "k:%d" % KEY_P})
	t._check(SliceKeys.words("s_jump", false) == "P" and SliceKeys.slot.kb == 2 and SliceKeys.slot.pad == 0, "changes from an older version become his own layout")
	SliceKeys.reset()


## A button that is taken: the row says whose it is, a second press swaps them.
func _swap_asks(row: SliceRow) -> void:
	SliceKeys.reset()
	await t._frames(20)
	await _key(KEY_ENTER)
	await t._frames(20)
	await _key(KEY_UP)
	t._check(row.waiting and row.warn.contains("arrow"), "an arrow key is refused, and it says why (%s)" % row.warn)
	await _key(KEY_SPACE)
	t._check(row.waiting and row.warn.begins_with("Jump has it") and SliceKeys.words("s_heal", false) == "F", "a button in use is not taken at once (%s)" % row.warn)
	await _key(KEY_SPACE)
	t._check(not row.waiting and SliceKeys.words("s_heal", false) == "Space" and SliceKeys.words("s_jump", false) == "F", "pressed again, the two change places")
	row.part = 1
	await t._frames(20)
	await _key(KEY_ENTER)
	await t._frames(20)
	await _push(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	t._check(row.waiting and row.warn.begins_with("Heavy attack has it") and SliceKeys.words("s_heal", true) == "X", "one squeeze of a trigger asks (%s)" % row.warn)
	await _push(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	t._check(not row.waiting and SliceKeys.words("s_heal", true) == "RT" and SliceKeys.words("s_heavy", true) == "X", "the second squeeze swaps")


func _wheel() -> void:
	var w: SliceWheel = main.hud.wheel
	h.equip("gada")
	await t._frames(3)
	await _key(KEY_TAB)
	t._check(h.weapon == "spear", "a tap of Tab takes the other weapon (%s)" % h.weapon)
	await _key(KEY_TAB)
	t._check(h.weapon == "gada", "and back")
	var e := InputEventKey.new()
	e.physical_keycode = KEY_TAB
	e.pressed = true
	await _ev(e)
	for i in 30:
		await t._frames(1)
	t._check(w.open and Engine.time_scale < 0.2, "held, the wheel opens and time slows")
	w._point = w._way(2) * 80.0
	await t._frames(3)
	e = e.duplicate()
	e.pressed = false
	await _ev(e)
	t._check(h.weapon == "sling" and h.input_enabled and Engine.time_scale > 0.9, "let go, he holds the sling (%s)" % h.weapon)
	h.equip("gada")
	e = e.duplicate()
	e.pressed = true
	await _ev(e)
	for i in 30:
		await t._frames(1)
	await _key(KEY_2)
	t._check(h.weapon == "spear" and not w.open and h.input_enabled, "a number picks on the open wheel too")
	e = e.duplicate()
	e.pressed = false
	await _ev(e)
	h.equip("gada")


## A stick or trigger sends many events for one push: they count as one.
func _push(axis: int, way: float) -> void:
	for v in [0.3, 0.6, 0.8, 1.0, 0.97, 1.0, 0.0]:
		var m := InputEventJoypadMotion.new()
		m.axis = axis as JoyAxis
		m.axis_value = v * way
		await _ev(m)


func _sticks() -> void:
	SliceKeys.rebind("s_moves", "b:20", true) # it has no button of its own on a pad
	SliceKeys.rebind("s_moves", "a:5+", true)
	await _push(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	t._check(main.paused and main.menu.page == "moves", "one squeeze of a trigger opens the moves and leaves them open")
	await _button(JOY_BUTTON_B)
	await t._frames(6)
	SliceKeys.reset()
	main.toggle_pause()
	main.menu.settings(main.menu.pause, 3)
	await t._frames(20)
	var row: SliceRow = main.menu._scroll.get_child(0).get_child(1)
	row.grab_focus()
	var was: float = row.value
	await _push(JOY_AXIS_LEFT_X, -1.0)
	t._check(is_equal_approx(row.value, was - 0.05), "one push of the stick moves a slider one step (%.2f, %.2f)" % [was, row.value])
	main.change("music", was)
	main.toggle_pause()
	await t._frames(6)
	await _parry_timing()


## "Parry timing" beside Difficulty, from the pause menu: works at once, and follows the difficulty that is chosen.
func _parry_timing() -> void:
	main.toggle_pause()
	main.menu.settings(main.menu.pause, 0)
	await t._frames(20)
	var rows: Array = main.menu._scroll.get_child(0).get_children().filter(func(r): return r is SliceRow)
	var hard: SliceRow = rows.filter(func(r): return r.words == "Difficulty")[0]
	var timing: SliceRow = rows.filter(func(r): return r.words == "Parry timing")[0]
	t._check(timing.value == SliceDifficulty.KINDS[1].timing, "the slider begins at Normal's own number (%s)" % timing.value)
	timing.grab_focus()
	await _push(JOY_AXIS_LEFT_X, 1.0)
	t._check(timing.value == 6 and SliceDifficulty.timing == 6 and SliceDifficulty.level == 1, "one push moves it one number, the fight has it at once (%s)" % timing.value)
	timing._slide(9999.0)
	t._check(SliceDifficulty.timing == 10, "at the end it is 10")
	timing._step(1)
	t._check(SliceDifficulty.timing == 10, "and goes no further")
	timing._slide(0.0)
	t._check(SliceDifficulty.timing == 1, "at the other end 1")
	hard._step(1)
	t._check(timing.value == SliceDifficulty.KINDS[2].timing and SliceDifficulty.timing == timing.value and SliceDifficulty.of("hurts") > 1.0, "choosing Hard sets it to Hard's number (%s)" % timing.value)
	main.change("difficulty", 1)
	main.toggle_pause()
	await t._frames(6)


func _restart() -> void:
	h.mover.place(Vector3(0, 0, 3))
	h.position = h.mover.pos
	var d := lv._spawn("grunt", Vector3(0.6, 0, 4.0), "film", false)
	d.stand_guard()
	d.facing = 0.6
	await t._frames(3)
	h._begin_takedown({"d": d, "drop": false, "beside": true, "leaves": false})
	await t._frames(10)
	main.toggle_pause()
	await t._frames(3)
	main.last_light()
	await t._frames(20)
	t._check(h.position.distance_to(lv.checkpoint) < 1.5 and h.takedown.is_empty() and not d.dead and not d.seized, "a restart in the middle of a takedown lets the guard go")


func _lessons() -> void:
	var c: SliceCoach = main.hud.coach
	c._walked = 0.0
	SliceCoach.learned.clear()
	main.hud.story_box.modulate.a = 0.0
	if main.hud._story_tw:
		main.hud._story_tw.kill()
	lv.demons.map(func(d): d.queue_free())
	lv.demons.clear()
	for i in 90:
		await t._frames(1)
	t._check(c.shown == "move", "first he learns to walk (%s; %s, %.1f, %.1f, %.1f)" % [c.shown, c.visible, main.hud._say_t, main.hud.story_box.modulate.a, c._idle_t])
	Input.action_press("s_up")
	for i in 90:
		await t._frames(1)
	Input.action_release("s_up")
	t._check(SliceCoach.learned.has("move"), "walking is learned by walking")
	for i in 130:
		await t._frames(1)
	t._check(c.shown == "jump", "then to jump (%s; %s, %.1f, %.1f)" % [c.shown, c.visible, main.hud._say_t, main.hud.story_box.modulate.a])
	h.hp = 20.0
	for i in 60:
		await t._frames(1)
	t._check(c.shown == "heal", "but a wound comes first (%s)" % c.shown)
	h.use_salve()
	await t._frames(3)
	t._check(SliceCoach.learned.has("heal"), "the salve is learned")


func _places() -> void:
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()
	h.hp = 40.0
	lv.start_play("vikata")
	await t._frames(3)
	t._check(h.position.z > 86.0 and lv.checkpoint.z > 86.0, "one can start before Vikata (%s)" % h.position)
	lv.back_to_light()
	await t._frames(3)
	t._check(h.hp == h.max_hp and h.deaths == 0, "back to the last lamp, and it is no fall")


## A card that tells how a step ended must not come once the next step has begun.
func _old_news() -> void:
	var hud: SliceHud = main.hud
	var was := [hud._notes, hud._note_now]
	hud._notes = [["", "The oil is safe", "", 5.0, "thief", false], ["New medicine", "Salve", "", 5.0, "", false]]
	hud._note_now = []
	hud.next_step()
	t._check(hud._notes.size() == 1 and hud._notes[0][1] == "Salve", "old news is dropped when the next step begins, other cards stay")
	hud._notes = [["", "The Oil Thief", "", 3.0, "thief", true], ["", "The harvest lamp", "", 3.0, "lamp", true]]
	hud.step_over("thief")
	t._check(hud._notes.size() == 1 and hud._notes[0][4] == "lamp", "the card that opened a step is dropped when that step is over")
	var up := ["", "The Oil Thief", "", 3.0, "thief", true]
	hud._again = up
	hud._notes = [up, ["", "The harvest lamp", "", 3.0, "lamp", true]]
	var foe: SliceDemon = null
	for d in main.level.demons:
		if not d.dead and not d.look.has("friend"):
			foe = d
			break
	t._check(foe != null, "there is a rakshasa to try it with")
	if foe:
		var had := [foe.state, foe.position, foe.lost, foe.visible]
		foe.visible = true
		foe.state = "chase"
		foe.lost = 0.0
		foe.position = main.level.hero.position + Vector3(4, 0, 0)
		t._check(hud._chased(), "somebody is after him")
		hud._tick_top(0.0)
		t._check(not hud._notes.has(up), "a card that was interrupted does not come back into a fight")
		foe.state = had[0]
		foe.position = had[1]
		foe.lost = had[2]
		foe.visible = had[3]
	hud._again = []
	hud._notes = was[0]
	hud._note_now = was[1]


## F9: a picture note at once. The game does not stop and nothing reaches Angada.
func _picture_key() -> void:
	var before := SliceNotes.count()
	var hp := h.hp
	var ev := InputEventKey.new()
	ev.keycode = KEY_F9
	ev.pressed = true
	Input.parse_input_event(ev)
	await t._frames(8)
	var id: String = main.notes.last_snap
	var path := SliceNotes.folder().path_join(id + ".json")
	t._check(id != "" and FileAccess.file_exists(path) and SliceNotes.count() == before + 1, "F9 keeps a note at once (%s)" % id)
	t._check(not main.notes.open and not t.get_tree().paused and h.hp == hp, "and the game goes on")
	if id != "":
		var note: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
		t._check(note.get("words", "x") == "" and note.get("level", "") == lv.plan.id, "it holds the place and no words")
		DirAccess.remove_absolute(path)
