class_name SliceStylesPage
extends RefCounted
## The page "Your way": three ways to play side by side, each a small tree of moves; on the right the
## chosen move with its button, what it does, what it takes, and whether it can be learned or used now.
## What stands on it comes from slice/styles/tree.json.

const WIDE := 306.0
const TOP := 128.0

var menu: SliceMenu
var st: SliceStyles
var _side: Control
var _back: Control
var _spots := {} ## id -> SliceStylesPage.Spot
var _now := ""
var _forget: SliceRow
var _asked := false
var _k := 1.0


func build(root: Control, at := "") -> void:
	st = menu.main.level.styles
	var book := SliceStyles.read()
	var room := root.get_viewport_rect().size
	_k = minf(1.0, (room.x - 560.0) / (WIDE * 3.0 + 40.0))
	_back = Control.new()
	_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back.position = Vector2(60, TOP)
	_back.size = Vector2(WIDE * 3.0 + 40.0, 706.0)
	_back.scale = Vector2.ONE * minf(_k, (room.y - TOP - 90.0) / 706.0)
	_back.set_meta("page", self) # keeps this alive as long as the page
	_back.draw.connect(_draw_back)
	root.add_child(_back)
	var left := 60.0 + _back.size.x * _back.scale.x + 24.0
	_side = Control.new()
	_side.set_anchors_preset(Control.PRESET_FULL_RECT)
	_side.offset_left = left
	_side.offset_top = TOP
	_side.offset_right = -50.0
	_side.offset_bottom = -84.0
	SliceUi.leaf(_side, -1.0, true, 9.0)
	_side.draw.connect(_draw_side)
	_side.add_to_group("shows_buttons")
	root.add_child(_side)
	for m in book.moves:
		var s := Spot.new()
		s.page = self
		s.id = m.id
		s.position = _place(m) - Vector2(50, 40)
		s.size = Vector2(100, 112)
		_back.add_child(s)
		_spots[m.id] = s
	_forget = SliceRow.make("go", "Forget all moves and choose anew")
	_forget.position = Vector2(20, 652)
	_forget.size = Vector2(430, 50)
	_forget.on_press = _start_over
	_forget.focus_entered.connect(func():
		_now = ""
		_side.queue_redraw())
	_forget.focus_exited.connect(func():
		_asked = false
		_forget.words = "Forget all moves and choose anew"
		_forget.queue_redraw())
	_back.add_child(_forget)
	menu._go(_spots[at if _spots.has(at) else _first()])


## Where he most likely wants to look: something he can learn, in the way he has gone furthest.
func _first() -> String:
	var ways: Array = SliceStyles.read().ways.map(func(w): return w.id)
	ways.sort_custom(func(a, b): return st.count(a) > st.count(b))
	for w in ways:
		for m in SliceStyles.read().moves:
			if m.way == w and st.bar(m.id) == "":
				return m.id
	return "v_whirl"


func _place(m: Dictionary) -> Vector2:
	var i: int = SliceStyles.read().ways.map(func(w): return w.id).find(m.way)
	return Vector2(i * (WIDE + 20.0) + WIDE * 0.5 + (float(m.at[0]) - 1.0) * 92.0, 154.0 + float(m.at[1]) * 128.0)


func _start_over() -> void:
	if not _asked:
		_asked = true
		_forget.words = "Press again to forget them all"
	elif st.forget():
		_forget.words = "Your lessons and flowers are free again"
		_asked = false
	else:
		_forget.words = "Not in a fight" if not st.d.known.is_empty() else "You have learned no move yet"
	_forget.queue_redraw()
	_fresh()


func _press(id: String) -> void:
	if st.learn(id):
		menu.main.level.audio.play("conch", -8.0, 0.0)
		_spots[id].glow = 1.0
	_fresh()


func _fresh() -> void:
	for id in _spots:
		_spots[id].queue_redraw()
	_back.queue_redraw()
	_side.queue_redraw()


