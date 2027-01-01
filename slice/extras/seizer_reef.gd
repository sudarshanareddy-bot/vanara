extends SliceExtra
## The Shadow Seizer in her own sea (The Stolen Shadows): no ring, no arena. A chain of rocks leads out from the beach, and the
## sea she draws up behind her covers them one after another. She never leaves the water; blows do not reach her until
## a fire between her and him turns his shadow away: then she grasps at the light and falls across his rock.
## Three steps "solve", each opened by a "flag" called "f_<step>":
##   reach   three small rocks, one fire each, every one with a new trick (one bowl; a false fire behind him; she changes sides)
##   stand   the wide rock: the shadows she stole stand up and come for him; no blow hurts them, the ring of light sends them home
##   depth   the long last rock: her arms break down on it, she reaches from either end; at last he throws her the great fire
##   steps: the ids in that order     rocks: [{"way": [[x, z, metres above the sea, radius], ...], "sea": how far the sea has risen
##   when he stands on it, "seats": [[x, z], ...] where she rises}]     fires: id of the extra "fires" with the bowls
##   false: the bowl (a pyre) that burns behind him on the second rock    entry: [x, z], where he goes out from the beach

const SHADOWS := preload("res://slice/extras/shadows.gd")
const LANDINGS := preload("res://slice/extras/landings.gd")
const HP := 1500.0
const TALL := 5.4
const FLOORS := [0.88, 0.76, 0.62] ## on each of the first rocks she can lose so much and no more: then the sea rises
const AFTER_SHADES := 0.36
const LAST := [0.24, 0.12, 0.05]
const HOLE := 4.7 ## metres of her under the water
const SHADES := [2, 3, 3]

var part := "" ## "", or the step he is at
var rock := 0
var state := "away" ## away, comes, reaches, lies, dives, slams, rests, wave, dies
var hp := 1.0
var t := 0.0
var her: Node3D
var _v: SliceVanara
var _cast: SliceExtra
var _c := {} ## his own shadow
var _seat := Vector3.ZERO
var _goal_y := 0.0
var _fires: SliceExtra
var _marks: Array = []
var _shades: Array = [] ## {n, state, t, lit}
var _freed := 0
var _wave_n := 0
var _slams := 0
var _turned := false
var _told := {}
var _home: Array = [] ## golden shadows on their way to the shore
var _wet := 0.0
var _round := 0
var _stood := -1 ## the rock he last stood on, on the way out


func first() -> Dictionary:
	return {"steps": ["reef", "shades", "depth"], "rocks": [], "fires": "", "false": "", "entry": [0, 0]}


func shape(w: SliceWorld) -> void:
	var rough := FastNoiseLite.new()
	rough.seed = 41
	rough.frequency = 0.12
	for q: Dictionary in d.rocks:
		var way: Array = q.way
		for i in maxi(way.size() - 1, 1):
			var a: Array = way[i]
			var b: Array = way[mini(i + 1, way.size() - 1)]
			var pa := Vector2(a[0], a[1])
			var pb := Vector2(b[0], b[1])
			var r: float = maxf(a[3], b[3]) + 5.0
			for z in range(maxi(int(minf(pa.y, pb.y) - r), w.z0), mini(int(maxf(pa.y, pb.y) + r), w.z0 + w.deep) + 1):
				for x in range(maxi(int(minf(pa.x, pb.x) - r), w.x0), mini(int(maxf(pa.x, pb.x) + r), w.x0 + w.wide) + 1):
					var p := Vector2(x, z)
					var on_it := Geometry2D.get_closest_point_to_segment(p, pa, pb) if pa != pb else pa
					var past := p.distance_to(on_it) - lerpf(a[3], b[3], on_it.distance_to(pa) / maxf(pa.distance_to(pb), 0.01)) + rough.get_noise_2d(x * 1.9, z * 1.9) * 2.0
					if past > 2.4:
						continue
					var y: float = SliceCountry.WATER + float(a[2]) + rough.get_noise_2d(x * 2.0, z * 2.0) * 0.16
					var at := (z - w.z0) * (w.wide + 1) + x - w.x0
					w.heights[at] = maxf(w.heights[at], lerpf(y, SliceCountry.BED, smoothstep(0.0, 2.4, past)))


func carries(x: float, z: float) -> bool:
	return keeps_clear(x, z)


func keeps_clear(x: float, z: float) -> bool:
	return _rock_at(Vector3(x, 0, z), 1.5) >= 0


func no_trees(x: float, z: float) -> bool:
	return keeps_clear(x, z)


## Which rock this place lies on, -1: none.
func _rock_at(p: Vector3, more := 0.8) -> int:
	for i in d.rocks.size():
		if _off(i, p) < more:
			return i
	return -1


