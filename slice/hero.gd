class_name SliceHero
extends SliceActor
## Angada. WASD / left stick to move, mouse to aim, left click light blow, right
## click heavy blow (hold to charge), 1 2 3 or the wheel to change weapon, Space
## jump and double jump, Shift dodge, C hang by the tail, E finish, take down or
## uproot, Q Bhakti wave, F neem salve, Ctrl crouch, V bird call. Where he can go is in mover.gd, what his
## blows are is in moveset.gd, the weapons themselves are in arsenal.gd.

const SPEED := 5.6
const SNEAK := 0.5 ## crouching, he goes at half that
var crouching := false
static var hold_crouch := false ## crouches only while the button is held (a setting)
var hide_t := 0.0 ## how long he has been still enough in the leaves to be gone
var still_t := 0.0 ## how long he has sat in a tree without moving: treewatch.gd
var call_cd := 0.0
var bhakti := 30.0
var max_bhakti := 100.0
var salves := 3
var max_salves := 3
var aim := Vector3.FORWARD
var combo_i := -1
var move_id := "" ## the blow under way
var mv := {}
var ct := 0.0 ## where the blow's clip is, in seconds
var hit_done := false
var queued := "" ## the next blow asked for: "", light or heavy
var _then := "" ## and a heavy one asked for after that light one: quick fingers lose nothing
var charge := 0.0 ## 0..1, how long a heavy blow was held back
var holding := false
var target = null ## the SliceDemon he is striking at; may have died and gone
var lunge := Vector3.ZERO ## speed of the step into a blow
var weapon := "gada"
var _wary_till := 0.0 ## keeps his weapon up a moment longer than the fight
var arsenal: SliceArsenal
var spears: int = SliceMoves.SPEARS
var spear_back := 0.0
var palm_life := 0
var finishing: Array = [] ## moves still to come of a finisher
var takedown := {} ## a silent kill under way
var uproot := {} ## the palm he is tearing out
var great := false ## the tree in his hands is a full-grown one (a power, devotion/)
var _next_t := -1.0 ## the same for "next weapon"
var _power_t := -1.0 ## how long the button of the Wave is held on a gamepad
var gather := {} ## the tree he is shaking, cutting or praying under (craft/grove.gd)
var arrows := SliceMoves.QUIVER
var arrow_back := 0.0
var stride: SliceStride ## his legs while his arms shoot
var flourish := 0.0 ## he lifts what he has just made
var focus := 0.0 ## how long he has just dodged at the last moment
var caught = null ## the snare he hangs in (traps/snare.gd)
var _thunder_t := 0 ## when Indra's thunder may answer his slam again
var poison := 0.0 ## health a poisoned dart still takes
var _shown := Vector3.INF ## where he was last drawn
var _charged_fx := false
var dodge_t := 0.0
var dodge_cd := 0.0
var dodge_dir := Vector3.ZERO
var heal_left := 0.0
var invuln := 0.0
var power_cd := 0.0
var input_enabled := true
var led := Vector3.ZERO ## the level walks him this way, in or out (passage.gd); the stick comes first
var bears: SliceExtra = null ## somebody lies in his arms: extras/bearer.gd says how he goes with them
var laden := false ## both arms are full (extras/carry_home.gd): he walks, and does nothing else
var flying := false ## wings carry him: tasks/flight.gd reads the buttons
var mounted := false ## somebody else moves him: standing firm, climbing a giant
var mace_head: MeshInstance3D
var mace_mat: StandardMaterial3D
var tail: Array[Node3D] = []
var halo: OmniLight3D
var _step_t := 0.0
var tread: SliceTread ## what the ground does under his feet
var _going := Vector3.ZERO
var _skids := false
var death_t := 0.0
var kills := 0
var deaths := 0


## Reddy's decided look (22 Dec 2026). Vanara.exe -- --old-angada shows the old body.
static var new_look := true
var look: AngadaLook
var me := {} ## whom the player plays: name, size, weapons ... (played.gd)
var bird: SliceBirdBody ## his body, when he is one of the great birds
var _last_facing := 0.0
var mover: SliceMover
var parry := SliceParry.new(self) ## turns a blow aside (parry.gd)
const MACES := ["gada", "club", "hammer"] ## a leaping strike with these has poses of its own
var _dive_streak := 0.0 ## how long the streak of a leaping strike still hangs in the air once he is down
var reined := 1.0 ## what holds him back in this one frame: deep channels, a walk he may not hurry (extras set it anew each time)
var land_lock := 0.0 ## a heavy landing roots him for a moment
var shadow: MeshInstance3D ## shows where he will come down


func setup(lv: Node3D) -> void:
	level = lv
	radius = 0.5
	mover = SliceMover.new()
	mover.world = lv.world
	mover.place(position)
	_add_shadow()
	anim_names = {"idle": "Idle", "walk": "Walk", "run": "Jog_Fwd"}
	me = SlicePlayed.of(lv.plan.d.player)
	max_hp = 100.0 * float(me.health)
	if new_look:
		_embody()
		hp = max_hp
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


## His body with everything that hangs on it: weapons, tail, light.
func _embody() -> void:
	load_model(AngadaLook.MODEL, float(me.size))
	anim.remove_animation_library("")
	var clips := AngadaLook.clips(skel)
	var own := SliceManners.library(me.who, clips) if me.own_moves else null
	anim.add_animation_library("", own if own else clips)
	AngadaLook.dress(model)
	look = AngadaLook.new()
	look.world = level.world
	skel.add_child(look)
	arsenal = SliceArsenal.new()
	add_child(arsenal)
	arsenal.setup(skel)
	tread = SliceTread.new()
	tread.setup(level, skel)
	SliceBowClip.add(anim.get_animation_library(""), skel)
	stride = SliceStride.give(skel, anim.get_animation("Jog_Fwd"), 4.93)
	arsenal.archer = PolyArcher.give(skel, arsenal.models.bow, anim, func(to: Vector3) -> void: SliceGoods.pull(arsenal.models.bow, to), SliceGoods.bow_tip())
	mace_mat = arsenal.glow
	_add_halo()
	halo.light_color = Color(1.0, 0.9, 0.78)
	halo.light_energy = 0.4
	weapon = weapons()[0]
	if weapon != "gada":
		arsenal.draw(weapon)
	if not me.fights:
		for n in [arsenal.hand, arsenal.back, arsenal.left]:
			n.visible = false
	if me.bird != "":
		bird = SliceBirdBody.new()
		add_child(bird)
		bird.setup(self, me)


## From now on the player is somebody else (slice/players.json): the same place, another body.
func become(v: Variant) -> void:
	var to := SlicePlayed.of(v)
	if to == me or not new_look:
		return
	var part := hp / max_hp
	_end_attack()
	stop_action()
	if weapon == "tree":
		drop_palm()
	uproot = {}
	gather = {}
	takedown = {}
	crouch(false)
	mover.let_go()
	me = to
	for n in [bird, arsenal, halo, model]:
		if is_instance_valid(n):
			remove_child(n)
			n.queue_free()
	for n in get_children():
		if n.has_meta("his_light"):
			n.queue_free()
	bird = null
	meshes.clear()
	tail.clear()
	max_hp = 100.0 * float(me.health)
	hp = max_hp * part
	_embody()
	if PolyGame.on:
		PolyAngada.wear(self)


## What he may hold: all that Angada owns, or what players.json allows this one.
func weapons() -> Array:
	if not me.fights:
		return ["fists"]
	return me.weapons if not me.weapons.is_empty() else SliceMoves.ORDER


func _add_halo() -> void:
	halo = OmniLight3D.new()
	halo.light_color = Color(1.0, 0.68, 0.38)
	halo.light_energy = 0.8
	halo.omni_range = 11.0
	halo.omni_attenuation = 1.6
	halo.position = Vector3(0, 4.0, -0.6)
	halo.shadow_enabled = false
	add_child(halo)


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


## A fight takes his breath; it shows when he stands or runs again (slice/anim/breath.gd).
func tire(by: float) -> void:
	if skel and skel.find_bone("DEF-spine.003") >= 0 and level._in_a_fight():
		SliceBreath.of(skel).tire(by)


func _stick() -> Vector2:
	## x = right, y = up on the screen.
	if not input_enabled:
		return Vector2.ZERO
	var v := Input.get_vector("s_left", "s_right", "s_up", "s_down")
	if v.length() < 0.15:
		return Vector2.ZERO
	return Vector2(v.x, -v.y).rotated(level.view_turn()) # when he hangs from his tail the picture may be turned


