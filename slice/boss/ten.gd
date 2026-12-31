class_name SliceTen
extends SliceArts
## The Ten-Faced Guard (chapter 10, Rama and Ravana): nine faces, and each is broken by the gift of one god,
## in the order Angada was given them. The tenth is his father's: no blow ends it, only the mace laid down.
## What a stage of his may say besides boss.gd and lord.gd (numbers in tools/levels/bosses.py):
##   shield   he holds a shield before him; "turns": how fast he can turn. A blow from behind breaks him ("behind")
##   flood    smoke lies over the whole ring until the wind takes it
##   burns    the thorn trees and he himself stand in flames until it rains
##   thorns   so much it hurts to strike him while the thorns stand
##   heavy    the ground gives way under his weight, to this share of his height; the sea lifts him
##   father   the tenth
## Every face also breaks without its gift: four points of parried blows (a clean one counts two), a stray arrow of his king,
## or fire out of the ground (slice/extras/torn_field.gd calls caught_by).
## "pools" in his file: water that stands in the ring from the start, [x, z, radius] from its middle.

const GOLDEN := Color(0.50, 0.31, 0.10)

var _shield: Node3D
var _flames: Array[Node3D] = []
var _aloft := 0.0 ## seconds the sea still holds him
var _pricked := 0.0
var _part_ := "" ## of the tenth: comes, waits, laid, walks, gone
var _part_t := 0.0
var _said_ := 0
var _twins: Array[Node3D] = [] ## the faces his blows have made
var _mace: Node3D
var _fists := 0 ## how often they have come at him and stopped
var _fist_t := -1.0
var _struck_gold := 0
var _size := 1.0 ## each time his fists stop he is less of a giant: at last he is as tall as Vali was

const TALK := [[0.3, "angada", "No. I didn't.", 2.4], [3.0, "", "I'd still be alive.", 2.8], [6.2, "angada", "I don't know. Maybe you wouldn't have listened to me. You never did.", 5.4]]


func prepare(p: Dictionary, a: SliceArena, from_stage := 0) -> void:
	super(p, a, from_stage)
	for m in meshes: # smoke and use have taken the shine from him
		for i in m.get_surface_override_material_count():
			if m.get_surface_override_material(i) is ShaderMaterial:
				m.get_surface_override_material(i).set_shader_parameter("dull", 0.8)
	for q in p.get("pools", []):
		var spot: Vector3 = arena.centre + Vector3(q[0], 0, q[1])
		_open_ground("pool", spot, q[2])
	if _stage().has("wears"):
		_wear(_stage().wears)
	_face_on()


func _stage() -> Dictionary:
	return plan.stages[stage]


func _turn_stage() -> void:
	_face_off()
	super()
	_face_on()
	var h: SliceHero = level.hero # the god who goes leaves him some of his breath
	if not h.dead:
		h.hp = minf(h.max_hp, h.hp + h.max_hp * 0.35)
		SliceGodFx.glow(level, h.position + Vector3(0, 1.1, 0), 0.5, Color(1.0, 0.72, 0.34), 1.6)


## What belongs to the face he has just put on.
func _face_on() -> void:
	var s := _stage()
	if s.get("shield", false):
		_shield = SliceRakshasa.give(skel, "shield", "L", 1.25)
	if s.get("flood", false):
		arena.flood(true, 1.2)
	if s.get("burns", false):
		_kindle_all()
	if s.has("thorns"):
		_grow_thorns()
	if s.has("heavy"):
		_deep = float(s.heavy)
	if s.get("father", false):
		_become_father()


## His men come once to a face, not again after every fall of Angada's.
func _can(m: Dictionary) -> bool:
	return super(m) and not (m.get("once", false) and (_helpers() > 0 or level.arena.told.has("men%d" % stage)))


func _go_summon() -> void:
	level.arena.told["men%d" % stage] = true
	super()


func _face_off() -> void:
	if is_instance_valid(_shield):
		_shield.get_parent().queue_free()
	_shield = null
	if _stage().get("flood", false):
		arena.flood(false, 0.8)
	_put_out()
	for n in _shell:
		if is_instance_valid(n):
			n.get_parent().queue_free()
	_shell.clear()
	_aloft = 0.0
	_turned = 0
	_deep = 0.27


## Something of the battlefield has struck him: his face gives way.
func caught_by(words: String) -> void:
	if dead or guard.is_empty() or broken > 0.0 or _bodiless() or state in ["turn", "stunned", "held", "emerge", "dead", "blink", "exposed"]:
		return
	level.hud.toast(words)
	break_guard()