func _off(i: int, p: Vector3) -> float:
	var at := Vector2(p.x, p.z)
	var best := INF
	var way: Array = d.rocks[i].way
	for k in way.size():
		var a: Array = way[k]
		var b: Array = way[mini(k + 1, way.size() - 1)]
		var on_it := Geometry2D.get_closest_point_to_segment(at, Vector2(a[0], a[1]), Vector2(b[0], b[1])) if k + 1 < way.size() else Vector2(a[0], a[1])
		best = minf(best, at.distance_to(on_it) - float(a[3]))
	return best


func _mid(i: int) -> Vector3:
	var way: Array = d.rocks[i].way
	var s := Vector3.ZERO
	for q in way:
		s += Vector3(q[0], 0, q[1])
	s /= way.size()
	return lv.ground([s.x, s.z])


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	for x in lv.extras:
		if x.id == d.fires:
			_fires = x
	her = Node3D.new()
	add_child(her)
	her.scale = Vector3.ONE * TALL
	_v = SliceVanara.new()
	_v.set_meta("who", "r_seizer")
	her.add_child(_v)
	_v.setup("runner")
	var glow := SliceGlory.put(her, SliceGlory.quad(2.6), SliceGlory._glow(Color(0.10, 0.75, 0.70, 0.55)))
	glow.position = Vector3(0, 1.2, -0.25)
	var lamp := OmniLight3D.new() # so that she is seen against the dark sea
	lamp.light_color = Color(0.35, 1.0, 0.9)
	lamp.light_energy = 2.2
	lamp.omni_range = 11.0
	lamp.position = Vector3(0, 1.6, 0.9)
	her.add_child(lamp)
	her.visible = false
	_cast = SHADOWS.new()
	_cast.lv = lv
	_cast.d = _cast.first()
	add_child(_cast)
	_c = _cast.caster(lv.hero)
	_c.mesh.visible = false
	_goal_y = _base()


func _base() -> float:
	return lv.plan.realm.level


func _step(name_: String) -> SliceTask:
	for m in lv.missions:
		if m.id == name_:
			return m
	return null


func _find_part() -> String:
	for p in d.steps:
		var m := _step(p)
		if m and not m.done:
			return p if not m.waits() else ""
	return "over"


func _flag(up: Vector3) -> void:
	for x in lv.extras:
		if x.id == "f_" + part:
			x.global_position = up


func _finish_part() -> void:
	for x in lv.extras:
		if x.id == "f_" + part and not x.on:
			x.finish()


func _goal(words: String) -> void:
	var m := _step(part)
	if m:
		m.d.goal = words


func _say(what: String, words: String, gap := 25.0) -> void:
	if lv.elapsed - float(_told.get(what, -999.0)) > gap:
		_told[what] = lv.elapsed
		lv.hud.toast(words)


func _set_state(s: String) -> void:
	state = s
	t = 0.0


func _clip(name_: String, speed := 1.0) -> void:
	if _v.anim and _v.anim.has_animation(name_):
		_v.play_action(name_, speed, 0.15)


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	SliceCountry.WATER = move_toward(SliceCountry.WATER, _goal_y, 0.22 * dt)
	if lv.sea:
		lv.sea.position.y = SliceCountry.WATER
	_fly_home(dt)
	var now := _find_part()
	if now != part:
		part = now
		_begin_part()
	if part == "" or part == "over":
		if state == "dies":
			_dying(dt)
		return
	t += dt
	_marks_tick(dt)
	_keep_dry(dt)
	if state == "away":
		_walk_out()
		return
	_bar()
	_stay_in(dt)
	match state:
		"comes": _comes(dt)
		"reaches": _reaches(dt)
		"lies": _lies(dt)
		"dives": _dives(dt)
		"wave": _wave(dt)
		"shades": _shades_tick(dt)
		"slams": _slams_tick(dt)
		"last": _last(dt)
		"dies": _dying(dt)


func _bar() -> void:
	lv.hud.boss_goal = true
	lv.hud.boss_bar("Chhayagrahi, the Shadow Seizer", hp, d.steps.find(part) > 0)


func _begin_part() -> void:
	_c.mesh.visible = false
	var i: int = d.steps.find(part)
	if part == "over" or i < 0:
		if part == "over" and state != "dies":
			_goal_y = _base()
			her.visible = false
		return
	var stands := _rock_at(lv.hero.position)
	_to_start(i)
	if i > 0 and stands == rock - 1: # straight on: the sea rises behind him and he leaps to the next rock
		_set_state("wave")
		_goal_y = _base() + float(d.rocks[rock].sea)
		lv.hud.toast("The sea rises over this rock! Leap to the next one")


