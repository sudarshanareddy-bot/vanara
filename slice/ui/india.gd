class_name SliceIndia
extends Control
## The map behind the page "Levels": old Bharata and Lanka, painted from the real
## coast, hills and rivers (tools/india_map/paint.py), with three nearer pictures.
## It glides to the chapter that is open and draws the road, names and signs.

signal picked(chapter: int)

## Each picture: west, east, south, in degrees. The same as VIEWS in paint.py.
const PICTURES := {"india": [54.0, 112.0, 0.0], "south": [70.2, 89.2, 5.2], "kishkindha": [76.43, 76.58, 15.296], "bridge": [78.95, 80.6, 8.70]}
const LEFT := 0.30 ## where the chapter's place comes to stand: the leaf covers the right side
const PAPER := Color(0.97, 0.91, 0.74)
const WATER := Color(0.86, 0.94, 0.90)
## The road, one stretch for each chapter that is reached by it.
const ROAD := {
	2: [[76.4935, 15.3565], [76.482, 15.350], [76.474, 15.340], [76.4665, 15.3335]],
	3: [[76.4665, 15.3335], [76.474, 15.327], [76.482, 15.3255], [76.4905, 15.3283]],
	4: [[76.4905, 15.3283], [76.488, 15.337], [76.483, 15.349], [76.4755, 15.3527]],
	5: [[76.4755, 15.3527], [76.455, 15.345], [76.60, 14.6], [77.3, 13.3], [77.78, 12.12]],
	6: [[77.78, 12.12], [78.5, 12.35], [79.07, 12.23], [78.8, 11.0], [78.0, 10.0], [77.35, 9.07]],
	7: [[77.35, 9.07], [77.55, 8.55], [77.55, 8.08]],
	8: [[77.55, 8.08], [78.05, 8.75], [78.82, 9.28], [79.20, 9.28], [79.33, 9.245], [79.44, 9.165]],
	9: [[79.44, 9.165], [79.525, 9.14], [79.61, 9.115], [79.695, 9.09], [80.0, 8.85], [80.3, 8.3], [80.76, 7.96]],
	10: [[80.76, 7.96], [80.74, 8.05], [80.65, 8.11]]}
const FLIGHT := [[80.7, 8.0], [79.5, 9.3], [77.2, 12.0], [76.47, 15.34], [77.8, 19.6], [80.0, 24.0], [82.2, 26.8]]
const HOME := [[82.2, 26.8], [83.2, 23.2], [81.8, 19.0], [79.2, 16.2], [76.47, 15.34]]
const BRIDGE := [Vector2(79.44, 9.165), Vector2(79.695, 9.09)]
## Names from the Ramayana: words, longitude, latitude, size, over water, turned (degrees).
const NAMES := {
	"india": [["Himavat", 81.5, 30.0, 25, false, 12], ["Ganga", 85.6, 24.75, 17, true, 0], ["Yamuna", 77.0, 27.4, 15, true, 35], ["Sarayu", 85.2, 28.0, 15, true, 0],
		["Chitrakuta", 80.2, 24.6, 15, false, 0], ["Vindhya hills", 76.3, 22.75, 17, false, -4], ["Dandaka forest", 80.9, 20.4, 21, false, 0], ["Panchavati", 73.9, 20.4, 15, false, 0],
		["Godavari", 77.7, 18.5, 15, true, 10], ["Lanka", 81.2, 4.7, 21, false, 0], ["Ayodhya", 85.6, 26.55, 21, false, 0], ["Kishkindha", 73.1, 14.6, 19, false, 0],
		["The Southern Ocean", 69.0, 9.5, 24, true, 0]],
	"south": [["Kaveri", 78.55, 11.0, 19, true, 0], ["Mahendra", 76.7, 8.55, 19, false, 0], ["Lanka", 80.75, 7.35, 32, false, 0],
		["Tamraparni", 78.45, 8.45, 16, true, 0], ["The Southern Ocean", 78.55, 7.25, 26, true, 0], ["Kanyakumari", 78.55, 7.85, 16, false, 0]],
	"kishkindha": [["Tungabhadra, the river Pampa", 76.4505, 15.3432, 20, true, 0], ["Kishkindha", 76.4935, 15.3655, 24, false, 0], ["Pampa lake", 76.4475, 15.3585, 18, true, 0]],
	"bridge": [["Rameswaram", 79.29, 9.335, 21, false, 0], ["Dhanushkodi", 79.36, 9.13, 19, false, 0], ["Mannar", 79.86, 8.93, 19, false, 0], ["Lanka", 80.25, 9.0, 34, false, 0], ["The Bridge of Rama", 79.57, 9.02, 22, true, 14]]}
