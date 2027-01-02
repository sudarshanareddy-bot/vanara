class_name SlicePowers
extends SliceGifts
## The gods' powers made new. X shows where a power will land and whom it will
## touch, a click lets it go, X again or the right button puts it away. Garuda's
## wings need no aiming. One power at a time.
## So far only the powers playground uses this; the story levels keep the gifts
## as they were (gifts.gd) until each is made new with them.
##
## Of each power there are three parts: _plan_x says where, whom, and whether it
## can be done; _show_x draws that; _cast_x does it.

const REACH := {"surya": 17.0, "indra": 15.0, "vayu": 10.0, "agni": 16.0, "ashvins": 12.0, "varuna": 12.0, "vishvakarma": 11.0, "ocean": 16.0}
const HEIGHTS := [1.2, 2.4, 3.6] ## of a raised stone, in metres
const STONES := 4 ## where the level does not say how far he has grown
const SUN_R := 4.5
const FIRE_R := 2.8
const WIND_ARC := 80.0
const TWIN_SECS := 20.0
const BLIND := 4.0
const TIDE_WIDE := 11.0
const TIDE_HALF := TIDE_WIDE * 0.575 ## how far to each side the water is seen, and takes hold
const SUN_STAYS := 40.0 ## seconds a sun lights a dark place; anywhere else it is gone after the flash

var aim: SliceAim
var spots: SlicePieces ## mirrors, veils, sails and the like that answer to a power
var height := 1 ## which of the three heights the next stone has
var why := "" ## why it cannot be done here
var _click := false ## the button that let it go is still down
var _press := -1.0 ## Agni: how long the click has been held
var _path: Array = [] ## the way the light will go
var _links: Array = [] ## whom the lightning leaps to
var _suns: Array = [] ## {n, t, r}
var _globe := {} ## the small sun he carries
var _globe_t := 0.0
var _balls: Array = [] ## fire in the air
var _ghost: Node3D
var _own: SliceTwinStar
var _twin_goal := Vector3.INF
var _twin_foe: SliceDemon
var _twin_cd := 0.0
var _twin_hits: Array = [] ## {t, who}
var _twin_look := 0.0
var _spared := {} ## foe -> seconds during which he minds Angada, not the twin
var _tide := {}
## A power grows: power -> an extra (slice/extras) that takes over where it wants to. own_plan(h) -> bool: this time it is
## mine (it sets aim.spot, aim.ok, why); own_show(h), own_cast(h) -> bool (loud?); own_span(): how far one may point now;
## own_spots(): places for a quick press on the pad; own_held(h): the held click was used (Agni).
var ways := {}
var _by: Object ## whose turn it is, while he aims
var _boss_rest := {} ## power -> seconds until a boss can be opened by it again
var _spread := 0.0
var bolt_held := SliceCaughtBolt.new() ## Indra, third step: the lightning in his mace
var _catch := false ## he points at himself: the mace shall catch it
var _twin_key := -1.0 ## how long the button has been held while the twin stands: a tap changes places, held he is sent anew
var _anew := false ## with the pad: he chooses a new place for the twin who stands already
var _hold_key := 0.0 ## how long the button has been held since the aiming began
var lifts := false ## the wind carries him wherever he is in the air, not only over a broken bridge (extras/wind.gd)


func setup(level: SliceLevel) -> void:
	super.setup(level)
	aim = SliceAim.new()
	add_child(aim)
	aim.setup(level)
	add_child(bolt_held)
	bolt_held.setup(level)


func clear() -> void:
	super.clear()
	_end_walk()
	if aim:
		aim.stop()
	_hide_ghost()
	for s in _suns:
		s.n.node.queue_free()
	_suns.clear()
	if not _globe.is_empty():
		_globe.node.queue_free()
		_globe = {}
	_globe_t = 0.0
	for b in _balls:
		b.fx.node.queue_free()
	_balls.clear()
	_end_tide()
	_boss_rest.clear()
	bolt_held.clear()


# ------------------------------------------------------------------ the button and the mouse
func aiming() -> bool:
	return aim.on or _click or pad.on or _after


func span() -> float:
	if ways.has(now()):
		return ways[now()].own_span()
	return 0.0 if now() == "garuda" or now() == "ashvins" and is_instance_valid(twin) and not _anew else REACH.get(now(), 0.0)


func _ready_to(_h: SliceHero) -> bool:
	return not silent


## Over a broken bridge there is no time to aim: the wind carries him.
func _over_bridge(h: SliceHero) -> bool:
	return now() == "vayu" and not silent and h.mover.state == "air" and (lifts or lv.missions.any(func(m): return m is SliceSpan and m.above(h.position)))


func _show_aim() -> void:
	choose_aim()


func _hide_aim() -> void:
	stop_aim()


## From his second step on the twin who stands somewhere can be sent to another place: the button held.
func sends_anew() -> bool:
	return now() == "ashvins" and is_instance_valid(twin) and not silent and not (lv.plan.d.grown.has("ashvins") and grown("ashvins") < 2)


func _twin_button(h: SliceHero, dt: float) -> void:
	_twin_key += dt / maxf(Engine.time_scale, 0.01)
	if not sends_anew(): # he went while the button was down
		_twin_key = -1.0
	elif not Input.is_action_pressed("s_gift"):
		_twin_key = -1.0
		use(h)
	elif _twin_key > 0.28:
		_twin_key = -1.0
		choose_aim()


func _pad_start() -> void:
	_anew = sends_anew()
	super._pad_start()


func _pad_stop() -> void:
	_anew = false
	super._pad_stop()


func _pad_buttons(h: SliceHero, dt: float) -> void:
	if not pad.on and Input.is_action_just_pressed("s_gift") and _over_bridge(h):
		super.use(h)
		return
	if pad.on and aim.on:
		if now() == "vishvakarma":
			var step := int(Input.is_action_just_pressed("s_pick_up")) - int(Input.is_action_just_pressed("s_pick_down"))
			if step != 0:
				height = clampi(height + step, 0, stone_heights().size() - 1)
				lv.audio.play("click", -10.0)
			if can_wall(): # held attack: a wall grows out of the one stone; let go, and it stands
				if Input.is_action_just_pressed("s_attack"):
					_press = 0.0
				if _press >= 0.0:
					if Input.is_action_pressed("s_attack"):
						pad.move(dt / maxf(Engine.time_scale, 0.01))
						_hold_wall(dt)
					else:
						_press = -1.0
						_pad_cast(h)
					return
		elif now() == "agni": # held attack: his own weapon burns
			if Input.is_action_just_pressed("s_attack"):
				_press = 0.0
			if _press >= 0.0:
				if Input.is_action_pressed("s_attack"):
					pad.move(dt / maxf(Engine.time_scale, 0.01))
					_press += dt / maxf(Engine.time_scale, 0.01)
					if _press > 0.35:
						_click = true
						_pad_stop()
						_kindle(h)
				else:
					_pad_cast(h)
				return
	if pad.on and aim.on and _rains_on() and Input.is_action_pressed("s_gift") and not Input.is_action_just_pressed("s_dodge"): # held: the cloud goes with the spot
		pad.move(dt / maxf(Engine.time_scale, 0.01))
		return _walk_rain(h, dt)
	if not _walk.is_empty():
		_end_walk()
		_pad_stop()
		return
	super._pad_buttons(h, dt)


## Where it goes when he does not aim. A stone goes one step farther when one of his stands there already.
func _quick_spot(h: SliceHero) -> Vector3:
	var p := pad.best(now(), 8.0 if now() == "vishvakarma" else span())
	var ahead := (p - h.position) * Vector3(1, 0, 1)
	if p == SlicePadAim.NEVER:
		if catches():
			return h.position
		ahead = h.forward() * (2.4 if now() == "vishvakarma" else 3.0 if now() == "ashvins" else minf(span() * 0.5, 5.0))
		p = h.position + ahead
	elif now() == "ashvins" and pad.what in ["foe", "marked"]: # beside him, not in him
		p -= ahead.normalized() * minf(1.8, ahead.length() * 0.5)
	if now() == "vishvakarma":
		while ahead.length() < REACH.vishvakarma - SIDE and stones().any(func(m): return Vector2(h.position.x + ahead.x, h.position.z + ahead.z).distance_to(m.box.c) < SIDE * 0.95):
			ahead += ahead.normalized() * 0.5
			p = h.position + ahead
	return p


func buttons(h: SliceHero, dt: float) -> void:
	if lv.extras.any(func(x: SliceExtra) -> bool: return x.own_power(h, dt)):
		return
	if have.is_empty():
		return
	if SliceKeys.pad:
		if aim.on and not pad.on: # he took up the pad while the mouse was aiming
			stop_aim()
		_pad_buttons(h, dt)
		return
	if pad.on:
		_pad_stop()
	if aim.on:
		_aim_buttons(h, dt)
		return
	if _twin_key >= 0.0:
		_twin_button(h, dt)
		return
	if not Input.is_action_just_pressed("s_gift"):
		return
	if sends_anew():
		_twin_key = 0.0
	elif now() == "garuda" or now() == "ashvins" and is_instance_valid(twin):
		use(h) # at once: up into the air, or change places
	elif _over_bridge(h):
		super.use(h)
	elif silent:
		lv.hud.toast("The gods are silent")
	else:
		choose_aim()


