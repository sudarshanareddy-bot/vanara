class_name SliceHero
extends SliceActor
## Angada. WASD / left stick to move, mouse to aim, left click gada combo (in
## the air: a diving slam), right click Bhakti wave, Space jump and double jump,
## Shift dodge, F neem salve, E interact. Where he can go is in mover.gd.

const SPEED := 5.6
## Each blow is a Quaternius clip; speed sets how snappy it feels and the
## impact lands at the clip's fastest hand movement (AnimLib.hit_times).
const COMBO := [
	{"move": "sweep_r", "clip": "Sword_Regular_A", "speed": 1.45, "dmg": 14.0, "range": 2.5, "arc": 150.0, "sound": "swing0"},
	{"move": "sweep_l", "clip": "Sword_Regular_B", "speed": 1.45, "dmg": 16.0, "range": 2.5, "arc": 150.0, "sound": "swing1"},
	{"move": "slam", "clip": "Sword_Regular_C", "speed": 1.25, "dmg": 30.0, "range": 3.3, "arc": 360.0, "sound": "swing2"},
]

var bhakti := 30.0
var max_bhakti := 100.0
var salves := 3
var max_salves := 3
var aim := Vector3.FORWARD
var combo_i := -1
var atk_t := 0.0
var atk_hit_done := false
var queued := false
var dodge_t := 0.0
var dodge_cd := 0.0
var dodge_dir := Vector3.ZERO
var heal_left := 0.0
var invuln := 0.0
var power_cd := 0.0
var input_enabled := true
var mace_head: MeshInstance3D
var mace_mat: StandardMaterial3D
var tail: Array[Node3D] = []
var halo: OmniLight3D
var _step_t := 0.0
var death_t := 0.0
var kills := 0
var deaths := 0


## Reddy's decided look (22 Dec 2026). Vanara.exe -- --old-angada shows the old body.
static var new_look := true
var look: AngadaLook
var _last_facing := 0.0
var mover: SliceMover
var land_lock := 0.0 ## a heavy landing roots him for a moment
var shadow: MeshInstance3D ## shows where he will come down
var _gada: Node3D
var _gada_home: Node3D
var _gada_back: Node3D
var _gada_grip := Transform3D()


func setup(lv: Node3D) -> void:
	level = lv
	radius = 0.5
	mover = SliceMover.new()
	mover.world = lv.world
	mover.place(position)
	_add_shadow()
	anim_names = {"idle": "Idle", "walk": "Walk", "run": "Jog_Fwd"}
	if new_look:
		load_model(AngadaLook.MODEL, 1.0)
		anim.remove_animation_library("")
		anim.add_animation_library("", AngadaLook.clips(skel))
		AngadaLook.dress(model)
		look = AngadaLook.new()
		look.world = level.world
		skel.add_child(look)
		mace_mat = AngadaLook.arm_him(skel)
		_sling()
		_add_halo()
		halo.light_color = Color(1.0, 0.9, 0.78)
		halo.light_energy = 0.4
		return
	load_model(AnimLib.BASE, 1.0)
	var armour := StandardMaterial3D.new()
	armour.albedo_color = Color(0.62, 0.42, 0.2)
	armour.metallic = 0.8
	armour.roughness = 0.42
	armour.albedo_texture = _wear_tex()
	armour.rim_enabled = true
	armour.rim = 0.6
	armour.rim_tint = 0.6
	var leather := StandardMaterial3D.new()
	leather.albedo_color = Color(0.09, 0.055, 0.04)
	leather.roughness = 0.85
	for m in meshes:
		for si in m.mesh.get_surface_count():
			m.set_surface_override_material(si, armour if si == 0 else leather)
	_build_mace()
	_build_tail()
	_add_halo()


func _add_halo() -> void:
	halo = OmniLight3D.new()
	halo.light_color = Color(1.0, 0.68, 0.38)
	halo.light_energy = 0.8
	halo.omni_range = 11.0
	halo.omni_attenuation = 1.6
	halo.position = Vector3(0, 4.0, -0.6)
	halo.shadow_enabled = false
	add_child(halo)
	max_hp = 100.0
	hp = max_hp


