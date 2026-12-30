class_name SliceSpan
extends SliceTask
## The step "span": an old bridge of granite whose slabs have fallen. The open
## parts are wider than two jumps, and the wind blows across them: only who has
## Vayu's gift comes over. The first gap is safe, the next may have an archer
## behind it, and on the last part foes stand near the edge, for the wind.
##   at: [x, z] the foot of its steps. yaw: which way it runs (degrees).
##   decks: metres of each standing part. gaps: metres of each open part.
##   high: of the way above the ground. wide: of the way.
##   keeps: ["warrior", ...] who stands on the last part.
## Falling costs nothing: he climbs up again.

const STEP := 0.42
const TREAD := 0.62
const STONE := Color(0.47, 0.45, 0.42)

var _top := 0.0
var _ahead := Vector3.BACK
var _side := Vector3.LEFT
var _foot := Vector3.ZERO
var _parts: Array = [] ## [from, to] in metres along the way
var _on := -1 ## the part he stood on last without touching the ground since
var _over := 0 ## how many gaps he has crossed
var _blow := 0.0
var _say := 0.0
var _sent := false


func first() -> Dictionary:
	return {"goal": "Cross the broken bridge", "at": [0, 0], "yaw": 0.0, "decks": [5.0, 5.0], "gaps": [7.6], "high": 3.4, "wide": 3.4, "keeps": [], "god": "vayu"}


func _along(m: float, y := 0.0, aside := 0.0) -> Vector3:
	var p := _foot + _ahead * m + _side * aside
	return Vector3(p.x, _top + y, p.z)


func long() -> float:
	var all := _run_up() * 2.0
	for x in d.decks + d.gaps:
		all += x
	return all


func _run_up() -> float:
	return ceilf(d.high / STEP) * TREAD


func plant(level: SliceLevel) -> void:
	lv = level
	var yaw := deg_to_rad(d.yaw)
	_ahead = Vector3(sin(yaw), 0, cos(yaw))
	_side = Vector3(_ahead.z, 0, -_ahead.x)
	_foot = Vector3(d.at[0], 0, d.at[1])
	for i in int(long() / 4.0) + 2: # open ground under it and beside it
		var p := _foot + _ahead * (i * 4.0 - 2.0)
		d.clear.append([p.x, p.z, d.wide * 0.5 + 6.5])
	d.ends = [(_foot + _ahead * long()).x, (_foot + _ahead * long()).z]
	super(level)


func build() -> void:
	super()
	_top = -INF
	for i in int(long()) + 1:
		var p := _foot + _ahead * float(i)
		_top = maxf(_top, lv.height_at(p.x, p.z))
	_top = maxf(_top + d.high - 0.6, lv.height_at(_foot.x, _foot.z) + d.high * 0.8)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var up := _run_up()
	_stairs(st, 0.0, 1.0, rng)
	var m := up
	for i in d.decks.size():
		_deck(st, m, m + d.decks[i], i > 0, i < d.decks.size() - 1, rng)
		_parts.append([m, m + d.decks[i]])
		m += d.decks[i]
		if i < d.gaps.size():
			_fallen(st, m, m + d.gaps[i], rng)
			m += d.gaps[i]
	_stairs(st, m + up, -1.0, rng)
	st.generate_normals()
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = SliceProps._mat(STONE)
	add_child(n)
	var before := _foot - _ahead * 1.4
	d.entry = [before.x, before.z]


## One hewn stone, a little uneven, as they are at Hampi. at: its middle.
func _stone(st: SurfaceTool, at: Vector3, size: Vector3, turn := Basis(), rough := 0.03, rng: RandomNumberGenerator = null) -> void:
	var b := turn * Basis(_side, Vector3.UP, _ahead) if turn == Basis() else turn
	var c := []
	for i in 8:
		var q := Vector3(size.x * (0.5 if i & 1 else -0.5), size.y * (0.5 if i & 2 else -0.5), size.z * (0.5 if i & 4 else -0.5))
		if rng:
			q += Vector3(rng.randf_range(-rough, rough), rng.randf_range(-rough, rough) * (0.0 if i & 2 else 1.0), rng.randf_range(-rough, rough))
		c.append(at + b * q)
	for f in [[0, 1, 3, 2], [5, 4, 6, 7], [4, 0, 2, 6], [1, 5, 7, 3], [2, 3, 7, 6], [4, 5, 1, 0]]:
		for k in [0, 1, 2, 0, 2, 3]: # clockwise from outside
			st.set_smooth_group(-1)
			st.add_vertex(c[f[k]])


