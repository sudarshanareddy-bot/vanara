class_name SliceRiverBoat
extends SliceExtra
## The grandmother's boat on the river (river_way.gd). The current carries it, the wind in its sail drives it: along the
## river it runs, from the side it leans over to the other bank. Angada walks about on deck and is carried along; from
## the bow his wind reaches what lies ahead, from behind the mast it fills the sail. Nothing here can be lost: rocks and
## banks only stop it for a moment, and whoever falls in is fished out.
##   s: where it lies at first. l: and how far to the right of the middle. ends: where it lands, end_l.
##   sets_out: [facts] from which on it casts off once he is aboard. rocks: [[s, l, radius], ...]
##   berths: [{"s", "l"}]: a slow boat that comes there lies still beside it, until wind fills the sail again.
##   fast: [[from, to, speed]]: rapids. oars_at: s of the gate where he calls the others to the oars. oars_by: its wheel.
##   call: lines said then. speaks: id of a wind_speaks that goes along with the boat.

const DRIVE := 3.1 ## what a full sail gives, metres a second each second
const DRAG := 0.40
const SIDE := 2.4
const SOLES := SliceRiverHull.DECK

var free := false ## has cast off
var rowing := false
var s := 0.0
var l := 0.0
var v := 0.0 ## down the river
var u := 0.0 ## to the right
var turning := 0.0
var berth := -1
var aboard := false
var hull: SliceRiverHull
var folk: SliceBoatFolk
var gates: Array[SliceRiverGate] = []
var _way: SliceRiverWay
var _box: SliceWorld.Box
var held: Array = [] ## her deck and mast: solid, and carried by the water
var _mast: SliceWorld.Box
var _view := {}
var _full := 0.0
var _takes := false
var _wet := 0.0
var _hoist := -1.0
var _roll := 0.0
var _tilt := 0.0
var _off_berth := 0.0
var _asked := 0.0
var _call := 0.0
var _late := false
var _speech: Array = []
var _speech_t := 0.0
var _wash := 0.0
var _over := {} ## enemies on their way over the rail
var _put := false


static func of(level: SliceLevel) -> SliceRiverBoat:
	for x in level.extras:
		if x is SliceRiverBoat:
			return x
	return null


func first() -> Dictionary:
	return {"s": 20.0, "l": 0.0, "ends": 0.0, "end_l": 0.0, "sets_out": [], "rocks": [], "berths": [], "fast": [], "oars_at": 0.0, "oars_by": "", "call": [], "speaks": "", "moored": []}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x, z).distance_to(Vector2(SliceRiverWay.of(lv.plan).at(d.s, d.l).x, SliceRiverWay.of(lv.plan).at(d.s, d.l).z)) < 10.0


func begin() -> void:
	_way = SliceRiverWay.of(lv.plan)
	hull = SliceRiverHull.new()
	add_child(hull)
	_moor()
	s = d.s
	l = d.l
	if d.ends <= 0.0:
		d.ends = _way.long() - 20.0
	set_meta("hangs", true) # it lies on the water, not on the ground
	folk = SliceBoatFolk.new(self)
	_box = lv.world.add_box(Vector2.ZERO, Vector2(SliceRiverHull.WIDE, SliceRiverHull.LONG - 0.6), 0.0, SliceWorld.WATER - 1.0, SliceWorld.WATER + SOLES)
	_mast = lv.world.add_box(Vector2.ZERO, Vector2(0.17, 0.17), 0.0, SliceWorld.WATER, SliceWorld.WATER + SOLES + SliceRiverHull.HIGH)
	held.append_array([_box, _mast])
	_view = SlicePlan.filled(SlicePlan.filled({"look": "behind", "shows": 23.0, "tilt": 14.5, "high": 4.4, "climb": true, "secs": 1.6, "half": [6.0, 11.0]}, SliceViews.LOOKS.behind), SliceViews.FIRST)
	lv.views.list.append(_view)
	for x in lv.extras:
		if x is SliceRiverGate:
			gates.append(x)
	_stand()


func sign_at() -> Vector3:
	return position + Vector3(0, SOLES + 2.6, 0)