func _hands_free(yes: bool) -> void:
	if arsenal == null:
		return
	if yes and weapon == "tree":
		drop_palm()
	arsenal.laid_aside = level.solemn()
	arsenal.free_hands(yes)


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
	if position.distance_squared_to(_shown) > 0.0001:
		mover.place(position)
	if dead:
		death_t += dt
		mover.tick(dt, Vector3.ZERO, Vector3.ZERO, Vector2.ZERO, true)
		mover.events.clear()
		_pose(dt)
		return
	invuln = maxf(0.0, invuln - dt)
	focus = maxf(0.0, focus - dt)
	parry.tick(dt)
	dodge_cd = maxf(0.0, dodge_cd - dt)
	power_cd = maxf(0.0, power_cd - dt)
	land_lock = maxf(0.0, land_lock - dt)
	if _dive_streak > 0.0 and not mover.plunging: # down again, or struck out of the air
		_dive_streak -= dt
		if _dive_streak <= 0.0 and not attacking():
			arsenal_trail(false)
	call_cd = maxf(0.0, call_cd - dt)
	if skel and skel.has_node("Breath"):
		SliceBreath.of(skel).shows = mounted or action == "" and not attacking() and mover.state == "ground" and gather.is_empty() and not crouching
	if poison > 0.0:
		var sip := minf(poison, 3.0 * dt)
		poison -= sip
		hp = maxf(minf(hp, 1.0), hp - sip) # it weakens, but never kills
	level.tip_before = "" if level.tip in [_said, level.trap_tip] else level.tip
	if caught != null:
		level.tip = ""
		play_clip("Freefall", 0.2, 1.4)
		tick_common(dt)
		_shown = position
		vel = Vector3.ZERO
		_tick_tail(dt)
		arsenal.tick(dt)
		return
	if mounted:
		tick_common(dt)
		_shown = position
		vel = Vector3.ZERO
		model.rotation = Vector3.ZERO
		rotation.y = facing
		_tick_tail(dt)
		arsenal.tick(dt)
		level.tip = ""
		return
	_sneak(dt)
	var holds: int = level.rock_holds(mover.pos)
	mover.slick = holds < 0
	mover.holds = level.rock_holds
	mover.tied = holds < 0 or holds == 0 and (level.views.ties() or mover.no_climb)
	mover.slipped = maxf(0.0, mover.slipped - dt)
	if mover.slipped > 0.0 and randf() < dt * 30.0:
		SliceBits.of(level).throw("shard", 3, mover.pos + Vector3(0, 1.4, 0) + mover.face * 0.4, {"spread": 60.0, "speed": [0.5, 2.0], "round": 0.6, "fall": 13.0, "life": [0.5, 0.9], "size": [0.05, 0.16], "colours": [Color(0.42, 0.38, 0.34), Color(0.30, 0.27, 0.25)]})
	var screen := _stick()
	# camera looks along +X+Z diagonal (yaw 45 degrees)
	var move: Vector3 = level.views.way(screen)
	if led != Vector3.ZERO and screen == Vector2.ZERO:
		move = led
	mover.across = level.views.right()
	if level.views.on_line() and mover.on_climb() and absf(mover._n.dot(mover.across)) > 0.7: # up the end of a wall, not round it
		screen.x = 0.0
	level.tip = ""
	if arrows < SliceMoves.QUIVER:
		arrow_back += dt * (1.0 if weapon == "bow" and attacking() else 2.0)
		if arrow_back > 2.4:
			arrow_back = 0.0
			arrows += 1
	if spears < level.bag.spears():
		spear_back += dt
		if spear_back > 9.0:
			spear_back = 0.0
			_get_spear()
	if not takedown.is_empty():
		_tick_takedown(dt)
		screen = Vector2.ZERO
		move = Vector3.ZERO
	elif not uproot.is_empty():
		_tick_uproot(dt)
		move = Vector3.ZERO
	elif flourish > 0.0:
		flourish -= dt
		if anim.current_animation_position > (0.95 if weapon == "bow" else 0.5):
			anim.speed_scale = 0.0
		if flourish <= 0.0 or _stick().length() > 0.3 and flourish < 0.7 or dodge_t > 0.0:
			flourish = 0.0
			anim.speed_scale = 1.0
			stop_action()
		else:
			move = Vector3.ZERO
	elif not gather.is_empty():
		if gather.has("om"):
			level.devotion.calm.seated(self, dt)
		elif gather.has("stone"):
			level.devotion.chant(self, dt)
		else:
			level.grove.work(self, dt)
		if input_enabled and Input.is_action_just_pressed("s_dodge") and not gather.is_empty():
			dodge(move if move.length() > 0.1 else forward())
		move = Vector3.ZERO
	elif level.traps.setting():
		if input_enabled and Input.is_action_just_pressed("s_dodge"):
			level.traps.stop()
			dodge(move if move.length() > 0.1 else forward())
		move = Vector3.ZERO
	elif flying:
		pass
	elif input_enabled:
		_near_things()
		_said = level.tip
		if _was_free: # the press that ended a talk is no jump and no blow
			_buttons(move, dt)
	if skel and arsenal:
		arsenal.lay_down(PolyStance.seated(skel), self)
	if skel and PolyStance.seated(skel): # he has to stand up before he can go anywhere
		if gather.is_empty() and (move.length() > 0.4 or attacking() or dodge_t > 0.0):
			PolyStance.rise(skel)
		move = Vector3.ZERO
	var want: Vector3 = move * SPEED * float(me.speed) * (SliceMoves.KIT[weapon].speed as float) * (SNEAK if crouching else 1.0) * (1.18 if level.bag.swift > 0.0 else 1.0) * level.loose.pace() * stone_pace * reined * (bears.pace() if bears else 1.0)
	reined = 1.0
	if dodge_t > 0.0:
		dodge_t -= dt
		want = dodge_dir * (14.0 * maxf(dodge_t, 0.0) / 0.45 + 5.0)
	elif attacking() and close_t > 0.0:
		want = aim * SPEED
	elif attacking() and mover.grounded():
		want = lunge + move * SPEED * (0.3 if mv.get("shape", "") == "shot" else mv.get("walk", 0.08))
	elif land_lock > 0.0:
		want = Vector3.ZERO
	elif parry.waiting():
		want *= 0.25
	var deep: float = level.world.water_over(mover.pos) if mover.state == "ground" else 0.0
	if deep > 0.12: # the water holds his legs back, the more the deeper it is
		want *= lerpf(1.0, 0.42, smoothstep(0.12, 0.85, deep))
	# a body does not start or stop in one instant
	if mover.state != "ground" or dodge_t > 0.0 or attacking() or land_lock > 0.0:
		_going = want
	else:
		var was := _going.length()
		_going = _going.move_toward(want, dt * (38.0 if want.length() > was else 30.0))
		if was > 4.6 and want.length() < 0.5 and not _skids: # he digs his heels in
			_skids = true
			if not weapon in ["spear", "tree", "hammer"] and level.loose.held == null and not crouching and action == "":
				play_action("Run_Stop", 1.0, 0.06)
			SliceTread.step(level, mover.pos + _going.normalized() * 0.3, -_going, 1.5, tread.wet if tread else 0.0)
		elif want.length() > 0.5:
			_skids = false
		want = _going
	_was_free = input_enabled
	if attacking():
		_tick_attack(dt)
	if weapon == "bow" and attacking() and not hit_done:
		skel.set_meta("aim_at", _shot_at())
	elif skel.has_meta("aim_at") and not attacking():
		skel.remove_meta("aim_at")
	if stride: # whoever shoots or throws while he goes somewhere, walks there
		var free: bool = mover.grounded() and dodge_t <= 0.0 and land_lock <= 0.0 and move.length() > 0.1 and finishing.is_empty()
		stride.walk(dt, want, free and (mv.get("shape", "") == "shot" if attacking() else action != "" and not action in ["Leap_Land", "Land_Hero", "Leap_Up", "Air_Leap", "Run_Stop"]))
	mover.tick(dt, want, move, screen, dodge_t > 0.0 or attacking() or land_lock > 0.0 or not uproot.is_empty() or not gather.is_empty(), Input.is_action_pressed("s_jump"))
	for e in mover.events:
		_show(e[0], e[1])
	mover.events.clear()
	_animate(move, dt)
	if heal_left > 0.0:
		var h := minf(heal_left, 40.0 * (1.0 + level.devotion.value("mend")) * dt)
		heal_left -= h
		hp = minf(max_hp, hp + h)
	vel = mover.vel if not mover.grounded() else want
	mace_mat.emission_energy_multiplier = lerpf(mace_mat.emission_energy_multiplier, 0.05 + 0.6 * (bhakti / max_bhakti), dt * 4.0)
	_pose(dt)


func _buttons(move: Vector3, dt: float) -> void:
	if laden:
		return
	SliceKeys.low = crouching
	SliceKeys.idle["s_trap"] = level.bag.traps().is_empty()
	SliceKeys.aloft = mover.state in ["hang", "limb", "air"] or mover.grounded() and mover.floor_kind in ["limb", "perch"]
	if level.loose.buttons(self, move):
		return
	if _finish_wish > 0.0:
		_finish_wish -= dt
		if not (attacking() and not hit_done) and _stunned():
			_finish_wish = 0.0
			_begin_finish(_stunned())
			return
	if Input.is_action_just_pressed("s_jump"):
		jump(move)
	if Input.is_action_just_pressed("s_interact") and _act():
		return
	if hold_crouch:
		crouch(Input.is_action_pressed("s_crouch") and not (SliceKeys.pad and SliceKeys.aloft))
	elif SliceKeys.just("s_crouch"):
		crouch(not crouching)
	if SliceKeys.just("s_call"):
		bird_call()
	if SliceKeys.just("s_hang"):
		tail_hang(move)
	if SliceKeys.pad and Input.is_action_just_pressed("s_lock"):
		level.mark.toggle(self)
	var aims: bool = level.gifts.aiming() # the mouse belongs to a god's power now
	if level.at_rest():
		aims = true # the mace stays on his back, whatever he presses
	elif Input.is_action_just_pressed("s_parry"):
		parry.press()
	aims = aims or level.solemn() # nobody lifts his mace on the day of a pyre
	if not aims and (Input.is_action_just_pressed("s_attack") or (Input.is_action_pressed("s_attack") and mover.grounded() and not attacking())):
		start_attack()
	if not aims and Input.is_action_just_pressed("s_heavy"):
		start_attack(true)
	for i in weapons().size():
		if Input.is_action_just_pressed("s_weapon%d" % (i + 1)):
			equip(weapons()[i])
	if not aims:
		_next_button(dt)
	if not aims and Input.is_action_just_pressed("s_prev"):
		_cycle(-1)
	if level.limits.has("power"):
		level.gifts.buttons(self, dt)
	elif Input.is_action_just_pressed("s_gift"):
		level.limits.power()
	if not aims and SliceKeys.just("s_shield"):
		level.devotion.raise_shield()
	if not aims:
		_wave_button(dt)
	if Input.is_action_just_pressed("s_dodge") and not (aims and SliceKeys.pad and move.length() < 0.3): # standing still, it only puts the power away
		dodge(move if move.length() > 0.1 else forward())


var _finish_wish := 0.0 ## a finisher asked for in the middle of a blow
var _was_free := true ## did he have his hands free a moment ago?
var _said := "" ## the hint he gave himself last


## On a gamepad without a button for the companions a held "next weapon" calls them.
func _next_button(dt: float) -> void:
	if SliceKeys.just("s_ally"):
		level.allies.order()
	if not level.using_pad or level.allies.band.is_empty() or SliceKeys.bound("s_ally", true) != "":
		_next_t = -1.0
		if Input.is_action_just_pressed("s_next"):
			_cycle(1)
		return
	if Input.is_action_just_pressed("s_next"):
		_next_t = 0.0
	if _next_t < 0.0:
		return
	if not Input.is_action_pressed("s_next"):
		_next_t = -1.0
		_cycle(1)
		return
	_next_t += dt / maxf(Engine.time_scale, 0.01)
	if _next_t > 0.28:
		_next_t = -1.0
		level.allies.order()


## When the shield has no button of its own on a gamepad, a held Wave button raises the shield,
## so the Wave itself waits until the button is let go.
func _wave_button(dt: float) -> void:
	if level.styles.bhakta.button(dt):
		return
	if not level.using_pad or not level.devotion.has("shield") or SliceKeys.bound("s_shield", true) != "":
		_power_t = -1.0
		if Input.is_action_just_pressed("s_power"):
			bhakti_wave()
		return
	if Input.is_action_just_pressed("s_power"):
		_power_t = 0.0
	if _power_t < 0.0:
		return
	if not Input.is_action_pressed("s_power"):
		_power_t = -1.0
		bhakti_wave()
		return
	_power_t += dt / maxf(Engine.time_scale, 0.01)
	if _power_t > 0.28:
		_power_t = -1.0
		level.devotion.raise_shield()


