extends SceneTree
## Lays every polygon body down as a finished mesh, so that nobody's first entrance stops the
## game. Run before a build is exported (tools/pack does not know of it):
##   godot --headless -s res://slice/poly/bake.gd            makes slice/poly/cast/*.res
##   godot --headless -s res://slice/poly/bake.gd -- clear   takes them away again
## They are not kept in git: without them the game reads the .json files, as it does here.

const DIR := "res://slice/poly/cast/"


func _initialize() -> void:
	var n := 0
	var size := 0
	for f in DirAccess.get_files_at(DIR):
		if f.ends_with(".res"):
			DirAccess.remove_absolute(DIR + f)
	if not "clear" in OS.get_cmdline_user_args():
		for f in DirAccess.get_files_at(DIR):
			if not f.ends_with(".json"):
				continue
			var figure := PolyAngada.figure(f.trim_suffix(".json"))
			var body: MeshInstance3D = SliceActor._find(figure, "Skeleton3D").get_node("PolyBody")
			var d: Dictionary = PolyAngada._data(DIR + f)
			var few := {}
			for k in d:
				if not k in ["v", "f", "c", "g", "b", "w", "cloth"]:
					few[k] = d[k]
			body.mesh.set_meta("d", few)
			var to := DIR + f.trim_suffix(".json") + ".res"
			var err := ResourceSaver.save(body.mesh, to, ResourceSaver.FLAG_COMPRESS)
			if err != OK:
				push_error("bake: %s %s" % [f, error_string(err)])
			size += FileAccess.get_file_as_bytes(to).size()
			figure.free()
			n += 1
	print("baked ", n, " bodies, ", size / 1000000.0, " MB")
	quit()