static func _wear_tex() -> Texture2D:
	var n := FastNoiseLite.new()
	n.frequency = 0.06
	n.fractal_octaves = 5
	var t := NoiseTexture2D.new()
	t.noise = n
	t.width = 256
	t.height = 256
	t.seamless = true
	var g := Gradient.new()
	g.set_color(0, Color(0.45, 0.4, 0.36))
	g.set_color(1, Color(1.0, 0.95, 0.9))
	t.color_ramp = g
	return t


func _build_mace() -> void:
	if skel == null:
		return
	var att := BoneAttachment3D.new()
	att.bone_name = "DEF-hand.R"
	skel.add_child(att)
	var holder := Node3D.new()
	# skeleton is in centimetres (armature scaled 0.01): undo that scale
	var s := 1.0 / maxf(skel.global_transform.basis.get_scale().x, 0.0001) if skel.is_inside_tree() else 100.0
	holder.scale = Vector3.ONE * s
	att.add_child(holder)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.12, 0.07, 0.04)
	wood.roughness = 0.8
	var handle := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.03
	cyl.bottom_radius = 0.035
	cyl.height = 0.95
	handle.mesh = cyl
	handle.material_override = wood
	handle.position = Vector3(0, 0.3, 0.02)
	holder.add_child(handle)
	mace_mat = StandardMaterial3D.new()
	mace_mat.albedo_color = Color(0.42, 0.3, 0.14)
	mace_mat.metallic = 0.9
	mace_mat.roughness = 0.3
	mace_mat.emission_enabled = true
	mace_mat.emission = SliceFx.GOLD
	mace_mat.emission_energy_multiplier = 0.0
	mace_head = MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.12
	sph.height = 0.26
	mace_head.mesh = sph
	mace_head.material_override = mace_mat
	mace_head.position = Vector3(0, 0.82, 0.02)
	holder.add_child(mace_head)
	for i in 8:
		var sp := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.0
		c.bottom_radius = 0.045
		c.height = 0.14
		sp.mesh = c
		sp.material_override = mace_mat
		var a := TAU * i / 8.0
		var dir := Vector3(cos(a), 0.35 if i % 2 == 0 else -0.35, sin(a)).normalized()
		sp.position = dir * 0.13
		sp.basis = Basis(Quaternion(Vector3.UP, dir))
		mace_head.add_child(sp)
	var band := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 0.035
	tor.outer_radius = 0.06
	band.mesh = tor
	band.material_override = mace_mat
	band.position = Vector3(0, 0.62, 0.02)
	holder.add_child(band)


func _build_tail() -> void:
	if skel == null:
		return
	var att := BoneAttachment3D.new()
	att.bone_name = "DEF-hips"
	skel.add_child(att)
	var s := 1.0 / maxf(skel.global_transform.basis.get_scale().x, 0.0001) if skel.is_inside_tree() else 100.0
	var root := Node3D.new()
	root.scale = Vector3.ONE * s
	att.add_child(root)
	var fur := StandardMaterial3D.new()
	fur.albedo_color = Color(0.16, 0.1, 0.06)
	fur.roughness = 0.9
	var parent := root
	for i in 9:
		var seg := Node3D.new()
		seg.position = Vector3(0, -0.02, -0.12) if i == 0 else Vector3(0, 0, -0.13)
		parent.add_child(seg)
		var m := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.045 - i * 0.0035
		cap.height = 0.2
		m.mesh = cap
		m.material_override = fur
		m.rotation.x = PI / 2
		m.position.z = -0.06
		seg.add_child(m)
		tail.append(seg)
		parent = seg


func attacking() -> bool:
	return combo_i >= 0


