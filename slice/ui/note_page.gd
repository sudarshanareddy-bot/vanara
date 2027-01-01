class_name SliceNotePage
extends Control
## The page of a note (notes.gd): the land at the left to look round and click in, and at the right Reddy's short words
## as buttons beside one line to type in. A button writes its word into the line, a typed word lights its button.
## Also draws the pins, and the page that asks for the fun score.

const WIDE := 610.0
const TALL := 860.0
const COLS := 3

var notes: SliceNotes
var bare := false ## a picture is being taken: the pin alone
var _sheet: PanelContainer
var _line: LineEdit
var _who: LineEdit
var _keep: Button
var _drop: Button
var _told: Label
var _spot: Label
var _want: Button
var _chips := {}
var _look := Vector2.ZERO
var _turning := false


func build(picture: Image) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if notes.eye == null:
		var shade := ColorRect.new()
		shade.color = Color(SliceUi.SHADE, 0.86)
		shade.set_anchors_preset(Control.PRESET_FULL_RECT)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(shade)
		if picture:
			var pic := TextureRect.new()
			pic.texture = ImageTexture.create_from_image(picture)
			pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pic.set_anchors_preset(Control.PRESET_FULL_RECT)
			pic.offset_left = 40
			pic.offset_top = 60
			pic.offset_bottom = -60
			pic.offset_right = -WIDE - 60
			add_child(pic)
	_sheet = PanelContainer.new()
	var back := SliceUi.box(SliceUi.LEAF, 10, SliceUi.INK_SOFT, 3).duplicate() as StyleBoxFlat
	back.set_content_margin_all(20)
	_sheet.add_theme_stylebox_override("panel", back)
	add_child(_sheet)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	_sheet.add_child(box)
	var changing := not notes.old.is_empty()
	SliceUi.label(box, "A note" if not changing else "Change this note", SliceUi.title_font(), 32, SliceUi.RED)
	_spot = SliceUi.label(box, "", SliceUi.body_font(), 19, SliceUi.INK)
	_spot.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_spot.custom_minimum_size = Vector2(WIDE - 46, 0)
	_line = LineEdit.new()
	_line.placeholder_text = "Tap the words below, or type: cam far spin!"
	_line.max_length = 600
	_line.custom_minimum_size = Vector2(0, 46)
	_line.keep_editing_on_text_submit = true
	dress(_line)
	_line.text_changed.connect(func(t: String):
		notes.note = SliceNoteWords.read(t)
		show_note(false))
	box.add_child(_line)
	_group(box, "What is it about?", SliceNoteWords.WHAT, Color("2f6a80"))
	_group(box, "What is wrong?", SliceNoteWords.WRONG + [["!", "Ruins the level"]], SliceUi.RED)
	if notes.eye:
		SliceUi.label(box, "Camera", SliceUi.title_font(), 21, SliceUi.RED)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		box.add_child(row)
		_want = button("I want it like this", 18, 0, 38)
		_want.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_want.pressed.connect(notes.want)
		row.add_child(_want)
		var home := button("Back to the game's view", 18, 0, 38)
		home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		home.pressed.connect(notes.eye.home)
		row.add_child(home)
	if SliceNotes.player() == "" and not changing:
		_who = LineEdit.new()
		_who.placeholder_text = "Your name, if you like. Asked only once"
		_who.max_length = 40
		dress(_who)
		_who.add_theme_font_size_override("font_size", 18)
		box.add_child(_who)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	box.add_child(foot)
	_keep = button("Save", 24, 170, 50)
	_keep.pressed.connect(notes.keep)
	foot.add_child(_keep)
	var no := button("Cancel", 21, 120, 50)
	no.pressed.connect(notes.shut)
	foot.add_child(no)
	if changing:
		_drop = button("Delete", 21, 150, 50)
		_drop.pressed.connect(func():
			if _drop.text == "Delete":
				_drop.text = "Really delete?"
			else:
				notes.drop())
		foot.add_child(_drop)
	_told = SliceUi.label(box, "", SliceUi.body_font(), 17, SliceUi.INK_SOFT)
	_told.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_told.custom_minimum_size = Vector2(WIDE - 46, 0)
	draw.connect(_draw_land)
	resized.connect(_settle)
	_sheet.minimum_size_changed.connect(_settle)
	_settle.call_deferred()
	show_note()
	(_chips["cam"] as Button).grab_focus()


