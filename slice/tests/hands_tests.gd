extends "res://slice/tests/editor_tests.gd"
## Level builder 3, worked with mouse and keys (part=hands): Generate, many at once, the right button's menu, handles,
## the growing land, Smooth, the strength of rakshasas, search, and undo that lasts until tomorrow.


func run(from: Node, _lv: SliceLevel) -> void:
	t = from
	main = from.main
	SlicePlan.dir = "user://hands_levels/"
	_wipe(SlicePlan.dir)
	SliceDesk.by_itself = true
	SliceDesk.fresh()
	main.level.plan = SliceDesk.plan()
	ed = SliceEditor.new()
	main.menu.close()
	main.add_child(ed)
	await t._frames(3)
	ed.panel.close_page()
	ed.build()
	await t._frames(3)
	await _generate()
	await _many()
	await _menu()
	await _handles()
	await _edge()
	_smooth()
	_strength()
	_tree()
	_tomorrow()
	SliceDesk.by_itself = false
	SliceDesk.close()
	_wipe(SlicePlan.dir)
	t._done()


func _pull(a: Vector2, b: Vector2, more := {}) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = a
	ev.ctrl_pressed = more.get("ctrl", false)
	ed._unhandled_input(ev)
	for i in 4:
		var mo := InputEventMouseMotion.new()
		mo.position = a.lerp(b, (i + 1) / 4.0)
		mo.shift_pressed = more.get("shift", false)
		ed._unhandled_input(mo)
	ev = ev.duplicate()
	ev.pressed = false
	ev.position = b
	ed._unhandled_input(ev)
	await t._frames(1)


func _ctrl(p: Vector2) -> void:
	await _pull(p, p, {"ctrl": true})


func _thing(key: String) -> SliceThings.Thing:
	for q in ed.things:
		if q.key == key:
			return q
	return null


func _generate() -> void:
	var was := ed.lv.world.height(-14, 30)
	var land := ed.lv
	ed.take("shape:raise")
	await _pull(_screen(Vector2(-17, 30)), _screen(Vector2(-11, 30)))
	ed.take("")
	SliceThings.add(ed.d, "building:hut", Vector2(10, 30))
	ed.done("")
	await t._frames(90)
	t._check(ed.lv.world.height(-14, 30) == was and ed.lv == land, "nothing is made while one works")
	t._check(ed.waiting.count == 2 and ed.panel._make.text == "Generate (2 changes)", "and the button says how much waits (%s)" % ed.panel._make.text)
	await _press(KEY_Z, true)
	t._check(ed.waiting.count == 1, "undoing one leaves one")
	await _press(KEY_Y, true)
	await _press(KEY_G)
	await t._frames(3)
	t._check(ed.lv.world.height(-14, 30) > was + 0.5 and ed.waiting.count == 0 and ed.panel._make.disabled, "G makes it all")
	SliceThings.add(ed.d, "foe:warrior", Vector2(-9, 14)) # the first one brings a camp with him
	ed.done("")
	ed.build()
	SliceThings.add(ed.d, "foe:warrior", Vector2(-5, 14))
	ed.done("")
	t._check(ed.waiting.count == 0, "a rakshasa needs no new land")


