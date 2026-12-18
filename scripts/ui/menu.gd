extends CanvasLayer
## Title screen and the list of all 100 levels.

var main: Node
var root: Control
const INK := Color("2b1d14")
const PAPER := Color("fffdf4")


func open(page: String) -> void:
	if root:
		root.queue_free()
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = Game.ui_theme()
	add_child(root)
	var bg := ColorRect.new()
	bg.color = Color("a9d133")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var deco := Control.new()
	deco.set_anchors_preset(Control.PRESET_FULL_RECT)
	deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deco.draw.connect(func(): _draw_deco(deco))
	root.add_child(deco)
	var t := Timer.new()
	t.wait_time = 0.1
	t.autostart = true
	t.timeout.connect(deco.queue_redraw)
	root.add_child(t)
	if page == "levels":
		_levels()
	else:
		_title()


func _draw_deco(c: Control) -> void:
	var s := c.size
	for i in 9:
		var x := fmod(i * 397.0, s.x)
		var y := s.y - 40.0 - fmod(i * 131.0, 160.0)
		Look.tree(c, Vector2(x, y), ["banyan", "mango", "neem", "palm", "sal", "ashoka"][i % 6], 1.3, sin(Game.clock * 1.3 + i) * 2.0)
	var pose := {"face": Vector2(1, 0.2), "walk": Game.clock * 8.0, "moving": true}
	Look.stick(c, Vector2(fmod(Game.clock * 120.0, s.x + 200) - 100, s.y - 70), Game.char_style("angada"), pose)


func _panel(min_size: Vector2) -> VBoxContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = PAPER
	sb.border_color = INK
	sb.set_border_width_all(5)
	sb.set_corner_radius_all(22)
	sb.set_content_margin_all(28)
	p.add_theme_stylebox_override("panel", sb)
	p.custom_minimum_size = min_size
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	root.add_child(p)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	p.add_child(box)
	return box


func _label(box: Control, text: String, size: int, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", INK)
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	box.add_child(l)
	return l


func _btn(box: Control, text: String, cb: Callable, size := 28) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.custom_minimum_size = Vector2(0, 54)
	b.pressed.connect(func(): Sfx.play("click"); cb.call())
	box.add_child(b)
	return b


func _title() -> void:
	var box := _panel(Vector2(620, 0))
	_label(box, "VANARA", 84)
	_label(box, "The Ramayana, as Angada, prince of Kishkindha", 24)
	var next := ""
	for lv in Game.levels:
		if not Game.progress.done.has(lv.file):
			next = lv.file
			break
	if next != "":
		var name := ""
		for lv in Game.levels:
			if lv.file == next:
				name = "%d. %s" % [lv.number, lv.name]
		_btn(box, "Play: " + name, func(): main.play_level(next)).grab_focus()
	_btn(box, "All levels (100)", func(): open("levels"))
	_btn(box, "Level editor", func(): main.open_editor(Game.levels[0].file if Game.levels.size() else ""))
	var snd := _btn(box, "Sound: " + ("on" if Game.progress.settings.get("sound", true) else "off"), func(): pass)
	snd.pressed.connect(func():
		Game.progress.settings.sound = not Game.progress.settings.get("sound", true)
		Game.save_progress()
		snd.text = "Sound: " + ("on" if Game.progress.settings.sound else "off"))
	_btn(box, "Reset saved progress", func(): Game.reset_progress(); open("title"), 20)
	_btn(box, "Quit", func(): get_tree().quit())
	_label(box, "v%s  ·  Bhakti %d  ·  %d levels done" % [Game.VERSION, Game.bhakti_level(), Game.progress.done.size()], 18)


func _levels() -> void:
	var box := _panel(Vector2(1300, 780))
	var top := HBoxContainer.new()
	box.add_child(top)
	var back := Button.new()
	back.text = "< Back"
	back.add_theme_font_size_override("font_size", 24)
	back.pressed.connect(func(): open("title"))
	top.add_child(back)
	var h := Label.new()
	h.text = "   All levels  (every level is open in this test build)"
	h.add_theme_font_size_override("font_size", 32)
	h.add_theme_color_override("font_color", INK)
	top.add_child(h)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1240, 680)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var chapters: Dictionary = Game.catalog.get("chapters", {})
	var cur_ch := -1
	var grid: GridContainer
	var first_btn: Button
	for lv in Game.levels:
		if lv.chapter != cur_ch:
			cur_ch = lv.chapter
			_label(list, "Chapter %d: %s" % [cur_ch, chapters.get(str(cur_ch), "")], 30, HORIZONTAL_ALIGNMENT_LEFT)
			grid = GridContainer.new()
			grid.columns = 4
			grid.add_theme_constant_override("h_separation", 8)
			grid.add_theme_constant_override("v_separation", 8)
			list.add_child(grid)
		var done: bool = Game.progress.done.has(lv.file)
		var b := Button.new()
		b.text = ("✓ " if done else "") + "%d. %s" % [lv.number, lv.name]
		b.custom_minimum_size = Vector2(300, 48)
		b.add_theme_font_size_override("font_size", 20)
		b.clip_text = true
		var f: String = lv.file
		b.pressed.connect(func(): Sfx.play("click"); main.play_level(f))
		grid.add_child(b)
		if first_btn == null:
			first_btn = b
	if first_btn:
		first_btn.grab_focus()


func _unhandled_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("pause") and root and root.get_child_count() > 0:
		open("title")