## On the map of all India the places lie close: their signs stand apart, each on a thread.
const APART := {4: Vector2(-46, -30), 5: Vector2(58, -20), 6: Vector2(-62, -6), 7: Vector2(-40, 34), 8: Vector2(62, -34), 9: Vector2(60, 34), 10: Vector2(78, -14), 11: Vector2(22, 14)}

var chapter := 0
var reached := 1 ## the chapter where the story stands
var full := {} ## chapters that are finished
var _over := 0
var _first := false ## just opened
var _now := "" ## the picture in front
var _views := {} ## picture -> its layer
var _ink: Control
var _tween: Tween
var _time := 0.0
var _signs: Array = [] ## [chapter, where on the screen, how large], as last drawn


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	for p in PICTURES:
		var v := View.new()
		v.picture = p
		_views[p] = v
		add_child(v)
	_ink = Control.new()
	_ink.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ink.draw.connect(_draw_ink)
	add_child(_ink)
	resized.connect(func():
		if chapter > 0:
			_go(true))


static func deg(lat: float) -> float: # north is up, as on every sea chart
	return -rad_to_deg(asinh(tan(deg_to_rad(lat))))


static func ground(picture: String) -> Rect2:
	var p: Array = PICTURES[picture]
	var h: float = (p[1] - p[0]) * 9.0 / 16.0
	return Rect2(p[0], deg(p[2]) - h, p[1] - p[0], h)


## Shows a chapter's place. The first time it comes down from the map of all India.
func show_chapter(n: int, at_once := false) -> void:
	if n == chapter:
		return
	if chapter == 0 and not at_once:
		_now = "india"
		_first = true
		_views.india.cam = _fit(ground("india"), "india")
		_views.india.modulate.a = 1.0
	chapter = n
	_go(at_once)


func _go(at_once: bool) -> void:
	if size.x < 10.0:
		return
	var c: Dictionary = SliceChapters.ALL[chapter - 1]
	var g := ground(c.picture)
	var to := g
	if c.picture == "kishkindha": # all four chapters of the city are seen together
		to = _around(Vector2(76.480, deg(15.343)), 0.142)
	elif c.has("wide"):
		var middle: Array = c.get("look", c.at)
		to = _around(Vector2(middle[0], deg(middle[1])), c.wide)
	to = _fit(to, c.picture)
	if _tween:
		_tween.kill()
	var new: View = _views[c.picture]
	if at_once or _now == "":
		for v: View in _views.values():
			v.modulate.a = 1.0 if v == new else 0.0
		_now = c.picture
		new.cam = to
		_ink.modulate.a = 1.0
		return
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if _now == c.picture:
		_tween.tween_property(new, "cam", to, 0.9)
		_tween.tween_property(new, "modulate:a", 1.0, 0.3)
		_tween.tween_property(_ink, "modulate:a", 1.0, 0.3)
		return
	var old: View = _views[_now]
	var nearer := to.size.x < old.cam.size.x
	var goal := to.position + to.size * Vector2(LEFT, 0.5)
	var wait := 0.7 if _first else 0.0 # all of India is seen for a moment
	_first = false
	if nearer: # fly down to the place while its own picture comes up
		var w := maxf(to.size.x, old.cam.size.x * 0.3)
		_tween.tween_property(old, "cam", _fit(_around(goal, w), _now), 1.0).set_delay(wait)
	new.cam = _fit(_about(to, 1.25 if nearer else 0.8), c.picture)
	move_child(new, _views.size() - 1)
	new.modulate.a = 0.0
	_tween.tween_property(_ink, "modulate:a", 0.0, 0.3).set_delay(wait)
	_tween.tween_property(new, "modulate:a", 1.0, 0.6).set_delay(wait + 0.45 if nearer else 0.0)
	_tween.tween_property(new, "cam", to, 1.1).set_delay(wait + 0.3 if nearer else 0.0)
	_tween.chain().tween_callback(func():
		_now = c.picture
		for v: View in _views.values():
			if v != new:
				v.modulate.a = 0.0)
	_tween.chain().tween_property(_ink, "modulate:a", 1.0, 0.35)


