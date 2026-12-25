class_name SliceLevelPage
extends RefCounted
## The page "Levels" of the menu. Chapters lie across the top, the levels of the
## chapter open stand on the left, and the leaf on the right tells about the one
## chosen: its name, its place in the story, what he has done there, and one
## large button. That button says what will happen: Play, Continue or Play again.
## Starting over is offered only in the level he is in the middle of.

const TOP := 214.0
const LIST := 470.0 ## how wide the list is

var menu: SliceMenu
var chapter := -1
var chosen := "" ## the level the right leaf tells about
var _tabs: Array[Tab] = []
var _list: VBoxContainer
var _tale: VBoxContainer
var _kicker: Label
var _title: Label
var _what: Label
var _pr: SliceProgress


## at: the chapter to open; -1 is the one where the story stands.
func build(menu_: SliceMenu, at := -1) -> void:
	menu = menu_
	_pr = menu.main.level.progress
	var here := _here()
	if at < 0:
		at = SliceCampaign.all().filter(func(l): return l.id == here).map(func(l): return l.chapter).front() if here != "" else 0
	else:
		here = ""
	var root := menu._root
	_kicker = SliceUi.label(root, "", SliceUi.body_font(), 22, SliceUi.GOLD, 4)
	_kicker.position = Vector2(102, 34)
	_title = SliceUi.label(root, "", SliceUi.title_font(), 46, SliceUi.IVORY, 6)
	_title.position = Vector2(100, 54)
	_what = SliceUi.label(root, "", SliceUi.body_font(), 22, SliceUi.IVORY, 5)
	_what.position = Vector2(102, 132)
	_what.size = Vector2(root.get_viewport_rect().size.x - 202.0, 64)
	_what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	row.offset_right = -90.0
	row.offset_top = 58.0
	root.add_child(row)
	for i in SliceMenu.CHAPTERS.size():
		var t := Tab.new()
		t.words = "Prologue" if i == 0 else str(i)
		t.custom_minimum_size = Vector2(118 if i == 0 else 50, 48)
		t.full = _levels(i).all(_done)
		row.add_child(t)
		t.focus_entered.connect(func(): _open(i))
		_tabs.append(t)
	menu._tabs = _tabs
	var wide := root.get_viewport_rect().size.x
	_list = menu._sheet(90.0, TOP, wide - 90.0 - LIST, 84.0)
	_tale = menu._sheet(90.0 + LIST + 26.0, TOP, 90.0, 84.0)
	_tale.add_theme_constant_override("separation", 12)
	_open(at, here)


## The level he is in, or else the one the story comes to next.
func _here() -> String:
	if _pr.can_continue() and SliceCampaign.title(_pr.run().level) != "":
		return _pr.run().level
	return SliceCampaign.now()


func _levels(i: int) -> Array:
	return SliceCampaign.all().filter(func(l): return l.chapter == i)


func _done(l: Dictionary) -> bool:
	return _pr.level_record(l.id).done > 0


func _open(i: int, at := "") -> void:
	var mine := _levels(i)
	if i == chapter and at == "":
		return _row(chosen).grab_focus.call_deferred()
	chapter = i
	menu._tab = i
	for k in _tabs.size():
		_tabs[k].on = k == i
		_tabs[k].queue_redraw()
	var c: Array = SliceMenu.CHAPTERS[i]
	_kicker.text = c[0]
	if mine.size() > 1:
		_kicker.text += "   ·   %d of %d finished" % [mine.filter(_done).size(), mine.size()]
	_title.text = c[1]
	_what.text = c[2]
	_empty(_list)
	var here := _here()
	for l in mine:
		var r := Row.new()
		r.id = l.id
		r.words = l.name
		r.count = str(l.count)
		r.state = "here" if _going(l.id) else "done" if _done(l) else "next" if l.id == here else ""
		r.page = self
		if mine.size() > 11: # all of them are seen at once
			r.custom_minimum_size.y = 37
		_list.add_child(r)
	if at == "" or _row(at) == null:
		at = here if _row(here) else mine[0].id
	_row(at).grab_focus.call_deferred()
	choose(at)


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
func start(id: String) -> void:
	if _going(id):
		menu.main.begin_from("continue")
	else:
		menu.anew("start", id)


func choose(id: String) -> void:
	chosen = id
	for r in _list.get_children():
		r.queue_redraw()
	var p := SlicePlan.open(id)
	var rec := _pr.level_record(id)
	var going := _going(id)
	_empty(_tale)
	menu._writing(_tale, "%s of %d" % [SliceCampaign.called(id), SliceCampaign.all().size()], 21, SliceUi.INK_SOFT)
	menu._writing(_tale, p.title, 38, SliceUi.RED).add_theme_font_override("font", SliceUi.title_font())
	menu._writing(_tale, p.d.intro, 25)
	menu._writing(_tale, "From the Ramayana: " + p.d.source if p.d.source.begins_with("Valmiki") else "A story of our own, set in the Ramayana" if p.d.source.to_lower().begins_with("side story") else p.d.source, 19, SliceUi.INK_SOFT)
	var said := PackedStringArray()
	if going:
		var run := SliceSave.fit(_pr.run(), SliceProgress.RUN)
		said.append("You are at: %s   ·   %s played" % [run.place, SliceMenu.clock(run.time)])
	if rec.done > 0:
		said.append("Finished" + ("   ·   best time %s" % SliceMenu.clock(rec.best) if rec.best > 0.0 else ""))
	if said.is_empty():
		said.append("The story comes here next" if id == _here() else "Not played yet")
	menu._writing(_tale, "\n".join(said), 22)
	var room := Control.new()
	room.custom_minimum_size = Vector2(360, SliceLeafButton.TALL + 10.0)
	_tale.add_child(room)
	var b := SliceLeafButton.make("Continue" if going else "Play again" if rec.done > 0 else "Play", 320.0, start.bind(id))
	b.always = true
	b.focus_neighbor_left = NodePath("")
	room.add_child(b)
	var row := _row(id)
	if going:
		_quiet("Start this level over", func(): menu.anew("start", id))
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


## One chapter, across the top. Red when it is open, a flame when all of it is done.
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
	var id := ""
	var words := ""
	var count := "" ## its number in the order of play
	var state := "" ## done, here, next or nothing yet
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
		SliceUi.draw_line(self, Vector2(74 - SliceUi.line_width(count, f, 25), y), count, f, 25, SliceUi.RED if on else SliceUi.INK_SOFT)
		SliceUi.draw_line(self, Vector2(88, y), words, f, 25, SliceUi.RED if on else SliceUi.INK)