func _settle() -> void:
	var need := _sheet.get_combined_minimum_size()
	var k := minf(1.0, (size.y - 20.0) / maxf(need.y, 1.0))
	_sheet.size = need
	_sheet.scale = Vector2.ONE * k
	_sheet.position = Vector2(size.x - need.x * k - 10.0, (size.y - need.y * k) * 0.5)


func _group(box: Control, head: String, words: Array, tint: Color) -> void:
	SliceUi.label(box, head, SliceUi.title_font(), 21, SliceUi.RED)
	var grid := GridContainer.new()
	grid.columns = COLS
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	box.add_child(grid)
	for q in words:
		var b := button("", 17, (WIDE - 46.0 - 12.0) / COLS, 34, tint)
		b.toggle_mode = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			SliceNoteWords.press(notes.note, q[0])
			show_note())
		b.draw.connect(func(): # the short word strong, the whole one beside it
			var f := SliceUi.body_font()
			var col := SliceUi.IVORY if b.button_pressed else SliceUi.INK
			SliceUi.draw_line(b, Vector2(8, b.size.y * 0.5), q[0], SliceUi.title_font(), 18, SliceUi.GOLD if b.button_pressed else SliceUi.RED)
			var x := 8.0 + SliceUi.line_width(q[0], SliceUi.title_font(), 18) + 7.0
			var s := 16
			while s > 11 and SliceUi.line_width(q[1], f, s) > b.size.x - x - 5.0:
				s -= 1
			SliceUi.draw_line(b, Vector2(x, b.size.y * 0.5), q[1], f, s, col))
		grid.add_child(b)
		_chips[q[0]] = b


func who() -> String:
	return _who.text.strip_edges() if _who else ""


func tell(t: String) -> void:
	_told.text = t


func ready_to_keep() -> bool:
	return not SliceNoteWords.is_empty(notes.note) or notes.old.is_empty() and (not notes.pin.is_empty() or not notes.wanted.is_empty())


func show_note(write := true) -> void:
	if write:
		_line.text = SliceNoteWords.short(notes.note)
		_line.caret_column = _line.text.length()
	for w in _chips:
		(_chips[w] as Button).set_pressed_no_signal(SliceNoteWords.lit(notes.note, w))
		_chips[w].queue_redraw()
	_keep.disabled = not ready_to_keep()
	if not notes.old.is_empty():
		_spot.text = "%s   %s" % [notes.old.get("level_name", ""), str(notes.old.get("when", "")).replace("T", " ").left(16)]
	elif not notes.pin.is_empty():
		_spot.text = "Pin: " + (notes.pin.thing if notes.pin.thing != "" else "this spot")
	else:
		_spot.text = "Click the spot or thing you mean" if notes.eye and not SliceKeys.pad else "Point the cross at it and press X" if notes.eye else str(notes._facts.get("level_name", ""))
	if _want:
		_want.text = "I want it like this" if notes.wanted.is_empty() else "View kept"
	if notes.eye == null:
		_told.text = "Start saves, B goes back" if SliceKeys.pad else "Enter saves, Esc goes back"
	elif SliceKeys.pad:
		_told.text = "Sticks: look round. LT RT: down, up. X: pin. Y: I want it like this. Start: save. B: back"
	else:
		_told.text = "W A S D, Q E: fly. Right mouse button: turn. Wheel: nearer. Click: pin. Enter: save. Esc: back"
	queue_redraw()


# ------------------------------------------------------------------ hands
func _typing() -> bool:
	return get_viewport().gui_get_focus_owner() is LineEdit


