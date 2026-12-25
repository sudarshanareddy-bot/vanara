extends SceneTree
## Says in plain words whether a new model will work, before anybody plays with it:
##   godot --headless --import
##   godot --headless -s res://slice/characters/check.gd -- hanuman

const NEEDED := ["DEF-hips", "DEF-spine.001", "DEF-spine.002", "DEF-spine.003", "DEF-neck", "DEF-head", "DEF-shoulder.L", "DEF-upper_arm.L", "DEF-forearm.L", "DEF-hand.L", "DEF-shoulder.R", "DEF-upper_arm.R", "DEF-forearm.R", "DEF-hand.R",
	"DEF-thigh.L", "DEF-shin.L", "DEF-foot.L", "DEF-toe.L", "DEF-thigh.R", "DEF-shin.R", "DEF-foot.R", "DEF-toe.R"]


func _initialize() -> void:
	for who in OS.get_cmdline_user_args():
		_check(who)
	quit()


func _check(who: String) -> void:
	print("\n", who)
	var bad := 0
	if SliceCharacters.card(who).is_empty():
		print("  WRONG  nobody is called that: there is no slice/characters/%s.json" % who)
		return
	if not SliceCharacters.has_model(who):
		print("  WRONG  slice/characters/%s.glb is not there, or was not imported yet (godot --headless --import)" % who)
		return
	var scene := (load(SliceCharacters.DIR + who + ".glb") as PackedScene).instantiate()
	var sk: Skeleton3D = SliceActor._find(scene, "Skeleton3D")
	if sk == null:
		print("  WRONG  the model has no bones")
		scene.free()
		return
	var have := SliceCharacters.known(sk)
	for n in NEEDED:
		if not have.has(n):
			print("  WRONG  no bone found for ", n)
			bad += 1
	var fingers := have.keys().filter(func(n: String) -> bool: return n.contains("DEF-f_") or n.contains("thumb")).size()
	print("  fingers: %d of 30 joints%s" % [fingers, "" if fingers == 30 else ". Those missing stay stiff"])
	print("  tail: ", "yes" if have.has("tail.01") else "no", "    swinging cloth: ", "yes" if have.has("cloth_f.01") else "no")
	var tris := 0
	var loose := 0
	for m: MeshInstance3D in SliceActor._all(scene, "MeshInstance3D"):
		if m.skin == null:
			loose += 1
		for s in m.mesh.get_surface_count():
			var a := m.mesh.surface_get_arrays(s)
			tris += (a[Mesh.ARRAY_INDEX].size() if a[Mesh.ARRAY_INDEX] else a[Mesh.ARRAY_VERTEX].size()) / 3
	print("  triangles: ", tris, "" if tris < 60000 else ". Heavy: 60000 is plenty for one, 25000 for those who come in groups")
	if loose:
		print("  %d loose parts without bones: each goes with the bone it hangs on, else with the head" % loose)
	scene.free()
	print("  ", "This will work. Now look at him: docs/CHARACTERS.md, step 4" if bad == 0 else "%d things to mend first" % bad)