func jump(move: Vector3) -> void:
	if dead:
		return
	if level.limits and not level.limits.has("jump"):
		return level.limits.tried("jump")
	if dodge_t > 0.0 and mover.grounded():
		# straight out of a dodge: a long, low leap
		dodge_t = 0.0
		mover.jump(dodge_dir)
		return
	var mighty: bool = crouching and mover.grounded() and level.devotion.has("leap")
	crouch(false)
	if mover.grounded():
		if attacking() and (not finishing.is_empty() or hit_done and ct < mv.out):
			return
		_end_attack()
		land_lock = 0.0
		stop_action()
	var from_bamboo: bool = mover.grounded() and mover.floor_kind in ["limb", "perch"] and mover.floor_limb != null and str(mover.floor_limb.tree.get("kind", "")) == "k_bamboo"
	var hold := mover.pos
	if not mover.jump(move):
		mover.press_jump()
	elif mighty and mover.state == "air": # the leap that Jambavan saw on the shore
		mover.vel = Vector3(mover.vel.x * 2.1, mover.vel.y * 1.55, mover.vel.z * 2.1)
		level.ground_impact(position, 0.8)
		level.audio.play_at("slam", position, -6.0, 1.5)
		SliceFx.burst(level, position, "dust", Vector3.UP, 1.4)
	elif from_bamboo and mover.state == "air":
		# the stems spring back and throw him far
		mover.vel = Vector3(mover.vel.x * 1.5, mover.vel.y * 1.28, mover.vel.z * 1.5)
		level.grove.spring(hold, -mover.vel * Vector3(1, 0, 1))


var _lean := Vector2.ZERO ## into a bend, and forward or back as he gains or loses speed (radians)
var _plain := Basis() ## how he would stand without either


## What each thing the mover did looks and sounds like.
func _show(what: String, v: float) -> void:
	match what:
		"jump", "leap":
			play_action("Leap_Up", 1.0, 0.05)
			level.audio.play_at("swing1", global_position, -12.0, 0.8)
			SliceFx.burst(level, mover.pos + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.5)
		"vault": # up into a tree, or from one to the next
			_end_attack()
			crouch(false)
			dodge_t = 0.0
			play_action("Vault_Across" if mover.far_leap else "Vault_Up", 1.0 / maxf(v, 0.1), 0.06)
			action_left = v
			level.audio.play_at("swing2", global_position, -7.0, 0.95)
			level.canopy.leave(mover)
		"perch":
			play_action("Perch_Land", 1.0, 0.05)
			SliceKeys.feel("tree")
			level.canopy.land(mover)
		"double":
			play_action("Air_Leap", 1.0, 0.05)
			level.audio.play_at("swing2", global_position, -8.0, 1.25)
			SliceFx.burst(level, mover.pos + Vector3(0, 0.3, 0), "gold", Vector3.DOWN, 0.5)
			_wisp(Vector3.DOWN)
		"grab", "bound":
			stop_action()
			_end_attack()
			dodge_t = 0.0
			level.audio.play_at("step", mover.pos, -5.0, 0.8)
		"hang":
			stop_action()
			_end_attack()
			dodge_t = 0.0
			play_clip("Tail_Hang", 0.3)
			level.audio.play_at("step", mover.pos, -3.0, 0.7)
			level.audio.play_at("swing0", mover.pos, -12.0, 0.7)
			level.rustle(v_pos())
		"taut": # the branch takes his weight
			SliceKeys.feel("tree")
			level.audio.play_at("step", mover.pos, -6.0, 0.5)
			level.rustle(v_pos())
			SliceFx.burst(level, v_pos() + Vector3(0, -0.2, 0), "leaves", Vector3.DOWN, 0.35)
		"fling":
			play_action("Air_Leap", 1.0, 0.08)
			level.audio.play_at("swing2", global_position, -7.0, 1.1)
		"hoist":
			play_action("Leap_Up", 1.4, 0.08)
		"splash":
			stop_action()
			level.audio.play_at("slam", mover.pos, -10.0, 1.6)
			level.noise(mover.pos, SliceSenses.SPLASH)
			SliceFx.splash(level, Vector3(mover.pos.x, SliceWorld.WATER, mover.pos.z), clampf(0.8 + v * 0.12, 0.9, 2.4))
		"land":
			if not takedown.is_empty():
				return
			level.audio.play_at("step", mover.pos, -4.0, 0.7)
			if mover.floor_kind in ["limb", "perch"]:
				SliceKeys.feel("tree")
			if action == "Thrown_Off": # no hero's landing for one who was shot out of a tree
				SliceFx.burst(level, mover.pos + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.9)
				play_action("Leap_Land", 0.75, 0.06)
				action_left = 0.5
				land_lock = 0.35
			elif v > 5.0:
				# the hero landing: one knee, one fist, the ground answers
				if anim.has_animation("Meditate_Sit"): # the trial's own landing
					play_action("Leap_Land", 1.0, 0.05)
				else:
					play_action("Land_Hero", 1.7, 0.05)
					anim.seek(0.42, true)
					action_left = 0.42
				land_lock = 0.24
				SliceKeys.feel("ground")
				level.ground_impact(mover.pos, clampf(v / 10.0, 0.6, 1.3))
				level.noise(mover.pos, SliceSenses.LANDING)
			elif v > 1.2:
				SliceFx.burst(level, mover.pos + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.5)
				play_action("Leap_Land", 1.3, 0.05)
				action_left = 0.26
			else:
				stop_action()
		"slam":
			anim.speed_scale = 1.0
			if weapon in MACES:
				play_action("Gada_Crash", 1.0, 0.02)
				action_left = 0.62
			else:
				play_action("Overhead_Slam", 1.5, 0.04)
				anim.seek(0.86, true)
				action_left = 0.5
			land_lock = 0.32
			var power := clampf(0.9 + v * 0.09, 1.0, 2.0)
			level.hero_strike(self, {"shape": "slam", "dive": true, "dmg": (24.0 + minf(v, 14.0) * 2.2) * (1.0 + level.devotion.value("dive")), "range": 2.6 + power * 0.9, "power": 1.8, "poise": 20.0 + v * 2.0, "effect": "down"})
			if level.devotion.has("thunder") and _thunder_t <= Time.get_ticks_msec():
				_thunder_t = Time.get_ticks_msec() + 5000
				level.gifts.thunder(position)
			level.ground_impact(mover.pos + forward() * 0.8, power)
			level.noise(mover.pos, SliceSenses.SLAM)


func _animate(move: Vector3, dt: float) -> void:
	var climb := mover.on_climb() or mover.state in ["hoist", "swim", "fly"] or mover.state == "hang" and not (weapon in SliceMoves.SHOOTS and attacking())
	_hands_free(climb or bears != null or level.loose.busy() or level.traps.setting() or level.at_rest() or action == "Fixing_Kneeling") # who kneels to work with his hands lays the club aside
	if mover.plunging:
		# hangs with the gada raised, and brings it down as he lands
		if action == "Gada_Dive":
			action_left = 9.0
		elif action == "Overhead_Slam" and anim.current_animation_position > 0.55:
			anim.seek(0.55, true)
			action_left = 9.0
		return
	if attacking():
		return
	match mover.state:
		"hang":
			play_clip("Tail_Hang" if takedown.is_empty() else "Rope_Hang", 0.25, 1.0 if takedown.is_empty() else 0.5)
		"ground":
			if mover.perch:
				if move.length() > 0.1:
					turn_towards(move, dt, 12.0)
				play_clip("Perch", 0.25)
				return
			if dodge_t > 0.0 or not uproot.is_empty() or not gather.is_empty():
				return
			if move.length() > 0.1 and land_lock <= 0.0:
				turn_towards(move, dt, 16.0)
				if action in ["Leap_Land", "Land_Hero", "Leap_Up", "Air_Leap", "Run_Stop"]:
					stop_action()
				if crouching:
					play_clip("Crouch_Fwd", 0.2, 1.7 * move.length())
					return
				if bears:
					play_clip("Bear_Walk", 0.3, clampf(vel.length() / 0.95, 0.7, 2.1))
					return
				var gone := Vector2(mover.pos.x - _stood.x, mover.pos.z - _stood.y).length()
				_stood = Vector2(mover.pos.x, mover.pos.z)
				_held_up = _held_up + dt if gone < 0.12 * vel.length() * dt else 0.0
				if _held_up > 0.18: # a wall before him: he does not run on the spot
					play_clip(_stand(), 0.2)
					return
				var pace: float = SPEED / 4.93 * move.length() * SliceMoves.KIT[weapon].speed
				if tread and tread.depth > 0.4 and level.loose.held == null:
					play_clip("Wade", 0.22, clampf(vel.length() / 1.7, 0.7, 1.9))
				elif level.loose.held and level.solemn():
					play_clip("walk", 0.3, clampf(vel.length() / 1.4, 0.7, 1.5))
				elif level.loose.held:
					play_clip("run", 0.15, pace * maxf(level.loose.pace(), 0.35))
				elif weapon in ["spear", "tree", "hammer"]:
					play_clip("Polearm_Run", 0.15, pace * 0.9)
				elif vel.length() < 2.0: # the trial's walk
					play_clip("walk", 0.25, vel.length() / 0.81)
				else:
					play_clip("run", 0.15, pace)
				_step_t -= dt
				if _step_t <= 0.0:
					_step_t = 0.3
					level.audio.play_at("step", global_position, -10.0)
					if move.length() > 0.6:
						level.noise(global_position, SliceSenses.STEP)
			else:
				play_clip("Bear" if bears else "Crouch_Idle" if crouching or mover.floor_kind in ["limb", "perch"] else _stand(), 0.2)
		"air":
			if move.length() > 0.1:
				turn_towards(move, dt, 9.0)
			play_clip("Freefall" if mover.vel.y < -17.0 else ("Leap_Fly" if mover.vel.y > -3.0 else "Leap_Fall"), 0.18)
		"wall", "cliff":
			var v := mover.climbing
			var way := v.y if absf(v.y) > 0.1 else absf(v.x)
			play_clip("Climb_Wall", 0.15, clampf((position.y - _climbs) / dt / 0.4 if absf(v.y) > 0.1 else absf(v.x) * 2.0, -4.0, 4.0))
			_climbs = position.y
			_step_t -= dt * absf(way)
			if _step_t <= 0.0:
				_step_t = 0.26
				level.audio.play_at("step", global_position, -14.0, 1.3)
		"fly":
			if move.length() > 0.1:
				turn_towards(move, dt, 5.0)
			play_clip("Swim_Fwd" if mover.vel.length() > 3.0 else "Swim_Idle", 0.3, 0.6)
		"swim":
			if move.length() > 0.1:
				turn_towards(move, dt, 7.0)
				play_clip("Swim_Fwd", 0.25, 1.3)
			else:
				play_clip("Swim_Idle", 0.3)


var _plain_set := false


## The body's own play on top of where it points: the turn of a second jump, and leaning into the run.
func _swayed(b: Basis, dt: float) -> Basis:
	var want := Vector2.ZERO
	if mover.grounded() and mover.perch == null and not attacking() and dodge_t <= 0.0 and dt > 0.0:
		var pace := clampf(_going.length() / SPEED, 0.0, 1.2)
		want = Vector2(clampf(angle_difference(_last_facing, facing) / dt * 0.035, -0.24, 0.24) * pace, clampf((pace - _pace) / dt * 0.03, -0.2, 0.16))
		_pace = pace
	_lean = _lean.lerp(want, clampf(dt * 9.0, 0.0, 1.0))
	return (b * Basis(Vector3.BACK, -_lean.x) * Basis(Vector3.RIGHT, _lean.y)).orthonormalized() if _lean.length() > 0.002 else b


