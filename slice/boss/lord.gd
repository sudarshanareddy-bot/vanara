class_name SliceLord
extends SliceVikata
## Any lord of the rakshasas, out of one file of numbers. A boss without a
## script of his own (slice/boss/<name>.gd) is one of these.
##
## In his file, besides what boss.gd reads:
##   look    what differs from Vikata: body, right, left, tall, radius, tints ("rrggbb"), idle, run
##   scale   how big his body is drawn
##   smoky   true: he is smoke most of the time, like Vikata
##   adorn   what he wears besides: crystals, heads, crown, gold, horse, wings
##   guard   while it holds, only `share` of a blow reaches him. by: what breaks it
##           for `secs` seconds: names of gifts, "fire", "wet", "mud", "heavy" (blows of
##           two hands), "dive", "fist" (kicks), "stone" (what he throws).
##           says: once it breaks. hint: after a few blows in vain
##   end     "" he falls; "hollow" his face breaks and nobody was behind it; "smoke" he laughs and is gone; "mercy" he gives himself up
##   last    his last words
## A stage with "bare": true: Angada fights with his hands. "silent": no gift answers.
## "lends": the one gift he holds during it.
## A stage may bring its own guard, tint and says.
## Kinds of move besides those of boss.gd and Vikata (step, flood):
##   volley  arrows or stones out of the sky: shots, radius, dmg, what
##   hurl    something heavy, thrown far: what (props.gd), shots, radius, dmg
##   quake   a ring that runs outwards along the ground: jump over it. rings, dmg
##   lanes   several burning lines at once: count, wide, dmg
##   copies  count of him, and only one is real
##   pull    he draws Angada in; run from it, or stand in the shade of a pillar
##   summon  who: [kinds]
##   gust    a wind that pushes Angada back, with stones in it

var _masks: SliceMasks
var _gait := 0.0 ## the horse: 0 stands, 1 gallops
var _beat := 0.0
var _was_at := Vector3.ZERO
var guard := {}
var broken := 0.0 ## seconds his guard is still open
var _vain := 0
var _copies: Array = []
var _things: Array = [] ## {node, from, to, t, secs, r, dmg}
var _rings: Array = [] ## {node, at, r, dmg, hit}
var _shell: Array[Node3D] = []
var _n := 0
var _t2 := 0.0


func _new_look() -> void:
	super()
	var s: float = plan.get("scale", 1.0)
	if not (PolyGame.on and PolyDemon.can(look)): # those bodies are already as tall as "tall" says
		model.scale *= s
	for a in plan.get("adorn", []):
		_adorn(a)


## Read before he is built: what he looks like.
func dress_as(p: Dictionary) -> void:
	plan = p
	var more: Dictionary = p.get("look", {}).duplicate()
	if more.has("tints"):
		more.tints = more.tints.map(func(c): return Color(c))
	own_look = more


func prepare(p: Dictionary, a: SliceArena, from_stage := 0) -> void:
	super.prepare(p, a, from_stage)
	if not p.get("smoky", false):
		wisps.emitting = false
		if aura:
			aura.visible = false
			aura = null
	_stage_guard()


func _show_veil() -> void:
	if not plan.get("smoky", false):
		veil = 0.0
	super()


func _stage_guard() -> void:
	guard = plan.stages[stage].get("guard", plan.get("guard", {}))
	if _masks:
		_masks.show_stage(stage)
	broken = 0.0
	_vain = 0
	var bare: bool = plan.stages[stage].get("bare", false)
	level.gifts.silent = plan.stages[stage].get("silent", false)
	level.hero.bare_hands(bare)
	if plan.stages[stage].has("lends"): # the god who can help steps forward
		level.gifts.lend(plan.stages[stage].lends)
	var t: String = plan.stages[stage].get("tint", "")
	if t != "" and _worn == "": # a borrowed body has its own colours
		for m in meshes:
			for s in m.mesh.get_surface_count():
				var mat := m.get_surface_override_material(s) as ShaderMaterial
				if mat and (m.name.begins_with("Body") or m.name == "PolyBody"):
					mat.set_shader_parameter("tint", Color(t))
	_show_shell(not guard.is_empty())


func _show_shell(on: bool) -> void:
	for n in _shell:
		if is_instance_valid(n):
			n.visible = on


