class_name SliceVikarala
extends SliceArts
## Vikarala, the Breaker of Gates. His question: how do you fight what you cannot see? He is black in a black night;
## only his steps in the puddles, his breath and his eyes give him away, and his marks come late.
## 1. The sky lights up now and then ("sky": seconds): it shows him for two seconds, and he covers his eyes.
## 2. He climbs the wall ("high" in the plan: [x, z, up] from the middle) and throws stones out of the dark. A bronze lamp
##    that is lit, a bolt at him, or a stone sent back with a parry brings him down.
## 3. He tears the lamps down. Only the lightning caught in the mace shows him now, and its blow opens him.
##    He drags the fight into the pool ("pool": [x, z]), where the bolt goes out.
## Without the power it can be won too: he takes half as much in the dark, and every blow that lands shows him.
## Moves of his own: wall (shots, radius, dmg), drag (as pull, but from beyond the pool).

const SEEN := 2.0
const NEAR_BOLT := 7.0

var light := 1.5 ## seconds he is still seen
var dark := 0.0 ## 0: seen, 1: gone in the night
var lamps: Array[SliceBronzeLamp] = []
var _sky_in := 5.0
var _step_in := 0.0
var _breath_in := 1.0
var _was := Vector3.ZERO
var _walked := 0.0
var _climb_from := Vector3.ZERO
var _thrown := 0
var _sent: Array = [] ## stones that fly back at him: {node, from, t}
var _felled := 0
var _leg_t := 0.0 ## a man on his way to the next lamp
var _blow_t := 0.0
var _splash: Array[Node3D] = []
var _soot: StandardMaterial3D ## what blackens him when he is a man


func prepare(p: Dictionary, a: SliceArena, from_stage := 0) -> void:
	super(p, a, from_stage)
	for q: Array in p.get("lamps", []):
		var n := SliceBronzeLamp.new()
		level.add_child(n)
		n.position = level.ground([arena.centre.x + q[0], arena.centre.z + q[1]])
		n.setup(level)
		lamps.append(n)
		if from_stage >= 2:
			n.topple(Vector3(q[0], 0, q[1]))
	_was = position
	if outlaw: # the rope he came over the wall by, and climbs again
		var up: float = p.get("high", [0, 13.4, 4.4])[2] + tall() * 0.9
		_line = SliceLord.rope()
		level.add_child(_line)
		_line.scale.y = up
		_line.position = level.ground([_wall().x, _wall().z]) + Vector3(0, up * 0.5, 0) + (_wall() - arena.centre).normalized() * 0.25


var _line: MeshInstance3D


func _clean() -> void:
	super()
	if is_instance_valid(_line):
		_line.queue_free()
	for n in lamps:
		if is_instance_valid(n):
			if n.box:
				n.box.y1 = n.box.y0
				level.world.moved(n.box)
			n.queue_free()
	lamps.clear()
	for q in _sent:
		q.node.queue_free()
	_sent.clear()
	_paint(0.0)


## All lamps that can show him: his yard's and one on wheels, if the level has it.
func _all_lamps() -> Array:
	return lamps + level.extras.filter(func(e): return e.has_method("lamp")).map(func(e): return e.lamp())


func _bolt_near() -> bool:
	return level.gifts is SlicePowers and level.gifts.bolt_held.on() and _flat_far(level.hero.position, position) < NEAR_BOLT


func in_dark() -> bool:
	return dark > 0.5


func _every_frame(dt: float) -> void:
	super(dt)
	light = maxf(0.0, light - dt)
	for n in lamps:
		n.tick(dt)
	_sky(dt)
	var open := state in ["exposed", "stunned", "held", "turn", "emerge", "dormant", "dead", "fells"]
	var bright := open or light > 0.0 or _bolt_near() or _all_lamps().any(func(n): return n.shows(position))
	_paint(move_toward(dark, 0.0 if bright else 1.0, dt * (7.0 if bright else 2.2)))
	for m in marks: # in the dark his blow is seen late, but never later than a man can answer
		if is_instance_valid(m):
			m.visible = not in_dark() or st_t > wind - 0.75
	_traces(dt)
	_stones_back(dt)