## The part begins (again): the sea stands so that he can walk out to its rock.
func _to_start(i: int) -> void:
	_set_state("away")
	her.visible = false
	hp = [1.0, FLOORS[-1], AFTER_SHADES][i]
	rock = [0, 3, 4][i]
	_goal_y = _base() + (0.35 if i > 0 else 0.0)
	_round = 0
	_wave_n = 0
	_freed = 0
	for s in _shades:
		s.n.queue_free()
	_shades.clear()
	_douse()


func _walk_out() -> void:
	lv.hud.boss_bar("", -1.0, false)
	var h := lv.hero
	var at := _rock_at(h.position)
	if h.mover.grounded(): # in the air and in the water the next rock stays the next
		_stood = at
	var next := clampi(_stood + 1, 0, rock)
	_flag(_mid(next) + Vector3(0, 1.6, 0))
	_goal("Leap out over the rocks to where the water is black" if rock > 0 else "Go out to the first rock in the sea")
	if at == rock and h.mover.grounded() and _off(rock, h.position) < -0.8:
		_arrive()


func _arrive() -> void:
	_goal_y = _base() + float(d.rocks[rock].sea)
	_turned = false
	_slams = 0
	_douse()
	if part == d.steps[1]:
		_set_state("shades")
		her.visible = false
		lv.audio.play("wardrum", -4.0)
		lv.hud.toast("The shadows she has stolen stand up")
		return
	if part == d.steps[2]:
		_set_state("slams")
		_rise(_seat_of(0))
	else:
		_set_state("comes")
		_rise(_seat_of(0))


func _seat_of(i: int) -> Vector3:
	var s: Array = d.rocks[rock].seats
	return Vector3(s[i % s.size()][0], 0, s[i % s.size()][1])


func _rise(at: Vector3) -> void:
	_seat = at
	her.visible = true
	her.position = Vector3(at.x, SliceCountry.WATER - 8.5, at.z)
	_look()
	SliceFx.splash(lv, Vector3(at.x, SliceCountry.WATER, at.z), 4.0)
	lv.audio.play_at("roar", at, 0.0, 0.6)
	_clip("Boss_Roar")


func _look() -> void:
	var to: Vector3 = lv.hero.position - her.position
	her.rotation = Vector3(0, atan2(to.x, to.z), 0)


func _swim_to(dt: float) -> void:
	var y := SliceCountry.WATER - HOLE + sin(lv.elapsed * 1.3) * 0.15
	her.position = her.position.move_toward(Vector3(_seat.x, y, _seat.z), 7.0 * dt)
	_look()


func _comes(dt: float) -> void:
	_swim_to(dt)
	_flag(her.position + Vector3(0, 6.0, 0))
	_goal("She wants your shadow. Look which way it falls")
	if t > (2.0 if _round == 0 else 1.2):
		_reach()


# ------------------------------------------------------------------ she reaches for his shadow
func _reach() -> void:
	_set_state("reaches")
	_c.mesh.visible = true
	if rock == 1 and d["false"] != "": # the false fire behind him burns again each time
		_fires._light(_fires.bowls[d["false"]], true)
	_clip("Boss_Cast", 0.6)
	lv.audio.play_at("roar", her.position, -4.0, 0.45)
	_round += 1


func _secs() -> float:
	return (9.0 if _round <= 1 else 7.5) + (2.0 if part == d.steps[2] else 0.0)


func _reaches(dt: float) -> void:
	_swim_to(dt)
	var h := lv.hero
	var to := Vector2(her.position.x - h.position.x, her.position.z - h.position.z)
	_cast.d.dusk = rad_to_deg(atan2(to.x, to.y))
	_cast.d.long = minf(to.length(), 14.0) * clampf(t / 2.0, 0.2, 1.0)
	_cast.follow(_c, dt)
	_c.held = _to_her(to)
	if rock == 2 and part == d.steps[0] and not _turned and t > 3.2: # under the water to the other side
		_turned = true
		SliceFx.splash(lv, Vector3(her.position.x, SliceCountry.WATER, her.position.z), 3.0)
		_rise(_seat_of(1))
		_say("side", "She has changed sides! Light the other fire", 0.0)
		t = 1.0
	_teach()
	if "quick" in OS.get_cmdline_user_args(): # only for a picture of her on the rock
		return _fall_over()
	if t < _secs():
		return
	_c.mesh.visible = false
	var ring := _ring_on()
	if ring:
		_say("ring", "In the ring she finds no shadow. But only a fire beside you will make her fall", 0.0)
		_rest()
	elif _to_her(to):
		_drag()
	else:
		_fall_over()


func _to_her(to: Vector2) -> bool:
	return _c.long > 1.0 and (_c.way as Vector2).dot(to.normalized()) > 0.3


func _ring_on() -> bool:
	return _c.long < 1.2


