class_name SliceLevelPage
extends RefCounted
## The page "Levels" of the menu: a map of old India and Lanka (india.gd) that
## glides to the chapter open. The leaf on the right tells of the chapter, its
## levels and the one chosen: its place in the story, what he has done there, and
## one large button. That button says what will happen: Play, Continue or Play
## again. Starting over is offered only in the level he is in the middle of.
## The chapters themselves are in slice/chapters.gd.

const LEAF := 640.0 ## how wide the leaf is, with its margin

var menu: SliceMenu
var map: SliceIndia
var chapter := -1 ## from 1
var chosen := "" ## the level the leaf tells about
var _tabs: Array[Tab] = []
var _about: VBoxContainer
var _list: VBoxContainer
var _tale: VBoxContainer
var _kicker: Label
var _title: Label
var _place: Label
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
		if _finished(i + 1):
			map.full[i + 1] = true
	root.add_child(map)
	root.move_child(map, 1) # over the land, under the words at the foot
	map.picked.connect(func(n: int): _open(n))
	var shade := Control.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.draw.connect(func():
		var c := Color(SliceUi.SHADE, 0.78)
		var n := Color(SliceUi.SHADE, 0.0)
		for q in [[0.0, 190.0, c, n], [shade.size.y - 170.0, shade.size.y, n, c]]:
			shade.draw_polygon(PackedVector2Array([Vector2(0, q[0]), Vector2(shade.size.x, q[0]), Vector2(shade.size.x, q[1]), Vector2(0, q[1])]), PackedColorArray([q[2], q[2], q[3], q[3]])))
	root.add_child(shade)
	root.move_child(shade, 2)
	_kicker = SliceUi.label(root, "", SliceUi.body_font(), 22, SliceUi.GOLD, 5)
	_kicker.position = Vector2(102, 26)
	_title = SliceUi.label(root, "", SliceUi.title_font(), 46, SliceUi.IVORY, 7)
	_title.position = Vector2(100, 44)
	_place = SliceUi.label(root, "", SliceUi.body_font(), 23, SliceUi.IVORY, 6)
	_place.position = Vector2(102, 110)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	row.offset_left = 100.0
	row.offset_bottom = -74.0
	root.add_child(row)
	for n in range(1, SliceChapters.ALL.size() + 1):
		var t := Tab.new()
		t.words = str(n)
		t.custom_minimum_size = Vector2(50, 46)
		t.full = map.full.has(n)
		row.add_child(t)
		t.focus_entered.connect(func(): _open(n))
		_tabs.append(t)
	menu._tabs = _tabs
	var wide := root.get_viewport_rect().size.x
	var box := menu._sheet(wide - LEAF, 24.0, 50.0, 24.0)
	box.add_theme_constant_override("separation", 10)
	for k in 3:
		var part := VBoxContainer.new()
		part.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		part.add_theme_constant_override("separation", [6, 0, 6][k])
		box.add_child(part)
	_about = box.get_child(0)
	_list = box.get_child(1)
	_tale = box.get_child(2)
	_open(at, here)


## The level he is in, or else the one the story comes to next.
func _here() -> String:
	if _pr.can_continue() and SliceCampaign.title(_pr.run().level) != "":
		return _pr.run().level
	return SliceCampaign.now()


## The levels of a chapter as the list shows them; those not made yet have "soon".
func _levels(n: int) -> Array:
	var out := []
	for id in SliceChapters.ALL[n - 1].levels:
		var made := SliceCampaign.all().filter(func(l): return l.id == id)
		out.append(made[0] if made.size() > 0 else {"id": id, "name": id, "count": 0, "soon": true})
	return out


func _done(l: Dictionary) -> bool:
	return not l.has("soon") and _pr.level_record(l.id).done > 0


## All that can be played of it is done.
func _finished(n: int) -> bool:
	return _levels(n).filter(func(l): return not l.has("soon")).all(_done)


