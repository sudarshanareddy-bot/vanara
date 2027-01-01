class_name SliceLevelPage
extends RefCounted
## The page "Levels" of the menu: a map of old India and Lanka (india.gd) that can
## be dragged and brought nearer. A chapter that is picked opens two leaves: on the
## left what the Ramayana tells of the place, on the right its levels and the one
## chosen: its place in the story, what he has done there, and one large button.
## A level is known by its name; several files may be played one after the other under it.
## Moving the map, or a click beside the signs, puts the leaves away. That button says what will happen: Play, Continue or Play
## again. Starting over is offered only in the level he is in the middle of.
## The chapters themselves are in slice/chapters.gd.

const LEAF := 452.0 ## how wide a leaf is
const RIM := 74.0 ## inside the stone frame
const SEEN := {"reached": 1, "freed": []} ## how the map looked the last time (save part "map")

var menu: SliceMenu
var map: SliceIndia
var chapter := -1 ## from 1
var chosen := "" ## the level the leaf tells about, by its name
var _tabs: Array[Tab] = []
var _about: VBoxContainer
var _list: VBoxContainer
var _tale: VBoxContainer
var _lore: VBoxContainer
var _leaves: Array[Control] = []
var _shown := true ## the leaves are open
var _slide: Tween
var _k := 0.0
var _pr: SliceProgress


