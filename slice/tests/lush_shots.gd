extends Node
## Review stills of the land from the game camera, always from the same places,
## so two builds can be laid side by side (shots/lush/<tag>_<place>.png).
##   godot --rendering-driver vulkan -- --slice-lush [tag=before] [size=1280x720] [only=start,camp]

const PLACES := {
	"start": Vector3(0, 0, 4), "grove": Vector3(-13, 0, 6), "hall": Vector3(14.5, 0, 24),
	"meadow": Vector3(-12, 0, 46), "shrine": Vector3(5, 0, 46), "tower": Vector3(16, 0, 55.5),
	"camp": Vector3(2, 0, 66), "wall": Vector3(-17.5, 0, 81), "gate": Vector3(-2.5, 0, 86), "bank": Vector3(37, 0, 58),
}

## Wider looks than the player gets, to judge the land as a whole: eye, target.
const WIDE := {
	"wide_hall": [Vector3(4, 16, 8), Vector3(24, 3, 28)], "wide_tower": [Vector3(2, 14, 44), Vector3(19, 5, 60)],
	"wide_start": [Vector3(-10, 13, -14), Vector3(2, 0, 10)], "wide_wall": [Vector3(-2, 12, 60), Vector3(-17, 2, 76)],
	"wide_bank": [Vector3(26, 13, 46), Vector3(42, -3, 62)], "wide_gate": [Vector3(-6, 9, 74), Vector3(-1, 3, 90)],
}


func _ready() -> void:
	var tag := "now"
	var size := Vector2i(1280, 720)
	var only := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("tag="):
			tag = a.substr(4)
		if a.begins_with("only="):
			only = a.substr(5).split(",")
		if a.begins_with("size="):
			var p := a.substr(5).split("x")
			size = Vector2i(int(p[0]), int(p[1]))
	DirAccess.make_dir_recursive_absolute("res://shots/lush")
	get_window().size = size
	var main := get_parent()
	main._begin()
	main.hud.visible = false
	main.hud.fade.color.a = 0.0
	var lv: SliceLevel = main.level
	lv.hero.input_enabled = false
	for d in lv.demons:
		d.set_process(false)
		d.set_physics_process(false)
	for k in PLACES:
		if not only.is_empty() and not k in only:
			continue
		var p: Vector3 = PLACES[k]
		lv.hero.position = Vector3(p.x, lv.height_at(p.x, p.z), p.z)
		lv.hero.facing = 0.6
		await get_tree().process_frame
		lv.snap_camera()
		for i in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/lush/%s_%s.jpg" % [tag, k], 0.92)
		print("shot ", k, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			" draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		if OS.get_cmdline_user_args().has("cost"):
			await _cost(lv, k)
	for k in WIDE:
		if only.is_empty() or not k in only:
			continue
		lv.set_process(false)
		lv.hero.visible = false
		RenderingServer.global_shader_parameter_set("hero_chest", Vector3(0, -1000, 0))
		lv.cam.look_at_from_position(WIDE[k][0], WIDE[k][1])
		for i in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/lush/%s_%s.jpg" % [tag, k], 0.92)
		print("shot ", k)
	if "zoo" in only:
		await _zoo(lv, tag)
	get_tree().quit()


## What each kind of thing adds to the picture, in triangles (shadows included).
func _cost(lv: SliceLevel, place: String) -> void:
	var groups := {}
	for n in lv.get_children():
		if n is Node3D:
			var g: String = n.name.rstrip("0123456789") if n.name.begins_with("MM_") or n.name.begins_with("@MM_") else n.get_class() if n.get_script() == null else n.get_script().resource_path.get_file()
			if g == "Node3D":
				g = "%s %s" % [n.name, n.scene_file_path.get_file()]
			if n is MultiMeshInstance3D:
				g = str(n.get_meta("plant", g))
			groups.get_or_add(g, []).append(n)
	var all := await _tris()
	var list := []
	for g in groups:
		for n in groups[g]:
			n.visible = not n.visible
		list.append([all - await _tris(), g])
		for n in groups[g]:
			n.visible = not n.visible
	list.sort()
	list.reverse()
	print("cost ", place, " all ", all, " ", list.slice(0, 14))


func _tris() -> int:
	for i in 2:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)


## Close looks at every kind of animal: standing, feeding, walking, running.
func _zoo(lv: SliceLevel, tag: String) -> void:
	lv.set_process(false)
	lv.hero.visible = false
	var seen := {}
	for a: SliceWildlife in lv.wildlife:
		a.set_process(false)
	for a: SliceWildlife in lv.wildlife:
		if seen.has(a.kind) or a.kind in ["dhole", "kite"]:
			continue
		seen[a.kind] = true
		a.visible = true
		for look in ([[0, 0, 0.0], [0, 1, 0.0], [1, 0, 0.8], [2, 0, 0.8], [2, 0, 3.6]] if a.body and not a.kind in ["myna", "peacock"] else [[0, 0, 0.0], [0, 0, 2.5]]):
			if a.body:
				a.body.set_instance_shader_parameter("gait", float(look[0]))
				a.body.set_instance_shader_parameter("graze", float(look[1]))
				a.body.set_instance_shader_parameter("phase", look[2])
			var far := 7.0 if a.kind == "elephant" else 3.6 if a.kind == "peacock" else 1.4 if a.kind == "myna" else 2.6
			var side := Vector3(cos(a.facing), 0.35, -sin(a.facing)) * far + Vector3(sin(a.facing), 0, cos(a.facing)) * far * (1.2 if a.kind == "peacock" else 0.5)
			var mid := a.position + Vector3(0, far * 0.2, 0)
			lv.cam.look_at_from_position(mid + side, mid)
			for i in 2:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/lush/%s_zoo_%s_%d%d%d.jpg" % [tag, a.kind, look[0], look[1], int(look[2])], 0.92)
		print("shot zoo ", a.kind)
