extends SceneTree
## Photographs every kind of tree from the side for the forest one sees from
## afar: slice/assets/env/far/trees.png, five in a row, colours without light.
## Needs a screen:
##   godot --rendering-driver vulkan --script tools/bake_far_trees.gd

const S := 256
const ROW := 5


func _initialize() -> void:
	await process_frame
	var lv := SliceLevel.new() # only for how it loads and tints plants
	RenderingServer.global_shader_parameter_add("hero_chest", RenderingServer.GLOBAL_VAR_TYPE_VEC3, Vector3(0, -1000, 0))
	RenderingServer.global_shader_parameter_add("hero_room", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 1.0)
	RenderingServer.global_shader_parameter_add("crown_at", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4())
	RenderingServer.global_shader_parameter_add("crown_give", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4())
	SliceMood.declare()
	lv.plan = SlicePlan.open("playground")
	var vp := SubViewport.new()
	vp.size = Vector2i(S, S) * 2
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.debug_draw = Viewport.DEBUG_DRAW_UNSHADED
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.far = 200.0
	vp.add_child(cam)
	var sheet := Image.create(S * ROW, S * 2, false, Image.FORMAT_RGBA8)
	var sizes := {}
	for n in SliceFar.TREES.size():
		var kind: String = SliceFar.TREES[n]
		lv._mm_load(kind)
		var e: Dictionary = lv._mm[kind][0]
		var hold := Node3D.new()
		vp.add_child(hold)
		var box := AABB()
		for part in e.parts:
			var mi := MeshInstance3D.new()
			mi.mesh = lv._see_through(part[0], kind)
			mi.transform = part[1]
			mi.lod_bias = 100.0
			hold.add_child(mi)
			var b: AABB = part[1] * part[0].get_aabb()
			box = b if box.size == Vector3.ZERO else box.merge(b)
		var wide := maxf(maxf(box.size.x, box.size.z), box.size.y) * 1.02
		cam.size = wide
		cam.look_at_from_position(Vector3(60, wide * 0.5 + 9.0, 60), Vector3(0, wide * 0.5, 0))
		for i in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		var im := vp.get_texture().get_image()
		im.convert(Image.FORMAT_RGBA8)
		im.resize(S, S, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(im, Rect2i(0, 0, S, S), Vector2i(n % ROW, n / ROW) * S)
		sizes[kind] = snappedf(wide / e.h, 0.001) # how wide the picture is for a tree one metre tall
		hold.free()
	DirAccess.make_dir_recursive_absolute("res://slice/assets/env/far")
	sheet.save_png("res://slice/assets/env/far/trees.png")
	print("far trees: ", sizes)
	lv.free()
	quit()
