class_name Options
extends Control
## Options panel (main menu and pause menu): music, effects and master volume,
## screen shake, full screen. Saved with the player's progress.

const INK := Color("2b1d14")
const PAPER := Color("fffdf4")
var on_close: Callable


static func make(close_cb: Callable) -> Options:
	var o := Options.new()
	o.on_close = close_cb
	return o


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = Game.ui_theme()
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.07, 0.04, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Options.paper_box(22))
	p.custom_minimum_size = Vector2(640, 0)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(p)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	p.add_child(box)
	var title := Label.new()
	title.text = "Options"
	title.add_theme_font_size_override("font_size", 44)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var first: Control = null
	for row in [["Master volume", "master"], ["Music", "music"], ["Sound effects", "effects"]]:
		var s := _slider(box, row[0], row[1])
		if first == null:
			first = s
	for row in [["Screen shake on big hits", "screen_shake"], ["Full screen", "fullscreen"]]:
		var key: String = row[1]
		var cb := CheckButton.new()
		cb.text = row[0]
		cb.add_theme_font_size_override("font_size", 26)
		cb.button_pressed = bool(Game.setting(key, false))
		cb.toggled.connect(func(on: bool): Game.set_setting(key, on); Sfx.play("click"))
		box.add_child(cb)
	var close := Options.menu_button("Back", 28)
	close.pressed.connect(_close)
	box.add_child(close)
	if first:
		first.grab_focus()


func _slider(box: VBoxContainer, label: String, key: String) -> HSlider:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	var l := Label.new()
	l.text = label
	l.custom_minimum_size = Vector2(220, 0)
	l.add_theme_font_size_override("font_size", 26)
	row.add_child(l)
	var s := HSlider.new()
	s.min_value = 0
	s.max_value = 100
	s.step = 5
	s.value = float(Game.setting(key, 0.8)) * 100.0
	s.custom_minimum_size = Vector2(260, 36)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(s)
	var v := Label.new()
	v.text = "%d%%" % int(s.value)
	v.custom_minimum_size = Vector2(70, 0)
	v.add_theme_font_size_override("font_size", 24)
	row.add_child(v)
	s.value_changed.connect(func(x: float):
		v.text = "%d%%" % int(x)
		Game.set_setting(key, x / 100.0)
		if key == "effects" or key == "master":
			Sfx.play("click"))
	return s


func _close() -> void:
	Sfx.play("click")
	if on_close.is_valid():
		on_close.call()
	queue_free()


func _unhandled_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_close()


static func paper_box(radius := 14, fill := PAPER, border := 5) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = INK
	sb.set_border_width_all(border)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(26)
	return sb


static func menu_button(text: String, font_size := 30) -> Button:
	## The big ink-outlined buttons used on every menu.
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", font_size)
	b.custom_minimum_size = Vector2(0, 58)
	for st in [["normal", Color("fff4d8")], ["hover", Color("ffd98a")], ["focus", Color("ffd98a")], ["pressed", Color("f0a040")], ["disabled", Color("e0d8c8")]]:
		var sb := paper_box(14, st[1], 4)
		sb.set_content_margin_all(10)
		if st[0] == "focus":
			sb.border_color = Color("e0662b")
			sb.set_border_width_all(5)
		b.add_theme_stylebox_override(st[0], sb)
	for c in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		b.add_theme_color_override(c, INK)
	b.add_theme_color_override("font_disabled_color", Color("9a9080"))
	return b
