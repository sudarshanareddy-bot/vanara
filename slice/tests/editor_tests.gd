extends RefCounted
## The level editor, worked with mouse and keys the way a person does
## (part=editor). Its levels are kept apart from the player's own.

const DIR := "user://test_levels/"
var t: Node
var main: Node
var ed: SliceEditor


func run(from: Node, _lv: SliceLevel) -> void:
	t = from
	main = from.main
	SlicePlan.dir = DIR
	_wipe(DIR)
	_files()
	SliceDesk.fresh()
	main.level.plan = SliceDesk.plan()
	ed = SliceEditor.new()
	main.menu.close()
	main.add_child(ed)
	await t._frames(3)
	ed.build()
	await t._frames(3)
	await _mouse_work()
	await _every_tool()
	await _keys()
	await _sky()
	await _saving()
	_copies()
	SliceDesk.close()
	_wipe(DIR)


func _wipe(dir: String) -> void:
	if DirAccess.dir_exists_absolute(dir):
		for q in DirAccess.get_directories_at(dir):
			_wipe(dir + q + "/")
		for f in DirAccess.get_files_at(dir):
			DirAccess.remove_absolute(dir + f)
		DirAccess.remove_absolute(dir)


## Reading and writing a level changes nothing in it.
func _files() -> void:
	for id in ["prologue", "mango_groves"]:
		var d := SliceDesk.full(SlicePlan.open(id).d)
		var again := SliceDesk.full(JSON.parse_string(SliceDesk.write(d)))
		t._check(SliceDesk.write(again) == SliceDesk.write(d), "%s reads as it was written" % id)
		var before := SliceDesk.write(d)
		var all := SliceThings.things(d)
		t._check(SliceDesk.write(d) == before, "%s: looking changes nothing" % id)
		var keys := {}
		for q in all:
			keys[q.key] = true
		t._check(keys.size() == all.size() and all.size() > 60, "%s: every one of its %d things can be told apart" % [id, all.size()])
	t._check(not SlicePlan.open("nothing_like_it").trouble.is_empty(), "a missing level says so")
	DirAccess.make_dir_recursive_absolute(DIR)
	var f := FileAccess.open(DIR + "my_torn.json", FileAccess.WRITE)
	f.store_string("{\"name\": \"Torn\",\n\"trail\": [[0, 1,\n")
	f.close()
	var torn := SlicePlan.open("my_torn")
	t._check("cannot be read" in torn.trouble, "a torn file is told in words: " + torn.trouble)


func _screen(at: Vector2) -> Vector2:
	return ed._on_board(at)


func _click(p: Vector2, more := {}) -> void:
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = more.get("button", MOUSE_BUTTON_LEFT)
		ev.position = p
		ev.pressed = down
		ev.shift_pressed = more.get("shift", false)
		ed._unhandled_input(ev)
		await t._frames(1)


func _press(k: Key, ctrl := false) -> void:
	var ev := InputEventKey.new()
	ev.keycode = k
	ev.pressed = true
	ev.ctrl_pressed = ctrl
	ed._unhandled_input(ev)
	await t._frames(1)


## The land is only made when it is asked for: G.
func _rest() -> void:
	ed._end_path()
	await _press(KEY_G)
	await t._frames(2)


