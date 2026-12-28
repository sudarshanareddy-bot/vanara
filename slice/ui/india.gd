class_name SliceIndia
extends Control
## The map behind the page "Levels": old Bharata and Lanka, painted from the real
## coast, hills and rivers (tools/india_map/paint.py), with three nearer pictures.
## It can be dragged and brought nearer (wheel; sticks and triggers), glides to a
## chapter that is picked, and draws the road, names and signs. What moves in the
## pictures is in india_view.gd. Dark cloud hides what is not reached, but locks nothing.

signal picked(chapter: int)
signal roamed ## the player has begun to move the map
signal bare ## a place without a sign was clicked

## Each picture: west, east, south, in degrees. The same as VIEWS in paint.py.
const PICTURES := {"india": [54.0, 112.0, 0.0], "south": [70.2, 89.2, 5.2], "kishkindha": [76.43, 76.58, 15.296], "bridge": [78.95, 80.6, 8.70]}
const LEFT := 0.5 ## where the chapter's place comes to stand: between the two leaves
const NEAREST := {"india": 15.0, "south": 3.4, "kishkindha": 0.045, "bridge": 0.5} ## degrees seen when it is as near as it goes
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
var done: Array[float] = [] ## how much of each chapter is finished, 0 to 1
var time := 0.0
var open: Array[float] = [] ## how far the dark clouds have parted, now
var freed: Array[float] = [] ## how green the land has grown, now
var free := false ## the map is alone on the screen: arrows move it too
var _over := 0
var _first := false ## just opened
var _now := "" ## the picture in front
var _views := {} ## picture -> SliceIndiaView
var _ink: Control
var _tween: Tween
var _signs: Array = [] ## [chapter, where on the screen, how large], as last drawn
var _held := false
var _roaming := false ## moved by hand since the last chapter was picked
var _moved := 0.0
var _glide := Vector2.ZERO ## it runs on a little when let go, dots a second
var _wait := 1.6 ## before the land changes, so that it is seen


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	for i in 11:
		done.append(0.0)
		open.append(0.0)
		freed.append(0.0)
	for p in PICTURES:
		var v := SliceIndiaView.new(p, self)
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


## How the land was when the player last saw it; from there it changes before their eyes.
func remember(reached_: int, freed_: Array) -> void:
	for i in 11:
		open[i] = 1.0 if i < reached_ else 0.0
		freed[i] = minf(float(freed_[i]) if i < freed_.size() else 0.0, done[i])


## The four chapters of Kishkindha seen from afar as one land.
func freed_city() -> float:
	return (freed[0] + freed[1] + freed[2] + freed[3]) / 4.0


static func deg(lat: float) -> float: # north is up, as on every sea chart
	return -rad_to_deg(asinh(tan(deg_to_rad(lat))))


static func ground(picture: String) -> Rect2:
	var p: Array = PICTURES[picture]
	var h: float = (p[1] - p[0]) * 9.0 / 16.0
	return Rect2(p[0], deg(p[2]) - h, p[1] - p[0], h)


## Shows a chapter's place. The first time it comes down from the map of all India.
func show_chapter(n: int, at_once := false) -> void:
	if n == chapter and _tween == null and not _roaming:
		return
	_roaming = false
	_glide = Vector2.ZERO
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
	if c.picture == "kishkindha": # the others of the city stay in sight
		to = _around(Vector2(c.at[0], deg(c.at[1])).lerp(Vector2(76.480, deg(15.343)), 0.45), 0.088)
	elif c.has("wide"):
		var middle: Array = c.get("look", c.at)
		to = _around(Vector2(middle[0], deg(middle[1])), c.wide)
	_fly(c.picture, to, at_once)


