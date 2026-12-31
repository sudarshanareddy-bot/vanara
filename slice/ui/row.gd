class_name SliceRow
extends Control
## One line on a sheet of leaf: a setting to change, or a place to go to.
## Works the same with mouse, keys and gamepad: left and right change it.
##   slider   0 to 1          choice   one of several words
##            or whole numbers, when options is [least, most]
##   go       press it        keys     the two buttons of an action
##   head     a red heading   note     small words

signal changed(value: Variant)

var kind := "go"
var words := ""
var more := "" ## a softer second line
var value: Variant = null
var options: Array = []
var on_press := Callable()
var part := 0 ## keys: 0 keyboard and mouse, 1 gamepad
var waiting := false
var warn := "" ## keys: said in place of the words while it waits, when the button pressed is taken
var _drag := false
var _lit := 0.0


static func make(kind_: String, t: String, value_: Variant = null, options_: Array = [], more_ := "") -> SliceRow:
	var r := SliceRow.new()
	r.kind = kind_
	r.words = t
	r.value = value_
	r.options = options_
	r.more = more_
	r.custom_minimum_size.y = {"head": 48.0, "note": 32.0, "go": 74.0 if more_ != "" else 52.0, "keys": 46.0}.get(kind_, 52.0)
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if kind_ in ["head", "note"]:
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		r.focus_mode = Control.FOCUS_ALL
		r.mouse_filter = Control.MOUSE_FILTER_PASS
	return r


func _ready() -> void:
	mouse_entered.connect(func():
		if focus_mode != Control.FOCUS_NONE and not get_tree().get_first_node_in_group("menu_waits"):
			grab_focus())
	focus_entered.connect(func(): get_tree().call_group("menu_sounds", "tick_sound"))


func _process(dt: float) -> void:
	var want := 1.0 if has_focus() else 0.0
	if _lit != want:
		_lit = move_toward(_lit, want, dt * 9.0)
		queue_redraw()
	if waiting:
		queue_redraw()


## Where the changeable part begins.
func _mid() -> float:
	return size.x * (0.56 if kind == "keys" else 0.5)


func _gui_input(ev: InputEvent) -> void:
	if waiting:
		return
	var way := 0
	if SliceKeys.hit(ev, "ui_left", true):
		way = -1
	elif SliceKeys.hit(ev, "ui_right", true):
		way = 1
	elif ev.is_action_pressed("ui_accept"):
		accept_event()
		return _press(1)
	if way != 0 and kind in ["slider", "choice", "keys"]:
		accept_event()
		return _step(way)
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		_drag = ev.pressed and kind == "slider" and ev.position.x > _mid() - 16.0
		if ev.pressed:
			accept_event()
			if kind == "keys" and ev.position.x > _mid():
				part = 1 if ev.position.x > (_mid() + size.x) * 0.5 else 0
			if kind == "slider":
				if _drag:
					_slide(ev.position.x)
			else:
				_press(-1 if kind == "choice" and ev.position.x > _mid() and ev.position.x < (_mid() + size.x) * 0.5 else 1)
	elif ev is InputEventMouseMotion and _drag:
		_slide(ev.position.x)


func _slide(x: float) -> void:
	var share := clampf((x - _mid()) / (size.x - 86.0 - _mid()), 0.0, 1.0)
	_change(snappedf(share, 0.05) if options.is_empty() else roundi(lerpf(options[0], options[1], share)))


func _step(way: int) -> void:
	match kind:
		"slider": _change(clampf(snappedf(value + way * 0.05, 0.05), 0.0, 1.0) if options.is_empty() else clampi(int(value) + way, options[0], options[1]))
		"choice": _change(posmod(int(value) + way, options.size()))
		"keys":
			part = clampi(part + way, 0, 1)
			get_tree().call_group("menu_sounds", "tick_sound")
			queue_redraw()


func _press(way: int) -> void:
	if kind == "choice":
		return _step(way)
	if on_press.is_valid():
		get_tree().call_group("menu_sounds", "press_sound")
		on_press.call()


func _change(v: Variant) -> void:
	if v == value:
		return
	value = v
	get_tree().call_group("menu_sounds", "tick_sound")
	changed.emit(v)
	queue_redraw()


