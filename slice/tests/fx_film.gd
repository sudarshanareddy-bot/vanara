extends RefCounted
## Films effects on a small yard and lays the pictures on one sheet: part=fx level=test_fx one=vayu,indra [step=3] [night] [every=2] [many=12] [from=0] [near|low|mace] [at=x,z] [out=/tmp/fx]
## Run it with a screen and --fixed-fps 24. A name is a function _do_<name> here. The camera is the game's own; "near" goes to a third of the way.

var t: Node
var lv: SliceLevel
var h: SliceHero
var far_ := 1.0
var words := OS.get_cmdline_user_args()


func arg(k: String, or_: String) -> String:
	for w in words:
		if w.begins_with(k + "="):
			return w.trim_prefix(k + "=")
	return or_


func run(test: Node, level: SliceLevel) -> void:
	t = test
	lv = level
	h = lv.hero
	seed(4)
	Engine.time_scale = 1.0
	if lv.playground:
		lv.playground.visible = false
	lv.hud.visible = false
	lv.apply_quality(int(arg("grade", "1")))
	t.get_viewport().scaling_3d_scale = 1.0
	if "night" in words:
		lv.weather.now["night"] = 1.0
	var step := int(arg("step", "1"))
	for k in SlicePlayground.ORDER:
		lv.gifts._grown[k] = step
	var out := arg("out", "/tmp/fx")
	DirAccess.make_dir_recursive_absolute(out)
	var many := int(arg("many", "12"))
	var every := int(arg("every", "2"))
	for one in arg("one", "vayu").split(","):
		var spot := arg("at", "0,14").split_floats(",")
		await clear(Vector2(spot[0], spot[1]))
		if one.get_slice("_", 0) in ["come", "grow", "home"]:
			_gift(one.get_slice("_", 0), one.get_slice("_", 1))
		elif one.begins_with("scene_"):
			_scene_of(one.trim_prefix("scene_"))
		elif one.begins_with("burst_"):
			SliceFx.burst(lv, lv.ground([1.5, 16]) + Vector3(0, 0.8, 0), one.trim_prefix("burst_"), Vector3.UP, 1.0)
		else:
			await call("_do_" + one)
		var eye := Camera3D.new()
		eye.fov = lv.cam.fov
		eye.attributes = lv.cam.attributes
		eye.environment = lv.cam.environment
		lv.add_child(eye)
		eye.global_transform = lv.cam.global_transform
		if "near" in words:
			eye.global_position = lv.cam.global_position.lerp(h.position + Vector3(0, 1.2, 0), 0.5)
		if "low" in words: # as a scene sees it: before him, at the height of his chest
			var f := Vector3(sin(h.facing), 0, cos(h.facing))
			eye.fov = 45.0
			eye.look_at_from_position(h.position + f.rotated(Vector3.UP, 0.5) * 4.2 + Vector3(0, 1.7, 0), h.position + f * 0.5 + Vector3(0, 1.25, 0))
		if "mace" in words:
			eye.fov = 30.0
			eye.look_at_from_position(h.arsenal.hot_end() + Vector3(0.9, 0.4, 0.9), h.arsenal.hot_end())
		if not one.begins_with("scene_"):
			eye.make_current()
		await t._frames(int(arg("from", "0")))
		var sheet: Image = null
		for i in many:
			t.get_viewport().disable_3d = true # what nobody sees is not drawn
			await t._frames(every - 1)
			t.get_viewport().disable_3d = false
			await t._frames(1)
			h.hp = h.max_hp
			await RenderingServer.frame_post_draw
			var pic := t.get_viewport().get_texture().get_image()
			if sheet == null:
				sheet = Image.create(pic.get_width() * 3, pic.get_height() * ceili(many / 3.0), false, pic.get_format())
			sheet.blit_rect(pic, Rect2i(Vector2i.ZERO, pic.get_size()), Vector2i(i % 3 * pic.get_width(), i / 3 * pic.get_height()))
		sheet.save_png("%s/%s%d.png" % [out, one, step])
		lv.cam.make_current()
		eye.queue_free()
		print("%s filmed at %.1f s" % [one, Time.get_ticks_msec() / 1000.0])
	t._check(true, "filmed")


