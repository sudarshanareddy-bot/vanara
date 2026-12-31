extends RefCounted
## A robot that fights in one of the three ways (slice/styles) with the real buttons only: play() every frame, rest() at the end.
## Used by styles_tests.gd (a camp) and walk_tests.gd (a whole level, way=dhanvin).

var lv: SliceLevel
var h: SliceHero
var back := Vector3.ZERO ## when he gives ground he keeps near this place
var _busy := {} ## button -> frames it is still held


func _for(a: String, frames: int) -> void:
	if not _busy.has(a):
		_hold(a, true)
		_busy[a] = frames


func _walk(to: Vector3) -> void:
	var r: float = to.normalized().dot(lv.views.right())
	var u: float = to.normalized().dot(lv.views.ahead())
	_hold("s_right", r > 0.38)
	_hold("s_left", r < -0.38)
	_hold("s_up", u > 0.38)
	_hold("s_down", u < -0.38)


## A plain player: sees the flash late, keeps to one way of fighting, decides four times a second.
func play(way: String, step: int) -> void:
	for a in _busy.keys():
		_busy[a] -= 1
		if _busy[a] <= 0:
			_hold(a, false)
			_busy.erase(a)
	if way == "dhanvin" and h.charge >= 1.0 and _busy.get("s_heavy", 0) > 8: # he sees it shine and lets go
		_busy.s_heavy = 8
	var foe: SliceDemon = null
	var threat: SliceDemon = null
	for e in lv.demons:
		if not is_instance_valid(e) or e.dead or not e.visible or e.process_mode == Node.PROCESS_MODE_DISABLED:
			continue
		if foe == null or e.position.distance_to(h.position) < foe.position.distance_to(h.position):
			foe = e
		if e.state == "windup" and e.position.distance_to(h.position) < 4.0 and e._windup() - e.st_t < 0.2:
			threat = e
	if foe == null:
		return
	var to := (foe.position - h.position) * Vector3(1, 0, 1)
	if threat and step % 2 == 0:
		_for("s_parry" if way == "veera" else "s_dodge", 4)
	if h._stunned():
		_for("s_interact", 3)
	if step % 15 != 0:
		return
	var away := (-to.normalized() + (back - h.position) * Vector3(1, 0, 1) * 0.12).normalized() # back, but not out of the fight
	match way:
		"veera":
			_walk(to if to.length() > 2.0 else Vector3.ZERO)
			if to.length() < 3.4:
				if h.attacking() and h.move_id in ["g1", "g2"]:
					_for("s_heavy", 70)
				else:
					_for("s_attack", 4)
		"dhanvin":
			_walk(away if to.length() < 5.5 else to if to.length() > 15.0 else Vector3.ZERO)
			if to.length() < 5.0 and h.dodge_cd <= 0.0 and to.length() > 2.4:
				_for("s_dodge", 3)
			elif to.length() < 7.0:
				_for("s_attack", 4)
			elif to.length() < 20.0:
				_walk(Vector3.ZERO)
				_for("s_heavy", 100)
		"bhakta":
			var many := lv.demons.filter(func(e): return is_instance_valid(e) and not e.dead and e.position.distance_to(h.position) < 6.0).size()
			_walk(away if to.length() < 4.0 else to if to.length() > 14.0 else Vector3.ZERO)
			if h.bhakti >= 45.0 and many >= 2:
				_for("s_power", 4)
			elif h.bhakti >= 12.0:
				_for("s_power", 30)
			elif to.length() < 3.0:
				_for("s_attack", 4)


func rest() -> void:
	_busy.clear()
	for a in ["s_attack", "s_heavy", "s_dodge", "s_power", "s_shield", "s_parry", "s_up", "s_down", "s_left", "s_right", "s_interact"]:
		_hold(a, false)


func _hold(a: String, on: bool) -> void:
	if on:
		Input.action_press(a)
	else:
		Input.action_release(a)