# ------------------------------------------------------------------ what is where
func on_deck(p: Vector3, more := 0.0) -> bool:
	var q := to_local(p)
	return absf(q.z) < SliceRiverHull.LONG + more and absf(q.x) < SliceRiverHull.wide(clampf(q.z, -7.0, 7.0)) + more and q.y > SOLES - 0.5 and q.y < SOLES + 6.0


func _mast_at() -> Vector3:
	return to_global(SliceRiverHull.MAST)


## Does a wind of his blow into the sail just now, from either side?
func sail_takes() -> bool:
	return _takes


## The push on the sail. Only what blows at it from his side of the mast counts, not what he sends away from it.
func _sail_wind() -> Vector3:
	var w := SliceWind.of(lv)
	_takes = false
	if w == null or not free:
		return Vector3.ZERO
	var m := _mast_at()
	var a := w.from
	var way := w.dir
	if w.steady < 0.1:
		if w._pulse.is_empty():
			return Vector3.ZERO
		a = w._pulse.from
		way = w._pulse.dir
	var to := (m - a) * Vector3(1, 0, 1)
	if to.dot(way) < 0.1 or to.length() > 12.0 or rad_to_deg(to.angle_to(way)) > (68.0 if to.length() < 5.0 else 40.0):
		return Vector3.ZERO
	_takes = true # so near to it the cloth catches all he sends past, or steering would be a matter of luck
	return way * (w.steady if w.steady >= 0.1 else 1.0)


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	var h := lv.hero
	if not lv.story._cast.has("boatwoman"):
		lv.story._cast["boatwoman"] = {"fig": folk.lady, "spot": -1, "called": false, "at": folk.lady.global_position}
	lv.story._cast["boatwoman"].at = folk.lady.global_position
	if _put:
		_put = false
		_lift_aboard()
	aboard = on_deck(h.position) and h.mover.state in ["ground", "air", "hoist"]
	if not free and aboard and h.mover.grounded() and lv.story.holds(d.sets_out) and s < d.ends - 1.0:
		free = true
		lv.audio.play_at("swing2", position, -4.0, 0.5)
	var before := global_transform
	_sail(dt)
	_stand()
	_carry(before, dt)
	_rescue(dt)
	_look(dt)
	_oars(dt)
	_talk(dt)
	folk.tick(dt, rowing and v > -0.3 and free, danger())
	if d.speaks != "":
		for x in lv.extras:
			if x.id == d.speaks and not x.on:
				x.d.at = [position.x, position.z]
	_spray(dt)


func danger() -> bool:
	return lv.demons.any(func(e): return is_instance_valid(e) and not e.dead and e.state != "dormant" and e.position.distance_to(position) < 19.0 and not e.unaware())


## How far to the sides the boat has room at s.
func _room(at: float) -> float:
	var r := minf(_way.half(at - 5.0), minf(_way.half(at), _way.half(at + 5.0))) - SliceRiverHull.WIDE - 0.9
	for g in gates: # the river draws together before a weir and carries the boat to its gap
		r = minf(r, lerpf(maxf(float(g.d.gap) - SliceRiverHull.WIDE - 0.5, 0.4), r, smoothstep(9.5, 24.0, absf(float(g.d.s) - at))))
	return maxf(r, 0.3)


func _current() -> float:
	var c := 1.1
	for q in d.fast:
		c = lerpf(c, float(q[2]), smoothstep(float(q[0]) - 8.0, float(q[0]) + 4.0, s) * (1.0 - smoothstep(float(q[1]) - 6.0, float(q[1]) + 6.0, s)))
	for g in gates:
		if g.d.eddy > 0.0:
			var gap: float = float(g.d.s) - (s + SliceRiverHull.LONG)
			if s - SliceRiverHull.LONG < float(g.d.s):
				c = lerpf(c, -float(g.d.back), smoothstep(float(g.d.eddy) + 1.5, float(g.d.eddy) - 1.0, gap) * smoothstep(-6.0, -1.0, gap))
	return c * smoothstep(0.0, 12.0, d.ends - s) if s > d.ends - 14.0 else c


