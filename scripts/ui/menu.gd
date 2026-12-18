extends CanvasLayer
## Main menu, chapter select and the level list of each chapter.
## Pages: "title" (main menu), "chapters", "chapter:<n>".

var main: Node
var root: Control
var page := "title"
var hero: Figure3D
var _deco: Control
var _hero_t := 0.0
const INK := Color("2b1d14")
const PAPER := Color("fffdf4")


func open(p: String) -> void:
	if p == "levels":
		p = "chapters"
	page = p
	Sfx.play_music("menu")
	if root:
		root.queue_free()
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = Game.ui_theme()
	add_child(root)
	_deco = Control.new()
	_deco.set_anchors_preset(Control.PRESET_FULL_RECT)
	_deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_deco.draw.connect(func(): _draw_deco(_deco))
	root.add_child(_deco)
	if hero == null:
		hero = Figure3D.new(Game.char_style("angada"), "", 4.0)
		add_child(hero)
	if page == "chapters":
		_chapters()
	elif page.begins_with("chapter:"):
		_chapter(int(page.substr(8)))
	else:
		_title()


func _process(dt: float) -> void:
	_hero_t += dt
	if _deco:
		_deco.queue_redraw()


# ------------------------------------------------------------------ background
func _draw_deco(c: Control) -> void:
	var s := c.size
	# sky, hills, river and jungle (all still; only Angada and the leaves move)
	c.draw_rect(Rect2(Vector2.ZERO, s), Color("f6d28a"))
	c.draw_circle(Vector2(s.x * 0.18, s.y * 0.2), 70, Color("ffe7a8"))
	c.draw_circle(Vector2(s.x * 0.18, s.y * 0.2), 52, Color("fff4d0"))
	var hills := PackedVector2Array([Vector2(0, s.y * 0.55)])
	for i in 13:
		hills.append(Vector2(s.x * i / 12.0, s.y * (0.42 + 0.06 * sin(i * 1.7))))
	hills.append(Vector2(s.x, s.y * 0.55))
	c.draw_colored_polygon(hills, Color("8bb84a"))
	hills.append(hills[0])
	c.draw_polyline(hills, INK, 4.0, true)
	c.draw_rect(Rect2(0, s.y * 0.55, s.x, s.y * 0.45), Color("a9d133"))
	c.draw_line(Vector2(0, s.y * 0.55), Vector2(s.x, s.y * 0.55), INK, 4.0)
	var river := PackedVector2Array()
	for i in 21:
		river.append(Vector2(s.x * (0.55 + 0.25 * i / 20.0) + sin(i * 0.6) * 30.0, s.y * (0.55 + 0.45 * i / 20.0)))
	c.draw_polyline(river, INK, 74.0)
	c.draw_polyline(river, Color("55bde6"), 64.0)
	for i in 8:
		var x := fmod(i * 241.0 + 40.0, s.x)
		var y := s.y * 0.56 + fmod(i * 53.0, 50.0)
		Look.tree(c, Vector2(x, y), ["banyan", "mango", "neem", "sal"][i % 4], 1.1, sin(Game.clock * 1.1 + i) * 1.5)
	if page == "title" and hero:
		# Angada: idles, sometimes swings the gada
		var cyc := fmod(_hero_t, 5.0)
		var pose := {"face": Vector2(0.55, 1.0), "moving": false}
		if cyc > 4.2:
			pose.arm = -2.4 + (cyc - 4.2) / 0.8 * 3.0
		hero.pose_to(pose)
		hero.draw_on(c, Vector2(s.x * 0.27, s.y * 0.93), false, 3.0)
	for i in 3:
		var x2 := s.x * (0.04 + i * 0.47)
		Look.tree(c, Vector2(x2, s.y + 30), ["banyan", "sal", "mango"][i], 1.9, sin(Game.clock * 0.9 + i) * 2.0)


# ------------------------------------------------------------------ helpers
func _panel(rect: Rect2) -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Options.paper_box(22))
	p.position = rect.position
	p.custom_minimum_size = rect.size
	root.add_child(p)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	p.add_child(box)
	return box


