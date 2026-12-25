class_name SliceLeafButton
extends Button
## One line of a menu: a strip of palm leaf. The chosen one is lit, slides out
## a little and carries a red tilak mark.

const TALL := 60.0
const GAP := 13.0
const HOLE := 30.0

var words := ""
var small := "" ## a second, softer word at the right end
var dim := false
var always := false ## the one that matters on its page: lit even when the keys are elsewhere
var _lit := 0.0
var _mat: ShaderMaterial
var home := Vector2.ZERO


static func make(t: String, wide: float, cb: Callable, small_ := "", dim_ := false) -> SliceLeafButton:
	var b := SliceLeafButton.new()
	b.words = t
	b.small = small_
	b.dim = dim_
	b.size = Vector2(wide, TALL)
	b.custom_minimum_size = b.size
	var none := StyleBoxEmpty.new()
	for s in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		b.add_theme_stylebox_override(s, none)
	b._mat = SliceUi.leaf(b, HOLE, false, float(hash(t) % 40))
	b.mouse_entered.connect(b.grab_focus) # one thing is lit, never two
	b.focus_entered.connect(func(): b.get_tree().call_group("menu_sounds", "tick_sound"))
	b.pressed.connect(func():
		b.get_tree().call_group("menu_sounds", "press_sound")
		if cb.is_valid():
			cb.call())
	return b


func _process(dt: float) -> void:
	var want := 1.0 if has_focus() else 0.6 if always else 0.0
	if _lit == want:
		return
	_lit = move_toward(_lit, want, dt * 9.0)
	_mat.set_shader_parameter("lit", _lit)
	position.x = home.x + 20.0 * smoothstep(0.0, 1.0, _lit)
	queue_redraw()


func _draw() -> void:
	var f := SliceUi.title_font()
	var col := SliceUi.INK.lerp(SliceUi.RED, _lit)
	if dim:
		col = Color(SliceUi.INK_SOFT, 0.75).lerp(SliceUi.INK, _lit)
	# ruled lines, as the scribe drew them before he wrote
	for y in [9.0, size.y - 10.0]:
		draw_line(Vector2(56, y), Vector2(size.x - 16, y), Color(SliceUi.RED, 0.26 + 0.4 * _lit), 1.2, true)
	SliceUi.draw_line(self, Vector2(62, size.y * 0.5 + 1), words, f, 29, col)
	if small != "":
		var w := SliceUi.line_width(small, SliceUi.body_font(), 20)
		SliceUi.draw_line(self, Vector2(size.x - w - 22, size.y * 0.5 + 1), small, SliceUi.body_font(), 20, SliceUi.INK_SOFT)


## A column of leaves, threaded on a red cord like the pages of an old book.
class Column extends Control:
	var _n := 0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func put(b: SliceLeafButton) -> SliceLeafButton:
		b.home = Vector2(0, _n * (TALL + GAP))
		b.position = b.home
		add_child(b)
		_n += 1
		custom_minimum_size = Vector2(b.size.x + 24, _n * (TALL + GAP))
		size = custom_minimum_size
		return b

	func _ready() -> void:
		var cord := Control.new()
		cord.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cord.z_index = 1
		cord.draw.connect(func():
			var was := Vector2.INF
			for b in get_children():
				if not b is SliceLeafButton:
					continue
				var at: Vector2 = b.position + Vector2(HOLE, TALL * 0.5)
				if was != Vector2.INF:
					var pts := PackedVector2Array()
					for i in 9:
						var k := i / 8.0
						pts.append(was.lerp(at, k) + Vector2(sin(k * PI) * -4.0, 0))
					cord.draw_polyline(pts, Color("5c130c"), 5.0, true)
					cord.draw_polyline(pts, Color("d2452f"), 2.6, true)
				was = at)
		add_child(cord)
		set_meta("cord", cord)

	func _process(_dt: float) -> void:
		(get_meta("cord") as Control).queue_redraw()
