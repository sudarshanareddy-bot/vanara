class_name SliceSurge
extends SliceTask
## The step "surge": an arm of the sea lies across the way, too strong to swim.
## Whoever has the Ocean's gift holds up his hand, and it draws back to both
## sides: he walks over the bed between two banks of water, until it closes.
##   at: [x, z], yaw: where the way begins and which way it runs (degrees).
##   arms: [[metres along the way, half as wide as its bed], ...]; the level's
##   "channels" (made by kit.py) dig them into the land; with digs: true it digs them itself.
##   ends_at: metres; without it a little past the last arm.
##   near: metres to either side of the way within which it counts; 0: everywhere.

const STAY := 5.0 ## seconds it stays open where he stood
const BANK := 7.0 ## metres of slope down to the bed

var _foot := Vector3.ZERO
var _ahead := Vector3.BACK
var _side := Vector3.LEFT
var _hiss := 0.0
var _pull := 0.0


func first() -> Dictionary:
	return {"goal": "Go through the sea", "at": [0, 0], "yaw": 0.0, "arms": [[11.0, 4.0]], "ends_at": 0.0, "near": 0.0, "digs": false}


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
	return d.ends_at if d.ends_at > 0.0 else d.arms.back()[0] + d.arms.back()[1] + BANK


func _metre(p: Vector3) -> float:
	return (p - _foot).dot(_ahead)


func _aside(p: Vector3) -> float:
	return (p - _foot).dot(_side)


func goals() -> Array:
	return [] if done or waits() else [_along(clampf(_metre(lv.hero.position) + 8.0, 0.0, _end()))]


## The arm of the sea he stands before, or in: [middle, half], or [].
func arm(m: float) -> Array:
	for a in d.arms:
		if m > a[0] - a[1] - BANK - 1.0 and m < a[0] + a[1] + 2.5:
			return a
	return []


## Is there water before him that the Ocean would open?
func parts(from: Vector3, dir: Vector3) -> bool:
	return not done and lv.sea != null and dir.dot(_ahead) > 0.3 and absf(_aside(from)) < 30.0 and not arm(_metre(from)).is_empty()


func gifted(what: String, from: Vector3, _dir: Vector3, _reach: float) -> void:
	var m := _metre(from)
	var a := arm(m)
	if what != "ocean" or done or a.is_empty() or lv.sea == null:
		return
	lv.sea.part(from + _ahead * 0.4, _ahead, a[0] + a[1] + BANK - m, STAY)
	for s in [-1.0, 1.0]:
		for i in 5: # it throws spray where it tears open, farther and farther out
			var at := _along(m + 2.0 + i * 3.4, _aside(from) + s * 1.6)
			if lv.height_at(at.x, at.z) < SliceWorld.WATER:
				SliceBits.of(lv).throw("drop", 26, at, {"dir": _side * s * 0.9 + Vector3.UP * 1.5, "spread": 22.0, "speed": [3.0, 7.5], "round": 1.2, "fall": 13.0, "delay": 0.13 * i, "life": [0.5, 1.1], "size": [0.05, 0.14], "long": 0.8, "colours": [Color(0.86, 0.97, 1.0), Color(0.45, 0.8, 0.88)]})
	lv.audio.play_at("slam", from + _ahead * 4.0, 0.0, 0.55)
	lv.kick(0.3)
	lv.gifts.wait["ocean"] = minf(lv.gifts.wait.get("ocean", 0.0), 3.4) # beside the sea he answers sooner


func tick(dt: float) -> bool:
	SliceCountry.drag = Vector3.ZERO
	if done or waits():
		return false
	var h := lv.hero
	if d.near > 0.0 and absf(_aside(h.position)) > d.near: # he is about something else, far to the side
		return false
	var m := _metre(h.position)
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
	var a := arm(m)
	if a.is_empty():
		return true
	if h.mover.state == "swim": # it is stronger than he is, and carries him back to where he came from
		SliceCountry.drag = -_ahead * 5.5
		_pull += dt
		if _pull > 0.35:
			_pull = 0.0
			SliceBits.of(lv).throw("drop", 9, h.position + Vector3(0, 1.0, 0), {"dir": Vector3.UP - _ahead, "spread": 40.0, "speed": [1.5, 4.0], "round": 0.5, "fall": 12.0, "life": [0.4, 0.8], "size": [0.05, 0.12], "long": 0.7, "colours": [Color(0.86, 0.97, 1.0)]})
	elif lv.sea and lv.sea.dry(h.position.x, h.position.z) and h.position.y < SliceWorld.WATER:
		_spray(h, dt)
	if lv.sea and lv.sea.gap(1.0) < 0.5 and (h.mover.grounded() or h.mover.state == "swim"):
		lv.tip = "[s_gift]  Saagara opens the water before you" if lv.gifts.ready_share() >= 1.0 else "The sea has closed. In a moment Saagara will hear you again"
	return true


## Drops off the crests to his left and right.
func _spray(h: SliceHero, dt: float) -> void:
	_hiss -= dt
	if _hiss > 0.0:
		return
	_hiss = 0.12
	for s in [-1.0, 1.0]:
		var at: Vector3 = h.position + _ahead * randf_range(-3.0, 9.0)
		var on: Vector2 = Vector2(at.x, at.z) - lv.sea.lane.at
		var g := lv.sea.gap(on.dot(lv.sea.lane.ahead))
		if g < 1.5:
			continue
		at = _along(_metre(at), _aside(h.position) + s * (g + 0.1))
		at.y = SliceWorld.WATER + 0.7
		SliceBits.of(lv).throw("drop", 3, at, {"dir": -_side * s * 0.5 + Vector3.UP, "spread": 40.0, "speed": [0.8, 2.6], "round": 0.6, "fall": 11.0, "life": [0.5, 0.9], "size": [0.03, 0.09], "long": 0.6, "colours": [Color(0.86, 0.97, 1.0)]})