## Two rows of standing posts, a beam on each pair, and slabs from beam to beam.
func _deck(st: SurfaceTool, a: float, b: float, broken_a: bool, broken_b: bool, rng: RandomNumberGenerator) -> void:
	var w: float = d.wide
	var n := maxi(2, roundi((b - a) / 2.4) + 1)
	for i in n:
		var m := lerpf(a + 0.45, b - 0.45, float(i) / (n - 1))
		for s in ([-1.0, 1.0] if w < 5.0 else [-1.0, 0.0, 1.0]):
			var p := _along(m, 0.0, s * (w * 0.5 - 0.42))
			var foot := lv.height_at(p.x, p.z) - 0.5
			var high := _top - 0.62 - foot
			_stone(st, Vector3(p.x, foot + high * 0.5, p.z), Vector3(0.56, high, 0.56), Basis(), 0.04, rng)
			lv.world.add_box(Vector2(p.x, p.z), Vector2(0.28, 0.28), deg_to_rad(d.yaw), foot, _top - 0.3)
		_stone(st, _along(m, -0.46), Vector3(w + 0.3, 0.34, 0.6), Basis(), 0.03, rng)
	var across := maxi(3, roundi(w / 1.1))
	for i in across: # the slabs lie lengthwise; at a broken end some reach farther than others
		var x := (float(i) + 0.5) / across * w - w * 0.5
		var a2 := a - (rng.randf_range(0.0, 0.4) if broken_a else 0.0)
		var b2 := b + (rng.randf_range(0.0, 0.4) if broken_b else 0.0)
		var half := lerpf(a2, b2, rng.randf_range(0.42, 0.58))
		for q in [[a2, half - 0.02], [half + 0.02, b2]]:
			_stone(st, _along((q[0] + q[1]) * 0.5, -0.15, x), Vector3(w / across - 0.03, 0.30, q[1] - q[0]), Basis(), 0.02, rng)
	var mid := _along((a + b) * 0.5)
	lv.world.add_box(Vector2(mid.x, mid.z), Vector2(w * 0.5, (b - a) * 0.5 + 0.1), deg_to_rad(d.yaw), _top - 0.62, _top)


func _stairs(st: SurfaceTool, at: float, way: float, rng: RandomNumberGenerator) -> void:
	var n := ceili(d.high / STEP)
	var low := _top - n * STEP
	for i in n:
		var p := _along(at + way * (i + 0.5) * TREAD)
		var y := low + (i + 1) * STEP
		var under := lv.height_at(p.x, p.z) - 0.4
		if y <= under + 0.4:
			continue
		_stone(st, Vector3(p.x, (y + under) * 0.5, p.z), Vector3(d.wide - 0.2, y - under, TREAD + 0.03), Basis(), 0.025, rng)
		lv.world.add_box(Vector2(p.x, p.z), Vector2(d.wide * 0.5 - 0.1, TREAD * 0.5 + 0.02), deg_to_rad(d.yaw), under, y)


## What fell lies below: broken slabs, and the stumps of the posts.
func _fallen(st: SurfaceTool, a: float, b: float, rng: RandomNumberGenerator) -> void:
	var m := a + 2.2
	while m < b - 1.4:
		for s in [-1.0, 1.0]:
			var p := _along(m, 0.0, s * (d.wide * 0.5 - 0.42))
			var y := lv.height_at(p.x, p.z)
			if rng.randf() < 0.7:
				var tall := rng.randf_range(0.5, 1.5)
				_stone(st, Vector3(p.x, y + tall * 0.5 - 0.2, p.z), Vector3(0.55, tall + 0.4, 0.55), Basis(), 0.09, rng)
				lv.world.add_box(Vector2(p.x, p.z), Vector2(0.3, 0.3), deg_to_rad(d.yaw), y - 0.4, y + tall)
			else:
				var lies := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.14, 0.14))
				_stone(st, Vector3(p.x, y + 0.12, p.z), Vector3(1.0, 0.3, 2.2), lies, 0.06, rng)
		m += rng.randf_range(2.2, 3.0)


# ------------------------------------------------------------------ playing
func start() -> void:
	super()
	_sent = false
	_over = 0
	_on = -1


func goals() -> Array:
	if done or waits():
		return []
	if _on < 0:
		var m := _metre(lv.hero.position)
		var up := lv.hero.position.y > lv.height_at(lv.hero.position.x, lv.hero.position.z) + 0.2 # on them, not beside or under them
		if m > -4.5 and (up or m < 0.6) and m < _parts[0][0] + 0.8 and absf((lv.hero.position - _foot).dot(_side)) < d.wide * 0.5 + 1.0: # at the steps or on them: up
			return [_along((_parts[0][0] + _parts[0][1]) * 0.5)]
		return [lv.ground([(_foot - _ahead).x, (_foot - _ahead).z])] # the foot of its steps
	return [_along((_parts[mini(_on + 1, _parts.size() - 1)][0] + _parts[mini(_on + 1, _parts.size() - 1)][1]) * 0.5)]


## Is this over the bridge, or over one of its gaps?
func above(p: Vector3) -> bool:
	var m := _metre(p)
	return m > 0.0 and m < long() and absf((p - _foot).dot(_side)) < d.wide * 0.5 + 3.0 and p.y > _top - 1.5


