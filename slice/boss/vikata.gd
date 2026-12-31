class_name SliceVikata
extends SliceBoss
## Vikata the Smoke Captain. He is a charcoal drawing of a rakshasa: while he
## is smoke, blows mostly pass through him. After his slam, when he runs into
## stone, and when a great gust hits him, he is flesh for a moment, in full
## colour: that is the time to strike.
##
## His own powers: step (goes up in smoke and stands behind Angada) and flood
## (the ring fills with smoke and he swims in it: climb, and drop on him).

var veil := 1.0 ## 1 smoke, 0 flesh
var solid_t := 0.0
var steps := 0
var wisps: GPUParticles3D
var _under := 0.0
var _burn_t := 0.0
var _told := {}
var _gone := 0.7 ## how long he stays away this time
var _false: Array = [] ## where smoke gathers without him
var _swim := 0.0
var _ambush := 0.0


func prepare(p: Dictionary, a: SliceArena, from_stage := 0) -> void:
	super.prepare(p, a, from_stage)
	wisps = smoke_trail()
	add_child(wisps)
	_show_veil()


func _once(what: String, words: String) -> void:
	if not arena.told.has(what):
		arena.told[what] = true
		level.hud.toast(words)


## Smoke that streams off him and stays hanging where he was.
static func smoke_trail() -> GPUParticles3D:
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.7, 1.5, 0.5)
	pm.direction = Vector3.UP
	pm.spread = 60
	pm.initial_velocity_min = 0.1
	pm.initial_velocity_max = 0.7
	pm.gravity = Vector3(0, 0.5, 0)
	pm.angle_min = -180
	pm.angle_max = 180
	pm.angular_velocity_min = -30
	pm.angular_velocity_max = 30
	pm.scale_min = 0.6
	pm.scale_max = 1.3
	pm.scale_curve = SliceFx.curve_tex([Vector2(0, 0.4), Vector2(1, 1.5)])
	pm.color_ramp = SliceFx.ramp([Color(0.05, 0.05, 0.055, 0), Color(0.08, 0.07, 0.10, 0.34), Color(0.42, 0.34, 0.52, 0)], [0, 0.25, 1])
	var p := SliceFx.particles(30, 1.1, 1.25, SliceFx.billboard_mat(SliceFx.smoke_tex(), false), pm)
	p.local_coords = false
	p.position.y = 1.8
	return p


func _every_frame(dt: float) -> void:
	solid_t = maxf(0.0, solid_t - dt)
	var want := 1.0
	if solid_t > 0.0 or state in ["exposed", "rush", "stunned", "held"]:
		want = 0.0
	elif state == "paw":
		want = 0.3
	veil = move_toward(veil, want, dt * (9.0 if want < veil else 2.2))
	var down := 1.0 if state == "under" else clampf(st_t / wind, 0, 1) if state == "sink" else 0.0
	_under = move_toward(_under, down, dt * 2.6)
	_show_veil()


func _finish(dt: float, before: Vector3) -> void:
	super._finish(dt, before)
	model.position.y = lift - 2.0 * _under
	model.visible = _under < 0.85 and plan.get("route", "") != "beast" # under the smoke nothing of him is seen
	if state in ["stunned", "held"]:
		model.position.y = 0.0


func _show_veil() -> void:
	for m in meshes:
		for s in m.mesh.get_surface_count():
			var mat := m.get_surface_override_material(s) as ShaderMaterial
			if mat:
				mat.set_shader_parameter("smoke", veil)
	if wisps:
		wisps.amount_ratio = 0.15 + 0.85 * veil
	if aura:
		aura.visible = veil > 0.5


func _share(_from: Vector3, power: float, effect: String, wear: float) -> float:
	var h: SliceHero = level.hero
	var dived: bool = h.land_lock > 0.0
	if effect == "down" and wear >= 20.0 and (power >= 2.5 or dived):
		# a gust: a dive from above, a swept palm, the Bhakti wave
		if state == "under":
			_struck_below()
			return 1.0
		if solid_t <= 0.0 and state != "exposed" and state != "rush":
			solid_t = 2.6
			_puff(1.6)
			_once("gust", "The gust tears his smoke away. Strike!")
		return 1.0
	if veil > 0.6 and state != "exposed":
		SliceFx.burst(level, position + Vector3(0, 1.6, 0), "smoke", Vector3.UP, 0.5)
		if hits_taken > 3:
			_once("smoke", "Your blows pass through smoke. Let him slam, then strike")
	return lerpf(1.0, plan.smoke_share, clampf(veil, 0, 1))