func _label(box: Control, text: String, size: int, align := HORIZONTAL_ALIGNMENT_CENTER, col := INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	box.add_child(l)
	return l


func _btn(box: Control, text: String, cb: Callable, size := 30) -> Button:
	var b := Options.menu_button(text, size)
	b.pressed.connect(func(): Sfx.play("click"); cb.call())
	box.add_child(b)
	return b


func _next_level() -> Dictionary:
	for lv in Game.levels:
		if not Game.progress.done.has(lv.file):
			return lv
	return Game.levels[0] if Game.levels.size() else {}


# ------------------------------------------------------------------ main menu
func _title() -> void:
	var vs := Vector2(1600, 900)
	var title := Label.new()
	title.text = "VANARA"
	title.add_theme_font_size_override("font_size", 150)
	title.add_theme_color_override("font_color", Color("fff4d8"))
	title.add_theme_color_override("font_outline_color", INK)
	title.add_theme_constant_override("outline_size", 26)
	title.position = Vector2(vs.x * 0.5, 30)
	root.add_child(title)
	var sub := Label.new()
	sub.text = "The Ramayana, as Angada, prince of Kishkindha"
	sub.add_theme_font_size_override("font_size", 30)
	sub.add_theme_color_override("font_color", INK)
	sub.position = Vector2(vs.x * 0.5 + 10, 210)
	root.add_child(sub)
	var box := _panel(Rect2(vs.x * 0.56, 270, 520, 0))
	var nxt := _next_level()
	var started: bool = Game.progress.done.size() > 0
	var first: Button
	if started and not nxt.is_empty():
		first = _btn(box, "Continue", func(): main.play_level(nxt.file), 34)
		_label(box, "Next: %d. %s" % [nxt.number, nxt.name], 20, HORIZONTAL_ALIGNMENT_CENTER, Color("6b4423"))
	var ng := _btn(box, "New game", _new_game, 34 if not started else 30)
	if first == null:
		first = ng
	_btn(box, "Chapter select", func(): open("chapters"))
	_btn(box, "Options", func(): root.add_child(Options.make(Callable())))
	_btn(box, "Level editor", func(): main.open_editor(Game.levels[0].file if Game.levels.size() else ""))
	_btn(box, "Quit", func(): get_tree().quit())
	_label(box, "v%s  ·  Bhakti %d  ·  %d of %d levels done" % [Game.VERSION, Game.bhakti_level(), Game.progress.done.size(), Game.levels.size()], 18, HORIZONTAL_ALIGNMENT_CENTER, Color("6b4423"))
	first.grab_focus()


func _new_game() -> void:
	if Game.progress.done.is_empty():
		main.play_level(Game.levels[0].file)
		return
	var ov := Control.new()
	ov.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(ov)
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.07, 0.04, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	ov.add_child(dim)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Options.paper_box(22))
	p.position = Vector2(540, 300)
	p.custom_minimum_size = Vector2(520, 0)
	ov.add_child(p)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	p.add_child(box)
	_label(box, "Start a new game?", 36)
	_label(box, "Your finished levels, Bhakti, powers and crafted weapons will be erased. Your options are kept.", 22)
	var yes := _btn(box, "Yes, start over", func():
		var keep: Dictionary = Game.progress.settings.duplicate()
		Game.reset_progress()
		Game.progress.settings = keep
		Game.save_progress()
		main.play_level(Game.levels[0].file))
	var no := _btn(box, "No, go back", func(): ov.queue_free())
	no.grab_focus()
	yes.add_theme_color_override("font_color", Color("a02a1a"))


# ------------------------------------------------------------------ chapter select
func _chapter_levels(ch: int) -> Array:
	var out := []
	for lv in Game.levels:
		if int(lv.chapter) == ch:
			out.append(lv)
	return out


func _top_bar(box: VBoxContainer, title: String, back: Callable) -> void:
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 20)
	box.add_child(top)
	var b := Options.menu_button("< Back", 24)
	b.custom_minimum_size = Vector2(140, 50)
	b.pressed.connect(func(): Sfx.play("click"); back.call())
	top.add_child(b)
	var h := Label.new()
	h.text = title
	h.add_theme_font_size_override("font_size", 40)
	h.add_theme_color_override("font_color", INK)
	top.add_child(h)


