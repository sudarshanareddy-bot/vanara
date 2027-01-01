class_name SliceEditorPanel
extends Control
## The buttons and pages of the level editor: a tree of things to place on the left, what can be changed about what is
## chosen on the right (closed while nothing is), the level's own business along the top. The controls are behind the
## small "?" at the foot; one line beside it says how the tool in the hand is used.

const LEFT := 262.0
const RIGHT := 348.0
const TREES := [["k_mango", "Mango"], ["k_banyan", "Banyan"], ["k_banyan_old", "Old banyan"], ["k_peepal", "Peepal"], ["k_bamboo", "Bamboo"], ["island_tree", "Rain tree"], ["k_arecanut1", "Areca palm"]]

var ed: SliceEditor
var page := "" ## what lies over the land: checks, history, leave, help
var _title: Button
var _undo: Button
var _redo: Button
var _tools := {} ## tool -> its buttons
var _groups := {} ## group or branch -> [button, what it opens into]
var _tree: Control
var _found: VBoxContainer ## what the search has found
var _search: LineEdit
var _saved: Label
var _make: Button ## "Generate"
var _menu: PopupMenu
var _does: Array = [] ## what each line of the menu does
var _side: VBoxContainer
var _scroll: ScrollContainer
var _place: Label
var _hint: Label
var _news: Label
var _news_t := 0.0
var _over: Control
var _wait: Control
var _side_box: PanelContainer


var _page_shown := "-"


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	theme = _look()
	_top()
	_left()
	_right()
	_hint = SliceUi.label(self, "", SliceUi.body_font(), 19, SliceUi.IVORY, 7)
	SliceUi.pin(_hint, PRESET_BOTTOM_LEFT, Vector2(LEFT + 78, -46), Vector2(900, 30))
	_news = SliceUi.label(self, "", SliceUi.body_font(), 23, SliceUi.LEAF_LIT, 9)
	_news.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	_news.offset_top = 74
	_news.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_make_card()
	show_card(SliceDesk.card)


