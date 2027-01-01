class_name SliceAtlas
extends Control
## The large map as a sheet that can be moved: drag it, turn the wheel (or use
## the sticks), and click a sign to read what it is. What he has not found yet
## is not on it (finds.gd); land he has not seen lies under bare paper.

signal picked(o: Dictionary)

const FOG := """
shader_type canvas_item;
uniform sampler2D veil : filter_linear, repeat_disable;
uniform vec3 paper : source_color = vec3(0.86, 0.78, 0.6);
uniform vec2 mid; // the spot of the painting in the middle of the sheet,
uniform vec2 share; // how much of it is seen,
uniform float lean; // and how far it is turned
void fragment() {
	vec2 p = mid + mat2(vec2(cos(lean), -sin(lean)), vec2(sin(lean), cos(lean))) * ((UV - 0.5) * share);
	vec2 e = min(p, 1.0 - p);
	float s = texture(veil, clamp(p, 0.0, 1.0)).r;
	float grain = fract(sin(dot(floor(p * 900.0), vec2(12.9, 78.2))) * 43758.5);
	COLOR = vec4(paper * (0.93 + 0.07 * grain), (1.0 - smoothstep(0.12, 0.75, s)) * 0.9);
}
"""
const LOW := 1.0
const HIGH := 4.5

var chart: SliceChart
var lv: SliceLevel
var zoom := 1.35
var mid := Vector2(0.5, 0.5) ## which spot of the painting lies in the middle of the sheet
var on := {} ## the thing under the mouse, or nearest to the middle on a pad
var choice := {}
var _drag := false
var _moved := 0.0
var _fog: ColorRect
var _signs: Control


func setup(c: SliceChart) -> void:
	chart = c
	lv = c.lv
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	mid = c.painting.spot(lv.hero.position.x, lv.hero.position.z)
	_fog = ColorRect.new()
	_fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = FOG
	if lv.finds.veil == null:
		lv.finds._weave()
	m.set_shader_parameter("veil", lv.finds.veil)
	_fog.material = m
	add_child(_fog)
	_signs = Control.new()
	_signs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_signs.set_anchors_preset(Control.PRESET_FULL_RECT)
	_signs.draw.connect(_draw_signs)
	add_child(_signs)
	resized.connect(_settle)
	_settle.call_deferred()


func _side() -> float:
	return maxf(size.x, size.y) * zoom


func _settle() -> void:
	var c := absf(cos(chart.lean))
	var s := absf(sin(chart.lean))
	var half := (Vector2(c * size.x + s * size.y, s * size.x + c * size.y) * 0.5 / _side()).min(Vector2(0.5, 0.5))
	mid = mid.clamp(half, Vector2.ONE - half)
	_fog.position = Vector2(14, 14)
	_fog.size = size - Vector2(28, 28)
	var m: ShaderMaterial = _fog.material
	m.set_shader_parameter("mid", mid)
	m.set_shader_parameter("share", (size - Vector2(28, 28)) / _side())
	m.set_shader_parameter("lean", chart.lean)
	queue_redraw()
	_signs.queue_redraw()


## The spot of the painting under a point of the sheet: the sheet lies as the camera looks (chart.lean).
func spot_at(p: Vector2) -> Vector2:
	return mid + ((p - size * 0.5) / _side()).rotated(-chart.lean)


func put(x: float, z: float) -> Vector2:
	return size * 0.5 + ((chart.painting.spot(x, z) - mid) * _side()).rotated(chart.lean)


func zoom_at(k: float, at: Vector2) -> void:
	var before := spot_at(at)
	zoom = clampf(zoom * k, LOW, HIGH)
	mid = before - ((at - size * 0.5) / _side()).rotated(-chart.lean)
	_settle()


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP and ev.pressed:
			zoom_at(1.15, ev.position)
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN and ev.pressed:
			zoom_at(1.0 / 1.15, ev.position)
		elif ev.button_index == MOUSE_BUTTON_LEFT:
			_drag = ev.pressed
			if ev.pressed:
				_moved = 0.0
			elif _moved < 6.0:
				choose(_nearest(ev.position))
		accept_event()
	elif ev is InputEventMouseMotion:
		if _drag:
			_moved += ev.relative.length()
			mid -= (ev.relative / _side()).rotated(-chart.lean)
			_settle()
		else:
			_over(_nearest(ev.position))
	elif ev is InputEventMagnifyGesture:
		zoom_at(ev.factor, ev.position)
	elif ev is InputEventPanGesture:
		mid += (ev.delta * 12.0 / _side()).rotated(-chart.lean)
		_settle()


## Sticks and arrow keys move it; triggers, plus and minus bring it nearer.
func _process(dt: float) -> void:
	var v := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var pad := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if pad.length() > 0.25:
		v += pad
	if v.length() > 0.2:
		mid += (v * dt * 620.0 / _side()).rotated(-chart.lean)
		_settle()
	var z := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)
	z += float(Input.is_physical_key_pressed(KEY_EQUAL) or Input.is_physical_key_pressed(KEY_KP_ADD)) - float(Input.is_physical_key_pressed(KEY_MINUS) or Input.is_physical_key_pressed(KEY_KP_SUBTRACT))
	if absf(z) > 0.15:
		zoom_at(1.0 + z * dt * 1.4, size * 0.5)
	if SliceKeys.pad:
		_over(_nearest(size * 0.5, 60.0))
		if Input.is_action_just_pressed("ui_accept"):
			choose(on)