func _around(p: Vector2, wide: float) -> Rect2:
	var s := Vector2(wide, wide * size.y / size.x)
	return Rect2(p - s * Vector2(LEFT, 0.5), s)


static func _about(r: Rect2, k: float) -> Rect2:
	var s := r.size * k
	return Rect2(r.position + (r.size - s) * Vector2(LEFT, 0.5), s)


## In the shape of the screen, and never past the rim of the picture.
func _fit(r: Rect2, picture: String) -> Rect2:
	var g := ground(picture)
	var w := minf(r.size.x, minf(g.size.x, g.size.y * size.x / size.y))
	var s := Vector2(w, w * size.y / size.x)
	var p := r.position + (r.size - s) * Vector2(LEFT, 0.5)
	return Rect2(p.clamp(g.position, g.end - s), s)


func _process(dt: float) -> void:
	_time += dt
	_ink.queue_redraw()


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouse:
		_over = 0
		for s in _signs:
			if ev.position.distance_to(s[1]) < s[2] + 6.0:
				_over = s[0]
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if _over > 0 else Control.CURSOR_ARROW
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and _over > 0:
		accept_event()
		picked.emit(_over)


# ------------------------------------------------------------------ what is drawn on it
func spot(lon: float, lat: float) -> Vector2:
	var cam: Rect2 = _views[_now].cam
	return (Vector2(lon, deg(lat)) - cam.position) / cam.size * size


func _draw_ink() -> void:
	if _now == "":
		return
	var c: Dictionary = SliceChapters.ALL[chapter - 1]
	_draw_bridge()
	for n in ROAD:
		if (n < 5) != (_now == "kishkindha"): # the city has roads of its own
			continue
		_road(ROAD[n], n <= reached, n == chapter)
	if chapter == 11:
		_road(FLIGHT, true, true, SliceUi.GOLD)
		_road(HOME, true, true, SliceUi.SAFFRON)
	for n in NAMES[_now]:
		_name(n)
	if c.has("shrine") and _now == c.picture:
		_shrine(c)
	_signs.clear()
	for i in SliceChapters.ALL.size():
		if i + 1 != chapter:
			_sign(i + 1)
	_sign(chapter)