static func _box(col: Color, round := 6, pad := 10.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(round)
	s.set_content_margin_all(pad)
	s.content_margin_top = pad * 0.5
	s.content_margin_bottom = pad * 0.5
	return s


func _look() -> Theme:
	var t := Theme.new()
	t.default_font = SliceUi.body_font()
	t.default_font_size = 19
	t.set_stylebox("panel", "PanelContainer", _box(Color(SliceUi.SHADE, 0.9), 8, 14))
	for c in ["Button", "OptionButton", "CheckButton"]:
		t.set_stylebox("normal", c, _box(Color(1, 1, 1, 0.07)))
		t.set_stylebox("hover", c, _box(Color(1, 1, 1, 0.16)))
		t.set_stylebox("pressed", c, _box(Color(SliceUi.GOLD, 0.92)))
		t.set_stylebox("hover_pressed", c, _box(SliceUi.GOLD))
		t.set_stylebox("disabled", c, _box(Color(1, 1, 1, 0.03)))
		t.set_stylebox("focus", c, StyleBoxEmpty.new())
		t.set_color("font_color", c, SliceUi.IVORY)
		t.set_color("font_hover_color", c, Color.WHITE)
		t.set_color("font_pressed_color", c, SliceUi.INK)
		t.set_color("font_hover_pressed_color", c, SliceUi.INK)
		t.set_color("font_disabled_color", c, Color(SliceUi.IVORY, 0.35))
	for c in ["normal", "hover", "pressed", "hover_pressed"]: # its switch says enough
		t.set_stylebox(c, "CheckButton", _box(Color(1, 1, 1, 0.05)))
	for c in ["font_pressed_color", "font_hover_pressed_color"]:
		t.set_color(c, "CheckButton", SliceUi.GOLD)
	for c in ["LineEdit", "TextEdit"]:
		t.set_stylebox("normal", c, _box(Color(SliceUi.LEAF_LIT, 0.95), 4, 8))
		t.set_stylebox("focus", c, StyleBoxEmpty.new())
		t.set_color("font_color", c, SliceUi.INK)
		t.set_color("caret_color", c, SliceUi.RED)
		t.set_color("font_placeholder_color", c, Color(SliceUi.INK, 0.45))
	t.set_color("font_color", "Label", SliceUi.IVORY)
	return t


func _button(says: String, press: Callable, tip := "") -> Button:
	var b := Button.new()
	b.text = says
	b.tooltip_text = tip
	b.focus_mode = FOCUS_NONE # keys belong to the land
	b.pressed.connect(press)
	return b


# ------------------------------------------------------------------ along the top
func _top() -> void:
	var bar := PanelContainer.new()
	bar.set_anchors_preset(PRESET_TOP_WIDE)
	bar.offset_bottom = 56
	add_child(bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	bar.add_child(row)
	row.add_child(_button("Leave", ask_to_leave))
	_undo = _button("Undo", func(): ed.undo(), "Ctrl Z")
	row.add_child(_undo)
	_redo = _button("Do again", func(): ed.undo(false), "Ctrl Y")
	row.add_child(_redo)
	_title = _button("", func():
		if ed.level_page:
			ed.let_go()
		else:
			ed.look_at_sky(false), "The level's name, its words, the size of its land and how hard its rakshasas are")
	_title.add_theme_font_override("font", SliceUi.title_font())
	_title.add_theme_font_size_override("font_size", 23)
	_title.add_theme_color_override("font_color", SliceUi.GOLD)
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_title.custom_minimum_size.x = 130
	row.add_child(_title)
	_saved = SliceUi.label(row, "", SliceUi.body_font(), 17, Color(SliceUi.IVORY, 0.7))
	_saved.size_flags_horizontal = SIZE_EXPAND_FILL
	_saved.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_saved.clip_text = true
	row.add_child(_button("Surroundings", func():
		if ed.sky_page:
			ed.let_go()
		else:
			ed.look_at_sky(true), "Hour, weather, mist, wind, light, water, and what kind of land it is"))
	row.add_child(_button("Notebook", func(): SliceNotebook.show(self), "Your ideas for this level, in words"))
	row.add_child(_more())
	row.add_child(_button("Ready for Claude", hand_over, "Puts the level, its notes and its notebook where Claude finds them"))
	_make = _golden("Generate", func(): ed.generate(), "Makes the land with everything you have changed (G)")
	row.add_child(_make)
	row.add_child(_golden("  Play  ", func(): ed.play(), "F5"))


func _golden(says: String, press: Callable, tip: String) -> Button:
	var go := _button(says, press, tip)
	go.add_theme_stylebox_override("normal", _box(SliceUi.GOLD))
	go.add_theme_stylebox_override("hover", _box(SliceUi.LEAF_LIT))
	go.add_theme_color_override("font_color", SliceUi.INK)
	go.add_theme_color_override("font_hover_color", SliceUi.INK)
	return go


## What is needed now and then.
func _more() -> MenuButton:
	var m := MenuButton.new()
	m.text = "More"
	m.flat = false
	m.focus_mode = FOCUS_NONE
	var list := m.get_popup()
	var acts := [["Play from here   (F6)", func(): ed.play(true)], ["Check for mistakes", checks], ["Straight view   (Home)", func(): ed.straight()], ["Show the wild plants too, slower", func(): ed.grow(not ed.grown)],
		["Keep a copy now   (Ctrl S)", func(): ed.ask_save()], ["History", history], ["Save as another level", name_it.bind(true)], ["Use my version in the game", into_game], ["How to make a level", help]]
	for a in acts:
		list.add_item(a[0])
	list.set_item_as_checkable(3, true)
	list.about_to_popup.connect(func(): list.set_item_checked(3, ed.grown))
	list.index_pressed.connect(func(i): acts[i][1].call())
	return m


## The level goes to Claude. It needs a name of its own first.
func hand_over() -> void:
	if SliceDesk.id == "":
		return name_it(false, ed.hand_over)
	ed.hand_over()


func handed(to: String) -> void:
	if to == "":
		return say("It could not be written. Is the disk full?")
	var says := "Work on my level \"%s\"" % ed.d.name
	var list := _page("handed", "Ready for Claude")
	_words(list, "The level, your notes, the notebook and two pictures are in one folder now. Next time you talk to Claude, say:")
	_words(list, says, SliceUi.LEAF_LIT)
	_words(list, "If you change the level afterwards, press Ready for Claude again.")
	var foot: Control = list.get_meta("foot")
	foot.add_child(_button("  Copy the sentence  ", func():
		DisplayServer.clipboard_set(says)
		say("Copied. Paste it with Ctrl V")))
	foot.add_child(_button("  Open the folder  ", func(): OS.shell_open(ProjectSettings.globalize_path(to))))


func show_state() -> void:
	_title.text = "%s" % ed.d.name
	_saved.text = "Not saved yet" if SliceDesk.changed() and not SliceDesk.by_itself or SliceDesk.id == "" else "Saving" if SliceDesk.changed() else ("Saved %s" % SliceDesk.saved_at).strip_edges()
	_undo.disabled = SliceDesk.at == 0
	_redo.disabled = SliceDesk.at >= SliceDesk.steps.size() - 1
	var n := ed.waiting.count
	_make.text = "Generate" if n == 0 else "Generate (1 change)" if n == 1 else "Generate (%d changes)" % n
	_make.disabled = n == 0


# ------------------------------------------------------------------ what can be placed
func _left() -> void:
	var box := PanelContainer.new()
	box.set_anchors_preset(PRESET_LEFT_WIDE)
	box.offset_left = 10
	box.offset_right = LEFT + 10
	box.offset_top = 66
	box.offset_bottom = -14
	add_child(box)
	var all := VBoxContainer.new()
	all.add_theme_constant_override("separation", 6)
	box.add_child(all)
	_search = LineEdit.new()
	_search.placeholder_text = "Search"
	_search.clear_button_enabled = true
	_search.text_changed.connect(_look_for)
	_search.text_submitted.connect(func(_t):
		_search.release_focus()
		for b in _found.get_children():
			if b is Button and not b.is_queued_for_deletion():
				b.pressed.emit()
				return)
	all.add_child(_search)
	var roll := ScrollContainer.new()
	roll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	roll.size_flags_vertical = SIZE_EXPAND_FILL
	all.add_child(roll)
	var both := VBoxContainer.new()
	both.size_flags_horizontal = SIZE_EXPAND_FILL
	roll.add_child(both)
	_found = _column(both)
	_tree = _column(both)
	_groups["Used last"] = _branch(_tree, "Used last", 0)
	var lists := {}
	for g in SliceThings.TOOLS:
		lists[g[0]] = g[1]
	for b in SliceThings.TREE:
		var top := _branch(_tree, b[0], 0)
		_groups[b[0]] = top
		for name_ in b[1]:
			var low := _branch(top[1], name_, 1)
			_groups[name_] = low
			for t in lists[name_]:
				low[1].add_child(_tool(t[0], t[1], 2))
	_show_open()
	show_recent()


func _column(to: Control) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 2)
	to.add_child(col)
	return col


## A line that opens and closes, and what it opens into.
func _branch(to: Control, name_: String, deep: int) -> Array:
	var head := _button(name_, open_group.bind(name_))
	head.alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.add_theme_font_override("font", SliceUi.title_font() if deep == 0 else SliceUi.body_font())
	head.add_theme_font_size_override("font_size", 22 if deep == 0 else 19)
	head.add_theme_color_override("font_color", SliceUi.GOLD if deep == 0 else SliceUi.IVORY)
	for state in ["normal", "hover"]:
		var look := _box(Color(1, 1, 1, 0.0 if state == "normal" else 0.12))
		look.content_margin_left = 28.0 + deep * 16.0
		head.add_theme_stylebox_override(state, look)
	head.draw.connect(func(): # a small arrow: to the right closed, downwards open
		var c := Vector2(14.0 + deep * 16.0, head.size.y * 0.5)
		var col := SliceUi.GOLD if deep == 0 else Color(SliceUi.IVORY, 0.7)
		if SliceDesk.open_groups.has(name_):
			head.draw_colored_polygon(PackedVector2Array([c + Vector2(-5, -3), c + Vector2(5, -3), c + Vector2(0, 5)]), col)
		else:
			head.draw_colored_polygon(PackedVector2Array([c + Vector2(-3, -5), c + Vector2(5, 0), c + Vector2(-3, 5)]), col))
	to.add_child(head)
	return [head, _column(to)]


func _tool(what: String, says: String, deep: int) -> Button:
	var b := _button(says, func():
		ed.take("" if ed.tool == what else what)
		let_go())
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.toggle_mode = true
	b.button_pressed = ed != null and ed.tool == what
	for state in ["normal", "hover", "pressed", "hover_pressed"]:
		var look := _box({"normal": Color(1, 1, 1, 0.05), "hover": Color(1, 1, 1, 0.16)}.get(state, SliceUi.GOLD))
		look.content_margin_left = 12.0 + deep * 16.0
		b.add_theme_stylebox_override(state, look)
	if not _tools.has(what):
		_tools[what] = []
	_tools[what].append(b)
	return b


## Opens a list wherever it lies in the tree.
func unfold(name_: String) -> void:
	SliceDesk.open_groups[name_] = true
	for b in SliceThings.TREE:
		if name_ in b[1]:
			SliceDesk.open_groups[b[0]] = true
	_show_open()


func open_group(name_: String) -> void:
	if SliceDesk.open_groups.has(name_):
		SliceDesk.open_groups.erase(name_)
	else:
		SliceDesk.open_groups[name_] = true
	_show_open()


func _show_open() -> void:
	for g in _groups:
		_groups[g][1].visible = SliceDesk.open_groups.has(g)
		_groups[g][0].queue_redraw()


func _empty(col: Control) -> void:
	for b in col.get_children():
		for t in _tools:
			_tools[t].erase(b)
		b.queue_free()


func show_recent() -> void:
	var col: Control = _groups["Used last"][1]
	_empty(col)
	_groups["Used last"][0].visible = not SliceDesk.recent.is_empty()
	for t in SliceDesk.recent:
		col.add_child(_tool(t, _called(t), 1))


func _called(tool: String) -> String:
	for g in SliceThings.TOOLS:
		for t in g[1]:
			if t[0] == tool:
				return t[1]
	return tool


func _look_for(words: String) -> void:
	words = words.strip_edges().to_lower()
	_empty(_found)
	_tree.visible = words == ""
	if words == "":
		return
	var n := 0
	for g in SliceThings.TOOLS:
		for t in g[1]:
			if words in t[1].to_lower() or words in g[0].to_lower():
				_found.add_child(_tool(t[0], t[1], 0))
				n += 1
	if n == 0:
		var l := SliceUi.label(_found, "Nothing is called that. Try a shorter word", SliceUi.body_font(), 17, SliceUi.IVORY)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func show_tools() -> void:
	show_recent()
	for t in _tools:
		for b in _tools[t]:
			b.set_pressed_no_signal(t == ed.tool)


# ------------------------------------------------------------------ the menu of the right button
func menu_for(t: SliceThings.Thing, at: Vector2) -> void:
	if _menu == null:
		_menu = PopupMenu.new()
		_menu.add_theme_font_size_override("font_size", 19)
		_menu.add_theme_stylebox_override("panel", _box(Color(SliceUi.SHADE, 0.97), 8, 14))
		_menu.add_theme_stylebox_override("hover", _box(Color(1, 1, 1, 0.16)))
		_menu.add_theme_color_override("font_color", SliceUi.IVORY)
		_menu.index_pressed.connect(func(i):
			if i < _does.size() and _does[i].is_valid():
				_does[i].call())
		add_child(_menu)
	_menu.clear()
	_does = []
	var guard := "/guards/" in t.key
	var ways := [["camp", "All of this kind in this camp"], ["map", "All of this kind on the map"], ["whole", "The whole camp"]] if guard else [["whole", "The whole camp"], ["map", "All camps"]] if t.key.begins_with("camps/") \
		else [["near", "All of this kind nearby"], ["map", "All of this kind on the map"]]
	for w in ways:
		var list := ed.alike(t, w[0])
		if list.size() > 1:
			_line_of("%s  (%d)" % [w[1], list.size()], func():
				ed.choose(t)
				ed.pick(list.map(func(q): return q.key)))
	if not _does.is_empty():
		_menu.add_separator()
		_does.append(Callable())
	_line_of("Another like it    Ctrl D", ed.twice)
	_line_of("Look at it closely    F", func():
		ed.find()
		ed._want_far = 18.0)
	_line_of("Take away    Delete", ed.remove)
	_menu.reset_size()
	_menu.popup(Rect2i(Vector2i(get_viewport().get_screen_transform() * at) if not get_viewport().gui_embed_subwindows else Vector2i(at), Vector2i.ZERO))


func _line_of(says: String, does: Callable) -> void:
	_menu.add_item(says)
	_does.append(does)


# ------------------------------------------------------------------ what can be changed
func _right() -> void:
	var box := PanelContainer.new()
	_side_box = box
	box.set_anchors_preset(PRESET_RIGHT_WIDE)
	box.offset_left = -RIGHT - 10
	box.offset_right = -10
	box.offset_top = 66
	box.offset_bottom = -14
	add_child(box)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(_scroll)
	_side = VBoxContainer.new()
	_side.size_flags_horizontal = SIZE_EXPAND_FILL
	_side.add_theme_constant_override("separation", 7)
	_scroll.add_child(_side)


func _small(says: String, col := Color(1, 0.96, 0.86, 0.75)) -> Label:
	var l := SliceUi.label(_side, says, SliceUi.body_font(), 17, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _head(says: String) -> void:
	var l := SliceUi.label(_side, says, SliceUi.title_font(), 26, SliceUi.GOLD)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func show_thing() -> void:
	if _side == null:
		return
	for c in _side.get_children():
		_side.remove_child(c)
		c.queue_free()
	_place = null
	var t := ed.chosen
	var page := t.key if t else "" # stay where one was reading
	_scroll.set_deferred("scroll_vertical", _scroll.scroll_vertical if page == _page_shown else 0)
	_page_shown = page
	var brush := ed.tool.begins_with("plants:")
	_side_box.visible = t != null or brush or ed.sky_page or ed.level_page
	if t == null and brush:
		return _plant_brush()
	if t == null and ed.sky_page:
		return _surroundings()
	if t == null:
		if ed.level_page:
			_level_page()
		return
	if ed.picked.size() > 1:
		return _many()
	_head(t.says)
	if t.tip != "":
		_small(t.tip)
	_place = _small("")
	show_place()
	for p in t.props:
		_prop(p, t.builds)
	if t.key == "boss":
		SliceBossPage.fill(self, t.item)
	_foot()
	if t.owner != "":
		_side.add_child(_button("Back to what it belongs to", func():
			for o in ed.things:
				if o.key == t.owner:
					ed.choose(o)
					return))
	if t.key.begins_with("tasks/") and t.key.count("/") == 1:
		_order(t)


func _foot() -> void:
	var row := HFlowContainer.new()
	_side.add_child(row)
	if ed.grips.can_turn():
		row.add_child(_button("Turn", func(): ed.turn(15.0), "R"))
	if ed.grips.can_size():
		row.add_child(_button("Bigger", func(): ed.resize(1.0), "+, or Shift and the wheel"))
		row.add_child(_button("Smaller", func(): ed.resize(-1.0), "-, or Shift and the wheel"))
	if ed.picked.any(func(t): return t.list != null):
		row.add_child(_button("Another" if ed.picked.size() == 1 else "Copy all", ed.twice, "Ctrl D"))
		row.add_child(_button("Take away", ed.remove, "Delete"))


## Many things at once: what they have in common is set for all of them.
func _many() -> void:
	var kinds := {}
	for t in ed.picked:
		kinds[t.says] = kinds.get(t.says, 0) + 1
	if kinds.size() == 1:
		_head("%s: %d of them" % [kinds.keys()[0], ed.picked.size()])
	else:
		_head("%d things" % ed.picked.size())
		_small(", ".join(kinds.keys().slice(0, 8).map(func(k): return "%d %s" % [kinds[k], k])) + (" and more" if kinds.size() > 8 else ""))
	var props := SliceThings.together(ed.picked.map(func(t): return t.props))
	_small("What you set here is set for all of them." if not props.is_empty() else "These have no setting in common. They can be moved, turned, copied and taken away together.")
	for p in props:
		_prop(p)
	_foot()


## The brush that paints plants: shown while it is in the hand.
func _plant_brush() -> void:
	var mix := ed.tool.get_slice(":", 1)
	_head("Clear plants away" if mix == "clear" else "Paint: " + SlicePlants.MIXES[mix].says)
	_small("Hold the left button and draw. It keeps off water, cliffs, paths and whatever you placed.")
	for p in [SliceThings.num("How wide", SliceDesk.brush, "wide", 2.0, 24.0, 0.5, " m")] + ([] if mix == "clear" else [SliceThings.num("How thick", SliceDesk.brush, "thick", 20.0, 200.0, 5.0, " %")]):
		p.asks = true
		_prop(p)
	_side.add_child(_button("Clear the whole land" if mix == "clear" else "Fill the whole land", func(): ed.fill(mix)))
	if not ed.d.plants.is_empty():
		_side.add_child(_button("Grow all of it differently", func():
			for s in ed.d.plants:
				s.seed = randi() % 9000 + 1
			ed.done("")))
		_side.add_child(_button("Forget all that was painted", func():
			ed.d.plants.clear()
			ed.done("")
			say("The jungle grows by itself again. Undo brings your painting back")))
	_small("Where you paint nothing, the jungle grows by itself when you play. More, then \"Show the wild plants too\", shows it here. Paint shows as coloured strokes until you press Generate.")


func show_place() -> void:
	if _place and ed.chosen:
		_place.text = "%.1f across, %.1f along" % [ed.chosen.at().x, ed.chosen.at().y]


## Earlier or later in the list of steps.
func _order(t: SliceThings.Thing) -> void:
	var row := HBoxContainer.new()
	_side.add_child(row)
	var k: int = int(t.key.get_slice("/", 1))
	for q in [["Earlier", -1], ["Later", 1]]:
		var to: int = k + q[1]
		var b := _button(q[0], func():
			var list: Array = ed.d.tasks
			var one: Dictionary = list.pop_at(k)
			list.insert(to, one)
			ed.done("tasks/%d" % to, false))
		b.disabled = to < 0 or to >= ed.d.tasks.size()
		row.add_child(b)


## The level itself: shown while nothing is chosen.
func _level_page() -> void:
	var d := ed.d
	_head("This level")
	_prop(SliceThings.text("Name", d, "name"), false)
	_prop(SliceThings.text("Small line above the name", d, "kicker"), false)
	_prop(SliceThings.text("Told at the beginning", d, "intro", true), false)
	_prop(SliceThings.text("What the player should do", d, "goal"), false)
	if d.gift is String:
		_prop(SliceThings.pick("The god who helps here", d, "gift", [["", "All nine, to try them"]] + SlicePlayground.ORDER.map(func(g): return [g, SliceGifts.title(g)])), false)
	_prop(SliceThings.text("Last page: title", d.ending, "page"), false)
	_prop(SliceThings.text("Last page: words", d.ending, "says", true), false)
	_head("The land")
	_small("The line on the ground is its edge. It moves by itself when you put something past it.")
	_prop(SliceThings.num("How wide", d.land.half, 0, 24, 90, 1, " m each way"))
	_prop(SliceThings.num("How long", d.land.half, 1, 24, 110, 1, " m each way"))
	_prop(SliceThings.num("Its middle, along the way", d.land.middle, 1, -40, 120, 1))
	_side.add_child(_button("Grow another jungle", func():
		d.seed = randi() % 9000 + 1
		ed.done("")
		say("The wild plants stand differently now. Look at them with More, \"Show the wild plants too\"")))
	_head("Its rakshasas")
	_small("For all of this level at once, on top of what is set for each of them. Bosses have pages of their own.")
	for p in SliceThings.might(d.might):
		_prop(p, false)
	_head("Its wild trees")
	if d.groves.size() > 1:
		_small("This level has %d belts of jungle, one after the other along the way." % d.groves.size())
		_side.add_child(_button("Make it one jungle", func():
			d.groves = [{"trees": d.groves[0].trees}]
			ed.done("")))
		return
	var mix := {}
	for t in d.groves[0].trees:
		mix[t[0]] = t[1]
	for t in TREES:
		_prop({"type": "num", "says": t[1], "of": mix, "at": t[0], "lo": 0.0, "hi": 1.0, "step": 0.05, "unit": "", "then": func():
			d.groves[0].trees = mix.keys().filter(func(k): return mix[k] > 0.0).map(func(k): return [k, mix[k]])
			if d.groves[0].trees.is_empty():
				d.groves[0].trees = [["k_mango", 1.0]]}, true)


## Everything round about: seen in the land while this page is open.
func _surroundings() -> void:
	var d := ed.d
	_head("Surroundings")
	_small("You see them in the land while this page is open. When you go on building it is daylight again.")
	var keep := SliceThings.tick("Keep this light while I build", SliceDesk.brush, "sky")
	keep.asks = true
	keep.then = func(): ed.show_sky()
	_prop(keep)
	_small("Ready-made")
	var row := HFlowContainer.new()
	_side.add_child(row)
	for q in SliceSurround.READY:
		row.add_child(_button(q[0], func():
			SliceSurround.take(d, q)
			ed.done("")
			ed.show_sky()))
	_side.add_child(_button("Back to normal", func():
		SliceSurround.take(d, ["", "day", "clear", {}])
		ed.done("")
		ed.show_sky()))
	_sky_part(d)
	_head("Fine tuning")
	var now := {}
	for q in SliceSurround.SLIDERS:
		now[q[0]] = float(d.sky.get("own", {}).get(q[0], q[2]))
	for q in SliceSurround.SLIDERS:
		var p := SliceThings.num(q[1], now, q[0], q[3], q[4], 0.05)
		p.then = func():
			d.sky.own = SliceSurround.lean(now)
			if q[0] == "wither":
				SliceSurround.wither(d)
			else:
				ed.show_sky()
		_prop(p, q[0] == "wither")
	_land_part(d)
	_small("Hills, sea or forest round about come with the kind of land.")


## What kind of land it is, and how high the water stands in it.
func _land_part(d: Dictionary) -> void:
	var kinds := SliceRealm.names().filter(func(k): return not k in ["bridge", "causeway", "isle"]).map(func(k): return [k, SliceRealm.of(k).name])
	var land := SliceThings.pick("What kind of land", d, "realm", kinds)
	land.then = func():
		d.erase("land_look")
		SliceSurround.wither(d)
		var own: Array = SliceRealm.of(d.realm).groves
		d.groves = (own if not own.is_empty() else SlicePlan.GROVES).duplicate(true)
	_prop(land)
	var r := SliceRealm.of(d.realm).duplicate(true)
	r.merge(d.get("land_look", {}), true)
	var seas := func(k: String) -> void: SliceSurround.sea(d, k)
	_prop(SliceThings.choice("Sea", [["None", "none"], ["With a beach", "beach"], ["Below cliffs", "cliff"], ["All round", "isle"]], seas, func(): return "none" if not r.water in ["sea", "isle"] else "isle" if r.water == "isle" else "cliff" if r.cliff else "beach"))
	if r.water == "none":
		return
	if r.water == "sea":
		if not d.has("land_look"):
			d.land_look = {}
		_prop(SliceThings.choice("Where the sea lies", [["Right on the map", "-x"], ["Left on the map", "x"], ["Up on the map", "z"], ["Down on the map", "-z"]], func(v): d.land_look.side = v, func(): return d.land_look.get("side", "-x")))
	var now := {"v": float(d.get("land_look", {}).get("level", r.level))}
	var water := SliceThings.num("How high the water stands", now, "v", -10.0, -0.5, 0.25, " m")
	water.then = func():
		if not d.has("land_look"):
			d.land_look = {}
		d.land_look.merge({"level": now.v, "bed": now.v - 4.5}, true)
	_prop(water)
	_small("0 is level with the paths. Rivers you draw are dug down to it.")


## The hour, the weather, and when they change. The editor itself works by
## daylight; a button shows the land as the player will see it.
func _sky_part(d: Dictionary) -> void:
	_head("The sky")
	var hours := _of_book("times")
	var kinds := _of_book("weathers")
	for q in [["Hour at the beginning", "time", hours], ["Weather at the beginning", "weather", kinds]]:
		var p := SliceThings.pick(q[0], d.sky, q[1], q[2])
		p.then = func(): ed.show_sky()
		_prop(p, false)
	var same := [["", "As before"]]
	var time: String = d.sky.time
	var weather: String = d.sky.weather
	for c: Dictionary in d.sky.changes:
		var wait := {"when": "at:" + c.at if c.get("at", "") != "" else "after:" + c.get("after", "")}
		var p := SliceThings.pick("It changes", wait, "when", _moments(d))
		p.then = func():
			c.erase("at")
			c.erase("after")
			c[wait.when.get_slice(":", 0)] = wait.when.get_slice(":", 1)
		_prop(p, false)
		for one in [["time", "Hour", hours], ["weather", "Weather", kinds]]:
			var key: String = one[0] # a line that says nothing of the hour leaves it alone
			var says := {key: c.get(key, "")}
			var q := SliceThings.pick(one[1], says, key, same + one[2])
			q.then = func():
				if says[key] == "":
					c.erase(key)
				else:
					c[key] = says[key]
			_prop(q, false)
		time = c.get("time", time)
		weather = c.get("weather", weather)
		_look_button(time, weather)
		_side.add_child(_button("Take this change away", func():
			for k in d.sky.changes.size():
				if is_same(d.sky.changes[k], c):
					d.sky.changes.remove_at(k)
					break
			ed.done("", false)))
	var moments := _moments(d)
	if moments.is_empty():
		_small("With a camp or a story step in the level, the sky can change along the way.")
	else:
		_side.add_child(_button("The sky changes", func():
			var w: String = moments[0][0]
			d.sky.changes.append({w.get_slice(":", 0): w.get_slice(":", 1), "weather": "rain"})
			ed.done("", false)))


func _of_book(part: String) -> Array:
	var b: Dictionary = SliceWeather.read()[part]
	return b.keys().map(func(k): return [k, b[k].name])


## Everything a change of the sky can wait for.
func _moments(d: Dictionary) -> Array:
	var out := []
	for k in d.camps.size():
		out.append(["after:" + d.camps[k].id, "Camp %d is beaten" % (k + 1)])
	for s in d.tasks:
		if s is Dictionary:
			out.append(["at:" + s.id, "\"%s\" begins" % SliceThings.step_name(s)])
			out.append(["after:" + s.id, "\"%s\" is done" % SliceThings.step_name(s)])
	if not d.boss.is_empty():
		out.append(["at:boss", "The boss wakes"])
		out.append(["after:boss", "The boss is dead"])
	return out


func _look_button(time: String, weather: String) -> void:
	var now := ed.lv.weather
	var on := now.time != time or now.weather != weather
	if not on and time == "day" and weather == "clear":
		return
	_side.add_child(_button("See it" if on else "Back to daylight", func():
		ed.lv.weather.show_now(time if on else "day", weather if on else "clear")
		show_thing()))


func _prop(p: Dictionary, builds := true) -> void:
	var of: Variant = p.get("of")
	var give := func(v: Variant) -> void:
		for q in p.get("with", [p]):
			SliceThings.give(q, v)
		if p.has("asks"): # a tool is being set, the level is as it was
			return
		if p.type != "text" and ed.chosen: # its ring may have grown
			for t in SliceThings.things(ed.d):
				if t.key == ed.chosen.key:
					ed.chosen.ring = t.ring
		ed.touched(builds and p.type != "text")
	match p.type:
		"choice":
			_small(p.says)
			var row := HFlowContainer.new()
			_side.add_child(row)
			var on: Array = p.get("with", [p]).map(func(q): return q.now.call())
			for q in p.options:
				var b := _button(q[0], func():
					give.call(q[1])
					ed.done_all())
				b.toggle_mode = true
				b.set_pressed_no_signal(on.all(func(o): return o == q[0]))
				row.add_child(b)
		"num":
			var now := float(of.get(p.at, 0.0) if of is Dictionary else of[p.at])
			var row := HBoxContainer.new()
			_side.add_child(row)
			var l := SliceUi.label(row, p.says, SliceUi.body_font(), 18, SliceUi.IVORY)
			l.size_flags_horizontal = SIZE_EXPAND_FILL
			var form := func(v: float) -> String: return (("%d" if p.step >= 1.0 else "%.2f" if p.step < 0.1 else "%.1f") % v) + p.unit
			var val := SliceUi.label(row, form.call(now), SliceUi.body_font(), 18, SliceUi.GOLD)
			var s := HSlider.new()
			s.min_value = minf(p.lo, now)
			s.max_value = maxf(p.hi, now)
			s.step = p.step
			s.value = now
			s.focus_mode = FOCUS_NONE
			s.custom_minimum_size.y = 22
			s.value_changed.connect(func(v):
				val.text = form.call(v)
				give.call(snappedf(v, 0.001)))
			_side.add_child(s)
		"pick":
			_small(p.says)
			var o := OptionButton.new()
			o.focus_mode = FOCUS_NONE
			o.fit_to_longest_item = false
			var now: Variant = of[p.at]
			for q in p.options:
				o.add_item(q[1])
				if q[0] is String and SlicePlan.rakshasa(q[0]) == SlicePlan.rakshasa(str(now)):
					o.select(o.item_count - 1)
			o.item_selected.connect(func(k):
				give.call(p.options[k][0])
				ed.done_all())
			_side.add_child(o)
		"tick":
			var c := CheckButton.new()
			c.text = p.says
			c.focus_mode = FOCUS_NONE
			c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			c.button_pressed = of.get(p.at, false) == true
			c.toggled.connect(func(yes): give.call(yes))
			_side.add_child(c)
		"text":
			_small(p.says)
			if p.long:
				var e := TextEdit.new()
				e.custom_minimum_size.y = 92
				e.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
				e.text = str(of[p.at] if of is Array else of.get(p.at, ""))
				e.text_changed.connect(func(): give.call(e.text))
				_side.add_child(e)
			else:
				var e := LineEdit.new()
				e.text = str(of[p.at] if of is Array else of.get(p.at, ""))
				e.text_changed.connect(func(v): give.call(v))
				e.text_submitted.connect(func(_v): e.release_focus())
				_side.add_child(e)
		"more":
			_side.add_child(_button(p.says, func():
				if p.what == "peek":
					ed.look_through(ed.chosen.item)
					return
				if p.what == "opens":
					ed.begin_link()
					return
				var key := SliceThings.add_to(ed.d, ed.chosen, p.what)
				ed.done(key, builds)))


# ------------------------------------------------------------------ what is going on
func typing() -> bool:
	var f := get_viewport().gui_get_focus_owner()
	return f is LineEdit or f is TextEdit


func let_go() -> void:
	var f := get_viewport().gui_get_focus_owner()
	if f:
		f.release_focus()


## The pointer is over a button or a page, not over the land.
func over() -> bool:
	return page != "" or get_viewport().gui_get_hovered_control() != null


func say(t: String) -> void:
	_news.text = t
	_news_t = 5.0
	_news.modulate.a = 1.0


func _process(dt: float) -> void:
	_news_t -= dt
	if _news_t < 1.0:
		_news.modulate.a = maxf(_news_t, 0.0)
	_card.visible = SliceDesk.card and page == ""
	var t := ""
	if ed.tool == "path" or ed.tool.begins_with("line:"):
		t = "Click point after point. A double click ends it"
	elif ed.tool.begins_with("plants:") or ed.tool.begins_with("shape:"):
		t = "Hold the left button and draw. + and - change the brush. A right click puts it away"
	elif ed.tool != "":
		t = "Click the land to put it there. A right click puts it away"
	elif ed.grips.mode != "" and ed.grips.moved:
		t = "Shift: steps of 15 degrees. Esc: as it was" if ed.grips.mode == "turn" else "Esc: as it was" if ed.grips.mode == "size" else "Shift: whole metres. Esc: as it was"
	_hint.text = t


func wait(t: String) -> void:
	if _wait:
		_wait.queue_free()
		_wait = null
	if t == "":
		return
	_wait = ColorRect.new()
	(_wait as ColorRect).color = Color(SliceUi.SHADE, 0.75)
	_wait.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_wait)
	var l := SliceUi.label(_wait, t, SliceUi.title_font(), 44, SliceUi.LEAF_LIT)
	l.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


# ------------------------------------------------------------------ the help card
const CARD := [["Move the view", "right button and drag, or W A S D"], ["Turn the view", "wheel button and drag, or Q and E"], ["Nearer, farther", "roll the wheel"], ["Straight view", "Home"],
	["Choose many", "Ctrl and click, or drag a box"], ["All of a kind", "right click on one of them"], ["Turn, size", "R,   + and -"], ["Another, take away", "Ctrl D,   Delete"],
	["Undo, do again", "Ctrl Z,   Ctrl Y"], ["Generate, play", "G,   F5"], ["Play from here", "F6"]]
var _card: PanelContainer


func _make_card() -> void:
	var ask := _button(" ? ", func(): show_card(not SliceDesk.card), "The controls (H)")
	ask.add_theme_stylebox_override("normal", _box(Color(SliceUi.SHADE, 0.9), 20))
	ask.anchor_top = 1.0
	ask.anchor_bottom = 1.0
	ask.offset_left = LEFT + 24
	ask.offset_right = LEFT + 64
	ask.offset_top = -54
	ask.offset_bottom = -14
	add_child(ask)
	_card = PanelContainer.new()
	add_child(_card)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 1)
	_card.add_child(grid)
	for q in CARD:
		SliceUi.label(grid, q[0], SliceUi.body_font(), 18, SliceUi.GOLD)
		SliceUi.label(grid, q[1], SliceUi.body_font(), 18, SliceUi.IVORY)
	_card.anchor_top = 1.0
	_card.anchor_bottom = 1.0
	_card.offset_left = LEFT + 24
	_card.offset_top = -64
	_card.offset_bottom = -64
	_card.grow_vertical = GROW_DIRECTION_BEGIN