func _many() -> void:
	for x in [-1]:
		SliceThings.add(ed.d, "foe:warrior", Vector2(x, 14))
	SliceThings.add(ed.d, "foe:archer", Vector2(4, 14))
	ed.done("")
	ed.focus = Vector2(-2, 14)
	await t._frames(20)
	var guards := ed.things.filter(func(q): return "/guards/" in q.key)
	t._check(guards.size() == 4 and guards.all(func(q): return q.owner == guards[0].owner), "four of them stand in one camp")
	ed.let_go()
	await _click(_screen(guards[0].at()))
	await _ctrl(_screen(guards[1].at()))
	t._check(ed.picked.size() == 2, "Ctrl and a click adds one (%d)" % ed.picked.size())
	await _ctrl(_screen(guards[1].at()))
	t._check(ed.picked.size() == 1, "and takes it out again")
	ed.let_go()
	t._check(not ed.panel._side_box.visible, "the right side is closed while nothing is chosen")
	var r := Rect2(_screen(guards[0].at()), Vector2.ZERO)
	for q in guards:
		r = r.expand(_screen(q.at()))
	r = r.grow(40)
	var camp := _thing(guards[0].owner)
	await _pull(r.position, r.end)
	t._check(guards.all(func(q): return ed.picked.any(func(p): return p.key == q.key)), "a box chooses them all (%d)" % ed.picked.size())
	t._check(ed.panel._side_box.visible, "and the right side opens")
	# one setting for all
	ed.choose(_thing(guards[0].key))
	ed.pick(guards.map(func(q): return q.key))
	_on_page("Hard")
	var list: Array = ed.d.camps[0].guards
	t._check(ed.picked.size() == 4 and list.all(func(g): return g.has("health") and g.health > 1.0), "one click makes all four hard, and they stay chosen %s" % str(list[0]))
	await _press(KEY_Z, true)
	t._check(ed.d.camps[0].guards.all(func(g): return not g.has("health")), "one Ctrl Z takes it back")
	# moved together
	ed.choose(_thing(guards[0].key))
	ed.pick(guards.map(func(q): return q.key))
	var was: Array = ed.picked.map(func(q): return q.at())
	await _pull(_screen(ed.grips.middle()), _screen(ed.grips.middle() + Vector2(3, 4)))
	var by: Vector2 = ed.picked[0].at() - was[0]
	t._check(by.distance_to(Vector2(3, 4)) < 1.2 and range(4).all(func(i): return (ed.picked[i].at() - was[i]).distance_to(by) < 0.2), "all move by the same way %s" % by)
	var n: int = ed.d.camps[0].guards.size()
	await _press(KEY_D, true)
	t._check(ed.d.camps[0].guards.size() == n + 4, "Ctrl D copies all of them")
	await _press(KEY_Z, true)
	ed.choose(_thing(guards[1].key))
	ed.pick([guards[1].key, guards[2].key])
	await _press(KEY_DELETE)
	t._check(ed.d.camps[0].guards.size() == n - 2 and ed.d.camps[0].guards.any(func(g): return g.kind == "archer"), "Delete takes exactly the chosen ones away")
	await _press(KEY_Z, true)
	t._check(camp != null and ed.d.camps[0].guards.size() == n, "and they come back")


func _menu() -> void:
	ed.let_go()
	var g := _thing("camps/0/guards/0")
	await _click(_screen(g.at()), {"button": MOUSE_BUTTON_RIGHT})
	t._check(ed.panel._menu != null and ed.panel._menu.item_count >= 6, "a right click opens the menu")
	if ed.panel._menu == null:
		return
	t._check("(3)" in ed.panel._menu.get_item_text(0), "it says how many of the kind there are (%s)" % ed.panel._menu.get_item_text(0))
	ed.panel._menu.index_pressed.emit(0)
	t._check(ed.picked.size() == 3 and ed.picked.all(func(q): return q.item.kind == "warrior"), "and chooses the three warriors, not the archer")
	ed.panel._menu.hide()
	await t._frames(2)


func _handles() -> void:
	ed.done("buildings/0")
	ed.focus = ed.chosen.at()
	await t._frames(30)
	var g := ed.grips
	var m := g.middle()
	var r := g.reach()
	await _pull(_screen(m + Vector2(r * 0.9, 0)), _screen(m + Vector2(r * 0.9 + 5, 4)))
	var to := ed.chosen.at()
	t._check(absf(to.x - m.x - 5.0) < 1.3 and absf(to.y - m.y) < 0.15, "the arrow moves one way only %s" % (to - m))
	m = g.middle()
	await _pull(_screen(m), _screen(m + Vector2(1.7, 2.4)), {"shift": true})
	to = ed.chosen.at()
	t._check(to == to.round() and to != m, "with Shift by whole metres %s" % to)
	m = g.middle()
	var a := SliceGrips.turn_of(ed.chosen)
	await _pull(_screen(m + Vector2(r, 0).rotated(-0.35)), _screen(m + Vector2(r, 0).rotated(-0.35 - 0.8)), {"shift": true})
	var by := absf(angle_difference(a, SliceGrips.turn_of(ed.chosen)))
	t._check(absf(by - PI / 4.0) < 0.02, "the ring turns, with Shift by 15 degrees at a time (%.0f)" % rad_to_deg(by))
	SliceThings.add(ed.d, "hill", Vector2(-20, 44))
	ed.done("hills/%d" % (ed.d.hills.size() - 1))
	ed.focus = ed.chosen.at()
	await t._frames(30)
	m = g.middle()
	r = g.reach()
	var s := SliceGrips.size_of(ed.chosen)
	var big: float = s.of[s.at]
	var knob := m + Vector2(-0.75, -0.75) * r * 1.35
	await _pull(_screen(knob), _screen(m + (knob - m) * 1.5))
	t._check(s.of[s.at] > big * 1.2 or s.of[s.at] == s.hi, "the green knob makes it bigger (%.1f, %.1f)" % [big, s.of[s.at]])