func choose_aim() -> void:
	aim.start(now())
	_hold_key = 0.0
	var c := col()
	c.s = minf(1.0, c.s * 1.5 + 0.12) # strong enough to be seen on sand by day
	aim.colour(c)
	_press = -1.0
	lv.audio.play("click", -4.0)


func stop_aim() -> void:
	aim.stop()
	_hide_ghost()
	_press = -1.0


func _aim_buttons(h: SliceHero, dt: float) -> void:
	if catches() and _hold_key >= 0.0: # the button held down from the start: the mace goes up
		_hold_key = _hold_key + dt / maxf(Engine.time_scale, 0.01) if Input.is_action_pressed("s_gift") else -1.0
		if _hold_key > 0.45:
			aim.fixed = h.position
			_let_go(h)
			aim.fixed = Vector3.INF
			return
	if Input.is_action_just_pressed("s_gift") or Input.is_action_just_pressed("s_heavy"):
		_click = true
		lv.audio.play("click", -12.0)
		return stop_aim()
	if now() == "vishvakarma":
		if Input.is_action_just_pressed("s_prev"):
			height = mini(height + 1, stone_heights().size() - 1)
			lv.audio.play("click", -10.0)
		elif Input.is_action_just_pressed("s_next"):
			height = maxi(height - 1, 0)
			lv.audio.play("click", -10.0)
	if _rains_on(): # a held click: the cloud goes where he points
		if Input.is_action_pressed("s_attack"):
			_click = true
			return _walk_rain(h, dt)
		if not _walk.is_empty():
			_end_walk()
			return stop_aim()
	if now() == "agni": # a click throws, a held click sets the mace alight
		if Input.is_action_just_pressed("s_attack"):
			_press = 0.0
		elif _press >= 0.0:
			if not Input.is_action_pressed("s_attack"):
				_let_go(h)
			else:
				_press += dt / maxf(Engine.time_scale, 0.01)
				if _press > 0.35:
					_click = true
					stop_aim()
					_kindle(h)
		return
	if now() == "vishvakarma" and can_wall(): # a click sets a stone, a held click a wall
		if Input.is_action_just_pressed("s_attack"):
			_press = 0.0
		elif _press >= 0.0:
			if Input.is_action_pressed("s_attack"):
				_hold_wall(dt)
			else:
				_let_go(h)
		return
	if Input.is_action_just_pressed("s_attack"):
		_let_go(h)


func _let_go(h: SliceHero) -> void:
	_click = true
	_press = -1.0
	_plan(h)
	if not aim.ok:
		lv.audio.play("click", -16.0)
		lv.hud.toast(why)
		walling = false
		return
	_cast(h)
	stop_aim()


## Without aiming first: where the mouse points this moment. False: it cannot be done there.
func use(h: SliceHero) -> bool:
	var id := now()
	if id == "" or h.dead or silent:
		return false
	if id == "garuda":
		return super.use(h)
	if id == "ashvins" and is_instance_valid(twin) and not _anew:
		if lv.plan.d.grown.has("ashvins") and grown("ashvins") < 2: # his first step: he stands and holds. Called again, he comes back
			_drop_twin()
			wait.ashvins = 0.0
		else:
			_change_places(h)
		return true
	aim.id = id
	_plan(h)
	if not aim.ok:
		lv.hud.toast(why)
		return false
	_cast(h)
	return true


func _plan(h: SliceHero) -> void:
	aim.ok = true
	why = ""
	aim.prey = []
	var by := _taken()
	_by = null
	if by:
		by.plan_power(self, h)
		return
	_by = ways.get(now())
	if _by and not _by.own_plan(h):
		_by = null
	if _by == null:
		call("_plan_" + now(), h)


## A mechanic of this level (slice/extras) may do a power in its own way: takes_power(id), then plan_, show_ and cast_power.
func _taken() -> SliceExtra:
	for x in lv.extras:
		if x.has_method("takes_power") and x.takes_power(now()):
			return x
	return null


func _cast(h: SliceHero) -> void:
	var id := now()
	h.crouch(false)
	if h.mover.grounded() and not h.attacking():
		h.facing = atan2(aim.dir.x, aim.dir.z)
		h.play_action("Spell_Simple_Shoot", 1.7, 0.08)
	SliceGodFx.sign_of(h, id, col(id))
	SliceKeys.feel(id if SliceKeys.FEEL.has(id) else "wave")
	var prey := aim.prey.duplicate()
	var by := _taken()
	var loud: bool = by.cast_power(self, h) if by else _by.own_cast(h) if _by else call("_cast_" + id, h)
	for d in prey: # a boss who has something of his own to say about it
		if is_instance_valid(d) and not d.dead and d.has_method("on_gift"):
			var to: Vector3 = (d.position - h.position) * Vector3(1, 0, 1)
			d.on_gift(id, h.position, to.normalized(), to.length() + 1.0)
	if loud:
		lv.noise(h.position, SliceSenses.FIGHT)


## Everything within r of a place feels it.
func _felt(id: String, at: Vector3, r: float) -> void:
	used.emit(id, at, Vector3.ZERO, r)


func _alive(d: Variant) -> bool:
	return is_instance_valid(d) and not d.dead and d.visible and not d.state in ["dormant", "emerge", "blink"]


func _round(at: Vector3, r: float, high := 4.0) -> Array:
	return lv.demons.filter(func(d): return _alive(d) and absf(d.position.y - at.y) < high and Vector2(d.position.x - at.x, d.position.z - at.z).length() < r + d.radius * 0.6)


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	var h := lv.hero
	if _click and not Input.is_action_pressed("s_attack") and not Input.is_action_pressed("s_heavy"):
		_click = false
	for m in _made: # stone stays until it is one too many
		if not m.leaf and not m.has("doom"):
			m.t = 99.0
	var t := twin # his own mind is below
	twin = null
	super.tick(dt)
	twin = t
	_tick_stones(dt)
	_tick_suns(dt)
	_tick_balls(dt)
	_tick_twin(dt)
	_tick_tide(dt)
	_tick_fire(dt)
	bolt_held.tick(dt)
	for k in _boss_rest:
		_boss_rest[k] -= dt
	lv.weather.gust = move_toward(lv.weather.gust, 0.0, dt * 1.3)
	_tick_star(h)
	if not aim.on and not _walk.is_empty():
		_end_walk()
	if aim.on:
		if h.dead or lv.mode != "play" or lv.in_scene() or now() != aim.id:
			_pad_stop()
			stop_aim()
			return
		_plan(h)
		aim.reach(REACH[now()])
		aim.lines([])
		var by := _taken()
		if by:
			by.show_power(self, h)
		elif _by:
			_by.own_show(h)
		else:
			call("_show_" + now(), h)
		aim.touch(aim.prey, Color(1.0, 0.62, 0.12))
		aim.show_pointer()


# ------------------------------------------------------------------ Surya: light
## The way of the light: from his hand to the place, or on from mirror to mirror.
func _light_path(h: SliceHero) -> Array:
	var from := h.position + Vector3(0, 1.35, 0)
	var out := [from]
	var way := aim.dir
	var left: float = maxf((aim.spot - h.position).length(), 1.5)
	var last: Object = null
	for turn in 6:
		var hit := {}
		if spots:
			hit = spots.mirror_on(from, way, left if turn == 0 else 22.0, last)
		var far: float = hit.get("far", left if turn == 0 else 22.0)
		var to := _free_way(from, way, far)
		out.append(to)
		if hit.is_empty() or to.distance_to(from) < far - 0.3:
			break
		if hit.way == Vector3.ZERO: # it has found what it was meant for
			break
		last = hit.who
		way = hit.way
		from = to
	return out


## Light goes straight on until stone, wood or earth is in its way. It follows the land.
func _free_way(from: Vector3, way: Vector3, far: float) -> Vector3:
	var p := from
	var n := int(far / 0.25)
	for i in n:
		var q := from + way * ((i + 1) * 0.25)
		var ground := lv.height_at(q.x, q.z)
		q.y = maxf(move_toward(p.y, ground + 1.35, 0.2), ground + 0.5)
		if lv.world.solid(q) or ground > p.y + 0.3 or spots and spots.veiled(q):
			return p
		p = q
	return p


func _plan_surya(h: SliceHero) -> void:
	aim.point(REACH.surya, 2.0)
	_path = _light_path(h)
	aim.spot = aim.on_top(_path.back())
	var who := _round(aim.spot, SUN_R)
	for i in _path.size() - 1:
		for d in lv.demons:
			if _alive(d) and not d in who:
				var a := Vector2(_path[i].x, _path[i].z)
				var b := Vector2(_path[i + 1].x, _path[i + 1].z)
				var p := Vector2(d.position.x, d.position.z)
				if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) < 1.1 + d.radius and absf(d.position.y + 1.0 - _path[i].y) < 2.5:
					who.append(d)
	aim.prey = who