func _nearest(p: Vector2, far := 24.0) -> Dictionary:
	var best := {}
	for o in all():
		var d := put(o.at.x, o.at.z).distance_to(p) if o.at is Vector3 else (o.at as Vector2).distance_to(p)
		if d < far:
			far = d
			best = o
	return best


func _over(o: Dictionary) -> void:
	if o.get("id", "") != on.get("id", ""):
		on = o
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if not o.is_empty() else Control.CURSOR_ARROW
		_signs.queue_redraw()
		picked.emit(o if not o.is_empty() else choice)


func choose(o: Dictionary) -> void:
	choice = o
	_signs.queue_redraw()
	picked.emit(o)


## What stands on the sheet: all he has found, and the far places he knows.
func all() -> Array:
	var out: Array = lv.finds.things().filter(lv.finds.knows)
	for p in lv.world.country.places:
		if lv.lookouts.knows(p.name):
			var q := chart.painting.on_map(p)
			out.append({"id": "far:" + p.name, "kind": "far", "at": Vector3(q.x, 0, q.y), "name": p.name, "tells": p.get("note", ""), "done": false})
	return out


func _draw() -> void:
	chart._frame(self, Rect2(Vector2.ZERO, size))
	var at := PackedVector2Array([Vector2(14, 14), Vector2(size.x - 14, 14), size - Vector2(14, 14), Vector2(14, size.y - 14)])
	draw_polygon(at, PackedColorArray([Color.WHITE]), PackedVector2Array(Array(at).map(spot_at)), chart.land)


func _inside(p: Vector2, by := 20.0) -> bool:
	return Rect2(Vector2.ZERO, size).grow(-by).has_point(p)


func _draw_signs() -> void:
	var ci := _signs
	var font := SliceUi.title_font()
	var body := SliceUi.body_font()
	var asked: Array = lv.objectives.list.map(func(o): return o.id)
	for o in all():
		var p := put(o.at.x, o.at.z)
		if not _inside(p):
			continue
		var lit: bool = o.id in [on.get("id", ""), choice.get("id", "")]
		if lit and o.kind != "far":
			ci.draw_circle(p, 17.0, Color(SliceUi.IVORY, 0.55), true, -1.0, true)
		match o.kind:
			"far":
				var w := font.get_string_size(o.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x
				ci.draw_string_outline(font, p + Vector2(-w * 0.5, 23), o.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, 9, Color(SliceChart.PAPER, 0.95))
				ci.draw_string(font, p + Vector2(-w * 0.5, 23), o.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color("8f2f1e") if lit else SliceChart.INK)
				continue
			"look":
				ci.draw_line(p, p + Vector2(0, -20), SliceChart.INK, 3.0, true)
				ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-1, -23), p + Vector2(17, -17), p + Vector2(-1, -10)]), SliceChart.INK)
				ci.draw_colored_polygon(PackedVector2Array([p + Vector2(1, -20.5), p + Vector2(13, -17), p + Vector2(1, -12.5)]), SliceUi.SAFFRON if o.done else Color(SliceChart.PAPER, 0.95))
			"stone", "place":
				ci.draw_circle(p, 6.0, Color(SliceUi.SHADE, 0.9), true, -1.0, true)
				ci.draw_circle(p, 3.8, SliceUi.SAFFRON if o.kind == "stone" else Color("cdbb95"), true, -1.0, true)
			"lamp":
				ci.draw_circle(p, 8.0, Color(SliceUi.SHADE, 0.95), true, -1.0, true)
				ci.draw_circle(p, 5.2, SliceUi.LEAF_LIT if o.done else Color("6b7a72"), true, -1.0, true)
			_:
				if o.get("main", false) and not o.done: # what comes later is no goal yet
					continue
				if not o.id in asked: # a place he knows, never with the look of a goal
					ci.draw_circle(p, 6.0, Color(SliceUi.SHADE, 0.9), true, -1.0, true)
					ci.draw_circle(p, 3.8, SliceUi.GREEN if o.done else SliceObjectives.colour("side"), true, -1.0, true)
		if zoom > 2.1 and o.kind != "far" and not o.id in asked:
			SliceUi.draw_line(ci, p + Vector2(18, 0), o.name, body, 18, Color(SliceUi.IVORY, 0.92), 6)
	for a in lv.allies.band:
		var p := put(a.position.x, a.position.z)
		ci.draw_circle(p, 7.0, Color(SliceUi.SHADE, 0.95), true, -1.0, true)
		ci.draw_circle(p, 5.0, SliceUi.GREEN, true, -1.0, true)
	for o in lv.objectives.list:
		if o.has("zone"):
			SliceChart.zone_(ci, put(o.zone[0], o.zone[1]), o.zone[2] / (chart.painting.reach * 2.0) * _side())
	chart._dots(ci, func(p: Vector3) -> Vector2: return put(p.x, p.z), 3.0, _inside)
	for i in range(lv.objectives.list.size() - 1, -1, -1):
		var o: Dictionary = lv.objectives.list[i]
		var spots: Array = o.marks.map(func(q): return q.at)
		for j in spots.size():
			var p := put(spots[j].x, spots[j].z)
			SliceChart.sign_(ci, p, (14.0 if o.look == "goal" else 9.0) * (1.0 if j == 0 else 0.6), o.look)
	chart._me(ci, put(lv.hero.position.x, lv.hero.position.z), 14.0)
	chart._compass(ci, Vector2(size.x - 74.0, size.y - 78.0))
