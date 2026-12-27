extends Node3D
## Somebody strikes, seen from close by, from two sides, at several moments, in one sheet.
##   godot res://slice/tests/strike_row.tscn -- --blocky old-world who=r_archer::bow*2.0,jambavan:sapling clip=Bow_Draw at=0.3,0.9,1.1 turn=20,-70 out=C:/tmp/x.png [wide=300] [dist=1.0] [aim=10,2,30]
## who: name:right:left*metres. clip: one for all, or one each. Walks to each moment in small steps, so
## that everything which follows the clip (arms kept out of the body, the arrow on the string) has settled.
## off=1: without SliceClear. It prints how deep arms and weapon lay in the body at the worst moment.

var o := {"who": "r_warrior:khadga", "clip": "Overhead_Slam", "at": "0.2,0.5,0.8", "turn": "20,-70", "wide": "300", "dist": "1.0", "out": ""}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	PolyGame.on = true
	SliceClear.off = o.has("off")
	_scenery()
	var list: PackedStringArray = o.who.split(",")
	var clips: PackedStringArray = o.clip.split(",")
	var sheet: Image
	var ats: PackedStringArray = o.at.split(",")
	var turns: PackedStringArray = o.turn.split(",")
	var w := int(o.wide)
	var h := int(w * 1.1)
	get_window().size = Vector2i(w * 2, h * 2)
	var cam := Camera3D.new()
	cam.fov = 30.0
	add_child(cam)
	var row := 0
	for i in list.size():
		var q := list[i].get_slice("*", 0).split(":")
		var tall := float(list[i].get_slice("*", 1)) if "*" in list[i] else 1.86
		var f := _make(q, tall)
		await get_tree().process_frame
		var anim := f.get_meta("anim") as AnimationPlayer
		var clip := clips[mini(i, clips.size() - 1)]
		if not anim.has_animation(clip):
			print("no clip ", clip, "; there are ", anim.get_animation_list())
			continue
		if sheet == null and o.out != "":
			sheet = Image.create(w * ats.size() , h * turns.size() * list.size(), false, Image.FORMAT_RGB8)
		for t in turns.size():
			f.rotation.y = deg_to_rad(float(turns[t]))
			if o.has("aim"): # x across, y height, z how far before him, turned with him
				var a: PackedStringArray = o.aim.split(",")
				f.get_meta("skel").set_meta("aim_at", f.global_transform.orthonormalized() * Vector3(float(a[0]), float(a[1]), float(a[2])))
			anim.stop()
			anim.play(clip)
			var now := 0.0
			var clear := (f.get_meta("skel") as Skeleton3D).get_node_or_null("Clear") as SliceClear
			var deep := [0.0, 0.0]
			if clear:
				clear.set_meta("check", true)
			for k in ats.size():
				var end := float(ats[k])
				while now < end - 0.001:
					var dt := minf(0.033, end - now)
					anim.advance(dt)
					now += dt
					await get_tree().process_frame
					if clear:
						deep = [maxf(deep[0], clear.worst.arm), maxf(deep[1], clear.worst.shaft)]
				var d := tall * 2.6 * float(o.dist)
				cam.look_at_from_position(Vector3(0, tall * 0.75, d), Vector3(0, tall * 0.55, 0))
				await get_tree().process_frame
				await RenderingServer.frame_post_draw
				if sheet:
					var im := get_viewport().get_texture().get_image()
					im.convert(Image.FORMAT_RGB8)
					var mid := mini(im.get_width(), int(im.get_height() / 1.1)) # the window may be wider than asked
					im = im.get_region(Rect2i((im.get_width() - mid) / 2, 0, mid, int(mid * 1.1)))
					im.resize(w, h, Image.INTERPOLATE_LANCZOS)
					sheet.blit_rect(im, Rect2i(0, 0, w, h), Vector2i(k * w, row * h))
				var ar := PolyArcher.of(f.get_meta("skel"))
				if ar and o.has("aim"):
					print("aim %s %.2f s: %.1f degrees beside the target" % [q[0], now, ar.off])
			row += 1
			if t == 0:
				print("deep %-14s %-12s arm %.0f cm, weapon %.0f cm" % [q[0], clip, deep[0] * 100.0 * tall / 1.86, deep[1] * 100.0 * tall / 1.86])
		f.queue_free()
	if sheet:
		sheet.save_png(o.out)
	get_tree().quit()


func _make(q: PackedStringArray, tall: float) -> Node3D:
	var right := q[1] if q.size() > 1 else ""
	var left := q[2] if q.size() > 2 else ""
	var n := PolyAngada.figure(q[0], "Idle", ["grip" if left != "" else "open", "grip" if right != "" else "open"])
	add_child(n)
	n.scale = Vector3.ONE * tall / PolyDemon.MAN
	var sk: Skeleton3D = SliceActor._find(n, "Skeleton3D")
	var anim := n.get_meta("anim") as AnimationPlayer
	anim.remove_animation_library("")
	anim.add_animation_library("", PolyDemon.clips(sk))
	anim.callback_mode_process = AnimationPlayer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	sk.set_meta("player", anim)
	n.set_meta("skel", sk)
	if right != "":
		SliceRakshasa.give(sk, right, "R")
	if left != "":
		SliceRakshasa.give(sk, left, "L")
	PolySway.give(sk)
	return n


func _scenery() -> void:
	var ground := MeshInstance3D.new()
	var disc := PlaneMesh.new()
	disc.size = Vector2(80, 80)
	ground.mesh = disc
	ground.material_override = SliceArsenal._mat(Color(0.42, 0.40, 0.30), 0.95, 0.0)
	add_child(ground)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.62, 0.75, 0)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	add_child(sun)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.5, 0.58, 0.62)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.8, 0.85, 0.95)
	e.ambient_light_energy = 0.7
	we.environment = e
	add_child(we)