func _chapters() -> void:
	var box := _panel(Rect2(90, 60, 1420, 780))
	_top_bar(box, "Chapter select", func(): open("title"))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 18)
	box.add_child(grid)
	var chapters: Dictionary = Game.catalog.get("chapters", {})
	var first: Button
	var blurbs := {
		"1": "Kishkindha's forests: Vali's training, Sugriva, the search parties set out.",
		"2": "South through caves, deserts and haunted woods; Swayamprabha and Sampati.",
		"3": "The great ocean: Hanuman's leap, Lanka's gardens and the burning city.",
		"4": "Nala's bridge of floating stones, with every creature helping.",
		"5": "The war of Lanka: Kumbhakarna, Indrajit and the ten-headed king.",
		"6": "Home: the flying chariot, Bharata's welcome and the return to Kishkindha.",
	}
	for k in chapters:
		var ch := int(k)
		var lvls := _chapter_levels(ch)
		var done := 0
		for lv in lvls:
			if Game.progress.done.has(lv.file):
				done += 1
		var b := Options.menu_button("", 26)
		b.custom_minimum_size = Vector2(450, 320)
		b.clip_text = true
		var v := VBoxContainer.new()
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.offset_left = 22
		v.offset_right = -22
		v.offset_top = 18
		v.offset_bottom = -18
		b.add_child(v)
		_label(v, "Chapter %d" % ch, 26, HORIZONTAL_ALIGNMENT_LEFT, Color("6b4423")).mouse_filter = Control.MOUSE_FILTER_IGNORE
		_label(v, str(chapters[k]), 36, HORIZONTAL_ALIGNMENT_LEFT).mouse_filter = Control.MOUSE_FILTER_IGNORE
		_label(v, str(blurbs.get(k, "")), 21, HORIZONTAL_ALIGNMENT_LEFT, Color("4a3a2a")).mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sp := Control.new()
		sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(sp)
		_label(v, "Levels %d to %d   ·   %d of %d done" % [lvls[0].number if lvls.size() else 0, lvls[-1].number if lvls.size() else 0, done, lvls.size()], 22, HORIZONTAL_ALIGNMENT_LEFT).mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bar := ProgressBar.new()
		bar.max_value = maxi(1, lvls.size())
		bar.value = done
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 14)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(bar)
		b.pressed.connect(func(): Sfx.play("click"); open("chapter:%d" % ch))
		grid.add_child(b)
		if first == null:
			first = b
	_label(box, "Every chapter is open in this test build.", 20, HORIZONTAL_ALIGNMENT_CENTER, Color("6b4423"))
	if first:
		first.grab_focus()


func _chapter(ch: int) -> void:
	var chapters: Dictionary = Game.catalog.get("chapters", {})
	var box := _panel(Rect2(90, 60, 1420, 780))
	_top_bar(box, "Chapter %d: %s" % [ch, chapters.get(str(ch), "")], func(): open("chapters"))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1360, 660)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	scroll.add_child(grid)
	var first: Button
	var srcs := {"valmiki": "Valmiki", "later": "Later tradition", "side": "Side story"}
	for lv in _chapter_levels(ch):
		var done: bool = Game.progress.done.has(lv.file)
		var data: Variant = Game.load_level(lv.file)
		var src := ""
		if data is Dictionary:
			src = str(data.get("source", ""))
		var label := "%s%d. %s" % ["✓ " if done else "", lv.number, lv.name]
		if src != "":
			label += "\n" + str(srcs.get(src.to_lower(), src))
		var b := Options.menu_button(label, 22)
		b.custom_minimum_size = Vector2(440, 92)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		var f: String = lv.file
		b.pressed.connect(func(): Sfx.play("click"); main.play_level(f))
		grid.add_child(b)
		if first == null:
			first = b
	if first:
		first.grab_focus()


func _unhandled_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("pause") and root:
		for c in root.get_children():
			if c is Options:
				return
		if page.begins_with("chapter:"):
			open("chapters")
		elif page == "chapters":
			open("title")