## at: the chapter to open, from 1; -1 is the one where the story stands.
func build(menu_: SliceMenu, at := -1) -> void:
	menu = menu_
	_pr = menu.main.level.progress
	var here := _here()
	var stands := maxi(1, SliceChapters.of(here))
	if at < 0:
		at = stands
	else:
		here = ""
	at = clampi(at, 1, SliceChapters.ALL.size())
	var root := menu._root
	map = SliceIndia.new()
	map.reached = stands
	for i in SliceChapters.ALL.size():
		var made := _levels(i + 1).filter(func(l): return not l.parts.is_empty())
		map.done[i] = float(made.filter(_done).size()) / maxi(1, made.size())
		map.states.append(_levels(i + 1).map(_state))
		map.told.append(_levels(i + 1).map(_told))
		if _finished(i + 1):
			map.full[i + 1] = true
	var seen := SliceSave.part("map", SEEN)
	map.remember(mini(int(seen.reached), stands), seen.freed)
	if int(seen.reached) != stands or seen.freed != Array(map.done):
		seen.reached = stands
		seen.freed = Array(map.done)
		SliceSave.write_later()
	root.add_child(map)
	root.move_child(map, 1) # over the land, under the words at the foot
	map.picked.connect(func(n: int, i: int):
		_show(true)
		_open(n, "" if i < 0 else _levels(n)[i].name))
	map.roamed.connect(func(): _show(false))
	map.bare.connect(func(): _show(not _shown))
	var shade := Control.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.draw.connect(func():
		var c := Color(SliceUi.SHADE, 0.78)
		var n := Color(SliceUi.SHADE, 0.0)
		for q in [[shade.size.y - 150.0, shade.size.y, n, c]]:
			shade.draw_polygon(PackedVector2Array([Vector2(0, q[0]), Vector2(shade.size.x, q[0]), Vector2(shade.size.x, q[1]), Vector2(0, q[1])]), PackedColorArray([q[2], q[2], q[3], q[3]])))
	root.add_child(shade)
	root.move_child(shade, 2)
	var frame := SliceIndiaFrame.new()
	frame.share = float(map.done.reduce(func(a, b): return a + b, 0.0)) / map.done.size()
	root.add_child(frame)
	root.move_child(frame, 3)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	row.grow_horizontal = Control.GROW_DIRECTION_BOTH
	row.offset_bottom = -72.0
	root.add_child(row)
	for n in range(1, SliceChapters.ALL.size() + 1):
		var t := Tab.new()
		t.words = str(n)
		t.custom_minimum_size = Vector2(46, 44)
		t.full = map.full.has(n)
		row.add_child(t)
		t.focus_entered.connect(func():
			_show(true)
			_open(n))
		_tabs.append(t)
	menu._tabs = _tabs
	var wide := root.get_viewport_rect().size.x
	_lore = menu._sheet(RIM, RIM, wide - RIM - LEAF, RIM)
	_lore.add_theme_constant_override("separation", 2)
	_leaves.append(root.get_child(-1))
	var box := menu._sheet(wide - RIM - LEAF, RIM, RIM, RIM)
	_leaves.append(root.get_child(-1))
	box.add_theme_constant_override("separation", 10)
	for k in 3:
		var part := VBoxContainer.new()
		part.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		part.add_theme_constant_override("separation", [6, 0, 6][k])
		box.add_child(part)
	_about = box.get_child(0)
	_list = box.get_child(1)
	_tale = box.get_child(2)
	_open(at, _name_of(here))
	_place_leaves(0.0) # they come in when the map has come down
	_slide = root.create_tween()
	_slide.tween_method(_place_leaves, 0.0, 1.0, 0.5).set_delay(1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var ear := Ear.new()
	ear.page = self
	root.add_child(ear)


## k: 0 beside the screen, 1 open.
func _place_leaves(k: float) -> void:
	_k = k
	for i in _leaves.size():
		var off := (1.0 - k) * (LEAF + RIM + 20.0) * (-1.0 if i == 0 else 1.0)
		var wide: float = menu._root.size.x if menu._root.size.x > 10.0 else menu._root.get_viewport_rect().size.x
		_leaves[i].position.x = (RIM if i == 0 else wide - RIM - LEAF) + off
		_leaves[i].modulate.a = k


func _show(yes: bool) -> void:
	if yes == _shown:
		return
	_shown = yes
	map.free = not yes
	if _slide:
		_slide.kill()
	_slide = menu._root.create_tween()
	for l in _leaves:
		l.visible = true
	_slide.tween_method(_place_leaves, _k, 1.0 if yes else 0.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if yes:
		if _row(chosen):
			_row(chosen).grab_focus.call_deferred()
	else:
		var on := menu.get_viewport().gui_get_focus_owner()
		if on:
			on.release_focus()
		_slide.tween_callback(func():
			for l in _leaves:
				l.visible = false)


## The level he is in, or else the one the story comes to next.
func _here() -> String:
	if _pr.can_continue() and SliceCampaign.title(_pr.run().level) != "":
		return _pr.run().level
	return SliceCampaign.now()


func _levels(n: int) -> Array:
	return SliceChapters.ALL[n - 1].levels


## The name of the level a file belongs to.
func _name_of(id: String) -> String:
	var at := SliceChapters.find(id)
	return _levels(at.x)[at.y].name if at.x > 0 else ""


func _done(l: Dictionary) -> bool:
	return not l.parts.is_empty() and l.parts.all(func(id): return _pr.level_record(id).done > 0)


func _state(l: Dictionary) -> String:
	return "soon" if l.parts.is_empty() else "here" if l.parts.any(_going) else "done" if _done(l) else "next" if _here() in l.parts else ""


## Has the story come to this level, or has he been in it? Until then its name is kept from him.
func _told(l: Dictionary) -> bool:
	if l.parts.any(func(id): return _pr.level_record(id).done > 0) or l.parts.any(_going):
		return true
	var here := SliceChapters.find(_here())
	for n in range(1, here.x + 1):
		var k := _levels(n).find(l)
		if k >= 0:
			return n < here.x or k <= here.y
	return false


## All that can be played of it is done.
func _finished(n: int) -> bool:
	return _levels(n).filter(func(l): return not l.parts.is_empty()).all(_done)


## The file the large button opens: where he is, where the story stands, what is not done yet, or its beginning.
func _part(l: Dictionary) -> String:
	for id in l.parts:
		if _going(id):
			return id
	if not _done(l):
		for id in l.parts:
			if _pr.level_record(id).done == 0:
				return id
	return l.parts[0]


func _open(n: int, at := "") -> void:
	var mine := _levels(n)
	if n == chapter and (at == "" or at == chosen):
		return _row(chosen).grab_focus.call_deferred()
	chapter = n
	menu._tab = n - 1
	for k in _tabs.size():
		_tabs[k].on = k == n - 1
		_tabs[k].queue_redraw()
	map.show_chapter(n)
	var c: Dictionary = SliceChapters.ALL[n - 1]
	var made := mine.filter(func(l): return not l.parts.is_empty())
	_tell(c, n)
	_empty(_about)
	menu._writing(_about, SliceChapters.called(n) + ("   ·   all of it finished" if _finished(n) else ""), 19, SliceUi.INK_SOFT)
	if c.has("gift") and n <= map.reached:
		var where: String = ", at " + c.shrine[0] if c.has("shrine") else ""
		menu._writing(_about, "The gift of " + c.gift + where if c.has("god") else c.gift, 21, SliceUi.RED)
	_close_lines(_about)
	_empty(_list)
	for l in mine:
		var r := Row.new()
		r.id = l.name
		r.words = l.name if _told(l) else SliceChapters.HIDDEN
		r.state = _state(l)
		r.page = self
		r.custom_minimum_size.y = 40
		_list.add_child(r)
	if at == "" or _row(at) == null:
		at = made[0].name
		for l in made:
			if _state(l) in ["here", "next"]:
				at = l.name
	_row(at).grab_focus.call_deferred()
	choose(at)


## The left leaf: the place, and what the Ramayana tells of it.
func _tell(c: Dictionary, n: int) -> void:
	_empty(_lore)
	menu._writing(_lore, c.name if SliceChapters.known(n, map.reached) else SliceChapters.HIDDEN, 33, SliceUi.RED).add_theme_font_override("font", SliceUi.title_font())
	if n > map.reached: # what the books tell would give the story away
		menu._writing(_lore, "The story has not come here yet.", 20)
		return _close_lines(_lore)
	menu._writing(_lore, c.place, 19, SliceUi.INK_SOFT)
	menu._writing(_lore, c.tale, 20)
	for l in c.lore:
		var head := Control.new()
		head.custom_minimum_size.y = 30
		head.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head.draw.connect(func():
			var f := SliceUi.body_font()
			var w := f.get_string_size(l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 18.0
			head.draw_style_box(SliceUi.box(SliceLoreLeaf.TAG[l[0]], 5), Rect2(0, 4, w, 25))
			SliceUi.draw_line(head, Vector2(9, 17), l[0], f, 17, SliceUi.LEAF_LIT)
			SliceUi.draw_line(head, Vector2(w + 10, 17), l[1], f, 17, SliceUi.INK_SOFT))
		_lore.add_child(head)
		menu._writing(_lore, l[2], 19)
	menu._writing(_lore, "The place: " + c.sure, 17, SliceUi.INK_SOFT)
	_close_lines(_lore)


## Mukta stands tall: its lines are set closer, so that a chapter fits on the leaf.
func _close_lines(box: VBoxContainer) -> void:
	for l in box.get_children():
		if l is Label:
			l.add_theme_constant_override("line_spacing", -7)


func _empty(box: VBoxContainer) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()


func _row(id: String) -> Row:
	for r in _list.get_children():
		if r is Row and r.id == id:
			return r
	return null


## Is he in the middle of this one?
func _going(id: String) -> bool:
	return _pr.can_continue() and _pr.run().level == id


## What the large button of a level does.
func start(name_: String) -> void:
	var l := _level(name_)
	if l.parts.is_empty():
		return # not made yet
	var id := _part(l)
	if _going(id):
		menu.main.begin_from("continue")
	else:
		menu.anew("start", id)


func _level(name_: String) -> Dictionary:
	return _levels(chapter).filter(func(l): return l.name == name_)[0]


func choose(name_: String) -> void:
	chosen = name_
	for r in _list.get_children():
		r.queue_redraw()
	_empty(_tale)
	var l := _level(name_)
	map.level = _levels(chapter).find(l)
	if l.parts.is_empty():
		menu._writing(_tale, name_ if _told(l) else SliceChapters.HIDDEN, 32, SliceUi.RED).add_theme_font_override("font", SliceUi.title_font())
		menu._writing(_tale, "Still to come", 22)
		return
	var id := _part(l)
	var p := SlicePlan.open(id)
	var rec := _pr.level_record(id)
	var going := _going(id)
	var top := menu._writing(_tale, "", 19, SliceUi.INK_SOFT)
	var told := _told(l)
	menu._writing(_tale, p.title if told else SliceChapters.HIDDEN, 32, SliceUi.RED).add_theme_font_override("font", SliceUi.title_font())
	if told:
		menu._writing(_tale, p.d.intro, 21)
		menu._writing(_tale, "From " + p.d.source if p.d.source.begins_with("Valmiki") else "A story of our own, set in the Ramayana" if p.d.source.to_lower().begins_with("side story") else p.d.source, 17, SliceUi.INK_SOFT)
	var said := PackedStringArray()
	if going:
		var run := SliceSave.fit(_pr.run(), SliceProgress.RUN)
		said.append("You are at: %s   ·   %s played" % [run.place, SliceMenu.clock(run.time)])
	if rec.done > 0:
		said.append("Finished" + ("   ·   best time %s" % SliceMenu.clock(rec.best) if rec.best > 0.0 and l.parts.size() == 1 else ""))
	if said.is_empty():
		said.append("The story comes here next" if id == _here() else "Begun" if l.parts.any(func(x): return _pr.level_record(x).done > 0) else "Not played yet")
	top.text = said[0]
	if said.size() > 1:
		menu._writing(_tale, said[1], 19)
	_close_lines(_tale)
	var room := Control.new()
	room.custom_minimum_size = Vector2(330, SliceLeafButton.TALL + 10.0)
	_tale.add_child(room)
	var b := SliceLeafButton.make("Continue" if going else "Play again" if rec.done > 0 else "Play", 320.0, start.bind(name_))
	b.always = true
	b.focus_neighbor_left = NodePath("")
	room.add_child(b)
	var row := _row(name_)
	if going:
		_quiet("Start this level over", func(): menu.anew("start", l.parts[0]))
	for x in l.parts:
		if SliceOwnLevels.has(x):
			_quiet("Your version%s. Bring the original back" % ("" if l.parts.size() == 1 else " of part %d" % (l.parts.find(x) + 1)), func():
				if not menu.main.original_back(x):
					menu.say("This could not be saved. Is the disk full?")
				choose(name_))
	for q in p.places().slice(1): # a level with more than one way in: only lamps he has lit
		if q.get("lamp", "") in rec.lamps and rec.done > 0 and not going:
			_quiet("Start at %s" % q.name, func(): menu.anew(q.id, id))
	if row:
		row.focus_neighbor_right = row.get_path_to(b)
		for x in [b] + _tale.get_children().filter(func(n): return n is Quiet):
			x.focus_neighbor_left = x.get_path_to(row)


func _quiet(t: String, what: Callable) -> void:
	var q := Quiet.new()
	q.words = t
	q.pressed.connect(what)
	_tale.add_child(q)


# ------------------------------------------------------------------ its parts
## With the leaves away nothing has the focus: Enter (A) picks the sign in the middle.
class Ear extends Node:
	var page: SliceLevelPage

	func _unhandled_input(ev: InputEvent) -> void:
		if not page._shown and SliceKeys.hit(ev, "ui_accept"):
			get_viewport().set_input_as_handled()
			page.map.pick()


## A plain word that can be pressed, for what is seldom wanted.
class Quiet extends Button:
	var words := ""

	func _init() -> void:
		flat = true
		custom_minimum_size = Vector2(300, 40)
		for s in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
			add_theme_stylebox_override(s, StyleBoxEmpty.new())
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)
		mouse_entered.connect(grab_focus)
		pressed.connect(func(): get_tree().call_group("menu_sounds", "press_sound"))

	func _draw() -> void:
		var col := SliceUi.RED if has_focus() else SliceUi.INK_SOFT
		SliceUi.draw_line(self, Vector2(18, 20), words, SliceUi.body_font(), 21, col)
		draw_line(Vector2(18, 33), Vector2(18 + SliceUi.line_width(words, SliceUi.body_font(), 21), 33), Color(col, 0.9 if has_focus() else 0.4), 1.5)


## One chapter, at the foot of the map. Red when it is open, a flame when all of it is done.
class Tab extends Control:
	var words := ""
	var on := false
	var full := false
	var _over := false

	func _init() -> void:
		focus_mode = Control.FOCUS_CLICK
		mouse_entered.connect(func():
			_over = true
			queue_redraw())
		mouse_exited.connect(func():
			_over = false
			queue_redraw())

	func _draw() -> void:
		draw_style_box(SliceUi.box(SliceUi.LEAF_LIT if on else Color(SliceUi.LEAF, 0.85 if _over else 0.6), 6, SliceUi.RED if on else Color(SliceUi.INK, 0.4), 3 if on else 1), Rect2(Vector2.ZERO, size))
		var f := SliceUi.title_font()
		var w := SliceUi.line_width(words, f, 25)
		SliceUi.draw_line(self, Vector2((size.x - w) * 0.5, size.y * 0.5 + 1), words, f, 25, SliceUi.RED if on else SliceUi.INK)
		if full:
			SliceChart.sign_(self, Vector2(size.x - 6, 4), 6.0, "lamp")


## One level in the list. Keys and pad choose it by going there; the mouse by a
## click, so that the way to the large button does not change what is chosen.
class Row extends Control:
	var id := "" ## its name
	var words := "" ## what is read of it
	var state := "" ## done, here, next, soon (not made yet) or nothing
	var page: SliceLevelPage
	var _over := false

	func _init() -> void:
		custom_minimum_size.y = 42
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		focus_mode = Control.FOCUS_ALL
		mouse_filter = Control.MOUSE_FILTER_PASS
		mouse_entered.connect(func():
			_over = true
			queue_redraw())
		mouse_exited.connect(func():
			_over = false
			queue_redraw())
		focus_exited.connect(queue_redraw)
		focus_entered.connect(func():
			queue_redraw()
			if page.chosen != id:
				get_tree().call_group("menu_sounds", "tick_sound")
				page.choose(id))

	func _gui_input(ev: InputEvent) -> void:
		if ev.is_action_pressed("ui_accept") or ev is InputEventMouseButton and ev.double_click and ev.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			get_tree().call_group("menu_sounds", "press_sound")
			page.start(id)

	func _draw() -> void:
		var on := page.chosen == id
		if on or _over:
			draw_style_box(SliceUi.box(Color(1.0, 0.94, 0.74, 0.8 if on else 0.4), 8, Color(SliceUi.RED, (0.9 if has_focus() else 0.45) if on else 0.0), 2), Rect2(Vector2(1, 1), size - Vector2(2, 2)))
		var y := size.y * 0.5
		var at := Vector2(24, y)
		match state:
			"done": SliceChart.sign_(self, at, 8.0, "lamp")
			"here", "next": SliceUi._tri(self, at, Vector2.RIGHT, 9.0, SliceUi.RED)
			_: draw_arc(at, 6.0, 0, TAU, 24, Color(SliceUi.INK, 0.4), 1.6, true)
		var f := SliceUi.title_font()
		var col := SliceUi.RED if on else SliceUi.INK_SOFT if state == "soon" else SliceUi.INK
		SliceUi.draw_line(self, Vector2(48, y), words, f, 23, col)
		if state == "soon":
			SliceUi.draw_line(self, Vector2(size.x - 12 - SliceUi.line_width("to come", SliceUi.body_font(), 17), y), "to come", SliceUi.body_font(), 17, SliceUi.INK_SOFT)
