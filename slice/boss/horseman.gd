class_name SliceHorseman
extends SliceArts
## Narantaka on the hill road (The Road of the Wounded). His ground is a straight piece of road (arena "lane"), the wounded lie at one
## end of it. Numbers: tools/levels/bosses.py "horseman". His own kinds of move:
##   course  he rides to the far end, turns, lowers his lance and comes down the whole road. The strip is fixed when the lance
##           goes down: a wall raised from then on fells the horse ("falls" times, then it stays down). What stood there before he rides round.
##   skim    he rides close past Angada and cuts at him as he passes: white flash, a parry pulls him half out of the saddle
## On foot (second stage) he has only his fists. When he is beaten he strikes once more and everything goes dark: then Angada strikes.

const LANCE := 2.6 ## width of the strip

var _goal := Vector3.ZERO
var _cut := false ## the blow of the ride past is under way
var _dark := -1.0 ## seconds since everything went dark, -1: not yet
var _beat_in := 0.0
var _hoofs := 0.0
var _ended := false


func prepare(p: Dictionary, a: SliceArena, from_stage := 0) -> void:
	super(p, a, from_stage)
	level.hero.bare_hands(true)
	var h := get_node_or_null("Horse") as Node3D
	if h and stage > 0: # after a fall he goes on where he was: on foot
		h.queue_free()
		remove_child(h)
		for l in skel.get_children():
			if l is SliceSaddle:
				l.on = false
		_drop_lance()
	elif h:
		var looks: Array = h.get_meta("looks")
		(looks[0] as ShaderMaterial).set_shader_parameter("tint", Color(1.25, 1.2, 1.12)) # white
		(looks[1] as ShaderMaterial).set_shader_parameter("tint", Color(0.85, 0.8, 0.74))


func _lane() -> Dictionary:
	return arena.lane


## A place on his road: along it from the middle, and to the side.
func _on_road(along: float, side: float) -> Vector3:
	var l := _lane()
	var t: Vector2 = l.t
	var p: Vector2 = l.c + t * along + Vector2(t.y, -t.x) * side
	return Vector3(p.x, position.y, p.y)


## x = along, y = to the side.
func _where(p: Vector3) -> Vector2:
	var l := _lane()
	var t: Vector2 = l.t
	var v: Vector2 = Vector2(p.x, p.z) - l.c
	return Vector2(v.dot(t), v.dot(Vector2(t.y, -t.x)))


func _mounted() -> bool:
	return has_node("Horse")


## What to do now, always on the screen.
func _tells() -> void:
	if state in ["last_fist", "dead", "dormant"] or hp <= 1.0:
		return
	if _mounted():
		if state == "skim":
			level.guide.steps(["He cuts at you as he rides past", "White flash:  [s_parry]"], 1)
		else:
			level.guide.steps(["He rides away and lowers his lance", SliceTask._on_pad("Then raise a wall before you:  [s_gift], then hold [s_attack]"), "His horse falls. Strike him  [s_attack]"],
				1 if state in ["lowers", "charge"] else 2 if state in ["exposed", "chase", "recover"] and _shied > 0 else 0)
	else:
		level.guide.steps(["You both have only your fists", "White flash:  [s_parry],  then strike  [s_attack]", "Step aside when he rushes at you:  [s_dodge]"], 2 if move_name == "rush" and state == "windup" else 1)


func _every_frame(dt: float) -> void:
	super(dt)
	_tells()
	if _mounted() and state in ["ride_off", "charge", "skim"]:
		_hoofs -= dt
		if _hoofs <= 0.0:
			_hoofs = 0.24
			level.audio.play_at("step", position, 4.0, 0.7)


## Rides there; true when he has arrived.
func _rides(to: Vector3, pace: float, dt: float) -> bool:
	var v := (to - position) * Vector3(1, 0, 1)
	if v.length() < 0.8:
		return true
	turn_towards(v, dt, 6.0)
	var c: Dictionary = level.world.collide(position + v.normalized() * minf(pace * dt, v.length()), radius * 0.8)
	if c.n != Vector3.ZERO and v.normalized().dot(c.n) < -0.45: # round what stands there
		var side: Vector3 = c.n.cross(Vector3.UP)
		position += side * (1.0 if side.dot(v) >= 0.0 else -1.0) * pace * dt
	else:
		position = Vector3(c.p.x, position.y, c.p.z)
	return false


# ------------------------------------------------------------------ the charge
func _go_course() -> void:
	move_name = "course"
	_passes = int(move.get("passes", 2))
	_ride_off()


func _ride_off() -> void:
	# always from the far end, away from the wounded; Angada stands between him and them
	_goal = _on_road(float(_lane().long) - 2.0, clampf(_where(level.hero.position).y, -3.0, 3.0))
	_set_state("ride_off")