func show_card(yes: bool) -> void:
	SliceDesk.card = yes
	_card.visible = yes


## A name for the level, before it is saved for the first time or goes on as another one.
func name_it(another := false, then := Callable()) -> void:
	var list := _page("name", "Save as another level" if another else "What is it called?")
	if not another:
		_words(list, "From now on it is saved by itself. The name can be changed later.")
	var e := LineEdit.new()
	e.text = ed.d.name if not another else "%s, second try" % ed.d.name
	list.add_child(e)
	e.select_all()
	e.grab_focus()
	var go := func():
		var called := e.text.strip_edges()
		if called == "":
			return
		e.release_focus()
		close_page()
		ed._end_path()
		ed._flush()
		ed.d.name = called
		SliceDesk.remember(ed.d) # the file is called after it
		if another:
			if SliceDesk.save_as(called):
				say("Saved as %s. The other one is as it was saved last" % called)
			ed.d = SliceDesk.now()
			ed.refresh()
		elif ed.save() and then.is_valid():
			then.call()
			return
		show_thing()
	e.text_submitted.connect(func(_t): go.call())
	list.get_meta("foot").add_child(_button("  Save  ", go))


# ------------------------------------------------------------------ pages over the land
func _page(name_: String, title: String, wide := 720.0) -> VBoxContainer:
	close_page()
	page = name_
	_over = ColorRect.new()
	(_over as ColorRect).color = Color(0, 0, 0, 0.35)
	_over.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_over)
	var box := PanelContainer.new()
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.offset_left = -wide / 2.0
	box.offset_right = wide / 2.0
	box.offset_top = 110
	box.custom_minimum_size.y = 200
	_over.add_child(box)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	box.add_child(col)
	SliceUi.label(col, title, SliceUi.title_font(), 32, SliceUi.GOLD)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(wide - 30.0, clampf(size.y - 340.0, 300.0, 620.0))
	col.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 7)
	scroll.add_child(list)
	var foot := HBoxContainer.new()
	foot.name = "Foot"
	foot.add_theme_constant_override("separation", 8)
	col.add_child(foot)
	foot.add_child(_button("  Close  ", close_page, "Esc"))
	list.set_meta("foot", foot)
	return list


