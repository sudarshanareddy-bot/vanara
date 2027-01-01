extends SceneTree
## Third step of the crowd's bodies: what thin.py wrote becomes slice/assets/host/<who>.res, a mesh for near by; its "lods"
## are the lighter ones, "bones" the picture of all his poses (one line a moment), "moves" where each movement begins and how long it is.


func _initialize() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute("res://slice/assets/host")
	for file in DirAccess.get_files_at("/tmp/host"):
		if not file.ends_with("_thin.json"):
			continue
		var who := file.trim_suffix("_thin.json")
		var h: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("/tmp/host/" + file))
		var f := FileAccess.open("/tmp/host/%s_thin.bin" % who, FileAccess.READ)
		var made: Array[ArrayMesh] = []
		for n in h.sizes:
			n = int(n)
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_HALF)
			var v := f.get_buffer(n * 12).to_float32_array()
			var nn := f.get_buffer(n * 12).to_float32_array()
			var c := f.get_buffer(n * 12).to_float32_array()
			var b := f.get_buffer(n * 16).to_float32_array()
			for i in n:
				st.set_normal(-Vector3(nn[i * 3], nn[i * 3 + 1], nn[i * 3 + 2]))
				st.set_color(Color(c[i * 3], c[i * 3 + 1], c[i * 3 + 2]))
				st.set_custom(0, Color(b[i * 4], b[i * 4 + 1], b[i * 4 + 2], b[i * 4 + 3]))
				st.add_vertex(Vector3(v[i * 3], v[i * 3 + 1], v[i * 3 + 2]))
			st.index()
			made.append(st.commit())
		var rows := int(h.rows)
		var wide := int(h.bones) * 3
		var img := Image.create_from_data(wide, rows, false, Image.FORMAT_RGBAF, f.get_buffer(wide * rows * 16))
		img.convert(Image.FORMAT_RGBAH)
		var m := made[0]
		m.set_meta("lods", made.slice(1))
		m.set_meta("gait", h.gait)
		m.set_meta("bones", ImageTexture.create_from_image(img))
		var moves := {}
		for k in h.moves:
			if h.moves[k][1] > 0 and not (k == "cheer" and who.begins_with("r_")):
				moves[k] = Vector2(h.moves[k][0], h.moves[k][1])
		m.set_meta("moves", moves)
		ResourceSaver.save(m, "res://slice/assets/host/%s.res" % who, ResourceSaver.FLAG_COMPRESS)
		print(who, " ", m.surface_get_array_len(0), " ", made[1].surface_get_array_len(0), " ", made[2].surface_get_array_len(0), " ", made[3].surface_get_array_len(0))
	quit()