func _paint(k: float) -> void:
	if _soot != null: # actor.gd lays its flash over him when he is struck, and takes it away again
		for m in meshes:
			if is_instance_valid(m) and m.material_overlay == null:
				m.material_overlay = _soot
	if absf(k - dark) < 0.001:
		return
	dark = k
	if outlaw: # a man cannot vanish: black with soot he is a dark shape, and only his axe still gleams
		if _soot == null:
			_soot = StandardMaterial3D.new()
			_soot.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_soot.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			flash_mat.next_pass = _soot
		_soot.albedo_color = Color(0.03, 0.045, 0.08, dark * 0.93)
		return
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		m.transparency = dark * 0.95
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if dark > 0.3 else GeometryInstance3D.SHADOW_CASTING_SETTING_ON


# ------------------------------------------------------------------ what gives him away
func _traces(dt: float) -> void:
	_walked += _flat_far(position, _was)
	_was = position
	if lift < 0.05 and _walked > 0.95: # every step stands in the puddles
		_walked = 0.0
		var foot := position + Vector3(0, 0.05, 0)
		SliceBits.of(level).throw("puff" if outlaw else "glow", 9, foot, {"spread": 55.0, "speed": [1.4, 3.0], "round": 0.35, "fall": 9.0, "life": [0.25, 0.5], "size": [0.03, 0.07], "colours": [Color(0.55, 0.58, 0.62), Color(0.4, 0.43, 0.47)] if outlaw else [Color(0.75, 0.88, 1.15), Color(0.5, 0.62, 0.85)]})
		SliceBits.of(level).throw("puff", 4, foot, {"spread": 80.0, "speed": [0.3, 0.9], "round": 0.4, "fall": 1.0, "life": [0.3, 0.6], "size": [0.2, 0.4], "colours": [Color(0.45, 0.47, 0.5, 0.35) if outlaw else Color(0.55, 0.65, 0.8, 0.5)]})
		if in_dark():
			level.audio.play_at("step", position, 1.0, randf_range(0.5, 0.62))
	_breath_in -= dt
	if _breath_in <= 0.0 and in_dark():
		_breath_in = 1.5
		var mouth := position + Vector3(0, lift + tall() * 0.82, 0) + forward() * 0.7
		SliceBits.of(level).throw("puff", 3 if outlaw else 7, mouth, {"spread": 25.0, "speed": [0.5, 1.2], "fall": -0.3, "drag": 1.0, "life": [0.7, 1.3], "size": [0.12, 0.26] if outlaw else [0.2, 0.45], "colours": [Color(0.4, 0.41, 0.43, 0.22) if outlaw else Color(0.6, 0.68, 0.8, 0.4)]})
		for s in ([] if outlaw else [-0.14, 0.14]): # and his eyes
			SliceBits.of(level).star(mouth + forward().rotated(Vector3.UP, PI / 2) * s + Vector3(0, 0.12, 0), 0.22, Color(2.4, 0.9, 0.3), 0.35)
	elif _breath_in < -3.0:
		_breath_in = 0.4


## The sky lights up by itself.
func _sky(dt: float) -> void:
	var every: float = plan.stages[stage].get("sky", 0.0)
	if every <= 0.0 or level.hero.dead or not state in ["chase", "recover", "windup", "strike", "climbs", "onwall"]:
		return
	_sky_in -= dt
	if _sky_in <= 0.0:
		_sky_in = every * randf_range(0.85, 1.2)
		_flash_sky()


func _flash_sky() -> void:
	level.weather.flash()
	level.audio.play_at("slam", position + Vector3(0, 20, 0), -4.0, 0.42)
	light = maxf(light, SEEN)
	_hides_eyes()
	_once("sky", "The lightning blinds him for a moment. Strike while he covers his eyes")


## He has eyes for the night: light makes him hold his arm before them.
func _hides_eyes() -> void:
	if state in ["chase", "recover"]:
		_clear_marks()
		stop_action()
		_set_state("blind")
		play_action(own_or("Shield_Eyes", "Boss_Reel"), 1.5, 0.08)