var _pace := 0.0


## Puts the body where the mover says, leaning with whatever he is climbing.
func _pose(dt: float) -> void:
	position = mover.pos
	if mover.on_climb() or mover.state == "hoist":
		var f := mover.face
		if Vector2(f.x, f.z).length() > 0.05:
			facing = atan2(f.x, f.z)
	elif mover.state in ["hang", "vault"]:
		facing = atan2(mover.face.x, mover.face.z)
	var before := _plain.orthonormalized() if _plain_set else basis.orthonormalized()
	tick_common(dt)
	var up := mover.up
	var ahead := forward()
	ahead = (ahead - up * ahead.dot(up)).normalized()
	if mover.state in ["hang", "vault"]:
		ahead = (mover.chest - up * mover.chest.dot(up)).normalized()
	elif before.y.dot(up) < -0.8:
		# coming out of a hang he turns over forwards, not in any odd direction
		before = Basis(before.x, 0.35) * before
	var target := Basis(up.cross(ahead).normalized(), up, ahead)
	var k := clampf(dt * (14.0 if mover.grounded() else (24.0 if mover.on_climb() else (60.0 if mover.state in ["hang", "vault"] else 11.0))), 0, 1)
	if mover.grounded() and before.y.dot(Vector3.UP) > 0.999:
		k = 1.0
	_plain = before.slerp(target, k).orthonormalized()
	_plain_set = true
	basis = _swayed(_plain, dt)
	if mover.state == "vault":
		facing = atan2(mover.face.x, mover.face.z)
	if mover.state in ["air", "hoist", "vault"]:
		# off the ground he turns about his middle, not about his feet
		position = mover.pos + (up - basis.y) * SliceMover.HIPS
	if mover.state == "swim":
		# lying in the water when he moves, treading it when he is still
		model.position.y = lerpf(model.position.y, -0.06 if vel.length() > 1.5 else -0.45, clampf(dt * 5.0, 0, 1))
	else:
		model.position.y = lerpf(model.position.y, 0.0, clampf(dt * 14.0, 0, 1))
	_shown = position
	_tick_tail(dt)
	if tread:
		tread.tick(dt, mover.pos, vel, mover.grounded(), mover.state == "swim")
	if arsenal:
		arsenal.tick(dt)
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
		if mover.state == "hang":
			look.drag(mover.vel, basis, dt)
		look.perched = move_toward(look.perched, 1.0 if mover.perch else 0.0, dt * 4.0)
		look.tail_hold(mover.bough if mover.state == "hang" else {}, dt)
		look.step(dt)
		return
	var t := Time.get_ticks_msec() / 1000.0
	var sp := vel.length() / SPEED
	for i in tail.size():
		var seg := tail[i]
		seg.rotation.x = lerpf(seg.rotation.x, -0.16 - sp * 0.05 + sin(t * 2.0 + i * 0.5) * 0.05, dt * 6.0)
		seg.rotation.y = sin(t * (1.6 + sp * 2.0) + i * 0.6) * (0.12 + sp * 0.08)


## Light or heavy. In the air it is a dive; hanging or perched, the sling still works.
func start_attack(heavy := false) -> void:
	if not me.fights or level.loose.held or bears or parry.keeps(heavy):
		return
	if finished():
		_end_attack()
	if dead or land_lock > 0.0 or not finishing.is_empty():
		return
	var shoots := weapon in SliceMoves.SHOOTS
	if weapon == "bow" and arrows <= 0:
		level.hud.toast("He is out of arrows for a moment")
		return
	if mover.state in ["swim", "hoist", "vault"]:
		return
	if mover.on_climb():
		# springs off the bark into a diving blow
		mover.let_go(4.0, 7.0)
	if mover.grounded() and crouching and not heavy and not shoots and not _silent_prey().is_empty():
		_begin_takedown(_silent_prey())
		return
	if not shoots:
		crouch(false)
	if mover.perch and not shoots: # down out of the leaves, weapon first
		if not _silent_prey().is_empty():
			_begin_takedown(_silent_prey())
			return
		level.canopy.leave(mover)
		mover.leave_perch()
	if mover.state == "hang" and not shoots:
		if not _silent_prey().is_empty():
			_begin_takedown(_silent_prey())
			return
		mover.let_go()
	if not mover.grounded() and not shoots:
		var at: Vector3 = level.aim_point()
		var prey := _pick_target((at - position) * Vector3(1, 0, 1), 7.0, 60.0)
		if prey:
			at = prey.position
		if mover.plunge(at):
			var to := Vector3(at.x - position.x, 0, at.z - position.z)
			if to.length() > 0.2:
				aim = to.normalized()
				facing = atan2(aim.x, aim.z)
			if weapon in MACES:
				play_action("Gada_Dive", 1.0, 0.06)
				arsenal.trail_glow = 1.8
			else:
				play_action("Overhead_Slam", 2.6, 0.06)
			action_left = 9.0
			arsenal_trail(true)
			_dive_streak = 0.12
			level.audio.play_at("swing2", global_position, -4.0, 0.8)
		return
	if attacking():
		if heavy and queued == "light":
			_then = "heavy"
		else:
			queued = "heavy" if heavy else "light"
		return
	if dodge_t > 0.0:
		if dodge_t > 0.3 or shoots:
			return
		# out of a roll straight into a blow
		aim = dodge_dir
		dodge_t = 0.0
		combo_i = 0
		var learned: String = level.styles.veera.out_of_dodge(heavy)
		_begin_move(learned if learned != "" else SliceMoves.KIT[weapon].dash, true)
		return
	combo_i = 0
	if parry.answer(heavy) != "":
		_begin_move(parry.answer(heavy))
		return
	_begin_move(SliceMoves.KIT[weapon].heavy if heavy else SliceMoves.KIT[weapon].light[0])


## The enemy he means: near the way he aims, nearest first.
func _pick_target(dir: Vector3, reach: float, cone := 55.0) -> SliceDemon:
	dir.y = 0
	if dir.length() < 0.1:
		dir = forward()
	var best: SliceDemon = null
	var least := INF
	for d in level.demons:
		if not is_instance_valid(d) or d.dead or not d.visible or d.state in ["dormant", "emerge", "blink"]:
			continue
		if d.has_method("has_gone") and d.has_gone(): # hidden for good: a blow must not turn towards him
			continue
		var to: Vector3 = d.met_at(position) - position
		var rise := absf(to.y)
		to.y = 0
		var dist: float = to.length() - d.radius
		if dist > reach or rise > (30.0 if weapon in SliceMoves.SHOOTS else 2.4) and not mover.state == "air":
			continue
		var off := rad_to_deg(dir.angle_to(to)) if to.length() > 0.3 else 0.0
		if off > cone and dist > 1.6: # one that close is meant wherever he looks
			continue
		var cost: float = dist + off * 0.05
		if cost < least:
			least = cost
			best = d
	return best


func _begin_move(id: String, keep_aim := false) -> void:
	id = level.styles.swap(id)
	move_id = id
	mv = SliceMoves.M[id]
	if weapon == "tree" and great and mv.has("wear"):
		mv = mv.duplicate()
		mv.range *= 1.25
		mv.dmg *= 1.6
	ct = mv.from
	hit_done = false
	queued = _then
	_then = ""
	charge = 0.0
	holding = false
	_charged_fx = false
	if finishing.is_empty() and not keep_aim:
		var a: Vector3 = level.aim_point() - global_position
		if level.mark.on():
			pass # the one he has marked
		elif level.using_pad and _stick().length() > 0.3:
			var st := _stick()
			a = level.views.right() * st.x + level.views.ahead() * st.y
		elif level.using_pad and Input.get_vector("s_aim_left", "s_aim_right", "s_aim_up", "s_aim_down").length() < 0.3: # no mouse to go by: whoever stands nearest, or straight on
			a = forward()
			var near := _pick_target(a, mv.get("range", 2.0) + mv.get("lunge", 0.0), 180.0)
			if near:
				a = near.position - position
		a.y = 0
		if a.length() > 0.2:
			aim = a.normalized()
	var reach: float = mv.get("range", 2.0)
	if finishing.is_empty() and mv.get("lunge", 0.0) > 0.0 and parry.stride(target) > 0.0: # on to the next one
		mv = mv.duplicate()
		mv.lunge += parry.stride(target)
	if finishing.is_empty() and level.mark.on(): # only the one he has marked
		var gap: float = level.mark.foe.position.distance_to(position) - level.mark.foe.radius
		target = level.mark.foe if gap < reach + mv.get("lunge", 0.0) + 0.6 else null
	elif finishing.is_empty() or not is_instance_valid(target):
		target = _pick_target(aim, reach + mv.get("lunge", 0.0), 40.0 if mv.get("shape", "") == "shot" else 60.0)
	if target == null and finishing.is_empty() and not level.mark.on() and mv.get("shape", "") != "shot":
		# nobody where he points, but somebody within a step: he means him, unless he is walking away
		var near := _pick_target(aim, minf(reach + mv.get("lunge", 0.0), 3.6), 180.0)
		if near and (_stick().length() < 0.3 or vel.dot(near.position - position) > 0.0):
			target = near
	if target == null and finishing.is_empty() and mv.get("shape", "") != "shot":
		for m in level.missions: # a cage, a drum, a post to be driven in: he means that
			var at: Vector3 = m.to_strike(self) if m is SliceMarks else Vector3.INF
			if at != Vector3.INF and Vector2(at.x - position.x, at.z - position.z).length() > 0.2:
				aim = ((at - position) * Vector3(1, 0, 1)).normalized()
	lunge = Vector3.ZERO
	var windup: float = maxf((mv.hit - mv.from) / mv.wind, 0.05)
	if target:
		var to: Vector3 = target.met_at(position) - position
		to.y = 0
		if to.length() > 0.1:
			aim = to.normalized()
		# steps in until the blow will just reach, and never through the enemy
		var gap: float = to.length() - target.radius - radius - (0.35 if reach < 3.0 or mv.get("limb", false) else reach * 0.45)
		lunge = aim * clampf(gap, -0.4, mv.get("lunge", 1.5)) / windup
	elif mv.get("shape", "") != "shot":
		lunge = aim * minf(mv.get("lunge", 0.0) * 0.4, 1.8) / windup
	facing = atan2(aim.x, aim.z) if mover.state != "hang" else facing
	close_t = 0.0
	if SliceTrialAngada.clean and mover.grounded(): # he runs up to the foe, then strikes standing: nothing pushes him during a blow
		var far := lunge.length() * windup if lunge.dot(aim) > 0.0 else 0.0
		lunge = Vector3.ZERO
		if target and far > 0.2:
			close_t = far / SPEED
	play_action(mv.clip, 1.0, 0.07)
	anim.seek(ct, true)
	if close_t > 0.0:
		anim.play("Jog_Fwd", 0.12, SPEED / 4.93)
	action_left = 99.0
	level.audio.play_at(mv.sound, global_position, -4.0, 1.0 if weapon != "spear" else 1.25)
	level.styles.veera.began()