func _bowl() -> Dictionary: ## the bowl that stands between her and this rock
	var best := {}
	var least := INF
	for b in _fires.bowls.values():
		if b.id == d["false"] or _off(rock, _fires.top(b)) > 1.0:
			continue
		var far: float = _fires.top(b).distance_to(_seat)
		if far < least:
			least = far
			best = b
	return best


func _teach() -> void:
	var b := _bowl()
	if b.is_empty():
		return
	var at: Vector3 = _fires.top(b)
	_flag(at + Vector3(0, 1.2, 0))
	if not b.burns and at.distance_to(lv.hero.position) > 14.0:
		_goal("Run to the bowl at her end of the rock")
	elif not b.burns:
		_goal("Light the fire on her side of the rock")
		lv.tip = LANDINGS.throw_words() + ":  light the bowl between you and her"
	elif _c.held:
		_goal("Stand close to the fire, so that it is between you and her")
		lv.tip = "Go closer to the bowl you lit: the nearest fire throws your shadow"
	else:
		_goal("Your shadow falls away from her. Stay there")
		lv.tip = "Stay here until she grasps at the light"


func _rest() -> void:
	_set_state("comes")
	_douse()


func _drag() -> void:
	var h := lv.hero
	var to := ((her.position - h.position) * Vector3(1, 0, 1)).normalized()
	h.invuln = 0.0
	h.take_hit(16.0, her.position, true)
	if not h.dead:
		h.knock(-to)
	SliceGlory.wash(lv, Vector3(her.position.x, SliceCountry.WATER, her.position.z), -to, 7.0, 12.0)
	lv.audio.play_at("slam", h.position, 0.0, 0.6)
	_say("drag", "She had your shadow. Next time light the bowl between you and her", 0.0)
	_rest()


## She closes her hand on the light and falls across the rock.
func _fall_over() -> void:
	_set_state("lies")
	_v.stop_action()
	_v.play_clip("idle", 0.3, 0.5)
	lv.hud.toast("She grasps at the light and falls! Strike!")
	lv.audio.play_at("slam", her.position, 3.0, 0.5)
	lv.kick(0.45)
	SliceFx.splash(lv, Vector3(her.position.x, SliceCountry.WATER, her.position.z), 5.0)


## Where her body meets the edge of the rock, and the way she lies.
func _edge() -> Array:
	var m := _mid(rock)
	var from := Vector3(her.position.x, m.y, her.position.z)
	var h := lv.hero.position
	var aim := Vector3(h.x, m.y, h.z) if _off(rock, h) < 0.0 else m
	var way := (aim - from).normalized()
	var p := from
	for i in 60:
		if _off(rock, p) < 0.6:
			break
		p += way * 0.4
	return [p + Vector3(-way.z, 0, way.x) * 1.7, way] # beside the bowl, not across it


var _lie := []


func _lies(dt: float) -> void:
	if t <= dt * 1.5:
		_lie = _edge()
	var k := smoothstep(0.0, 0.55, t)
	var back := smoothstep(6.3, 7.0, t)
	var on_it: Vector3 = _lie[0]
	var way: Vector3 = _lie[1]
	her.position = her.position.lerp(Vector3(on_it.x - way.x * 1.8, on_it.y - 1.3, on_it.z - way.z * 1.8), clampf(dt * 8.0, 0.0, 1.0))
	her.rotation = Vector3(0.0, atan2(way.x, way.z), 0.0)
	_v.rotation.x = 1.12 * k * (1.0 - back)
	_v.play_clip("idle", 0.3, 0.5)
	_flag(on_it + way * 2.0 + Vector3(0, 2.2, 0))
	_goal("Strike her while she lies on the rock")
	lv.tip = "[s_attack]  Strike her"
	if hp <= _floor() + 0.001:
		_scream()
	elif t > 7.0:
		_v.rotation.x = 0.0
		_set_state("dives")


func _floor() -> float:
	if part == d.steps[0]:
		return FLOORS[rock]
	return LAST[mini(_wave_n, LAST.size() - 1)]


