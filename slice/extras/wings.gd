class_name SliceWings
extends SliceExtra
## Garuda's wings, flown by hand, growing in three steps (gifts.gd grown("garuda")):
##   1 glide: over an edge, or jump once more in the air, or the gift's button. The stick turns him, forward is faster and lower.
##     Spread close to a serpent they drive it away (sky_towers.gd asks flared()).
##   2 warm air carries him up (add_air), and he can carry somebody on his back (load_up): then no wall is climbed.
##   3 fold (dodge or crouch): he falls like a stone and strikes what lies below; at the last moment the wings open.
## While he flies the picture follows low behind him. "under": metres; below that Garuda catches him and sets him back.

signal dived(at: Vector3) ## he came down on this place out of a dive

const FAST := 11.0
const SINK := 1.7
const TURN := 1.5
const CALM := Vector2(42.0, 34.0) ## degrees a second the picture turns and tilts at most (docs/MAKING-LEVELS.md, "A calm camera")
const DIVE := 34.0

var spread := false
var folded := false
var heading := 0.0
var air := [] ## columns of warm air: {"at": Vector3 (its foot), "r", "top", "on"}
var carries: Node3D ## on his back
var home := Vector3.INF ## the last firm place in the sky
var _pace := FAST
var _rise := 0.0
var _bank := 0.0
var _fx: Node3D
var _view := {}
var _flare := 0.0
var _from := 0.0
var _caught := 0.0
var _core := Vector3.ZERO
var _still = null ## how his body stood before he lay down on the air
var _tilt := Vector2.ZERO
var prey := Vector3.INF ## what a dive may strike; the camera looks down at it from above
var _told := false
var _turns := 0.0 ## degrees a second the picture turns just now


func first() -> Dictionary:
	return {"under": -999.0}


func begin() -> void:
	_view = SliceViews.FIRST.duplicate()
	_view.merge({"look": "behind", "tilt": 15.0, "high": 1.4, "line": false, "follow": true, "cut": false, "shows": 13.0, "secs": 0.8, "half": [900.0, 900.0], "at": [9e5, 9e5], "wings": true}, true)
	lv.views.list.push_front(_view)


func has() -> bool:
	return "garuda" in lv.gifts.have and not lv.gifts.silent


func step() -> int:
	return lv.gifts.grown("garuda")


## Wings open here just now (a flare on the ground, or flying past)? Serpents ask.
func flared(at: Vector3, r: float) -> bool:
	return (_flare > 0.0 or spread and not folded) and at.distance_to(lv.hero.position + Vector3.UP) < r


func add_air(at: Vector3, r: float, top: float) -> Dictionary:
	var a := {"at": at, "r": r, "top": top, "on": false}
	air.append(a)
	return a


func load_up(n: Node3D) -> void:
	carries = n
	lv.hero.mover.laden = n != null


func gifted(what: String, _from_: Vector3, _dir: Vector3, _reach: float) -> void:
	if what != "garuda":
		return
	var h := lv.hero
	lv.gifts.wings = 0.0 # the short flight of the old gift is not used here
	_flare = 0.7
	lv.gifts.wait["garuda"] = 1.2
	if h.mover.vel.y > 11.0:
		h.mover.vel.y = 9.0
	_open()


func _open() -> void:
	if spread:
		return
	var h := lv.hero
	spread = true
	folded = false
	heading = h.facing
	_pace = clampf(Vector2(h.mover.vel.x, h.mover.vel.z).length(), 6.0, FAST)
	_rise = clampf(h.mover.vel.y, -6.0, 9.0)
	_wear()
	if float(_view.at[0]) > 8e5: # the picture was not his yet: it begins behind him; else it follows calmly from where it is
		_view.yaw = rad_to_deg(heading)
		_view.tilt = 15.0
	_turns = 0.0
	if not _told and h.input_enabled:
		_told = true
		lv.hud.toast("Steer left and right. Forward: faster and lower. [s_jump]  Close the wings", true)
	lv.audio.play_at("swing2", h.position, 0.0, 0.5)
	SliceFx.burst(lv, h.position + Vector3(0, 1, 0), "gold", Vector3.UP, 0.8)


func _wear() -> void:
	if not is_instance_valid(_fx):
		_fx = SliceGifts.wear_wings(lv.hero, lv.gifts.col("garuda"))


func _close() -> void:
	spread = false
	folded = false
	lv.hero.mover.diving = false
	if lv.hero.skel and _still != null:
		lv.hero.skel.transform = _still
		_still = null


func again() -> void:
	_close()
	if home != Vector3.INF:
		_put(home)