# ------------------------------------------------------------------ what he wears
## A six-sided crystal standing on its foot, cut to a point.
static func _crystal(long: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var r := long * 0.17
	for i in 6:
		var a := Vector3(cos(TAU * i / 6.0), 0, sin(TAU * i / 6.0))
		var b := Vector3(cos(TAU * (i + 1) / 6.0), 0, sin(TAU * (i + 1) / 6.0))
		var hip := Vector3(0, long * 0.62, 0)
		var tip := Vector3(r * 0.25, long, 0)
		for v: Vector3 in [a * r * 0.7, b * r + hip, a * r + hip, a * r * 0.7, b * r * 0.7, b * r + hip, a * r + hip, b * r + hip, tip]:
			st.add_vertex(v)
	st.generate_normals()
	return st.commit()


func _adorn(what: String) -> void:
	if what in ["heads", "crown", "gold"] and skel.has_node("PolyBody"):
		return # his body in flat planes has them already
	match what:
		"crystals":
			var m := StandardMaterial3D.new()
			m.albedo_color = Color(0.74, 0.88, 0.98)
			m.metallic = 0.35
			m.roughness = 0.12
			m.emission_enabled = true
			m.emission = Color(0.05, 0.13, 0.2)
			# bone, foot of the crystal, the way it points, length: out of shoulders,
			# back and forearms, never before his face or across his joints
			for q in [["DEF-shoulder.L", [[0.14, 0.06, -0.01, 0.45, 1.0, 0.0, 0.25], [0.19, 0.03, 0.03, 0.9, 0.8, 0.25, 0.19], [0.18, 0.03, -0.06, 0.85, 0.7, -0.5, 0.2]]],
					["DEF-spine.003", [[0.0, 0.12, -0.13, 0.0, 0.9, -0.8, 0.27], [0.09, 0.09, -0.13, 0.4, 0.8, -0.8, 0.21], [-0.09, 0.09, -0.13, -0.4, 0.8, -0.8, 0.21], [0.05, -0.02, -0.14, 0.25, 0.45, -1.0, 0.17], [-0.05, -0.02, -0.14, -0.25, 0.45, -1.0, 0.17], [0.0, -0.1, -0.13, 0.0, 0.3, -1.0, 0.14]]],
					["DEF-forearm.L", [[0.05, -0.06, -0.02, 1.0, 0.7, -0.3, 0.15], [0.05, -0.12, -0.02, 1.0, 0.6, -0.2, 0.12]]],
					["DEF-shin.L", [[0.03, -0.1, 0.06, 0.4, 0.8, 1.0, 0.12]]]]:
				for side in ([1.0, -1.0] if q[0].ends_with(".L") else [1.0]):
					var on := _on_bone(q[0] if side > 0.0 else q[0].replace(".L", ".R"))
					for c: Array in q[1]:
						var n := MeshInstance3D.new()
						n.mesh = _crystal(c[6])
						n.material_override = m
						var y := Vector3(c[3] * side, c[4], c[5]).normalized()
						var x := y.cross(Vector3(0.3, 0.1, 1.0)).normalized()
						n.transform = Transform3D(Basis(x, y, x.cross(y)), Vector3(c[0] * side, c[1], c[2]))
						on.add_child(n)
					_shell.append(on)
		"heads":
			SliceRakshasa.ten_heads(meshes, skel, look.body, look.tints[0])
		"masks":
			_masks = SliceMasks.new()
			var hb := _on_bone("DEF-head")
			hb.add_child(_masks)
			_masks.show_stage(stage)
		"crown":
			var on := _on_bone("DEF-head")
			on.add_child(SliceRakshasa.crown())
		"gold":
			for m in meshes:
				for s in m.mesh.get_surface_count():
					var g := StandardMaterial3D.new()
					g.albedo_color = Color(1.0, 0.7, 0.24)
					g.metallic = 0.95
					g.roughness = 0.26
					g.emission_enabled = true
					g.emission = Color(0.35, 0.18, 0.02)
					m.set_surface_override_material(s, g)
		"wings":
			var w := SliceGifts.wing_pair(Color(0.14, 0.08, 0.16))
			w.name = "Wings"
			w.position.y = tall() * 0.68
			add_child(w)
		"horse":
			var h := _horse()
			h.name = "Horse"
			add_child(h)
			var legs := SliceSaddle.new()
			legs.horse = h
			skel.add_child(legs)
			h.visibility_changed.connect(func() -> void: legs.on = h.visible)


func _on_bone(bone: String) -> Node3D:
	var att := BoneAttachment3D.new()
	att.bone_name = bone
	skel.add_child(att)
	var n := Node3D.new()
	att.add_child(n)
	# upright, whatever way the bone lies at rest
	n.basis = skel.get_bone_global_rest(skel.find_bone(bone)).basis.orthonormalized().inverse()
	return n


## A rakshasa's face with a crown: for him who has ten.
static func _mask(col: Color) -> Node3D:
	var n := Node3D.new()
	for q in [["ball", 0.13, Vector3(0, 0, 0), Vector3(0.85, 1.1, 0.95), col], ["ball", 0.03, Vector3(0.045, 0.03, 0.115), Vector3.ONE, Color(1.0, 0.7, 0.1)], ["ball", 0.03, Vector3(-0.045, 0.03, 0.115), Vector3.ONE, Color(1.0, 0.7, 0.1)],
			["ball", 0.03, Vector3(0, -0.01, 0.13), Vector3(1.1, 1.2, 1.0), col.darkened(0.2)], ["ball", 0.05, Vector3(0, -0.075, 0.09), Vector3(1.3, 0.35, 0.8), Color(0.25, 0.02, 0.02)],
			["cone", 0.12, Vector3(0, 0.2, 0), Vector3(1, 1, 1), Color(0.95, 0.65, 0.2)], ["ball", 0.05, Vector3(0.12, 0.0, 0), Vector3(0.5, 1.3, 0.8), col], ["ball", 0.05, Vector3(-0.12, 0.0, 0), Vector3(0.5, 1.3, 0.8), col]]:
		var m := MeshInstance3D.new()
		if q[0] == "ball":
			var s := SphereMesh.new()
			s.radius = q[1]
			s.height = q[1] * 2.0
			s.radial_segments = 16
			s.rings = 8
			m.mesh = s
		else:
			var c := CylinderMesh.new()
			c.bottom_radius = q[1]
			c.top_radius = 0.015
			c.height = 0.2
			m.mesh = c
		m.position = q[2]
		m.scale = q[3]
		m.material_override = SliceProps._mat(q[4])
		n.add_child(m)
	return n


## A war horse out of plain shapes; he sits on it until the first fall.
## A real horse: the coat, mane and stride are in horse.gdshader.
static func _horse() -> Node3D:
	var m := MeshInstance3D.new()
	m.mesh = load("res://slice/assets/wildlife/horse.obj")
	var looks := []
	for q in [["horse_coat.jpg", Color(0.33, 0.27, 0.27), 0.0], ["horse_hair.png", Color(0.2, 0.15, 0.13), 1.0], ["horse_coat.jpg", Color(0.03, 0.015, 0.01), 0.0]]: # coat, mane, eyes
		var s := ShaderMaterial.new()
		s.shader = load("res://slice/horse.gdshader")
		s.set_shader_parameter("tex", load("res://slice/assets/wildlife/" + q[0]))
		s.set_shader_parameter("tint", q[1])
		s.set_shader_parameter("hair", q[2])
		looks.append(s)
	for i in m.mesh.get_surface_count():
		m.set_surface_override_material(i, looks[i])
	m.set_meta("looks", looks)
	return m


## The stride keeps time with the ground he covers, so that no hoof slides.
func _gallop(horse: Node3D, dt: float) -> void:
	var pace := Vector2(position.x - _was_at.x, position.z - _was_at.z).length() / maxf(dt, 0.001)
	_was_at = position
	_gait = move_toward(_gait, clampf(pace / 5.0, 0.0, 1.0), dt * 3.0)
	_beat = fposmod(_beat + dt * clampf(pace / 5.2, 0.9 * signf(_gait), 2.6), 1.0)
	for i in 3:
		var s: ShaderMaterial = horse.get_meta("looks")[i]
		s.set_shader_parameter("beat", _beat)
		s.set_shader_parameter("gait", _gait)
	horse.position.y = (0.05 + 0.09 * sin(TAU * _beat)) * _gait
	horse.rotation.x = 0.07 * cos(TAU * _beat) * _gait


# ------------------------------------------------------------------ every frame
func _every_frame(dt: float) -> void:
	super(dt)
	broken = maxf(0.0, broken - dt)
	if not guard.is_empty():
		_show_shell(broken <= 0.0)
		for a in ["fire", "wet", "mud"]:
			if a in guard.by and broken <= 0.0 and level.gifts.has(self, a):
				break_guard()
	var w := get_node_or_null("Wings") as Node3D
	if w:
		SliceGifts.flap(w, _clock_t, 0.3)
	var horse := get_node_or_null("Horse") as Node3D
	if horse:
		_gallop(horse, dt)
	_fly_things(dt)
	_run_rings(dt)
	if _rope and state != "pull":
		_noose_off()
	if _load and state != "hurl":
		_put_down()
	for c in _copies:
		if is_instance_valid(c):
			_mime(c)


func _finish(dt: float, before: Vector3) -> void:
	super(dt, before)
	if has_node("Horse") and get_node("Horse").visible:
		model.position.y = lift + 1.15 + get_node("Horse").position.y


func break_guard() -> void:
	if guard.is_empty() or broken > 0.0 or dead:
		return
	broken = guard.get("secs", 7.0)
	_vain = 0
	level.audio.play_at("slam", position, 0.0, 1.5)
	SliceFx.burst(level, position + Vector3(0, tall() * 0.6, 0), "gold", Vector3.UP, 2.0)
	level.slow_motion(0.3, 0.4)
	level.hud.toast(guard.get("says", "His guard is broken! Strike!"))
	if state in ["chase", "recover"]:
		open_up(2.2, "guard")


func on_gift(what: String, from: Vector3, dir: Vector3, reach: float) -> void:
	var to := (position - from) * Vector3(1, 0, 1)
	if what in ["garuda", "ashvins"]: # seen from anywhere on the ground they fight on
		dir = Vector3.ZERO
		reach = maxf(reach, 14.0)
	if to.length() > reach + radius or to.length() > 3.0 and dir.length() > 0.1 and to.normalized().dot(dir) < 0.6:
		return
	if what in ["surya", "indra"] and not _copies.is_empty():
		_end_copies()
		open_up(3.0, "light")
		return
	if not guard.is_empty() and what in guard.by:
		break_guard()


func _share(from: Vector3, power: float, effect: String, wear: float) -> float:
	var much := super(from, power, effect, wear) if plan.get("smoky", false) else 1.0
	if guard.is_empty() or broken > 0.0:
		return much
	var h: SliceHero = level.hero
	var how := ""
	if h.mv.get("limb", false) or h.weapon == "fists":
		how = "fist"
	elif h.land_lock > 0.0 or h.mv.has("dive"):
		how = "dive"
	elif wear >= 14.0 or effect == "down":
		how = "heavy"
	if how != "" and how in guard.by or "heavy" in guard.by and how == "dive":
		_n += 1
		if _n >= int(guard.get("times", 1)):
			_n = 0
			break_guard()
			return much
	_vain += 1
	if _vain in [4, 14]:
		level.hud.toast(guard.get("hint", "Your blows do nothing. Find another way"))
	SliceFx.burst(level, position + Vector3(0, tall() * 0.5, 0), "dust", Vector3.UP, 0.5)
	return much * float(guard.get("share", 0.15))


## His horse goes down under him, and stays where it fell.
func _unhorse(h: Node3D) -> void:
	var at := h.global_transform
	remove_child(h)
	h.name = "Fallen"
	level.add_child(h)
	h.global_transform = at
	for i in 3:
		(h.get_meta("looks")[i] as ShaderMaterial).set_shader_parameter("gait", 0.0)
	for l in skel.get_children():
		if l is SliceSaddle:
			l.on = false
	model.position.y = 0.0
	position = level.world.collide(position + forward() * 1.6, radius).p
	position.y = level.world.height(position.x, position.z)
	var side := at.basis.x.normalized()
	var down := Basis(at.basis.z.normalized(), 1.45) * at.basis
	var tw := h.create_tween() # its forelegs give way, then it rolls on to its flank
	tw.tween_property(h, "rotation:x", h.rotation.x + 0.16, 0.22)
	tw.tween_property(h, "quaternion", down.get_rotation_quaternion(), 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(h, "position", at.origin + side * 0.7 + Vector3(0, 0.34, 0), 0.55)
	tw.tween_callback(func() -> void:
		level.ground_impact(h.position, 1.3)
		SliceBits.of(level).throw("puff", 26, h.position + Vector3(0, 0.1, 0), {"spread": 80.0, "speed": [0.6, 2.4], "out": [1.0, 2.6], "round": 1.0, "fall": -0.2, "drag": 2.2, "life": [0.6, 1.3], "size": [0.3, 0.8], "colours": [Color(0.42, 0.34, 0.25), Color(0.52, 0.43, 0.32)]}))


## He puts on another body: {"poly": whose, "right": what he holds}; {} is his own again.
var _worn := ""
var _lent := {}

func _wear(w: Dictionary) -> void:
	if not PolyGame.on or w.get("poly", "") == _worn or not PolyDemon.can({"poly": w.poly} if w.has("poly") else look):
		return
	_worn = w.get("poly", "")
	_lent = w
	var keep := [hp, max_hp, speed, dmg, reach, radius, cd, title]
	var lights := [aura, eye_light]
	var turned := model.rotation
	model.queue_free()
	remove_child(model)
	for a in [meshes, gear, arms, streaks]:
		a.clear()
	plant = null
	tread = null
	var own := own_look
	own_look = own_look.merged(w, true)
	_new_look()
	own_look = own
	for l in [aura, eye_light]:
		if l and not l in lights:
			l.queue_free()
	aura = lights[0]
	eye_light = lights[1]
	hp = keep[0]
	max_hp = keep[1]
	speed = keep[2]
	dmg = keep[3]
	reach = keep[4]
	radius = keep[5]
	cd = keep[6]
	title = keep[7]
	model.rotation = turned
	refresh_space()
	SliceBits.of(level).throw("puff", 60, position + Vector3(0, tall() * 0.45, 0), {"spread": 180.0, "speed": [0.6, 3.2], "round": 0.5, "high": tall() * 0.5, "fall": -0.5, "drag": 2.0, "life": [0.6, 1.5], "size": [0.4, 1.0], "spin": 1.2, "colours": [Color(0.06, 0.09, 0.08), Color(0.10, 0.15, 0.13), Color(0.20, 0.27, 0.22)]})


func _turn_stage() -> void:
	var next: Dictionary = plan.stages[stage + 1]
	if next.has("wears"):
		_wear(next.wears)
	super()
	if next.get("stays_him", false) and level.hero.mover.grounded(): # Angada cannot raise his hand for a moment
		var h: SliceHero = level.hero
		_blast = Vector3.ZERO
		h.stop_action()
		h.input_enabled = false
		h.invuln = maxf(h.invuln, 2.2)
		get_tree().create_timer(1.7).timeout.connect(func() -> void: h.input_enabled = true)
	if has_node("Horse") and next.get("guard", {"by": 1}).is_empty():
		_unhorse(get_node("Horse"))
	_end_copies()
	_stage_guard()


## Vikata's axe catches fire; a sword of steel does not.
func _axe_burns() -> bool:
	return plan.get("smoky", false) and look.get("right", "") != "khadga"


func _once(what: String, words: String) -> void:
	if plan.get("smoky", false) or what in ["step"]:
		super(what, words if not plan.get("she", false) else words.replace("He ", "She ").replace(" his ", " her ").replace(" he ", " she "))


# ------------------------------------------------------------------ the end
func _to_his_knees() -> void:
	_wear({})
	_end_copies()
	for t in _things:
		t.node.queue_free()
	_things.clear()
	_clear_rings()
	guard = {}
	_show_shell(false)
	level.gifts.silent = false
	match plan.get("end", ""):
		"smoke":
			hp = 1.0
			arena.flood(false, 0.5)
			_part()
			if plan.get("last", "-") != "": # some fall without a word
				level.hud.say(plan.name.get_slice(",", 0), plan.get("last", "You will see me again."), 4.5)
			_voice("roar", position, -2.0, 1.4)
			_set_state("held")
			_vanish_for_good(3.2)
		"hollow":
			hp = 1.0
			_part()
			level.hero.bare_hands(false)
			_set_state("held")
			play_action("Hit_Chest", 0.45, 0.3)
			_hollow()
		"mercy":
			hp = 1.0
			_part()
			level.hud.say(plan.name.get_slice(",", 0), plan.get("last", "Enough. I yield."), 5.0)
			for d in level.demons.duplicate():
				if is_instance_valid(d) and d != self and d.group == group and not d.dead:
					d.die(Vector3.UP)
			_set_state("held")
			_vanish_for_good(_parting_time())
		_:
			super()
			if plan.has("last"):
				level.hud.say(plan.name.get_slice(",", 0), plan.last, 4.0)


## His last face breaks; behind it, under all that gold, there was no one.
func _hollow() -> void:
	var tw := create_tween()
	tw.tween_interval(0.9)
	tw.tween_callback(func() -> void:
		if _masks:
			_masks.split()
		level.audio.play_at("slam", position + Vector3(0, tall() * 0.9, 0), 0.0, 1.9)
		level.hud.say(plan.name.get_slice(",", 0), plan.get("last", ""), 4.5))
	tw.tween_interval(1.0)
	tw.tween_callback(func() -> void:
		if _masks:
			_masks.drop(level)
			_masks = null
		skel.visible = false
		SliceBits.of(level).throw("puff", 70, position + Vector3(0, tall() * 0.45, 0), {"spread": 180.0, "speed": [0.3, 1.8], "round": 0.5, "high": tall() * 0.5, "fall": -0.6, "drag": 1.8, "life": [0.9, 2.2], "size": [0.35, 0.95], "spin": 1.0, "colours": [Color(0.05, 0.04, 0.05), Color(0.13, 0.10, 0.11), Color(0.24, 0.19, 0.17)]}))
	tw.tween_callback(_vanish_for_good.bind(2.6))


## He is beaten, but nobody strikes him down: the picture stays with the two of them.
func _part() -> void:
	level.last_blow = SliceLastBlow.on(level, self)
	level.last_blow.parting = true


func _parting_time() -> float:
	return 3.0


## Only those whose power is smoke leave smoke behind.
func _last_puff() -> void:
	if plan.get("smoky", false):
		super()
	else:
		SliceFx.burst(level, position + Vector3(0, 0.4 if outlaw else 1.2, 0), "dust" if outlaw else "ash", Vector3.UP, 1.4)


## His rage: the ground jumps under his feet, and heat rises round him.
func _turn_puff() -> void:
	if plan.get("smoky", false):
		super()
		return
	level.ground_impact(position + forward() * 0.3, 1.5)
	if not outlaw:
		SliceFx.burst(level, position + Vector3(0, tall() * 0.35, 0), "embers", Vector3.UP, 2.4)


func _on_held(dt: float, to: Vector3, dist: float) -> void:
	if plan.get("end", "") == "smoke": # he stands and laughs, and is gone
		_hold_clip("Boss_Call", 1.9)
		turn_towards(to, dt, 3.0)
	elif plan.get("end", "") == "mercy":
		_kneel(1.2)
		turn_towards(to, dt, 5.0)
		if plan.get("route") != "beast":
			_portrait(dt, 0.2)
	else:
		super(dt, to, dist)


func _vanish_for_good(wait := 0.0) -> void:
	get_tree().create_timer(wait + 0.05).timeout.connect(func():
		dead = true
		if plan.get("end", "") == "smoke":
			_puff(3.0)
		elif not outlaw and plan.get("route", "") != "beast" and plan.get("end", "") != "hollow":
			SliceFx.burst(level, position + Vector3(0, 1.5, 0), "gold", Vector3.UP, 2.0)
		visible = false
		_set_state("dead")
		level.on_demon_died(self, Vector3.UP)
		died.emit(self))


func die(push: Vector3, how := "") -> void:
	level.hero.bare_hands(false)
	_end_copies()
	_clear_rings()
	super(push, how)


# ------------------------------------------------------------------ arrows, stones and trees out of the sky
func _go_volley() -> void:
	wind = move.get("wind", 0.8) / quick
	_glint = true
	blow_i = 0
	move_name = "volley"
	_set_state("volley")
	_attack_clip("Boss_Call")
	_voice("roar", position, -8.0, 1.3)


func _on_volley(dt: float, to: Vector3, _dist: float) -> void:
	_hold_clip("Boss_Call", 1.9)
	turn_towards(to, dt, 4.0)
	if blow_i < int(move.shots) and st_t > wind + blow_i * move.get("each", 0.28):
		var h: SliceHero = level.hero
		var off := Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * (0.4 if blow_i % 3 == 0 else 5.0)
		_drop(h.position + h.vel * Vector3(1, 0, 1) * 0.5 + off, move.get("what", "arrow"), move.radius, move.dmg, 0.95, Vector3.INF)
		blow_i += 1
	if blow_i >= int(move.shots) and st_t > wind + move.shots * move.get("each", 0.28) + 0.9:
		_done_far()


func _go_hurl() -> void:
	wind = move.get("wind", 0.9) / quick
	_glint = false
	blow_i = 0
	move_name = "hurl"
	_set_state("hurl")
	_attack_clip(own_or("Tear_Tree", "Boss_Throw") if move.get("what", "stone") == "timber" and not outlaw else "Boss_Throw")


## What he is about to throw, in his left hand from the moment he tears it out.
var _load: Node3D


func _take_up(what: String) -> void:
	_load = _heavy(what, float(move.radius))
	for m: Node in _load.find_children("*", "MeshInstance3D", true, false):
		m.set_meta("dressed", true) # in his hand it looks as it does in flight: a real tree, a real stone
	add_child(_load)
	_load.top_level = true
	_load.set_meta("size", _load.scale.x * (1.0 if what == "timber" else clampf(tall() / 5.0, 0.7, 2.0)))
	_load.set_meta("what", what)
	_bear()
	SliceFx.burst(level, position + forward() * tall() * 0.35, "dust", Vector3.UP, 1.3)
	SliceFx.burst(level, position + forward() * tall() * 0.35, "stones", Vector3.UP, 1.0)
	level.audio.play_at("slam", position, -8.0, 1.3)


## It lies on his palm and never in his body: a stone's middle is half its own
## width beyond the hand, a tree is gripped by the trunk above its roots.
func _bear() -> void:
	var hand := _on_left()
	var size: float = _load.get_meta("size")
	var turned := hand.global_basis.orthonormalized()
	var at := hand.global_position
	if _load.get_meta("what") == "timber" and not outlaw:
		at -= turned.y * 0.5 * size
	else:
		var palm: Vector3 = (hand.get_parent() as Node3D).global_basis.y.normalized()
		var out := (at - (position + Vector3(0, tall() * 0.6, 0))).normalized()
		at += (palm + out * 0.8).normalized() * (0.55 * size + 0.05 * tall())
		at.y = maxf(at.y, level.height_at(at.x, at.z) + 0.3 * size)
	_load.global_transform = Transform3D(turned.scaled(Vector3.ONE * size), at)


func _on_left() -> Node3D:
	if _left_hand == null:
		_left_hand = _on_bone("DEF-hand.L")
		_left_hand.top_level = false
	return _left_hand


var _left_hand: Node3D


## A stone as it is; a tree is a real one, with the earth still on its roots.
func _heavy(what: String, r: float) -> Node3D:
	if what == "timber" and outlaw: # a man throws a cut log, not a tree
		var log := SliceProps.make("timber")
		log.scale = Vector3.ONE * 0.85
		return log
	if what == "timber":
		var n: Node3D = level.young_palm(4.4)
		var clod := SliceProps.make("stone")
		clod.scale = Vector3.ONE * 0.55
		n.add_child(clod)
		return n
	var s := SliceProps.make(what)
	s.scale = Vector3.ONE * clampf(r * 0.7, 0.8, 2.0)
	return s


func _on_hurl(dt: float, to: Vector3, _dist: float) -> void:
	turn_towards(to, dt, 6.0)
	var beat := wind + blow_i * 0.8
	if blow_i < int(move.shots) and _load == null and st_t > beat - (0.62 * wind if blow_i == 0 else 0.5):
		_take_up(move.get("what", "stone"))
	elif is_instance_valid(_load):
		_bear()
	if blow_i < int(move.shots) and st_t > wind + blow_i * 0.8:
		if blow_i > 0:
			play_action(own_or("Tear_Tree", "Boss_Throw") if move.get("what", "stone") == "timber" and not outlaw else "Boss_Throw", 1.05, 0.12)
			anim.seek(0.15, true)
		var h: SliceHero = level.hero
		_drop(h.position + h.vel * Vector3(1, 0, 1) * 0.6, move.get("what", "stone"), move.radius, move.dmg, 0.9, _load.global_position if _load else position + Vector3(0, tall() * 0.9, 0))
		_put_down()
		blow_i += 1
	if blow_i >= int(move.shots) and st_t > wind + move.shots * 0.8 + 0.5:
		_done_far()


func _put_down() -> void:
	if is_instance_valid(_load):
		_load.queue_free()
	_load = null


func _done_far() -> void:
	if move.has("open"):
		open_up(move.open, "spent")
	else:
		_over(0.6)


func _drop(at: Vector3, what: String, r: float, much: float, secs: float, from: Vector3) -> void:
	at = level.world.in_ring(at, 0.5)
	at.y = level.world.floor_at(Vector3(at.x, level.hero.position.y + 0.6, at.z), 0.2, false).y
	var m := SliceMark.new()
	level.add_child(m)
	m.lay(level, "ring", at, 0.0, {"far": r})
	var n: Node3D
	if what == "arrow":
		n = SliceRakshasa.weapon("arrow")
		n.scale = Vector3.ONE * 1.7
	elif what == "fire":
		n = SliceFx.fire(0.7, false)
	else:
		n = _heavy(what, r)
	level.add_child(n)
	var up := at + Vector3(randf_range(-3, 3), 24, randf_range(-3, 3)) if from == Vector3.INF else from
	n.position = up
	_things.append({"node": n, "mark": m, "from": up, "to": at, "t": 0.0, "secs": secs, "r": r, "dmg": much, "arc": 0.0 if from == Vector3.INF else 5.0, "arrow": what == "arrow", "fire": what == "fire"})


func _fly_things(dt: float) -> void:
	for q in _things.duplicate():
		q.t += dt
		var k: float = clampf(q.t / q.secs, 0, 1)
		q.mark.fill(k)
		var p: Vector3 = q.from.lerp(q.to, k) + Vector3(0, sin(k * PI) * q.arc, 0)
		if q.arrow and p.distance_to(q.node.position) > 0.01:
			q.node.basis = Basis(Quaternion(Vector3.UP, (p - q.node.position).normalized())).scaled(Vector3.ONE * 1.7)
		elif not q.arrow:
			q.node.rotate_x(dt * 5.0)
		if q.fire:
			SliceDread.comet(level, p, q.node.position + Vector3(0, 0.01, 0), q.r * 0.6)
		q.node.position = p
		if k >= 1.0:
			_things.erase(q)
			q.mark.fade()
			q.node.queue_free()
			if q.arrow:
				SliceFx.burst(level, q.to + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.5)
			elif q.fire:
				SliceWonder.fireburst(level, q.to, q.r)
				level.kick(0.15)
				level.audio.play_at("ignite", q.to, 0.0, 0.8)
			else:
				level.ground_impact(q.to, clampf(q.r * 0.4, 0.5, 1.4))
			var h: SliceHero = level.hero
			if h.position.distance_to(q.to) < q.r + 0.2 and h.take_hit(q.dmg, q.to) and tally.has(move_id):
				tally[move_id][1] += 1


# ------------------------------------------------------------------ quake: rings along the ground
func _go_quake() -> void:
	wind = move.get("wind", 1.0) / quick
	_glint = false
	blow_i = 0
	move_name = "quake"
	_set_state("quake")
	_attack_clip("Boss_Stamp")
	_mark("ring", position, 0.0, {"far": 3.0})


func _on_quake(dt: float, to: Vector3, _dist: float) -> void:
	if blow_i == 0:
		if _warn(dt, to, 3.0):
			_clear_marks()
			_ring_out()
	elif blow_i < int(move.get("rings", 1)):
		if st_t > wind + blow_i * 0.75:
			_ring_out()
	elif st_t > wind + blow_i * 0.75 + 0.5:
		_done_far()


func _ring_out() -> void:
	blow_i += 1
	level.ground_impact(position + forward() * 1.2, 1.4)
	var m := SliceDread.quake(level, Vector3(position.x, arena.centre.y, position.z), arena.ring_r * 1.6, SliceStreak.of_boss(plan))
	_rings.append({"node": m, "r": 1.0, "hit": false, "dmg": move.dmg, "id": move_id})


func _run_rings(dt: float) -> void:
	for q in _rings.duplicate():
		var was: float = q.r
		q.r += dt * 11.0
		SliceDread.shake(q.node, level, q.r, was)
		var h: SliceHero = level.hero
		var far := Vector2(h.position.x - q.node.position.x, h.position.z - q.node.position.z).length()
		if not q.hit and absf(far - q.r) < 0.7 and h.mover.grounded() and h.position.y - level.height_at(h.position.x, h.position.z) < 0.8:
			q.hit = true
			if h.take_hit(q.dmg, q.node.position) and tally.has(q.id):
				tally[q.id][1] += 1
		if q.r > arena.ring_r * 1.6:
			q.node.queue_free()
			_rings.erase(q)


func _clear_rings() -> void:
	for q in _rings:
		if is_instance_valid(q.node):
			q.node.queue_free()
	_rings.clear()


# ------------------------------------------------------------------ lanes: burning lines
func _go_lanes() -> void:
	wind = move.wind / quick
	_glint = false
	move_name = "lanes"
	_set_state("lanes")
	_attack_clip("Boss_Cast")
	var n: int = move.count
	var yaw := atan2(level.hero.position.x - position.x, level.hero.position.z - position.z)
	for i in n:
		_mark("lane", position, yaw + (i - (n - 1) * 0.5) * move.get("spread", 0.5), {"far": 26.0, "wide": move.wide})
		marks[-1].set_meta("yaw", yaw + (i - (n - 1) * 0.5) * move.get("spread", 0.5))


func _on_lanes(_dt: float, to: Vector3, dist: float) -> void:
	for m in marks:
		m.fill(clampf(st_t / wind, 0, 1))
	if st_t < wind:
		return
	for m in marks:
		var yaw: float = m.get_meta("yaw")
		var dir := Vector3(sin(yaw), 0, cos(yaw))
		SliceDread.lane(level, position, dir, 26.0, move.wide, SliceStreak.of_boss(plan), move_id, plan.name)
		if to.dot(dir) > 0.0 and absf(to.dot(dir.cross(Vector3.UP))) < move.wide * 0.5 + 0.3 and dist < 26.0 and level.hero.position.y - position.y < 1.8:
			_hit_hero(move.dmg, position)
	level.kick(0.3)
	level.audio.play_at("bolt", position, 2.0, 0.6)
	_clear_marks()
	_done_far()


# ------------------------------------------------------------------ copies: several of him, one real
func _go_copies() -> void:
	_puff(2.0)
	_end_copies()
	move_name = "copies"
	_set_state("among")
	var n: int = move.count
	var spots: Array[Vector3] = []
	var off := randf() * TAU
	for i in n + 1:
		var a := off + TAU * i / (n + 1)
		var p := level.world.collide(arena.centre + Vector3(cos(a), 0, sin(a)) * arena.ring_r * 0.6, radius).p as Vector3
		p.y = level.world.height(p.x, p.z)
		spots.append(p)
	spots.shuffle()
	position = spots.pop_back()
	for p in spots:
		var c := SliceDemon.new()
		c.own_look = own_look.merged(_lent, true).merged({"hp": 1.0, "dmg": 6.0, "speed": 3.4, "melee": true, "heavy": false, "windup": 0.8, "blows": ["Sword_Regular_A"]}, true)
		level.add_child(c)
		c.setup(level, "grunt")
		if not (PolyGame.on and PolyDemon.can(c.look)):
			c.model.scale *= plan.get("scale", 1.0)
		c.position = p
		c.home = p
		c.group = group
		c.set_meta("copy", true)
		level.demons.append(c)
		c.wake()
		c.died.connect(func(_x): SliceDread.false_one(level, c.position, 1.6, SliceStreak.of_boss(plan)))
		SliceDread.veil(level, p, tall() * 0.8, SliceStreak.of_boss(plan), 0.7)
		for m in c.meshes:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for m in SliceActor._all(c, "MeshInstance3D"):
			if str(m.name).ends_with("Shadow"):
				m.visible = false
		_copies.append(c)
	level.hud.toast(move.get("says", "Only one of them throws a shadow"))
	stop_action()


func _on_among(dt: float, to: Vector3, dist: float) -> void:
	turn_towards(to, dt, 5.0)
	if dist > 3.0:
		position += to.normalized() * speed * 0.8 * dt
		play_clip("walk", 0.2, 1.1)
	else:
		play_clip("idle", 0.2)
	_copies = _copies.filter(func(c): return is_instance_valid(c) and not c.dead)
	if st_t > move.get("last", 9.0) or _copies.is_empty():
		_end_copies()
		_over(0.5)


func _mime(_c: SliceDemon) -> void:
	pass


func _end_copies() -> void:
	for c in _copies:
		if is_instance_valid(c) and not c.dead:
			SliceDread.veil(level, c.position, tall() * 0.8, SliceStreak.of_boss(plan), 0.8)
			level.demons.erase(c)
			c.queue_free()
	_copies.clear()


func take_hit(amount: float, from: Vector3, power := 1.0, effect := "", wear := 5.0) -> void:
	if state == "among" and not dead: # found him
		_end_copies()
		open_up(move.get("open", 3.0), "found")
		level.hud.toast("That is the real one! Strike!")
	super(amount, from, power, effect, wear)


# ------------------------------------------------------------------ pull and gust
func _go_pull() -> void:
	wind = move.get("wind", 0.9) / quick
	_glint = true
	_t2 = 0.0
	move_name = "pull"
	_set_state("pull")
	_attack_clip("Boss_Cast")
	action_left = 9.0
	_voice("roar", position, -4.0, 0.55)
	level.hud.toast(move.get("says", "Something drags at your shadow. Get behind a pillar!"))


func _on_pull(dt: float, to: Vector3, dist: float) -> void:
	_hold_clip("Boss_Cast", 1.3)
	turn_towards(to, dt, 5.0)
	var h: SliceHero = level.hero
	if st_t > wind and st_t < wind + move.get("last", 3.5):
		var away: bool = move.get("away", false)
		var free: bool = _stone_between(h.position)
		if not free and h.mover.grounded() and h.dodge_t <= 0.0:
			h.mover.shove(-to.normalized() * float(move.get("force", 4.2)) * dt * (-1.0 if away else 1.0))
		if outlaw:
			if h.dodge_t > 0.0 or free: # he slips out of the noose
				_noose_off()
				level.hud.toast("You're out of the rope! Strike!")
				anim.speed_scale = 1.0
				stop_action()
				_done_far()
				return
			_noose_on(h.position + Vector3(0, 0.95, 0))
		elif fmod(st_t, 0.2) < dt:
			SliceDread.drag(level, h.position, position, SliceStreak.of_boss(plan), away)
		if not away and dist < 2.4 and _t2 <= 0.0:
			_t2 = 1.0
			_hit_hero(move.dmg, position)
			h.mover.shove(to.normalized() * 2.5)
		_t2 -= dt
		if away and _t2 <= 0.0:
			_t2 = 0.7
			_drop(h.position + h.vel * 0.4, "stone", 1.5, move.dmg, 0.8, position + Vector3(0, 2, 0))
	elif st_t >= wind + move.get("last", 3.5):
		_noose_off()
		anim.speed_scale = 1.0
		stop_action()
		_done_far()


## A man pulls with a rope: from his fist to Angada's belt.
var _rope: MeshInstance3D

func _noose_on(to: Vector3) -> void:
	if _rope == null:
		_rope = rope()
		add_child(_rope)
		_rope.top_level = true
		level.audio.play_at("swing1", position, -2.0, 0.7)
	var from := _on_left().global_position
	var d := to - from
	if d.length() > 0.05:
		_rope.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, d.normalized())) * Basis.from_scale(Vector3(1, d.length(), 1)), from + d * 0.5)