func _show_surya(_h: SliceHero) -> void:
	aim.area("ring", aim.spot, {"far": SUN_R})
	aim.lines([_path], 0.2)


func _cast_surya(h: SliceHero) -> bool:
	_plan_surya(h)
	var end: Vector3 = _path.back()
	SliceGlory.ray(lv, _path, 1.15)
	SliceGlory.dawn_burst(lv, aim.spot, SUN_R)
	var s := SliceGlory.sun(lv, end + Vector3(0, 1.0, 0), 3.4, 0.0, 22.0)
	var stays := in_dark() and _round(aim.spot, SUN_R).is_empty() # sent at somebody it only blinds him
	_suns.append({"n": s, "t": SUN_STAYS if stays else 1.4, "age": 0.0, "power": 12.0 if stays else 9.0, "at": end + Vector3(0, 1.0, 0), "stays": stays})
	if _suns.size() > 3:
		_suns[0].t = minf(_suns[0].t, 0.5)
	if in_dark():
		if _globe.is_empty():
			_globe = SliceGlory.sun(lv, h.position + Vector3(0, 2.4, 0), 1.1, 0.0, 15.0)
		_globe_t = SUN_STAYS
	lv.audio.play_at("ward", h.position, 1.0, 1.5)
	lv.audio.play_at("bell", end, -4.0, 0.7)
	lv.kick(0.12)
	for d in aim.prey:
		_blind(d, BLIND)
	for i in _path.size() - 1:
		var long: float = _path[i].distance_to(_path[i + 1])
		for j in ceili(long / 2.0) + 1:
			_felt("surya", _path[i].move_toward(_path[i + 1], j * 2.0), 0.4)
	_felt("surya", aim.spot, SUN_R - 1.0)
	if spots:
		spots.lit(_path, aim.spot, SUN_R)
	return true


## Is it dark where he is: night, or a cave?
func in_dark() -> bool:
	return lv.plan.realm.id == "cave" or float(lv.weather.now.get("night", 0.0)) > 0.4


## Light in the eyes: it hurts nobody, but he sees nothing for a while.
func _blind(d: SliceDemon, secs: float) -> void:
	SliceBits.of(lv).star(d.position + Vector3(0, d.tall() * 0.85, 0), 0.9, Color(3.0, 2.2, 1.0), 0.2)
	if d is SliceBoss:
		if _boss_rest.get("surya", 0.0) <= 0.0 and not d.state in ["exposed", "under"]:
			_boss_rest.surya = 14.0
			d.open_up(2.2, "sun")
		return
	d.lured = null
	d.stop_action()
	d._leave_ground_marks()
	d._daze_for = secs * (0.6 if d.heavy() else 1.0)
	d._set_state("dazed")
	if d.stars == null:
		d.stars = SliceFx.daze(d.tall())
		d.add_child(d.stars)


func _tick_suns(dt: float) -> void:
	for s in _suns.duplicate():
		s.t -= dt
		s.age += dt
		var k: float = smoothstep(0.0, 0.35, s.age) * smoothstep(0.0, 1.0, s.t)
		var burst: float = 1.0 + 0.7 * exp(-s.age * 3.0)
		var small: float = lerpf(1.0, 0.42, smoothstep(0.6, 2.0, s.age)) if s.stays else 1.0 # what stays is a lamp, not a blaze
		s.n.node.position = s.at + Vector3(0, minf(s.age * 0.5, 0.8) + 0.08 * sin(s.age * 1.7), 0)
		s.n.node.scale = Vector3.ONE * maxf(k * burst * small, 0.01)
		s.n.disc.material_override.set_shader_parameter("k", k)
		s.n.light.light_energy = s.power * k * burst * _night_share()
		if s.t <= 0.0:
			_suns.erase(s)
			s.n.node.queue_free()
	if _globe.is_empty():
		return
	_globe_t -= dt
	if not in_dark(): # out in the open again it goes out
		_globe_t = minf(_globe_t, 1.0)
	var h := lv.hero
	var to := h.position + Vector3(0, 2.35 + 0.07 * sin(lv.elapsed * 2.0), 0) - h.forward() * 0.45 + h.forward().cross(Vector3.UP) * 0.55
	_globe.node.position = _globe.node.position.lerp(to, 1.0 - exp(-7.0 * dt))
	var k := clampf(_globe_t, 0.0, 1.0)
	_globe.disc.material_override.set_shader_parameter("k", k)
	_globe.light.light_energy = 5.0 * k * _night_share()
	if _globe_t <= 0.0:
		_globe.node.queue_free()
		_globe = {}


## By day a small sun is only a small sun; in the dark it is everything.
func _night_share() -> float:
	return lerpf(0.4, 1.0, clampf(lv.weather.now.get("night", 0.0), 0.0, 1.0))


# ------------------------------------------------------------------ Indra: lightning
func _in_water(p: Vector3) -> bool:
	return lv.world.pond_at(p.x, p.z) > 0.0 and p.y < lv.height_at(p.x, p.z) + 0.5 or lv.world.water_over(p) > 0.05 or lv.extras.any(func(x): return x.water_at(p) > p.y + 0.05)


func in_water(p: Vector3) -> bool:
	return _in_water(p)


## Third step: he may call it into his own mace.
func catches() -> bool:
	return now() == "indra" and grown("indra") >= 3


## What stands between this place and the sky, or null.
func roof_over(p: Vector3) -> SliceWorld.Box:
	var best: SliceWorld.Box = null
	for b: SliceWorld.Box in lv.world.near_boxes(p):
		var q := b.local(p).abs()
		if b.y1 > p.y + 1.7 and q.x < b.h.x and q.y < b.h.y and (best == null or b.y1 > best.y1):
			best = b
	return best


## The light that runs over whatever water this place lies in.
func flash_water(at: Vector3) -> void:
	var y := lv.height_at(at.x, at.z) + 0.2
	if lv.world.water_over(at) > 0.0:
		y = maxf(y, SliceCountry.WATER)
	for x in lv.extras:
		y = maxf(y, x.water_at(at))
	SliceGlory.live_water(lv, at, 5.0, y, col("indra"), 1.3)


func _plan_indra(h: SliceHero) -> void:
	_catch = false
	if catches():
		aim.point(REACH.indra)
		if Vector2(aim.spot.x - h.position.x, aim.spot.z - h.position.z).length() < 1.9:
			_catch = true
			aim.spot = h.position
			aim.dir = h.forward()
			_links = []
			if roof_over(h.position + Vector3(0, 0.3, 0)):
				aim.ok = false
				why = "There is a roof between you and the sky"
			elif _in_water(h.position):
				aim.ok = false
				why = "Not while you stand in the water"
			return
	aim.point(REACH.indra, 1.5)
	var roof := roof_over(aim.spot + Vector3(0, 0.1, 0))
	if roof: # it strikes the first thing it meets
		aim.spot.y = roof.y1
	var near: SliceDemon = null
	for d in _round(aim.spot, 2.4):
		if d.position.distance_to(h.position) < REACH.indra + 1.0 and (near == null or d.position.distance_to(aim.spot) < near.position.distance_to(aim.spot)):
			near = d
	if near and not pad.on: # with a mouse he need not point to the finger's breadth; a stick puts it exactly where he says
		aim.spot = near.position
	var who := _round(aim.spot, 2.2)
	_links = []
	if _in_water(aim.spot): # the whole pool is struck
		for d in _round(aim.spot, 10.0):
			if not d in who and _in_water(d.position):
				who.append(d)
				_links.append([aim.spot, d.position])
	var done := who.duplicate()
	var last := who.duplicate()
	for i in 3: # and it leaps on, from one to the next
		var next := []
		for d in last:
			for o in lv.demons:
				if _alive(o) and not o in done and o.position.distance_to(d.position) < 6.5 and (_wet(d) or _wet(o)):
					done.append(o)
					next.append(o)
					_links.append([d.position, o.position])
		last = next
	aim.prey = done


func _wet(d: SliceDemon) -> bool:
	return has(d, "wet") or _in_water(d.position)


func _show_indra(_h: SliceHero) -> void:
	if _catch:
		aim.area("ring", aim.spot, {"far": 1.3})
		aim.lines([[aim.spot + Vector3(0, 2.4, 0), aim.spot + Vector3(0, 5.0, 0), aim.spot + Vector3(0, 9.0, 0)]], 0.2)
		return
	aim.area("ring", aim.spot, {"far": 2.2})
	aim.lines(_links.map(func(l): return [l[0] + Vector3(0, 0.9, 0), (l[0] + l[1]) * 0.5 + Vector3(0, 1.7, 0), l[1] + Vector3(0, 0.9, 0)]), 0.13)