func _on_blind(_dt: float, _to: Vector3, _dist: float) -> void:
	if st_t > SEEN * 0.8:
		stop_action()
		cd = 0.15 # and out of the dark comes his answer
		_set_state("chase")


func _share(from: Vector3, power: float, effect: String, wear: float) -> float:
	var much := super(from, power, effect, wear)
	if in_dark():
		light = maxf(light, 1.0) # who has touched him sees him
		return much * 0.55
	return much


func take_hit(amount: float, from: Vector3, power := 1.0, effect := "", wear := 5.0) -> void:
	if lift > 1.5 and state in ["climbs", "onwall"]:
		return
	super(amount, from, power, effect, wear)


# ------------------------------------------------------------------ light that somebody brings
func _gift_at(what: String, at: Vector3, dir: Vector3, r: float) -> void:
	if dead or what != "indra":
		super(what, at, dir, r)
		return
	var on_lamp := false
	for n in lamps:
		on_lamp = n.takes(at, r + 0.4) or on_lamp
	for n in _all_lamps():
		on_lamp = on_lamp or n.lit > 0.0 and _flat_far(n.global_position, at) < r + 0.8
	light = maxf(light, SEEN)
	var g := level.gifts as SlicePowers
	if state in ["climbs", "onwall"]:
		if on_lamp or _flat_far(at, position) < r + 2.5:
			_comes_down("The light finds him on the wall. He falls into the pool! Strike!")
	elif g and g.in_water(position) and g.in_water(at):
		_shocked("The water carries the lightning into him! Strike!")
	elif on_lamp and _all_lamps().any(func(n): return n.shows(position)):
		_hides_eyes()
	elif _flat_far(at, position) < r + radius:
		_hides_eyes()


func on_gift(what: String, from: Vector3, dir: Vector3, reach: float) -> void:
	if what == "bolt":
		_shocked("The lightning in your mace goes through him! Strike!")
		return
	super(what, from, dir, reach)


func _shocked(words: String) -> void:
	if state in ["exposed", "turn", "stunned", "held", "emerge", "dead", "fells"]:
		return
	light = maxf(light, 5.0)
	level.hud.toast(words)
	SliceGlory.crackle(level, position + Vector3(0, 1.4, 0), 2.2, 8, level.gifts.col("indra"))
	stop_action()
	open_up(plan.get("mire", 4.5), "lightning")


# ------------------------------------------------------------------ the wall
func _wall() -> Vector3:
	var w: Array = plan.get("high", [0, 13.4, 4.4])
	return arena.centre + Vector3(w[0], 0, w[1])


func _go_wall() -> void:
	move_name = "wall"
	wind = 1.0
	_thrown = 0
	_climb_from = position
	_set_state("climbs")
	play_clip("run" if anim.has_animation("run") else "walk", 0.15, 1.8)


func _on_climbs(dt: float, _to: Vector3, _dist: float) -> void:
	var there := _wall()
	var way := (there - position) * Vector3(1, 0, 1)
	if way.length() > 0.7 and lift <= 0.0 and st_t < 3.0:
		turn_towards(way, dt, 9.0)
		position += way.normalized() * minf(9.5 * dt, way.length())
		play_clip("walk", 0.15, 2.4)
		return
	if lift <= 0.0:
		st_t = 3.0
		_climb_from = position
		_voice("growl0", position, 0.0, 0.6)
		_once("wall", "He is up on the wall, somewhere in the dark. A lit lamp would show him, and a parry sends a stone back")
	turn_towards(there - arena.centre, dt, 14.0)
	lift = move_toward(lift, plan.get("high", [0, 13.4, 4.4])[2], dt * 5.0)
	play_clip("climb" if anim.has_animation("climb") else "walk", 0.15, 1.6)
	if fmod(lift, 0.9) < dt * 5.0: # stones break loose under his feet
		SliceFx.burst(level, position + Vector3(0, lift, 0) + forward() * 0.6, "stones", Vector3.UP, 0.5)
	if lift >= plan.get("high", [0, 13.4, 4.4])[2]:
		_set_state("onwall")