func _mouse_work() -> void:
	var hit := ed.land_under(_screen(Vector2(3, 20)))
	t._check(hit.distance_to(Vector2(3, 20)) < 1.0, "a click finds its place in the land (%.2f m off)" % hit.distance_to(Vector2(3, 20)))
	var hills: int = ed.d.hills.size()
	ed.take("hill")
	await _click(_screen(Vector2(-12, 10)))
	t._check(ed.d.hills.size() == hills + 1 and ed.chosen.key == "hills/%d" % hills, "a click puts down a hill, and it is chosen")
	t._check(ed.tool == "", "one hill at a time")
	var was := ed.lv.world.height(-12, 10)
	var began := Time.get_ticks_msec()
	await _rest()
	print("    the land was built again in %d ms" % (Time.get_ticks_msec() - began))
	t._check(ed.lv.world.height(-12, 10) > was + 2.0, "and the land rises there")
	# dragging
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = _screen(ed.chosen.at())
	ed._unhandled_input(ev)
	var mo := InputEventMouseMotion.new()
	mo.position = ed.cam.unproject_position(Vector3(-14, was + 0.4, 16)) + _screen(ed.chosen.at()) - ed.cam.unproject_position(Vector3(ed.chosen.at().x, was + 0.4, ed.chosen.at().y))
	ed._unhandled_input(mo)
	ev = ev.duplicate()
	ev.pressed = false
	ed._unhandled_input(ev)
	t._check(ed.chosen.at().distance_to(Vector2(-14, 16)) < 1.5, "it can be dragged (%s)" % ed.chosen.at())
	await _rest()
	await _press(KEY_Z, true)
	t._check(Vector2(ed.d.hills[-1][0], ed.d.hills[-1][1]).distance_to(Vector2(-12, 10)) < 1.0, "Ctrl Z puts it back")
	await _press(KEY_Z, true)
	t._check(ed.d.hills.size() == hills, "and once more takes it away")
	await _press(KEY_Y, true)
	await _press(KEY_Y, true)
	t._check(ed.d.hills.size() == hills + 1 and Vector2(ed.d.hills[-1][0], ed.d.hills[-1][1]).distance_to(Vector2(-14, 16)) < 1.5, "Ctrl Y does both again")
	# a road and a river, click by click
	ed.take("line:path")
	for q in [Vector2(-12, 40), Vector2(0, 46), Vector2(12, 40)]:
		await _click(_screen(q))
	await _press(KEY_Z, true)
	t._check(ed.d.lines.size() == 1 and ed.d.lines[0].way.size() == 2, "Ctrl Z takes the last point away")
	await _click(_screen(Vector2(12, 40)))
	await _press(KEY_ESCAPE)
	await _rest()
	t._check(ed.tool == "" and ed.d.lines[0].way.size() == 3 and ed.lv.shape_dist(Vector2(0, 45.5)) < 0.0 and ed.lv.shape_dist(Vector2(6, 45)) < 0.6, "three clicks and Esc make a road with a bend")
	ed.choose(ed.things.filter(func(q): return q.key == "lines/0/1")[0])
	var plus: SliceThings.Thing = ed.things.filter(func(q): return q.key == "lines/0/plus/0")[0]
	await _click(_screen(plus.at()))
	t._check(ed.d.lines[0].way.size() == 4 and ed.chosen and ed.chosen.key == "lines/0/1", "a + becomes a point")
	await _press(KEY_DELETE)
	t._check(ed.d.lines[0].way.size() == 3, "and Delete takes it away")
	await _press(KEY_DELETE)
	ed.d.lines.clear()
	ed.done("")
	await _rest()
	# a path, click by click
	var trail: int = ed.d.trail.size()
	ed.take("path")
	for q in [Vector2(0, 28), Vector2(10, 40), Vector2(4, 52)]:
		await _click(_screen(q))
	await _press(KEY_ESCAPE)
	t._check(ed.d.trail.size() == trail + 2 and ed.tool == "", "three clicks and Esc make a path of two parts (%d)" % (ed.d.trail.size() - trail))
	await _rest()
	t._check(ed.lv.shape_dist(Vector2(7, 46)) < 0.0, "and the way lies there")


## Whatever is on the left can be placed, built, copied, taken away, and brought back.
func _every_tool() -> void:
	ed.chosen = null
	var n := 0
	for g in SliceThings.TOOLS:
		for q in g[1]:
			if q[0] in ["path", "finish"] or q[0].begins_with("line:") or q[0].begins_with("sea:"):
				continue
			var before := SliceDesk.write(ed.d)
			var at := Vector2(-20 + (n * 13) % 40, 8 + (n * 7) % 44)
			n += 1
			var key := SliceThings.add(ed.d, q[0], at, "")
			ed.done(key)
			var ok := ed.chosen != null and ed.chosen.key == key and ed.chosen.at().distance_to(at) < (0.2 if q[0] != "step:sneak" else 12.1)
			if ok:
				for p in ed.chosen.props:
					if p.type == "more":
						var part := SliceThings.add_to(ed.d, ed.chosen, p.what)
						ed.done(part)
						if ed.chosen == null:
							ok = false
							print("    no ", part, " after ", p.says)
						ed.refresh(key)
			if not ok:
				print("    ", key, " ", ed.chosen.key if ed.chosen else "none", " ", ed.chosen.at() if ed.chosen else "", " ", at)
			t._check(ok, "%s can be placed and changed" % q[1])
			if ed.chosen and ed.chosen.list != null:
				ed.twice()
				if ed.chosen:
					SliceThings.remove(ed.d, ed.chosen)
				ed.refresh(key)
				SliceThings.remove(ed.d, ed.chosen)
				ed.done("")
				if q[0] != "camp" and not q[0].begins_with("foe"):
					t._check(SliceDesk.write(ed.d) == before, "%s taken away leaves nothing behind" % q[1])
	# all at once, and built
	n = 0
	for g in SliceThings.TOOLS:
		for q in g[1]:
			if not q[0] in ["path", "finish"] and not q[0].begins_with("line:"):
				SliceThings.add(ed.d, q[0], Vector2(-24 + (n * 11) % 48, 4 + (n * 17) % 60))
				n += 1
	ed.done("")
	var began := Time.get_ticks_msec()
	ed.build()
	await t._frames(3)
	print("    a full level is built in %d ms" % (Time.get_ticks_msec() - began))
	t._check(ed.lv.missions.size() == ed.d.tasks.size() and ed.lv.missions.size() >= 8, "a level with one of everything is built")
	var words := ed.check()
	t._check(words is Array, "and read through: %d remarks" % words.size())