var _turned := 0 ## what his face has suffered from parried blows

func turned_aside(clean: bool, from: Vector3) -> void:
	super(clean, from)
	if guard.is_empty() or broken > 0.0:
		return
	_turned += 2 if clean else 1
	SliceFx.burst(level, position + Vector3(0, tall() * 0.85, 0), "gold", Vector3.UP, 0.8)
	_once("turned", "The blow you turned aside has cracked his golden face. Again!")
	if _turned >= 4:
		_turned = 0
		level.hud.toast("The face breaks! Strike!")
		break_guard()


func break_guard() -> void:
	var held := broken <= 0.0 and not guard.is_empty() and not dead
	super()
	if not held:
		return
	if _stage().get("flood", false):
		arena.flood(false, 0.5)
	if _stage().get("burns", false):
		_put_out()
	if _stage().has("heavy"):
		_aloft = 3.6
	if not state in ["exposed", "turn", "stunned", "held", "emerge", "dead", "blink"]: # whatever he was about, it is over
		stop_action()
		_clear_marks()
		open_up(3.4, "mud" if _stage().get("burns", false) else "guard")


func _every_frame(dt: float) -> void:
	var was := broken
	super(dt)
	_pricked = maxf(0.0, _pricked - dt)
	_aloft = maxf(0.0, _aloft - dt)
	if was > 0.0 and broken <= 0.0 and not dead: # the face closes again
		if _stage().get("flood", false):
			arena.flood(true, 1.2)
		if _stage().get("burns", false):
			_kindle_all()
	if _stage().get("father", false) and not dead:
		_tenth(dt)


## His weight presses him into the ground; the sea takes it from him.
func _finish(dt: float, before: Vector3) -> void:
	if _stage().has("heavy") and _aloft <= 0.0 and state != "turn":
		var keep := state
		_in_hole = true
		state = "rest" # the only one, besides an opening, in which arts.gd leaves him in the ground
		super(dt, before)
		state = keep
		return
	super(dt, before)
	if _aloft > 0.0:
		model.position.y += 0.75 * minf(1.0, _aloft * 2.0) * minf(1.0, (3.6 - _aloft) * 3.0) + 0.08 * sin(_clock_t * 3.0)


func turn_towards(to: Vector3, dt: float, rate := 14.0) -> void:
	super(to, dt, minf(rate, float(_stage().get("turns", rate))) if broken <= 0.0 else rate)


func on_gift(what: String, from: Vector3, dir: Vector3, reach: float) -> void:
	var many := not _copies.is_empty()
	super(what, from, dir, reach)
	if many and what == "surya" and _copies.is_empty(): # the light has found him among them
		broken = maxf(broken, guard.get("secs", 7.0))
		level.hud.toast(guard.get("says", ""))


func _share(from: Vector3, power: float, effect: String, wear: float) -> float:
	if guard.is_empty() or broken > 0.0:
		return super(from, power, effect, wear)
	if "behind" in guard.by:
		var off := (from - position) * Vector3(1, 0, 1)
		if off.length() > 0.1 and forward().angle_to(off) > deg_to_rad(105.0):
			break_guard()
			return 1.0
		level.audio.play_at("hit0", position, -2.0, 1.5)
	if _stage().has("thorns") and _pricked <= 0.0 and level.hero.attacking() and level.hero.position.distance_to(position) < 4.5:
		_pricked = 0.9
		level.hero.take_hit(float(_stage().thorns), position)
		_once("thorns", "His thorns hurt whoever strikes them")
	return super(from, power, effect, wear)


func _crash(c: Dictionary) -> void:
	super(c)
	if not guard.is_empty() and "stone" in guard.by and broken <= 0.0:
		broken = float(guard.get("secs", 7.0))
		_vain = 0
		level.hud.toast(guard.says)


func _lightning_through(q: Dictionary) -> void:
	super(q)
	if state == "exposed" and "pool" in guard.get("by", []):
		SliceBits.of(level).throw("glow", 40, position + Vector3(0, tall() * 0.5, 0), {"spread": 180.0, "speed": [1.0, 5.0], "round": 0.8, "high": tall() * 0.4, "life": [0.3, 0.7], "size": [0.05, 0.12], "colours": [Color(1.2, 1.8, 3.0), Color(2.4, 2.6, 3.0)]})