## One move: a round picture with its name under it.
class Spot extends Control:
	var page: SliceStylesPage
	var id := ""
	var glow := 0.0
	var _lit := 0.0

	func _ready() -> void:
		focus_mode = Control.FOCUS_ALL
		mouse_entered.connect(grab_focus)
		focus_entered.connect(func():
			get_tree().call_group("menu_sounds", "tick_sound")
			page._now = id
			page._side.queue_redraw())

	func _process(dt: float) -> void:
		var want := 1.0 if has_focus() else 0.0
		if _lit != want or glow > 0.0:
			_lit = move_toward(_lit, want, dt * 9.0)
			glow = maxf(0.0, glow - dt)
			queue_redraw()

	func _gui_input(ev: InputEvent) -> void:
		if ev.is_action_pressed("ui_accept") or ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
			accept_event()
			get_tree().call_group("menu_sounds", "press_sound")
			page._press(id)

	func _draw() -> void:
		var m := SliceStyles.move(id)
		var c := Vector2(size.x * 0.5, 40)
		var have := page.st.knows(id)
		var can := page.st.bar(id) == ""
		if glow > 0.0:
			draw_circle(c, 38.0 + 30.0 * (1.0 - glow), Color(SliceUi.GOLD, glow * 0.6), true, -1.0, true)
		draw_circle(c, 35.0, SliceUi.LEAF_LIT if have else Color("d8b878") if can else Color(0.16, 0.27, 0.26), true, -1.0, true)
		draw_arc(c, 35.0, 0, TAU, 48, SliceUi.SAFFRON if have else SliceUi.GOLD if can else Color(SliceUi.GOLD, 0.35), 4.0 if have or can else 2.0, true)
		if _lit > 0.0:
			draw_arc(c, 41.0, 0, TAU, 48, Color(SliceUi.IVORY, _lit), 3.0, true)
		SliceUi.draw_icon(self, "hands" if m.icon == "nameshield" and not SliceDevotion.rama_known else m.icon, c, 48.0, Color.WHITE if have or can else Color(0.7, 0.75, 0.72, 0.45))
		if have:
			var q := c + Vector2(26, 24)
			draw_circle(q, 11.0, Color("2f6b1f"), true, -1.0, true)
			draw_polyline(PackedVector2Array([q + Vector2(-5, 0), q + Vector2(-1, 5), q + Vector2(6, -5)]), SliceUi.IVORY, 2.5, true)
		var f := SliceUi.body_font()
		var col := SliceUi.IVORY if have or can or _lit > 0.5 else Color(SliceUi.IVORY, 0.62)
		var lines: Array = [m.name]
		if SliceUi.line_width(m.name, f, 17) > 128.0: # in two lines, broken near the middle
			var words: PackedStringArray = str(m.name).split(" ")
			var cut := ceili(words.size() * 0.5) if words.size() != 3 else 2 if words[0].length() < 5 else 1
			lines = [" ".join(words.slice(0, cut)), " ".join(words.slice(cut))]
		for i in lines.size():
			var w := SliceUi.line_width(lines[i], f, 17)
			SliceUi.draw_line(self, Vector2(size.x * 0.5 - w * 0.5, 87 + i * 18), lines[i], f, 17, col, 4)


func _draw_back() -> void:
	var book := SliceStyles.read()
	var t := SliceUi.title_font()
	var f := SliceUi.body_font()
	_back.draw_style_box(SliceUi.box(SliceUi.LEAF, 8, Color(SliceUi.RED, 0.6), 2), Rect2(12, 648, 446, 56))
	for i in book.ways.size():
		var w: Dictionary = book.ways[i]
		var x: float = i * (WIDE + 20.0)
		_back.draw_style_box(SliceUi.box(Color(SliceUi.SHADE, 0.86), 14, Color(SliceUi.GOLD, 0.45), 2), Rect2(x, 0, WIDE, 636))
		SliceUi.draw_icon(_back, w.icon, Vector2(x + 44, 46), 56.0)
		SliceUi.draw_line(_back, Vector2(x + 84, 32), w.name, t, 34, SliceUi.GOLD)
		SliceUi.draw_line(_back, Vector2(x + 84, 62), w.means, f, 20, SliceUi.IVORY)
		var n := st.unused(w.coin)
		var word := "%d %s%s to use" % [n, w.coin, "" if n == 1 else "s"] if n > 0 else "No %s to use yet" % w.coin
		var wide := SliceUi.line_width(word, f, 18)
		SliceUi.draw_line(_back, Vector2(x + WIDE * 0.5 - wide * 0.5, 94), word, f, 18, SliceUi.GREEN if n > 0 else Color(SliceUi.IVORY, 0.7))
		for m in book.moves:
			if m.way != w.id:
				continue
			var from: Array = m.get("after", []) if not m.has("many") else book.moves.filter(func(o): return o.way == m.way and int(o.at[1]) == int(m.at[1]) - 1).map(func(o): return o.id)
			for a in from:
				_back.draw_line(_place(SliceStyles.move(a)), _place(m), SliceUi.SAFFRON if st.knows(a) and st.knows(m.id) else Color(SliceUi.GOLD, 0.6 if st.knows(a) else 0.22), 4.0 if st.knows(m.id) else 2.5, true)