func _cast_indra(h: SliceHero) -> bool:
	_plan_indra(h)
	var c := col("indra")
	if _catch:
		bolt_held.catch_it(c)
		return false
	var spot := aim.spot
	var pool := _in_water(spot)
	SliceGlory.bolt(lv, spot, c)
	if pool:
		flash_water(spot)
	lv.ground_impact(spot, 1.6)
	SliceFx.stain(lv, spot, 1.6, true)
	lv.audio.play_at("slam", spot, 3.0, 1.35)
	lv.audio.play_at("bolt", spot, 2.0, 0.6)
	lv.kick(0.35)
	for l in _links:
		SliceGodFx.stroke(lv, l[0] + Vector3(0, 1.1, 0), l[1] + Vector3(0, 1.1, 0), 0.26, c, 0.5, 2)
		SliceGodFx.stroke(lv, l[0] + Vector3(0, 0.9, 0), l[1] + Vector3(0, 1.2, 0), 0.12, c, 0.65, 1)
	var quiet := []
	var who := aim.prey.duplicate()
	for d in who:
		if pool and d.unaware() and _in_water(d.position) and not d.heavy() and not d is SliceBoss:
			quiet.append(d)
	for d in quiet: # they fall where they stand, and nobody hears more than thunder
		d.hp = 0.0
		d.die(Vector3.ZERO, "limp")
		lv.loose.body(d)
	for d in who:
		if _alive(d):
			SliceGlory.crackle(lv, d.position + Vector3(0, 0.6, 0), 1.2, 3, c)
			_blow(d, 56.0 if _wet(d) else 38.0, d.position + Vector3(0.1, 0, 0.1), 1.6, "daze", 34.0)
	_felt("indra", spot, 2.2)
	if spots:
		spots.struck(spot, pool)
	if not quiet.is_empty():
		lv.hud.toast("Silent takedown" if quiet.size() == 1 else "%d fall without a sound" % quiet.size())
	return quiet.is_empty()


# ------------------------------------------------------------------ Vayu: wind
func _plan_vayu(h: SliceHero) -> void:
	aim.point(REACH.vayu, 1.0)
	aim.prey = _before(h, aim.dir, REACH.vayu, WIND_ARC)


func _show_vayu(h: SliceHero) -> void:
	aim.area("fan", h.position, {"far": REACH.vayu, "arc": WIND_ARC}, aim.dir)


func _cast_vayu(h: SliceHero) -> bool:
	var dir := aim.dir
	lv.audio.play_at("swing2", h.position, 3.0, 0.42)
	lv.audio.play_at("swing2", h.position, 1.0, 0.7)
	SliceWonder.gust(lv, h.position + dir * 0.4, dir, REACH.vayu, WIND_ARC, 1.0 + 0.15 * (grown("vayu") - 1))
	lv.weather.gust = 3.2
	for i in 5: # the grass goes over before it
		lv.get_tree().create_timer(0.07 * i).timeout.connect(func() -> void:
			if is_instance_valid(lv):
				for side in [-0.45, 0.0, 0.45]:
					lv.brush.touch(h.position + dir.rotated(Vector3.UP, side) * (1.5 + i * 1.7), dir * 12.0, 0.9 + i * 0.22))
	lv.kick(0.18)
	lv.loose.blast(h.position + dir * 5.0, 5.5, 26.0)
	for q in lv.bolts: # arrows are blown aside
		var to: Vector3 = (q.node.global_position - h.position) * Vector3(1, 0, 1)
		if to.length() < REACH.vayu + 2.0 and to.normalized().dot(dir) > 0.6:
			q.dir = (dir + Vector3.UP * 0.5).normalized()
			q.dmg = 0.0
			q.life = minf(q.life, 0.7)
	for d in aim.prey:
		_blow(d, 8.0, h.position, 3.2, "down", 30.0)
		if not d is SliceBoss:
			d._slide += dir * (7.0 if d.heavy() else 13.0)
	used.emit("vayu", h.position, dir, REACH.vayu)
	if spots:
		spots.blown(h.position, dir, REACH.vayu, WIND_ARC)
	return true


# ------------------------------------------------------------------ Agni: fire
func _arc(from: Vector3, to: Vector3, k: float) -> Vector3:
	return from.lerp(to, k) + Vector3(0, sin(k * PI) * (0.5 + from.distance_to(to) * 0.10), 0)


func _hand(h: SliceHero) -> Vector3:
	return h.position + Vector3(0, 1.5, 0) + aim.dir * 0.7


func _plan_agni(_h: SliceHero) -> void:
	aim.point(REACH.agni, 2.0)
	aim.prey = _round(aim.spot, FIRE_R)


func _show_agni(h: SliceHero) -> void:
	aim.area("ring", aim.spot, {"far": FIRE_R})
	var way := []
	for i in 17:
		way.append(_arc(_hand(h), aim.spot + Vector3(0, 0.3, 0), i / 16.0))
	aim.lines([way], 0.14)


func _cast_agni(h: SliceHero) -> bool:
	var from := _hand(h)
	var to := aim.spot + Vector3(0, 0.3, 0)
	_balls.append({"fx": SliceGlory.fireball(lv, from, 0.46), "from": from, "to": to, "t": 0.0, "secs": maxf(from.distance_to(to) / 21.0, 0.18)})
	SliceBits.of(lv).throw("flame", 10, from, {"dir": aim.dir, "spread": 40.0, "speed": [1.0, 4.0], "fall": -1.0, "drag": 3.0, "life": [0.2, 0.4], "size": [0.2, 0.4], "colours": [SliceWonder.FIRE]})
	lv.audio.play_at("bolt", from, 0.0, 0.55)
	lv.audio.play_at("swing2", from, 0.0, 0.6)
	return true


func _tick_balls(dt: float) -> void:
	for b in _balls.duplicate():
		b.t += dt
		var k := clampf(b.t / b.secs, 0.0, 1.0)
		var p := _arc(b.from, b.to, k)
		b.fx.node.global_position = p
		var met: bool = lv.demons.any(func(d): return _alive(d) and p.y < d.position.y + d.tall() and p.y > d.position.y - 0.3 and Vector2(p.x - d.position.x, p.z - d.position.z).length() < d.radius + 0.4)
		if met or k >= 1.0 or b.t > 0.08 and lv.world.solid(p):
			_balls.erase(b)
			b.fx.node.queue_free()
			_burst(lv.world.floor_at(p + Vector3(0, 0.3, 0), 0.0, false).y, p)


func _burst(y: float, p: Vector3) -> void:
	var at := Vector3(p.x, maxf(y, SliceCountry.WATER) if p.y - y < 2.5 else p.y - 0.5, p.z)
	SliceGlory.blaze(lv, at, FIRE_R)
	lv.audio.play_at("slam", at, 3.0, 0.75)
	lv.audio.play_at("bolt", at, -2.0, 0.4)
	lv.ground_impact(at, 1.2)
	lv.kick(0.35)
	for d in _round(at, FIRE_R):
		_blow(d, 34.0, at, 2.0, "down" if not d.heavy() else "", 26.0)
		ail(d, "fire", 6.0)
	if not _in_water(at):
		lv.loose.burn(at, 1.5, 3.5)
	lv.loose.blast(at, FIRE_R, 13.0)
	_felt("agni", at, FIRE_R)
	if spots:
		spots.burnt(at, FIRE_R)
	lv.noise(at, SliceSenses.FIGHT)


## The held click: his weapon takes fire, and whom it strikes burns.
func _kindle(h: SliceHero) -> void:
	burns = 14.0
	h.play_action("Spell_Simple_Shoot", 1.3, 0.08)
	SliceGodFx.sign_of(h, "agni", col("agni"))
	SliceKeys.feel("agni")
	lv.audio.play_at("ward", h.position, 0.0, 0.7)
	lv.audio.play_at("bolt", h.position, -4.0, 0.5)
	if is_instance_valid(_fire_fx):
		_fire_fx.queue_free()
	_fire_fx = Node3D.new()
	lv.add_child(_fire_fx)
	_fire_fx.add_child(SliceGlory.tail(0.62, 60, 0.42))
	SliceGlory.shine(_fire_fx, h.arsenal.hot_end(), Color(1.0, 0.52, 0.18), 3.0, 7.0)
	SliceGlory.put(_fire_fx, SliceGlory.quad(1.5), SliceGlory._glow(Color(1.0, 0.42, 0.10, 0.6)))
	var b := SliceBits.of(lv)
	b.wave(h.position, 2.6, Color(2.2, 0.6, 0.08), 0.4, true, 0.8)
	if ways.has("agni"):
		ways.agni.own_held(h)
	b.throw("glow", 40, h.arsenal.hot_end(), {"spread": 180.0, "speed": [1.5, 6.0], "fall": -1.5, "drag": 2.6, "life": [0.3, 0.8], "size": [0.05, 0.14], "long": 1.2, "colours": [Color(3.0, 1.6, 0.4), Color(2.8, 0.8, 0.1)]})
	lv.hud.toast("Your weapon burns")


## Fire goes from one who burns to those who stand too near.
func _tick_fire(dt: float) -> void:
	_spread += dt
	if _spread < 0.7:
		return
	_spread = 0.0
	for a in _ails.duplicate():
		if a.what == "fire" and _alive(a.who):
			for d in _round(a.who.position, 1.5):
				if d != a.who and not has(d, "fire") and randf() < 0.45:
					ail(d, "fire", 4.0)