func struck(h: SliceHero, c: Dictionary) -> void:
	if state == "lies" and _lie.size() == 2:
		var a: Vector3 = _lie[0]
		var b: Vector3 = a + _lie[1] * 5.6
		var p := h.position + h.forward() * 0.6
		var near := Geometry3D.get_closest_point_to_segment(p, a, b)
		if Vector2(near.x - p.x, near.z - p.z).length() < float(c.get("range", 2.0)) + 1.0:
			hp = maxf(hp - float(c.get("dmg", 12.0)) / HP, _floor())
			var at := near + Vector3(0, 1.2, 0)
			SliceFx.burst(lv, at, "sparks", Vector3.UP, 1.2)
			SliceBits.of(lv).throw("glow", 14, at, {"spread": 90.0, "speed": [2.0, 6.0], "fall": 5.0, "life": [0.3, 0.7], "size": [0.05, 0.11], "colours": [Color(0.5, 2.2, 1.9), Color(0.2, 0.9, 1.4)]})
			lv.audio.play_at("hit2", at, 1.0, 0.8)
			lv.kick(0.12)
	elif state == "shades":
		for s in _shades:
			if s.state != "home" and s.n.position.distance_to(h.position + h.forward() * 0.8) < 2.6:
				s.push = (s.n.position - h.position).normalized() * 7.0
				_say("shade", "Blows only drive the shadows back. Light sends them home", 12.0)


func _scream() -> void:
	_v.rotation.x = 0.0
	her.rotation.x = 0.0
	lv.audio.play_at("roar", her.position, 3.0, 0.8)
	lv.progress.want()
	if part == d.steps[0] and rock < 2:
		_set_state("wave")
		rock += 1
		_goal_y = _base() + float(d.rocks[rock].sea)
		lv.hud.toast("She draws the sea up behind her! Leap to the next rock")
		lv.kick(0.4)
	elif part == d.steps[0]:
		_sinks()
		_finish_part()
	else:
		_wave_n += 1
		if _wave_n >= LAST.size():
			_begin_last()
		else:
			_set_state("dives")


func _sinks() -> void:
	SliceFx.splash(lv, Vector3(her.position.x, SliceCountry.WATER, her.position.z), 4.0)
	her.visible = false
	_c.mesh.visible = false


## Down, and up again at another place.
func _dives(dt: float) -> void:
	her.position.y -= 6.0 * dt
	if t < 1.1:
		return
	_douse()
	_slams = 0
	_turned = false
	_rise(_seat_of(0) if part == d.steps[0] else _seat_of(0))
	_set_state("comes" if part == d.steps[0] else "slams")


func _wave(dt: float) -> void:
	her.position.y -= 5.0 * dt
	var at := _mid(rock)
	_flag(at + Vector3(0, 1.6, 0))
	_goal("The sea is covering this rock. Leap to the next one")
	lv.tip = "[s_jump]  twice:  leap over to the next rock"
	if lv.hero.mover.grounded() and _off(rock, lv.hero.position) < -0.6:
		_round = 0
		_arrive()


func _douse() -> void:
	if _fires == null:
		return
	for b in _fires.bowls.values():
		if b.burns:
			_fires._dark(b)
	if state != "away":
		SliceFx.splash(lv, _mid(rock) + Vector3(0, 0.2, 0), 2.5)


# ------------------------------------------------------------------ nobody is lost in the water
func _keep_dry(dt: float) -> void:
	var h := lv.hero
	var deep := SliceCountry.WATER - h.position.y
	if state != "away" and h.mover.grounded() and h.position.x < float(d.entry[0]) + 2.0: # he is back on the beach: from here once more
		return _to_start(d.steps.find(part))
	if h.dead or state == "away" or not (h.mover.state == "swim" or deep > 0.9):
		_wet = 0.0
		return
	_wet += dt
	if _wet < (2.6 if state == "wave" else 0.7): # when he leaps he may swim the last strokes himself
		return
	_wet = 0.0
	_back_on(6.0)


func _back_on(hurts: float) -> void:
	var h := lv.hero
	var p := h.position
	SliceFx.splash(lv, Vector3(p.x, SliceCountry.WATER, p.z), 2.4)
	h.take_hit(hurts, p, true)
	if h.dead:
		return
	var m := _mid(rock)
	var way := (m - p) * Vector3(1, 0, 1)
	var on_it := p
	for i in 80:
		if _off(rock, on_it) < -1.4:
			break
		on_it += way.normalized() * 0.4
	h.position = lv.ground([on_it.x, on_it.z])
	h.mover.place(h.position)
	_say("back", "A wave throws you back onto the rock", 6.0)


## Rocks the sea has covered carry nobody any more.
func _stay_in(dt: float) -> void:
	if state == "wave" or not lv.hero.mover.grounded():
		return
	if _off(rock, lv.hero.position) > 1.6:
		_wet += dt * 2.0
		if _wet > 1.0:
			_wet = 0.0
			_back_on(4.0)