func _keys() -> void:
	ed.refresh("buildings/0")
	var turn: float = ed.chosen.turn[0][3]
	await _press(KEY_R)
	t._check(absf(ed.chosen.turn[0][3] - turn) > 0.2, "R turns a building")
	var n: int = ed.d.buildings.size()
	await _press(KEY_D, true)
	t._check(ed.d.buildings.size() == n + 1, "Ctrl D makes another")
	await _press(KEY_DELETE)
	t._check(ed.d.buildings.size() == n, "Delete takes it away")
	ed.panel.checks()
	t._check(ed.panel.page == "checks", "the friend's remarks open")
	await _press(KEY_ESCAPE)
	t._check(ed.panel.page == "", "Esc closes them")
	ed.panel.history()
	ed.panel.help()
	ed.panel.close_page()
	await _rest()


func _saving() -> void:
	ed.choose(null)
	ed.d.name = "The Test, a Level!"
	ed.touched(false)
	t._check(ed.save() and SliceDesk.id == "my_the_test_a_level", "the first save gives it a name on disk (%s)" % SliceDesk.id)
	t._check(not SliceDesk.changed() and SliceDesk.past().size() == 1, "nothing is left unsaved, and from the first save on there is a second copy")
	ed.d.trees.clear()
	ed.touched()
	t._check(ed.save() and SliceDesk.past().size() == 1, "a second save keeps the copy before it")
	t._check(SliceDesk.bring_back(SliceDesk.past()[0]) and not SliceDesk.now().trees.is_empty(), "and that copy can be brought back")
	var id := SliceDesk.id
	# the power fails with a change on the desk
	SliceDesk.on = false
	SliceDesk.open(id)
	t._check(SliceDesk.steps.size() == 2 and not SliceDesk.now().trees.is_empty() and SliceDesk.news != "", "what was not saved is there after a crash")
	SliceDesk.close()
	SliceDesk.open(id)
	t._check(SliceDesk.steps.size() == 1 and SliceDesk.now().trees.is_empty(), "leaving without saving forgets it")
	t._check(id in SlicePlan.list() and SlicePlan.open(id).mine, "the menu finds the level")
	_damage(id)