func _stick() -> Vector2:
	## x = right, y = up on the screen.
	if not input_enabled:
		return Vector2.ZERO
	var v := Input.get_vector("s_left", "s_right", "s_up", "s_down")
	return Vector2(v.x, -v.y) if v.length() >= 0.15 else Vector2.ZERO


## A strap position across his back, for when he needs both hands.
func _sling() -> void:
	var at := AngadaLook.back_mount(skel)
	_gada_back = at
	_gada_home = skel.get_node("GadaHand")
	_gada = _gada_home.get_child(0)
	_gada_grip = _gada.transform


func _hands_free(yes: bool) -> void:
	if _gada == null:
		return
	var to := _gada_back if yes else _gada_home
	if _gada.get_parent() == to:
		return
	_gada.reparent(to, false)
	_gada.transform = Transform3D() if yes else _gada_grip


func _add_shadow() -> void:
	shadow = MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(1.5, 1.5)
	shadow.mesh = q
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = SliceFx.soft_dot()
	m.albedo_color = Color(0, 0, 0, 0.6)
	shadow.material_override = m
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shadow.top_level = true
	shadow.visible = false
	add_child(shadow)


func tick(dt: float) -> void:
	# someone put him somewhere else: a checkpoint, the start of the level
	if position.distance_squared_to(mover.pos) > 0.0001:
		mover.place(position)
	if dead:
		death_t += dt
		mover.tick(dt, Vector3.ZERO, Vector3.ZERO, Vector2.ZERO, true)
		mover.events.clear()
		_pose(dt)
		return
	invuln = maxf(0.0, invuln - dt)
	dodge_cd = maxf(0.0, dodge_cd - dt)
	power_cd = maxf(0.0, power_cd - dt)
	land_lock = maxf(0.0, land_lock - dt)
	var screen := _stick()
	# camera looks along +X+Z diagonal (yaw 45 degrees)
	var move := (Vector3(-1, 0, 1).normalized() * screen.x + Vector3(1, 0, 1).normalized() * screen.y).limit_length(1.0)
	if input_enabled:
		_buttons(move)
	var want := move * SPEED
	if dodge_t > 0.0:
		dodge_t -= dt
		want = dodge_dir * (14.0 * maxf(dodge_t, 0.0) / 0.45 + 5.0)
	elif attacking() and mover.grounded():
		want = move * SPEED * 0.15
	elif land_lock > 0.0:
		want = Vector3.ZERO
	if attacking():
		_tick_attack(dt)
	mover.tick(dt, want, move, screen, dodge_t > 0.0 or attacking() or land_lock > 0.0, Input.is_action_pressed("s_jump"))
	for e in mover.events:
		_show(e[0], e[1])
	mover.events.clear()
	_animate(move, dt)
	if heal_left > 0.0:
		var h := minf(heal_left, 40.0 * dt)
		heal_left -= h
		hp = minf(max_hp, hp + h)
	vel = mover.vel if not mover.grounded() else want
	mace_mat.emission_energy_multiplier = lerpf(mace_mat.emission_energy_multiplier, 0.05 + 0.6 * (bhakti / max_bhakti), dt * 4.0)
	_pose(dt)


func _buttons(move: Vector3) -> void:
	if Input.is_action_just_pressed("s_jump"):
		jump(move)
	if Input.is_action_just_pressed("s_attack") or (Input.is_action_pressed("s_attack") and mover.grounded() and not attacking()):
		start_attack()
	if Input.is_action_just_pressed("s_power"):
		bhakti_wave()
	if Input.is_action_just_pressed("s_dodge"):
		dodge(move if move.length() > 0.1 else forward())
	if Input.is_action_just_pressed("s_heal"):
		use_salve()


func jump(move: Vector3) -> void:
	if dead:
		return
	if dodge_t > 0.0 and mover.grounded():
		# straight out of a dodge: a long, low leap
		dodge_t = 0.0
		mover.jump(dodge_dir)
		return
	if mover.grounded():
		combo_i = -1
		land_lock = 0.0
		stop_action()
	if not mover.jump(move):
		mover.press_jump()