# ------------------------------------------------------------------ second part: the stolen shadows
func _shade(at: Vector3) -> void:
	var v := SliceVanara.new()
	v.set_meta("who", ["hillman1", "worker1", "chapala", "hillman2", "worker2", "nila", "worker3", "hillman1"][(_freed + _shades.size()) % 8])
	add_child(v)
	v.setup("runner")
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.012, 0.010, 0.03)
	m.rim_enabled = true
	for g in v.find_children("*", "GeometryInstance3D", true, false):
		g.material_override = m
	v.position = at
	var glow := SliceGlory.put(v, SliceGlory.quad(2.6), SliceGlory._glow(Color(0.25, 0.10, 0.75, 0.55)))
	glow.position.y = 1.0
	SliceFx.splash(lv, at, 1.2)
	_shades.append({"n": v, "mat": m, "glow": glow, "state": "comes", "t": 0.0, "lit": 0.0, "push": Vector3.ZERO})


func _shades_tick(dt: float) -> void:
	var h := lv.hero
	var all: int = SHADES.reduce(func(a, b): return a + b)
	if _shades.is_empty():
		if _freed >= all:
			_finish_part()
			_rise(_seat_of(0))
			_sinks()
			return
		if t > 2.2:
			var m := _mid(rock)
			var n: int = SHADES[_wave_n]
			_wave_n += 1
			var turn := randf() * TAU
			for i in n:
				var way := Vector3(cos(turn + i * TAU / n), 0, sin(turn + i * TAU / n))
				var p := m
				while _off(rock, p) < -0.6:
					p += way * 0.4
				_shade(lv.ground([p.x, p.z]))
		return
	_goal("Let the shadows come close, then set the ring of light    %d of %d are home" % [_freed, all])
	var ring := {}
	for l in _fires.lights():
		if l.id == "ring":
			ring = l
	if ring.is_empty():
		lv.tip = LANDINGS.ring_words() + ":  the ring of light"
	var near: Vector3 = _shades[0].n.position
	for s in _shades:
		var n: SliceVanara = s.n
		s.t += dt
		if n.position.distance_to(h.position) < near.distance_to(h.position):
			near = n.position
		var to := (h.position - n.position) * Vector3(1, 0, 1)
		var pace := 2.3 + 0.25 * _wave_n
		var in_light: bool = not ring.is_empty() and Vector2(n.position.x - ring.at.x, n.position.z - ring.at.z).length() < 3.9
		if in_light:
			s.lit += dt
			pace = 0.3
			s.mat.albedo_color = Color(0.012, 0.010, 0.03).lerp(Color(2.6, 1.5, 0.4), clampf(s.lit / 0.9, 0.0, 1.0))
			if s.lit > 0.9:
				s.state = "home"
				_send_home(n.position)
				_freed += 1
				hp = lerpf(FLOORS[-1], AFTER_SHADES, float(_freed) / all)
				lv.audio.play_at("ward", n.position, 0.0, 1.3)
				continue
		if s.state == "back":
			pace = -2.6
			if s.t > 1.8:
				s.state = "comes"
		var step := to.normalized() * pace * dt
		if to.length() < 1.3 and pace > 0.0:
			step = Vector3.ZERO
			if s.state == "comes" and not in_light:
				s.state = "back"
				s.t = 0.0
				n.play_action("Sword_Regular_A", 1.3, 0.05)
				h.take_hit(8.0, n.position, true)
				_say("cold", "The shadow takes your warmth. Set the ring of light when they are close", 14.0)
		step += s.push * dt
		s.push = (s.push as Vector3).move_toward(Vector3.ZERO, 14.0 * dt)
		var next := n.position + step
		if _off(rock, next) > 0.2:
			next = n.position
		n.position = Vector3(next.x, lv.world.height(next.x, next.z), next.z)
		if to.length() > 0.2:
			n.rotation.y = atan2(to.x, to.z)
		n.play_clip("walk", 0.2, absf(pace) / 1.6)
	for s in _shades.filter(func(q): return q.state == "home"):
		s.n.queue_free()
	_shades = _shades.filter(func(q): return q.state != "home")
	if _shades.is_empty():
		t = 0.0
	_flag(near + Vector3(0, 2.1, 0))


## A freed shadow, golden, runs back over the water to its man on the shore.
func _send_home(from: Vector3) -> void:
	var g := SliceGlory.put(self, SliceGlory.quad(1.7), SliceGlory._glow(Color(1.0, 0.72, 0.28, 0.95)))
	g.position = from + Vector3(0, 1.0, 0)
	_home.append({"n": g, "t": 0.0, "from": g.position, "to": lv.ground(d.entry) + Vector3(-14, 1.0, randf_range(-12, 8))})


func _fly_home(dt: float) -> void:
	for q in _home:
		q.t += dt / 3.2
		var k := smoothstep(0.0, 1.0, minf(q.t, 1.0))
		q.n.position = (q.from as Vector3).lerp(q.to, k) + Vector3(0, sin(k * PI) * 2.5, 0)
		if q.t >= 1.0:
			SliceFx.burst(lv, q.n.position, "embers", Vector3.UP, 0.8)
			q.n.queue_free()
	_home = _home.filter(func(q): return q.t < 1.0)


