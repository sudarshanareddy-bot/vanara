extends Node
## The picture of the home and loading screen: the seven of the story together, from our own
## figures, in our own land. Written to slice/ui/art/home.jpg, which any other picture may replace.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --blocky old-world --slice-group level=blocky_kishkindha [at=0,10] [yaw=0] [time=morning] [out=/tmp/x.jpg] [wide=2560]

const HANDS := {"hanuman": ["flat", "grip"], "sita": ["open", "grip"], "jambavan": ["open", "grip"], "sugriva": ["open", "grip"]}
## file, weapon(s), metres, across, back, turned to the middle
const WHO := [
	["rama_empty", ["arrow_royal", "bow_royal"], 2.05, 0.0, 0.35, 0.0],
	["sita", ["lotus"], 1.73, 1.08, 0.12, -0.22],
	["lakshmana_empty", ["arrow_royal", "bow_royal"], 1.92, -1.22, 0.0, 0.20],
	["hanuman", ["gada"], 2.0, 2.95, 0.35, -0.40],
	["angada", ["mace"], 1.86, -2.85, 0.45, 0.42],
	["sugriva", ["gada"], 1.95, -2.10, -0.85, 0.28],
	["jambavan", [], 2.1, 1.98, -0.75, -0.25],
]


func _ready() -> void:
	var o := {"at": "0,10", "yaw": "0", "time": "", "out": "res://slice/ui/art/home.jpg", "wide": "2560", "dist": "11.6", "side": "-2.0", "fov": "30", "high": "1.25", "aim": "1.45"}
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	var main := get_parent()
	main.films = false
	await main._begin()
	main.hud.fade.color.a = 0.0
	main.hud.visible = false
	var lv: SliceLevel = main.level
	for g in lv.demons:
		g.queue_free()
	lv.demons.clear()
	for i in 6:
		await get_tree().process_frame
	if o.time != "":
		lv.weather.show_now(o.time, "clear")
	lv.hero.visible = false
	lv.story.visible = false
	for v in lv.story.get_children():
		if v is Node3D:
			v.visible = false
	lv.story.process_mode = Node.PROCESS_MODE_DISABLED
	var mid := Vector3(float(o.at.split(",")[0]), 0, float(o.at.split(",")[1]))
	var turn := Basis(Vector3.UP, deg_to_rad(float(o.yaw)))
	var figs: Array[Node3D] = []
	for w in WHO:
		var f := PolyAngada.figure(w[0], "Idle", HANDS.get(String(w[0]).get_slice("_", 0), ["grip", "grip"]))
		lv.add_child(f)
		f.scale = Vector3.ONE * float(w[2]) / PolyDemon.MAN
		figs.append(f)
		var sk: Skeleton3D = SliceActor._find(f, "Skeleton3D")
		for k in w[1].size():
			var arm: Node3D = PolyArms.make(w[1][k])
			SliceRakshasa.hold(sk, arm, "R" if k == 0 else "L", 1.0, w[1][k] in ["bow", "bow_royal", "kodanda", "shield"])
		PolyStance.take(sk, String(w[0]).trim_suffix("_empty"))
		for m in SliceActor._all(f, "MeshInstance3D"):
			m.set_meta("dressed", true)
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = float(o.fov)
	var key := DirectionalLight3D.new() # warm light from beside the camera, so that every face is seen
	add_child(key)
	key.light_color = Color(1.0, 0.86, 0.68)
	key.light_energy = 0.55
	var vp := get_viewport()
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	get_window().mode = Window.MODE_WINDOWED
	get_window().borderless = true
	DirAccess.make_dir_recursive_absolute("res://slice/ui/art")
	# tries=x,z,yaw_x,z,yaw: small pictures of several places, to choose from
	var places: Array = Array(String(o.tries).split("_")) if o.has("tries") else ["%s,%s" % [o.at, o.yaw]]
	for n in places.size():
		var q: PackedFloat64Array = String(places[n]).split_floats(",")
		mid = Vector3(q[0], 0, q[1])
		turn = Basis(Vector3.UP, deg_to_rad(q[2]))
		for i in figs.size():
			var p: Vector3 = mid + turn * Vector3(WHO[i][3], 0, WHO[i][4])
			p.y = lv.height_at(p.x, p.z)
			figs[i].global_position = p
			figs[i].rotation.y = deg_to_rad(q[2]) + float(WHO[i][5])
		var y := lv.height_at(mid.x, mid.z)
		cam.global_position = mid + turn * Vector3(float(o.side), 0, float(o.dist)) + Vector3(0, y + float(o.high), 0)
		cam.look_at(mid + turn * Vector3(float(o.side), 0, 0) + Vector3(0, y + float(o.aim), 0))
		key.look_at_from_position(cam.global_position + turn * Vector3(-5, 4.5, 0), mid + Vector3(0, y + 1.2, 0))
		get_window().size = Vector2i(320, 180)
		for i in 40:
			cam.make_current()
			await get_tree().process_frame
		get_window().size = Vector2i(int(o.wide), int(o.wide) * 9 / 16)
		for i in 6:
			cam.make_current()
			await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_jpg(o.out if places.size() == 1 else String(o.out).replace(".jpg", "_%d.jpg" % n), 0.93)
		print("group done ", vp.get_texture().get_size())
	get_tree().quit()