## What each thing the mover did looks and sounds like.
func _show(what: String, v: float) -> void:
	match what:
		"jump", "leap":
			play_action("NinjaJump_Start", 1.9, 0.06)
			level.audio.play_at("swing1", global_position, -12.0, 0.8)
			SliceFx.burst(level, mover.pos + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.5)
		"double":
			play_action("Tumble", 2.9, 0.05)
			level.audio.play_at("swing2", global_position, -8.0, 1.25)
			SliceFx.burst(level, mover.pos + Vector3(0, 0.3, 0), "gold", Vector3.DOWN, 0.5)
		"grab", "bound":
			stop_action()
			combo_i = -1
			dodge_t = 0.0
			level.audio.play_at("step", mover.pos, -5.0, 0.8)
		"hoist":
			play_action("NinjaJump_Start", 2.6, 0.08)
		"splash":
			stop_action()
			level.audio.play_at("slam", mover.pos, -10.0, 1.6)
			SliceFx.burst(level, mover.pos + Vector3(0, 1.0, 0), "water", Vector3.UP, 1.4)
		"land":
			level.audio.play_at("step", mover.pos, -4.0, 0.7)
			if v > 5.0:
				# the hero landing: one knee, one fist, the ground answers
				play_action("Land_Hero", 1.7, 0.05)
				anim.seek(0.42, true)
				action_left = 0.42
				land_lock = 0.24
				level.ground_impact(mover.pos, clampf(v / 10.0, 0.6, 1.3))
			elif v > 1.2:
				SliceFx.burst(level, mover.pos + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.5)
				play_action("NinjaJump_Land", 2.6, 0.05)
				action_left = 0.16
			else:
				stop_action()
		"slam":
			anim.speed_scale = 1.0
			play_action("Overhead_Slam", 1.5, 0.04)
			anim.seek(0.86, true)
			action_left = 0.5
			land_lock = 0.32
			var power := clampf(0.9 + v * 0.09, 1.0, 2.0)
			level.hero_strike(self, {"move": "slam", "dive": true, "dmg": 24.0 + minf(v, 14.0) * 2.2, "range": 2.6 + power * 0.9, "arc": 360.0})
			level.ground_impact(mover.pos + forward() * 0.8, power)


func _animate(move: Vector3, dt: float) -> void:
	var climb := mover.on_climb() or mover.state in ["hoist", "swim"]
	_hands_free(climb)
	if mover.plunging:
		# hangs with the gada raised, and brings it down as he lands
		if action == "Overhead_Slam" and anim.current_animation_position > 0.55:
			anim.seek(0.55, true)
			action_left = 9.0
		return
	match mover.state:
		"ground":
			if attacking() or dodge_t > 0.0:
				return
			if move.length() > 0.1 and land_lock <= 0.0:
				turn_towards(move, dt, 16.0)
				if action in ["NinjaJump_Land", "Land_Hero", "NinjaJump_Start", "Tumble"]:
					stop_action()
				play_clip("run", 0.15, (SPEED / 3.6) * move.length())
				_step_t -= dt
				if _step_t <= 0.0:
					_step_t = 0.3
					level.audio.play_at("step", global_position, -10.0)
			else:
				play_clip("Crouch_Idle" if mover.floor_kind in ["limb", "perch"] else "idle", 0.2)
		"air":
			if move.length() > 0.1:
				turn_towards(move, dt, 9.0)
			play_clip("Freefall" if mover.vel.y < -17.0 else "NinjaJump_Idle", 0.2)
		"limb", "wall", "cliff":
			var v := mover.climbing
			var way := v.y if absf(v.y) > 0.1 else absf(v.x)
			play_clip("Climb_Trunk" if mover.state == "limb" and mover.girth() < 0.3 else "Climb_Wall", 0.15, clampf(way * 2.6, -2.6, 4.5))
			_step_t -= dt * absf(way)
			if _step_t <= 0.0:
				_step_t = 0.26
				level.audio.play_at("step", global_position, -14.0, 1.3)
		"swim":
			if move.length() > 0.1:
				turn_towards(move, dt, 7.0)
				play_clip("Swim_Fwd", 0.25, 1.3)
			else:
				play_clip("Swim_Idle", 0.3)