func _on_ride_off(dt: float, to: Vector3, _dist: float) -> void:
	if _rides(_goal, float(move.pace) * 0.7, dt) or st_t > 6.0:
		turn_towards(to, dt, 9.0)
		if absf(angle_difference(facing, atan2(to.x, to.z))) < 0.12:
			_lower()


## The lance goes down. From now on his line is fixed.
func _lower() -> void:
	wind = float(move.wind) / quick
	_struck = false
	_glint = false
	var h: Vector3 = level.hero.position
	var w := _where(h)
	var mine := _where(position)
	var best := h
	if _blocked(position, h): # stone already stands there: there is room beside it
		for off in [3.6, -3.6, 5.2, -5.2]:
			var side: float = clampf(w.y + off, 1.6 - float(_lane().wide), float(_lane().wide) - 1.6)
			var q := _on_road(mine.x, side)
			if not _blocked(q, _on_road(w.x, side)):
				best = _on_road(w.x, side)
				position = Vector3(q.x, position.y, q.z)
				_once("round", "He rides round what already stands. Raise the wall only when the lance is down")
				break
	_dir = ((best - position) * Vector3(1, 0, 1)).normalized()
	facing = atan2(_dir.x, _dir.z)
	_set_state("lowers")
	_attack_clip("Boss_Lunge")
	action_left = 9.0
	_mark("lane", position, facing, {"far": position.distance_to(best) + 9.0, "wide": LANCE})
	level.audio.play_at("roar", position, -2.0, 1.1)


func _blocked(a: Vector3, b: Vector3) -> bool:
	return not level.gifts.stone_between(a + Vector3(0, 1, 0), b + Vector3(0, 1, 0)).is_empty()


func _on_lowers(dt: float, _to: Vector3, _dist: float) -> void:
	_flare(clampf(st_t / wind, 0.0, 1.0))
	_hold_clip("Boss_Lunge", 0.45)
	if st_t >= wind:
		_set_state("charge")
		level.audio.play_at("swing2", position, 0.0, 0.5)
	elif dt > 0.0 and _mounted():
		get_node("Horse").rotation.x = -0.12 * sin(st_t / wind * PI)


func _on_charge(dt: float, _to: Vector3, _dist: float) -> void:
	_hold_clip("Boss_Lunge", 0.7)
	var left := dt
	while left > 0.0 and state == "charge":
		var s := minf(left, 1.0 / 60.0)
		left -= s
		var next: Vector3 = position + _dir * float(move.pace) * s
		var h: SliceHero = level.hero
		var gap: Vector3 = (h.position - position) * Vector3(1, 0, 1)
		if not _struck and gap.length() < LANCE * 0.5 + 0.7 and absf(h.position.y - position.y) < 1.7:
			_struck = true
			var side := _dir.cross(Vector3.UP)
			_hit_hero(float(move.dmg), position, 15.0, _dir * 0.5 + side * (1.0 if gap.dot(side) >= 0.0 else -1.0))
		var c: Dictionary = level.world.collide(Vector3(next.x, position.y, next.z), radius * 0.8)
		if c.n != Vector3.ZERO and _dir.dot(c.n) < -0.35:
			_stumbles(c)
			return
		if level.world.in_ring(next, 2.0).distance_to(next) > 0.05 or st_t > 4.0:
			_clear_marks()
			SliceFx.burst(level, position + _dir, "dust", Vector3.UP, 1.4)
			_passes -= 1
			if _passes > 0:
				_ride_off()
			else:
				_over(float(move.get("tired", 1.2)))
			return
		position = next


## The wall stands where nothing stood: the horse goes down on its knees.
func _stumbles(c: Dictionary) -> void:
	_clear_marks()
	_shied += 1
	level.ground_impact(position + _dir * 1.2, 2.2)
	level.kick(0.8)
	level.audio.play_at("slam", position, 3.0, 0.7)
	_breaks_box(c.box)
	tally["felled"] = _shied
	if _shied >= int(move.falls):
		_thrown_down()
		return
	level.hud.toast("The horse is down! Strike him now")
	open_up(float(move.open), "crash")


# ------------------------------------------------------------------ the ride past
func _go_skim() -> void:
	move_name = "swing" # white flash, can be parried
	_struck = false
	_cut = false
	_parried = 0
	blow = {"clip": "Boss_Cleave", "arc": 200.0, "range": 4.4, "dmg": float(move.dmg)}
	_chain = [blow]
	var w := _where(level.hero.position)
	var mine := _where(position)
	var from := 1.0 if mine.x >= w.x else -1.0
	var lat := 1.9 * (1.0 if mine.y >= w.y else -1.0)
	if absf(w.y + lat) > float(_lane().wide) - 1.0:
		lat = -lat
	_goal = _on_road(clampf(w.x + from * 11.0, 2.0 - float(_lane().long), float(_lane().long) - 2.0), w.y + lat)
	set_meta("lat", lat)
	_set_state("ride_wide")


