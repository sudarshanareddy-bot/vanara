class_name SliceGiant
extends SliceLord
## A giant, too big to fight from below: Kumbhakarna, or the sea beast Makara.
## His blow leaves his hand (or his head) on the ground for a moment. Then
## Angada climbs him (E, then the stick), holds on when he shakes (E), and
## strikes where it hurts. After so many blows he is thrown off, and the giant
## goes over to his next stage.
##
## In the file, besides what lord.gd reads:
##   route    bones he climbs over, from the ground up; or "beast" for Makara
##   strikes  blows he gets in for each climb (one climb is one stage)
##   says_up  what is told when he reaches the place
## Moves: palm (a ring; then the way up is open), quake, volley, hurl, stomp, breath.

var rider := false
var _k := 0.0 ## how far up he is
var _hits := 0
var _shake := 0.0 ## > 0: seconds until he shakes himself; < 0 shaking
var _open := 0.0
var _slip := 0.0
var _swing := 0.0
var beast: SliceBeast


func _new_look() -> void:
	super()
	if plan.get("route") is String:
		beast = SliceBeast.new()
		add_child(beast)
		model.visible = false


func tall() -> float:
	return plan.get("tall", 11.0)


func climb_way() -> Array[Vector3]:
	var out: Array[Vector3] = []
	if beast:
		return beast.way()
	for b in plan.route:
		out.append(skel.global_transform * skel.get_bone_global_pose(skel.find_bone(b)).origin)
	return out


func _hand() -> Vector3:
	return climb_way()[0]


func _every_frame(dt: float) -> void:
	super(dt)
	_open = maxf(0.0, _open - dt)
	if beast:
		beast.tick(dt, state, st_t, wind)
	var h: SliceHero = level.hero
	if rider:
		_ride(h, dt)
	elif state == "rest" and _near_hand(h) and not h.dead:
		level.tip = "[s_interact]  Climb him!"
		if Input.is_action_just_pressed("s_interact") and h.input_enabled:
			_mount(h)


func _near_hand(h: SliceHero) -> bool:
	var at := _hand()
	return Vector2(h.position.x - at.x, h.position.z - at.z).length() < plan.get("grab", 3.4) and absf(h.position.y - position.y) < 3.5


## Giants hardly walk: they turn, and take a slow step now and then.
func _on_chase(dt: float, to: Vector3, dist: float) -> void:
	turn_towards(to, dt, 1.6)
	if cd <= 0.0:
		var id := _next if _next != "" else _choose(dist)
		_next = ""
		if id != "":
			begin(id)
			return
	if dist > plan.get("near", 6.0) and beast == null:
		position += to.normalized() * speed * dt
		play_clip("walk", 0.4, 0.45)
	else:
		play_clip("idle", 0.5, 0.5)


# ------------------------------------------------------------------ palm: the blow that opens the way
func _go_palm() -> void:
	wind = move.wind / quick
	_glint = true
	var h: SliceHero = level.hero
	var to := (h.position + h.vel * Vector3(1, 0, 1) * 0.4 - position) * Vector3(1, 0, 1)
	target_pos = level.world.in_ring(position + to.limit_length(plan.get("arm", 8.5)), 1.0)
	target_pos.y = level.world.floor_at(target_pos + Vector3(0, 1, 0), 0.0, false).y
	move_name = "palm"
	_set_state("palm")
	_attack_clip("Overhead_Slam")
	_mark("ring", target_pos, 0.0, {"far": move.radius})
	level.audio.play_at("roar", position, 0.0, 0.5)


func _on_palm(dt: float, _to: Vector3, _dist: float) -> void:
	var to := (target_pos - position) * Vector3(1, 0, 1)
	if _warn(dt, to, 5.0):
		_clear_marks()
		level.ground_impact(target_pos, 2.6)
		level.kick(0.8)
		var h: SliceHero = level.hero
		if h.position.distance_to(target_pos) < move.radius:
			_hit_hero(move.dmg, target_pos)
		since = 0
		_set_state("rest")
		if beast:
			beast.lay(target_pos)
		_tell("climb", "His arm lies on the ground. Climb him!" if beast == null else "Its head is down. Climb its neck!")


func _tell(what: String, words: String) -> void:
	if not arena.told.has(what):
		arena.told[what] = true
		level.hud.toast(words)


func _on_rest(_dt: float, _to: Vector3, _dist: float) -> void:
	if beast == null:
		_hold_clip("Overhead_Slam", 0.92)
	if st_t > move.get("rest", 4.0) and not rider:
		_rise()


func _rise() -> void:
	anim.speed_scale = 1.0
	stop_action()
	if beast:
		beast.lift()
	_over(0.8)


## Near his feet there is no safe place for long.
func _go_stomp() -> void:
	wind = move.wind / quick
	_glint = true
	move_name = "stomp"
	_set_state("stomp")
	_attack_clip("Kick_Front")
	_mark("ring", position, 0.0, {"far": move.radius})


func _on_stomp(dt: float, to: Vector3, _dist: float) -> void:
	if _warn(dt, to, 1.0):
		_clear_marks()
		level.ground_impact(position, 2.4)
		var h: SliceHero = level.hero
		if h.position.distance_to(position) < move.radius and h.position.y - position.y < 1.2:
			_hit_hero(move.dmg, position)
		_over(0.9)