func _on_onwall(dt: float, to: Vector3, _dist: float) -> void:
	turn_towards(to, dt, 8.0)
	var beat := 1.0 + _thrown * float(move.get("gap", 1.5)) / quick
	if _thrown < int(move.shots):
		if _load == null and st_t > beat - 0.55:
			play_action("Boss_Throw", 1.1, 0.1)
			_take_up("stone")
			_load.position.y += lift
		elif is_instance_valid(_load):
			_bear()
			for m: MeshInstance3D in _load.find_children("*", "MeshInstance3D", true, false):
				m.transparency = 0.0 # the stone is seen, he is not
		if st_t > beat:
			var h: SliceHero = level.hero
			_drop(h.position + h.vel * Vector3(1, 0, 1) * 0.5, "stone", move.radius, move.dmg, 0.95, position + Vector3(0, lift + tall() * 0.8, 0) + forward())
			_put_down()
			_thrown += 1
	elif st_t > beat + 0.8:
		_set_state("leaps")
		_mark("ring", _landing(), 0.0, {"far": 4.2})
		wind = 1.0
		_voice("roar", position, -3.0, 0.8)


## Between two stones he keeps them flying (lord.gd lets go of what he holds in any other state than "hurl").
func _put_down() -> void:
	if state == "onwall" and _load and st_t < 1.0 + _thrown * float(move.get("gap", 1.5)) / quick:
		return
	super()


func _landing() -> Vector3:
	var to: Vector3 = (level.hero.position - position) * Vector3(1, 0, 1)
	var p: Vector3 = level.world.in_ring(position + to.limit_length(9.0), 2.0)
	p.y = level.height_at(p.x, p.z)
	return p


func _on_leaps(_dt: float, _to: Vector3, _dist: float) -> void:
	if marks.is_empty():
		lift = 0.0
		_over(0.8)
		return
	var there: Vector3 = marks[0].position if marks[0].position.length() > 0.1 else _landing()
	marks[0].fill(clampf(st_t / wind, 0, 1))
	var k := clampf((st_t - 0.45) / (wind - 0.45), 0, 1)
	if k <= 0.0:
		_climb_from = position
		return
	var up: float = plan.get("high", [0, 13.4, 4.4])[2]
	position = Vector3(lerpf(_climb_from.x, there.x, k), position.y, lerpf(_climb_from.z, there.z, k))
	lift = maxf(0.0, up * (1.0 - k * k) + sin(k * PI) * 1.2)
	if k >= 1.0:
		lift = 0.0
		_clear_marks()
		level.ground_impact(position, 1.6)
		level.kick(0.5)
		level.audio.play_at("slam", position, 1.0, 0.8)
		if _flat_far(level.hero.position, position) < 4.4 and level.hero.mover.grounded():
			_hit_hero(move.dmg, position, 9.0)
		_over(1.1)


## Light, or his own stone, brings him down: into the pool if there is one.
func _comes_down(words: String) -> void:
	if is_instance_valid(_load):
		_load.queue_free()
	_load = null
	_clear_marks()
	stop_action()
	lift = 0.0
	var q: Array = plan.get("pool", [])
	if not q.is_empty():
		position = Vector3(arena.centre.x + q[0], position.y, arena.centre.z + q[1])
	else:
		position = level.world.in_ring(position, 3.0)
	_was = position
	level.ground_impact(position, 1.4)
	level.kick(0.6)
	level.audio.play_at("slam", position, 0.0, 0.7)
	level.slow_motion(0.35, 0.4)
	level.hud.toast(words)
	light = maxf(light, 5.0)
	broken = maxf(broken, 5.0)
	open_up(plan.get("mire", 4.5) + 0.6, "wall")