func _metre(p: Vector3) -> float:
	return (p - _foot).dot(_ahead)


func tick(dt: float) -> bool:
	var h := lv.hero
	var m := _metre(h.position)
	var aside := absf((h.position - _foot).dot(_side))
	if m > -40.0 and m < long() + 40.0 and aside < 40.0:
		_wind(dt)
	if done:
		return false
	if not entered:
		if h.position.distance_to(_at(d.entry)) > 7.0:
			if d.main:
				lv.hud.objective(d.goal)
			return d.main
		_enter()
	if not _sent and _on >= _parts.size() - 2 and not d.keeps.is_empty():
		_sent = true
		_keepers()
	_keep_their_place()
	if h.mover.grounded():
		var here := -1
		if h.position.y > _top - 0.5 and aside < d.wide * 0.5 + 0.6:
			for i in _parts.size():
				if m > _parts[i][0] - 0.8 and m < _parts[i][1] + 0.8:
					here = i
		if here > _on and _on >= 0:
			_over = maxi(_over, here)
			SliceFx.burst(lv, h.position + Vector3(0, 1, 0), "gold", Vector3.UP, 0.8)
			lv.audio.tone("bell", -9.0, 1.0 + here * 0.12)
		elif here < 0 and _on >= 0 and _metre(h.position) > _parts[0][0] and h.position.y < _top - 1.5:
			_say = 6.0
			lv.checkpoint = _at(d.entry)
		_on = here
	_say -= dt
	if _over >= _parts.size() - 1 and (_sent or d.keeps.is_empty()) and foes().is_empty():
		_finish()
		return false
	var goal: String = d.goal
	if _over >= _parts.size() - 1:
		goal = "Blow the rakshasas off the bridge"
	lv.hud.objective(goal)
	if _on >= 0 and _on < _parts.size() - 1:
		lv.tip = "Run, [s_jump] twice, and in the air [s_gift]: the wind carries you over"
	elif _over >= _parts.size() - 1:
		lv.tip = "[s_gift]  The wind throws them off the edge"
	elif _say > 0.0:
		lv.tip = "Up the steps again. In the air, call the wind with [s_gift]"
	return true


func _keepers() -> void:
	var part: Array = _parts[-1]
	for i in d.keeps.size():
		var one := lv._spawn(SlicePlan.rakshasa(d.keeps[i]), _along(lerpf(part[0] + 1.6, part[1] - 1.0, (i + 0.5) / d.keeps.size()), 0.0, (d.wide * 0.5 - 0.8) * (1.0 if i % 2 else -1.0)), id)
		one.position = _along(lerpf(part[0] + 1.6, part[1] - 1.0, (i + 0.5) / d.keeps.size()), 0.0, (d.wide * 0.5 - 0.8) * (1.0 if i % 2 else -1.0))
		one.home = one.position
		one.known = lv.hero.position


## Nobody walks off the last part of his own will. Only a blow or the wind takes him over the edge.
func _keep_their_place() -> void:
	var part: Array = _parts[-1]
	for g in foes():
		if g.fly != Vector3.ZERO or g.position.y < _top - 0.4 or g.state in ["launched", "leap", "blink"]:
			continue
		var m := clampf(_metre(g.position), part[0] + 0.5, part[1] - 0.3)
		var x: float = clampf((g.position - _foot).dot(_side), -d.wide * 0.5 + 0.4, d.wide * 0.5 - 0.4)
		g.position = Vector3(_along(m, 0, x).x, g.position.y, _along(m, 0, x).z)


## Leaves and dust stream across every open part, so the wind can be seen.
func _wind(dt: float) -> void:
	_blow -= dt
	if _blow > 0.0:
		return
	_blow = 0.12
	var bits := SliceBits.of(lv)
	for i in _parts.size() - 1:
		var m := randf_range(_parts[i][1] + 0.6, _parts[i + 1][0] - 0.6)
		var from := _along(m, randf_range(-1.6, 3.4), -d.wide * 0.5 - randf_range(3.0, 6.0))
		bits.throw("leaf", 1, from, {"dir": _side + Vector3(0, 0.12, 0), "spread": 7.0, "speed": [8.0, 12.0], "round": 0.5, "fall": 0.7, "drag": 0.12, "life": [1.3, 1.9], "size": [0.10, 0.17], "colours": [Color(0.42, 0.62, 0.16), Color(0.72, 0.62, 0.18), Color(0.62, 0.36, 0.14)]})
		if randf() < 0.5:
			bits.throw("glow", 1, from, {"dir": _side + Vector3(0, 0.05, 0), "spread": 3.0, "speed": [13.0, 17.0], "round": 0.6, "fall": 0.0, "drag": 0.05, "life": [0.6, 0.9], "size": [0.025, 0.04], "long": 9.0, "colours": [Color(0.75, 0.95, 0.9)]})