## Glides to a part of a picture, over into another picture if need be.
func _fly(picture: String, to: Rect2, at_once := false) -> void:
	to = _fit(to, picture)
	if _tween:
		_tween.kill()
		_tween = null
	var new: SliceIndiaView = _views[picture]
	if at_once or _now == "":
		for v: SliceIndiaView in _views.values():
			v.modulate.a = 1.0 if v == new else 0.0
		_now = picture
		new.cam = to
		_ink.modulate.a = 1.0
		return
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if _now == picture:
		_tween.tween_property(new, "cam", to, 0.9)
		_tween.tween_property(new, "modulate:a", 1.0, 0.3)
		_tween.tween_property(_ink, "modulate:a", 1.0, 0.3)
		_tween.chain().tween_callback(func(): _tween = null)
		return
	var old: SliceIndiaView = _views[_now]
	var nearer := to.size.x < old.cam.size.x
	var goal := to.position + to.size * Vector2(LEFT, 0.5)
	var wait := 0.7 if _first else 0.0 # all of India is seen for a moment
	_first = false
	if nearer: # fly down to the place while its own picture comes up
		var w := maxf(to.size.x, old.cam.size.x * 0.3)
		_tween.tween_property(old, "cam", _fit(_around(goal, w), _now), 1.0).set_delay(wait)
	new.cam = _fit(_about(to, 1.25 if nearer else 0.8), picture)
	move_child(new, _views.size() - 1)
	new.modulate.a = 0.0
	_tween.tween_property(_ink, "modulate:a", 0.0, 0.3).set_delay(wait)
	_tween.tween_property(new, "modulate:a", 1.0, 0.6).set_delay(wait + 0.45 if nearer else 0.0)
	_tween.tween_property(new, "cam", to, 1.1).set_delay(wait + 0.3 if nearer else 0.0)
	_tween.chain().tween_callback(func():
		_now = picture
		for v: SliceIndiaView in _views.values():
			if v != new:
				v.modulate.a = 0.0)
	_tween.chain().tween_property(_ink, "modulate:a", 1.0, 0.35)
	_tween.chain().tween_callback(func(): _tween = null)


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
	time += dt
	_wait -= dt
	for i in 11:
		var o := 1.0 if i < reached else 0.8 if i + 1 == chapter and not _roaming else 0.0 # the clouds part a little over a chapter that is looked at
		open[i] = move_toward(open[i], o, dt * (0.9 if i >= reached or _wait < 0.0 else 0.0))
		if _wait < 0.0:
			freed[i] = move_toward(freed[i], done[i], dt * 0.45)
	_by_hand(dt)
	_ink.queue_redraw()


# ------------------------------------------------------------------ moving it
## Right stick (and the arrows, when no leaf is open) move it; triggers, plus and minus bring it nearer.
func _by_hand(dt: float) -> void:
	if not is_visible_in_tree():
		return
	var v := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if v.length() < 0.25:
		v = Vector2.ZERO
	if free:
		v += Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if v != Vector2.ZERO:
		_glide = Vector2.ZERO
		push(-v * dt * 900.0)
		roamed.emit()
	elif not _held and _glide.length() > 12.0:
		push(_glide * dt)
		_glide *= exp(-5.0 * dt)
	var z := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)
	z += float(Input.is_physical_key_pressed(KEY_EQUAL) or Input.is_physical_key_pressed(KEY_KP_ADD)) - float(Input.is_physical_key_pressed(KEY_MINUS) or Input.is_physical_key_pressed(KEY_KP_SUBTRACT))
	if absf(z) > 0.15:
		zoom_at(1.0 + z * dt * 1.5, size * 0.5)
	if free and SliceKeys.pad:
		_look_at(size * 0.5, 90.0)


## By so many dots. A flight that is under way ends where it is.
func push(by: Vector2) -> void:
	if _now == "" or _between():
		return
	_still()
	var v: SliceIndiaView = _views[_now]
	v.cam = _fit(Rect2(v.cam.position - by / size * v.cam.size, v.cam.size), _now)
	_roaming = true


## k over 1 brings it nearer. Past the rim of a picture the next one takes over.
func zoom_at(k: float, at: Vector2) -> void:
	if _now == "" or _between():
		return
	_still()
	_roaming = true
	var v: SliceIndiaView = _views[_now]
	var under := v.cam.position + at / size * v.cam.size
	var most := ground(_now).size.x
	var w := v.cam.size.x / k
	var here := v.cam.position + v.cam.size * 0.5
	if k < 1.0 and w > most * 0.98:
		match _now:
			"south": _fly("india", _around(here, 24.0))
			"kishkindha": _fly("south", _around(Vector2(76.47, deg(15.0)), 5.0))
			"bridge": _fly("south", _around(Vector2(79.6, deg(9.1)), 4.2))
			_: v.cam = _fit(_around(here, most), _now)
		return
	if k > 1.0 and _now == "india" and w < 17.0 and ground("south").grow(-1.0).has_point(under):
		return _fly("south", _around(under, 12.0))
	if k > 1.0 and w < NEAREST[_now]:
		w = NEAREST[_now]
		if _now == "south" and under.distance_to(Vector2(76.47, deg(15.34))) < 0.8:
			return _fly("kishkindha", _around(Vector2(76.480, deg(15.343)), 0.13))
		if _now == "south" and under.distance_to(Vector2(79.6, deg(9.12))) < 0.7:
			return _fly("bridge", _around(Vector2(79.6, deg(9.12)), 1.5))
	var s := Vector2(w, w * size.y / size.x)
	v.cam = _fit(Rect2(under - at / size * s, s), _now)