func _puff(size: float) -> void:
	if outlaw: # plain grey smoke out of a pot, nothing of his own
		for i in 3:
			SliceFx.burst(level, position + Vector3(randf_range(-0.6, 0.6), 0.5 + 0.6 * i, randf_range(-0.6, 0.6)), "smoke", Vector3.UP, size * 0.8)
		return
	SliceDread.veil(level, position, tall(), SliceStreak.of_boss(plan), size)


func open_up(secs: float, why: String) -> void:
	super.open_up(secs, why)
	if why == "stuck":
		_once("open", "His axe is stuck and he is flesh. Strike now!")
	elif why == "crash":
		_once("crash", "He runs into the stone! Strike now!")


func _turn_stage() -> void:
	super._turn_stage()
	_turn_puff()
	if stage == 2:
		if _axe_burns():
			arena.light_axe(self)


func _axe_burns() -> bool:
	return true


func unseen() -> bool:
	return _under > 0.5


## His entrance: smoke gathers, becomes a drawing, and the drawing becomes flesh.
func _on_emerge(dt: float, to: Vector3, _dist: float) -> void:
	facing = atan2(to.x, to.z)
	if not arena.intro_on():
		visible = true
		play_clip("idle")
		if st_t > 0.9:
			stop_action()
			anim.speed_scale = 1.0
			_set_state("chase")
		return
	if arena.entrance:
		if arena.intro_t > 3.3 and arena.intro_t < 7.4: # flesh while he shows himself, smoke again before the fight
			solid_t = 0.6
		return arena.entrance.act(self, dt)
	visible = arena.intro_t > 0.55
	if fmod(st_t, 0.14) < dt and st_t < 1.0:
		_puff(1.2)
	if arena.intro_t < 1.0:
		play_clip("idle", 0.0)
	elif action == "" and arena.intro_t < 1.4:
		play_action("Boss_Roar", 1.1, 0.2)
		_voice("roar", position, 2.0, 0.8)
	elif arena.intro_t > 1.75 and arena.intro_t - dt <= 1.75:
		level.kick(0.8)
	solid_t = 0.6 if arena.intro_t > 1.3 and arena.intro_t < 2.5 else solid_t


# ------------------------------------------------------------------ step: up in smoke, and behind him
## Whoever beats on smoke for long finds nothing there: he does not shove, he is gone.
func _throw_off() -> void:
	if (plan.get("smoky", false) or plan.get("script", "") == "vikata") and plan.moves.has("step"):
		_nerve = 0.0
		return begin("step")
	super()


func _go_step() -> void:
	steps = move.times
	_vanish()


func _vanish() -> void:
	steps -= 1
	_puff(1.8)
	level.audio.play_at("ward", position, -4.0, 0.55)
	_set_state("blink")
	visible = false
	blow = move.blow
	_glint = false
	_gone = float(move.gone) / quick * randf_range(1.0, 2.6)
	target_pos = _behind()
	_clear_marks()
	_false.clear()
	for i in 3: # smoke gathers in more than one place, and only one of them is him
		var a := TAU * (i + randf()) / 3.0
		var p: Vector3 = level.hero.position + Vector3(cos(a), 0, sin(a)) * randf_range(3.2, 5.5)
		p = level.world.in_ring(p, 1.0)
		p.y = level.world.height(p.x, p.z)
		_false.append(p)
	_once("step", "He is gone. Listen, and be ready to leap aside")


## A place behind Angada's back where Vikata can stand.
func _behind() -> Vector3:
	var h: SliceHero = level.hero
	var w: SliceWorld = level.world
	var back := -h.forward()
	for turn in [0.0, 0.6, -0.6, 1.2, -1.2, 2.0, -2.0, PI]:
		for far in [3.0, 2.4]:
			var p: Vector3 = h.position + back.rotated(Vector3.UP, turn) * far
			p.y = w.height(p.x, p.z)
			if w.in_ring(p, radius).distance_to(p) < 0.01 and w.collide(p, radius * 0.8).n == Vector3.ZERO:
				return p
	return Vector3(position.x, w.height(position.x, position.z), position.z)


func _yaw_at_hero(from: Vector3) -> float:
	var to: Vector3 = level.hero.position - from
	return atan2(to.x, to.z)


func _on_blink(dt: float, _to: Vector3, _dist: float) -> void:
	# nothing shows where he is: only smoke that means nothing, and a breath from his side
	if fmod(st_t, 0.34) < dt and st_t < _gone - 0.3:
		SliceFx.burst(level, _false[randi() % _false.size()] + Vector3(0, 0.8, 0), "smoke", Vector3.UP, 0.7)
	if st_t >= _gone - 0.3 and st_t - dt < _gone - 0.3:
		_voice("growl%d" % (randi() % 2), _behind(), 3.0, 0.7)
	if st_t < _gone:
		return
	target_pos = _behind()
	position = target_pos
	fall = 0.0
	visible = true
	facing = _yaw_at_hero(position)
	_puff(2.0)
	level.kick(0.25)
	level.audio.play_at("spotted", position, 1.0, 0.6)
	wind = maxf(blow.wind * 0.72, 0.5) / quick
	move_name = "step"
	_glint = false
	_set_state("windup")
	_attack_clip(blow.clip)
	_mark("fan", position, facing, {"far": blow.range, "arc": blow.arc})