## Ends whatever blow is under way.
func _end_attack() -> void:
	if combo_i < 0 and move_id == "":
		return
	combo_i = -1
	move_id = ""
	mv = {}
	queued = ""
	_then = ""
	holding = false
	charge = 0.0
	finishing = []
	lunge = Vector3.ZERO
	arsenal_trail(false)
	if arsenal:
		arsenal.whirl = 0.0
	if anim:
		anim.speed_scale = 1.0
	if model:
		model.rotation.y = 0.0


var _stood := Vector2.ZERO ## where he was a frame ago
var _held_up := 0.0 ## seconds he has pushed against something that does not give way


## How he stands still: at ease, or with his weapon up while somebody is at him.
func _stand() -> String:
	if level.loose.held:
		return "idle"
	if level._in_a_fight():
		_wary_till = level._clock + 1.5
	if level._clock < _wary_till:
		if weapon == "spear":
			return "Spear_Ready"
		if weapon in ["gada", "club", "fists"]:
			return "Gada_Ready"
	return "Polearm_Idle" if weapon in ["spear", "tree", "hammer"] else "idle"


func arsenal_trail(on: bool, limb := false) -> void:
	if arsenal:
		arsenal.trail_on = on
		arsenal.trail_limb = limb


var _climbs := 0.0
var close_t := 0.0 ## seconds he still runs up before the blow (trial)


func _tick_attack(dt: float) -> void:
	if close_t > 0.0:
		close_t -= dt
		if close_t <= 0.0:
			anim.play(mv.clip, 0.28) # counted at the speed of the wind-up: about 0.11 s
			anim.seek(ct, true)
		return
	var left := dt
	var id := move_id
	var was := ct
	while left > 0.0001 and attacking():
		var h := minf(left, 1.0 / 120.0)
		left -= h
		_step_attack(h)
	if move_id == id and id != "":
		anim.speed_scale = maxf((ct - was) / dt, 0.001)
		if absf(anim.current_animation_position - ct) > 0.05:
			anim.seek(ct, true)


func _step_attack(h: float) -> void:
	# a slow draw, a blow too quick to follow, then weight: that is what a hit feels like
	var speed: float = 2.5 if mv.has("back") and ct < mv.back else mv.wind
	if ct >= mv.hit + 0.05:
		speed = mv.rest
	elif ct >= mv.hit - 0.1:
		speed = mv.snap
	if mv.has("hold") and not hit_done and ct >= mv.hold and ct < mv.hold + 0.1:
		holding = input_enabled and Input.is_action_pressed("s_heavy") and (charge < 1.0 or level.styles.dhanvin.holds_on())
		if holding:
			charge = minf(1.0, charge + h / 0.8)
			speed = 0.05 if charge < 1.0 else 0.0
			if mv.get("shape", "") == "shot":
				_aim_on()
			if charge >= 1.0 and not _charged_fx:
				_charged_fx = true
				SliceKeys.feel("ready")
				SliceFx.burst(level, arsenal.tip() if arsenal else global_position, "gold", Vector3.UP, 0.5)
				level.audio.play_at("bell", global_position, -10.0, 1.4)
	else:
		holding = false
	ct += h * speed * level.styles.haste()
	if ct < mv.hit:
		turn_towards(aim, h, 22.0)
	else:
		lunge = Vector3.ZERO
	if holding:
		lunge = Vector3.ZERO
	if arsenal:
		arsenal.trail_glow = mv.get("glow", 1.0) + charge * 0.3
		arsenal_trail(ct > mv.hit - (0.13 if not mv.has("spin") else 0.2) and ct < (mv.get("again", 0.0) + 0.1 if mv.has("again") else mv.hit + 0.14), mv.get("limb", false))
		if arsenal.trail_on and arsenal.way() != Vector3.ZERO:
			_shed()
		arsenal.whirl = 1.0 if weapon == "sling" and ct < mv.hit and move_id != "f_round" else 0.0
	if mv.has("spin"):
		var sp: Array = mv.spin
		model.rotation.y = TAU * sp[2] * (clampf(inverse_lerp(sp[0], sp[1], ct), 0.0, 1.0) if mv.has("even") else smoothstep(sp[0], sp[1], ct))
	if not hit_done and ct >= mv.hit:
		hit_done = true
		_land_blow()
		if not attacking():
			return
	if not hit_done or level.styles.veera.round_again():
		return
	if not finishing.is_empty():
		if ct >= mv.out and finishing.size() > 1:
			finishing.pop_front()
			_begin_move(finishing[0])
		elif ct >= mv.to:
			_end_attack()
			stop_action()
		return
	if ct >= mv.out and not (weapon == "bow" and arrows <= 0) and (queued != "" or Input.is_action_pressed("s_attack") and input_enabled and not level.gifts.aiming()): # a held button that belongs to a god's power now is no next blow
		_chain()
		return
	# running on breaks off the recovery
	if ct >= mv.to or ct >= mv.out + 0.06 and _stick().length() > 0.3:
		_end_attack()
		stop_action()


func _chain() -> void:
	var kit: Dictionary = SliceMoves.KIT[weapon]
	var light: Array = kit.light
	var was := light.find(move_id)
	if queued == "heavy":
		var after: Array = kit.after
		tire(0.08)
		_begin_move(after[mini(was, after.size() - 1)] if was >= 0 else kit.heavy)
		if was < 0:
			combo_i = 0
		return
	combo_i = (was + 1) % light.size() if was >= 0 else 0
	tire(0.045)
	_begin_move(light[combo_i])


func _aim_on() -> void:
	var a: Vector3 = level.aim_point() - global_position
	a.y = 0
	if a.length() > 0.2:
		aim = a.normalized()
	target = _pick_target(aim, mv.range, 30.0)
	if target:
		aim = ((target.position - position) * Vector3(1, 0, 1)).normalized()
	if mover.state != "hang":
		facing = lerp_angle(facing, atan2(aim.x, aim.z), 0.2)


## What falls out of the band: gold when his devotion is great, leaves from the palm, dust from the hammer.
func _shed() -> void:
	var b := SliceBits.of(level)
	var at := arsenal.tip()
	if weapon == "gada" and bhakti >= max_bhakti * 0.75 and not mv.get("limb", false):
		b.throw("glow", 1, at, {"dir": arsenal.way(), "spread": 40.0, "speed": [1.0, 4.0], "fall": 2.0, "drag": 2.5, "life": [0.25, 0.6], "size": [0.02, 0.045], "colours": [Color(2.6, 1.7, 0.5), Color(2.0, 1.0, 0.2)]})
	elif weapon == "tree" and randf() < 0.5:
		b.throw("leaf", 1, at, {"dir": arsenal.way(), "spread": 40.0, "speed": [1.0, 4.0], "fall": 2.5, "drag": 2.0, "life": [0.6, 1.2], "size": [0.12, 0.24], "colours": [Color(0.30, 0.47, 0.12), Color(0.46, 0.52, 0.16)]})
	elif weapon == "hammer" and randf() < 0.4:
		b.throw("puff", 1, at, {"dir": arsenal.way(), "spread": 40.0, "speed": [0.4, 1.4], "fall": -0.2, "drag": 3.0, "life": [0.3, 0.6], "size": [0.12, 0.24], "colours": [Color(0.55, 0.45, 0.34)]})


func _land_blow() -> void:
	if not finishing.is_empty():
		_land_finish()
		return
	var c := mv.duplicate()
	var strong: float = 1.0 + charge * mv.get("charge", 0.0)
	if weapon == "tree" and great and c.has("charge") and charge > 0.9:
		level.devotion.hurl(self, c)
		return
	level.bag.better(c, weapon)
	c.dmg *= strong * (1.5 if focus > 0.0 else 1.0) * parry.bite()
	c.charge = charge
	if c.shape == "shot":
		_shoot(c)
		return
	if c.shape in ["slam", "ring"]:
		c.range += charge * 1.2
	level.hero_strike(self, c)
	level.styles.landed(c)
	if c.shape == "slam" or c.has("crash"):
		level.noise(global_position, SliceSenses.SLAM)
		level.ground_impact(global_position + forward() * c.get("crash", 1.3), 1.0 + charge * 0.9)
	if weapon == "tree":
		palm_life -= int(mv.get("wear", 1))
		level.rustle(global_position + forward() * 2.0 + Vector3(0, 1.2, 0), 1.6)
		if palm_life <= 0:
			SliceFx.burst(level, arsenal.tip(), "dust", Vector3.UP, 1.0)
			level.hud.toast("The palm breaks")
			drop_palm()


func _shoot(c: Dictionary) -> void:
	if c.shot == "spear":
		if spears <= 0:
			return
		spears -= 1
		arsenal.models.spear.visible = spears > 0
	elif c.shot == "arrow":
		if arrows <= 0:
			return
		arrows -= 1
		arrow_back = 0.0
	var from := arsenal.fist() if arsenal else global_position + Vector3(0, 1.4, 0)
	if arsenal and c.shot == "arrow":
		from = arsenal.archer.from + arsenal.archer.way * 0.45 if arsenal.archer.busy > 0.5 else arsenal.left_fist()
	elif arsenal and c.shot != "spear":
		from += forward() * 0.3
	if not level.styles.dhanvin.looses(c, from):
		level.hero_shot(from, _shot_at(), c)


## What a shot of his flies at.
func _shot_at() -> Vector3:
	var to: Vector3
	if is_instance_valid(target) and not target.dead:
		to = target.global_position + Vector3(0, target.tall() * (0.85 if charge > 0.8 else 0.62), 0)
	else:
		var a: Vector3 = level.aim_point()
		var flat := (a - global_position) * Vector3(1, 0, 1)
		if level.using_pad or flat.length() < 1.0:
			flat = aim * 11.0
		to = global_position + flat
		to.y = level.world.floor_at(Vector3(to.x, global_position.y + 1.0, to.z), 0.5, false).y + 0.5
	return to


# ------------------------------------------------------------------ weapons
## He lays every weapon down, or takes the gada up again.
func bare_hands(yes: bool) -> void:
	if yes == (weapon == "fists") or arsenal == null:
		return
	_end_attack()
	stop_action()
	if weapon == "tree":
		drop_palm("fists")
	else:
		weapon = "fists" if yes else String(weapons()[0])
		arsenal.draw(weapon)


func equip(what: String) -> void:
	if weapon == "fists" and what != "fists" and not dead:
		level.hud.toast("%s fights this enemy with empty hands" % me.name)
		return
	if what == weapon or dead or arsenal == null or not finishing.is_empty() or not takedown.is_empty():
		return
	if attacking():
		if not hit_done:
			return
		_end_attack()
		stop_action()
	if weapon == "tree":
		drop_palm(what)
		return
	weapon = what
	arsenal.draw(what)
	arsenal.models.spear.visible = arsenal.models.spear.visible and spears > 0
	level.audio.play_at("swing0", global_position, -10.0, 1.4)


