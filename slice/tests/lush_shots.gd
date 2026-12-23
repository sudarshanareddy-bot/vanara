extends Node
## Review stills of the land from the game camera, always from the same places,
## so two builds can be laid side by side (shots/lush/<tag>_<place>.png).
##   godot --rendering-driver vulkan -- --slice-lush [tag=before] [size=1280x720] [only=start,camp]

const PLACES := {
	"start": Vector3(0, 0, 4), "grove": Vector3(-13, 0, 6), "hall": Vector3(17, 0, 22.5),
	"meadow": Vector3(-12, 0, 46), "shrine": Vector3(5, 0, 46), "tower": Vector3(16, 0, 55.5),
	"camp": Vector3(2, 0, 66), "wall": Vector3(-12, 0, 80), "gate": Vector3(9, 0, 93), "bank": Vector3(37, 0, 58),
}

## Wider looks than the player gets, to judge the land as a whole: eye, target.
const WIDE := {
	"wide_hall": [Vector3(4, 16, 8), Vector3(24, 3, 28)], "wide_tower": [Vector3(2, 14, 44), Vector3(19, 5, 60)],
	"wide_start": [Vector3(-10, 13, -14), Vector3(2, 0, 10)], "wide_wall": [Vector3(-2, 12, 60), Vector3(-17, 2, 76)],
	"wide_bank": [Vector3(26, 13, 46), Vector3(42, -3, 62)], "wide_gate": [Vector3(2, 13, 84), Vector3(13, 2, 98)],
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
	get_tree().quit()