# ------------------------------------------------------------------ the Ashvins: the twin
func _plan_ashvins(h: SliceHero) -> void:
	aim.point(REACH.ashvins, 1.2)
	var p: Vector3 = lv.world.collide(aim.spot, 0.5).p
	aim.spot = Vector3(p.x, aim.spot.y, p.z)
	if absf(aim.spot.y - h.position.y) > 6.0 or lv.world.water_over(lv.ground([aim.spot.x, aim.spot.z])) > 1.0:
		aim.ok = false
		why = "He cannot stand there"
	for x in lv.extras: # bars that are still shut (extras/twin_bars.gd): nobody is sent through them
		if x.has_method("crossed") and x.crossed(h.position, aim.spot):
			aim.ok = false
			why = "The bars are shut"
	aim.prey = _round(aim.spot, 9.0)


func _show_ashvins(_h: SliceHero) -> void:
	aim.area("ring", aim.spot, {"far": 1.1})
	aim.lines([[_h.position + Vector3(0, 0.9, 0), aim.spot + Vector3(0, 0.9, 0)]], 0.12)


func _cast_ashvins(h: SliceHero) -> bool:
	if is_instance_valid(twin): # sent anew: the one who stands there goes, he steps out of Angada again
		_drop_twin()
		twin = null
	_use_ashvins(h, aim.dir)
	_twin_t = TWIN_SECS
	_twin_goal = aim.spot
	_twin_around = 0.0
	_twin_foe = null
	_twin_look = 0.35
	_spared.clear()
	return false # he comes without a sound: the twin is what they notice


## What the button does while the twin stands there: the screen says it beside the god's sign (hud.gd _draw_gift).
func label() -> String:
	if now() != "ashvins" or not is_instance_valid(twin):
		return ""
	return "Call him back" if lv.plan.d.grown.has("ashvins") and grown("ashvins") < 2 else "Change places.  Hold: send him again"


func _change_places(h: SliceHero) -> void:
	var there := twin.position
	SliceWonder.change_places(lv, h.position, there)
	twin.position = h.position
	(twin as SliceVanara).facing = h.facing
	_twin_goal = Vector3.INF
	h.position = lv.world.collide(there, 0.5).p
	h.mover.place(h.position)
	lv.audio.play_at("ward", h.position, -2.0, 1.6)
	if news != null:
		news.used("change_places")


func _drop_twin() -> void:
	super._drop_twin()
	if lv:
		for d in lv.demons:
			if is_instance_valid(d) and d.lured:
				d.lured = null
	_twin_hits.clear()
	_twin_foe = null


## A blow that was meant for Angada: it costs the twin some of his time.
func lure_hit(dmg: float) -> void:
	if not is_instance_valid(twin):
		return
	_twin_t -= dmg * 0.07
	SliceBits.of(lv).throw("glow", 16, twin.position + Vector3(0, 1.1, 0), {"spread": 180.0, "speed": [2.0, 6.0], "fall": 6.0, "drag": 2.0, "life": [0.3, 0.7], "size": [0.03, 0.07], "colours": [Color(3.0, 2.2, 0.8)]})
	lv.audio.play_at("hit1", twin.position, -4.0, 1.5)
	if (twin as SliceVanara).action == "":
		(twin as SliceVanara).play_action("Hit_Chest", 1.4, 0.05)


## Whoever Angada himself strikes turns on him for a while.
func struck(h: SliceHero, c: Dictionary) -> void:
	if lv.plan.d.grown.has("ashvins") and grown("ashvins") >= 3 and is_instance_valid(twin): # his third step: one blow, struck by two
		super(h, c)
		if news != null:
			news.used("twin_strike")



func share(d: SliceDemon, c: Dictionary) -> float:
	if is_instance_valid(twin) and not c.get("gift", false):
		_spared[d] = 3.0
		d.lured = null
	if bolt_held.on() and not c.get("gift", false) and lv.hero.attacking() and d.position.distance_to(lv.hero.position) < 5.0:
		bolt_held.strikes.call_deferred(d) # his mace has touched somebody: what it holds goes over
	return super.share(d, c)


func _tick_twin(dt: float) -> void:
	if not is_instance_valid(twin):
		twin = null
		return
	var v := twin as SliceVanara
	_twin_t -= dt
	if _twin_t <= 0.0:
		_drop_twin()
		return
	for q in lv.bolts:
		if q.dmg > 0.0 and q.node.global_position.distance_to(v.position + Vector3(0, 1.0, 0)) < 0.9:
			q.life = 0.0
			lure_hit(q.dmg)
	for d in _spared.keys():
		_spared[d] -= dt
		if _spared[d] <= 0.0 or not is_instance_valid(d):
			_spared.erase(d)
	_twin_look -= dt
	if _twin_look <= 0.0:
		_twin_look = 0.4
		_draw_eyes(v)
	for d in lv.demons: # they think they see Angada
		if is_instance_valid(d) and d.lured == v:
			d.lost = 0.0
			d.aware = 1.0
			d.known = v.position
	# his blows land a moment after they begin
	for q in _twin_hits.duplicate():
		q.t -= dt
		if q.t <= 0.0:
			_twin_hits.erase(q)
			if _alive(q.who) and q.who.position.distance_to(v.position) < 2.6 + q.who.radius:
				_blow(q.who, 17.0, v.position, 1.0, "", 9.0)
				SliceBits.of(lv).star(q.who.position + Vector3(0, 1.1, 0), 0.7, Color(3.0, 2.1, 0.8), 0.12)
				lv.audio.play_at("hit0", q.who.position, -3.0, 1.1)
	_twin_cd -= dt
	var before := v.position
	var speed := 0.0
	var way := Vector3.ZERO
	if _twin_goal != Vector3.INF: # first to the place he was sent to
		way = (_twin_goal - v.position) * Vector3(1, 0, 1)
		if way.length() < 0.35:
			_twin_goal = Vector3.INF
		speed = 6.5
	elif _alive(_twin_foe):
		way = (_twin_foe.position - v.position) * Vector3(1, 0, 1)
		var near := _twin_foe.radius + 1.25
		if way.length() > near + 0.35:
			speed = 5.4
		elif _twin_cd <= 0.0 and v.action == "":
			_twin_cd = 0.85
			v.play_action(["Sword_Regular_A", "Sword_Regular_B", "Sword_Attack"][randi() % 3], 1.45, 0.05)
			_twin_hits.append({"t": 0.28, "who": _twin_foe})
			lv.audio.play_at("swing0", v.position, -8.0, 1.1)
	if way.length() > 0.05:
		v.turn_towards(way, dt, 14.0)
	if speed > 0.0 and way.length() > 0.05 and _twin_goal.y != -INF:
		if v.action != "" and _twin_goal == Vector3.INF:
			speed = 0.0
		var p: Vector3 = lv.world.walk(before, before + way.normalized() * minf(speed * dt, way.length()), 0.45).p
		if _twin_goal != Vector3.INF and (_twin_around > 0.0 or Vector2(p.x - before.x, p.z - before.z).length() < speed * dt * 0.3 and way.length() > 0.6):
			p = _goes_round(before, way, speed * dt, dt)
		v.position = Vector3(p.x, before.y, p.z)
		if (v.position - before).length() < speed * dt * 0.15 and speed > 0.0 and _twin_goal != Vector3.INF:
			_twin_stuck += dt
			if _twin_stuck > 0.8:
				_twin_goal = Vector3.INF
				_twin_stuck = 0.0
		else:
			_twin_stuck = 0.0
	var y: float = lv.world.floor_at(v.position + Vector3(0, 0.1, 0), 0.6, false).y
	v.position.y = move_toward(v.position.y, maxf(y, SliceCountry.WATER - 0.9), dt * (9.0 if y < v.position.y else 14.0))
	if v.action == "":
		var went := (v.position - before).length() / maxf(dt, 0.0001)
		v.play_clip("Run" if went > 1.0 else "Idle", 0.15, clampf(went / 5.0, 0.6, 1.5) if went > 1.0 else 1.0)
	v.tick_common(dt)

var _twin_stuck := 0.0
var _twin_around := 0.0 # seconds he still keeps to the side he chose
var _twin_side := 1.0


## Something stands in his line (a rock, a pillar): he goes round it, on the side that is open, and stays on that side a while.
func _goes_round(from: Vector3, way: Vector3, step: float, dt: float) -> Vector3:
	var best := from
	var most := step * 0.3
	for s in ([_twin_side] if _twin_around > 0.0 else [1.0, -1.0]):
		for a in [0.0, 0.6, 1.2, 1.7, 2.2]:
			var p: Vector3 = lv.world.walk(from, from + way.normalized().rotated(Vector3.UP, a * s) * step, 0.45).p
			var went := Vector2(p.x - from.x, p.z - from.z).length()
			if went > maxf(step * 0.75, most): # the smallest turn that is free
				if _twin_around <= 0.0:
					var far: Vector3 = lv.world.walk(from, from + way.normalized().rotated(Vector3.UP, a * s) * 1.6, 0.45).p
					went = Vector2(far.x - from.x, far.z - from.z).length() - a * 0.4
					if went <= most:
						break
					_twin_side = s
				most = went
				best = p
				break
	_twin_around = 0.45 if _twin_around <= 0.0 and best != from else _twin_around - dt
	return best