func _sail(dt: float) -> void:
	var by := _sail_wind()
	var a := _way.ahead(s)
	var r := _way.right(s)
	var along := by.dot(a)
	var across := by.dot(r)
	_full = move_toward(_full, clampf(absf(along) * 0.8 + absf(across) * 0.55, 0.0, 1.0) if _takes else clampf(v * 0.02, 0.0, 0.12), dt * 2.2)
	hull.sail.set_shader_parameter("full", _full * (1.0 if along > -0.2 else -1.0))
	hull.sail.set_shader_parameter("flap", 0.25 + 0.75 * (1.0 - _full) * (0.4 if by == Vector3.ZERO else 1.0))
	# the yard turns until the cloth stands across the wind
	var want := 0.0
	if _takes:
		var q := global_transform.basis.orthonormalized().inverse() * by.normalized()
		want = clampf(atan2(q.x, absf(q.z)) * (1.0 if q.z > 0.0 else -1.0), -0.85, 0.85)
	hull.yard.rotation.y = lerp_angle(hull.yard.rotation.y, want, clampf(dt * 3.0, 0.0, 1.0))
	if not free:
		return
	_off_berth = maxf(0.0, _off_berth - dt)
	if berth >= 0:
		v = move_toward(v, 0.0, dt * 4.0)
		var b: Dictionary = d.berths[berth]
		s = lerpf(s, b.s, clampf(dt * 1.6, 0.0, 1.0))
		l = lerpf(l, b.l, clampf(dt * 1.6, 0.0, 1.0))
		u = 0.0
		if aboard and _takes:
			berth = -1
			_off_berth = 3.5
			u = -signf(b.l) * 0.8
		else:
			return
	v += along * DRIVE * dt
	u += across * SIDE * dt
	u -= u * 0.85 * dt
	var cur := _current()
	if not aboard: # they wait for him
		cur = 0.0
		v = move_toward(v, 0.0, dt * 2.0)
	elif rowing:
		cur = maxf(cur, 0.0) + 2.3
	v += (cur - v) * DRAG * (1.6 if cur < 0.0 else 1.0) * dt
	v = clampf(v, -2.5, 9.5)
	s += v * dt
	l += u * dt
	var room := _room(s)
	if absf(l) > room:
		if absf(u) > 1.2 and signf(u) == signf(l):
			_bump(0.12)
		u = move_toward(u, 0.0, dt * 6.0)
		l = move_toward(l, signf(l) * room, dt * (2.0 + absf(v) * 0.7))
	_at_gates()
	_at_rocks()
	for i in d.berths.size():
		var b: Dictionary = d.berths[i]
		if _off_berth <= 0.0 and absf(s - float(b.s)) < 5.5 and absf(l - float(b.l)) < 1.0 and v < 5.0:
			berth = i
			lv.audio.play_at("step", position, -2.0, 0.5)
	if s >= d.ends:
		s = d.ends
		v = 0.0
		l = move_toward(l, d.end_l, dt * 1.2)
		if absf(l - float(d.end_l)) < 0.1:
			free = false
			rowing = false
			finish()
	elif s > d.ends - 16.0:
		l = move_toward(l, d.end_l, dt * 1.0)
	s = maxf(s, float(d.s) - 6.0)


func _at_gates() -> void:
	for g in gates:
		var bow: float = s + SliceRiverHull.LONG - 0.3
		var at: float = g.d.s
		g.load = bow > at + 0.5 and s - SliceRiverHull.LONG < at + 0.4
		if g.load and bow > at + 0.5:
			if s - 1.0 > at and not g.on:
				g.finish()
			continue
		if bow > at - 0.5 and bow <= at + 0.5 and not g.open():
			if v > 1.6:
				_bump(clampf(v * 0.07, 0.1, 0.45))
				lv.audio.play_at("slam", g.global_position, -6.0, 0.8)
				v = -0.35 * v
			else:
				v = minf(v, 0.0)
			s = at - 0.5 - SliceRiverHull.LONG + 0.3


