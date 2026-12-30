class_name SliceIndia
extends Control
## The map behind the page "Levels": old Bharata and Lanka seen from high above, one land
## from the whole of India down to the place of a single level. It is dragged and zoomed
## without steps and stays where it is left. The nearer it is, the more is told: chapters,
## then their levels. The land and what moves on it: india_view.gd. Dark cloud hides what
## is not reached, but locks nothing. The pictures: tools/india_map (ground.py, land3d.gd).

signal picked(chapter: int, level: int) ## level from 0; -1: the chapter
signal roamed ## the player has begun to move the map
signal bare ## a place without a sign was clicked

## The city of the vanaras is a small place: on this map its land is drawn this much larger.
const CITY := Rect2(76.43, 0, 0.15, 0) ## degrees, the real place (its south is 15.296)
const CITY_WIDE := 2.3
const CITY_AT := Vector2(76.47, 15.34)
const NEAREST := 0.42 ## degrees seen when it is as near as it goes
const FARTHEST := 46.0
const LEFT := 0.5 ## where a chapter's place comes to stand: between the two leaves
const PAPER := Color(1.0, 0.95, 0.80)
const WATER := Color(0.80, 0.93, 0.92)
const ROAD := {
	2: [[76.4972, 15.359], [76.4902, 15.3487], [76.4816, 15.3435], [76.4698, 15.3337], [76.4675, 15.3269]],
	3: [[76.4675, 15.3269], [76.4839, 15.3246], [76.5034, 15.3269], [76.5222, 15.3284]],
	4: [[76.5222, 15.3284], [76.5034, 15.3389], [76.4847, 15.3487], [76.4675, 15.3495], [76.4511, 15.351]],
	5: [[76.4511, 15.351], [76.4339, 15.3276], [76.60, 14.4], [77.3, 13.3], [77.78, 12.12]],
	6: [[77.78, 12.12], [78.35, 11.65], [79.0, 11.2], [79.48, 11.03], [78.8, 10.3], [78.0, 9.8], [77.55, 9.20]],
	7: [[77.55, 9.20], [77.45, 8.80], [77.60, 8.35]],
	8: [[77.60, 8.35], [77.62, 8.10], [78.05, 8.75], [78.82, 9.28], [79.20, 9.28], [79.33, 9.245], [79.50, 9.145]],
	9: [[79.50, 9.145], [79.61, 9.115], [79.695, 9.09], [80.0, 8.85], [80.3, 8.3], [80.76, 7.96]],
	10: [[80.76, 7.96], [80.74, 8.05], [80.65, 8.11]]}
const FLIGHT := [[80.7, 8.0], [79.5, 9.3], [77.2, 12.0], [76.47, 15.34], [77.8, 19.6], [80.0, 24.0], [82.2, 26.8]]
const HOME := [[82.2, 26.8], [83.2, 23.2], [81.8, 19.0], [79.2, 16.2], [76.47, 15.34]]
const BRIDGE := [Vector2(79.44, 9.165), Vector2(79.695, 9.09)]
## Names from the Ramayana: words, longitude, latitude, size, over water, turned (degrees), seen from how near to how far (degrees across).
const NAMES := [["Himavat", 81.5, 30.0, 27, false, 12, 16, 99], ["Ganga", 85.6, 24.9, 18, true, 0, 6, 60], ["Yamuna", 77.0, 27.4, 17, true, 35, 6, 60], ["Sarayu", 83.6, 27.1, 17, true, 0, 2, 34],
	["Chitrakuta", 80.2, 24.6, 16, false, 0, 4, 40], ["Vindhya hills", 76.3, 22.75, 18, false, -4, 5, 60], ["Dandaka forest", 80.9, 20.4, 22, false, 0, 6, 99], ["Panchavati", 73.9, 20.4, 16, false, 0, 4, 40],
	["Godavari", 77.7, 18.5, 16, true, 10, 5, 40], ["Lanka", 80.75, 6.6, 30, false, 0, 2.6, 99], ["Ayodhya", 82.2, 26.45, 22, false, 0, 2, 99], ["The Southern Ocean", 72.6, 8.6, 25, true, 0, 5, 99],
	["Kaveri", 78.75, 11.35, 20, true, 0, 2, 16], ["Mahendra", 77.18, 8.50, 19, false, 0, 1.5, 12], ["Tamraparni", 77.95, 8.80, 17, true, 0, 1.5, 9], ["The Southern Ocean", 78.45, 7.35, 26, true, 0, 2.5, 12], ["Arunachala", 79.07, 12.42, 17, false, 0, 1.5, 9],
	["Kishkindha", 76.47, 16.12, 26, false, 0, 4.2, 40], ["Tungabhadra, the river Pampa", 76.4475, 15.3370, 19, true, 4, 0, 4.4], ["Kishkindha", 76.4935, 15.3690, 28, false, 0, 0, 4.4], ["Pampa lake", 76.4475, 15.3600, 18, true, 0, 0, 4.4],
	 ["Anjanadri", 76.4534, 15.3683, 17, false, 0, 0, 3.4], ["Malyavanta", 76.53, 15.3148, 17, false, 0, 0, 3.4],
	["Rameswaram", 79.29, 9.36, 20, false, 0, 0, 5], ["The Bridge of Rama", 79.57, 9.00, 22, true, 14, 0, 6]]