## Who sees him, comes for him; and he picks whom to strike.
func _draw_eyes(v: SliceVanara) -> void:
	var h := lv.hero
	_twin_foe = null
	for d in lv.demons:
		if not _alive(d) or d.look.has("friend"):
			continue
		var far: float = d.position.distance_to(v.position)
		var sees: bool = far < 13.0 and lv.world.sees(d.eye(), v.position + Vector3(0, 1.2, 0))
		if sees and not _spared.has(d) and _twin_goal == Vector3.INF:
			if d.unaware():
				d.known = v.position
				d.rouse(false)
			if d is SliceBoss or not d.unaware():
				# a boss looks from one to the other
				d.lured = v if not d is SliceBoss or fmod(lv.elapsed, 11.0) < 7.0 else null
		elif far > 17.0 or _spared.has(d):
			d.lured = null
		if far < 9.0 and not d.unaware() and absf(d.position.y - v.position.y) < 1.6 and (_twin_foe == null or far < _twin_foe.position.distance_to(v.position)):
			_twin_foe = d
	if _twin_foe and _twin_foe.position.distance_to(h.position) < 0.5:
		_twin_foe = null


## The star over the head of the one who is Angada just now, and how long the other stays.
func _tick_star(h: SliceHero) -> void:
	var on: bool = now() == "ashvins" or is_instance_valid(twin)
	if on and _own == null:
		_own = SliceTwinStar.new()
		add_child(_own)
	if _own:
		_own.visible = on and not h.dead and h.visible
		_own.global_position = h.position + Vector3(0, 2.45, 0)
		_own.left(clampf(_twin_t / TWIN_SECS, 0.0, 1.0) if is_instance_valid(twin) else -1.0)


# ------------------------------------------------------------------ Varuna: rain
func _plan_varuna(_h: SliceHero) -> void:
	aim.point(REACH.varuna, 0.0)
	aim.prey = _round(aim.spot, RAIN_R)


func _show_varuna(_h: SliceHero) -> void:
	aim.area("ring", aim.spot, {"far": RAIN_R})


## Step 3: the rain walks. While the button is held the cloud goes after the spot he points at.
const CLOUD := 7.0 ## metres a second
var _walk := {} ## {n: the cloud, wet: seconds until the ground under it is soaked again, last: where that was}


func _rains_on() -> bool:
	return now() == "varuna" and grown("varuna") >= 3


## Where the wandering cloud rains just now. INF: there is none.
func rain_at() -> Vector3:
	return _walk.n.global_position if not _walk.is_empty() and is_instance_valid(_walk.n) else Vector3.INF


func _walk_rain(h: SliceHero, dt: float) -> void:
	_plan(h)
	if _walk.is_empty() or not is_instance_valid(_walk.n):
		SliceGodFx.sign_of(h, "varuna", col("varuna"))
		SliceKeys.feel("varuna" if SliceKeys.FEEL.has("varuna") else "wave")
		lv.audio.play_at("ward", aim.spot, 0.0, 0.8)
		_walk = {"n": SliceWonder.cloud(lv, aim.spot, RAIN_R), "wet": 0.0, "last": Vector3.INF}
	var n: Node3D = _walk.n
	var p := n.global_position.move_toward(Vector3(aim.spot.x, n.global_position.y, aim.spot.z), CLOUD * dt)
	p.y = lerpf(p.y, maxf(lv.height_at(p.x, p.z), SliceCountry.WATER), clampf(dt * 5.0, 0.0, 1.0))
	n.global_position = p
	_walk.wet -= dt
	if _walk.wet <= 0.0 or p.distance_to(_walk.last) > 2.6:
		_walk.wet = 1.0
		if _walk.last == Vector3.INF or p.distance_to(_walk.last) > 1.6:
			if not lv.extras.any(func(q): return q.no_grass(p.x, p.z)):
				SliceDownpour.soak(lv, Vector3(p.x, lv.height_at(p.x, p.z), p.z), RAIN_R * 0.9, MUD_SECS)
			_muds.append({"at": p, "t": MUD_SECS, "had": []})
			_walk.last = p
		for d in lv.demons.duplicate():
			if _soaks(d, p):
				_cure(d, "fire")
				ail(d, "wet", 8.0)
				if not d in _muds[-1].had:
					_muds[-1].had.append(d)
					ail(d, "mud", 4.0)
		if lv.pieces:
			lv.pieces.rained(p, RAIN_R)
		_felt("varuna", p, RAIN_R)


func _end_walk() -> void:
	if not _walk.is_empty() and is_instance_valid(_walk.n):
		_walk.n.end()
	_walk = {}


func _cast_varuna(_h: SliceHero) -> bool:
	rain_on(aim.spot)
	_felt("varuna", aim.spot, RAIN_R)
	return true


# ------------------------------------------------------------------ Vishvakarma: stone
# He grows in three steps where the level's file says "grown": {"vishvakarma": n}. 1: one stone, and a new one takes the
# old one away. 2: five. 3: the button held makes a wall, which counts as two of the five. Elsewhere: STONES, no wall.
# "stone_heights" in the level's file: three other heights. A place can have its own rules for stones: stone_level(),
# stone_spot() and stands_on() in extra.gd.
const SIDE := 1.9
const WALL := Vector3(5.7, 2.6, 1.1) ## of the third step: across his way, up, along it
const WALL_COST := 2

var walling := false ## the button is held: the next one is a wall
var _take_back := {}
var _going: Array = [] ## the stones that fall if he raises this one now: they shimmer while he aims


func stones() -> Array:
	return _made.filter(func(m): return not m.leaf)


func stone_count() -> int:
	return STONES if not lv.plan.d.grown.has("vishvakarma") else 1 if grown("vishvakarma") == 1 else 5


func can_wall() -> bool:
	return lv.plan.d.grown.has("vishvakarma") and grown("vishvakarma") >= 3


func stone_heights() -> Array:
	return lv.plan.d.stone_heights if lv.plan.d.stone_heights.size() == 3 else HEIGHTS


## What the stones cost that stand, without those already falling.
func stones_used() -> int:
	return stones().reduce(func(n, m): return n + (0 if m.has("doom") else int(m.cost)), 0)


## Somebody of the level stands on it: it stays.
func stone_held(m: Dictionary) -> bool:
	return lv.extras.any(func(x): return x.stands_on(m))


## A stone or wall of his between two points? Then arrows, lances and threads of magic stop there.
func stone_between(a: Vector3, b: Vector3) -> Dictionary:
	for m in stones():
		if m.box.crosses(a, b):
			return m
	return {}


func _hold_wall(dt: float) -> void:
	_press += dt / maxf(Engine.time_scale, 0.01)
	if _press > 0.22 and not walling:
		walling = true
		lv.audio.play("click", -6.0, 0.7)
		SliceKeys.feel("vishvakarma" if SliceKeys.FEEL.has("vishvakarma") else "wave")


func _plan_vishvakarma(h: SliceHero) -> void:
	aim.point(REACH.vishvakarma, 0.0)
	var p := aim.spot
	_take_back = {}
	_going = []
	if not walling:
		for m in stones(): # pointing at one of his own: a click takes it away
			var q: Vector2 = m.box.local(p).abs()
			if not m.has("doom") and q.x < m.box.h.x * 1.1 and q.y < m.box.h.y * 1.1:
				aim.spot = Vector3(m.box.c.x, m.box.y1, m.box.c.y)
				_take_back = m
				if stone_held(m):
					aim.ok = false
					why = "Somebody is standing on it"
				return
	_yaw = atan2(aim.dir.x, aim.dir.z)
	var own := {}
	for x in lv.extras: # a place where stones fit in only one way: a broken road
		own = x.stone_spot(p, walling)
		if not own.is_empty():
			break
	var land := lv.height_at(p.x, p.z)
	if own.is_empty():
		var on := aim.on_top(p).y
		aim.spot.y = maxf(land, SliceCountry.WATER)
		if on > aim.spot.y + 0.8:
			aim.ok = false
			why = "Something stands there"
	else:
		aim.spot = own.at
		_yaw = own.yaw
		if own.get("no", "") != "":
			aim.ok = false
			why = own.no
	if aim.ok and absf(aim.spot.y - h.position.y) > 7.0:
		aim.ok = false
		why = "Too far up or down"
	var spare := stone_count() - stones_used() - (WALL_COST if walling else 1)
	for m in stones(): # the oldest make room
		if spare >= 0:
			break
		if m.has("doom"):
			continue
		if stone_held(m):
			if aim.ok:
				aim.ok = false
				why = "Somebody is still standing on your first stone"
			break
		_going.append(m)
		spare += int(m.cost)