func _at_rocks() -> void:
	for q in d.rocks:
		if absf(float(q[0]) - s) > 16.0:
			continue
		var rock := _way.at(q[0], q[1])
		for z in [7.0, 3.6, 0.0, -3.6, -6.8]:
			var mine: float = 0.9 if z == 7.0 else 2.1 if z == -6.8 else 2.65
			var p := to_global(Vector3(0, 0, z))
			var off := (p - rock) * Vector3(1, 0, 1)
			var deep: float = float(q[2]) + mine - off.length()
			if deep <= 0.0:
				continue
			var n := off.normalized()
			var side := n.dot(_way.right(s))
			if absf(side) < 0.4: # it slides off, it never hangs there
				side = 0.4 if side >= 0.0 else -0.4
				if absf(l + side * 8.0) > _way.half(s) - 3.0:
					side = -side
			var front := n.dot(_way.ahead(s))
			if front < -0.35 and v > 0.8:
				if v > 1.8:
					_bump(clampf(v * 0.08, 0.15, 0.5))
					lv.audio.play_at("slam", rock, -4.0, 0.7)
				v = -0.3 * v
			s += front * deep * 0.5
			l += side * deep * 0.6
			u = maxf(absf(u), 1.0) * signf(side)


func _bump(hard: float) -> void:
	lv.kick(hard)
	_roll += hard * (0.5 if randf() < 0.5 else -0.5)
	folk.startle()


## Puts boat and boxes where s and l say.
func _stand() -> void:
	var dt := get_process_delta_time()
	var yaw := _way.yaw(s) - (atan2(u, maxf(absf(v), 2.2)) * 0.55 if free else 0.0)
	var was := rotation.y
	rotation.y = yaw if not is_inside_tree() or lv.elapsed < 0.5 else lerp_angle(was, yaw, clampf(dt * 1.8, 0.0, 1.0))
	turning = lerpf(turning, clampf(wrapf(rotation.y - was, -PI, PI) / maxf(dt, 0.001), -1.0, 1.0), 0.08)
	var p := _way.at(s, l, SliceWorld.WATER)
	position = p
	_roll = lerpf(_roll, u * 0.035 + turning * v * 0.05, clampf(dt * 2.5, 0.0, 1.0))
	_tilt = lerpf(_tilt, -v * 0.0035 - (0.012 if _takes else 0.0), clampf(dt * 2.0, 0.0, 1.0))
	for b in [_box, _mast]:
		var at := position if b == _box else _mast_at()
		b.c = Vector2(at.x, at.z)
		b.yaw = rotation.y
		lv.world.moved(b)
	folk.stand()


## Whoever stands on deck goes where the boat goes, and stays inside its rail as long as he walks.
func _carry(before: Transform3D, dt: float) -> void:
	var h := lv.hero
	var back := before.affine_inverse()
	var turn := wrapf(rotation.y - before.basis.get_euler().y, -PI, PI)
	if aboard and _hoist < 0.0:
		var to: Vector3 = global_transform * (back * h.position)
		if h.mover.grounded():
			to = to_global(_inside(to_local(to), 0.42))
		_move(h, to - h.position)
		h.facing += turn
	for e in lv.demons:
		if not is_instance_valid(e) or e.dead:
			continue
		if _over.has(e):
			_fall(e, dt)
		elif on_deck(e.position) and e.state != "leap" and e.position.y < SliceWorld.WATER + SOLES + 0.6:
			var q := to_local(global_transform * (back * e.position))
			var in_ := _inside(q, e.radius)
			var w := SliceWind.of(lv)
			var push := w.at(e.position, e.radius) if w else Vector3.ZERO
			if push.length() > 0.4 and q.distance_to(in_) > 0.02 and not e.heavy() or e._slide.length() > 3.0 and q.distance_to(in_) > 0.15:
				var out := (to_global(q) - to_global(in_)) * Vector3(1, 0, 1)
				_over[e] = {"v": out.normalized() * 3.0 + push * 1.5 + Vector3.UP * 3.4}
				continue
			var to := to_global(in_)
			e.position = Vector3(to.x, e.position.y, to.z)


