class_name SliceTalkBox
extends CanvasLayer
## What is said in a talk: a palm leaf at the foot of the screen, the name of
## the one who speaks in red, and the buttons to go on or leave.

const WIDE := 980.0

var _root: Control
var _leaf: Control
var _name: Label
var _words: Label
var _keys: Control
var _last := false
var _tw: Tween


func _init() -> void:
	layer = 6


func _ready() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_leaf = Control.new()
	_leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	SliceUi.leaf(_leaf, 34.0, false, 23.0)
	_root.add_child(_leaf)
	var rules := Control.new()
	rules.set_anchors_preset(Control.PRESET_FULL_RECT)
	rules.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rules.draw.connect(func():
		for y in [12.0, rules.size.y - 13.0]:
			rules.draw_line(Vector2(66, y), Vector2(rules.size.x - 22, y), Color(SliceUi.RED, 0.3), 1.2, true))
	_leaf.add_child(rules)
	_name = SliceUi.label(_leaf, "", SliceUi.title_font(), 29, SliceUi.RED)
	_name.position = Vector2(72, 15)
	_words = SliceUi.label(_leaf, "", SliceUi.body_font(), 27, SliceUi.INK)
	_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_words.position = Vector2(72, 54)
	_words.size = Vector2(WIDE - 72 - 40, 40)
	_keys = Control.new()
	_keys.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_keys.add_to_group("shows_buttons")
	_keys.draw.connect(func():
		var t := "[s_interact]  Continue" if not _last else "[s_interact]  Done"
		var out := "" if _last else "[s_pause]  Skip      "
		var w := SliceUi.line_width(out + t, SliceUi.body_font(), 21)
		SliceUi.draw_line(_keys, Vector2(_keys.size.x - w, 20), out + t, SliceUi.body_font(), 21, SliceUi.IVORY, 6))
	_root.add_child(_keys)
	_root.modulate.a = 0.0
	_root.visible = false


func show_line(who: String, what: String, last: bool) -> void:
	_name.text = who
	_words.text = what
	_last = last
	var w := minf(WIDE, _root.get_viewport_rect().size.x - 80.0)
	_words.size = Vector2(w - 112, 10)
	# counted from the words themselves: the label still knows only the width of the line before
	var lines := roundf(SliceUi.body_font().get_multiline_string_size(what, HORIZONTAL_ALIGNMENT_LEFT, w - 114, 27).y / SliceUi.body_font().get_height(27))
	var tall := 54.0 + lines * (_words.get_line_height() + _words.get_theme_constant("line_spacing")) + 24.0
	SliceUi.pin(_leaf, Control.PRESET_CENTER_BOTTOM, Vector2(-w * 0.5, -tall - 66.0), Vector2(w, tall))
	SliceUi.pin(_keys, Control.PRESET_CENTER_BOTTOM, Vector2(-w * 0.5, -56), Vector2(w - 6.0, 40))
	_keys.queue_redraw()
	_words.visible_ratio = 0.0
	if _tw:
		_tw.kill()
	_root.visible = true
	_tw = create_tween().set_parallel()
	_tw.tween_property(_root, "modulate:a", 1.0, 0.25)
	_tw.tween_property(_words, "visible_ratio", 1.0, what.length() * 0.016)


## Several things he could say; the one he looks at stands in front.
func choose(options: Array, at: int, who: String) -> void:
	var t := ""
	for i in options.size():
		t += ("\u2022  " if i == at else "     ") + options[i] + ("\n" if i < options.size() - 1 else "")
	show_line(who, t, true)
	write_all()


func writing() -> bool:
	return _words.visible_ratio < 1.0


func write_all() -> void:
	if _tw:
		_tw.kill()
	_root.modulate.a = 1.0
	_words.visible_ratio = 1.0


func close() -> void:
	if _tw:
		_tw.kill()
	_tw = create_tween()
	_tw.tween_property(_root, "modulate:a", 0.0, 0.2)
	_tw.tween_callback(func(): _root.visible = false)
