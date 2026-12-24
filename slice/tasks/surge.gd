class_name SliceSurge
extends SliceTask
## The step "surge": the sea stands across the way like a wall, and farther on
## it comes in waves. Whoever has the Ocean's gift parts it: the water opens
## where he holds up his hand, and he walks through.
##   at: [x, z], yaw: where the way begins and which way it runs (degrees).
##   walls: [metres, ...] where water stands. long: from end to end.
##   waves: [first metre, last metre, seconds between two, metres a second], or [].
## The wall only turns him back. A wave sweeps him off his feet.

const HIGH := 4.6
const OPENS := 6.0 ## seconds an opening lasts
const HALF := 2.6

var _foot := Vector3.ZERO
var _ahead := Vector3.BACK
var _side := Vector3.LEFT
var _water: Array = [] ## {node, m, gap, open, at, runs, k}
var _next := 1.0
var _t := 0.0
var _hiss := 0.0
var _met := false


func first() -> Dictionary:
	return {"goal": "Go through the sea", "at": [0, 0], "yaw": 0.0, "walls": [8.0], "long": 26.0, "waves": [], "ends_at": 0.0}


func _along(m: float, aside := 0.0) -> Vector3:
	var p := _foot + _ahead * m + _side * aside
	return Vector3(p.x, maxf(lv.height_at(p.x, p.z), SliceWorld.WATER), p.z)


func plant(level: SliceLevel) -> void:
	lv = level
	var yaw := deg_to_rad(d.yaw)
	_ahead = Vector3(sin(yaw), 0, cos(yaw))
	_side = Vector3(_ahead.z, 0, -_ahead.x)
	_foot = Vector3(d.at[0], 0, d.at[1])
	for i in int(_end() / 4.0) + 1:
		var p := _along(i * 4.0)
		d.clear.append([p.x, p.z, 4.5])
	d.entry = d.at
	d.ends = [_along(_end()).x, _along(_end()).z]
	super(level)


func _end() -> float:
	if d.ends_at > 0.0:
		return d.ends_at
	return maxf(d.walls.max() + 6.0 if not d.walls.is_empty() else 0.0, d.waves[1] if not d.waves.is_empty() else 0.0)


func start() -> void:
	super()
	for w in _water:
		w.node.queue_free()
	_water.clear()
	if not done:
		for m in d.walls:
			_raise(m, false)


func _raise(m: float, runs: bool) -> void:
	var n := SliceGodFx.water_wall(self, d.long, HIGH if not runs else 3.0, 2.2 if not runs else 2.6, 0.0 if not runs else -1.5)
	n.rotation.y = deg_to_rad(d.yaw)
	n.position = _along(m) - Vector3(0, 0.3, 0)
	_water.append({"node": n, "m": m, "gap": 0.0, "open": 0.0, "at": 0.0, "runs": runs, "k": 1.0 if not runs else 0.0, "hit": false})


func _metre(p: Vector3) -> float:
	return (p - _foot).dot(_ahead)


func _aside(p: Vector3) -> float:
	return (p - _foot).dot(_side)


func goals() -> Array:
	return [] if done or waits() else [_along(clampf(_metre(lv.hero.position) + 8.0, 0.0, _end()))]


## Is there water before him that the Ocean would open?
func parts(from: Vector3, dir: Vector3) -> bool:
	if done or dir.dot(_ahead) < 0.3 or absf(_aside(from)) > d.long * 0.5:
		return false
	return _water.any(func(w): return w.m > _metre(from) - 0.5 and w.m < _metre(from) + 13.0)


func gifted(what: String, from: Vector3, dir: Vector3, reach: float) -> void:
	if what != "ocean" or done:
		return
	var spot := from + dir * reach
	var parted := false
	for w in _water:
		var lo := minf(_metre(from), _metre(spot)) - 3.5
		var hi := _metre(from) + 13.0
		if w.m > lo and w.m < hi:
			w.open = OPENS
			w.at = _aside(from + dir * maxf(0.0, w.m - _metre(from)) / maxf(0.3, dir.dot(_ahead))) if dir.dot(_ahead) > 0.3 else _aside(spot)
			parted = true
			var at := _along(w.m, w.at)
			for s in [-1.0, 1.0]:
				SliceBits.of(lv).throw("drop", 40, at + _side * s * 1.4 + Vector3(0, 0.4, 0), {"dir": _side * s * 0.8 + Vector3.UP * 1.4, "spread": 24.0, "speed": [3.0, 8.0], "round": 0.8, "high": 2.0, "fall": 13.0, "life": [0.5, 1.1], "size": [0.05, 0.15], "long": 0.8, "colours": [Color(0.86, 0.97, 1.0), Color(0.45, 0.8, 0.88)]})
	if parted:
		lv.audio.play_at("slam", spot, 0.0, 0.55)
		lv.kick(0.3)
	lv.gifts.wait["ocean"] = minf(lv.gifts.wait.get("ocean", 0.0), 3.4) # beside the sea he answers sooner