func _move(h: SliceHero, by: Vector3) -> void:
	by.y = 0.0
	h.mover.pos += by
	h.position += by
	h._shown += by # else he counts as put down anew, and could never leap


## The nearest place on deck where somebody of that girth can stand. The benches belong to those who row.
func _inside(q: Vector3, r: float) -> Vector3:
	q.z = clampf(q.z, -3.55, 7.0 - r)
	var side := SliceRiverHull.wide(q.z) - 0.12 - r
	if q.z < 3.1:
		side = minf(side, 1.72 - r)
	q.x = clampf(q.x, -side, side)
	return q


func _fall(e: SliceDemon, dt: float) -> void:
	var f: Dictionary = _over[e]
	f.v.y -= 11.0 * dt
	e.position += f.v * dt
	if e.position.y < SliceWorld.WATER - 0.4:
		_over.erase(e)
		e.position.y = SliceWorld.WATER - 0.3
		e._drown()


# ------------------------------------------------------------------ he fell in
func _rescue(dt: float) -> void:
	var h := lv.hero
	if _hoist >= 0.0:
		_hoist += dt
		if _hoist > 0.32:
			_hoist = -1.0
			_lift_aboard()
			lv.hud.fade_to(0.0, 0.4)
		return
	if s >= d.ends - 0.5 and not free or not free and not lv.story.holds(d.sets_out):
		return
	_wet = _wet + dt if h.mover.state == "swim" else 0.0
	if _wet > (1.3 if h.position.distance_to(position) < 16.0 else 5.0) and not h.dead:
		_wet = 0.0
		_hoist = 0.0
		lv.hud.fade_to(1.0, 0.28)


## Back on deck, behind the mast.
func _lift_aboard() -> void:
	var h := lv.hero
	var p := to_global(Vector3(0.0, SOLES + 0.05, -1.2))
	h.position = p
	h.mover.place(p)
	h._shown = p
	h.facing = rotation.y
	lv.checkpoint = p
	aboard = true
	lv.snap_camera()


# ------------------------------------------------------------------ the picture
## Low behind the boat, and it turns with the river. The keys turn along, a little every frame.
func _look(_dt: float) -> void:
	var views := lv.views
	_view.at = [position.x, position.z]
	_view.yaw = rad_to_deg(rotation.y)
	_view.half = [6.0, 11.0] if aboard else [0.0, 0.0]
	var mine: bool = is_same(views.now, _view)
	if mine and views._k > 0.6:
		var aim := wrapf(rotation.y - PI / 4.0, -PI, PI)
		if absf(wrapf(views.turn - aim, -PI, PI)) < 0.25:
			views.turn = aim
			views._want = aim
	var before := mine and to_local(lv.hero.position).z < SliceRiverHull.MAST.z + 0.3
	var thin: float = hull.sail.get_shader_parameter("thin") if hull.sail.get_shader_parameter("thin") != null else 0.0
	hull.sail.set_shader_parameter("thin", move_toward(thin, 0.42 if before else 0.12 if mine else 0.0, 0.02))


# ------------------------------------------------------------------ the last narrows
func _oars(dt: float) -> void:
	if rowing or d.oars_at <= 0.0 or s + SliceRiverHull.LONG < float(d.oars_at) - 22.0 or not free or danger():
		return
	for x in lv.extras: # first he sees for himself that one wind is not enough
		if x.id == d.oars_by and x.turn > 0.5:
			_asked += dt
	if _asked < 1.6:
		return
	if aboard:
		lv.tip = "Hold [s_interact]  Call them to the oars"
	if aboard and Input.is_action_pressed("s_interact") and lv.hero.input_enabled:
		_call += dt
		lv.hud.hold(_call / 0.7)
		if _call >= 0.7:
			lv.hud.hold(0.0)
			rowing = true
			say(d.call)
	elif _call > 0.0:
		_call = 0.0
		lv.hud.hold(0.0)


func say(lines: Array) -> void:
	_speech.append_array(lines)