# ------------------------------------------------------------------ on his back
func _mount(h: SliceHero) -> void:
	rider = true
	_k = 0.0
	_hits = 0
	_shake = randf_range(2.6, 3.6)
	_slip = 0.0
	h.mounted = true
	h.crouching = false
	h._end_attack()
	h.dodge_t = 0.0
	level.audio.play("click", -4.0)
	_tell("cling", "Stick or keys: climb. Hold [s_interact] when he shakes")
	_set_state("ridden")
	stop_action()
	anim.speed_scale = 1.0
	if beast:
		beast.lift()


func _on_ridden(_dt: float, _to: Vector3, _dist: float) -> void:
	play_clip("Dizzy" if _shake < 0.0 else "idle", 0.35, 1.0 if _shake < 0.0 else 0.6)


func _ride(h: SliceHero, dt: float) -> void:
	if h.dead:
		_off(false)
		return
	var way := climb_way()
	var top := float(way.size() - 1)
	var stick := h._stick()
	var holds := Input.is_action_pressed("s_interact")
	_shake -= dt
	_swing = maxf(0.0, _swing - dt)
	if _shake < -1.1:
		_shake = randf_range(2.4, 3.8) / quick
	var shaking := _shake < 0.0
	if _shake > 0.0 and _shake - dt * 1.01 <= 0.0 or _shake > 0.55 and _shake - dt <= 0.55:
		level.audio.play_at("growl0", position, 4.0, 0.45)
	if _shake < 0.55 and _shake > -1.1:
		level.tip = "Hold [s_interact]  Hold on!"
	elif _k < top:
		level.tip = "Climb"
	else:
		level.tip = "[s_attack]  Strike!    %d / %d" % [_hits, int(plan.strikes)]
	if shaking:
		level.kick(0.06)
		if not holds:
			_slip += dt
			if _slip > 0.45:
				h.take_hit(8.0, position)
				level.hud.toast("He has shaken you off")
				_off(true)
				return
	else:
		_slip = maxf(0.0, _slip - dt)
		if not holds and stick.length() > 0.2 and _swing <= 0.0:
			_k = clampf(_k + dt * (1.15 if stick.y > -0.5 else -1.0) * float(plan.get("climb", 1.0)), 0.0, top)
	var i := mini(int(_k), way.size() - 2)
	var p: Vector3 = way[i].lerp(way[i + 1], _k - i)
	var out: Vector3 = (level.cam.global_position - p) * Vector3(1, 0.35, 1)
	p += out.normalized() * float(plan.get("skin", 0.8))
	h.position = h.position.lerp(p - Vector3(0, 0.9, 0), clampf(dt * 12.0, 0, 1))
	h.facing = lerp_angle(h.facing, atan2(-out.x, -out.z), clampf(dt * 8.0, 0, 1))
	if _swing <= 0.0:
		h.play_clip("Climb_Wall", 0.15, 1.6 if stick.length() > 0.2 and not holds and _k < top else 0.0)
	if _k >= top and _swing <= 0.0 and not shaking and Input.is_action_just_pressed("s_attack"):
		_swing = 0.42
		_hits += 1
		h.play_action("Sword_Regular_A", 1.7, 0.05)
		level.spark(p, 2.2)
		SliceFx.burst(level, p, "ichor" if plan.get("bleeds", true) else "dust", Vector3.UP, 1.4)
		level.audio.play_at("hit%d" % (_hits % 3), p, 3.0, 0.65)
		level.hitstop(0.12)
		level.kick(0.3)
		flash(0.45)
		var least: float = plan.stages[stage + 1].from if stage + 1 < plan.stages.size() else 0.0
		var from: float = plan.stages[stage].from
		hp = max_hp * lerpf(from, least, float(_hits) / float(plan.strikes)) + 0.01
		if _hits >= int(plan.strikes):
			hp = max_hp * least
			_off(true)
			if stage + 1 >= plan.stages.size():
				_to_his_knees()
			else:
				_turn_stage()


func _off(thrown: bool) -> void:
	rider = false
	var h: SliceHero = level.hero
	h.mounted = false
	var away := (h.position - position) * Vector3(1, 0, 1)
	away = away.normalized() if away.length() > 0.2 else forward()
	h.mover.pos = h.position
	h.mover._go("air")
	h.mover.vel = away * 7.0 + Vector3(0, 4, 0)
	h.mover.lift = 1.2
	h.mover.plunging = false
	h._shown = h.position
	h.invuln = maxf(h.invuln, 1.2) if thrown else h.invuln
	if not state in ["turn", "stunned", "held", "dead"]:
		_set_state("chase")
		cd = 1.6


## From below his hide is too thick.
func _share(_from: Vector3, _power: float, _effect: String, _wear: float) -> float:
	return 0.0


func take_hit(amount: float, from: Vector3, power := 1.0, effect := "", wear := 5.0) -> void:
	if state == "stunned":
		return super(amount, from, power, effect, wear)
	_vain += 1
	if _vain in [4, 15, 40]:
		level.hud.toast(plan.get("hint", "From the ground no blow can wound him. When he strikes the earth, climb"))


func on_gift(_what: String, _from: Vector3, _dir: Vector3, _reach: float) -> void:
	pass


func _exit_tree() -> void:
	if rider and is_instance_valid(level.hero):
		level.hero.mounted = false