func close_page() -> void:
	if _over:
		_over.queue_free()
	_over = null
	page = ""


func _words(to: Control, t: String, col := SliceUi.IVORY) -> Label:
	var l := SliceUi.label(to, t, SliceUi.body_font(), 20, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	return l


## His version takes the place of the level it was made from, in the journey (own_levels.gd).
func into_game() -> void:
	var from: String = ed.d.get("from", "")
	if SliceChapters.of(from) == 0:
		var no := _page("into_game", "Use my version in the game")
		_words(no, "This level was not made from a level of the journey, so it has no place there. Choose one under \"The game's levels\" on the page Level builder, change it, and come back here.")
		return
	if SliceDesk.id == "":
		name_it(false, into_game)
		return
	if not ed.save():
		return
	wait("Looking whether it can be finished")
	for i in 2:
		await get_tree().process_frame
	var bad := ed.check().filter(func(q): return q.bad)
	wait("")
	if not bad.is_empty():
		checks()
		say("This version cannot be finished yet, so the game keeps its own. What must be mended is in red")
		return
	var text: String = SliceDesk.steps[SliceDesk.at]
	var list := _page("into_game", "Use my version in the game")
	_words(list, "From now on \"%s\" in the journey is your version. The original is kept and is never changed: you can bring it back at any time, here or on the page Levels." % SlicePlan.open(from, true).title)
	_words(list, "What you change later comes into the game when you choose this again.")
	var sure := SliceOwnLevels.was_finished(text)
	if sure:
		_words(list, "You have played this version from its start to its end: it can be finished.", SliceUi.GREEN)
	else:
		_words(list, "You have not played this version to its end yet. Nothing wrong was found, but only playing it shows that it can really be finished.", Color("ffb09a"))
	var foot: Control = list.get_meta("foot")
	if not sure:
		foot.add_child(_button("  Play it first  ", func():
			close_page()
			ed.play()))
	if SliceOwnLevels.has(from):
		_words(list, "A version of yours is in the game now.", SliceUi.GOLD)
		foot.add_child(_button("  Bring the original back  ", func():
			close_page()
			say("The original is back in the game. Your version stays here in the builder" if SliceOwnLevels.back(from) else "This could not be saved. Is the disk full?")))
	foot.add_child(_golden("  Use my version  ", func():
		close_page()
		say("Your version is in the game now" if SliceOwnLevels.use(from, text, SliceDesk.id) else "This could not be saved, and the game keeps its own. Is the disk full?"), ""))


func checks(playing := false) -> void:
	var found := ed.check()
	var list := _page("checks", "Before you play it" if playing else "What a careful friend would say")
	if found.is_empty():
		_words(list, "Nothing. Everything can be reached and the level can be finished.", SliceUi.GREEN)
	found.sort_custom(func(a, b): return a.bad and not b.bad)
	for q in found:
		var b := _button(("Mend:  " if q.bad else "Perhaps:  ") + q.says, func():
			close_page()
			if q.at is Array:
				ed.focus = Vector2(q.at[0], q.at[1])
				for t in ed.things:
					if t.at().distance_to(ed.focus) < 0.3:
						ed.choose(t))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_color_override("font_color", Color("ffb09a") if q.bad else SliceUi.IVORY)
		list.add_child(b)
	if playing:
		list.get_meta("foot").add_child(_button("  Play it all the same  ", func():
			close_page()
			ed._go_play()))


## Every change in words, the newest on top; a click goes back to how it was then. Older copies lie on a page of their own.
func history() -> void:
	ed._end_path()
	ed._flush()
	var list := _page("history", "History")
	_words(list, "Click a line, and the level is as it was after that change. Nothing is lost: you can come back the same way.")
	var from_ := maxi(SliceDesk.steps.size() - 80, 1)
	var before: Variant = JSON.parse_string(SliceDesk.steps[from_ - 1])
	var lines := [[from_ - 1, "The beginning" if from_ == 1 else "Before that"]]
	for k in range(from_, SliceDesk.steps.size()):
		var now: Variant = JSON.parse_string(SliceDesk.steps[k])
		lines.append([k, SliceEditorHistory.tell(before, now) if before is Dictionary and now is Dictionary else "A change"])
		before = now
	lines.reverse()
	for q in lines:
		var b := _button(q[1] + ("      (now)" if q[0] == SliceDesk.at else ""), func():
			close_page()
			SliceDesk.go_to(q[0])
			ed.arrived())
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if q[0] == SliceDesk.at:
			b.add_theme_color_override("font_color", SliceUi.GOLD)
		elif q[0] > SliceDesk.at:
			b.add_theme_color_override("font_color", Color(SliceUi.IVORY, 0.5))
		list.add_child(b)
	list.get_meta("foot").add_child(_button("  Older copies  ", copies))


func copies() -> void:
	var list := _page("copies", "Older copies")
	var all := SliceDesk.past()
	if all.is_empty():
		_words(list, "There are none yet. One is kept every few minutes while you work, and one each time you press Ctrl S.")
	for f: String in all:
		list.add_child(_button(f.trim_suffix(".json").left(16).replace("-", ".") .insert(10, "  "), func():
			close_page()
			ed._flush()
			if SliceDesk.bring_back(f):
				ed.arrived()
				say("Brought back. Undo returns to what you had"),
			"Bring this one back"))
	list.get_meta("foot").add_child(_button("  Open the folder  ", func(): OS.shell_open(ProjectSettings.globalize_path(SlicePlan.dir))))


func ask_to_leave() -> void:
	if SliceDesk.by_itself and SliceDesk.steps.size() + int(SliceDesk.id != "") > 1:
		ed._end_path()
		ed._flush()
		if SliceDesk.save():
			return ed.leave()
	if not SliceDesk.changed() or SliceDesk.id == "" and SliceDesk.steps.size() == 1:
		return ed.leave()
	var list := _page("leave", "Leave the editor?")
	_words(list, "\"%s\" has changes that are not saved." % ed.d.name)
	var foot: Control = list.get_meta("foot")
	foot.add_child(_button("  Leave without saving  ", ed.leave))
	foot.add_child(_button("  Save and leave  ", func():
		if SliceDesk.id == "":
			name_it(false, ed.leave)
		elif ed.save():
			ed.leave()))


func help() -> void:
	var list := _page("help", "How to make a level")
	for t in ["1.  Open Land on the left. Raise and lower the ground, draw a river and a road, and go over hard edges with Smooth. What you draw waits as coloured strokes.",
		"2.  Press Generate (or G). Everything that waited is made at once. Do it as often or as seldom as you like; Play does it by itself.",
		"3.  Stand a few big trees and temples where the eye should go. The jungle between them grows by itself.",
		"4.  Under Enemies, put down a camp or single rakshasas. The orange edge shows how far each of them notices you. Click one to make him easy or hard, to turn him, or to let him walk a round. A right click chooses all of his kind.",
		"5.  Under Goals and puzzles are the finish, the lamp shrines (he wakes there after a fall) and the story steps. Gold arrows show what comes after what.",
		"6.  Several things at once: hold Ctrl and click, or drag a box over the land. Arrows move them, the ring turns them, the green knob makes them bigger.",
		"7.  Write a note on the map for whatever the builder cannot do, and your ideas in the Notebook.",
		"8.  Play, or F5. While playing, 1 to 9 choose a god's power, F6 hides or shows what the rakshasas notice, F7 begins the boss battle again, and F5 brings you back.",
		"9.  When Claude should work on it, press Ready for Claude, and tell Claude: work on my level, and its name.",
		"The level saves by itself. Every change can be undone, also tomorrow: More, History."]:
		_words(list, t)