func _draw_side() -> void:
	var f := SliceUi.body_font()
	var t := SliceUi.title_font()
	var s := _side.size
	var y := 34.0
	if _now == "":
		_para("Forgetting costs nothing. All your lessons and flowers come back to you, and you can choose again.", y, 24, SliceUi.INK, s.x - 80)
		return
	var m := SliceStyles.move(_now)
	var w := SliceStyles.way(m.way)
	SliceUi.draw_line(_side, Vector2(40, y + 10), "%s, %s" % [w.name, str(w.means).to_lower()], f, 20, SliceUi.INK_SOFT)
	var big := 36
	while big > 24 and SliceUi.line_width(m.name, t, big) > s.x - 80:
		big -= 1
	SliceUi.draw_line(_side, Vector2(40, y + 48), m.name, t, big, SliceUi.RED)
	y += 88.0
	var use: String = m.use.replace("[s_shield]", st.lv.devotion.shield_button())
	var small := 24
	while small > 16 and SliceUi.line_width(use, f, small) > s.x - 80:
		small -= 1
	SliceUi.draw_line(_side, Vector2(40, y + 10), use, f, small, SliceUi.INK)
	y += 44.0
	y += _para(SliceDevotion.plain(m.tell), y, 23, SliceUi.INK, s.x - 80) + 18.0
	if m.has("with"):
		var names := (m["with"] as Array).map(func(q): return str(SliceMoves.KIT[q].name).to_lower())
		y += _para("Works with: " + ", ".join(names), y, 20, SliceUi.INK_SOFT, s.x - 80) + 10.0
	if m.get("lotus", 0) > 0:
		var whole: float = float(m.lotus) / 10.0
		var line := "Takes the whole lotus" if whole >= 10.0 else "Takes half a petal of the lotus for each light" if whole < 1.0 else "Takes %s petals of the lotus" % str(snappedf(whole, 0.5)).trim_suffix(".0")
		y += _para(line, y, 20, SliceUi.INK_SOFT, s.x - 80) + 10.0
	SliceUi.divider(_side, Vector2(s.x * 0.5, y + 10), minf(170.0, s.x * 0.35), SliceUi.RED, 7.0)
	y += 38.0
	y += _para(w.tell, y, 19, SliceUi.INK_SOFT, s.x - 80)
	var have := st.knows(_now)
	var bar := st.bar(_now)
	var say := "Learn it" if bar == "" else bar
	if have:
		say = st.ready_(_now)
		if say == "":
			say = "You can use it now"
	var good := have and st.ready_(_now) == "" or bar == ""
	var cost := ""
	if not have:
		cost = "One %s" % w.coin if int(m.cost) == 1 else "Two %ss" % w.coin
	var high := f.get_multiline_string_size(say, HORIZONTAL_ALIGNMENT_CENTER, s.x - 110, 23).y
	var foot := Rect2(36, s.y - 44 - high, s.x - 72, high + 18)
	if cost != "":
		var cw := SliceUi.line_width("It takes " + cost.to_lower(), f, 19)
		SliceUi.draw_line(_side, Vector2(s.x * 0.5 - cw * 0.5, foot.position.y - 18), "It takes " + cost.to_lower(), f, 19, SliceUi.INK_SOFT)
	_side.draw_style_box(SliceUi.box(Color("2f6b1f") if good else Color(SliceUi.INK_SOFT, 0.85), 10, Color(SliceUi.GOLD, 0.8), 2), foot)
	_side.draw_multiline_string(f, Vector2(55, foot.position.y + 9 + f.get_ascent(23)), say, HORIZONTAL_ALIGNMENT_CENTER, s.x - 110, 23, 3, SliceUi.LEAF_LIT)


func _para(what: String, y: float, size: int, col: Color, wide: float) -> float:
	var f := SliceUi.body_font()
	_side.draw_multiline_string(f, Vector2(40, y + f.get_ascent(size) * 0.5), what, HORIZONTAL_ALIGNMENT_LEFT, wide, size, 9, col)
	return f.get_multiline_string_size(what, HORIZONTAL_ALIGNMENT_LEFT, wide, size, 9).y