func _noose_off() -> void:
	if is_instance_valid(_rope):
		_rope.queue_free()
	_rope = null


## One metre of rope along Y.
static func rope() -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = 0.022
	c.bottom_radius = 0.022
	c.height = 1.0
	c.radial_segments = 6
	c.rings = 1
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.55, 0.43, 0.27)
	m.roughness = 1.0
	c.material = m
	var n := MeshInstance3D.new()
	n.mesh = c
	return n


func _stone_between(p: Vector3) -> bool:
	for i in range(2, 14):
		if level.world.in_stone(position.lerp(p, i / 14.0) + Vector3(0, 1.0, 0)):
			return true
	return false


func _go_gust() -> void:
	move = move.merged({"away": true, "says": "He calls up a storm. Hold on!"})
	_go_pull()


func _go_summon() -> void:
	_set_state("calling")
	play_action("Boss_Roar", 1.1, 0.15)
	_voice("roar", position, 0.0, 0.9)
	var who: Array = move.who
	for i in who.size():
		var a := TAU * i / who.size() + randf()
		var there: Vector3 = arena.centre + Vector3(cos(a), 0, sin(a)) * arena.ring_r * 0.75
		level._spawn(SlicePlan.rakshasa(who[i]), there, "boss")
		SliceDread.called(level, Vector3(there.x, level.height_at(there.x, there.z), there.z), SliceStreak.of_boss(plan))
	if move.has("says"):
		level.hud.toast(move.says)


func _on_calling(_dt: float, _to: Vector3, _dist: float) -> void:
	if st_t > 1.4:
		_over(0.4)