func _curve(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in pts.size() - 1:
		var q: Array = [pts[maxi(i - 1, 0)], pts[i], pts[i + 1], pts[mini(i + 2, pts.size() - 1)]].map(func(a): return spot(a[0], a[1]))
		for k in 16:
			out.append(q[1].cubic_interpolate(q[2], q[0], q[3], k / 16.0))
	out.append(spot(pts.back()[0], pts.back()[1]))
	return out


## Dashes in red where he has been, small dots where he has not.
func _road(pts: Array, been: bool, lit: bool, col := SliceUi.RED) -> void:
	var line := _curve(pts)
	var near := 1.0 if _now != "india" else 0.7
	var step := (19.0 if been else 13.0) * near
	var long := 12.0 * near if been else 0.0
	var left := 0.0
	var all := Rect2(Vector2(-60, -60), size + Vector2(120, 120))
	for i in line.size() - 1:
		var a := line[i]
		var b := line[i + 1]
		var d := a.distance_to(b)
		if d < 0.01 or not all.has_point(a) and not all.has_point(b):
			continue
		var way := (b - a) / d
		while left < d:
			var p := a + way * left
			if been:
				_ink.draw_line(p, p + way * long, Color(PAPER, 0.85), 8.0 * near, true)
				_ink.draw_line(p, p + way * long, col.darkened(0.0 if lit else 0.12), 4.6 * near, true)
			else:
				_ink.draw_circle(p, 3.6 * near, Color(PAPER, 0.8), true, -1.0, true)
				_ink.draw_circle(p, 2.2 * near, Color(SliceUi.INK, 0.8), true, -1.0, true)
			left += step
		left -= d


## Stones in the sea: faint until the bridge is built.
func _draw_bridge() -> void:
	var a := spot(BRIDGE[0].x, BRIDGE[0].y)
	var b := spot(BRIDGE[1].x, BRIDGE[1].y)
	var far := a.distance_to(b)
	if far < 9.0 or not Rect2(Vector2.ZERO, size).grow(300).has_point(a): # seen, and not lost in the distance
		return
	var built := 8 in full
	var r := clampf(far / 34.0, 1.6, 11.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var n := int(far / r / 1.05)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		for side in [-0.75, 0.6]:
			var q := p + Vector2(rng.randf_range(-0.3, 0.3), side + rng.randf_range(-0.25, 0.25)) * r
			var poly := PackedVector2Array()
			for k in 7:
				poly.append(q + Vector2.from_angle(k * TAU / 7.0 + rng.randf() * 0.5) * r * rng.randf_range(0.7, 1.05))
			var col := Color(0.79, 0.67, 0.62).darkened(rng.randf() * 0.18)
			_ink.draw_colored_polygon(poly, Color(col, 1.0) if built else Color(0.62, 0.72, 0.68))
			poly.append(poly[0])
			_ink.draw_polyline(poly, Color(SliceUi.INK, 0.8 if built else 0.4), clampf(r * 0.16, 0.6, 1.5), true)


func _words(at: Vector2, t: String, px: int, col: Color, rim: Color, thick := 6) -> void:
	var f := SliceUi.title_font()
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var p := at + Vector2(-w * 0.5, px * 0.33)
	_ink.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, thick, rim)
	_ink.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)


func _name(n: Array) -> void:
	var p := spot(n[1], n[2])
	if not Rect2(Vector2(-80, 0), size + Vector2(160, 0)).has_point(p):
		return
	_ink.draw_set_transform(p, deg_to_rad(n[5]))
	if n[4]:
		_words(Vector2.ZERO, n[0], n[3], WATER, Color(0.07, 0.22, 0.31, 0.75))
	else:
		_words(Vector2.ZERO, n[0], n[3], SliceUi.INK, Color(PAPER, 0.85))
	_ink.draw_set_transform(Vector2.ZERO)


## The place of the chapter's god, a little lotus with its name.
func _shrine(c: Dictionary) -> void:
	var p := spot(c.shrine[1], c.shrine[2])
	if p.distance_to(spot(c.at[0], c.at[1])) < 26.0:
		return # under the chapter's own sign; the leaf names it
	for t in [-1.05, 1.05, -0.55, 0.55, 0.0]:
		var leaf := SliceUi.petal(p + Vector2(0, 7), 21.0, 9.0, t)
		_ink.draw_colored_polygon(leaf, SliceUi.SAFFRON if t == 0.0 else SliceUi.GOLD)
		leaf.append(leaf[0])
		_ink.draw_polyline(leaf, SliceUi.INK, 1.3, true)
	_words(p + Vector2(0, -30), c.shrine[0], 17, SliceUi.RED.darkened(0.15), Color(PAPER, 0.9))