func _put(p: Vector3) -> void:
	var h := lv.hero
	h.position = p + Vector3(0, 0.1, 0)
	h.mover.place(h.position)
	lv.snap_camera()


func tick(dt: float) -> void:
	var h := lv.hero
	var m: SliceMover = h.mover
	_flare = maxf(_flare - dt, 0.0)
	if is_instance_valid(carries):
		m.laden = true
		carries.global_position = h.position + Vector3(0, 1.32, 0) + h.forward() * (0.15 if spread else -0.34)
		carries.rotation.y = h.facing
	if not has() or h.dead:
		if spread:
			_close()
		_shed()
		return
	if m.grounded() and m.pos.y > float(d.under) + 4.0 and m.floor_kind != "land":
		home = m.pos
	if h.position.y < float(d.under):
		if home != Vector3.INF: # nobody to bring him back to: he stands on the earth, and the picture stays open
			_catch(dt)
		elif spread:
			_close()
		return
	if not spread:
		if h.position.y > float(d.under) + 2.0 and m.grounded() and m.floor_kind != "land": # high up the camera stays low behind him: sky, not floor
			_view.at = [h.position.x, h.position.z]
			_view.tilt = lerpf(float(_view.tilt), 24.0, clampf(dt * 2.5, 0, 1))
		elif h.position.y < float(d.under) + 2.0:
			_view.at = [9e5, 9e5]
		var falls := m.state == "air" and m.vel.y < -4.0 and m.fall_from - m.pos.y > 4.5 and not m.plunging and not m.diving
		var asks := m.state == "air" and m.air_t > 0.12 and m.jumps_left <= 0 and h.input_enabled and Input.is_action_just_pressed("s_jump")
		if falls or asks:
			_open()
		elif _flare <= 0.0:
			_shed()
		else:
			SliceGifts.flap(_fx, lv.elapsed, 0.8)
		return
	if m.state != "air":
		if folded:
			_struck_down()
		_close()
		return
	_fly(dt, h, m)


func _fly(dt: float, h: SliceHero, m: SliceMover) -> void:
	var s := Input.get_vector("s_left", "s_right", "s_up", "s_down") if h.input_enabled else Vector2.ZERO
	if h.input_enabled and step() >= 3 and not folded and carries == null and (Input.is_action_just_pressed("s_dodge") or Input.is_action_just_pressed("s_crouch")):
		folded = true
		_from = m.pos.y
		m.diving = true
		lv.audio.tone("wind", -8.0, 1.6)
	if folded:
		_fall(dt, h, m, s)
		return
	if h.input_enabled and Input.is_action_just_pressed("s_jump") and m.air_t > 0.4: # let go: the next press opens them again
		_close()
		m.jumps_left = 0
		return
	heading = wrapf(heading - s.x * TURN * dt, -PI, PI)
	_bank = lerpf(_bank, s.x, clampf(dt * 4.0, 0, 1))
	_pace = move_toward(_pace, FAST - s.y * 3.5 - (1.5 if carries else 0.0), dt * 7.0)
	var want := -(SINK + maxf(-s.y, 0.0) * 1.8 + maxf(s.y, 0.0) * 0.8 + (0.8 if carries else 0.0) + absf(s.x) * 0.5)
	var lift := warm(m.pos)
	if lift > 0.0: # he lies down on it: slow, and round and round, by himself if he lets go
		want = lift
		if s.y < 0.3:
			_pace = move_toward(_pace, 5.0, dt * 16.0)
		if absf(s.x) < 0.2 and s.y < 0.3:
			var to := _core - m.pos
			var side := wrapf(atan2(to.x, to.z) - heading, -PI, PI)
			heading += (clampf(side, -1.0, 1.0) * 3.4 if Vector2(to.x, to.z).length() > 1.2 else 2.6) * dt
	_rise = move_toward(_rise, want, dt * (13.0 if lift > 0.0 else 7.0))
	var way := Vector3(sin(heading), 0, cos(heading))
	m.lift = 0.5
	m.vel = way * _pace + Vector3(0, _rise + 17.0 * dt, 0)
	m.fall_from = m.pos.y
	h.facing = heading
	var down := h.position - prey # over what he hunts he looks down at it
	var over: bool = prey != Vector3.INF and down.y > 11.0 and Vector2(down.x, down.z).length() < down.y * 0.9
	_look(dt, 58.0 if over else 15.0 - clampf(_rise, -4.0, 6.0) * 1.2)
	SliceGifts.flap(_fx, lv.elapsed * (0.9 if lift > 0.0 else 0.35), 0.28 if lift > 0.0 else 0.12)
	if h.skel:
		_lean(h, 1.05 if lift <= 0.0 else 0.8, _bank * 0.55, dt)