## Names that would tell what a chapter is about, until the story comes there.
const TELLS := {"Mahendra": 7, "Rameswaram": 8, "The Bridge of Rama": 8, "Lanka": 9}
## From afar the places lie close: their signs stand apart, each on a thread.
const APART := {1: Vector2(48, -58), 2: Vector2(-92, -8), 3: Vector2(-44, 50), 4: Vector2(-36, -74), 5: Vector2(64, -22), 6: Vector2(-66, -6), 7: Vector2(-44, 38), 8: Vector2(66, -38), 9: Vector2(66, 36), 10: Vector2(84, -14)}

var chapter := 0
var level := -1 ## the one chosen on the leaf
var reached := 1 ## the chapter where the story stands
var full := {} ## chapters that are finished
var states := [] ## for each chapter the state of each level: "done", "here", "next", "soon" or ""
var told := [] ## for each chapter: may the name of each level be read?
var done: Array[float] = [] ## how much of each chapter is finished, 0 to 1
var time := 0.0
var open: Array[float] = [] ## how far the dark clouds have parted, now
var freed: Array[float] = [] ## how green the land has grown, now
var free := false ## the map is alone on the screen: arrows move it too
var cam := Rect2(54, -40, 58, 33) ## what is seen, in degrees, the south end growing downwards
var land: SliceIndiaView
var _over := Vector2i(0, -1) ## the sign under the mouse: chapter, level
var _ink: Control
var _tween: Tween
var _signs: Array = [] ## [chapter, level, where on the screen, how large], as last drawn
var _held := false
var _roaming := false ## moved by hand since the last chapter was picked
var _moved := 0.0
var _glide := Vector2.ZERO ## it runs on a little when let go, dots a second
var _wide := 0.0 ## the width it is zooming to; 0: none
var _hold := Vector2.ZERO ## the spot on the screen that stays while it zooms
var _wait := 1.6 ## before the land changes, so that it is seen
var _seals: Texture2D


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	for i in 11:
		done.append(0.0)
		open.append(0.0)
		freed.append(0.0)
	_seals = load("res://slice/assets/ui/maps/seals.png")
	land = SliceIndiaView.new(self)
	add_child(land)
	_ink = Control.new()
	_ink.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ink.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_ink.draw.connect(_draw_ink)
	add_child(_ink)
	resized.connect(func():
		if chapter > 0:
			_fly(_place_of(chapter), true))


## How the land was when the player last saw it; from there it changes before their eyes.
func remember(reached_: int, freed_: Array) -> void:
	for i in 11:
		open[i] = 1.0 if SliceChapters.known(i + 1, reached_) else 0.0
		freed[i] = minf(float(freed_[i]) if i < freed_.size() else 0.0, done[i])


static func deg(lat: float) -> float: # north is up, as on every sea chart
	return -rad_to_deg(asinh(tan(deg_to_rad(lat))))


## The larger land of Kishkindha, on the map.
static func city() -> Rect2:
	var s := Vector2(CITY_WIDE, CITY_WIDE * 9.0 / 16.0)
	return Rect2(Vector2(CITY_AT.x, deg(CITY_AT.y)) - s * 0.5, s)


