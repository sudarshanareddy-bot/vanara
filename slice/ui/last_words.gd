class_name SliceLastWords
extends CanvasLayer
## The end of the whole game: the names go up over black, then `over` and the home screen.
## Nothing hurries it; the button that means "on" ends it at any time (it says so after a moment).

signal over

const PACE := 58.0 ## how fast the names go up, pixels a second at 1080 lines

var _col: VBoxContainer
var _hint: Label
var _t := 0.0
var _gone := false
var _veil: ColorRect


static func lines() -> Array:
	return [
		["VANARA", 84, SliceUi.GOLD], ["", 30, Color.WHITE],
		["The Ramayana, as Angada saw it", 34, Color(0.93, 0.88, 0.76)], ["", 120, Color.WHITE],
		["A game by", 26, Color(0.72, 0.66, 0.55)], ["Reddy", 52, Color(0.96, 0.91, 0.80)], ["", 26, Color.WHITE],
		["made together with", 26, Color(0.72, 0.66, 0.55)], ["Claude", 44, Color(0.96, 0.91, 0.80)], ["", 110, Color.WHITE],
		["The story", 26, Color(0.72, 0.66, 0.55)], ["Valmiki's Ramayana", 44, Color(0.96, 0.91, 0.80)], ["", 20, Color.WHITE],
		["Angada at the gate, and Rama's garland:", 26, Color(0.72, 0.66, 0.55)], ["Tulsidas, Ramcharitmanas", 38, Color(0.96, 0.91, 0.80)], ["", 20, Color.WHITE],
		["What is ours is marked in the stories you have found.", 26, Color(0.72, 0.66, 0.55)], ["", 110, Color.WHITE],
		["Made with Godot, and with models, sounds and pictures", 28, Color(0.80, 0.74, 0.62)], ["that other people have given away for everybody to use.", 28, Color(0.80, 0.74, 0.62)],
		["Each of them is named under More, Credits.", 28, Color(0.80, 0.74, 0.62)], ["", 130, Color.WHITE],
		["For everybody who was told this story", 34, Color(0.96, 0.91, 0.80)], ["by somebody they loved.", 34, Color(0.96, 0.91, 0.80)], ["", 150, Color.WHITE],
		["Live long.", 56, SliceUi.GOLD],
	]


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_veil = ColorRect.new()
	_veil.color = Color(0.012, 0.010, 0.012)
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_veil)
	_col = VBoxContainer.new()
	_col.add_theme_constant_override("separation", 8)
	add_child(_col)
	for l in lines():
		if l[0] == "":
			var gap := Control.new()
			gap.custom_minimum_size.y = l[1]
			_col.add_child(gap)
			continue
		var n := Label.new()
		n.text = l[0]
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n.add_theme_font_override("font", SliceUi.title_font() if l[1] > 40 else SliceUi.body_font())
		n.add_theme_font_size_override("font_size", l[1])
		n.add_theme_color_override("font_color", l[2])
		_col.add_child(n)
	_hint = Label.new()
	_hint.add_theme_font_override("font", SliceUi.body_font())
	_hint.add_theme_font_size_override("font_size", 22)
	_hint.add_theme_color_override("font_color", Color(0.75, 0.70, 0.60))
	_hint.modulate.a = 0.0
	add_child(_hint)
	_place()


func _place() -> void:
	var size := get_viewport().get_visible_rect().size
	_col.size.x = size.x
	_col.position = Vector2(0, size.y - _t * PACE * size.y / 1080.0)
	_hint.text = "Home screen:  %s" % ("A" if SliceKeys.pad else "Enter")
	_hint.position = size - _hint.get_minimum_size() - Vector2(48, 36)


func _process(dt: float) -> void:
	if _gone:
		return
	_t += dt
	_place()
	_hint.modulate.a = clampf((_t - 3.0) / 1.5, 0.0, 0.8)
	var last: Control = _col.get_child(_col.get_child_count() - 1)
	if _col.position.y + last.position.y + last.size.y < get_viewport().get_visible_rect().size.y * 0.42: # the last words stay for a breath
		_col.position.y = get_viewport().get_visible_rect().size.y * 0.42 - last.position.y - last.size.y
		set_process(false)
		get_tree().create_timer(4.5).timeout.connect(_end)


## While the names fade the home screen already stands below: a second press must not start a level there.
func _input(e: InputEvent) -> void:
	if _gone and (e is InputEventKey or e is InputEventAction or e is InputEventJoypadButton or e is InputEventMouseButton):
		get_viewport().set_input_as_handled()


func _unhandled_input(e: InputEvent) -> void:
	if _t > 2.0 and (e.is_action_pressed("ui_accept") or e.is_action_pressed("ui_cancel") or e.is_action_pressed("s_interact")):
		get_viewport().set_input_as_handled()
		_end()


func _end() -> void:
	if _gone:
		return
	_gone = true
	over.emit()
	var tw := create_tween()
	tw.tween_interval(0.4)
	tw.tween_property(_col, "modulate:a", 0.0, 0.3)
	tw.parallel().tween_property(_hint, "modulate:a", 0.0, 0.3)
	tw.tween_property(_veil, "color:a", 0.0, 1.0)
	tw.tween_callback(queue_free)
