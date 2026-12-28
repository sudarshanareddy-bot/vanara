class_name SliceGrips
extends RefCounted
## The handles on what is chosen in the level builder: two arrows and a middle square move it, the ring turns it, the
## knob makes it bigger or smaller. One thing or many: they go together, round their middle.

const ARROWS := {"x": Vector2(1, 0), "z": Vector2(0, 1)}
const PAINT := {"x": Color("ff6b52"), "z": Color("58b7ff"), "turn": Color("ffc24a"), "size": Color("8ee07a")}
const NEAR := 11.0 ## dots

var ed: SliceEditor
var mode := "" ## move, x, z, turn, size; "" while nothing is held
var moved := false
var over := "" ## the handle under the pointer
var _down := Vector2.ZERO
var _from := Vector2.ZERO
var _middle := Vector2.ZERO
var _places: Array = [] ## [array, index, x, z]: everything that moves, and where it was
var _turns: Array = [] ## [thing, how it was turned]
var _sizes: Array = [] ## [thing, setting, how large it was]


func _init(editor: SliceEditor) -> void:
	ed = editor


# ------------------------------------------------------------------ what can be done with it
static func size_of(t: SliceThings.Thing) -> Dictionary:
	for p in t.props:
		if p.type == "num" and (p.says == "Size" or p.says.begins_with("How wide") or p.says == "How tall"):
			return p
	return {}


## Radians from +z towards +x.
static func turn_of(t: SliceThings.Thing) -> float:
	if t.turn.is_empty():
		return 0.0
	var of: Variant = t.turn[0]
	var at: Variant = t.turn[1]
	if at is int:
		return float(of[at]) if of.size() > at else 0.0
	if at == "looks":
		return deg_to_rad(float(of.looks[0]) if of.get("looks", []) else 180.0)
	return deg_to_rad(float(of.yaw)) if at == "yaw" else float(of[at])


static func set_turn(t: SliceThings.Thing, a: float) -> void:
	var of: Variant = t.turn[0]
	var at: Variant = t.turn[1]
	if at is int:
		while of.size() <= at: # an older file says nothing of it
			of.append(0.0)
		of[at] = snappedf(wrapf(a, -PI, PI), 0.001)
	elif at == "looks":
		of.looks = [snappedf(fposmod(rad_to_deg(a), 360.0), 0.1)]
	elif at == "yaw":
		of.yaw = snappedf(fposmod(rad_to_deg(a), 360.0), 0.1)
	else:
		of[at] = snappedf(wrapf(a, -PI, PI), 0.001)


func can_turn() -> bool:
	if ed.picked.is_empty():
		return false
	if ed.picked.size() > 1:
		return true
	var t: SliceThings.Thing = ed.picked[0]
	return not t.turn.is_empty() or not t.small and not t.along.is_empty() and not t.key.begins_with("trail/")


func can_size() -> bool:
	return ed.picked.any(func(t): return not size_of(t).is_empty())


func middle() -> Vector2:
	var sum := Vector2.ZERO
	for t in ed.picked:
		sum += t.at()
	return sum / maxi(ed.picked.size(), 1)


## Metres on the ground that look about as large wherever the eye is.
func reach() -> float:
	return clampf(ed.far * 0.095, 1.2, 14.0)


# ------------------------------------------------------------------ taking hold
func at(p: Vector2) -> String:
	if ed.picked.is_empty() or ed.tool != "" or not ed._seen(middle()):
		return ""
	var m := middle()
	var r := reach()
	if can_size() and ed._on_board(m + Vector2(-0.75, -0.75) * r * 1.35).distance_to(p) < NEAR + 3.0:
		return "size"
	for k in ARROWS:
		var a := ed._on_board(m + ARROWS[k] * r * 0.35)
		var b := ed._on_board(m + ARROWS[k] * r * 1.45)
		if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < NEAR:
			return k
	if can_turn():
		for i in 48:
			if ed._on_board(m + Vector2.from_angle(TAU * i / 48.0) * r).distance_to(p) < NEAR * 0.8:
				return "turn"
	return "move" if ed._on_board(m).distance_to(p) < NEAR else ""


func begin(how: String, p: Vector2) -> void:
	mode = how
	moved = false
	_down = p
	_middle = middle()
	ed._grab_y = ed.lv.world.height(_middle.x, _middle.y)
	_from = ed._level_with(p)
	_places = SliceThings.places_in(ed.picked).map(func(q): return [q[0], q[1], float(q[0][q[1]]), float(q[0][q[1] + 1])])
	_turns = []
	_sizes = []
	var keys := {}
	for t in ed.picked:
		keys[t.key] = true
		var s := size_of(t)
		if not s.is_empty() and not _sizes.any(func(q): return is_same(q[1].of, s.of) and q[1].at == s.at):
			_sizes.append([t, s, float(s.of[s.at])])
	for t: SliceThings.Thing in ed.things:
		if not t.turn.is_empty() and (keys.has(t.key) or t.owner != "" and keys.has(t.owner)):
			_turns.append([t, turn_of(t)])