func _cycle(by: int) -> void:
	var i := weapons().find(weapon)
	equip(weapons()[posmod(i + by, weapons().size())] if i >= 0 else weapons()[0])


func _get_spear() -> void:
	spears = mini(spears + 1, level.bag.spears())
	if weapon == "spear" and not arsenal._hands_free:
		arsenal.models.spear.visible = true


func drop_palm(next := "gada") -> void:
	if weapon != "tree":
		return
	weapon = next
	great = false
	arsenal.drop_tree()
	arsenal.draw(next)


# ------------------------------------------------------------------ what E does
func _near_things() -> void:
	if attacking() or bears:
		return
	if level.loose.held:
		level.tip = "[s_interact]  Set down" if level.loose.held.d.has("arms") else "[s_attack]  Throw      [s_interact]  Set it down"
		return
	var prey: SliceDemon = _stunned()
	if prey:
		level.tip = "[s_interact]  Finish %s" % ("her" if prey is SliceBoss and prey.plan.get("she", false) else "him")
	elif level.allies.fallen_by(position):
		level.tip = "[s_interact]  Help %s up" % level.allies.fallen_by(position).title
	elif level.world.country.in_thorns(position):
		level.tip = "Nothing but rock and thorn this way"
	elif not _silent_prey().is_empty():
		var keys := "[s_interact]" if not in_crown() or weapon in SliceMoves.SHOOTS else "[s_interact] or [s_attack]"
		level.tip = keys + ("  Drop on him" if mover.perch and _big(_silent_prey().d) else "  Silent takedown") + ("" if level.witnesses(_silent_prey().d).is_empty() else "   (another guard is looking!)")
	elif hidden() and level.someone_to_call():
		level.tip = "[s_call]  Call like a koel to draw one closer"
	elif level.devotion.offer(self) != "":
		level.tip = level.devotion.offer(self)
	elif level.loose.near(self):
		level.tip = level.loose.say(level.loose.near(self))
	elif me.fights and mover.grounded() and weapon != "tree" and not level.palm_near(position).is_empty():
		var p: Dictionary = level.palm_near(position)
		level.tip = "[s_interact]  Tear out the palm" if not p.great else "[s_interact]  Uproot the great palm" if level.devotion.has("tree") else level.devotion.how("tree")
	elif mover.state == "hang":
		level.tip = "[move]  Swing      [s_jump]  Fly off      [s_hang]  Back up into the tree"
	elif mover.perch and level.perch_hints > 0:
		level.tip = ("[s_jump]  Leap to the next tree" if mover.perch_ahead(level.views.way(_stick())) else "[move]  Look round for the next tree") + ("" if not mover.can_hang() else "      [s_hang]  Hang by your tail")
	elif not mover.perch and mover.home() and mover.grounded():
		level.tip = "[s_jump]  Back up into the tree"
	elif not mover.perch and level.perch_hints > 0 and mover.grounded() and mover.perch_ahead(level.views.way(_stick())):
		level.tip = "[s_jump]  Leap into the tree"
	elif level.hang_hints > 0 and mover.state == "ground" and mover.floor_kind in ["limb", "perch"] and mover.can_hang():
		level.tip = "[s_hang]  Hang by your tail"
	else:
		var n: Dictionary = level.grove.near(self)
		if n:
			level.tip = "[s_interact]  " + level.grove.info(n).say


## True when E was used up here.
func _act() -> bool:
	if bears:
		return true
	if attacking() and not hit_done:
		_finish_wish = 0.45 # once this blow has landed
		return false
	var prey: SliceDemon = _stunned()
	if prey:
		_begin_finish(prey)
		return true
	var friend: SliceAlly = level.allies.fallen_by(position)
	if friend and mover.grounded():
		friend.helped()
		play_action("PickUp_Table", 1.4, 0.12)
		return true
	var quiet := _silent_prey()
	if not quiet.is_empty():
		_begin_takedown(quiet)
		return true
	if level.devotion.act(self):
		return true
	if level.traps.near():
		return true
	var thing: SliceLoose.Thing = level.loose.near(self)
	if thing:
		drop_palm() # with a tree in his arms he lets it fall first
		level.loose.lift(self, thing)
		return true
	if mover.grounded() and weapon != "tree":
		var p: Dictionary = level.palm_near(position) if me.fights else {}
		if not p.is_empty() and (not p.great or level.devotion.has("tree")):
			_end_attack()
			uproot = {"palm": p, "t": 0.0}
			var to: Vector3 = p.at - position
			to.y = 0
			facing = atan2(to.x, to.z)
			_hands_free(true)
			play_action("Rope_Pull", 1.15 if not p.great else 0.62, 0.12)
			action_left = 99.0
			level.audio.play_at("growl0", global_position, -8.0, 0.8)
			return true
		var n: Dictionary = level.grove.near(self)
		if n:
			level.grove.begin(self, n)
			return true
	return false


## Lifts a weapon he has just made, for a moment.
func show_off(what: String) -> void:
	equip(what)
	level.close_up(1.5)
	play_action("Bow_Draw" if what == "bow" else "Overhead_Slam", 1.0, 0.15)
	anim.seek(0.4 if what == "bow" else 0.12, true)
	action_left = 99.0
	flourish = 1.1
	SliceFx.burst(level, global_position + Vector3(0, 2.8, 0), "blessing", Vector3.DOWN, 0.8)
	level.audio.play("bell", -9.0)
	level.hud.toast(SliceMoves.KIT[what].name + (": on your weapon wheel  [s_wheel]" if level.bag.made(what) else " is stronger now"))


func _tick_uproot(dt: float) -> void:
	var was: float = uproot.t
	uproot.t += dt
	var p: Dictionary = uproot.palm
	var secs := 1.6 if p.great else 0.85
	var k: float = uproot.t / secs
	level.shake_palm(p, k)
	for beat in [0.25, 0.55] if not p.great else [0.25, 0.6, 0.95, 1.3]:
		if was < beat and uproot.t >= beat:
			SliceFx.burst(level, p.at + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.7)
			level.kick(0.05 if not p.great else 0.12)
			level.audio.play_at("step", p.at, 0.0, 0.5)
	if k < 1.0:
		return
	uproot = {}
	stop_action()
	arsenal.free_hands(false)
	weapon = "tree"
	great = p.great
	palm_life = SliceMoves.PALM_LIFE + (4 if great else 0)
	arsenal.take_tree(level.pull_palm(p))
	level.ground_impact(p.at, 1.6 if great else 0.8)
	level.noise(p.at, SliceSenses.UPROOT)
	if great:
		level.kick(0.35)
		level.devotion.shake_them(p.at)
	level.hud.toast("Hold [s_heavy]  to hurl the whole tree" if great else "Uprooted palm: sweep with light blows, crush with heavy ones")


## A rakshasa too hurt to stand straight, close enough to finish.
func _stunned() -> SliceDemon:
	if not me.fights:
		return null
	if not mover.grounded():
		return null
	var best: SliceDemon = null
	for d in level.demons:
		if is_instance_valid(d) and not d.dead and (d.state == "stunned" or d.state == "opened" and d.at_mercy) and d.position.distance_to(position) < 3.6 + d.radius:
			if best == null or d.position.distance_to(position) < best.position.distance_to(position):
				best = d
	return best


func _begin_finish(d: SliceDemon) -> void:
	_end_attack()
	target = d
	combo_i = 0
	var sets: Array = SliceMoves.KIT[weapon].finish
	finishing = (sets[randi() % sets.size()] as Array).duplicate()
	d.held_still()
	invuln = 3.0
	level.close_up(2.2)
	if d is SliceBoss and d.hp <= 1.0:
		level.last_blow = SliceLastBlow.on(level, d)
	_begin_move(finishing[0])


## The last blow of a finisher has done its work: he may go straight on to the next foe.
func finished() -> bool:
	return finishing.size() == 1 and hit_done and ct >= mv.out


func _land_finish() -> void:
	var last := finishing.size() == 1
	if is_instance_valid(target) and not target.dead:
		level.finish_blow(self, target, last)
		if last:
			invuln = 0.6
			hp = minf(max_hp, hp + 12.0)
			bhakti = minf(max_bhakti, bhakti + 12.0)
			level.styles.veera.finished(target)
	if last and mv.has("slam"):
		level.ground_impact(global_position + forward() * 1.3, 1.5)


## He slipped a blow at the very last moment: time slows, his next blows bite.
func _last_moment() -> void:
	focus = 2.0
	bhakti = minf(max_bhakti, bhakti + 8.0)
	level.slow_motion(0.3, 0.45)
	level.hud.toast("Last-moment dodge! Stronger blows")
	SliceFx.burst(level, global_position + Vector3(0, 0.8, 0), "gold", Vector3.UP, 0.7)
	level.audio.play("bell", -10.0)


# ------------------------------------------------------------------ the tail
func v_pos() -> Vector3:
	return mover.bough.p if not mover.bough.is_empty() else position


func tail_hang(move: Vector3) -> void:
	if dead or not finishing.is_empty() or dodge_t > 0.0:
		return
	if mover.state == "hang":
		mover.climb_back()
		return
	if mover.state in ["ground", "air"]:
		mover.face = forward()
	if mover.hang(move if move.length() > 0.3 else _way_to_prey()):
		level.hang_hints -= 1
	elif mover.perch_ahead(move):
		mover.vault(mover.perch_ahead(move))
	elif mover.state in ["air", "ground", "limb"] and not (SliceKeys.pad and mover.state == "air"): # in the air the stick is pressed by accident
		level.hud.toast("No branch within reach of his tail", true)


## Towards the nearest one below who has not seen him: he hangs from the bough on that side.
func _way_to_prey() -> Vector3:
	var best := Vector3.ZERO
	var least := 6.0
	for d in level.demons if mover.perch else []:
		if is_instance_valid(d) and not d.dead and d.unaware():
			var to: Vector3 = (d.position - position) * Vector3(1, 0, 1)
			if to.length() < least:
				least = to.length()
				best = to.normalized()
	return best


# ------------------------------------------------------------------ stealth
func crouch(on: bool) -> void:
	if on == crouching or on and (not mover.grounded() or dead or not finishing.is_empty()):
		return
	crouching = on
	if on and weapon == "tree":
		drop_palm()


## Only the crouch button makes him crouch. Crouching in leaves, not striking or rolling: nobody sees him.
func hidden() -> bool:
	return hide_t > 0.2


## Among the boughs of a tree, or hanging from one.
func in_crown() -> bool:
	return mover.state == "hang" or mover.grounded() and mover.floor_kind in ["limb", "perch"]


