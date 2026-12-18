extends CanvasLayer
## The level editor. Paint ground, place and move things, write the level's
## story steps, then save. Every save keeps the previous version in
## levels/_history/, so nothing is ever lost.
##
## Keys: V select, B paint, P place, X delete, Ctrl+Z undo, Ctrl+Y redo,
## Ctrl+S save, Ctrl+D duplicate, F5 playtest, G grid snap,
## right or middle mouse drag = move the view, mouse wheel = zoom.

var main: Node
var world: World
var file := ""
var dirty := false
var tool := "select"
var paint_kind := "low"
var paint_r := 80.0
var place_type := "tree"
var place_variant := ""
var snap := false
var selected: Ent = null
var dragging := false
var drag_off := Vector2.ZERO
var stroke: Dictionary = {}
var panning := false
var pan_from := Vector2.ZERO
var undo_stack: Array = []
var redo_stack: Array = []
var _refresh_t := 0.0
var _last_paint := Vector2.INF

var ui: Control
var status: Label
var title_lbl: Label
var inspector: VBoxContainer
var tool_buttons := {}
var kind_opt: OptionButton
var radius_sl: HSlider
var type_opt: OptionButton
var variant_opt: OptionButton
var popup: PanelContainer
var cursor: Control
const INK := Color("2b1d14")


static func new_level_data() -> Dictionary:
	return {
		"format": 1, "id": "new_level", "number": 999, "chapter": 1, "name": "New level",
		"summary": "", "source": "Side story", "biome": "kishkindha",
		"size": [2000, 1400], "cliff_height": 48, "base": "cliff",
		"terrain": [{"kind": "low", "r": 260, "points": [[500, 700], [1500, 700]]}],
		"entities": [{"type": "player_start", "x": 500, "y": 700}, {"type": "exit", "x": 1500, "y": 700, "w": 120, "h": 120, "tag": "exit"}],
		"story": [{"objective": "Reach the exit", "hint": "Walk east", "when": "reach:exit"}],
		"lore": {"title": "", "text": ""},
	}


func begin(f: String, keep_dirty := false) -> void:
	file = f
	dirty = keep_dirty
	layer = 15
	_build_ui()
	_center_camera()
	_update_title()


func _center_camera() -> void:
	world.cam.position = Vector2(world.terrain.size) / 2.0
	world.cam.zoom = Vector2.ONE * clampf(1500.0 / world.terrain.size.x, 0.35, 1.0)
	world.cam.limit_left = -2000
	world.cam.limit_top = -2000
	world.cam.limit_right = world.terrain.size.x + 2000
	world.cam.limit_bottom = world.terrain.size.y + 2000


