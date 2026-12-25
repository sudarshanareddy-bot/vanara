class_name SliceFilm
extends CanvasLayer
## A cutscene told in old paintings: each fills the screen, the view drifts
## over it as an eye would, and a palm leaf at the foot tells what happens.
## It goes on by itself, faster with a button, and can be skipped at once.

signal over

const FADE := 0.9
const LIGHT := """
shader_type canvas_item;
// as if a lamp were held to the page: warm in the middle, dusk at the edges
void fragment() {
	vec2 q = UV - vec2(0.5, 0.46);
	float d = length(q * vec2(1.0, 0.92));
	float flick = 0.015 * sin(TIME * 7.3) + 0.012 * sin(TIME * 11.9 + 1.0);
	float edge = smoothstep(0.34, 0.86, d + flick);
	float foot = smoothstep(0.62, 1.0, UV.y) * 0.5;
	COLOR = vec4(0.03, 0.075, 0.065, clamp(edge * 0.86 + foot, 0.0, 0.95));
}
"""

var panels: Array = []
var at := -1
var t := 0.0
var _pages: Array = [] ## {tex, panel, t}: the one shown and the one fading out
var _root: Control
var _paint: Control
var _leaf: Control
var _words: Label
var _tag: Label
var _keys: Control
var _shut := false
var _black: ColorRect


func _init() -> void:
	layer = 12
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


func _ready() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	_paint = Control.new()
	_paint.set_anchors_preset(Control.PRESET_FULL_RECT)
	_paint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paint.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_paint.draw.connect(_draw_pages)
	_root.add_child(_paint)
	var dusk := ColorRect.new()
	dusk.set_anchors_preset(Control.PRESET_FULL_RECT)
	dusk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = LIGHT
	dusk.material = m
	_root.add_child(dusk)
	_leaf = Control.new()
	_leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	SliceUi.leaf(_leaf, 34.0, false, 31.0)
	_root.add_child(_leaf)
	var rules := Control.new()
	rules.set_anchors_preset(Control.PRESET_FULL_RECT)
	rules.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rules.draw.connect(func():
		for y in [12.0, rules.size.y - 13.0]:
			rules.draw_line(Vector2(66, y), Vector2(rules.size.x - 22, y), Color(SliceUi.RED, 0.3), 1.2, true))
	_leaf.add_child(rules)
	_words = SliceUi.label(_leaf, "", SliceUi.body_font(), 29, SliceUi.INK)
	_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_words.position = Vector2(74, 22)
	_tag = SliceUi.label(_leaf, "", SliceUi.body_font(), 19, SliceUi.RED)
	_keys = Control.new()
	_keys.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_keys.add_to_group("shows_buttons")
	_keys.draw.connect(_draw_keys)
	_root.add_child(_keys)
	_black = ColorRect.new()
	_black.color = Color(0.02, 0.05, 0.045)
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_black)


func playing() -> bool:
	return visible


func play(list: Array) -> void:
	if list.is_empty():
		over.emit.call_deferred()
		return
	panels = list
	at = -1
	_shut = false
	_pages.clear()
	visible = true
	_black.color.a = 1.0
	for p in panels: # so that no page is late
		ResourceLoader.load_threaded_request(file(p.picture))
	_turn()


static func file(picture: String) -> String:
	return "res://slice/assets/story/%s.jpg" % picture


## How long a page stays: time to look, and to read it slowly.
func _stay() -> float:
	return 3.6 + panels[at].says.length() * 0.062


func _turn() -> void:
	at += 1
	if at >= panels.size():
		return _end()
	t = 0.0
	var p: Dictionary = panels[at]
	_pages.append({"tex": ResourceLoader.load_threaded_get(file(p.picture)) if ResourceLoader.load_threaded_get_status(file(p.picture)) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE else load(file(p.picture)), "panel": p, "t": 0.0, "stay": _stay()})
	_words.text = p.says
	_tag.text = p.tag
	var wide := minf(1120.0, _root.get_viewport_rect().size.x - 80.0)
	_words.size = Vector2(wide - 118.0, 10)
	var tall := 22.0 + _words.get_line_count() * _words.get_line_height() + 40.0
	SliceUi.pin(_leaf, Control.PRESET_CENTER_BOTTOM, Vector2(-wide * 0.5, -tall - 62.0), Vector2(wide, tall))
	_tag.position = Vector2(74, tall - 44.0)
	SliceUi.pin(_keys, Control.PRESET_CENTER_BOTTOM, Vector2(-wide * 0.5, -52.0), Vector2(wide - 6.0, 40))
	_leaf.modulate.a = 0.0