## He lies in the air: turned about his hips, forward and into the bend.
func _lean(h: SliceHero, forward: float, side: float, dt: float) -> void:
	if _still == null:
		_still = h.skel.transform
		_tilt = Vector2.ZERO
	_tilt = _tilt.lerp(Vector2(forward, side), clampf(dt * 5.0, 0, 1))
	var hips := Vector3(0, 1.0, 0)
	var b := Basis(Vector3.RIGHT, _tilt.x) * Basis(Vector3.UP, 0.0) * Basis(Vector3.BACK, _tilt.y)
	h.skel.transform = Transform3D(b, hips - b * hips) * _still


## How fast the air rises here; 0: it does not. Only from the second step on.
func warm(p: Vector3) -> float:
	if step() < 2:
		return 0.0
	for a in air:
		if a.on and p.y > a.at.y - 1.0 and p.y < a.top and Vector2(p.x - a.at.x, p.z - a.at.z).length() < a.r:
			_core = a.at
			return 7.5 * smoothstep(0.0, 3.0, a.top - p.y) + 0.2
	return 0.0


func _fall(dt: float, h: SliceHero, m: SliceMover, s: Vector2) -> void:
	heading = wrapf(heading - s.x * TURN * 0.8 * dt, -PI, PI)
	var way := Vector3(sin(heading), 0, cos(heading))
	m.vel = m.vel.move_toward(way * (3.0 - s.y * 6.0) + Vector3(0, -DIVE, 0), dt * 90.0)
	m.fall_from = m.pos.y
	h.facing = heading
	_look(dt, 62.0)
	if h.skel:
		_lean(h, 2.3, 0.0, dt)
	if is_instance_valid(_fx):
		for q in [["L", 1.0], ["R", -1.0]]:
			(_fx.get_node(q[0]) as Node3D).rotation.z = lerpf((_fx.get_node(q[0]) as Node3D).rotation.z, q[1] * -1.35, clampf(dt * 9.0, 0, 1))
	if m.pos.y < float(d.under) + 9.0: # nothing below him but the clouds
		_unfold(m)


func _unfold(m: SliceMover) -> void:
	folded = false
	m.diving = false
	_rise = 5.0
	_pace = FAST + 4.0


func _struck_down() -> void:
	var p := lv.hero.position
	folded = false
	lv.hero.mover.diving = false
	if _from - p.y < 6.0:
		return
	lv.ground_impact(p, 1.2)
	SliceBits.of(lv).wave(p + Vector3(0, 0.15, 0), 6.0, Color(2.4, 1.7, 0.6), 0.6, true, 1.4)
	lv.kick(0.5, "finish")
	_flare = 0.6
	lv.gifts.storm(lv.hero, 6.5, 70.0)
	dived.emit(p)


## From outside: the dive has met something in the air (a head). He is thrown up again, wings open.
## from: the middle of what he struck; he flies off away from it, never against its wall.
func bounce(up := 9.0, from := Vector3.INF) -> void:
	if from != Vector3.INF:
		var out := (lv.hero.position - from) * Vector3(1, 0, 1)
		if out.length() > 0.3:
			heading = atan2(out.x, out.z)
	_unfold(lv.hero.mover)
	_rise = up
	lv.hitstop(0.16)
	lv.kick(0.6, "finish")


func height_fallen() -> float:
	return _from - lv.hero.position.y if folded else 0.0


## The picture comes after him without haste, and while he circles in warm air it stays as it is.
func _look(dt: float, tilt: float) -> void:
	_view.at = [lv.hero.position.x, lv.hero.position.z]
	var off := rad_to_deg(angle_difference(deg_to_rad(float(_view.yaw)), heading))
	var want := 0.0 if absf(off) < 6.0 or not folded and warm(lv.hero.position) > 0.0 else clampf(off * 2.2, -CALM.x, CALM.x)
	_turns = move_toward(_turns, want, dt * 110.0)
	_view.yaw = float(_view.yaw) + _turns * dt
	var by := clampf((tilt - float(_view.tilt)) * 3.0, -CALM.y, CALM.y)
	_view.tilt = float(_view.tilt) + by * dt


func _catch(dt: float) -> void:
	if _caught <= 0.0:
		lv.hud.fade_to(1.0, 0.35)
	_caught += dt
	lv.hero.mover.vel = Vector3.ZERO
	if _caught > 0.45:
		_caught = 0.0
		_close()
		if home != Vector3.INF:
			_put(home)
		lv.audio.play("swing2", -4.0)
		lv.hud.fade_to(0.0, 0.5)


func _shed() -> void:
	if is_instance_valid(_fx):
		_fx.queue_free()
		_fx = null