var _yaw := 0.0 ## the way the next one looks


func _show_vishvakarma(_h: SliceHero) -> void:
	aim.area("ring", aim.spot if _take_back.is_empty() else Vector3(aim.spot.x, lv.height_at(aim.spot.x, aim.spot.z), aim.spot.z), {"far": 1.5})
	if _ghost == null:
		_ghost = _block(1.0, true)
		lv.add_child(_ghost)
	_ghost.visible = _take_back.is_empty()
	var high: float = WALL.y if walling else stone_heights()[height]
	_ghost.global_position = aim.spot
	_ghost.rotation.y = _yaw
	_ghost.scale = _ghost.scale.lerp(Vector3(WALL.x / SIDE, high, WALL.z / SIDE) if walling else Vector3(1, maxf(high, 0.06), 1), 0.35)
	(_ghost.get_child(0) as MeshInstance3D).material_override.set_shader_parameter("col", col() if aim.ok else Color(0.5, 0.5, 0.52))
	var click := "[s_attack]" if not SliceKeys.pad else "Let go of [s_gift]:"
	if not _take_back.is_empty():
		lv.tip = click + "  Take it back"
	elif stone_count() == 1:
		lv.tip = "%s  %s" % ["[wheel]" if not SliceKeys.pad else "[s_pick_up] [s_pick_down]", ["Low", "Middle", "High"][height]]
	else:
		lv.tip = "%s  %s   (%d of %d stones)" % ["[wheel]" if not SliceKeys.pad else "[s_pick_up] [s_pick_down]", "Wall" if walling else ["Low", "Middle", "High"][height], mini(stones_used(), stone_count()), stone_count()]
		if can_wall() and not walling:
			lv.tip += "    Hold [s_attack]  Wall"


func _hide_ghost() -> void:
	walling = false
	_going = []
	if is_instance_valid(_ghost):
		_ghost.queue_free()
	_ghost = null