func skip() -> void:
	if not _shut:
		_shut = true
		t = 0.0


func _end() -> void:
	at = panels.size() - 1
	skip()


func _process(dt: float) -> void:
	if not visible:
		return
	dt /= maxf(Engine.time_scale, 0.01)
	t += dt
	for p in _pages:
		p.t += dt
	if _pages.size() > 1 and _pages[-1].t > FADE:
		_pages.pop_front()
	if _shut:
		_black.color.a = move_toward(_black.color.a, 1.0, dt * 2.6)
		if _black.color.a >= 1.0:
			visible = false
			_pages.clear()
			over.emit()
		return
	_black.color.a = move_toward(_black.color.a, 0.0, dt * 1.3)
	_leaf.modulate.a = move_toward(_leaf.modulate.a, 1.0 if t > 0.45 else 0.0, dt * 2.6)
	_paint.queue_redraw()
	_keys.queue_redraw()
	if t > _stay():
		_turn()


func _draw_pages() -> void:
	var s := _paint.size
	_paint.draw_rect(Rect2(Vector2.ZERO, s), Color(0.02, 0.05, 0.045))
	for i in _pages.size():
		var p: Dictionary = _pages[i]
		var a := 1.0 if i == 0 else smoothstep(0.0, FADE, p.t)
		var k := smoothstep(-0.12, 1.1, p.t / (p.stay + FADE))
		_paint.draw_texture_rect_region(p.tex, Rect2(Vector2.ZERO, s), view(p.tex, p.panel.from, p.panel.to, k, s), Color(1, 1, 1, a))


## The part of the picture that is seen. from and to: middle and width, as shares.
static func view(tex: Texture2D, from: Array, to: Array, k: float, screen: Vector2) -> Rect2:
	var size := tex.get_size()
	var wide := lerpf(from[2], to[2], k) * size.x
	var tall := wide * screen.y / screen.x
	if tall > size.y:
		wide *= size.y / tall
		tall = size.y
	var mid := Vector2(lerpf(from[0], to[0], k) * size.x, lerpf(from[1], to[1], k) * size.y)
	var r := Rect2(mid - Vector2(wide, tall) * 0.5, Vector2(wide, tall))
	r.position = r.position.clamp(Vector2.ZERO, size - r.size)
	return r


func _draw_keys() -> void:
	var f := SliceUi.body_font()
	var line := "[s_pause]  Skip      [s_interact]  Continue"
	SliceUi.draw_line(_keys, Vector2(_keys.size.x - SliceUi.line_width(line, f, 21), 20), line, f, 21, SliceUi.IVORY, 6)
	for i in panels.size(): # a petal for each page
		var c := Vector2(20 + i * 24.0, 30)
		_keys.draw_colored_polygon(SliceUi.petal(c, 21.0, 13.0), SliceUi.SAFFRON if i <= at else Color(SliceUi.IVORY, 0.35))


func _input(ev: InputEvent) -> void:
	if not visible:
		return
	if ev is InputEventMouseMotion:
		return
	SliceKeys.notice(ev)
	get_viewport().set_input_as_handled()
	if _shut:
		return
	if SliceKeys.hit(ev, "s_pause") or SliceKeys.hit(ev, "ui_cancel"):
		skip()
	elif t > 0.35 and (SliceKeys.hit(ev, "s_interact") or SliceKeys.hit(ev, "s_jump") or SliceKeys.hit(ev, "ui_accept") or SliceKeys.hit(ev, "s_attack")):
		if _leaf.modulate.a < 0.9: # first the words, then the next page
			_leaf.modulate.a = 1.0
			t = maxf(t, 0.5)
		else:
			_turn()