## He stands at p, alone.
func clear(p: Vector2) -> void:
	lv.gifts.clear()
	lv.loose.clear()
	for d in lv.demons.duplicate():
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()
	for n in lv.get_children():
		if n is SliceWonderStay or n is SliceWaterPillar or n is SliceRainCloud or n is SliceDownpour:
			n.free()
	await stand(p)


func stand(p: Vector2, face := Vector2(0, 1)) -> void:
	h.mover.place(lv.ground([p.x, p.y]) + Vector3(0, 0.05, 0))
	h.position = h.mover.pos
	h.facing = atan2(face.x, face.y)
	lv.snap_camera()
	await t._frames(6)


func foe(kind: String, x: float, z: float) -> SliceDemon:
	var d := lv._spawn(kind, lv.ground([x, z]), "film", false)
	d.visible = true
	d.state = "chase"
	d.max_hp = 400.0
	d.hp = 400.0
	d.cd = 999.0
	return d


func power(id: String, at: Vector2) -> void:
	lv.gifts.at = SlicePlayground.ORDER.find(id)
	(lv.gifts as SlicePowers).aim.fixed = lv.ground([at.x, at.y])
	lv.gifts.wait.clear()
	(lv.gifts as SlicePowers).use(h)


func _band() -> void:
	foe("grunt", -1.5, 20)
	foe("grunt", 1.6, 19)
	foe("bruiser", 2.6, 20.5)
	await t._frames(4)


func _do_none() -> void:
	await _band()


func _do_vayu() -> void:
	await _band()
	power("vayu", Vector2(0, 21))


func _do_indra() -> void:
	await _band()
	power("indra", Vector2(0.5, 18))


func _do_agni() -> void:
	await _band()
	power("agni", Vector2(0.5, 18))


func _do_surya() -> void:
	await _band()
	power("surya", Vector2(0.5, 18))


func _do_varuna() -> void:
	await _band()
	power("varuna", Vector2(0.5, 18))


func _do_vishvakarma() -> void:
	await _band()
	power("vishvakarma", Vector2(-1.5, 17))


func _do_ashvins() -> void:
	await _band()
	power("ashvins", Vector2(1, 17))


func _do_garuda() -> void:
	await _band()
	power("garuda", Vector2(0.5, 18))


func _do_ocean() -> void:
	await stand(Vector2(-36, 15), Vector2(-1, 0))
	foe("grunt", -41, 16)
	foe("grunt", -42, 13)
	foe("bruiser", -40, 19)
	await t._frames(4)
	power("ocean", Vector2(-41, 16))


func _do_lift() -> void:
	await _band()
	SliceWonder.lift(lv, h.position, 6.0)


func _do_whirl() -> void:
	await _band()
	SliceWonder.whirlwind(lv, lv.ground([1.5, 17.5]), 2.0, 6.0)


func _do_run() -> void:
	SliceWonder.run(lv, [lv.ground([-5, 14]) + Vector3(0, 0.2, 0), lv.ground([-2, 17]) + Vector3(0, 0.2, 0), lv.ground([4, 16]) + Vector3(0, 0.2, 0)], func() -> void: SliceWonder.bolt(lv, lv.ground([4, 16])))


func _do_held() -> void:
	SliceWonder.held_bolt(lv, h, func() -> Vector3: return h.arsenal.hot_end())


func _do_truth() -> void:
	SliceWonder.truth(lv, h.position, 7.0)


func _do_fuse() -> void:
	SliceWonder.fuse(lv, [lv.ground([-5, 13]) + Vector3(0, 0.1, 0), lv.ground([-1, 18]) + Vector3(0, 0.1, 0), lv.ground([5, 16]) + Vector3(0, 0.1, 0)], 7.0)