## A real place, on the map.
static func geo(lon: float, lat: float) -> Vector2:
	if lon > 76.43 and lon < 76.58 and lat > 15.296 and lat < 15.379:
		var c := city()
		return c.position + (Vector2(lon - CITY.position.x, deg(lat) - (deg(15.296) - 0.15 * 9.0 / 16.0)) / 0.15) * CITY_WIDE
	return Vector2(lon, deg(lat))


## Shows a chapter's place. The first time it comes down from the map of all India.
func show_chapter(n: int, at_once := false) -> void:
	if n == chapter and _tween == null and not _roaming:
		return
	_roaming = false
	if chapter == 0 and not at_once:
		cam = _fit(_around(geo(80.0, 17.0), 44.0))
	chapter = n
	if size.x > 10.0:
		_fly(_place_of(n), at_once)


func _place_of(n: int) -> Rect2:
	var c: Dictionary = SliceChapters.ALL[n - 1]
	var look: Array = c.get("look", c.at)
	return _around(geo(look[0], look[1]), c.wide)


func _around(p: Vector2, wide: float) -> Rect2:
	var s := Vector2(wide, wide * size.y / maxf(size.x, 1.0))
	return Rect2(p - s * Vector2(LEFT, 0.5), s)


## Never past the rim of the painted land.
func _fit(r: Rect2) -> Rect2:
	var g := SliceIndiaView.ground("india")
	var w := clampf(r.size.x, NEAREST, minf(FARTHEST, minf(g.size.x, g.size.y * size.x / maxf(size.y, 1.0))))
	var s := Vector2(w, w * size.y / maxf(size.x, 1.0))
	var p := r.position + (r.size - s) * 0.5
	return Rect2(p.clamp(g.position, g.end - s), s)


## Glides there; to a place far away it first rises, so that the way is seen.
func _fly(to: Rect2, at_once := false) -> void:
	_still()
	to = _fit(to)
	if at_once:
		cam = to
		return
	var from := cam
	var way := from.get_center().distance_to(to.get_center())
	var up := maxf(0.0, log(maxf(way * 1.15, 0.01) / maxf(from.size.x, to.size.x)))
	var first := from.size.x > 30.0
	_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if first:
		_tween.tween_interval(0.5) # all of India is seen for a moment
	_tween.tween_method(func(k: float):
		var w := exp(lerpf(log(from.size.x), log(to.size.x), k) + up * sin(PI * k))
		# the nearer end moves slowly: the place comes to the middle before the last of the way down
		var a := from.size.x
		var b := to.size.x
		var m := k if absf(a - b) < 0.01 * a or up > 0.05 else (a - exp(lerpf(log(a), log(b), k))) / (a - b)
		var c := from.get_center().lerp(to.get_center(), smoothstep(0.0, 1.0, k) if up > 0.05 else m)
		var s := Vector2(w, w * size.y / size.x)
		cam = _fit(Rect2(c - s * 0.5, s)), 0.0, 1.0, clampf(0.8 + 0.28 * absf(log(from.size.x / to.size.x)) + up * 0.5, 0.8, 2.2))
	_tween.tween_callback(func(): _tween = null)


func _process(dt: float) -> void:
	time += dt
	_wait -= dt
	for i in 11:
		var o := 1.0 if SliceChapters.known(i + 1, reached) else 0.85 if i + 1 == chapter else 0.0 # the clouds part a little over a chapter that is looked at
		open[i] = move_toward(open[i], o, dt * (0.8 if not SliceChapters.known(i + 1, reached) or _wait < 0.0 else 0.0))
		if _wait < 0.0:
			freed[i] = move_toward(freed[i], done[i], dt * 0.45)
	_by_hand(dt)
	_ink.queue_redraw()