const GHOST := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 col : source_color = vec4(1.0);
void fragment() {
	vec2 e = min(UV2, 1.0 - UV2);
	float edge = smoothstep(0.05, 0.02, min(e.x, e.y));
	float run = smoothstep(0.8, 1.0, fract(UV2.y * 3.0 - TIME * 0.8));
	ALBEDO = mix(col.rgb, vec3(1.0), 0.3 * edge) * 1.3;
	ALPHA = clamp(edge * 0.95 + 0.20 + run * 0.18, 0.0, 1.0);
}
"""

static var _ghost_shader: Shader


## The stone (wonder.gd), or the ghost of one while he aims. Its foot lies at 0.
func _block(high: float, ghost := false) -> Node3D:
	var n := Node3D.new()
	if ghost:
		if _ghost_shader == null:
			_ghost_shader = Shader.new()
			_ghost_shader.code = GHOST
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var s := SIDE * 0.5
		var c := [Vector3(-s, 0, -s), Vector3(s, 0, -s), Vector3(s, 0, s), Vector3(-s, 0, s)]
		var up := Vector3(0, high, 0)
		for i in 4:
			var a: Vector3 = c[i]
			var b: Vector3 = c[(i + 1) % 4]
			for q in [[a, 0, 0], [b, 1, 0], [b + up, 1, 1], [a, 0, 0], [b + up, 1, 1], [a + up, 0, 1]]:
				st.set_uv2(Vector2(q[1], q[2]))
				st.add_vertex(q[0])
		for q in [[0, 0, 0], [1, 1, 0], [2, 1, 1], [0, 0, 0], [2, 1, 1], [3, 0, 1]]:
			st.set_uv2(Vector2(q[1], q[2]))
			st.add_vertex(c[q[0]] + up)
		var m := ShaderMaterial.new()
		m.shader = _ghost_shader
		SliceGlory.put(n, st.commit(), m)
		return n
	return SliceWonder.stone_block(lv, high, SIDE, SIDE)


func _cast_vishvakarma(h: SliceHero) -> bool:
	if not _take_back.is_empty():
		_crumble(_take_back)
		return true
	var p := aim.spot
	var wall := walling
	walling = false
	var size := WALL if wall else Vector3(SIDE, stone_heights()[height], SIDE)
	var high := size.y
	var land := lv.height_at(p.x, p.z)
	if p.y - land > 0.1: # it stands on the bed of the water, or on the ground of a gap
		high += p.y - land
		p.y = land
	for m in _going:
		m.doom = 0.9
		m.t = 5.0
	_going = []
	var n := SliceWonder.stone_block(lv, high, size.x, size.z)
	lv.add_child(n)
	n.position = p - Vector3(0, high, 0)
	n.rotation.y = _yaw
	var b := lv.world.add_box(Vector2(p.x, p.z), Vector2(size.x, size.z) * 0.5, _yaw, p.y - 0.6, p.y + 0.02)
	lv.world.raised.append(b)
	_made.append({"box": b, "node": n, "t": 99.0, "leaf": false, "low": p.y, "high": high, "age": 0.0, "wall": wall, "cost": WALL_COST if wall else 1})
	SliceWonder.stone_rises(lv, p, size.x, size.z, _yaw)
	lv.audio.play_at("slam", p, 0.0, 0.7)
	lv.kick(0.3)
	for d in _round(p, 2.4 if wall else 1.2, 1.6):
		if absf(b.local(d.position).y) < size.z * 0.5 + 1.0:
			_blow(d, 22.0, p + (h.position - p) * 0.1, 3.0, "launch", 30.0)
	_felt("vishvakarma", p, 1.5)
	return true


func _tick_stones(dt: float) -> void:
	var h := lv.hero
	for m in stones():
		if not is_instance_valid(m.node):
			continue
		m.age += dt
		if m.age < 0.75:
			var k := clampf(m.age / 0.38, 0.0, 1.0)
			var up: float = 1.0 - pow(1.0 - k, 2.6)
			var top: float = m.low + m.high * up
			var q: Vector2 = m.box.local(h.position).abs()
			if q.x < m.box.h.x + 0.25 and q.y < m.box.h.y + 0.25 and h.mover.state != "climb" and h.position.y < top + 0.05 and h.position.y > m.low - 0.6: # it lifts him
				h.mover.pos.y = top
				h.position.y = top
				h.mover.vel.y = maxf(h.mover.vel.y, 0.0)
			m.box.y1 = top
			m.node.position.y = m.low - m.high * (1.0 - up)
			SliceWonder.set_glow(m.node, 1.0 - smoothstep(0.3, 0.7, m.age))
		elif m in _going or m.get("lit", false): # this one goes for the next
			m.lit = m in _going
			SliceWonder.set_glow(m.node, 0.35 + 0.25 * sin(m.age * 9.0) if m.lit else 0.0)
		if m.has("doom") and not stone_held(m): # it shakes before it falls
			m.doom -= dt
			m.node.rotation.z = sin(m.age * 55.0) * 0.012
			if randf() < dt * 20.0:
				SliceBits.of(lv).throw("shard", 2, m.node.position + Vector3(0, m.high * 0.7, 0), {"spread": 90.0, "speed": [0.5, 2.0], "round": 0.9, "fall": 13.0, "life": [0.6, 0.9], "size": [0.05, 0.14], "colours": [Color(0.5, 0.42, 0.32)]})
			if m.doom <= 0.0:
				_crumble(m)


func _crumble(m: Dictionary) -> void:
	if not m in _made:
		return
	var at := Vector3(m.box.c.x, m.low, m.box.c.y)
	SliceWonder.stone_falls(lv, at, m.box.h.x * 2.0, minf(m.high, 4.0))
	lv.audio.play_at("slam", at, -4.0, 0.9)
	_unmake(m)


# ------------------------------------------------------------------ the Ocean: the tide
func by_sea(p: Vector3) -> bool:
	return lv.sea != null and lv.world.country.wet(p.x, p.z) > -30.0


func _surge() -> SliceSurge:
	for m in lv.missions:
		if m is SliceSurge and not m.done and lv.hero.position.distance_to(Vector3(m.d.at[0], lv.hero.position.y, m.d.at[1])) < 16.0 and m.parts(lv.hero.position, aim.dir):
			return m
	return null


func _plan_ocean(h: SliceHero) -> void:
	aim.point(REACH.ocean, 1.0)
	_band = {}
	if _surge() or not _bay().is_empty():
		return
	if not by_sea(h.position):
		aim.ok = false
		why = "Only by the sea: Saagara must hear you"
		return
	var c := lv.world.country
	var p := aim.spot
	const E := 2.0
	var out := Vector3(c.wet(p.x + E, p.z) - c.wet(p.x - E, p.z), 0, c.wet(p.x, p.z + E) - c.wet(p.x, p.z - E))
	out = out.normalized() if out.length() > 0.01 else Vector3.LEFT
	var shore := p
	for i in 60: # from the place he points to, down to the water
		if lv.height_at(shore.x, shore.z) < SliceCountry.WATER - 0.1:
			break
		shore += out * 0.5
	if lv.height_at(shore.x, shore.z) >= SliceCountry.WATER - 0.1:
		aim.ok = false
		why = "The tide does not come so far"
		return
	var from := shore + out * 3.5
	var far := clampf((p - from).length() + 3.0, 9.0, 26.0) if (p - from).dot(out) < 0.0 else 9.0
	_band = {"from": Vector3(from.x, SliceCountry.WATER, from.z), "way": -out, "far": far}
	var side := out.cross(Vector3.UP)
	aim.prey = lv.demons.filter(func(d):
		if not _alive(d):
			return false
		var to: Vector3 = d.position - from
		return to.dot(-out) > -2.0 and to.dot(-out) < far + d.radius and absf(to.dot(side)) < TIDE_HALF + d.radius)

var _band := {}


## The bay whose water he would move here (bay.gd).
func _bay() -> Dictionary:
	return lv.pieces.tide.here(lv.hero.position) if lv.pieces else {}


func _show_ocean(h: SliceHero) -> void:
	if not _band.is_empty():
		aim.area("lane", _band.from, {"far": _band.far, "wide": TIDE_HALF * 2.0}, _band.way)
	elif aim.ok:
		aim.area("lane", h.position, {"far": 14.0, "wide": 3.4}, aim.dir)
	else:
		aim.area("ring", aim.spot, {"far": 2.0})


func _cast_ocean(h: SliceHero) -> bool:
	lv.audio.play_at("ward", h.position, 1.0, 0.6)
	if _band.is_empty() and _surge() == null:
		lv.pieces.tide.call_(_bay())
		wait["ocean"] = 2.6
		return true
	if _band.is_empty():
		used.emit("ocean", h.position, aim.dir, 9.0)
		return true
	_end_tide()
	_tide = _band.duplicate()
	_tide.merge({"t": 0.0, "at": -9.0, "hit": {}, "node": null, "water": SliceCountry.WATER, "wash": 0.0})
	lv.audio.play_at("swing2", _tide.from, 2.0, 0.3)
	return true


const DRAWN := 1.1 ## seconds in which the sea draws back
const RUNS := 12.5 ## metres a second the wave runs

## First the water goes out and drags at their feet, then it comes back, higher
## than before, runs up the beach over them, and takes them with it as it sinks.
func _tick_tide(dt: float) -> void:
	if _tide.is_empty():
		return
	var q := _tide
	var way: Vector3 = q.way
	var side := way.cross(Vector3.UP)
	q.t += dt
	var b := SliceBits.of(lv)
	const FOAM := [Color(0.86, 0.95, 0.95), Color(0.60, 0.82, 0.84)]
	var low := 0.0
	if q.t < DRAWN:
		low = smoothstep(0.0, DRAWN, q.t)
		for d in _in_band(q, -4.0, q.far * 0.6):
			if not d is SliceBoss:
				d._slide = d._slide.lerp(-way * 5.0, dt * 6.0) # the undertow
				d.slowed = maxf(d.slowed, 0.3)
	else:
		low = 1.0 - smoothstep(DRAWN, DRAWN + 0.7, q.t)
		if q.node == null:
			q.node = SliceGlory.roller(lv, TIDE_WIDE * 1.15)
			q.node.rotation.y = atan2(way.x, way.z)
			q.wash_on = SliceGlory.wash(lv, q.from, way, TIDE_WIDE * 1.1, q.far)
			lv.audio.play_at("slam", q.from, 0.0, 0.5)
		var ends: float = q.far + 1.0
		var slows := 1.0 - 0.75 * smoothstep(ends - 5.0, ends, q.at)
		q.at += RUNS * slows * dt
		var left: float = clampf((ends - q.at) / 3.0, -0.8, 1.0) if q.at < ends else -(q.at - ends) * 0.8
		var p: Vector3 = q.from + way * minf(q.at, ends)
		p.y = maxf(lv.height_at(p.x, p.z), q.water) - 0.15
		q.node.global_position = q.node.global_position.lerp(p, 0.6) if q.t > DRAWN + 0.05 else p
		q.node.global_position = Vector3(p.x, q.node.global_position.y, p.z)
		SliceGodFx.sea_level(q.node, left, q.t - DRAWN + 0.25)
		var wm := (q.wash_on as MeshInstance3D).material_override as ShaderMaterial
		wm.set_shader_parameter("front", minf(q.at, ends) + 0.6)
		wm.set_shader_parameter("wet", minf(q.at, ends) + 0.4)
		q.wash -= dt
		if q.wash <= 0.0 and left > -0.2:
			q.wash = 0.05
			lv.kick(0.10)
			for i in 3:
				var at := p + side * randf_range(-0.5, 0.5) * TIDE_WIDE
				b.throw("drop", 9, at + Vector3(0, 1.8, 0), {"dir": way + Vector3.UP, "spread": 34.0, "speed": [2.5, 7.5], "round": 0.7, "fall": 13.0, "life": [0.5, 1.1], "size": [0.05, 0.14], "long": 0.8, "colours": FOAM})
				b.throw("puff", 2, at + way * 1.6 + Vector3(0, 0.3, 0), {"dir": way, "spread": 40.0, "speed": [1.0, 4.0], "round": 0.6, "fall": 1.0, "drag": 1.5, "life": [0.5, 1.0], "size": [0.25, 0.6], "colours": [Color(0.86, 0.95, 0.95)]})
		for d in _in_band(q, -6.0, q.at + 1.9): # all the water there is, not only its crest: nobody slips behind it
			if not q.hit.has(d):
				q.hit[d] = true
				_free(d)
				ail(d, "wet", 9.0)
				_blow(d, 42.0, d.position - way, 2.4, "" if d is SliceBoss else "down", 40.0)
				lv.audio.play_at("slam", d.position, -5.0, 1.0)
			if _alive(d) and not d is SliceBoss and q.at < ends:
				_carry(d, way, minf(q.at, ends) + 0.7 - (d.position - q.from).dot(way), RUNS * slows, dt)
		for r in lv.bolts:
			var to: Vector3 = r.node.global_position - q.from
			if absf(to.dot(way) - q.at) < 2.0 and absf(to.dot(side)) < TIDE_HALF and to.y < 3.0:
				r.life = 0.0
		var h := lv.hero
		var me := h.position - (q.from as Vector3)
		if absf(me.dot(way) - q.at) < 1.6 and absf(me.dot(side)) < TIDE_HALF and h.position.y < p.y + 2.0:
			h.mover.shove(way * 5.0 * dt) # it knows him, and only pushes
		if q.at > ends + 1.0: # and it sinks back, with whoever it holds
			for d in q.hit:
				if _alive(d) and not d is SliceBoss and not d.heavy():
					d._slide = -way * 9.0
			_felt("ocean", q.from + way * q.far * 0.5, q.far * 0.5 + 1.0)
			return _end_tide()
	_water(q.water - 0.95 * low + 0.35 * smoothstep(DRAWN + 0.3, DRAWN + 1.0, q.t) * (1.0 - smoothstep(DRAWN + 1.4, DRAWN + 2.4, q.t)))


## The crest takes him along, whatever he was doing: he is moved with it, never left for it to run through.
func _carry(d: SliceDemon, way: Vector3, behind: float, speed: float, dt: float) -> void:
	if behind <= 0.0:
		return
	var to := d.position + way * minf(behind, maxf(speed * 2.0, 8.0) * dt)
	var p: Vector3 = lv.world.walk(d.position, to, d.radius).p # rocks and walls stay solid
	p.y = maxf(d.position.y, lv.world.floor_at(Vector3(p.x, d.position.y, p.z), 0.8, false).y)
	d.position = p
	d._slide = Vector3.ZERO
	if d.state == "launched":
		d.fly = Vector3(way.x * speed, minf(d.fly.y, 3.0), way.z * speed)


func _in_band(q: Dictionary, a: float, z: float) -> Array:
	var side: Vector3 = (q.way as Vector3).cross(Vector3.UP)
	return lv.demons.filter(func(d):
		if not _alive(d) or d.position.y > q.water + 6.0:
			return false
		var to: Vector3 = d.position - q.from
		return to.dot(q.way) > a and to.dot(q.way) < z and absf(to.dot(side)) < TIDE_HALF + d.radius)


func _water(y: float) -> void:
	SliceCountry.WATER = y
	if lv.sea:
		lv.sea.position.y = y


func _end_tide() -> void:
	if _tide.is_empty():
		return
	_water(_tide.water)
	if is_instance_valid(_tide.node):
		_tide.node.queue_free()
	if is_instance_valid(_tide.get("wash_on")): # it runs back down the sand
		var n: MeshInstance3D = _tide.wash_on
		var m := n.material_override as ShaderMaterial
		var top: float = _tide.far + 1.6
		var tw := n.create_tween()
		tw.tween_method(func(v: float) -> void: m.set_shader_parameter("front", v), top, -3.0, 1.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_method(func(v: float) -> void: m.set_shader_parameter("wet", v), top, -6.0, 3.0)
		tw.tween_callback(n.queue_free)
	_tide = {}