func drag(p: Vector2, whole := false) -> void:
	if not moved and p.distance_to(_down) < 5.0:
		return
	moved = true
	var to := ed._level_with(p)
	match mode:
		"move", "x", "z":
			var by := to - _from
			if mode != "move":
				by *= ARROWS[mode]
			if whole:
				var end := (_middle + by).round() - _middle
				by = end if mode == "move" else end * ARROWS[mode]
			_lay(func(q: Vector2) -> Vector2: return q + by)
		"turn":
			var a := angle_difference(_round(_down), _round(p))
			_turn(snappedf(a, deg_to_rad(15.0)) if whole else a)
		"size":
			_size(clampf(to.distance_to(_middle) / maxf(_from.distance_to(_middle), 0.3), 0.1, 10.0))


## Where on the ring the pointer is, as the ring lies on the ground: a slope changes nothing.
func _round(p: Vector2) -> float:
	var r := reach()
	var out := 0.0
	var least := INF
	for i in 120:
		var way := Vector2.from_angle(TAU * i / 120.0)
		var off := ed._on_board(_middle + way * r).distance_to(p)
		if off < least:
			least = off
			out = atan2(way.x, way.y)
	return out


func _lay(where: Callable) -> void:
	for q in _places:
		var to: Vector2 = where.call(Vector2(q[2], q[3]))
		q[0][q[1]] = snappedf(to.x, 0.1)
		q[0][q[1] + 1] = snappedf(to.y, 0.1)


func _turn(a: float) -> void:
	_lay(func(q: Vector2) -> Vector2: return _middle + (q - _middle).rotated(-a))
	for q in _turns:
		set_turn(q[0], q[1] + a)


func _size(by: float) -> void:
	for q in _sizes:
		var p: Dictionary = q[1]
		p.of[p.at] = snappedf(clampf(q[2] * by, minf(p.lo, q[2]), maxf(p.hi, q[2])), 0.01)
		if q[0].ring > 0.0:
			q[0].ring = p.of[p.at]


## A key was pressed instead: so many degrees further.
func turn_by(degrees: float) -> void:
	begin("turn", Vector2.ZERO)
	_turn(deg_to_rad(degrees))
	mode = ""


func size_by(more: float) -> void:
	begin("size", Vector2.ZERO)
	for q in _sizes:
		var p: Dictionary = q[1]
		p.of[p.at] = snappedf(clampf(q[2] + more * maxf(q[2] * 0.1, p.step), minf(p.lo, q[2]), maxf(p.hi, q[2])), 0.001)
		if q[0].ring > 0.0:
			q[0].ring = p.of[p.at]
	mode = ""


## Everything back to where it was when the hand took hold.
func back() -> void:
	_lay(func(q: Vector2) -> Vector2: return q)
	for q in _turns:
		set_turn(q[0], q[1])
	_size(1.0)


# ------------------------------------------------------------------ to be seen
func draw() -> void:
	if ed.picked.is_empty() or ed.tool != "" or ed.posing or not ed._seen(middle()):
		return
	var m := middle()
	var r := reach()
	var b := ed.board
	if can_turn():
		ed._ring(m, r, _col("turn"), 5.0 if _hot("turn") else 3.0)
	for k in ARROWS:
		var from := ed._on_board(m + ARROWS[k] * r * 0.35)
		var tip := ed._on_board(m + ARROWS[k] * r * 1.45)
		var v := (tip - from).normalized() * 15.0
		b.draw_line(from, tip, Color(0, 0, 0, 0.5), 8.0, true)
		b.draw_line(from, tip, _col(k), 6.0 if _hot(k) else 4.0, true)
		b.draw_colored_polygon(PackedVector2Array([tip + v, tip + v.orthogonal() * 0.55, tip - v.orthogonal() * 0.55]), _col(k))
	if can_size():
		var q := ed._on_board(m + Vector2(-0.75, -0.75) * r * 1.35)
		var s := 9.0 if _hot("size") else 7.0
		b.draw_rect(Rect2(q - Vector2.ONE * (s + 2.0), Vector2.ONE * (s + 2.0) * 2.0), Color(0, 0, 0, 0.6))
		b.draw_rect(Rect2(q - Vector2.ONE * s, Vector2.ONE * s * 2.0), _col("size"))
	if ed.picked.size() > 1:
		var q := ed._on_board(m)
		b.draw_rect(Rect2(q - Vector2.ONE * 9.0, Vector2.ONE * 18.0), Color(0, 0, 0, 0.6))
		b.draw_rect(Rect2(q - Vector2.ONE * 7.0, Vector2.ONE * 14.0), SliceUi.LEAF_LIT)


func _hot(k: String) -> bool:
	return mode == k or mode == "" and over == k


func _col(k: String) -> Color:
	return PAINT[k].lightened(0.4) if _hot(k) else PAINT[k]
