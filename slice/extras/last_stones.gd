extends "res://slice/extras/long_road.gd"
## The last twenty steps of the bridge (The Far Shore): Nala lays stone after stone under fire, and Angada stands before him.
## Arrows fly at Nala: a parry beside him sends them back. Rakshasas swim round and climb the stones; while one of them is
## near Nala, or an arrow has just struck beside him, he cannot work. Lakshmana stands behind them and shoots.
##   besides long_road's "x", "from", "to", "half", "top", "when": "each" seconds of work a row; "archers" [[x, z], ...] on the beach;
##   "waves" [[row, [kinds]], ...] who climbs out of the sea once that many rows lie. Done when all lie and the swimmers are beaten.

const GUARDED := 4.4

var nala: SliceVanara
var prince: SliceVanara ## Lakshmana
var _work := 0.0
var _ducks := 0.0
var _begun := false
var _bows: Array = []
var _swim: Array = []
var _sent := 0
var _arrow_in := 3.0
var _shot_in := 4.0
var _draw := -1.0
var _aim_at: SliceDemon
var _why := ""


func first() -> Dictionary:
	return super().merged({"each": 6.0, "archers": [], "waves": [], "alone": true, "ready": 0, "arrows": 3.6}, true)


func _front() -> float:
	return d.from + _next * ROW


func sign_at() -> Vector3:
	return nala.position + Vector3(0, 2.3, 0) if is_instance_valid(nala) else Vector3(d.x, _top + 1.5, d.from - 4.0)


func offers() -> String:
	return "guard Nala" if _begun and not on else ""


func _person(who: String, at: Vector3) -> SliceVanara:
	var p: Dictionary = SliceStory.read("people")[who]
	var v := SliceVanara.new()
	v.set_meta("who", who)
	lv.add_child(v)
	v.setup(p.look, Color(p.get("tint", "ffffff")))
	v.position = at
	return v


func _alive(some: Array) -> Array:
	return some.filter(func(x): return is_instance_valid(x) and not x.dead)


func _begin() -> void:
	_begun = true
	nala = _person("nala", Vector3(d.x - 0.9, _top, _front() - 1.3))
	prince = _person("lakshmana", Vector3(d.x + 2.0, _top, _front() - 5.0))
	prince.set_meta("bow", true)
	for p in d.archers:
		_bows.append(_foe("archer", Vector3(p[0], 0, p[1]), false))
	lv.audio.play("wardrum", -6.0)


func _foe(kind: String, at: Vector3, climbs: bool) -> SliceDemon:
	var one := lv._spawn(SlicePlan.rakshasa(kind), at, id)
	if climbs:
		one.position = Vector3(at.x, _top, at.z)
		one.home = one.position
		SliceFx.splash(lv, Vector3(at.x, SliceWorld.WATER, at.z), 2.6)
		lv.audio.play_at("slam", at, -9.0, 1.3)
	one.known = lv.hero.position
	one.rouse(false)
	return one


func tick(dt: float) -> void:
	_fly(dt)
	if on or not lv.story.holds(d.when):
		return
	var h := lv.hero
	if not _begun:
		if h.position.z > d.from - 9.0:
			_begin()
		return
	_swim = _alive(_swim)
	_bows = _alive(_bows)
	while _sent < d.waves.size() and _next >= int(d.waves[_sent][0]):
		var line: Array = d.waves[_sent][1]
		_sent += 1
		lv.hud.toast("They are climbing up the stones! Keep them away from Nala")
		for i in line.size():
			_swim.append(_foe(line[i], Vector3(d.x + (d.half - 0.7) * (1.0 if i % 2 else -1.0), 0, _front() - 3.0 - 2.4 * int(i / 2.0) - i % 2), true))
	for f: SliceDemon in _swim: # nobody goes back to stand guard on the bridge
		if f.position.y < _top - 1.4 and f.state != "launched": # struck off the bridge: the sea keeps him
			SliceFx.splash(lv, Vector3(f.position.x, SliceWorld.WATER, f.position.z), 2.6)
			f.take_hit(99999.0, h.position)
		elif f.state == "guard":
			f.known = h.position
			f.rouse(false)
	_nala(dt)
	_volley(dt)
	_lakshmana(dt)
	if lv.guide:
		lv.guide.steps(["Stand beside Nala. Parry the arrows: they fly back  [s_parry]", "Strike down who climbs up the stones: Nala cannot work near them"], 1 if _why == "foe" else 0)
	lv.hud.objective("Guard Nala until the bridge is finished    %d of %d rows" % [mini(_next, _rows), _rows])
	if _next >= _rows and _air.is_empty() and _swim.is_empty():
		_leave()
		finish()