func _sneak(dt: float) -> void:
	if crouching and (mover.on_climb() or mover.state in ["swim", "hang", "hoist", "vault"]):
		crouching = false
	var in_leaves: bool = crouching and mover.grounded() and mover.floor_kind in ["land", "box"] and not attacking() and dodge_t <= 0.0 and level.world.cover_at(position.x, position.z)
	if in_leaves and hide_t == 0.0:
		level.rustle(position + Vector3(0, 0.7, 0), 0.35)
		level.audio.play_at("step", position, -12.0, 1.7)
	var was := hidden()
	hide_t = hide_t + dt if in_leaves else 0.0
	if hidden() != was:
		level.audio.play_at("step", position, -9.0, 0.7 if hidden() else 1.3)
	_sink(dt)


var stone_pace := 1.0 ## 1 as always; less while stone weighs on his legs (extras/stone_feet.gd)
var _shade := 0.0
static var _shade_mat: ShaderMaterial


static func shade_paint() -> ShaderMaterial:
	if _shade_mat == null:
		_shade_mat = ShaderMaterial.new()
		_shade_mat.shader = load("res://slice/shade.gdshader")
	return _shade_mat


## Hidden, his colours sink into the shade of the leaves.
func _sink(dt: float) -> void:
	var was := _shade
	_shade = move_toward(_shade, 1.0 if hidden() else 0.0, dt * 5.0)
	if _shade == was:
		return
	shade_paint().set_shader_parameter("k", _shade)
	if was == 0.0 or _shade == 0.0:
		for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
			if m.material_overlay != null and m.material_overlay != _shade_mat:
				m.material_overlay.next_pass = _shade_mat if _shade > 0.0 else null
			else:
				m.material_overlay = _shade_mat if _shade > 0.0 else null


## The call of a koel. The nearest guard comes to see what sits there.
func bird_call() -> void:
	if dead or call_cd > 0.0 or attacking() or mover.state == "swim":
		return
	call_cd = 2.5
	level.audio.play_at("koel", position + Vector3(0, 1, 0), 2.0)
	level.call_one(position)


## Someone on the ground beside him who does not know he is there.
func _prey_beside() -> Dictionary:
	if not mover.grounded() or not crouching:
		return {}
	var best := {}
	var least := 2.3 if not hidden() else 3.0
	for d in level.demons:
		if not is_instance_valid(d) or d.dead or d.heavy() or not d.unaware():
			continue
		var to: Vector3 = d.position - position
		if absf(to.y) > 1.2:
			continue
		to.y = 0
		# from the leaves he takes anyone, in the open only from behind
		if not hidden() and to.length() > 0.2 and d.forward().dot(to.normalized()) < 0.1:
			continue
		if to.length() < least:
			least = to.length()
			best = {"d": d, "drop": false, "beside": true}
	return best


## Takes hold of him, pulls him along into the leaves, one twist.
func _tick_grab(dt: float) -> void:
	var k := takedown
	var d = k.d
	if not is_instance_valid(d) or d.dead and k.step == 0:
		look.reach_to(position, 0.0)
		takedown = {}
		return
	var way: Vector3 = k.way
	var grip := smoothstep(0.0, 0.24, k.t)
	var pull := smoothstep(0.34, 0.8, k.t)
	if k.step == 0:
		var at: Vector3 = (k.at as Vector3).lerp((k.from as Vector3) + way * 0.62, pull if k.leaves else 0.0)
		at.y = level.world.floor_at(at + Vector3(0, 0.4, 0), 0.5, false).y
		d.position = at
		d.facing = lerp_angle(k.yaw, atan2(way.x, way.z), grip)
		var mine: Vector3 = (k.from as Vector3).lerp(at - way * 0.62, grip)
		mine.y = level.world.floor_at(mine + Vector3(0, 0.4, 0), 0.5, false).y
		mover.pos = mine
		position = mine
		_shown = mine
		facing = atan2(way.x, way.z)
		look.reach_to(at + Vector3(0, d.tall() * 0.84, 0) + way * 0.1, smoothstep(0.02, 0.22, k.t))
		# bent back over his arm, the guard's knees give way
		d.model.rotation.x = -0.42 * pull
		d.model.position.y = -0.3 * pull
		if k.t > 0.24 and not k.has("held"):
			k.held = true
			if not k.leaves:
				crouching = false # he rises behind him and hauls him back
				play_clip("idle", 0.22)
			d.play_action("Hit_Chest", 0.55, 0.08)
			level.audio.play_at("hit0", d.position, -16.0, 1.3)
			if k.leaves:
				level.rustle(position + Vector3(0, 0.9, 0), 0.9)
		if k.t >= 0.92:
			k.step = 1
			look.reach_to(at, 0.0)
			d.seized = false
			level.silent_kill(self, d, "back")
			var fall: Tween = d.create_tween().set_parallel()
			fall.tween_property(d.model, "rotation:x", 0.0, 0.5)
			fall.tween_property(d.model, "position:y", 0.0, 0.5)
			crouching = k.low # as the player had him
			k.back = position
	elif k.t < 1.42:
		# lets him down where he stood, stepping back from under him
		play_clip("Crouch_Fwd", 0.15, -1.5)
		var p: Vector3 = (k.back as Vector3) - way * 1.15 * smoothstep(0.92, 1.4, k.t)
		p = level.world.collide(p, 0.35).p
		p.y = level.world.floor_at(p + Vector3(0, 0.4, 0), 0.5, false).y
		mover.pos = p
		position = p
		_shown = p
	else:
		takedown = {}


## Someone who has not seen him, right below or right beside him: {d, drop}.
func _silent_prey() -> Dictionary:
	if not me.fights:
		return {}
	var beside := _prey_beside()
	if not beside.is_empty():
		return beside
	var above := mover.state == "hang" or mover.grounded() and mover.floor_kind in ["limb", "perch"]
	if not above:
		return {}
	# only who stands right underneath: below the leaves of his tree, or below the bough
	var reach := clampf(mover.perch.wide, UNDER.x, UNDER.y) if mover.perch else UNDER.x
	var way: Vector3 = level.views.way(_stick())
	if way.length() < 0.3:
		way = forward()
	var from: Vector3 = mover.bough.p if mover.state == "hang" else position
	var best := {}
	var least := INF
	for d in level.demons:
		if not is_instance_valid(d) or d.dead or not d.unaware() or _big(d) and not mover.perch or d.group == "boss":
			continue
		var to: Vector3 = d.position - from
		var flat := Vector2(to.x, to.z).length()
		if to.y > -1.8 or to.y < -13.0 or flat > minf(reach, 1.6 - to.y):
			continue
		var neck: Vector3 = d.position + Vector3(0, d.tall() * 0.92, 0)
		var cost := flat - 1.8 * (way.normalized().dot(Vector3(to.x, 0, to.z) / maxf(flat, 0.5)))
		if cost >= least or not level.world.sees(from + Vector3(0, 1.0, 0), neck):
			continue
		least = cost
		var far: float = from.distance_to(neck) - SliceMover.HANDS
		best = {"d": d, "drop": mover.state != "hang" or far > SliceMover.ROPE_MAX or far < 0.05 or to.y > -2.6}
	return best


## Somebody one blow from above does not fell.
func _big(d: SliceDemon) -> bool:
	return d.heavy() or d.kind == "captain"


const UNDER := Vector2(2.7, 4.0) ## so far aside somebody still counts as underneath: by the tail, and at most from the top of a wide tree


func _begin_takedown(q: Dictionary) -> void:
	_end_attack()
	stop_action()
	var d: SliceDemon = q.d
	takedown = {"d": d, "t": 0.0, "drop": q.drop, "step": 0, "at": d.position, "yaw": d.facing}
	d.seized = not q.drop
	invuln = 2.5
	if q.has("beside"):
		var way: Vector3 = (d.position - position) * Vector3(1, 0, 1)
		takedown.merge({"beside": true, "from": position, "leaves": hidden(), "low": crouching, "way": way.normalized() if way.length() > 0.1 else forward()})
		play_clip("Crouch_Idle", 0.15)
		level.close_up(1.4)
		return
	if not q.drop: # on the way down the camera stays back, or it flies through the crown with him
		level.close_up(2.0)
	if q.drop:
		if mover.state == "hang" or mover.on_climb():
			mover.let_go(0.0)
		else:
			takedown.home = mover.perch
			if mover.perch:
				level.canopy.leave(mover)
			mover.leave_perch()
		mover.dive_at(d.position)
		play_action("Drop_On", 1.0, 0.08)
		action_left = 9.0


func _tick_takedown(dt: float) -> void:
	var k := takedown
	var d = k.d
	k.t += dt
	invuln = maxf(invuln, 0.3)
	if k.has("beside"):
		_tick_grab(dt)
		return
	if not is_instance_valid(d) or d.dead and k.step == 0:
		mover.aim_at = Vector3.INF
		mover.diving = false
		takedown = {}
		return
	if k.drop:
		if k.step == 0:
			mover.steer_dive(d.position - (forward() * (0.7 + d.radius * 0.5) if d.position.distance_to(position) > 0.5 else Vector3.ZERO)) # who walks on is still under him when he comes down
			var to: Vector3 = (d.position - position) * Vector3(1, 0, 1)
			if to.length() > 0.9:
				turn_towards(to, dt, 14.0)
		if k.step == 0 and (position.y - d.position.y < 1.2 or mover.grounded()):
			k.step = 1
			stop_action()
			play_action("Drop_End", 1.0, 0.03)
			action_left = 0.62
			land_lock = 0.3
			if _big(d): # too big to be felled at one blow: he reels, and everybody has heard it
				d.take_hit(minf(d.max_hp * 0.3, 90.0), position, 2.2, "down", 60.0)
				if not d.dead:
					d.daze(2.4, true)
				level.ground_impact(position, 0.5 if k.get("home") else 1.0) # little dust under a tree: it would hide them both
				level.noise(position, SliceSenses.LANDING)
			else:
				level.silent_kill(self, d)
			SliceKeys.feel("ground")
			if k.get("home"):
				mover.way_home(k.home)
			k.t = 0.0
		elif k.step == 1 and Input.is_action_just_pressed("s_jump"):
			k.up = true # pressed while the blow is still landing: he goes as soon as it has
		if k.step == 1 and k.get("up", false) and k.t > 0.16 and mover.grounded():
			takedown = {}
			jump(level.views.way(_stick()))
			return
		if k.step == 1 and k.t > 0.34:
			takedown = {}
		if k.t > 2.5:
			takedown = {}
		return
	# hanging: reach down, take hold of the head, lift, twist, let fall
	var neck: Vector3 = k.at + Vector3(0, d.tall() * 0.92, 0)
	var lift := smoothstep(0.42, 0.72, k.t) * 0.45
	if k.step < 2:
		mover.aim_at = neck + Vector3(0, lift, 0)
		d.position = k.at + Vector3(0, lift, 0)
		look.reach_to(neck + Vector3(0, lift, 0), smoothstep(0.05, 0.38, k.t))
	if k.step == 0 and k.t >= 0.4:
		k.step = 1
		d.play_action("Hit_Chest", 0.7, 0.08)
		level.audio.play_at("hit0", d.position, -14.0, 1.3)
	if k.step == 1:
		d.facing = k.yaw + 2.1 * smoothstep(0.82, 0.9, k.t)
		if k.t >= 0.9:
			k.step = 2
			look.reach_to(neck, 0.0)
			mover.aim_at = Vector3.INF
			d.seized = false
			level.silent_kill(self, d)
	if k.step == 2 and k.t > 1.25:
		takedown = {}