## What happened to a level on 27 December: its text in memory, and then its file, held nothing but its name.
func _damage(id: String) -> void:
	var path := SlicePlan.dir + id + ".json"
	var put := func(text: String) -> void:
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_string(text)
		f.close()
	var d := SliceDesk.now()
	d.intro = "Still here"
	SliceDesk.remember(d)
	SliceDesk.steps[SliceDesk.at] = id
	t._check(SliceDesk.changed() and SliceDesk.keep() and SlicePlan.open(id).d.intro == "Still here", "damaged text in memory is never saved: the second copy is")
	SliceDesk.steps[SliceDesk.at] = id
	SliceDesk._spare = PackedByteArray()
	t._check(SliceDesk.keep() and SliceDesk.whole(FileAccess.get_file_as_string(path)), "with both damaged, the file is still a whole level")
	var good := FileAccess.get_file_as_string(path)
	SliceDesk._laid_at = -1000
	SliceDesk._lay_aside()
	var kept := SliceDesk.past().size()
	var same := func(a: String, b: String) -> bool: # the order of the lines may differ
		return SliceDesk.full(JSON.parse_string(a)).hash() == SliceDesk.full(JSON.parse_string(b)).hash() or JSON.stringify(SliceDesk.full(JSON.parse_string(a)), "", true) == JSON.stringify(SliceDesk.full(JSON.parse_string(b)), "", true)
	SliceDesk.close()
	put.call(id)
	SliceDesk.open(id)
	t._check(same.call(SliceDesk.steps[0], good) and SliceDesk.news != "", "a damaged file: the newest whole copy opens, and the builder says so")
	t._check(FileAccess.get_file_as_string(path) == id, "and the file itself is left alone until something is saved")
	t._check(SliceDesk.keep() and same.call(FileAccess.get_file_as_string(path), good) and SliceDesk.past().size() == kept, "saving mends it, and the damaged one pushes no good copy out")
	put.call("")
	SliceDesk.open(id)
	t._check(same.call(SliceDesk.steps[0], good), "an empty file is met in the same way")
	SliceDesk.keep()
	var bad := 0
	for l in SlicePlan.list(): # everything the builder writes must count as whole, or it could not be saved
		if l != "my_torn" and not SliceDesk.whole(SliceDesk.write(SliceDesk.full(SlicePlan.open(l).d))):
			bad += 1
	t._check(bad == 0 and SliceDesk.whole(SliceDesk.write(SlicePlan.FIRST.merged({"name": "x"}, true))) and not SliceDesk.whole(id) and not SliceDesk.whole("{}"), "whole levels are told from remains (%d wrong)" % bad)
	SliceDesk.close()
	put.call(id)
	var hist := SlicePlan.dir + "history/" + id
	DirAccess.rename_absolute(hist, hist + " away")
	SliceDesk.open(id)
	t._check(SliceDesk.id == "" and SliceDesk.news != "" and SliceDesk.keep() and FileAccess.get_file_as_string(path) == id, "damaged and no older copy: a new level is begun, the damaged file stays")
	DirAccess.rename_absolute(hist + " away", hist)
	SliceDesk.close()
	put.call(good)
	SliceDesk.open(id)
	SliceDesk.close()
	SliceDesk.open(id)


func _copies() -> void:
	SliceDesk.open("prologue")
	t._check(SliceDesk.id == "" and SliceDesk.now().tasks[0] is Dictionary, "a level of the game is opened as a copy, its missions written out")
	SliceDesk.save()
	t._check(SliceDesk.id == "my_fire_in_the_sacred_grove" and SlicePlan.open("prologue").title == "Fire in the Sacred Grove", "saved beside it (%s), the game's own untouched" % SliceDesk.id)


func _on_page(says: String) -> void:
	for b in ed.panel._side.find_children("*", "Button", true, false):
		if b.text == says:
			b.pressed.emit()
			return
	t._check(false, "there is a button \"%s\"" % says)


## The hour and the weather, on the page of the level itself.
func _sky() -> void:
	ed.choose(null)
	var had: int = ed.d.sky.changes.size()
	ed.look_at_sky(true)
	_on_page("Monsoon storm")
	t._check(ed.d.sky.weather == "monsoon" and ed.lv.weather.now.rain > 0.9, "a ready-made sky is seen at once")
	_on_page("Scorched land")
	await _rest()
	t._check(ed.lv.plan.realm.dead > 0.7 and ed.lv.weather.now.sun.b < ed.lv.weather.now.sun.r * 0.8, "the withered land too")
	var words := SliceHandOver.summary(ed, {})
	t._check("Withered" in words and "dusk" in words, "and it is in the summary for Claude")
	_on_page("Back to normal")
	await _rest()
	t._check(ed.d.sky.own.is_empty() and ed.lv.plan.realm.dead == 0.0 and ed.lv.weather.time == "day", "and back to normal")
	_on_page("The sky changes")
	t._check(ed.d.sky.changes.size() == had + 1 and ed.d.sky.changes.back().weather == "rain", "the sky can change along the way")
	_on_page("See it")
	t._check(ed.lv.weather.weather == "rain", "and be seen in the editor")
	_on_page("Back to daylight")
	t._check(ed.lv.weather.weather == "clear", "and daylight comes back")
	_on_page("Take this change away")
	t._check(ed.d.sky.changes.size() == had, "and the change can be taken away")
	await t._frames(1)