# ------------------------------------------------------------------ dead thorn trees, fire, thorns, serpents
## One bare tree full of thorns, cut in flat planes.
func _plant(at: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var bark := Color(0.20, 0.15, 0.12)
	var dice := RandomNumberGenerator.new()
	dice.seed = int(at.x * 31.0 + at.z * 17.0)
	SliceMasks._horn(st, [Vector3(0, -0.4, 0), Vector3(0.05, 0.9, 0.0), Vector3(-0.12, 1.9, 0.06), Vector3(0.06, 3.0, 0.0)], 0.24, bark, 0.4)
	for i in 6:
		var a := TAU * i / 6.0 + dice.randf() * 0.7
		var out := Vector3(cos(a), 0, sin(a))
		var y := 1.3 + 0.28 * i
		var line := [Vector3(0, y, 0), out * 0.55 + Vector3(0, y + 0.35, 0), out * 1.0 + Vector3(0, y + 0.45, 0), out * dice.randf_range(1.3, 1.7) + Vector3(0, y + dice.randf_range(0.7, 1.2), 0)]
		SliceMasks._horn(st, line, 0.10, bark.lightened(0.06))
		for k in [1, 2]:
			SliceMasks._horn(st, [line[k], line[k] + out.cross(Vector3.UP) * 0.10 + Vector3(0, 0.12, 0), line[k] + out.cross(Vector3.UP) * 0.2 + Vector3(0, 0.3, 0)], 0.035, bark.lightened(0.2))
	st.generate_normals()
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = _paint()
	n.set_meta("dressed", true)
	level.add_child(n)
	n.position = at
	_trees.append({"at": at, "node": n, "box": level.world.add_box(Vector2(at.x, at.z), Vector2.ONE * 0.2, 0.0, at.y - 0.5, at.y + 3.0)})


static func _paint() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 0.85
	return m


func _kindle_all() -> void:
	_put_out()
	for q in _trees:
		var f := SliceFx.fire(1.1, false)
		q.node.add_child(f)
		f.position.y = 1.5
		_flames.append(f)
	for b in ["DEF-upper_arm.L", "DEF-upper_arm.R", "DEF-spine.003"]:
		var f := SliceFx.fire(1.0, b == "DEF-spine.003")
		_on_bone(b).add_child(f)
		f.position = Vector3(0, 0.12, -0.24) if b == "DEF-spine.003" else Vector3(0.12 if b.ends_with("L") else -0.12, 0.16, 0)
		_flames.append(f)
	level.audio.play_at("ignite", position, 0.0, 0.8)


func _put_out() -> void:
	for f in _flames:
		if is_instance_valid(f):
			SliceFx.burst(level, f.global_position, "smoke", Vector3.UP, 0.7)
			f.queue_free()
	_flames.clear()


## Out of shoulders, back, arms and shins, never across his face or a joint.
func _grow_thorns() -> void:
	for q in [["DEF-upper_arm.L", 5], ["DEF-upper_arm.R", 5], ["DEF-spine.003", 7], ["DEF-forearm.L", 4], ["DEF-forearm.R", 4], ["DEF-shin.L", 3], ["DEF-shin.R", 3]]:
		var on := _on_bone(q[0])
		var side := 1.0 if String(q[0]).ends_with(".L") else -1.0
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_smooth_group(-1)
		for i in int(q[1]):
			var back := String(q[0]).begins_with("DEF-spine")
			var out := (Vector3((i - 3) * 0.28, 0.35 + 0.1 * (i % 3), -1.0) if back else Vector3(side, 0.7 - 0.35 * i, 0.6 * sin(i * 2.1))).normalized()
			var from := Vector3((i - 3) * 0.05, 0.10 - 0.06 * (i % 3), -0.10) if back else Vector3(0.04 * side, 0.05 - 0.05 * i, 0)
			var long := (0.62 if back or "upper_arm" in q[0] else 0.36) - 0.05 * (i % 3) # his armour is thick: they must come out of it
			SliceMasks._horn(st, [from, from + out * long * 0.5 + Vector3(0, 0.02, 0), from + out * long + Vector3(0, 0.07, 0)], 0.055, Color(0.17, 0.12, 0.09))
		st.generate_normals()
		var n := MeshInstance3D.new()
		n.mesh = st.commit()
		n.material_override = _paint()
		n.set_meta("dressed", true)
		on.add_child(n)
		_shell.append(on)


func _heavy(what: String, r: float) -> Node3D:
	if what != "serpent":
		return super(what, r)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var line := []
	for i in 9:
		line.append(Vector3(sin(i * 1.15) * 0.16, 0.05 * cos(i * 0.9), 0.55 - i * 0.16))
	SliceMasks._horn(st, line, 0.085, Color(0.18, 0.42, 0.24))
	SliceMasks._horn(st, [line[0] - Vector3(0, 0, 0.05), line[0] + Vector3(0, 0.05, 0.10), line[0] + Vector3(0, 0.02, 0.26)], 0.13, Color(0.24, 0.52, 0.28), 0.35)
	st.generate_normals()
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = _paint()
	n.set_meta("dressed", true)
	var on := Node3D.new()
	on.add_child(n)
	on.scale = Vector3.ONE * 1.5
	return on


# ------------------------------------------------------------------ the tenth face
## The same giant, all gold, in the shape of Vali.
func _become_father() -> void:
	for one in level.demons.duplicate(): # nobody stands between the two
		if is_instance_valid(one) and one != self and one.group == group and not one.dead:
			SliceFx.burst(level, one.position + Vector3(0, 1, 0), "ash", Vector3.UP, 1.0)
			level.demons.erase(one)
			one.queue_free()
	_gild(meshes)
	if _masks:
		_masks.alone = true
		_masks.scale = Vector3.ONE * 1.25 # no wider than his own head
		_masks.show_stage(stage)
	level.gifts.clear()
	level.audio.set_combat(false)
	_part_ = "comes"
	_part_t = 0.0


static func _gild(of: Array) -> void:
	var g := StandardMaterial3D.new()
	g.albedo_color = GOLDEN
	g.metallic = 0.7
	g.roughness = 0.46
	for m: MeshInstance3D in of:
		m.material_override = g


## One of the carved faces on whoever stands in his shape; -1: all ten, as he wears them in the fight.
static func put_mask(on: Skeleton3D, n := 9) -> SliceMasks:
	var att := BoneAttachment3D.new()
	att.bone_name = "DEF-head"
	on.add_child(att)
	var up := Node3D.new()
	att.add_child(up)
	up.basis = on.get_bone_global_rest(on.find_bone("DEF-head")).basis.orthonormalized().inverse()
	var m := SliceMasks.new()
	if n >= 0:
		m.alone = true
		m.scale = Vector3.ONE * (1.25 if n == 9 else 1.55)
	up.add_child(m)
	m.show_stage(maxi(n, 0))
	return m


## Nothing he does here is an attack: he stands, he waits, and he looks at his son.
func _on_chase(dt: float, to: Vector3, dist: float) -> void:
	if not _stage().get("father", false):
		return super(dt, to, dist)
	turn_towards(to, dt, 2.0)
	if _fist_t < 0.0:
		play_clip("idle", 0.4)


func _tenth(dt: float) -> void:
	_part_t += dt
	var h: SliceHero = level.hero
	level.audio.set_combat(false)
	if _part_ in ["laid", "walks"] and h.arsenal: # the mace lies on the ground, so it is not on his back
		for m in h.arsenal.models.values():
			m.visible = false
	match _part_:
		"comes":
			if _part_t > 2.6 and state == "chase":
				level.hud.say("The Tenth Face", "Angada. You didn't tell me.", 4.0)
				_next_part("waits")
		"waits":
			if _part_t > 1.6:
				level.tip = "[s_attack]  Strike      [s_interact]  Lay down the mace"
				if Input.is_action_just_pressed("s_interact") and h.mover.grounded() and not h.dead:
					_lay_down()
		"laid":
			if _said_ < TALK.size() and _part_t > TALK[_said_][0]:
				var q: Array = TALK[_said_]
				level.hud.say("Angada" if q[1] == "angada" else "The Tenth Face", q[2], q[3])
				_said_ += 1
			if _part_t > 9.0:
				_next_part("walks")
		"walks":
			level.hud.prompt("Go to him")
			_stops_short(dt)
			if _fists >= 2 and _fist_t < 0.0 and h.position.distance_to(position) < 2.9:
				_goes_out()


func _next_part(p: String) -> void:
	_part_ = p
	_part_t = 0.0


func _lay_down() -> void:
	var h: SliceHero = level.hero
	h.play_action("PickUp_Table", 1.0, 0.15)
	h.bare_hands(true)
	h.laden = true # he walks, and does nothing else
	h.stone_pace = 1.9 / (SliceHero.SPEED * float(h.me.speed))
	_mace = PolyArms.make("mace")
	level.add_child(_mace)
	var at := h.position + h.forward() * 0.7 + h.forward().cross(Vector3.UP) * 0.35
	at.y = level.height_at(at.x, at.z) + 0.10
	_mace.transform = Transform3D(Basis(Vector3.UP, h.facing) * Basis(Vector3.RIGHT, PI / 2), at)
	level.audio.play_at("step", at, 0.0, 0.7)
	for i in _twins.size(): # they go one after another, and make no sound
		var t := _twins[i]
		get_tree().create_timer(0.6 + i * 0.9, false).timeout.connect(func() -> void:
			if is_instance_valid(t):
				SliceFx.burst(level, t.position + Vector3(0, tall() * 0.5, 0), "gold", Vector3.UP, 1.6)
				t.queue_free())
	_twins.clear()
	_next_part("laid")


## A blow falls on gold, and there is one more of him. Four at the most.
func _one_more() -> void:
	_struck_gold += 1
	level.audio.play_at("bell", position, 2.0, 0.8 + 0.1 * (_struck_gold % 3))
	SliceBits.of(level).star(position + forward() * 0.8 + Vector3(0, tall() * 0.5, 0), 1.0, Color(2.8, 2.0, 0.7), 0.16)
	if _twins.size() < 3 and _part_ == "waits" and (_struck_gold == 1 or _struck_gold % 3 == 0):
		var n := _twins.size()
		var side: Vector3 = forward().cross(Vector3.UP) * [1.0, -1.0, 2.0][n] * tall() * 0.62
		var v := SliceVanara.new()
		level.add_child(v)
		v.set_meta("who", "vali")
		v.setup("king")
		v.scale = Vector3.ONE * tall() / 2.2
		var p: Vector3 = position + side
		v.position = Vector3(p.x, level.height_at(p.x, p.z), p.z)
		v.facing = facing
		v.rotation.y = facing
		_gild(v.meshes)
		put_mask(v.skel)
		v.play_clip("Idle")
		SliceFx.burst(level, v.position + Vector3(0, tall() * 0.5, 0), "gold", Vector3.UP, 1.6)
		_twins.append(v)
	if _struck_gold in [2, 7]:
		level.hud.toast("Your blows only make more of him")


## His fists come at him as he walks, and do not reach him.
func _stops_short(dt: float) -> void:
	var dist: float = level.hero.position.distance_to(position)
	if _fist_t < 0.0:
		if _fists < 2 and dist < [6.0, 4.2][_fists]:
			_fist_t = 0.0
			play_action("Boss_Back" if _fists == 1 else "Boss_Cleave", 1.0, 0.2)
			level.audio.play_at("swing2", position, -4.0, 0.6)
		return
	_fist_t += dt
	if _fist_t > 0.8:
		_shrink(lerpf(1.0, _true_size(), 0.5 if _fists == 0 else 1.0), dt)
	action_left = maxf(action_left, 0.2)
	if _fist_t > 0.62 and _fist_t < 1.5:
		anim.speed_scale = 0.0
	elif _fist_t >= 1.5:
		anim.speed_scale = 1.0
		stop_action()
		play_clip("idle", 0.6)
		_fists += 1
		_fist_t = -1.0


func _true_size() -> float:
	return 2.2 / (3.8 * float(plan.get("scale", 1.05)))


func _shrink(to: float, dt: float) -> void:
	var was := _size
	_size = move_toward(_size, to, dt * 0.42)
	model.scale *= _size / was


## What follows is a scene of its own (ch10_the_tenth_face): he lifts off the mask.
func _goes_out() -> void:
	_next_part("gone")
	_free_hands()
	_vanish_for_good(0.0)


func _free_hands() -> void:
	var h: SliceHero = level.hero
	if _mace:
		h.laden = false
		h.stone_pace = 1.0
		h.bare_hands(false)
	level.gifts.silent = false


func take_hit(amount: float, from: Vector3, power := 1.0, effect := "", wear := 5.0) -> void:
	if not dead and _stage().get("father", false):
		if state != "turn":
			_one_more()
		return
	super(amount, from, power, effect, wear)


func _clean() -> void:
	super()
	_flames.clear()
	for n in _twins + [_mace]:
		if is_instance_valid(n):
			n.queue_free()
	_twins.clear()
	_mace = null


func _exit_tree() -> void:
	if _part_ in ["laid", "walks"]:
		_free_hands()
	super()