func _sign(n: int) -> void:
	var c: Dictionary = SliceChapters.ALL[n - 1]
	var small := _now == "india"
	if _now != "kishkindha" and n < 4: # the four chapters of the city share one sign from afar
		return
	var on := n == chapter or n == 4 and chapter < 4 and _now != "kishkindha"
	var foot := spot(c.at[0], c.at[1])
	var at: Vector2 = foot + (APART[n] if small else Vector2(c.off[0], c.off[1]) if c.has("off") and _now == "south" else Vector2.ZERO)
	var r := (19.0 if small else 25.0) + (6.0 if on else 3.0 if n == _over else 0.0)
	if at.x < -40.0 or at.y < -40.0 or at.y > size.y + 40.0 or at.x > size.x + 40.0:
		return
	if at != foot:
		_ink.draw_line(foot, at, Color(PAPER, 0.9), 5.0, true)
		_ink.draw_line(foot, at, SliceUi.INK, 2.0, true)
		_ink.draw_circle(foot, 4.5, SliceUi.RED, true, -1.0, true)
	_signs.append([n, at, r])
	var dim := n > reached and not on
	if n == reached or n == 4 and reached < 4 and _now != "kishkindha": # the story stands here
		var beat := fposmod(_time * 0.6, 1.0)
		_ink.draw_arc(at, r + 4.0 + beat * 16.0, 0, TAU, 48, Color(SliceUi.GOLD, 1.0 - beat), 3.0, true)
	_ink.draw_circle(at + Vector2(1.5, 4), r + 2.5, Color(0.05, 0.08, 0.08, 0.35), true, -1.0, true)
	_ink.draw_circle(at, r + 2.0, SliceUi.INK, true, -1.0, true)
	_ink.draw_circle(at, r, SliceUi.RED if on else SliceUi.LEAF.darkened(0.25) if dim else SliceUi.GOLD.darkened(0.12), true, -1.0, true)
	_ink.draw_circle(at, r - 3.5, SliceUi.LEAF_LIT if not dim else SliceUi.LEAF, true, -1.0, true)
	var picture: String = "gods/" + c.god if c.has("god") else c.sign
	if n == 4 and _now != "kishkindha":
		SliceUi.draw_line(_ink, at - Vector2(SliceUi.line_width("1-4", SliceUi.title_font(), 19) * 0.5, -1), "1-4", SliceUi.title_font(), 19, SliceUi.RED if on else SliceUi.INK)
	else:
		SliceUi.draw_icon(_ink, picture, at, r * 1.35, (SliceUi.RED if on else Color(SliceUi.INK, 0.65 if dim else 1.0)) if c.has("god") else Color.WHITE)
		var b := at + Vector2(r * 0.78, r * 0.72)
		_ink.draw_circle(b, 10.5, SliceUi.RED if on else SliceUi.INK, true, -1.0, true)
		SliceUi.draw_line(_ink, b - Vector2(SliceUi.line_width(str(n), SliceUi.title_font(), 16) * 0.5, -1), str(n), SliceUi.title_font(), 16, SliceUi.IVORY)
	if n in full:
		SliceChart.sign_(_ink, at + Vector2(0, -r - 1), 7.0, "lamp")
	if n == _over and not on or _now == "kishkindha":
		_words(at + Vector2(0, -r - 28 if n == 4 and _now == "kishkindha" else r + 20), c.name if n != 4 or _now == "kishkindha" else "The four chapters of Kishkindha", 18, SliceUi.RED if on else SliceUi.INK, Color(PAPER, 0.95), 7)


## One picture, and the part of it that is seen.
class View extends Control:
	var picture := ""
	var cam := Rect2(0, 0, 1, 1):
		set(v):
			cam = v
			queue_redraw()
	var _tex: Texture2D

	func _init() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		modulate.a = 0.0

	func _path() -> String:
		return "res://slice/assets/ui/maps/%s.jpg" % picture

	func _ready() -> void:
		ResourceLoader.load_threaded_request(_path()) # large: read in the background

	func _exit_tree() -> void: # what was asked for must be fetched
		if _tex == null:
			ResourceLoader.load_threaded_get(_path())

	func _process(_dt: float) -> void:
		if _tex == null and ResourceLoader.load_threaded_get_status(_path()) == ResourceLoader.THREAD_LOAD_LOADED:
			_tex = ResourceLoader.load_threaded_get(_path())
			queue_redraw()
			set_process(false)

	func _draw() -> void:
		if _tex == null:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.17, 0.36, 0.42))
			return
		var g := SliceIndia.ground(picture)
		draw_texture_rect(_tex, Rect2((g.position - cam.position) / cam.size * size, g.size / cam.size * size), false)