# ------------------------------------------------------------------ UI
func _build_ui() -> void:
	ui = Control.new()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.theme = Game.ui_theme()
	add_child(ui)
	cursor = Control.new()
	cursor.set_anchors_preset(Control.PRESET_FULL_RECT)
	cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cursor.draw.connect(_draw_cursor)
	ui.add_child(cursor)
	# top bar
	var top := _bar(Vector2(0, 0), Vector2(1, 0), 50)
	title_lbl = Label.new()
	title_lbl.add_theme_font_size_override("font_size", 22)
	title_lbl.custom_minimum_size = Vector2(330, 0)
	top.add_child(title_lbl)
	for b in [["New", _new], ["Open", _open_dialog], ["Save", _save], ["Save as", _save_as], ["Undo", undo], ["Redo", redo],
			["Level settings", _settings_dialog], ["Story steps", _story_dialog], ["Check level", _validate], ["Playtest (F5)", _playtest], ["Help", _help], ["Exit", _exit]]:
		var btn := Button.new()
		btn.text = b[0]
		btn.add_theme_font_size_override("font_size", 18)
		btn.pressed.connect(b[1])
		top.add_child(btn)
	# left tool panel
	var left := _side(true)
	_head(left, "Tools")
	for t in [["select", "Select / move (V)"], ["paint", "Paint ground (B)"], ["place", "Place things (P)"], ["delete", "Delete (X)"]]:
		var b := Button.new()
		b.text = t[1]
		b.toggle_mode = true
		b.add_theme_font_size_override("font_size", 18)
		var id: String = t[0]
		b.pressed.connect(func(): set_tool(id))
		left.add_child(b)
		tool_buttons[id] = b
	_head(left, "Ground to paint")
	kind_opt = OptionButton.new()
	for k in Terrain.KIND_NAMES:
		kind_opt.add_item(Terrain.KIND_LABELS[k])
	kind_opt.select(Terrain.KIND_NAMES.find(paint_kind))
	kind_opt.item_selected.connect(func(i): paint_kind = Terrain.KIND_NAMES[i]; set_tool("paint"))
	left.add_child(kind_opt)
	var rl := Label.new()
	rl.text = "Brush size"
	left.add_child(rl)
	radius_sl = HSlider.new()
	radius_sl.min_value = 16
	radius_sl.max_value = 400
	radius_sl.value = paint_r
	radius_sl.value_changed.connect(func(v): paint_r = v)
	left.add_child(radius_sl)
	_head(left, "Thing to place")
	type_opt = OptionButton.new()
	var types: Dictionary = Game.catalog.get("types", {})
	for t in types:
		type_opt.add_item(str(types[t].get("label", t)))
		type_opt.set_item_metadata(type_opt.item_count - 1, t)
	type_opt.item_selected.connect(func(i): place_type = type_opt.get_item_metadata(i); _fill_variants(); set_tool("place"))
	left.add_child(type_opt)
	variant_opt = OptionButton.new()
	variant_opt.item_selected.connect(func(i): place_variant = variant_opt.get_item_text(i); set_tool("place"))
	left.add_child(variant_opt)
	_fill_variants()
	var sn := CheckBox.new()
	sn.text = "Snap to grid (G)"
	sn.toggled.connect(func(on): snap = on)
	left.add_child(sn)
	# right inspector
	var right := _side(false)
	_head(right, "Selected")
	inspector = VBoxContainer.new()
	right.add_child(inspector)
	# status bar
	var bot := _bar(Vector2(0, 1), Vector2(1, 1), 34)
	status = Label.new()
	status.add_theme_font_size_override("font_size", 17)
	bot.add_child(status)
	set_tool("select")
	_inspect(null)


func _style(fill := Color("fffdf4")) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = INK
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(8)
	return sb


func _bar(a0: Vector2, a1: Vector2, h: float) -> HBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _style())
	p.anchor_left = a0.x
	p.anchor_right = a1.x
	p.anchor_top = a0.y
	p.anchor_bottom = a1.y
	if a0.y > 0.5:
		p.offset_top = -h
	else:
		p.offset_bottom = h
	ui.add_child(p)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	p.add_child(hb)
	return hb


func _side(left: bool) -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _style())
	p.anchor_top = 0
	p.anchor_bottom = 1
	p.offset_top = 58
	p.offset_bottom = -42
	if left:
		p.anchor_left = 0
		p.anchor_right = 0
		p.offset_right = 250
	else:
		p.anchor_left = 1
		p.anchor_right = 1
		p.offset_left = -320
	ui.add_child(p)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p.add_child(sc)
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 6)
	sc.add_child(vb)
	return vb