## One picture is just giving way to another.
func _between() -> bool:
	return _tween != null and _views.values().filter(func(v): return v.modulate.a > 0.0).size() > 1


func _still() -> void:
	if _tween:
		_tween.kill()
		_tween = null
		_ink.modulate.a = 1.0
	_first = false


func _look_at(p: Vector2, far := 6.0) -> void:
	_over = 0
	for s in _signs:
		var d: float = p.distance_to(s[1]) - s[2]
		if d < far:
			far = d
			_over = s[0]


## Picks the sign that is pointed at, for the pad and Enter when no leaf is open.
func pick() -> void:
	if _over == 0:
		_look_at(size * 0.5, 9999.0)
	if _over > 0:
		picked.emit(_over)


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion:
		if _held:
			_moved += ev.relative.length()
			if _moved > 6.0:
				push(ev.relative)
				_glide = _glide.lerp(ev.velocity, 0.4)
				mouse_default_cursor_shape = Control.CURSOR_DRAG
				roamed.emit()
			return
		_look_at(ev.position)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if _over > 0 else Control.CURSOR_ARROW
	elif ev is InputEventMouseButton:
		accept_event()
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP and ev.pressed:
			zoom_at(1.15, ev.position)
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN and ev.pressed:
			zoom_at(1.0 / 1.15, ev.position)
		elif ev.button_index == MOUSE_BUTTON_LEFT:
			_held = ev.pressed
			if ev.pressed:
				_moved = 0.0
				_glide = Vector2.ZERO
				return
			mouse_default_cursor_shape = Control.CURSOR_ARROW
			if _moved <= 6.0:
				_look_at(ev.position)
				if _over > 0:
					picked.emit(_over)
				else:
					bare.emit()
	elif ev is InputEventMagnifyGesture:
		zoom_at(ev.factor, ev.position)
	elif ev is InputEventPanGesture:
		push(-ev.delta * 12.0)
		roamed.emit()


# ------------------------------------------------------------------ what is drawn on it
func spot(lon: float, lat: float) -> Vector2:
	return _views[_now].put(lon, lat)


## How dark the clouds are over a place, 0 to 1: names under them are not read.
func dark(lon: float, lat: float) -> float:
	if _now == "kishkindha" or reached >= 11 or lat > 13.4 or absf(lon - 78.5) > 10.0:
		return 0.0
	var p := Vector2(lon, deg(lat))
	var clear := 0.0
	for n in range(4, 11):
		var w: Vector4 = _views[_now]._way(n)
		var r: float = _views[_now]._reach(n)
		if r > 0.0:
			var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(w.x, w.y), Vector2(w.z, w.w))) / r
			clear = maxf(clear, (1.0 - smoothstep(0.9, 1.3, d)) * open[n - 1])
	return 1.0 - clear


func _draw_ink() -> void:
	if _now == "":
		return
	var c: Dictionary = SliceChapters.ALL[chapter - 1]
	_views[_now].draw_eyes(_ink)
	if open[7] > 0.5 or _now == "bridge":
		_draw_bridge()
	for n in ROAD:
		if (n < 5) != (_now == "kishkindha"): # the city has roads of its own
			continue
		if n <= reached or n == chapter or _now == "kishkindha": # the dark hides the rest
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
	var a := 1.0 - dark(n[1], n[2])
	if a < 0.05:
		return
	_ink.draw_set_transform(p, deg_to_rad(n[5]))
	if n[4]:
		_words(Vector2.ZERO, n[0], n[3], Color(WATER, a), Color(0.07, 0.22, 0.31, 0.75 * a))
	else:
		_words(Vector2.ZERO, n[0], n[3], Color(SliceUi.INK, a), Color(PAPER, 0.85 * a))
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
		var beat := fposmod(time * 0.6, 1.0)
		_ink.draw_arc(at, r + 4.0 + beat * 16.0, 0, TAU, 48, Color(SliceUi.GOLD, 1.0 - beat), 3.0, true)
	if on: # a halo round the one that is open
		for k in 10:
			var a := k * TAU / 10.0 + time * 0.25
			_ink.draw_colored_polygon(SliceUi.petal(at + Vector2.from_angle(a) * (r + 3.0), 13.0 + 3.0 * sin(time * 2.0 + k), 9.0, a + PI * 0.5), Color(SliceUi.GOLD, 0.9))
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