# ------------------------------------------------------------------ moving it
## Right stick (and the arrows, when no leaf is open) move it; triggers, plus and minus bring it nearer.
func _by_hand(dt: float) -> void:
	if not is_visible_in_tree() or size.x < 10.0:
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
		zoom_at(1.0 + z * dt * 2.0, size * 0.5)
	if _wide > 0.0: # it follows the wheel softly and stays wherever that stops
		var w := exp(lerpf(log(cam.size.x), log(_wide), 1.0 - exp(-11.0 * dt)))
		if absf(w / _wide - 1.0) < 0.002:
			w = _wide
			_wide = 0.0
		var under := cam.position + _hold / size * cam.size
		var s := Vector2(w, w * size.y / size.x)
		cam = _fit(Rect2(under - _hold / size * s, s))
	if free and SliceKeys.pad:
		_look_at(size * 0.5, 90.0)


## By so many dots. A flight that is under way ends where it is.
func push(by: Vector2) -> void:
	_still()
	cam = _fit(Rect2(cam.position - by / size * cam.size, cam.size))
	_roaming = true


## k over 1 brings it nearer.
func zoom_at(k: float, at: Vector2) -> void:
	var w := (_wide if _wide > 0.0 else cam.size.x) / k
	_still()
	_wide = clampf(w, NEAREST, FARTHEST)
	_hold = at
	_roaming = true


func _still() -> void:
	if _tween:
		_tween.kill()
		_tween = null
	_wide = 0.0


func _look_at(p: Vector2, far := 6.0) -> void:
	_over = Vector2i(0, -1)
	for s in _signs:
		var d: float = p.distance_to(s[2]) - s[3]
		if d < far:
			far = d
			_over = Vector2i(s[0], s[1])


## Picks the sign that is pointed at, for the pad and Enter when no leaf is open.
func pick() -> void:
	if _over.x == 0:
		_look_at(size * 0.5, 9999.0)
	if _over.x > 0:
		picked.emit(_over.x, _over.y)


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
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if _over.x > 0 else Control.CURSOR_ARROW
	elif ev is InputEventMouseButton:
		accept_event()
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP and ev.pressed:
			zoom_at(1.22, ev.position)
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN and ev.pressed:
			zoom_at(1.0 / 1.22, ev.position)
		elif ev.button_index == MOUSE_BUTTON_LEFT:
			_held = ev.pressed
			if ev.pressed:
				_moved = 0.0
				_glide = Vector2.ZERO
				return
			mouse_default_cursor_shape = Control.CURSOR_ARROW
			if _moved <= 6.0:
				_look_at(ev.position)
				if _over.x > 0:
					picked.emit(_over.x, _over.y)
				else:
					bare.emit()
	elif ev is InputEventMagnifyGesture:
		zoom_at(ev.factor, ev.position)
	elif ev is InputEventPanGesture:
		push(-ev.delta * 12.0)
		roamed.emit()


# ------------------------------------------------------------------ what is drawn on it
func spot(lon: float, lat: float) -> Vector2:
	return (geo(lon, lat) - cam.position) / cam.size * size


## 1 when it is nearer than a, 0 when it is farther than b (degrees across).
func _near(a: float, b: float) -> float:
	return 1.0 - smoothstep(log(a), log(b), log(cam.size.x))


## How dark the clouds are over a place, 0 to 1: names under them are not read.
func dark(lon: float, lat: float) -> float:
	var p := geo(lon, lat)
	var over := 0.0
	var clear := 0.0
	for n in range(1, 12):
		var w := SliceIndiaView.way_to(n)
		var r := SliceIndiaView.reach(n)
		var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(w.x, w.y), Vector2(w.z, w.w))) / r
		clear = maxf(clear, (1.0 - smoothstep(0.9, 1.3, d)) * open[n - 1])
		over = maxf(over, (1.0 - smoothstep(0.7, 1.1, p.distance_to(Vector2(w.z, w.w)) / r)) * (1.0 - open[n - 1]))
	if lat < 13.4 and absf(lon - 78.5) < 9.0 and reached < 11:
		over = 1.0
	return clampf(over - clear, 0.0, 1.0)