## Everything that is pressed while the page stands comes here first.
func key(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.keycode:
			KEY_ESCAPE, KEY_F8:
				_done()
				notes.shut()
			KEY_ENTER, KEY_KP_ENTER:
				_done()
				notes.keep()
			_:
				return
	elif ev is InputEventJoypadMotion:
		_done() # the sticks fly; the cross of buttons goes through the words
	elif ev is InputEventJoypadButton and ev.pressed:
		match ev.button_index:
			JOY_BUTTON_START:
				_done()
				notes.keep()
			JOY_BUTTON_B, JOY_BUTTON_BACK:
				_done()
				notes.shut()
			JOY_BUTTON_X:
				_done()
				if notes.eye:
					put_pin(size * 0.5)
			JOY_BUTTON_Y:
				_done()
				notes.want()


func _done() -> void:
	get_viewport().set_input_as_handled()


func _gui_input(ev: InputEvent) -> void:
	if notes.eye == null:
		return
	if ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_RIGHT or ev.button_index == MOUSE_BUTTON_MIDDLE:
			_turning = ev.pressed
		elif ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			put_pin(ev.position)
		elif ev.pressed and ev.button_index == MOUSE_BUTTON_WHEEL_UP:
			notes.eye.nearer(1.5 if not notes.eye.building else 5.0)
		elif ev.pressed and ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			notes.eye.nearer(-1.5 if not notes.eye.building else -5.0)
		accept_event()
	elif ev is InputEventMouseMotion and _turning:
		_look -= ev.relative * 0.0035


func put_pin(at: Vector2) -> void:
	notes.pin = notes.eye.under(at)
	if get_viewport().gui_get_focus_owner() == _line: # the keys fly again
		_chips["cam"].grab_focus()
	show_note()


func tick(dt: float) -> void:
	if notes.eye == null:
		return
	var go := Vector3.ZERO
	var look := _look
	_look = Vector2.ZERO
	if SliceKeys.pad:
		var d := SliceKeys.device
		var stick := func(a: int) -> float:
			var v := Input.get_joy_axis(d, a)
			return signf(v) * maxf(absf(v) - 0.2, 0.0) / 0.8
		go = Vector3(stick.call(JOY_AXIS_LEFT_X), stick.call(JOY_AXIS_TRIGGER_RIGHT) - stick.call(JOY_AXIS_TRIGGER_LEFT), -stick.call(JOY_AXIS_LEFT_Y))
		look -= Vector2(stick.call(JOY_AXIS_RIGHT_X), stick.call(JOY_AXIS_RIGHT_Y)) * dt * 2.0
	elif not _typing() and not Input.is_key_pressed(KEY_CTRL):
		var k := func(c: int) -> float: return float(Input.is_physical_key_pressed(c))
		go = Vector3(k.call(KEY_D) - k.call(KEY_A), k.call(KEY_E) - k.call(KEY_Q), k.call(KEY_W) - k.call(KEY_S))
		if Input.is_key_pressed(KEY_SHIFT):
			go *= 3.0
	notes.eye.fly(go, look, dt)
	_sheet.visible = not bare
	queue_redraw()


# ------------------------------------------------------------------ pins
func _draw_land() -> void:
	if notes.eye == null:
		return
	if not bare:
		draw_pins(self, notes.eye.cam, notes.pins)
		if SliceKeys.pad:
			var c := size * 0.5
			for q in [[SliceUi.INK, 5.0], [SliceUi.IVORY, 2.0]]:
				draw_line(c - Vector2(14, 0), c + Vector2(14, 0), q[0], q[1])
				draw_line(c - Vector2(0, 14), c + Vector2(0, 14), q[0], q[1])
	if not notes.pin.is_empty() and not notes.eye.cam.is_position_behind(notes.pin.at):
		_pin(self, notes.eye.cam.unproject_position(notes.pin.at), SliceUi.SAFFRON, 1.25)


static func _pin(ci: CanvasItem, at: Vector2, col: Color, k := 1.0) -> void:
	var top := at - Vector2(0, 34) * k
	var drop := PackedVector2Array([at])
	for i in 13:
		var a := lerpf(0.5, PI * 2.0 - 0.5, i / 12.0) + PI * 0.5
		drop.append(top + Vector2(cos(a), sin(a)) * 13.0 * k)
	ci.draw_colored_polygon(drop, col)
	drop.append(at)
	ci.draw_polyline(drop, SliceUi.INK, 2.5, true)
	ci.draw_circle(top, 5.0 * k, SliceUi.IVORY)


## The notes that are there already; the words come when the pointer is over one.
static func draw_pins(ci: Control, cam: Camera3D, list: Array) -> void:
	if cam == null:
		return
	var said := ""
	var where := Vector2.ZERO
	var mouse := ci.get_local_mouse_position()
	for n in list:
		var p := Vector3(n.pin[0], n.pin[1], n.pin[2])
		if cam.is_position_behind(p):
			continue
		var at := cam.unproject_position(p)
		if not Rect2(Vector2.ZERO, ci.size).grow(40).has_point(at):
			continue
		var v: String = n.get("verdict", "")
		_pin(ci, at, Color("a3271a") if n.get("ruins", false) else {"Good": Color("3f7d3a"), "Idea": Color("2f6a80")}.get(v, Color("c9762a")))
		if mouse.distance_to(at - Vector2(0, 28)) < 26.0:
			said = SliceNoteWords.line(n)
			where = at
	if said != "":
		var f := SliceUi.body_font()
		var w := minf(SliceUi.line_width(said, f, 20), 560.0)
		var tall := f.get_multiline_string_size(said, HORIZONTAL_ALIGNMENT_LEFT, w + 4.0, 20).y
		var r := Rect2(clampf(where.x - w * 0.5, 14.0, maxf(14.0, ci.size.x - w - 20.0)), where.y + 12.0, w + 4.0, tall)
		ci.draw_style_box(SliceUi.box(SliceUi.LEAF, 6, SliceUi.INK_SOFT, 2), r.grow(8))
		ci.draw_multiline_string(f, r.position + Vector2(0, f.get_ascent(20)), said, HORIZONTAL_ALIGNMENT_LEFT, r.size.x, 20, -1, SliceUi.INK)


# ------------------------------------------------------------------ the fun score
static func fun_page(to: SliceNotes, level_name: String, quiet: bool, ended: bool) -> Control:
	var all := ColorRect.new()
	all.color = Color(SliceUi.SHADE, 0.88)
	all.set_anchors_preset(Control.PRESET_FULL_RECT)
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	all.add_child(mid)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	mid.add_child(box)
	for q in [[level_name, SliceUi.body_font(), 26, SliceUi.GOLD], ["How good was this level to play?" if quiet else "How much fun was this level?", SliceUi.title_font(), 46, SliceUi.IVORY]]:
		SliceUi.label(box, q[0], q[1], q[2], q[3]).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	for k in range(1, 11):
		var b := button(str(k), 32, 78, 78)
		b.pressed.connect(to.score.bind(k))
		row.add_child(b)
	var ends := HBoxContainer.new()
	box.add_child(ends)
	SliceUi.label(ends, "Not at all", SliceUi.body_font(), 21, SliceUi.IVORY)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ends.add_child(gap)
	SliceUi.label(ends, "Could not stop", SliceUi.body_font(), 21, SliceUi.IVORY)
	var skip := button("Skip", 22, 170, 50)
	skip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	skip.pressed.connect(to.score.bind(0))
	box.add_child(skip)
	all.tree_entered.connect(func(): # he may still be jumping about: that must not choose anything
		all.get_tree().create_timer(0.8 if ended else 0.25, true, false, true).timeout.connect(func():
			if is_instance_valid(all):
				all.set_meta("awake", true)
				(row.get_child(6) as Button).grab_focus()))
	return all


# ------------------------------------------------------------------ parts
static func button(t: String, size_: int, wide: float, tall: float, tint := SliceUi.RED) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(wide, tall)
	b.add_theme_font_override("font", SliceUi.body_font())
	b.add_theme_font_size_override("font_size", size_)
	for s in [["normal", SliceUi.LEAF_LIT, SliceUi.INK_SOFT, 2], ["hover", Color.WHITE, tint, 2], ["pressed", tint, tint, 2], ["hover_pressed", tint.lightened(0.1), tint, 2], ["disabled", Color(SliceUi.LEAF_LIT, 0.35), Color(SliceUi.INK_SOFT, 0.4), 2], ["focus", Color(0, 0, 0, 0), SliceUi.SAFFRON, 4]]:
		var q := SliceUi.box(s[1], 8, s[2], s[3]).duplicate() as StyleBoxFlat
		q.content_margin_left = 8
		q.content_margin_right = 8
		b.add_theme_stylebox_override(s[0], q)
	for c in [["font_color", SliceUi.INK], ["font_hover_color", SliceUi.INK], ["font_focus_color", SliceUi.INK], ["font_pressed_color", SliceUi.IVORY], ["font_hover_pressed_color", SliceUi.IVORY], ["font_disabled_color", Color(SliceUi.INK, 0.4)]]:
		b.add_theme_color_override(c[0], c[1])
	return b


static func dress(e: Control) -> void:
	for s in [["normal", SliceUi.INK_SOFT], ["focus", SliceUi.SAFFRON]]:
		var q := SliceUi.box(Color("fff8e6"), 6, s[1], 2).duplicate() as StyleBoxFlat
		q.set_content_margin_all(8)
		e.add_theme_stylebox_override(s[0], q)
	e.add_theme_font_override("font", SliceUi.body_font())
	e.add_theme_font_size_override("font_size", 21)
	for c in [["font_color", SliceUi.INK], ["font_placeholder_color", Color(SliceUi.INK, 0.45)], ["caret_color", SliceUi.INK]]:
		e.add_theme_color_override(c[0], c[1])