func _after_blow() -> void:
	if move.kind == "flood": # back under the smoke
		_puff(1.4)
		_ambush = randf_range(1.8, 2.8) / quick
		_set_state("under")
		return
	if move.kind != "step":
		super._after_blow()
		return
	if steps > 0:
		_vanish()
	elif move.has("then"):
		_next = move.then
		cd = 0.0
		_set_state("chase")
	else:
		_over(0.9)


# ------------------------------------------------------------------ flood: he swims in the smoke
func _go_flood() -> void:
	wind = move.wind
	_glint = true
	_burn_t = 0.4
	_swim = 0.0
	_ambush = 1.6
	_set_state("sink")
	play_action("Boss_Call", 0.8, 0.2)
	arena.flood(true, wind)
	_voice("roar", position, 0.0, 0.6)
	level.hud.toast("Smoke fills the ring. Climb!")


func _on_sink(_dt: float, _to: Vector3, _dist: float) -> void:
	_flare(1.0)
	if st_t >= wind:
		stop_action()
		_set_state("under")


func _on_under(dt: float, to: Vector3, dist: float) -> void:
	_flare(1.0)
	var h: SliceHero = level.hero
	# he circles below, like a shark
	var side := to.normalized().cross(Vector3.UP)
	var want := side + to.normalized() * clampf((dist - 3.6) * 0.6, -1.0, 1.0)
	turn_towards(want, dt, 5.0)
	position += want.normalized() * 4.6 * dt
	play_clip("walk", 0.2, 1.4)
	if h.position.y - level.height_at(h.position.x, h.position.z) > 1.0 and not h.dead:
		_once("drop", "He swims below you. Drop on him with a blow!")
	_swim += dt
	_ambush -= dt
	if fmod(_swim, 0.4) < dt: # all that shows of him: a stir in the smoke
		SliceFx.burst(level, position + Vector3(0, 1.3, 0), "smoke", Vector3.UP, 0.5)
	if _ambush <= 0.0 and arena.in_smoke(h.position) and _swim < move.last - 0.8:
		position = _behind()
		facing = _yaw_at_hero(position)
		blow = {"clip": "Boss_Hew", "wind": 0.6, "arc": 160.0, "range": 4.2, "dmg": 16.0}
		wind = 0.6 / quick
		_glint = false
		move_name = "step"
		_puff(1.8)
		_voice("growl0", position, 2.0, 0.8)
		_set_state("windup")
		_attack_clip(blow.clip)
		_mark("fan", position, facing, {"far": blow.range, "arc": blow.arc})
		return
	if _swim > move.last or h.dead:
		arena.flood(false, 1.2)
		_next = "slam"
		cd = 0.0
		_set_state("chase")
		return
	_burn_t -= dt
	if _burn_t <= 0.0:
		_burn_t = 0.55
		if arena.in_smoke(h.position):
			tally[move_id][1] += 1 if h.dodge_t <= 0.0 and h.invuln <= 0.0 else 0
			if h.dodge_t <= 0.0:
				h.take_hit(move.dmg, h.position, true)


## Angada dropped on him out of the air.
func _struck_below() -> void:
	arena.flood(false, 0.5)
	_puff(2.4)
	solid_t = 0.0
	level.slow_motion(0.4, 0.35)
	open_up(move.open, "dropped")
	level.hud.toast("Dragged out of the smoke! Strike!")


func _to_his_knees() -> void:
	arena.flood(false, 0.6)
	super._to_his_knees()


func die(push: Vector3, how := "") -> void:
	veil = 0.0
	_under = 0.0
	arena.flood(false, 0.4)
	_show_veil()
	_last_puff()
	if wisps:
		wisps.emitting = false
	super.die(push, how)
	if plan.get("escapes", false):
		_slip_away()


func _turn_puff() -> void:
	_puff(2.2)


func _last_puff() -> void:
	_puff(2.5)


## Beaten, but not dead: he laughs, comes apart into smoke and is gone. He is met again later.
func _slip_away() -> void:
	await get_tree().create_timer(1.5, false).timeout
	if not is_inside_tree():
		return
	for i in 3:
		_puff(2.0 + i)
		if not is_inside_tree():
			return
		await get_tree().create_timer(0.16, false).timeout
	visible = false