func _draw_ink() -> void:
	if size.x < 10.0 or chapter == 0:
		return
	land.draw_eyes(_ink)
	for n in ROAD:
		if SliceChapters.known(n, reached): # the dark hides the rest
			_road(ROAD[n], n <= reached, n == chapter)
	if chapter == 11 and reached >= 11:
		_road(FLIGHT, true, true)
		_road(HOME, true, true)
	for n in NAMES:
		_name(n)
	_signs.clear()
	var near := _near(3.0, 4.6)
	for n in range(1, 12):
		if near < 0.98:
			_sign(n, 1.0 - near)
	if near > 0.02:
		for n in range(1, SliceChapters.SEEN + 1): # which part of Kishkindha is whose
			var c: Dictionary = SliceChapters.ALL[n - 1]
			_words(spot(c.at[0], c.at[1]), "%d   %s" % [n, c.name], 27, Color(SliceUi.GOLD if n == chapter else PAPER, near), Color(0.10, 0.05, 0.02, 0.8 * near), 8)
		for n in range(1, 12):
			for i in SliceChapters.ALL[n - 1].levels.size():
				if n != chapter or i != level:
					_level(n, i, near)
		if chapter > 0 and level >= 0:
			_level(chapter, level, near)


func _curve(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in pts.size() - 1:
		var q: Array = [pts[maxi(i - 1, 0)], pts[i], pts[i + 1], pts[mini(i + 2, pts.size() - 1)]].map(func(a): return spot(a[0], a[1]))
		for k in 16:
			out.append(q[1].cubic_interpolate(q[2], q[0], q[3], k / 16.0))
	out.append(spot(pts.back()[0], pts.back()[1]))
	return out


## Gilded dashes where he has been, pale dots where he has not.
func _road(pts: Array, been: bool, lit: bool) -> void:
	var line := _curve(pts)
	var near := lerpf(0.62, 1.0, _near(4.0, 20.0))
	var step := (20.0 if been else 14.0) * near
	var long := 11.0 * near if been else 0.0
	var left := 0.0
	var all := Rect2(Vector2(-60, -60), size + Vector2(120, 120))
	var dim := Color(0.10, 0.05, 0.02, 0.62)
	for i in line.size() - 1:
		var a := line[i]
		var b := line[i + 1]
		var d := a.distance_to(b)
		if d < 0.01 or not all.has_point(a) and not all.has_point(b):
			continue
		var way := (b - a) / d
		if left > d + size.x:
			return
		while left < d:
			var p := a + way * left
			if been:
				_ink.draw_line(p + Vector2(1, 2), p + way * long + Vector2(1, 2), dim, 6.5 * near, true)
				_ink.draw_line(p, p + way * long, SliceUi.GOLD if lit else Color(0.93, 0.80, 0.56), 3.6 * near, true)
			else:
				_ink.draw_circle(p + Vector2(0.6, 1.2), 3.4 * near, dim, true, -1.0, true)
				_ink.draw_circle(p, 2.3 * near, Color(PAPER, 0.92), true, -1.0, true)
			left += step
		left -= d


func _words(at: Vector2, t: String, px: int, col: Color, rim: Color, thick := 6) -> void:
	var f := SliceUi.title_font()
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var p := at + Vector2(-w * 0.5, px * 0.33)
	_ink.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, thick, rim)
	_ink.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)


func _name(n: Array) -> void:
	if not SliceChapters.known(TELLS.get(n[0], 1), reached):
		return
	var w := cam.size.x
	var a := _near(n[7] * 0.8, n[7]) * (1.0 - _near(n[6] * 0.85, n[6]) if n[6] > 0 else 1.0)
	var p := spot(n[1], n[2])
	if a < 0.03 or w <= 0.0 or not Rect2(Vector2(-160, -20), size + Vector2(320, 40)).has_point(p):
		return
	a *= 1.0 - dark(n[1], n[2])
	if a < 0.05:
		return
	_ink.draw_set_transform(p, deg_to_rad(n[5]))
	_words(Vector2.ZERO, n[0], n[3], Color(WATER if n[4] else PAPER, a * 0.95), Color(0.03, 0.12, 0.16, 0.6 * a) if n[4] else Color(0.10, 0.06, 0.03, 0.7 * a), 5)
	_ink.draw_set_transform(Vector2.ZERO)


func _seal(at: Vector2, r: float, which: int, a: float) -> void:
	var s := r * 1.62 # the picture has room for its shadow
	_ink.draw_texture_rect_region(_seals, Rect2(at - Vector2(s, s), Vector2(s, s) * 2.0), Rect2(which * 192, 0, 192, 192), Color(1, 1, 1, a))