func tick(dt: float) -> bool:
	if done:
		for w in _water.duplicate(): # it lies down again
			w.k -= dt * 0.8
			_draw(w, dt)
			if w.k <= 0.0:
				w.node.queue_free()
				_water.erase(w)
		return false
	var h := lv.hero
	var m := _metre(h.position)
	var near := m > -30.0 and m < _end() + 30.0 and absf(_aside(h.position)) < 40.0
	for w in _water:
		w.node.visible = near or w.node.position.distance_to(h.position) < 70.0
	if near:
		_t += dt
		_flow(dt)
	if waits():
		return false
	if not entered:
		if h.position.distance_to(_along(0.0)) > 8.0 and m < 0.0:
			if d.main:
				lv.hud.objective(d.goal)
			return d.main
		_enter()
	lv.hud.objective(d.goal)
	if m > _end() - 0.5 and h.mover.grounded():
		_finish()
		return false
	for w in _water:
		if not w.runs and w.open <= 0.0 and w.m - m > 0.0 and w.m - m < 12.0:
			lv.tip = "[s_gift]  The Ocean opens the water before you"
	if not d.waves.is_empty() and m > d.waves[0] - 10.0 and lv.tip == "":
		lv.tip = "[s_gift]  as the wave comes: it parts round you"
	return true


func _flow(dt: float) -> void:
	var h := lv.hero
	if not d.waves.is_empty() and not waits():
		_next -= dt
		if _next <= 0.0 and _metre(h.position) > d.waves[0] - 16.0:
			_next = d.waves[2]
			_raise(d.waves[1], true)
	for w in _water.duplicate():
		if w.runs:
			w.m -= d.waves[3] * dt
			w.k = minf(1.0, w.k + dt * 1.2) * smoothstep(d.waves[0] - 2.0, d.waves[0] + 3.0, w.m)
			w.node.position = _along(w.m) - Vector3(0, 0.3, 0)
			if w.m < d.waves[0] - 1.6:
				w.node.queue_free()
				_water.erase(w)
				continue
		_draw(w, dt)
		_meets(w, h)
	_hiss -= dt
	if _hiss <= 0.0:
		_hiss = 0.16
		for w in _water:
			for i in 2: # foam where it meets the ground, spray off its crest
				var x: float = randf_range(-0.5, 0.5) * d.long
				if w.open > 0.0 and absf(x - w.at) < w.gap + 0.4:
					continue
				var at := _along(w.m, x)
				SliceBits.of(lv).throw("puff", 2, at - _ahead * 1.1 + Vector3(0, 0.2, 0), {"spread": 60.0, "speed": [0.3, 0.9], "round": 0.6, "fall": 0.3, "drag": 1.5, "life": [0.5, 1.0], "size": [0.2, 0.5], "colours": [Color(0.88, 0.97, 1.0)]})
				SliceBits.of(lv).throw("drop", 3, at + Vector3(0, w.k * (2.8 if w.runs else 4.3), 0), {"dir": -_ahead + Vector3.UP, "spread": 40.0, "speed": [1.0, 3.5], "round": 0.8, "fall": 12.0, "life": [0.5, 1.0], "size": [0.04, 0.10], "long": 0.6, "colours": [Color(0.86, 0.97, 1.0)]})


func _draw(w: Dictionary, dt: float) -> void:
	w.open = maxf(0.0, w.open - dt)
	w.gap = move_toward(w.gap, HALF if w.open > 0.0 else 0.0, dt * (9.0 if w.open > 0.0 else 3.2))
	var mat := w.node.material_override as ShaderMaterial
	mat.set_shader_parameter("level", clampf(w.k, 0.0, 1.0))
	mat.set_shader_parameter("t", _t)
	mat.set_shader_parameter("gap", w.gap)
	mat.set_shader_parameter("gap_at", w.at)


func _meets(w: Dictionary, h: SliceHero) -> void:
	var off := _metre(h.position) - float(w.m)
	var deep := 1.25 if not w.runs else 1.1
	var x := _aside(h.position)
	if absf(off) > deep or absf(x) > d.long * 0.5 - 0.6 or w.k < 0.5 or h.position.y > w.node.position.y + (4.2 if not w.runs else 2.7):
		return
	if absf(x - w.at) < w.gap - 0.15: # he goes through between two walls of water
		return
	if w.runs:
		if not w.hit:
			w.hit = true
			h.take_hit(8.0, h.position + _ahead * 2.0, true)
			h.knock(-_ahead)
			_splash(h.position)
		return
	var back := -1.0 if off < 0.0 else 1.0
	var to: Vector3 = h.mover.pos + _ahead * back * (deep - absf(off))
	h.mover.pos = lv.world.collide(to, 0.35).p
	h.mover.vel -= _ahead * minf(0.0, h.mover.vel.dot(_ahead) * back) * back
	h.mover.vel += _ahead * back * 1.5
	if not _met:
		_met = true
		_splash(h.position)
		get_tree().create_timer(0.7).timeout.connect(func(): _met = false)


func _splash(at: Vector3) -> void:
	SliceBits.of(lv).throw("drop", 36, at + Vector3(0, 0.8, 0), {"dir": Vector3.UP - _ahead * 0.6, "spread": 50.0, "speed": [2.0, 6.0], "round": 0.5, "high": 1.0, "fall": 13.0, "life": [0.4, 0.9], "size": [0.05, 0.14], "long": 0.7, "colours": [Color(0.86, 0.97, 1.0)]})
	lv.audio.play_at("step", at, 4.0, 0.6)
