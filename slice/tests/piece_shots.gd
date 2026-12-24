extends Node
## Looks at temple pieces one by one, on plain ground, with a man-sized post
## beside each. "blocks" also draws the solid blocks he can stand on.
##   godot --rendering-driver vulkan -- --slice-pieces [only=cave,well] [blocks]
## Saved as shots/pieces/<kind>.jpg

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots/pieces")
	get_window().size = Vector2i(960, 720)
	var args := OS.get_cmdline_user_args()
	var only := PackedStringArray()
	for a in args:
		if a.begins_with("only="):
			only = a.substr(5).split(",")
	var main := get_parent()
	main.hud.visible = false
	main.menu.visible = false
	main.film.process_mode = Node.PROCESS_MODE_DISABLED
	var lv: SliceLevel = main.level # keeps its sky and sun, and lends its textures
	lv.process_mode = Node.PROCESS_MODE_DISABLED
	for n in lv.get_children():
		if n is Node3D and not n is DirectionalLight3D:
			n.visible = false
	var b := lv.buildings
	RenderingServer.global_shader_parameter_set("hero_chest", Vector3(0, -1000, 0))
	var stage := Node3D.new()
	stage.position = Vector3(0, 300, 0) # above the mist of the land
	add_child(stage)
	var ground := _box(Vector3(200, 0.2, 200), Color(0.3, 0.4, 0.2))
	ground.position.y = -0.1
	stage.add_child(ground)
	var cam := Camera3D.new()
	cam.fov = 40.0
	stage.add_child(cam)
	cam.make_current()
	for kind: String in (SliceBuildings.KINDS.keys() + SliceBuildings.SCANS.keys() if only.is_empty() else Array(only)):
		if kind.is_empty():
			continue
		var holder := Node3D.new()
		stage.add_child(holder)
		var n := (load(SliceBuildings.file(kind) + ".glb") as PackedScene).instantiate() as Node3D
		holder.add_child(n)
		b._dress(lv, n, kind)
		var room := AABB()
		var tris := 0
		for m: MeshInstance3D in SliceActor._all(n, "MeshInstance3D", []):
			m.visibility_range_end = 0.0
			room = room.merge(SliceBuildings.extent(n, m))
			for i in m.mesh.get_surface_count():
				tris += m.mesh.surface_get_array_index_len(i) / 3
		if args.has("blocks"):
			for q in SliceBuildings.blocks(kind):
				var c := _box(Vector3(q[2] * 2, q[5] - q[4], q[3] * 2), Color(1, 0.1, 0.1, 0.4))
				c.position = Vector3(q[0], (q[4] + q[5]) / 2, q[1])
				holder.add_child(c)
		var man := _box(Vector3(0.45, 1.8, 0.3), Color(0.8, 0.2, 0.1))
		man.position = Vector3(room.position.x - 0.8, 0.9, room.end.z)
		holder.add_child(man)
		var high := room.end.y
		var far := maxf(maxf(room.size.x, room.size.z), high * 1.1) * 1.55 + 2.0
		var mid := Vector3(0, high * 0.42, 0)
		cam.look_at_from_position(stage.position + mid + Vector3(-0.5, 0.42, 0.85).normalized() * far, stage.position + mid)
		for i in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/pieces/%s.jpg" % kind, 0.92)
		print("piece ", kind, " triangles ", tris, " size ", room.size.snappedf(0.1))
		holder.free()
	get_tree().quit()


func _box(size: Vector3, colour: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colour
	if colour.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.material = mat
	m.mesh = bm
	return m

