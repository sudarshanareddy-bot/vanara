extends RefCounted
## One's own version of a level of the game (part=copy level=<id>, with the word own): a copy is opened in the level builder and read through as
## the careful friend does; with "use" also taken into the game and out again, and what is refused.

var t: Node
var main: Node


func run(tests: Node, lv: SliceLevel) -> void:
	t = tests
	main = t.main
	var id := lv.plan.id
	SlicePlan.dir = "user://own_test_levels/"
	SliceDesk.by_itself = false
	SliceDesk.open(id)
	lv.plan = SliceDesk.plan()
	main.menu.close()
	var ed := SliceEditor.new()
	main.add_child(ed)
	await t._frames(3)
	ed.panel.close_page()
	ed.build()
	await t._frames(3)
	var bad := ed.check().filter(func(q): return q.bad)
	t._check(bad.is_empty(), "%s: a copy can be made and finished (%s)" % [id, "; ".join(bad.map(func(q): return q.says).slice(0, 4))])
	if "own" in OS.get_cmdline_user_args():
		await _use(id, ed)
	SliceDesk.close()


func _page_button(ed: SliceEditor, says: String) -> Button:
	for b in ed.panel._over.find_children("*", "Button", true, false) if ed.panel._over else []:
		if b.text.strip_edges() == says:
			return b
	return null


func _shot(name_: String) -> void:
	if "shots" in OS.get_cmdline_user_args():
		main.get_viewport().disable_3d = false
		await t._frames(4)
		await RenderingServer.frame_post_draw
		main.get_viewport().get_texture().get_image().save_jpg("res://shots/slice/own_%s.jpg" % name_)
		main.get_viewport().disable_3d = true


func _use(id: String, ed: SliceEditor) -> void:
	for f in ["book.json", id + ".json"]:
		DirAccess.remove_absolute(SliceOwnLevels.DIR + f)
	SliceOwnLevels._book = {}
	var file := "res://slice/levels/%s.json" % id
	var was := FileAccess.get_md5(file)
	var first := SlicePlan.open(id)
	t._check(not first.own, "the game has its own level")
	SliceDesk.id = "my_own_test"
	ed.d.hills.append([ed.d.start[0] + 60.0, ed.d.start[1] - 60.0, 4.0, 3.0])
	ed.d.intro = "Changed by me"
	ed.done("")
	await ed.panel.into_game()
	t._check(ed.panel.page == "into_game" and _page_button(ed, "Play it first") != null, "not played yet: it says so (%s)" % ed.panel.page)
	await _shot("1_ask")
	_page_button(ed, "Use my version").pressed.emit()
	var p := SlicePlan.open(id)
	t._check(p.own and p.d.intro == "Changed by me" and p.id == id and p.title == first.title and p.d.chapter == first.d.chapter and not p.d.has("from"), "the journey opens his version, under the name of the level")
	t._check(p.d.tasks.size() == first.d.tasks.size() and p.d.story == first.d.story and p.d.get("extras", []).size() == first.d.get("extras", []).size(), "with all its steps, its story and its hand-made parts")
	t._check(not SlicePlan.open(id, true).own and SlicePlan.open(id, true).d.intro == first.d.intro and FileAccess.get_md5(file) == was, "the original is untouched")
	SliceOwnLevels._book = {}
	t._check(SlicePlan.open(id).own, "it holds after the game was closed")
	SliceOwnLevels.finished(SliceDesk.steps[SliceDesk.at])
	await ed.panel.into_game()
	t._check(_page_button(ed, "Play it first") == null and _page_button(ed, "Bring the original back") != null, "once played to the end it says so too")
	_page_button(ed, "Bring the original back").pressed.emit()
	t._check(not SlicePlan.open(id).own and SlicePlan.open(id).d.intro == first.d.intro, "and the original is back")
	var text: String = SliceDesk.steps[SliceDesk.at]
	SliceOwnLevels.use(id, text, "x")
	var f := FileAccess.open(SliceOwnLevels.DIR + id + ".json", FileAccess.WRITE)
	f.store_string(text.left(400))
	f.close()
	t._check(not SlicePlan.open(id).own and SlicePlan.open(id).trouble == "", "a torn copy is passed over, the original is played")
	main.menu.levels(main.menu.title)
	await t._frames(10)
	t._check(main.menu._root.find_children("*", "", true, false).any(func(r): return r is SliceRow and "Bring the original back" in r.words), "the list of levels has the way back")
	await _shot("2_list")
	SliceOwnLevels.back(id)
	main.menu.close()
	t._check(not SliceOwnLevels.use(id, text.left(300), "x"), "half a level is never taken")
	for m in ed.d.tasks: # a step nobody can reach
		m.entry = [9000.0, 0.0]
	ed.done("")
	await ed.panel.into_game()
	t._check(ed.panel.page == "checks" and not SliceOwnLevels.has(id), "what cannot be finished is refused, and why is shown")
	await _shot("3_refused")
	for g in ["book.json", id + ".json"]:
		DirAccess.remove_absolute(SliceOwnLevels.DIR + g)