func _nala(dt: float) -> void:
	_ducks = maxf(0.0, _ducks - dt)
	var goal := minf(_front(), d.to) - 1.3
	var off := goal - nala.position.z
	if absf(off) > 0.05:
		nala.position.z += clampf(off, -2.2 * dt, 2.2 * dt)
	nala.position.y = _top
	nala.rotation.y = lerp_angle(nala.rotation.y, 0.0, clampf(dt * 5.0, 0, 1))
	_why = ""
	if _swim.any(func(f): return f.position.distance_to(nala.position) < GUARDED):
		_why = "foe"
	elif _ducks > 0.0:
		_why = "arrow"
	if _why != "":
		nala.play_clip("Crouch_Idle" if nala.anim.has_animation("Crouch_Idle") else "Idle", 0.2)
		return
	nala.play_clip("Walk" if absf(off) > 0.3 else "Point" if _work > d.each * 0.75 else "Idle", 0.3)
	if _next < _rows and lv.hero.position.distance_to(nala.position) < 24.0:
		_work += dt
		if _work >= d.each:
			_work = 0.0
			_air.append([_next, 0.0])
			_next += 1


func _volley(dt: float) -> void:
	_arrow_in -= dt
	if _arrow_in > 0.0 or _bows.is_empty() or _next >= _rows:
		return
	_arrow_in = float(d.arrows) * randf_range(0.8, 1.2)
	var b: SliceDemon = _bows[randi() % _bows.size()]
	lv.loose_arrow(b.position + Vector3(0, 1.5, 0), nala.position + Vector3(0, 1.0, 0), 7.0)
	var bolt: Dictionary = lv.bolts[-1]
	var secs := b.position.distance_to(nala.position) / float(bolt.speed)
	get_tree().create_timer(secs, false).timeout.connect(func() -> void:
		if not on and lv.bolts.has(bolt) and not bolt.has("back") and is_instance_valid(nala) and (bolt.node as Node3D).global_position.distance_to(nala.position) < 3.0:
			_ducks = 2.4 # it strikes the stone beside him: he takes cover
			SliceFx.burst(lv, nala.position + Vector3(0.4, 0.3, 0.4), "dust", Vector3.UP, 0.6)
			lv.hud.say("Nala", ["I need them to stop shooting at me!", "That was close!", "I can't work like this!"][randi() % 3], 2.0, nala))


## He misses nobody. One shot every few seconds, so that the fight stays Angada's.
func _lakshmana(dt: float) -> void:
	prince.position.z = move_toward(prince.position.z, minf(_front(), d.to) - 5.0, dt * 1.6)
	prince.position.y = _top
	_shot_in -= dt
	if _draw >= 0.0:
		_draw += dt
		if not is_instance_valid(_aim_at) or _aim_at.dead:
			_draw = -1.0
			return
		var to: Vector3 = _aim_at.position - prince.position
		prince.rotation.y = lerp_angle(prince.rotation.y, atan2(to.x, to.z), clampf(dt * 9.0, 0, 1))
		if _draw > 0.9:
			_draw = -1.0
			_shot_in = 7.0
			var from := prince.position + Vector3(0, 1.5, 0) + to.normalized() * 0.7
			lv.loose_arrow(from, _aim_at.position + Vector3(0, 1.0, 0), 9.0)
			lv.bolts[-1].back = true
			lv.audio.play_at("bolt", prince.position, -8.0, 1.2)
		return
	prince.play_clip("Idle", 0.35)
	if _shot_in <= 0.0:
		var some: Array = _swim + _bows
		if some.is_empty():
			return
		_aim_at = some[0]
		_draw = 0.0
		prince.play_clip("Bow_Draw", 0.2)


## The stones in the air, as in long_road.gd.
func _fly(dt: float) -> void:
	for a in _air.duplicate():
		a[1] += dt
		var done := true
		for i in ACROSS:
			var k := clampf((a[1] - 0.09 * i) / FLIGHT, 0.0, 1.0)
			var j: int = a[0] * ACROSS + i
			var to := _home[j]
			var p := _from[j].lerp(to.origin, k)
			p.y = lerpf(_from[j].y, to.origin.y, k * k) + 1.6 * sin(k * PI)
			_mm.set_instance_transform(j, Transform3D(Basis(Vector3.BACK, (1.0 - k) * (2.4 if i < 2 else -2.4)) * to.basis if k > 0.0 else Basis.from_scale(Vector3.ONE * 0.001), p))
			done = done and k >= 1.0
		if done:
			_air.erase(a)
			_land(a[0])
			SliceFx.splash(lv, Vector3(d.x + (d.half + 0.6) * (1.0 if a[0] % 2 else -1.0), SliceWorld.WATER, _home[a[0] * ACROSS].origin.z), 2.0)
			lv.audio.play_at("slam", _home[a[0] * ACROSS].origin, -9.0, randf_range(0.8, 1.1))


func _leave() -> void:
	for v in [nala, prince]:
		if is_instance_valid(v):
			v.queue_free()
	nala = null
	prince = null
	for f in _bows: # the archers draw back to their camp; the fight on the sand begins
		if is_instance_valid(f) and not f.dead:
			lv.demons.erase(f)
			f.queue_free()
	_bows.clear()


## He fell: what is laid stays laid, and those who climbed out are sent back into the sea.
func again() -> void:
	super()
	if on:
		return
	for f in _swim:
		if is_instance_valid(f) and not f.dead:
			lv.demons.erase(f)
			f.queue_free()
	_swim.clear()
	_leave()
	_begun = false
	_draw = -1.0
	_sent = maxi(0, _sent - 1)


func solved() -> void:
	super()
	_air.clear()
	_leave()


func recall(m: Dictionary) -> void:
	super(m)
	again()