func _do_call() -> void:
	SliceWonder.call_fire(lv, lv.ground([4, 18]) + Vector3(0, 0.5, 0), func() -> Vector3: return h.position + Vector3(0.3, 1.5, 0.3), func() -> void: SliceWonder.held_fire(lv, h, Vector3(0.3, 1.5, 0.3)))


func _do_ring() -> void:
	await _band()
	SliceWonder.fire_ring(lv, h.position, 3.2)


func _do_splash() -> void:
	SliceWonder.splash(lv, lv.ground([2, 16]) + Vector3(0, 0.1, 0), 1.6)


func _do_pillar() -> void:
	SliceWonder.pillar(lv, lv.ground([2, 16]), 1.4, 3.4)


func _do_beat() -> void:
	SliceWonder.wing_beat(lv, h.position + Vector3(0, 1.6, 0))


func _do_swoop() -> void:
	SliceWonder.swoop(lv, h.position + Vector3(-4, 6, -1), lv.ground([1.5, 16]))


func _do_warm() -> void:
	SliceWonder.warm_air(lv, lv.ground([1, 16]), 2.2, 10.0)


func _do_twin() -> void:
	SliceWonder.twin_comes(lv, lv.ground([2, 15]))


func _do_same() -> void:
	foe("grunt", 4, 17)
	SliceWonder.same_moment(lv, h.position, lv.ground([4, 17]))


# ------------------------------------------------------------------ a gift comes, grows, goes home: one=come_vayu, home_agni, grow_indra
func _gift(what: String, id: String) -> void:
	h.facing = PI * 0.15
	var hand := h.position + Vector3(0.7, 1.1, 0.7)
	match what:
		"come":
			SliceGiftLight.come(lv, id, hand, 4.0)
		"grow":
			SliceGiftLight.grow(lv, id)
		"home":
			SliceGiftLight.home(lv, id, h.arsenal.hot_end(), h.position + Vector3(4, 0.6, 3) if id in ["agni", "ocean"] else Vector3.INF)


func _do_lines() -> void:
	SliceMaceLines.of(h).light("all", 1.0, 0.1)
	for id in SliceGiftLight.ORDER:
		SliceMaceLines.of(h).cut(id)


# ------------------------------------------------------------------ bosses and sorcerers, without them: one=quake,lanes,pull,storm,seize,veil,called,falseone,comet,hex
var _red := SliceStreak.of_boss({"name": "Shuka"})


## what is called each frame with the seconds gone
func _each(secs: float, what: Callable) -> void:
	var n := SliceWonderStay.new()
	n.begin(lv, h.position)
	n.every(0.04, func() -> void: what.call(n.t))
	n.ends_in(secs)


func _do_quake() -> void:
	var n := SliceDread.quake(lv, lv.ground([1, 20]), 22.0, SliceStreak.BOSSES.kumbhakarna)
	var was := [1.0]
	_each(1.8, func(s: float) -> void:
		SliceDread.shake(n, lv, 1.0 + s * 11.0, was[0])
		was[0] = 1.0 + s * 11.0)


func _do_lanes() -> void:
	var p := lv.ground([1, 21])
	for a in [-0.45, 0.0, 0.45]:
		SliceDread.fire_lane(lv, p, Vector3(0, 0, -1).rotated(Vector3.UP, a), 20.0, 1.8, SliceStreak.BOSSES.asura)


func _do_pull() -> void:
	var foe_ := lv.ground([2, 21])
	_each(2.0, func(s: float) -> void:
		if fmod(s, 0.2) < 0.04:
			SliceDread.drag(lv, h.position, foe_, SliceStreak.BOSSES.chhayagrahi))


func _do_storm() -> void:
	var foe_ := lv.ground([2, 21])
	_each(2.0, func(s: float) -> void:
		if fmod(s, 0.2) < 0.04:
			SliceDread.drag(lv, h.position, foe_, _red, true))