func _open(n: int, at := "") -> void:
	var mine := _levels(n)
	if n == chapter and at == "":
		return _row(chosen).grab_focus.call_deferred()
	chapter = n
	menu._tab = n - 1
	for k in _tabs.size():
		_tabs[k].on = k == n - 1
		_tabs[k].queue_redraw()
	map.show_chapter(n)
	var c: Dictionary = SliceChapters.ALL[n - 1]
	var made := mine.filter(func(l): return not l.has("soon"))
	_kicker.text = "%s   ·   %d of %d levels finished" % [SliceChapters.called(n), made.filter(_done).size(), made.size()]
	_title.text = c.name
	_place.text = c.place
	_empty(_about)
	menu._writing(_about, c.tale, 23)
	if c.has("gift"):
		var where: String = ", at " + c.shrine[0].replace("The hill", "the hill") if c.has("shrine") else ""
		menu._writing(_about, "The gift of " + c.gift + where if c.has("god") else c.gift, 21, SliceUi.RED)
	menu._writing(_about, c.sure, 17, SliceUi.INK_SOFT)
	_close_lines(_about)
	_empty(_list)
	var here := _here()
	for l in mine:
		var r := Row.new()
		r.id = l.id
		r.words = l.name
		r.count = str(l.count) if l.count > 0 else ""
		r.state = "soon" if l.has("soon") else "here" if _going(l.id) else "done" if _done(l) else "next" if l.id == here else ""
		r.page = self
		r.custom_minimum_size.y = 40 if mine.size() < 6 else 32 if mine.size() < 8 else 28 # all of them are seen at once
		_list.add_child(r)
	if at == "" or _row(at) == null:
		at = here if _row(here) else made[0].id
	_row(at).grab_focus.call_deferred()
	choose(at)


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
func start(id: String) -> void:
	if SliceCampaign.count(id) == 0:
		return # not made yet
	if _going(id):
		menu.main.begin_from("continue")
	else:
		menu.anew("start", id)


func choose(id: String) -> void:
	chosen = id
	for r in _list.get_children():
		r.queue_redraw()
	_empty(_tale)
	if SliceCampaign.count(id) == 0:
		menu._writing(_tale, id, 32, SliceUi.RED).add_theme_font_override("font", SliceUi.title_font())
		menu._writing(_tale, "Still to come", 22)
		return
	var p := SlicePlan.open(id)
	var rec := _pr.level_record(id)
	var going := _going(id)
	var top := menu._writing(_tale, "", 19, SliceUi.INK_SOFT)
	menu._writing(_tale, p.title, 32, SliceUi.RED).add_theme_font_override("font", SliceUi.title_font())
	menu._writing(_tale, p.d.intro, 21)
	menu._writing(_tale, "From the Ramayana: " + p.d.source if p.d.source.begins_with("Valmiki") else "A story of our own, set in the Ramayana" if p.d.source.to_lower().begins_with("side story") else p.d.source, 17, SliceUi.INK_SOFT)
	var said := PackedStringArray()
	if going:
		var run := SliceSave.fit(_pr.run(), SliceProgress.RUN)
		said.append("You are at: %s   ·   %s played" % [run.place, SliceMenu.clock(run.time)])
	if rec.done > 0:
		said.append("Finished" + ("   ·   best time %s" % SliceMenu.clock(rec.best) if rec.best > 0.0 else ""))
	if said.is_empty():
		said.append("The story comes here next" if id == _here() else "Not played yet")
	top.text = "%s of %d   ·   %s" % [SliceCampaign.called(id), SliceCampaign.all().size(), said[0]]
	if said.size() > 1:
		menu._writing(_tale, said[1], 19)
	_close_lines(_tale)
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
	var id := ""
	var words := ""
	var count := "" ## its number in the order of play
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
		SliceUi.draw_line(self, Vector2(74 - SliceUi.line_width(count, f, 25), y), count, f, 25, SliceUi.RED if on else SliceUi.INK_SOFT)
		var col := SliceUi.RED if on else SliceUi.INK_SOFT if state == "soon" else SliceUi.INK
		SliceUi.draw_line(self, Vector2(88, y), words, f, 24, col)
		if state == "soon":
			SliceUi.draw_line(self, Vector2(size.x - 12 - SliceUi.line_width("still to come", SliceUi.body_font(), 17), y), "still to come", SliceUi.body_font(), 17, SliceUi.INK_SOFT)