# ------------------------------------------------------------------ third part: her arms, and either end of the rock
func _slams_tick(dt: float) -> void:
	_swim_to(dt)
	_flag(her.position + Vector3(0, 5.0, 0))
	_goal("Get out from under her arms")
	if t < 1.4:
		return
	if _slams < 2 + mini(_wave_n, 1):
		_slams += 1
		t = 0.0
		_clip("Boss_Slam", 0.9)
		_mark(lv.hero.position)
		return
	if t > 2.6: # now from one end of the rock
		SliceFx.splash(lv, Vector3(her.position.x, SliceCountry.WATER, her.position.z), 3.0)
		_rise(_seat_of(1 + (_wave_n + _round) % 2))
		lv.hud.toast("She comes round to the end of the rock! Light the fire there")
		_reach()


func _mark(at: Vector3) -> void:
	var n := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(7.0, 7.0)
	n.mesh = q
	n.material_override = SliceFx.ring_mat(Color(1.0, 0.22, 0.12))
	add_child(n)
	n.position = lv.ground([at.x, at.z]) + Vector3(0, 0.25, 0)
	_marks.append({"n": n, "t": 0.0})


func _marks_tick(dt: float) -> void:
	for q in _marks:
		q.t += dt
		q.n.scale = Vector3.ONE * lerpf(0.5, 1.0, minf(q.t / 1.1, 1.0))
		if q.t >= 1.1:
			var p: Vector3 = q.n.position
			SliceFx.splash(lv, p, 3.0)
			lv.audio.play_at("slam", p, 1.0, 0.6)
			lv.kick(0.3)
			if lv.hero.position.distance_to(p) < 3.3 and lv.hero.position.y - p.y < 1.6:
				lv.hero.take_hit(15.0, her.position)
			q.n.queue_free()
	_marks = _marks.filter(func(q): return q.t < 1.1)


# ------------------------------------------------------------------ the end: the great fire
func _begin_last() -> void:
	_set_state("last")
	_v.rotation.x = 0.0
	_rise(_seat_of(0))
	lv.hud.toast("She rises over the rock with every shadow of the sea")


func _last(dt: float) -> void:
	_swim_to(dt)
	var held: bool = not _fires.held.is_empty()
	var burning: Array = _fires.bowls.values().filter(func(b): return b.burns and _off(rock, _fires.top(b)) < 1.0)
	if held:
		_goal("Throw the great fire at her")
		lv.tip = LANDINGS.throw_words() + " at her:  throw the great fire"
		_flag(her.position + Vector3(0, 5.0, 0))
	elif not burning.is_empty():
		_goal("Call the fire home out of the bowl")
		lv.tip = LANDINGS.throw_words() + " at the burning bowl:  call the fire to you"
		_flag(_fires.top(burning[0]) + Vector3(0, 1.2, 0))
	else:
		_goal("Light a bowl once more")
		lv.tip = LANDINGS.throw_words() + ":  light a bowl"
		var b: Dictionary = _fires.bowls.values().filter(func(q): return _off(rock, _fires.top(q)) < 1.0)[0]
		_flag(_fires.top(b) + Vector3(0, 1.2, 0))
	if t > 5.0:
		t = 0.0
		_clip("Boss_Slam", 0.9)
		_mark(lv.hero.position)


func gifted(what: String, from: Vector3, _dir: Vector3, reach: float) -> void:
	if state != "last" or not what in ["agni", "agni_great"]:
		return
	if Vector2(from.x - her.position.x, from.z - her.position.z).length() > reach + 8.0:
		return
	if what == "agni":
		_say("small", "So small a flame goes out in her. Call the fire out of the bowl first", 5.0)
		return
	hp = 0.0
	_bar()
	SliceFx.burst(lv, her.position + Vector3(0, 4.0, 0), "embers", Vector3.UP, 3.0)
	lv.audio.play_at("roar", her.position, 4.0, 0.9)
	lv.kick(0.6)
	_clip("Boss_Reel", 0.5)
	for i in 14:
		_send_home(her.position + Vector3(randf_range(-2, 2), randf_range(1, 5), randf_range(-2, 2)))
	_set_state("dies")


func _dying(dt: float) -> void:
	if part == "over":
		t += dt
	her.position.y -= dt * 1.5
	_goal("The stolen shadows run back to the shore")
	if t > 4.5 and part != "over":
		lv.hud.boss_bar("", -1.0, false)
		_goal_y = _base()
		her.visible = false
		_finish_part()


func gift_spots(what: String) -> Array:
	return [her.position + Vector3(0, 4.0, 0)] if what == "agni" and state == "last" else []