## A stone met with a parry flies back.
func _fly_things(dt: float) -> void:
	var h: SliceHero = level.hero
	for q in _things.duplicate():
		if state == "onwall" and q.t + dt >= q.secs - 0.02 and h.parry.t >= 0.0 and h.position.distance_to(q.to) < q.r + 0.6:
			_things.erase(q)
			q.mark.fade()
			_sent.append({"node": q.node, "from": q.node.position, "t": 0.0})
			SliceBits.of(level).star(h.position + Vector3(0, 1.4, 0) + h.forward() * 0.6, 1.4, Color(3.0, 2.6, 1.6), 0.18)
			level.audio.play_at("bell", h.position, 2.0, 1.3)
			level.slow_motion(0.4, 0.25)
			h.parry.count += 1
	super(dt)


func _stones_back(dt: float) -> void:
	for q in _sent.duplicate():
		q.t += dt / 0.55
		var to := position + Vector3(0, lift + tall() * 0.5, 0)
		q.node.position = q.from.lerp(to, minf(q.t, 1.0)) + Vector3(0, sin(minf(q.t, 1.0) * PI) * 1.4, 0)
		q.node.rotate_x(dt * 9.0)
		if q.t >= 1.0:
			_sent.erase(q)
			q.node.queue_free()
			SliceFx.burst(level, to, "stones", Vector3.UP, 1.3)
			if state == "onwall":
				_comes_down("His own stone knocks him off the wall! Strike!")


# ------------------------------------------------------------------ he puts out the lights
func _go_fells() -> void:
	move_name = "fells"
	_felled = 0
	_set_state("fells")
	_leg_t = 0.0
	_blow_t = 0.0
	if not outlaw:
		play_action("Boss_Roar", 1.0, 0.12)
	_voice("roar", position, 2.0, 0.7)


func _on_fells(dt: float, _to: Vector3, _dist: float) -> void:
	var all := _all_lamps()
	if outlaw and _felled < all.size(): # a man has to go there and strike it down
		var lamp: SliceBronzeLamp = all[_felled]
		var way := (lamp.global_position - position) * Vector3(1, 0, 1)
		if way.length() > 2.3 and _leg_t < 3.0 and _blow_t <= 0.0:
			_leg_t += dt
			turn_towards(way, dt, 10.0)
			position += _towards(lamp.global_position) * 11.0 * dt
			play_clip("walk", 0.12, 2.4)
			return
		if _blow_t <= 0.0:
			play_action("Boss_Hew", 1.6, 0.08)
		_blow_t += dt
		turn_towards(way, dt, 10.0)
		if _blow_t < 0.45:
			return
		_leg_t = 0.0
		_blow_t = 0.0
	if _felled < all.size() and (outlaw or st_t > 0.7 + _felled * 0.45):
		var n: SliceBronzeLamp = all[_felled]
		n.topple((n.global_position - arena.centre).normalized() if _flat_far(n.global_position, arena.centre) > 1.0 else Vector3.RIGHT)
		level.kick(0.4)
		SliceFx.burst(level, n.global_position + Vector3(0, 0.6, 0), "stones", Vector3.UP, 1.4)
		_felled += 1
	elif _felled >= all.size() and (outlaw or st_t > 1.4 + _felled * 0.45):
		_once("last", "No lamp is left. Carry the light yourself: hold up your mace")
		_over(0.5)


## He goes behind the pool and drags at Angada: whoever carries lightning must not be pulled into the water.
func _go_drag() -> void:
	move_name = "drag"
	wind = 1.0
	_set_state("rounds")


func _on_rounds(dt: float, _to: Vector3, _dist: float) -> void:
	var q: Array = plan.get("pool", [0, 0])
	var mid := arena.centre + Vector3(q[0], 0, q[1])
	var out: Vector3 = (mid - level.hero.position) * Vector3(1, 0, 1)
	var there: Vector3 = level.world.in_ring(mid + out.normalized() * 5.0, 1.2)
	var way := (there - position) * Vector3(1, 0, 1)
	if way.length() < 0.8 or st_t > 2.2:
		_go_pull()
		return
	turn_towards(way, dt, 9.0)
	position += _towards(there) * 8.0 * dt
	play_clip("walk", 0.15, 2.2)