func _talk(dt: float) -> void:
	_speech_t -= dt
	if _speech.is_empty() or _speech_t > 0.0:
		return
	var q: Array = _speech.pop_front()
	_speech_t = float(q[2]) + 0.3
	lv.hud.say("Angada" if q[0] == "angada" else "Boatwoman", q[1], q[2], lv.hero if q[0] == "angada" else folk.lady)


## The boats of the other tribes, already here: sails slack, oars laid in. "moored": [[s, l, 1 or -1: which way the bow looks]]
func _moor() -> void:
	for i in d.moored.size():
		var q: Array = d.moored[i]
		var o := SliceRiverHull.new()
		o.top_level = true
		add_child(o)
		o.global_position = _way.at(q[0], q[1], SliceWorld.WATER)
		o.rotation.y = _way.yaw(q[0]) + (0.0 if q[2] > 0 else PI)
		o.sail.set_shader_parameter("full", 0.0)
		o.sail.set_shader_parameter("whole", 1.0)
		o.sail.set_shader_parameter("dye", [Vector3(0.55, 0.16, 0.07), Vector3(0.10, 0.26, 0.34)][i % 2])
		o.sail.set_shader_parameter("flap", 0.15)
		for oar in o.oars:
			var side: float = oar.get_meta("side")
			oar.rotation = Vector3(0, side * 1.52, side * 0.13)
		o.set_meta("hangs", true)
		held.append(lv.world.add_box(Vector2(o.global_position.x, o.global_position.z), Vector2(SliceRiverHull.WIDE, SliceRiverHull.LONG - 0.6), o.rotation.y, SliceWorld.WATER - 1.0, SliceWorld.WATER + SOLES))


# ------------------------------------------------------------------ water round the hull
func _spray(dt: float) -> void:
	hull.position.y = 0.045 * sin(lv.elapsed * 1.3)
	hull.rotation = Vector3(_tilt + 0.008 * sin(lv.elapsed * 0.9), 0, _roll + 0.012 * sin(lv.elapsed * 1.1))
	var fast := clampf((absf(v) - 1.2) / 6.0, 0.0, 1.0)
	if fast <= 0.0:
		return
	_wash -= dt
	if _wash > 0.0:
		return
	_wash = 0.045
	var white: Array[Color] = [Color(0.90, 0.96, 0.97, 0.9), Color(0.78, 0.90, 0.92, 0.8)]
	var a := global_transform.basis.z
	var r := global_transform.basis.x
	for side in [1.0, -1.0]:
		var p := to_global(Vector3(side * 0.7, 0.10, 7.3))
		SliceBits.of(lv).throw("drop", int(2 + 5 * fast), p, {"dir": r * side * 1.1 + Vector3.UP * (0.4 + 0.5 * fast) + a * 0.25, "spread": 20.0, "speed": [1.2 + fast, 2.4 + 3.0 * fast], "round": 0.3, "fall": 10.0, "life": [0.35, 0.8], "size": [0.04, 0.11], "colours": white})
		var q := to_global(Vector3(side * randf_range(1.6, 2.9), 0.05, randf_range(-7.0, 4.5)))
		SliceBits.of(lv).throw("puff", 1, q, {"dir": r * side, "spread": 10.0, "speed": [0.3, 0.9], "round": 0.3, "fall": 0.0, "drag": 0.8, "life": [0.9, 1.8], "size": [0.16, 0.30 + 0.25 * fast], "colours": white})
	if randf() < 0.35:
		SliceBits.of(lv).ripple(to_global(Vector3(randf_range(-1.0, 1.0), 0.04, -8.8)), 2.0 + 2.0 * fast, 1.8)


# ------------------------------------------------------------------ after a fall, and in the save
func again() -> void:
	_over.clear()
	if free or s > float(d.s) + 5.0:
		v = 0.0
		u = 0.0
		_put = s < d.ends - 0.5


func memory() -> Dictionary:
	return {"on": on, "s": s, "l": l, "free": free, "rowing": rowing}


func recall(m: Dictionary) -> void:
	super(m)
	s = m.get("s", s)
	l = m.get("l", l)
	free = m.get("free", false)
	rowing = m.get("rowing", false)
	_put = free
	_stand()