## For the goal's sign (flag.gd): the rock he has to reach, and once she is there, she herself.
func leads(flag_: String) -> Vector3:
	var i: int = d.steps.find(flag_.trim_prefix("f_"))
	if i < 0:
		return Vector3.INF
	if part == d.steps[i] and is_instance_valid(her) and her.visible and state != "away":
		return Vector3(her.global_position.x, maxf(her.global_position.y, SliceWorld.WATER) + 2.0, her.global_position.z)
	return _mid(clampi(maxi(rock, [0, 3, 4][mini(i, 2)]), 0, d.rocks.size() - 1)) + Vector3(0, 1.0, 0)


func sign_at() -> Vector3:
	return global_position


func again() -> void:
	for q in _marks:
		q.n.queue_free()
	_marks.clear()
	_v.rotation.x = 0.0
	_c.mesh.visible = false
	lv.hud.boss_bar("", -1.0, false)
	var i: int = d.steps.find(part)
	if i >= 0:
		_to_start(i)


## Out here the waves are hers: undertow.gd leaves him alone meanwhile.
func holds_sea() -> bool:
	return state != "away" and part in d.steps


func offers() -> String:
	return "the Seizer" if state != "away" and part in d.steps else ""


# ------------------------------------------------------------------ the test robot (tests/walk_tests.gd): with the real power, only the blows are his own number
func robot(w: Object, m: SliceTask) -> bool:
	if not m.id in d.steps:
		return false
	var h := lv.hero
	var fire := func(p: Vector3) -> void:
		lv.gifts.aim.fixed = p
		lv.gifts.use(h)
		lv.gifts.aim.fixed = Vector3.INF
	var frames := 0
	var seen := {}
	while not m.done and frames < 30 * 400:
		h.hp = maxf(h.hp, 40.0)
		if state != "away" and not seen.has(state + str(rock)):
			seen[state + str(rock)] = true
			print("    %s: %s on rock %d, she has %d%%" % [m.id, state, rock, hp * 100])
			if "shots" in OS.get_cmdline_user_args() and not state in ["wave", "comes", "dives"]: # one picture of everything she does, a moment after it began
				get_tree().create_timer(2.4).timeout.connect(func() -> void: w._shoot(state))
		if state == "away" or state == "wave":
			var next := clampi(_stood + 1, 0, rock) if state == "away" else rock
			var p := _mid(next)
			if state == "away" and _stood < 0 and h.position.x < float(d.entry[0]) + 1.0 and w._flat(lv.ground(d.entry), h.position) > 3.0:
				p = lv.ground(d.entry)
			w._steer(p)
			var edge: Vector3 = h.position + h.forward() * 1.5
			if h.mover.grounded() and _rock_at(h.position) >= 0 and _rock_at(edge, 0.6) < 0 and h.forward().dot((p - h.position).normalized()) > 0.7:
				await w._press("s_jump")
				await w.t._frames(8)
				await w._press("s_jump")
			await w.t._frames(3)
			frames += 6
		elif state in ["reaches", "last"]:
			var b := _bowl()
			if state == "last" and not _fires.held.is_empty():
				fire.call(her.position + Vector3(0, 2.0, 0))
				await w.t._frames(60)
			elif not b.burns and w._flat(_fires.top(b), h.position) > 9.0:
				w._steer(_fires.top(b))
				await w.t._frames(2)
			elif not b.burns or state == "last":
				w._stop()
				fire.call(_fires.top(b))
				await w.t._frames(70)
				frames += 60
			else:
				var to: Vector3 = (h.position - _seat) * Vector3(1, 0, 1)
				var goal: Vector3 = _fires.top(b) + (_mid(rock) - _seat).normalized() * Vector3(1, 0, 1) * 2.2
				if w._flat(goal, h.position) > 0.8 and to.length() > 0.0:
					w._steer(goal)
				else:
					w._stop()
				await w.t._frames(2)
		elif state == "lies" and _lie.size() == 2:
			var p: Vector3 = _lie[0] + _lie[1] * 2.4
			if w._flat(p, h.position) > 2.0:
				w._steer(p)
				await w.t._frames(2)
			else:
				w._stop()
				await w._press("s_attack")
				await w.t._frames(6)
				frames += 6
		elif state == "shades" and not _shades.is_empty():
			w._stop()
			if _fires.ring.is_empty() and _shades.any(func(s): return s.n.position.distance_to(h.position) < 4.0):
				_fires.own_held(h)
			await w.t._frames(4)
		else:
			w._stop()
			await w.t._frames(4)
		frames += 3
	w._stop()
	w.t._check(m.done, "%s: done with the buttons of the screen (state %s, rock %d, she has %d%%)" % [m.id, state, rock, hp * 100])
	return true


func memory() -> Dictionary:
	return {"on": on}
