extends Node3D
## One picture of many moments of somebody's clips, each from the front and from the side: the quickest look at new movements.
##   xvfb-run -a godot --rendering-driver vulkan res://slice/tests/pose_sheet.tscn -- who=rama clips=Idle,Talk_1:1.1,Give:0,Sit out=/tmp/a.png [tile=170x230] [cols=8] [bow] [turn=20,95] [high=0.95] [far=1] [on=hand.L] (the camera follows that bone: hand.L, hand.R, head) [mace]
## Without a time: the middle of the clip. "Talk_1:0.5/1.1/2" takes several moments of one. two=<who>: a second one stands before him,
## gap metres away (or in his arms: bears), in the clip named after "+": Bless+Knees.

func _ready() -> void:
	var o := {"who": "rama", "clips": "Idle", "out": "/tmp/pose.png", "tile": "170x230", "cols": "8", "turn": "20,95", "high": "0.95", "far": "1", "gap": "0.7"}
	for a in OS.get_cmdline_user_args():
		o[a.get_slice("=", 0)] = a.get_slice("=", 1) if "=" in a else "1"
	PolyGame.on = true
	var tile := Vector2i(int(o.tile.get_slice("x", 0)), int(o.tile.get_slice("x", 1)))
	get_window().mode = Window.MODE_WINDOWED
	get_window().size = tile
	_light()
	var cam := Camera3D.new()
	cam.fov = 28.0
	add_child(cam)
	var one := _body(o.who, o.has("bow"))
	var two: SliceVanara = _body(o.two, false) if o.has("two") else null
	if o.has("mace"):
		SliceRakshasa.hold(one.skel, PolyArms.make("mace"), "R")
	var on: BoneAttachment3D = null # sees the bone after the archer and the fingers have had their say
	if o.has("on"):
		on = BoneAttachment3D.new()
		on.bone_name = "DEF-" + o.on
		one.skel.add_child(on)
	var turns: PackedStringArray = o.turn.split(",")
	var shots := []
	for c in o.clips.split(","):
		for t in c.get_slice(":", 1).split("/") if ":" in c else ["-1"]:
			for a in turns:
				shots.append([c.get_slice(":", 0), float(t), float(a)])
	var cols := mini(int(o.cols), shots.size())
	var sheet := Image.create(tile.x * cols, tile.y * ceili(float(shots.size()) / cols), false, Image.FORMAT_RGB8)
	for i in shots.size():
		var s: Array = shots[i]
		_pose(one, s[0].get_slice("+", 0), s[1])
		if two:
			_pose(two, s[0].get_slice("+", 1), s[1])
			two.position = Vector3(0, 0, float(o.gap))
			two.rotation.y = PI
			if o.has("bears"): # he carries the other one in his arms
				one.bears = two
		var mid := Vector3(0, float(o.high), float(o.gap) * 0.5 if two else 0.0)
		var yaw := deg_to_rad(s[2])
		cam.look_at_from_position(mid + Vector3(sin(yaw), 0.06, cos(yaw)) * 5.2 * float(o.far), mid)
		for k in 14 if s[2] == float(turns[0]) else 2:
			await get_tree().process_frame
		if on:
			var at: Vector3 = on.global_transform * Vector3(0, 0.06, 0)
			cam.look_at_from_position(at + Vector3(sin(yaw), 0.15, cos(yaw)) * 5.2 * float(o.far), at)
			await get_tree().process_frame
		if one.bears:
			one._bear()
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(im, Rect2i(Vector2i.ZERO, tile), Vector2i(i % cols, i / cols) * tile)
	sheet.save_png(o.out)
	print("SHEET ", o.out, " ", sheet.get_size(), " ", o.clips)
	get_tree().quit()


func _body(who: String, bow: bool) -> SliceVanara:
	var f := SliceVanara.new()
	f.set_meta("who", who)
	add_child(f)
	f.setup(who if SliceVanara.LOOKS.has(who) else "runner")
	f.near(true)
	f._now_and_then = INF
	if bow:
		f.skel.set_meta("who", who)
		f.skel.set_meta("player", f.anim)
		SliceRakshasa.give(f.skel, "bow", "L", 1.0)
	return f


func _pose(f: SliceVanara, clip: String, t: float) -> void:
	if not f.anim.has_animation(clip):
		return print("NO CLIP ", clip)
	f.set_process(false)
	f._with_prop(f.anim.get_animation(clip).get_meta("prop", ""))
	f.anim.play(clip, 0.0, 0.0)
	f.anim.seek(f.anim.get_animation(clip).length * 0.5 if t < 0.0 else t, true)


func _light() -> void:
	var film: Node3D = load("res://slice/tests/cast_film.gd").new()
	film._place()
	for n in film.get_children():
		film.remove_child(n)
		add_child(n)
	film.free()