func _edge() -> void:
	var half: float = ed.d.land.half[0]
	var p := Vector2(ed.d.land.middle[0] + half + 4.0, 30)
	ed.take("jot")
	ed.place(p)
	t._check(ed.d.land.half[0] > half and ed.past_edge(p) < 0.0 and ed.d.jots.size() == 1, "past the edge the land grows (%.0f, now %.0f)" % [half, ed.d.land.half[0]])
	var land: Dictionary = ed.d.land.duplicate(true)
	ed.take("jot")
	ed.place(Vector2(500, 30))
	t._check(ed.d.jots.size() == 1 and ed.d.land == land, "but not without end")
	ed.take("")


func _smooth() -> void:
	ed.d.shape = [{"do": "raise", "wide": 4, "high": 5, "way": [[-20, 20], [-20, 34]]}]
	ed.build()
	var steep := func() -> float:
		var out := 0.0
		for i in 40:
			var x := -28.0 + i * 0.4
			out = maxf(out, absf(ed.lv.world.height(x + 0.4, 27) - ed.lv.world.height(x, 27)) / 0.4)
		return out
	var was: float = steep.call()
	ed.d.shape.append({"do": "smooth", "wide": 9, "high": 1.0, "way": [[-20, 18], [-20, 36]]})
	ed.build()
	t._check(steep.call() < was * 0.75, "Smooth makes the slope gentler (%.2f, then %.2f)" % [was, steep.call()])
	ed.d.shape.clear()
	ed.done("")


func _strength() -> void:
	ed.choose(_thing("camps/0/guards/0"))
	_on_page("Very hard")
	var g: Dictionary = ed.d.camps[0].guards[0]
	ed.build()
	ed.d.might = {"health": 2.0}
	ed.build()
	var of := ed.lv.demons.filter(func(q): return q.kind == "warrior")
	if of.is_empty(): # in the builder they are figures: ask the rule itself
		var d := SliceDemon.new()
		d.kind = "warrior"
		d.max_hp = 100.0
		d.dmg = 10.0
		d.speed = 3.0
		ed.lv.fit(d, g)
		t._check(is_equal_approx(d.max_hp, 100.0 * g.health) and is_equal_approx(d.dmg, 10.0 * g.damage) and d.hp == d.max_hp, "very hard is more life and harder blows %s" % str(g))
		d.free()
	ed.d.might = {}
	ed.look_at_sky(false)
	t._check(ed.panel._side_box.visible and ed.panel._side.get_child_count() > 8, "the level's own page opens from its name")
	ed.let_go()


func _tree() -> void:
	var there := {}
	for b in SliceThings.TREE:
		for q in b[1]:
			there[q] = true
	t._check(SliceThings.TREE.size() == 6 and SliceThings.TOOLS.all(func(q): return there.has(q[0])) and there.size() == SliceThings.TOOLS.size(), "every group hangs in the tree once")
	ed.panel._search.text = "archer"
	ed.panel._look_for("archer")
	var got := ed.panel._found.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion())
	t._check(got.size() >= 1 and got[0].text == "Archer" and not ed.panel._tree.visible, "the search finds the archer")
	got[0].pressed.emit()
	t._check(ed.tool == "foe:archer", "and puts it in the hand")
	ed.take("")
	ed.panel._look_for("")
	t._check(ed.panel._tree.visible and SliceDesk.recent.size() > 0, "then the tree is back, with what was used last")


func _tomorrow() -> void:
	ed.d.name = "Long Memory"
	ed.done("")
	t._check(ed.save(), "saved")
	ed.d.jots[0].says = "Second thoughts"
	ed.done("")
	SliceDesk.keep()
	var n := SliceDesk.steps.size()
	var at := SliceDesk.at
	var before := SliceDesk.steps[at - 1]
	ed.panel.history()
	var lines := []
	for b in ed.panel.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and ("Added" in b.text or "Changed" in b.text or "Moved" in b.text):
			lines.append(b.text)
	t._check(lines.size() > 6, "the history is told in words: %s" % " | ".join(lines.slice(0, 12)))
	ed.panel.close_page()
	var id := SliceDesk.id
	SliceDesk.close()
	SliceDesk.open(id)
	t._check(SliceDesk.steps.size() == n and SliceDesk.at == at, "opened again, all %d steps are still there" % n)
	t._check(SliceDesk.undo() and SliceDesk.steps[SliceDesk.at] == before, "and Ctrl Z works as if it had never been closed")
	SliceDesk.go_to(0)
	t._check(SliceDesk.at == 0 and SliceDesk.steps.size() == n, "the history goes straight to the beginning, and nothing is lost")
	SliceDesk.go_to(n - 1)