func _on_ride_wide(dt: float, _to: Vector3, _dist: float) -> void:
	if _rides(_goal, float(move.pace), dt) or st_t > 3.0:
		var h: Vector3 = level.hero.position
		var w := _where(h)
		var past := _on_road(w.x + (w.x - _where(position).x), w.y + float(get_meta("lat")))
		_dir = ((past - position) * Vector3(1, 0, 1)).normalized()
		wind = 0.8 / quick
		_glint = false
		_white = false
		_set_state("skim")


func parries() -> bool:
	return state == "skim" and _cut or super()


func _windup() -> float:
	return wind


func _on_skim(dt: float, to: Vector3, dist: float) -> void:
	facing = lerp_angle(facing, atan2(_dir.x, _dir.z), minf(dt * 9.0, 1.0))
	var pace := float(move.pace)
	var ahead := to.dot(_dir) # metres until he is beside Angada
	if not _cut and ahead < pace * wind:
		_cut = true
		st_t = 0.0
		_attack_clip("Boss_Cleave")
		level.audio.play_at("swing1", position, 0.0, 0.7)
	if _cut and not _struck:
		if st_t >= wind - SliceParry.lead():
			_flare(1.0)
			if not _white:
				_white = true
				level.spark(position + Vector3(0, 2.6, 0), 0.8)
		if st_t >= wind or ahead < 0.2:
			_struck = true
			if dist < blow.range:
				if level.hero.parry.meets(self):
					return
				var had: float = level.hero.hp
				if _hit_hero(blow.dmg, position, 6.0):
					level.hero.parry.struck_by(self, had - level.hero.hp)
	var next: Vector3 = position + _dir * pace * dt
	var c: Dictionary = level.world.collide(Vector3(next.x, position.y, next.z), radius * 0.8)
	if _struck and st_t > wind + 0.7 or level.world.in_ring(next, 1.0).distance_to(next) > 0.05 or c.n != Vector3.ZERO and _dir.dot(c.n) < -0.35:
		_cut = false
		_over(0.5)
		return
	position = next


func turned_aside(clean: bool, from: Vector3) -> void:
	if state == "skim":
		_cut = false
		strain += 20.0
		level.hud.toast("He hangs half out of the saddle! Strike")
		open_up(2.8 if clean else 2.2, "parry")
		return
	super(clean, from)


# ------------------------------------------------------------------ on foot
func _drop_lance() -> void:
	if arms.has("R") and is_instance_valid(arms.R):
		arms.R.visible = false


func _turn_stage() -> void:
	super()
	if _mounted(): # the horse stays down; from now on he is on foot
		_unhorse(get_node("Horse"))
	_drop_lance()
	var y: float = level.world.floor_at(position + Vector3(0, 1.0, 0), 0.0, false).y
	position.y = y


# ------------------------------------------------------------------ the end: everything goes dark
func _to_his_knees() -> void:
	if _dark >= 0.0:
		return
	hp = 1.0
	_dark = 0.0
	_clear_marks()
	stop_action()
	_set_state("last_fist")
	level.hud.toast("")
	play_action("Boss_Cleave", 1.5, 0.05)


func _on_last_fist(dt: float, to: Vector3, dist: float) -> void:
	var h: SliceHero = level.hero
	var was := _dark
	_dark += dt
	if _dark < 0.42:
		turn_towards(to, dt, 14.0)
		if dist > 1.9:
			position += to.normalized() * minf(dist - 1.9, 16.0 * dt)
		h.input_enabled = false
		h.invuln = 1.0
		return
	if was < 0.42:
		level.audio.play_at("slam", h.position, 2.0, 0.7)
		level.kick(0.8)
		h.play_action("Hit_Chest", 0.6, 0.05)
		level.hud.fade_to(0.93, 0.12)
		play_clip("idle", 0.3)
	if _dark < 1.7:
		h.invuln = 1.0
		return
	h.invuln = 1.0
	_beat_in -= dt
	if _beat_in <= 0.0:
		_beat_in = 0.95
		level.audio.play_at("step", h.position, 4.0, 0.45)
	level.guide.press("s_attack", "Get up, and strike")
	if (Input.is_action_just_pressed("s_attack") or Input.is_action_just_pressed("s_heavy")) and not _ended:
		_ended = true
		_rises()


func _rises() -> void:
	var h: SliceHero = level.hero
	h.facing = atan2(position.x - h.position.x, position.z - h.position.z)
	level.hud.fade_to(0.0, 0.18)
	h.play_action("Gada_Over", 1.0, 0.05)
	h.anim.seek(0.45, true)
	level.slow_motion(0.9, 0.35)
	get_tree().create_timer(0.22, true, false, true).timeout.connect(func() -> void:
		level.ground_impact(position, 1.8)
		level.kick(1.0)
		level.audio.play_at("slam", position, 4.0, 0.6)
		h.input_enabled = true
		hp = 0.0
		die(position - h.position))
