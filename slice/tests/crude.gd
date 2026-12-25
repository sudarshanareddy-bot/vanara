extends Node
## Finds every model that shows a cruder mesh of itself while the player stands
## near it: each is drawn as the game draws it and once with its finest mesh,
## from where the game's camera stands, in the size of a player's screen.
##   xvfb-run godot --rendering-driver vulkan -- --slice-crude [only=doorway,nandi] [in=build,story] [keep=0.02]
## With "above" it draws each from four sides, as the player looks down on it: shots/crude/above_<dir>_<n>.jpg.
## Prints how much of its picture differs; those over `keep` are saved to shots/crude.

const IN := ["build"]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots/crude")
	get_window().size = Vector2i(1920, 1080)
	var only := PackedStringArray()
	var dirs := PackedStringArray(IN)
	var keep := 0.02
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			only = a.substr(5).split(",")
		elif a.begins_with("in="):
			dirs = a.substr(3).split(",")
		elif a.begins_with("keep="):
			keep = float(a.substr(5))
	get_parent().hud.visible = false
	get_parent().menu.visible = false
	get_parent().process_mode = Node.PROCESS_MODE_DISABLED
	process_mode = Node.PROCESS_MODE_ALWAYS
	var world := SubViewport.new()
	world.size = Vector2i(1920, 1080)
	world.own_world_3d = true
	world.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(world)
	get_viewport().disable_3d = true
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	world.add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.2, 0.35, 0.2)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.5, 0.5, 0.55)
	world.add_child(env)
	var cam := Camera3D.new()
	cam.fov = 40.0
	world.add_child(cam)
	var low := deg_to_rad(SliceLevel.CAM_PITCH)
	var from := Vector3(-sin(PI / 4) * cos(low), sin(low), -cos(PI / 4) * cos(low)) * SliceLevel.CAM_DIST
	var had := {}
	var above: Array[Image] = []
	for d in dirs:
		for f in DirAccess.get_files_at("res://slice/assets/" + d):
			f = f.trim_suffix(".remap").trim_suffix(".import")
			if not f.get_extension() in ["glb", "gltf"] or not only.is_empty() and not f.get_basename() in only:
				continue
			if had.has(d + f):
				continue
			had[d + f] = true
			var n := (load("res://slice/assets/%s/%s" % [d, f]) as PackedScene).instantiate() as Node3D
			world.add_child(n)
			if d == "build": # in the stone it wears in the game
				SliceBuildings.new()._dress(get_parent().level, n, f.get_basename())
			var all := n.find_children("*", "MeshInstance3D", true, false)
			var box := AABB()
			for m: MeshInstance3D in all:
				var b: AABB = m.global_transform * m.get_aabb()
				box = b if box.size == Vector3.ZERO else box.merge(b)
			var at := Vector3(box.get_center().x, box.position.y, box.get_center().z) + (from * Vector3(1, 0, 1)).normalized() * box.size.length() * 0.25
			cam.position = at + from
			cam.look_at(at + Vector3(0, 1.0, 0))
			if "above" in OS.get_cmdline_user_args():
				var far := maxf(1.0, box.size.length() / 5.0)
				var mid := box.get_center()
				for turn in 4:
					cam.position = mid + from.rotated(Vector3.UP, turn * PI / 2 + 0.4) * far * 0.62
					cam.look_at(mid)
					for i in 2:
						await RenderingServer.frame_post_draw
					var im := world.get_texture().get_image()
					im.convert(Image.FORMAT_RGB8)
					im = im.get_region(Rect2i(420, 0, 1080, 1080))
					im.resize(360, 360, Image.INTERPOLATE_LANCZOS)
					above.append(im)
				print("crude ", above.size() / 4 - 1, " ", d, "/", f.get_basename())
				n.queue_free()
				continue
			var two: Array[Image] = []
			for bias in [1.0, 1000.0]:
				for m: MeshInstance3D in all:
					m.lod_bias = bias
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				two.append(world.get_texture().get_image())
			var off := 0
			var on := 0
			for y in range(0, 1080, 6):
				for x in range(0, 1920, 6):
					var p := two[0].get_pixel(x, y)
					var q := two[1].get_pixel(x, y)
					if q != two[1].get_pixel(0, 0) or p != two[0].get_pixel(0, 0):
						on += 1
						if absf(p.get_luminance() - q.get_luminance()) > 0.07:
							off += 1
			var share := off / maxf(on, 1.0)
			print("crude %.3f  %s/%s" % [share, d, f.get_basename()])
			if share > keep:
				var s := Image.create(1920, 540, false, Image.FORMAT_RGB8)
				for i in 2:
					two[i].convert(Image.FORMAT_RGB8)
					two[i].resize(960, 540)
					s.blit_rect(two[i], Rect2i(0, 0, 960, 540), Vector2i(960 * i, 0))
				s.save_jpg("res://shots/crude/%s_%s.jpg" % [d, f.get_basename()], 0.88)
			n.queue_free()
			await get_tree().process_frame
	for page in ceili(above.size() / 24.0): # four pictures a piece, six pieces a page
		var s := Image.create(360 * 8, 360 * 3, false, Image.FORMAT_RGB8)
		for i in mini(24, above.size() - page * 24):
			s.blit_rect(above[page * 24 + i], Rect2i(0, 0, 360, 360), Vector2i(i % 8, i / 8) * 360)
		s.save_jpg("res://shots/crude/above_%s_%d.jpg" % [dirs[0].replace("/", "_"), page], 0.88)
	get_tree().quit()