## Puts the body where the mover says, leaning with whatever he is climbing.
func _pose(dt: float) -> void:
	position = mover.pos
	if mover.on_climb() or mover.state == "hoist":
		var f := mover.face
		if Vector2(f.x, f.z).length() > 0.05:
			facing = atan2(f.x, f.z)
	var before := basis.orthonormalized()
	tick_common(dt)
	var up := mover.up
	var ahead := forward()
	ahead = (ahead - up * ahead.dot(up)).normalized()
	var target := Basis(up.cross(ahead).normalized(), up, ahead)
	var k := clampf(dt * (14.0 if mover.grounded() else (24.0 if mover.on_climb() else 11.0)), 0, 1)
	if mover.grounded() and before.y.dot(Vector3.UP) > 0.999:
		k = 1.0
	basis = before.slerp(target, k).orthonormalized()
	if mover.state == "swim":
		# lying in the water when he moves, treading it when he is still
		model.position.y = lerpf(model.position.y, 0.1 if vel.length() > 1.5 else -0.45, clampf(dt * 5.0, 0, 1))
	else:
		model.position.y = lerpf(model.position.y, 0.0, clampf(dt * 14.0, 0, 1))
	_tick_tail(dt)
	var air := mover.state == "air"
	shadow.visible = air and visible
	if air:
		var y: float = level.world.floor_at(position, 0.1).y
		if level.world.over_river(position.x, position.z):
			y = SliceWorld.WATER
		shadow.global_position = Vector3(position.x, y + 0.06, position.z)
		shadow.scale = Vector3.ONE * clampf(1.2 - (position.y - y) * 0.05, 0.6, 1.2)


func _tick_tail(dt: float) -> void:
	if look:
		look.speed = clampf(vel.length() / SPEED, 0.0, 1.0) if not mover.on_climb() else 0.35
		look.turn = angle_difference(_last_facing, facing) / maxf(dt, 0.001)
		_last_facing = facing
		look.gripping = mover.state == "limb"
		look.step(dt)
		return
	var t := Time.get_ticks_msec() / 1000.0
	var sp := vel.length() / SPEED
	for i in tail.size():
		var seg := tail[i]
		seg.rotation.x = lerpf(seg.rotation.x, -0.16 - sp * 0.05 + sin(t * 2.0 + i * 0.5) * 0.05, dt * 6.0)
		seg.rotation.y = sin(t * (1.6 + sp * 2.0) + i * 0.6) * (0.12 + sp * 0.08)


func start_attack() -> void:
	if dead or dodge_t > 0.0 or land_lock > 0.0:
		return
	if mover.on_climb():
		# springs off the bark into a diving blow
		mover.let_go(4.0, 7.0)
	if not mover.grounded():
		var at: Vector3 = level.aim_point()
		if mover.plunge(at):
			var to := Vector3(at.x - position.x, 0, at.z - position.z)
			if to.length() > 0.2:
				aim = to.normalized()
				facing = atan2(aim.x, aim.z)
			play_action("Overhead_Slam", 2.6, 0.06)
			action_left = 9.0
			level.audio.play_at("swing2", global_position, -4.0, 0.8)
		return
	if attacking():
		queued = true
		return
	combo_i = 0
	_begin_swing()


var atk_len := 0.5
var atk_hit := 0.25