func _halo(at: Vector2, r: float, a: float) -> void:
	for k in 2:
		var beat := fposmod(time * 0.45 + k * 0.5, 1.0)
		_ink.draw_arc(at, r * (1.45 + beat * 0.8), 0, TAU, 56, Color(SliceUi.GOLD, (1.0 - beat) * 0.85 * a), 2.6, true)


func _sign(n: int, a: float) -> void:
	var c: Dictionary = SliceChapters.ALL[n - 1]
	var on := n == chapter
	var foot := spot(c.at[0], c.at[1])
	var far := 1.0 - _near(7.0, 16.0)
	var at: Vector2 = foot + (APART.get(n, Vector2.ZERO) as Vector2) * far
	var r := lerpf(27.0, 21.0, far) + (5.0 if on else 3.0 if _over == Vector2i(n, -1) else 0.0)
	if not Rect2(Vector2.ZERO, size).grow(50.0).has_point(at):
		return
	if at.distance_to(foot) > 8.0:
		_ink.draw_line(foot, at, Color(0.10, 0.05, 0.02, 0.6 * a), 4.0, true)
		_ink.draw_line(foot, at, Color(SliceUi.GOLD, a), 1.8, true)
		_ink.draw_circle(foot, 4.0, Color(SliceUi.GOLD, a), true, -1.0, true)
	_signs.append([n, -1, at, r])
	var known := SliceChapters.known(n, reached)
	if n == reached: # the story stands here
		_halo(at, r, a)
	_seal(at, r, 0 if known else 1, a)
	var col := Color(SliceUi.GOLD if known else Color(0.72, 0.68, 0.62), a)
	if not known:
		SliceUi.draw_line(_ink, at - Vector2(SliceUi.line_width("?", SliceUi.title_font(), 24) * 0.5, -1), "?", SliceUi.title_font(), 24, col)
	else:
		SliceUi.draw_icon(_ink, "gods/" + c.god if c.has("god") else c.sign, at, r * 1.02, col if c.has("god") else Color(1, 1, 1, a))
	if n in full:
		SliceChart.sign_(_ink, at + Vector2(0, -r * 1.3), 8.0, "lamp")
	if on or _over == Vector2i(n, -1) or known and far < 0.5:
		_words(at + Vector2(0, r * 1.45 + 14.0), c.name if known else SliceChapters.HIDDEN, 21 if on else 19, Color(SliceUi.GOLD if on else PAPER, a), Color(0.10, 0.05, 0.02, 0.8 * a), 7)


## A level at its own place. Its name is read when it is near, chosen or pointed at.
func _level(n: int, i: int, a: float) -> void:
	var l: Dictionary = SliceChapters.ALL[n - 1].levels[i]
	var at := spot(l.at[0], l.at[1])
	if not Rect2(Vector2.ZERO, size).grow(60.0).has_point(at):
		return
	var on := n == chapter and i == level
	var over := _over == Vector2i(n, i)
	var state: String = states[n - 1][i] if states.size() >= n else ""
	var known: bool = told.size() >= n and told[n - 1][i]
	if not known:
		a *= 0.75
	var r := 17.0 + (5.0 if on else 3.0 if over else 0.0)
	if a > 0.5:
		_signs.append([n, i, at, r + 4.0])
	if state in ["here", "next"]:
		_halo(at, r, a)
	_seal(at, r, 2 if state in ["done", "here", "next"] or on else 3, a)
	var gold := Color(SliceUi.GOLD, a)
	match state:
		"done": SliceChart.sign_(_ink, at, 7.5, "lamp")
		"here", "next": SliceUi._tri(_ink, at + Vector2(1, 0), Vector2.RIGHT, 9.0, gold)
		_: _ink.draw_circle(at, 3.6, gold if on else Color(0.72, 0.68, 0.62, a), true, -1.0, true)
	if known or over or on:
		_words(at + Vector2(0, r * 1.5 + 12.0), l.name if known else SliceChapters.HIDDEN, 20 if on else 18, Color(SliceUi.GOLD if on else PAPER, a), Color(0.10, 0.05, 0.02, 0.8 * a), 7)