func _draw() -> void:
	var f := SliceUi.body_font()
	var y := size.y * 0.5
	if kind == "head":
		SliceUi.draw_line(self, Vector2(16, y + 6), words, SliceUi.title_font(), 28, SliceUi.RED)
		var w := SliceUi.line_width(words, SliceUi.title_font(), 28)
		draw_line(Vector2(w + 32, y + 8), Vector2(size.x - 14, y + 8), Color(SliceUi.RED, 0.35), 1.5)
		return
	if kind == "note":
		SliceUi.draw_line(self, Vector2(16, y), words, f, 19, SliceUi.INK_SOFT)
		return
	if _lit > 0.0:
		draw_style_box(SliceUi.box(Color(1.0, 0.94, 0.74, 0.75 * _lit), 8, Color(SliceUi.RED, 0.75 * _lit), 2), Rect2(Vector2(2, 2), size - Vector2(4, 4)))
	var ink := SliceUi.INK
	if more != "":
		SliceUi.draw_line(self, Vector2(18, 25), words, SliceUi.title_font(), 26, ink.lerp(SliceUi.RED, _lit))
		SliceUi.draw_line(self, Vector2(18, 53), more, f, 20, SliceUi.INK_SOFT)
	else:
		var say := warn if warn != "" else words
		var big := 24 if kind != "keys" else 22
		while kind == "keys" and big > 14 and SliceUi.line_width(say, f, big) > _mid() - 30.0:
			big -= 1
		SliceUi.draw_line(self, Vector2(18, y), say, f, big, SliceUi.RED if warn != "" else ink)
	var x0 := _mid()
	match kind:
		"slider":
			var x1 := size.x - 86.0
			draw_style_box(SliceUi.box(Color(SliceUi.INK, 0.3), 4), Rect2(x0, y - 4, x1 - x0, 8))
			var at := lerpf(x0, x1, value if options.is_empty() else inverse_lerp(options[0], options[1], value))
			if at - x0 > 3.0:
				draw_style_box(SliceUi.box(SliceUi.RED, 4), Rect2(x0, y - 4, at - x0, 8))
			draw_circle(Vector2(at, y), 12.0, SliceUi.RED, true, -1.0, true)
			draw_circle(Vector2(at, y), 5.5, SliceUi.GOLD, true, -1.0, true)
			var t := "%d" % (roundi(value * 100.0) if options.is_empty() else int(value))
			SliceUi.draw_line(self, Vector2(size.x - 18 - SliceUi.line_width(t, f, 23), y), t, f, 23, ink)
		"choice":
			var t: String = options[int(value)]
			var mid := (x0 + size.x) * 0.5
			var w := SliceUi.line_width(t, f, 24)
			SliceUi.draw_line(self, Vector2(mid - w * 0.5, y), t, f, 24, SliceUi.RED)
			for s in [-1.0, 1.0]:
				SliceUi._tri(self, Vector2(mid + s * ((size.x - x0) * 0.5 - 24.0), y), Vector2(s, 0), 9.0, Color(SliceUi.RED, 0.55 + 0.45 * _lit))
		"keys":
			for i in 2:
				var wide := (size.x - x0) * 0.5
				var c := Vector2(x0 + wide * (i + 0.5), y)
				if _lit > 0.0 and part == i:
					draw_style_box(SliceUi.box(Color(SliceUi.RED, (0.28 if not waiting else 0.5 + 0.2 * sin(Time.get_ticks_msec() * 0.008)) * _lit), 7), Rect2(c.x - wide * 0.5 + 6, 6, wide - 12, size.y - 12))
				if waiting and part == i:
					var t := "Press a button" if i == 1 else "Press a key"
					SliceUi.draw_line(self, Vector2(c.x - SliceUi.line_width(t, f, 20) * 0.5, y), t, f, 20, SliceUi.INK)
				else:
					SliceUi.draw_code(self, SliceKeys.bound(value, i == 1), c, 30.0)
		"go":
			SliceUi._tri(self, Vector2(size.x - 28 + 5.0 * _lit, y), Vector2.RIGHT, 9.0, Color(SliceUi.RED, 0.5 + 0.5 * _lit))