func dodge(dir: Vector3) -> void:
	if dead or bears:
		return
	if mover.on_climb() or mover.state == "hang":
		mover.let_go()
		return
	if mover.state == "vault":
		return
	if mover.perch: # he lets himself fall out of the tree
		level.canopy.leave(mover)
		mover.leave_perch()
		mover.vel = dir.normalized() * 3.0
		return
	if not finishing.is_empty():
		return
	if dodge_cd > 0.0 or not mover.grounded() or not level.limits.dash():
		return
	_end_attack()
	parry.drop()
	uproot = {}
	level.grove.stop(self)
	land_lock = 0.0
	dodge_dir = dir.normalized()
	facing = atan2(dodge_dir.x, dodge_dir.z)
	var l := anim.get_animation("Roll").length if anim and anim.has_animation("Roll") else 0.8
	play_action("Roll", 2.0, 0.05) # the trial's: on the way from 0.1 to 1.0 s, twice as fast as it was made
	anim.seek(0.1, true)
	tire(0.06)
	dodge_t = 0.45
	dodge_cd = 0.75 if level.bag.swift <= 0.0 else 0.5
	invuln = 0.48
	SliceFx.burst(level, global_position + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.6)
	_wisp(-dodge_dir)
	level.audio.play_at("swing1", global_position, -8.0, 0.7)


## A breath of torn air that stays behind him: short thin lines, gone at once. (Ribbons from
## his limbs were tried twice and looked like wire.)
func _wisp(back: Vector3) -> void:
	SliceBits.of(level).throw("glow", 9, position + Vector3(0, 0.35, 0) + back * 0.3, {"dir": back, "spread": 9.0, "speed": [1.5, 5.0], "round": 0.35, "high": 1.0, "fall": 0.0, "drag": 5.0,
		"life": [0.14, 0.30], "size": [0.022, 0.04], "long": 5.0, "colours": [Color(0.85, 0.92, 0.95), Color(0.70, 0.76, 0.78)]})


func bhakti_wave() -> void:
	if dead or power_cd > 0.0 or mover.plunging or not finishing.is_empty() or not takedown.is_empty():
		return
	var takes: float = level.styles.bhakta.wave_cost()
	if bhakti < 40.0:
		level.hud.toast("Not enough Bhakti", true)
		return
	bhakti = maxf(0.0, bhakti - takes)
	power_cd = 1.0
	SliceKeys.feel("wave")
	_end_attack()
	if mover.grounded():
		play_action("Spell_Simple_Shoot", 1.6, 0.05)
	if not level.styles.bhakta.wave(global_position, takes > 40.0):
		level.wave_out(global_position)


## How much health he lacks that nothing is mending yet.
func mend_wish() -> float:
	return max_hp - hp - heal_left


func use_salve() -> bool:
	if dead or salves <= 0 or hp >= max_hp:
		return false
	salves -= 1
	poison = 0.0
	heal_left += 55.0 * level.bag._more()
	SliceFx.burst(level, global_position + Vector3(0, 1, 0), "gold", Vector3.UP, 0.4)
	level.audio.play("bell", -14.0)
	return true


## magic: smoke, spells, curses. Some blessings and powers turn those aside.
## Thrown off his feet by something heavy: he flies back, catches himself on one hand
## and is up again. Nothing else hits him on the way.
func knock(way: Vector3) -> void:
	if dead or level.in_scene() or not mover.grounded() or level.devotion.has("stance") and velocity_flat() < 0.6:
		return
	_end_attack()
	stop_action()
	facing = atan2(-way.x, -way.z)
	play_action("Knocked", 1.0, 0.05)
	land_lock = 0.55
	invuln = maxf(invuln, 0.75)
	SliceFx.burst(level, mover.pos, "dust", -way.normalized(), 0.8)


func take_hit(dmg: float, from: Vector3, magic := false) -> bool:
	if level.in_scene() or level.stage == "won": # the level is won: nothing harms him on his way out
		return false
	if dead or invuln > 0.0 or dodge_t > 0.0:
		if dodge_t > 0.22 and focus <= 0.0 and not dead:
			_last_moment()
		return false
	if level.stage == "boss" and level.arena: # who falls often at one stage is hit a little softer
		dmg *= 1.0 - 0.1 * mini(level.arena.falls, 4)
	dmg = level.devotion.soften(dmg, from, magic)
	if level.bag.ward > 0.0:
		dmg *= 0.67
	if dmg <= 0.0:
		return false
	var firm: bool = level.devotion.has("stance") and mover.grounded() and velocity_flat() < 0.6
	if firm:
		dmg *= 0.65
	dmg *= SliceDifficulty.of("hurts")
	if parry.softens() < 1.0: # behind his weapon
		hp -= minf(dmg * parry.softens(), hp - 1.0)
		parry.blocks(from)
		return true
	hp -= dmg
	if hp <= 0.0 and not _rose and level.devotion.has("sanjeevani"):
		_rise_again()
		return true
	level.grove.stop(self)
	level.traps.stop()
	level.loose.drop()
	if flourish > 0.0:
		flourish = 0.0
		anim.speed_scale = 1.0
	crouch(false)
	last_hit = Time.get_ticks_msec() / 1000.0
	tire(0.08)
	flash(0.7)
	SliceKeys.feel("hurt", clampf(dmg / 24.0, 0.45, 1.0))
	if mover.perch and not firm and hp > 0.0 and dmg >= 10.0: # nobody keeps his seat under a hard blow
		thrown_off(from)
	elif not attacking() and dodge_t <= 0.0 and mover.grounded() and not firm:
		play_action("Hit_Chest", 1.6, 0.05)
	var push := global_position - from
	push.y = 0
	if push.length() > 0.01 and not firm:
		mover.shove(push.normalized() * 0.4)
	level.devotion.calm.broken() # a blow ends his meditation
	level.audio.play("hurt", -3.0)
	level.hud.hurt()
	SliceFx.burst(level, global_position + Vector3(0, 1.1, 0), "ichor", (push.normalized() + Vector3.UP * 0.4), 0.5)
	if hp <= 0.0:
		hp = 0.0
		dead = true
		death_t = 0.0
		_end_attack()
		uproot = {}
		gather = {}
		takedown = {}
		caught = null
		poison = 0.0
		flying = false
		mounted = false
		mover.let_go()
		mover.plunging = false
		deaths += 1
		play_action("Death01", 1.0, 0.1)
		died.emit(self)
	return true


## Sanjeevani: once in every level the herbs of Hanuman's mountain raise him.
var _rose := false


func _rise_again() -> void:
	_rose = true
	hp = max_hp
	poison = 0.0
	invuln = 2.5
	level.slow_motion(0.35, 0.8)
	level.hud.toast("The herbs of Hanuman's mountain: he rises again")
	level.audio.play("conch", -4.0)
	SliceFx.burst(level, global_position + Vector3(0, 1.0, 0), "gold", Vector3.UP, 2.4)
	for d in level.demons:
		if is_instance_valid(d) and not d.dead and d.position.distance_to(position) < 5.0:
			d.take_hit(10.0, position, 3.0, "down", 10.0)


func velocity_flat() -> float:
	return Vector2(mover.vel.x, mover.vel.z).length()


## The net has him: he hangs in it until he is through (traps/snare.gd).
func net_him(trap) -> void:
	_end_attack()
	uproot = {}
	level.grove.stop(self)
	level.traps.stop()
	crouch(false)
	dodge_t = 0.0
	land_lock = 0.0
	stop_action()
	_hands_free(true)
	caught = trap


## Something struck him where he sits in a tree (an arrow, a stone, a hard blow): he loses
## his hold, falls backwards out of the leaves, away from it, and lands on his feet.
func thrown_off(from: Vector3) -> void:
	if not mover.perch or dead:
		return
	var away := (position - from) * Vector3(1, 0, 1)
	away = away.normalized() if away.length() > 0.1 else -forward()
	_end_attack()
	crouch(false)
	level.canopy.leave(mover)
	mover.leave_perch()
	mover.vel = away * 3.4 + Vector3(0, 2.2, 0)
	mover.jumps_left = 0 # no leap back up out of the fall
	mover.fall_from = mover.pos.y
	facing = atan2(-away.x, -away.z)
	aim = -away
	play_action("Thrown_Off", 1.0, 0.05)
	action_left = 9.0


func out_of_net(at: Vector3) -> void:
	caught = null
	var high := position.y - at.y
	mover.place(at)
	invuln = maxf(invuln, 1.0)
	stop_action()
	if high > 0.4: # he falls out of it, and lands by himself
		mover.pos.y = at.y + high
		mover.leave_perch()
		mover.vel = Vector3.ZERO
		mover.fall_from = mover.pos.y
		position = mover.pos
		return
	position = mover.pos
	land_lock = 0.3
	play_action("Leap_Land", 1.2, 0.05)


## Garuda's feather turns the poison away, and it is seen to.
func feather() -> void:
	SliceBits.of(level).throw("leaf", 18, position + Vector3(0, 1.0, 0), {"spread": 90.0, "speed": [0.8, 2.6], "round": 0.4, "high": 0.6, "fall": 1.2, "drag": 1.6, "life": [0.7, 1.4], "size": [0.24, 0.42], "spin": 0.7,
		"colours": [Color(1.0, 0.74, 0.22), Color(0.86, 0.46, 0.12), Color(1.0, 0.9, 0.62)]})
	level.audio.play_at("wind", position, -6.0, 1.5)


## A poisoned dart: slow, but a salve or the balm ends it.
func sting(much: float) -> void:
	if level.devotion.has("garuda"):
		feather()
		return
	if poison <= 0.0:
		level.hud.toast("Poison! Banyan balm or a salve stops it  [s_heal]")
	poison = minf(poison + much, 30.0)


func revive(at: Vector3) -> void:
	dead = false
	if skel and skel.has_node("Breath"):
		SliceBreath.of(skel).spent = 0.0
	poison = 0.0
	caught = null
	crouching = false
	hp = max_hp
	heal_left = 0.0
	# whatever he was in the middle of is over
	if not takedown.is_empty() and is_instance_valid(takedown.d) and not takedown.d.dead:
		takedown.d.seized = false
		takedown.d.model.rotation.x = 0.0
		takedown.d.model.position.y = 0.0
	takedown = {}
	uproot = {}
	gather = {}
	dodge_t = 0.0
	mover.aim_at = Vector3.INF
	mover.plunging = false
	if look:
		look.reach_to(position, 0.0)
	salves = max_salves
	mover.place(at)
	position = mover.pos
	land_lock = 0.0
	stop_action()
	invuln = 1.5
	_end_attack()
	spears = level.bag.spears()
	arrows = SliceMoves.QUIVER