func _begin_swing() -> void:
	var c: Dictionary = COMBO[combo_i]
	atk_t = 0.0
	atk_hit_done = false
	queued = false
	var a: Vector3 = level.aim_point() - global_position
	a.y = 0
	if a.length() > 0.2:
		aim = a.normalized()
	facing = atan2(aim.x, aim.z)
	atk_len = play_action(c.clip, c.speed, 0.06)
	atk_hit = AnimLib.hit_times.get(c.clip, atk_len * c.speed * 0.45) / c.speed
	if atk_len <= 0.0:
		atk_len = 0.5
	level.audio.play_at(c.sound, global_position, -4.0)
	mover.shove(aim * 0.3)


func _tick_attack(dt: float) -> void:
	var c: Dictionary = COMBO[combo_i]
	atk_t += dt
	turn_towards(aim, dt, 20.0)
	if not atk_hit_done and atk_t >= atk_hit:
		atk_hit_done = true
		level.hero_strike(self, c)
		if c.move == "slam":
			level.ground_impact(global_position + forward() * 1.3, 1.0)
	# chain into the next blow once the impact has landed
	var recover_from := atk_hit + 0.08
	if atk_t >= recover_from and queued and combo_i < COMBO.size() - 1:
		combo_i += 1
		_begin_swing()
		return
	if atk_t >= minf(atk_len, atk_hit + 0.45):
		if queued or Input.is_action_pressed("s_attack"):
			combo_i = (combo_i + 1) % COMBO.size()
			_begin_swing()
		else:
			combo_i = -1
			stop_action()


func dodge(dir: Vector3) -> void:
	if dead:
		return
	if mover.on_climb():
		mover.let_go()
		return
	if dodge_cd > 0.0 or not mover.grounded():
		return
	combo_i = -1
	land_lock = 0.0
	dodge_dir = dir.normalized()
	facing = atan2(dodge_dir.x, dodge_dir.z)
	var l := anim.get_animation("Roll").length if anim and anim.has_animation("Roll") else 0.8
	play_action("Roll", l / 0.45, 0.05)
	dodge_t = 0.45
	dodge_cd = 0.75
	invuln = 0.48
	SliceFx.burst(level, global_position + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.6)
	level.audio.play_at("swing1", global_position, -8.0, 0.7)


func bhakti_wave() -> void:
	if dead or power_cd > 0.0 or mover.plunging:
		return
	if bhakti < 40.0:
		level.hud.toast("Not enough Bhakti")
		return
	bhakti -= 40.0
	power_cd = 1.0
	combo_i = -1
	if mover.grounded():
		play_action("Spell_Simple_Shoot", 1.6, 0.05)
	level.bhakti_wave(global_position)


func use_salve() -> void:
	if dead or salves <= 0 or hp >= max_hp:
		return
	salves -= 1
	heal_left += 55.0
	SliceFx.burst(level, global_position + Vector3(0, 1, 0), "gold", Vector3.UP, 0.4)
	level.audio.play("bell", -14.0)


func take_hit(dmg: float, from: Vector3) -> bool:
	if dead or invuln > 0.0 or dodge_t > 0.0:
		return false
	hp -= dmg
	last_hit = Time.get_ticks_msec() / 1000.0
	flash(0.7)
	if not attacking() and dodge_t <= 0.0 and mover.grounded():
		play_action("Hit_Chest", 1.6, 0.05)
	var push := global_position - from
	push.y = 0
	if push.length() > 0.01:
		mover.shove(push.normalized() * 0.4)
	level.audio.play("hurt", -3.0)
	level.hud.hurt()
	SliceFx.burst(level, global_position + Vector3(0, 1.1, 0), "ichor", (push.normalized() + Vector3.UP * 0.4), 0.5)
	if hp <= 0.0:
		hp = 0.0
		dead = true
		death_t = 0.0
		combo_i = -1
		mover.let_go()
		mover.plunging = false
		deaths += 1
		play_action("Death01", 1.0, 0.1)
		died.emit(self)
	return true


func revive(at: Vector3) -> void:
	dead = false
	hp = max_hp
	heal_left = 0.0
	salves = max_salves
	mover.place(at)
	position = mover.pos
	land_lock = 0.0
	stop_action()
	invuln = 1.5
	combo_i = -1