func _head(box: Control, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", Color("b5452c"))
	box.add_child(l)


func _fill_variants() -> void:
	variant_opt.clear()
	var vs: Dictionary = Game.catalog.get(place_type + "_variants", {})
	for v in vs:
		variant_opt.add_item(v)
	variant_opt.visible = vs.size() > 0
	place_variant = variant_opt.get_item_text(0) if vs.size() > 0 else ""


func set_tool(t: String) -> void:
	tool = t
	for k in tool_buttons:
		tool_buttons[k].button_pressed = k == t


func _update_title() -> void:
	title_lbl.text = ("* " if dirty else "") + (file if file != "" else "(new level, not saved)")


func _over_ui(pos: Vector2) -> bool:
	if popup and popup.visible and popup.get_global_rect().has_point(pos):
		return true
	for c in ui.get_children():
		if c is PanelContainer and c.visible and c.get_global_rect().has_point(pos):
			return true
	return false


# ------------------------------------------------------------------ input
func _process(dt: float) -> void:
	_refresh_t -= dt
	var mw := world.get_global_mouse_position()
	var k := world.terrain.kind(mw)
	status.text = "x %d  y %d   ground: %s   tool: %s   |  Wheel: zoom   Right-drag: move view   Ctrl+S save   Ctrl+Z undo   F5 playtest" % [mw.x, mw.y, Terrain.KIND_NAMES[k], tool]
	# keyboard panning
	if not _typing():
		var v := Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down"))
		world.cam.position += v * 900.0 * dt / world.cam.zoom.x
	cursor.queue_redraw()


func _typing() -> bool:
	var f := get_viewport().gui_get_focus_owner()
	return f is LineEdit or f is TextEdit or f is SpinBox


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if _typing():
			return
		var ctrl: bool = ev.ctrl_pressed or ev.meta_pressed
		match ev.keycode:
			KEY_Z when ctrl: undo()
			KEY_Y when ctrl: redo()
			KEY_S when ctrl: _save()
			KEY_D when ctrl: _duplicate()
			KEY_V: set_tool("select")
			KEY_B: set_tool("paint")
			KEY_P: set_tool("place")
			KEY_X: set_tool("delete")
			KEY_G: snap = not snap
			KEY_F5: _playtest()
			KEY_DELETE, KEY_BACKSPACE: _delete_selected()
			KEY_ESCAPE:
				if popup and popup.visible:
					popup.visible = false
				else:
					_inspect(null)
			_: return
		get_viewport().set_input_as_handled()
		return
	if ev is InputEventMouseButton:
		if _over_ui(ev.position):
			return
		var mw := world.get_global_mouse_position()
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP and ev.pressed:
			_zoom(1.12, mw)
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN and ev.pressed:
			_zoom(1 / 1.12, mw)
		elif ev.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
			panning = ev.pressed
			pan_from = ev.position
		elif ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed:
				_press(_snap(mw))
			else:
				_release(_snap(mw))
		get_viewport().set_input_as_handled()
	elif ev is InputEventMouseMotion:
		if panning:
			world.cam.position -= ev.relative / world.cam.zoom.x
		var mw2 := _snap(world.get_global_mouse_position())
		if dragging and selected:
			selected.data.x = roundi(mw2.x + drag_off.x)
			selected.data.y = roundi(mw2.y + drag_off.y)
			selected.setup()
		if not stroke.is_empty():
			if mw2.distance_to(_last_paint) > maxf(10.0, paint_r * 0.3):
				stroke.points.append([roundi(mw2.x), roundi(mw2.y)])
				var seg := {"kind": stroke.kind, "r": stroke.r, "points": [[_last_paint.x, _last_paint.y], [mw2.x, mw2.y]]}
				world.terrain.paint_stroke(seg)
				_last_paint = mw2
				if _refresh_t <= 0.0:
					_refresh_t = 0.12
					world.terrain.refresh()


func _snap(p: Vector2) -> Vector2:
	return p.snapped(Vector2(16, 16)) if snap else p


func _zoom(f: float, at: Vector2) -> void:
	var z := clampf(world.cam.zoom.x * f, 0.15, 3.0)
	var before := at
	world.cam.zoom = Vector2(z, z)
	var after := world.get_global_mouse_position()
	world.cam.position += before - after


func _pick(at: Vector2) -> Ent:
	var best: Ent = null
	var best_y := -1e9
	for e in world.ents:
		if e.removed:
			continue
		var r: Rect2 = e.editor_rect()
		r.position += e.position
		if r.has_point(at) and e.position.y > best_y:
			best = e
			best_y = e.position.y
	return best


func _press(at: Vector2) -> void:
	match tool:
		"select":
			var e := _pick(at)
			_inspect(e)
			if e:
				_snapshot()
				dragging = true
				drag_off = e.position - at
		"delete":
			var e := _pick(at)
			if e:
				selected = e
				_delete_selected()
		"place":
			_snapshot()
			var d: Dictionary = {"type": place_type, "x": roundi(at.x), "y": roundi(at.y)}
			var defaults: Dictionary = Game.type_info(place_type).get("defaults", {})
			for k in defaults:
				d[k] = defaults[k]
			if place_variant != "":
				d["variant"] = place_variant
			world.level.entities.append(d)
			var n := world.spawn_from_data(d)
			_mark_dirty()
			_inspect(n)
		"paint":
			_snapshot()
			stroke = {"kind": paint_kind, "r": roundi(paint_r), "points": [[roundi(at.x), roundi(at.y)]]}
			_last_paint = at
			world.terrain.paint_stroke(stroke)
			world.terrain.refresh()


func _release(_at: Vector2) -> void:
	if dragging:
		dragging = false
		_mark_dirty()
		_inspect(selected)
	if not stroke.is_empty():
		world.level.terrain.append(stroke)
		stroke = {}
		world.terrain.build(world.level)
		_refresh_elevations()
		_mark_dirty()


func _refresh_elevations() -> void:
	for e in world.ents:
		e.setup()


func _mark_dirty() -> void:
	dirty = true
	_update_title()


# ------------------------------------------------------------------ undo
func _snapshot() -> void:
	undo_stack.append(JSON.stringify(world.level))
	if undo_stack.size() > 120:
		undo_stack.pop_front()
	redo_stack.clear()


func undo() -> void:
	if undo_stack.is_empty():
		return
	redo_stack.append(JSON.stringify(world.level))
	_restore(undo_stack.pop_back())


func redo() -> void:
	if redo_stack.is_empty():
		return
	undo_stack.append(JSON.stringify(world.level))
	_restore(redo_stack.pop_back())


func _restore(txt: String) -> void:
	var d: Dictionary = JSON.parse_string(txt)
	var cam_pos := world.cam.position
	var cam_zoom := world.cam.zoom
	world.load_level(d, file, true)
	world.cam.position = cam_pos
	world.cam.zoom = cam_zoom
	world.cam.limit_left = -2000
	world.cam.limit_top = -2000
	world.cam.limit_right = world.terrain.size.x + 2000
	world.cam.limit_bottom = world.terrain.size.y + 2000
	_inspect(null)
	_mark_dirty()


func _rebuild_world() -> void:
	_restore(JSON.stringify(world.level))


# ------------------------------------------------------------------ selection
func _delete_selected() -> void:
	if selected == null:
		return
	_snapshot()
	world.level.entities.erase(selected.data)
	world.ents.erase(selected)
	selected.queue_free()
	_inspect(null)
	_mark_dirty()


func _duplicate() -> void:
	if selected == null:
		return
	_snapshot()
	var d: Dictionary = selected.data.duplicate(true)
	d.x = int(d.x) + 40
	d.y = int(d.y) + 40
	world.level.entities.append(d)
	_inspect(world.spawn_from_data(d))
	_mark_dirty()


func _inspect(e: Ent) -> void:
	selected = e
	for c in inspector.get_children():
		c.queue_free()
	if e == null:
		var l := Label.new()
		l.text = "Click something with the Select tool to change it.\n\nTip: give things a tag (like \"spies\" or \"boss\") so story steps can talk about them."
		l.autowrap_mode = TextServer.AUTOWRAP_WORD
		l.custom_minimum_size = Vector2(280, 0)
		inspector.add_child(l)
		return
	var d := e.data
	var t := str(d.get("type", ""))
	var ti := Game.type_info(t)
	var head := Label.new()
	head.text = str(ti.get("label", t))
	head.add_theme_font_size_override("font_size", 22)
	inspector.add_child(head)
	if ti.has("help"):
		var hl := Label.new()
		hl.text = str(ti.help)
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD
		hl.custom_minimum_size = Vector2(280, 0)
		hl.add_theme_font_size_override("font_size", 15)
		hl.add_theme_color_override("font_color", Color("6b5040"))
		inspector.add_child(hl)
	var vs: Dictionary = Game.catalog.get(t + "_variants", {})
	if vs.size() > 0:
		var ob := OptionButton.new()
		var i := 0
		for v in vs:
			ob.add_item(v)
			if v == str(d.get("variant", "")):
				ob.select(i)
			i += 1
		ob.item_selected.connect(func(ix): _set_field(e, "variant", ob.get_item_text(ix)))
		_row("Kind", ob)
	_num_field(e, "x", 1)
	_num_field(e, "y", 1)
	_str_field(e, "tag")
	_bool_field(e, "asleep")
	var fields: Dictionary = ti.get("fields", {})
	for f in fields:
		match str(fields[f]):
			"float": _num_field(e, f, 0.05)
			"int": _num_field(e, f, 1)
			"bool": _bool_field(e, f)
			"text": _text_field(e, f)
			_: _str_field(e, f)
	var del := Button.new()
	del.text = "Delete (Del)"
	del.pressed.connect(_delete_selected)
	inspector.add_child(del)
	var dup := Button.new()
	dup.text = "Duplicate (Ctrl+D)"
	dup.pressed.connect(_duplicate)
	inspector.add_child(dup)


func _row(label: String, ctl: Control) -> void:
	var l := Label.new()
	l.text = label
	l.add_theme_font_size_override("font_size", 16)
	inspector.add_child(l)
	ctl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inspector.add_child(ctl)


func _set_field(e: Ent, key: String, v: Variant) -> void:
	_snapshot()
	if v is String and v == "" and key != "variant":
		e.data.erase(key)
	else:
		e.data[key] = v
	e.setup()
	_mark_dirty()


func _num_field(e: Ent, key: String, stepv: float) -> void:
	var sb := SpinBox.new()
	sb.step = stepv
	sb.min_value = -100000
	sb.max_value = 100000
	sb.allow_greater = true
	sb.allow_lesser = true
	sb.value = float(e.p(key, 0))
	sb.value_changed.connect(func(v): _set_field(e, key, v if stepv < 1.0 else int(v)))
	_row(key.capitalize(), sb)


func _str_field(e: Ent, key: String) -> void:
	var le := LineEdit.new()
	le.text = str(e.data.get(key, ""))
	le.placeholder_text = str(e.p(key, ""))
	le.text_submitted.connect(func(v): _set_field(e, key, v); le.release_focus())
	le.focus_exited.connect(func():
		if le.text != str(e.data.get(key, "")):
			_set_field(e, key, le.text))
	_row(key.capitalize(), le)


func _bool_field(e: Ent, key: String) -> void:
	var cb := CheckBox.new()
	cb.text = key.capitalize()
	cb.button_pressed = bool(e.p(key, false))
	cb.toggled.connect(func(on): _set_field(e, key, on))
	inspector.add_child(cb)


func _text_field(e: Ent, key: String) -> void:
	var te := TextEdit.new()
	te.custom_minimum_size = Vector2(0, 160)
	te.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	var v: Variant = e.data.get(key, [])
	te.text = "\n".join(v) if v is Array else str(v)
	te.focus_exited.connect(func():
		var lines := []
		for ln in te.text.split("\n"):
			if ln.strip_edges() != "":
				lines.append(ln.strip_edges())
		_set_field(e, key, lines))
	_row(key.capitalize() + " (one per line)", te)


# ------------------------------------------------------------------ dialogs
func _popup(title: String, w := 760.0) -> VBoxContainer:
	if popup:
		popup.queue_free()
	popup = PanelContainer.new()
	popup.add_theme_stylebox_override("panel", _style())
	popup.set_anchors_preset(Control.PRESET_CENTER)
	popup.grow_horizontal = Control.GROW_DIRECTION_BOTH
	popup.grow_vertical = Control.GROW_DIRECTION_BOTH
	popup.custom_minimum_size = Vector2(w, 0)
	ui.add_child(popup)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	popup.add_child(vb)
	var hb := HBoxContainer.new()
	vb.add_child(hb)
	var l := Label.new()
	l.text = title
	l.add_theme_font_size_override("font_size", 28)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(l)
	var x := Button.new()
	x.text = "Close"
	x.pressed.connect(func(): popup.visible = false)
	hb.add_child(x)
	return vb


func _open_dialog() -> void:
	var vb := _popup("Open a level", 900)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(860, 600)
	vb.add_child(sc)
	var grid := GridContainer.new()
	grid.columns = 3
	sc.add_child(grid)
	for lv in Game.levels:
		var b := Button.new()
		b.text = "%d. %s" % [lv.number, lv.name]
		b.custom_minimum_size = Vector2(280, 36)
		b.clip_text = true
		var f: String = lv.file
		b.pressed.connect(func():
			if dirty:
				_save()
			main.open_editor(f))
		grid.add_child(b)


func _new() -> void:
	if dirty:
		_save()
	main.open_editor("")


func _save() -> void:
	if file == "":
		_save_as()
		return
	var err: String = Game.save_level(file, world.level)
	if err != "":
		_message("Could not save", err)
		return
	dirty = false
	_update_title()
	status.text = "Saved %s (old version kept in levels/_history)" % file


func _save_as() -> void:
	var vb := _popup("Save level as")
	var l := Label.new()
	l.text = "File name inside the levels folder, for example chapter1/15_valley_trial.json"
	vb.add_child(l)
	var le := LineEdit.new()
	var ch := int(world.level.get("chapter", 1))
	le.text = file if file != "" else "chapter%d/%02d_%s.json" % [ch, int(world.level.get("number", 0)) % 100, str(world.level.get("name", "level")).to_lower().replace(" ", "_")]
	vb.add_child(le)
	var b := Button.new()
	b.text = "Save"
	b.pressed.connect(func():
		var f := le.text.strip_edges()
		if not f.ends_with(".json"):
			f += ".json"
		file = f
		popup.visible = false
		_save())
	vb.add_child(b)


func _message(title: String, text: String) -> void:
	var vb := _popup(title)
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.custom_minimum_size = Vector2(700, 0)
	vb.add_child(l)


func _help() -> void:
	_message("How the level editor works", "\n".join([
		"PAINT GROUND (B): pick a ground type and brush size on the left, then drag on the map. Ground is painted in order, so later strokes cover earlier ones. Grass is walkable low ground, Cliff blocks, Water needs river stones or a swing, Mud is a slide, High plateau is only reachable by Vine climb.",
		"PLACE THINGS (P): pick a thing and its kind, then click the map. Trees, enemies, bosses, characters, traps, shrines, stones, swings, buildings, pickups, zones and the exit.",
		"SELECT (V): click a thing to see and change it on the right (position, kind, tag, words...). Drag to move it. Del deletes, Ctrl+D duplicates.",
		"TAGS link things to the story. Give enemies the tag \"spies\" and a story step 'defeat:spies' waits until they are beaten.",
		"STORY STEPS: the level's goals, in order. Each has an objective, a hint, WHEN it is done (talk:TAG, defeat:TAG, defeat_all, reach:TAG, collect:mango:3, light:2, survive:60) and THEN what happens (say:text, open:TAG, wake:TAG, power:leap, bhakti:20, win).",
		"SAVE (Ctrl+S) writes the level file. The old version goes to levels/_history first, so you can always go back. Undo with Ctrl+Z.",
		"PLAYTEST (F5) plays the level as it is now. Press F2 to come back to the editor.",
		"Move the view with right-drag or WASD; zoom with the mouse wheel.",
	]))


func _settings_dialog() -> void:
	var vb := _popup("Level settings")
	var lv := world.level
	var grid := GridContainer.new()
	grid.columns = 2
	vb.add_child(grid)
	var fields := [["name", "Name"], ["number", "Level number"], ["chapter", "Chapter"], ["summary", "What you do"], ["source", "Source (Valmiki / Later tradition / Side story)"],
		["intro", "Message at start"], ["cutscene_before", "Cutscene before"], ["cutscene_after", "Cutscene after"]]
	var edits := {}
	for f in fields:
		var l := Label.new()
		l.text = f[1]
		grid.add_child(l)
		var le := LineEdit.new()
		le.custom_minimum_size = Vector2(440, 0)
		le.text = str(lv.get(f[0], ""))
		grid.add_child(le)
		edits[f[0]] = le
	var bl := Label.new()
	bl.text = "Look (biome)"
	grid.add_child(bl)
	var bo := OptionButton.new()
	var biomes: Dictionary = Game.catalog.get("biomes", {})
	var i := 0
	for b in biomes:
		bo.add_item(b)
		if b == str(lv.get("biome", "")):
			bo.select(i)
		i += 1
	grid.add_child(bo)
	var sl := Label.new()
	sl.text = "Map size (width x height)"
	grid.add_child(sl)
	var sh := HBoxContainer.new()
	var sw := SpinBox.new()
	sw.max_value = 8000
	sw.min_value = 600
	sw.value = float(lv.size[0])
	var shh := SpinBox.new()
	shh.max_value = 8000
	shh.min_value = 600
	shh.value = float(lv.size[1])
	sh.add_child(sw)
	sh.add_child(shh)
	grid.add_child(sh)
	var basel := Label.new()
	basel.text = "Ground under everything"
	grid.add_child(basel)
	var base_o := OptionButton.new()
	for k in Terrain.KIND_NAMES:
		base_o.add_item(k)
	base_o.select(Terrain.KIND_NAMES.find(str(lv.get("base", "cliff"))))
	grid.add_child(base_o)
	var lt := Label.new()
	lt.text = "Lore card title"
	grid.add_child(lt)
	var lore_t := LineEdit.new()
	lore_t.text = str(lv.get("lore", {}).get("title", ""))
	grid.add_child(lore_t)
	var lx := Label.new()
	lx.text = "Lore card text"
	vb.add_child(lx)
	var lore_x := TextEdit.new()
	lore_x.custom_minimum_size = Vector2(0, 120)
	lore_x.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	lore_x.text = str(lv.get("lore", {}).get("text", ""))
	vb.add_child(lore_x)
	var ok := Button.new()
	ok.text = "Apply"
	ok.pressed.connect(func():
		_snapshot()
		for k in edits:
			var v: String = edits[k].text
			lv[k] = int(v) if (k == "number" or k == "chapter") else v
		lv.biome = bo.get_item_text(bo.selected)
		lv.size = [int(sw.value), int(shh.value)]
		lv.base = base_o.get_item_text(base_o.selected)
		lv.lore = {"title": lore_t.text, "text": lore_x.text}
		popup.visible = false
		_rebuild_world())
	vb.add_child(ok)


func _story_dialog() -> void:
	var vb := _popup("Story steps (done in order)", 1300)
	var help := Label.new()
	help.text = "WHEN: talk:TAG  defeat:TAG  defeat_all  reach:TAG  collect:ITEM:N  light:N  break:TAG  survive:SECONDS  (blank = straight away)\nTHEN / START (comma separated): say:TEXT  talk:NAME|LINE|LINE  open:TAG  wake:TAG  power:ID  bhakti:N  win"
	help.add_theme_font_size_override("font_size", 15)
	vb.add_child(help)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(1260, 520)
	vb.add_child(sc)
	var list := VBoxContainer.new()
	sc.add_child(list)
	var steps: Array = world.level.get("story", [])
	world.level.story = steps
	var rows := []
	var hdr := HBoxContainer.new()
	for h in [["Objective", 260], ["Hint", 300], ["When", 170], ["Then", 320], ["Start", 150]]:
		var l := Label.new()
		l.text = h[0]
		l.custom_minimum_size = Vector2(h[1], 0)
		hdr.add_child(l)
	list.add_child(hdr)
	for i in steps.size():
		var st: Dictionary = steps[i]
		var hb := HBoxContainer.new()
		var row := {}
		for f in [["objective", 260], ["hint", 300], ["when", 170], ["then", 320], ["start", 150]]:
			var le := LineEdit.new()
			le.custom_minimum_size = Vector2(f[1], 0)
			var v: Variant = st.get(f[0], "")
			le.text = ", ".join(v) if v is Array else str(v)
			hb.add_child(le)
			row[f[0]] = le
		var up := Button.new()
		up.text = "^"
		up.pressed.connect(func():
			_apply_story(rows)
			if i > 0:
				steps.insert(i - 1, steps.pop_at(i))
			_story_dialog())
		hb.add_child(up)
		var rm := Button.new()
		rm.text = "x"
		rm.pressed.connect(func(): _apply_story(rows); steps.remove_at(i); _story_dialog())
		hb.add_child(rm)
		list.add_child(hb)
		rows.append(row)
	var bar := HBoxContainer.new()
	vb.add_child(bar)
	var add := Button.new()
	add.text = "Add step"
	add.pressed.connect(func(): _apply_story(rows); steps.append({"objective": "New goal", "hint": "", "when": ""}); _story_dialog())
	bar.add_child(add)
	var ok := Button.new()
	ok.text = "Apply"
	ok.pressed.connect(func(): _snapshot(); _apply_story(rows); _mark_dirty(); popup.visible = false)
	bar.add_child(ok)


func _apply_story(rows: Array) -> void:
	var steps: Array = world.level.story
	for i in mini(rows.size(), steps.size()):
		var st: Dictionary = steps[i]
		for f in rows[i]:
			var txt: String = rows[i][f].text.strip_edges()
			if f == "then" or f == "start":
				var parts := []
				for ptxt in _split_actions(txt):
					if ptxt != "":
						parts.append(ptxt)
				if parts.is_empty():
					st.erase(f)
				else:
					st[f] = parts
			else:
				st[f] = txt


func _split_actions(txt: String) -> Array:
	## Split on commas that start a new action ("verb:"), so say:text can contain commas.
	var out := []
	var cur := ""
	for piece in txt.split(","):
		var p := piece.strip_edges()
		var verb := p.split(":")[0]
		if cur != "" and verb in ["say", "talk", "open", "wake", "power", "bhakti", "cutscene", "win"]:
			out.append(cur)
			cur = p
		else:
			cur = p if cur == "" else cur + ", " + p
	if cur != "":
		out.append(cur)
	return out


func _validate() -> void:
	var problems := LevelCheck.check(world.level)
	_message("Level check", "No problems found. Nice!" if problems.is_empty() else "\n".join(problems))


func _playtest() -> void:
	main.editor_return_data = world.level.duplicate(true)
	main.playtest_from_editor(world.level, file)


func _exit() -> void:
	if dirty:
		_save()
	main.show_menu()


# ------------------------------------------------------------------ drawing
func _draw_cursor() -> void:
	var xf := world.get_viewport().get_canvas_transform()
	var mw := world.get_global_mouse_position()
	if tool == "paint":
		cursor.draw_arc(xf * mw, paint_r * world.cam.zoom.x, 0, TAU, 48, Color(1, 1, 1, 0.9), 2.0, true)
		cursor.draw_arc(xf * mw, paint_r * world.cam.zoom.x + 2, 0, TAU, 48, INK, 1.5, true)
	if selected and is_instance_valid(selected):
		var r: Rect2 = selected.editor_rect()
		r.position += selected.position
		var a: Vector2 = xf * r.position
		var b: Vector2 = xf * (r.position + r.size)
		cursor.draw_rect(Rect2(a, b - a), Color("ffb12e"), false, 3.0)
	# world border
	var tl: Vector2 = xf * Vector2.ZERO
	var br: Vector2 = xf * Vector2(world.terrain.size)
	cursor.draw_rect(Rect2(tl, br - tl), Color(1, 1, 1, 0.6), false, 2.0)