func _do_seize() -> void:
	foe("bruiser", 3, 21)
	var n := SliceShadowHand.new()
	lv.add_child(n)
	var way := (lv.ground([3, 21]) - h.position).normalized()
	_each(3.0, func(s: float) -> void:
		n.reach(lv, h.position, way if s < 0.6 else -way, minf(7.0, 1.0 + s * 12.0), s < 0.6, SliceStreak.BOSSES.chhayagrahi)
		if s > 2.8:
			n.visible = false)


func _do_veil() -> void:
	SliceDread.veil(lv, lv.ground([2, 17]), 2.4, _red, 1.6)


func _do_called() -> void:
	SliceDread.called(lv, lv.ground([2, 17]), SliceStreak.BOSSES["ten-faced"])


func _do_falseone() -> void:
	SliceDread.false_one(lv, lv.ground([2, 17]), 2.6, Color(1.5, 1.05, 0.35))


func _do_comet() -> void:
	var a := lv.ground([5, 24]) + Vector3(0, 9, 0)
	var z := lv.ground([1, 17])
	_each(0.6, func(s: float) -> void: SliceDread.comet(lv, a.lerp(z, s / 0.6), a.lerp(z, s / 0.6 - 0.05), 1.3))
	SliceWonder.later(lv, 0.6, func() -> void: SliceWonder.fireburst(lv, z, 2.2))


func _do_hex() -> void:
	var d := foe("spy", 2, 20)
	d.cd = 0.0


# ------------------------------------------------------------------ the world's own: one=burst_dust, burst_smoke ... (every kind of SliceFx.burst); bhakti, hurt, friend, water
func _do_bhakti() -> void:
	lv.bhakti_wave(h.position)


func _do_hurt() -> void:
	h.invuln = 0.0
	h.take_hit(5.0, h.position + Vector3(1, 0, 1))


func _do_struck() -> void:
	var d := foe("grunt", 1.2, 15.6)
	await t._frames(6)
	d.take_hit(20.0, h.position, 1.5, "", 5.0)


func _do_falls() -> void:
	var d := foe("grunt", 1.2, 15.6)
	await t._frames(6)
	d.take_hit(9999.0, h.position, 1.5, "", 5.0)


func _do_impact() -> void:
	lv.ground_impact(lv.ground([2, 17]), 1.6)


func _do_plunge() -> void:
	SliceFx.splash(lv, lv.ground([1.5, 16]), 1.4)


func _lane(id: String, who: String) -> void:
	for a in [-0.45, 0.35]:
		SliceDread.lane(lv, lv.ground([1, 21]), Vector3(0, 0, -1).rotated(Vector3.UP, a), 20.0, 1.8, SliceStreak.of_boss({"name": who}), id, who)


func _do_spout() -> void:
	_lane("spout", "Chhayagrahi")


func _do_snakes() -> void:
	_lane("snakes", "Indrajit")


func _do_lightning() -> void:
	_lane("lanes", "Indrajit")


## The whole default gift scene, three shots, with its own camera: one=scene_vayu many=9 every=24
func _scene_of(id: String) -> void:
	var n := SliceGiftStep.new()
	n.lv = lv
	n.d = {"gives": id, "says": SliceGifts.book()[id].pray, "area": [h.position.x, h.position.z, 3.0], "done": {}}
	var s := SliceScene.new()
	lv.add_child(s)
	s.play(lv, n.answer())


func _do_marks() -> void: # what is left of the plain rings: aim, traps, noise, the shield of the name
	var i := 0
	for c in [Color(1.0, 0.78, 0.35), Color(1.0, 0.62, 0.2), Color(0.6, 1.0, 0.45), Color(0.75, 0.9, 1.0)]:
		var q := PlaneMesh.new()
		q.size = Vector2(2.4, 2.4)
		var n := MeshInstance3D.new()
		n.mesh = q
		n.material_override = SliceFx.ring_mat(c)
		(n.material_override as ShaderMaterial).set_shader_parameter("fill", 0.5 if i == 2 else 0.0)
		lv.add_child(n)
		n.global_position = lv.ground([-3.5 + i * 2.6, 17]) + Vector3(0, 0.15, 0)
		i += 1
