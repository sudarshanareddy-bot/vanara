extends Node
## Pictures of the new Angada in the real jungle level (shots/angada/*.png).
##   godot --rendering-driver vulkan -- --slice-angada [only=name,name]
## Time is stepped by hand, so a slow machine gives the same pictures.
## Each entry: name, where, facing (degrees from the camera), clip, second,
## camera distance, camera height angle (56 = the game camera), look height.

const SHOTS := [
	["stand_front", Vector3(0, 0, 4), -28.0, "Idle", 0.6, 4.1, 12.0, 1.0],
	["stand_back", Vector3(0, 0, 4), 205.0, "Idle", 0.6, 4.1, 14.0, 1.0],
	["face", Vector3(0, 0, 4), 18.0, "Idle", 0.6, 1.9, 6.0, 1.72],
	["run_side", Vector3(0, 0, 4), 80.0, "Jog_Fwd", 0.32, 4.1, 14.0, 1.0],
	["run_front", Vector3(0, 0, 4), 25.0, "Jog_Fwd", 0.66, 4.1, 14.0, 1.0],
	["run_back", Vector3(0, 0, 4), 150.0, "Jog_Fwd", 0.3, 4.1, 22.0, 1.0],
	["run_game", Vector3(0, 0, 4), 60.0, "Jog_Fwd", 0.32, 10.5, 49.0, 1.0],
	["attack_wind", Vector3(0, 0, 4), -70.0, "Sword_Regular_A", 0.3, 5.0, 14.0, 1.15],
	["attack_hit", Vector3(0, 0, 4), -40.0, "Sword_Regular_A", 0.55, 5.0, 14.0, 1.1],
	["attack_slam", Vector3(0, 0, 4), 60.0, "Sword_Regular_C", 0.5, 5.0, 14.0, 1.1],
	["fight_game", Vector3(-1, 0, 24), 60.0, "Sword_Regular_C", 0.5, 10.5, 49.0, 1.0],
]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots/angada")
	get_window().size = Vector2i(1600, 900)
	var only := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			only = a.substr(5).split(",")
	var main := get_parent()
	await main._begin()
	main.hud.visible = false
	var lv: SliceLevel = main.level
	var h := lv.hero
	h.input_enabled = false
	lv.stage = "x"
	for i in 3:
		await get_tree().process_frame
	lv.set_process(false)
	h.anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for s in SHOTS:
		if only.size() and not s[0] in only:
			continue
		if s[0] == "fight_game":
			_enemies(lv, s[1])
		var run: bool = s[3] == "Jog_Fwd"
		h.position = s[1]
		h.position.y = lv.height_at(s[1].x, s[1].z)
		h.facing = deg_to_rad(225.0 + s[2])
		h.rotation.y = h.facing
		h.anim.play(s[3], 0.0)
		h.look.speed = 1.0 if run else 0.0
		# let cloth and tail settle into the motion before the picture
		var length := h.anim.get_animation(s[3]).length
		var n := 36 if run else 14
		for i in n + 1:
			var t: float = s[4] - (n - i) / 24.0
			h.anim.seek(fposmod(t, length) if run or s[3] == "Idle" else maxf(t, 0.0), true)
			h.look.step(1.0 / 24.0)
			RenderingServer.render_loop_enabled = i == n
			await get_tree().process_frame
		var p := deg_to_rad(s[6])
		var focus: Vector3 = h.position + Vector3(0, s[7], 0)
		lv.cam.global_position = focus + Vector3(-1, 0, -1).normalized() * s[5] * cos(p) + Vector3(0, s[5] * sin(p), 0)
		lv.cam.look_at(focus)
		lv.cam.near = 0.1
		for i in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://shots/angada/%s.png" % s[0])
		print("shot ", s[0])
	if "clip" in only:
		await _clip(lv, h)
	get_tree().quit()


func _clip(lv: SliceLevel, h: SliceHero) -> void:
	## 24 pictures a second: he runs up the trail, then swings the three-blow combo.
	DirAccess.make_dir_recursive_absolute("res://shots/angada/clip")
	RenderingServer.render_loop_enabled = true
	get_window().size = Vector2i(1280, 720)
	const DT := 1.0 / 24.0
	var plan := [["Jog_Fwd", 1.55, 2.3], ["Sword_Regular_A", 1.45, 0.62], ["Sword_Regular_B", 1.45, 0.62], ["Sword_Regular_C", 1.25, 1.1], ["Idle", 1.0, 1.0]]
	h.position = Vector3(0.8, 0, -1.5)
	h.facing = 0.0
	var f := 0
	for step in plan:
		h.anim.play(step[0], 0.12, step[1])
		var run: bool = step[0] == "Jog_Fwd"
		for i in int(step[2] / DT):
			if run:
				h.position.z += SliceHero.SPEED * DT
			h.position.y = lv.height_at(h.position.x, h.position.z)
			h.rotation.y = h.facing
			h.look.speed = 1.0 if run else 0.0
			h.look.step(DT)
			h.anim.advance(DT)
			for a in lv.wildlife:
				a.tick(DT)
			var focus := h.position + Vector3(0, 1.0, 0.3)
			lv.cam.global_position = focus + Vector3(-4.0, 2.0, 2.6)
			lv.cam.look_at(focus)
			lv.cam.near = 0.1
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/angada/clip/%03d.jpg" % f, 0.92)
			f += 1
	print("shot clip ", f)


func _enemies(lv: SliceLevel, at: Vector3) -> void:
	for o in [Vector3(1.6, 0, -1.0), Vector3(2.6, 0, 1.2), Vector3(-0.6, 0, 2.6)]:
		var d := lv._spawn("grunt", at + o, "x")
		for i in 120:
			d.tick(1.0 / 60.0)
		d.position = at + o
		d.position.y = lv.height_at(d.position.x, d.position.z)
		d.anim.play("Zombie_Scratch" if o.x < 0.0 else "Zombie_Idle")
		d.anim.advance(0.5)
		d.look_at(Vector3(at.x, d.position.y, at.z), Vector3.UP, true)
