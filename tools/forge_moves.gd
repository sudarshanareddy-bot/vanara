extends SceneTree
## Turns the moments in slice/anim/blows.gd into clips for the rig everyone shares.
##   godot --headless -s res://tools/forge_moves.gd


func _init() -> void:
	var base: Node = (load("res://slice/assets/anim/UAL1.glb") as PackedScene).instantiate()
	var sk: Skeleton3D = base.find_children("*", "Skeleton3D", true, false)[0]
	var ap: AnimationPlayer = base.find_children("*", "AnimationPlayer", true, false)[0]
	var forge := SliceForge.new()
	forge.setup(sk, str(ap.get_node(ap.root_node).get_path_to(sk)), ap.get_animation("Sword_Idle"))
	var lib := AnimationLibrary.new()
	for n in SliceBlows.CLIPS:
		forge.limit(n, true)
		var a := forge.make(SliceBlows.CLIPS[n].at, SliceBlows.CLIPS[n].get("loop", 0.0))
		a.optimize(0.002, 0.004, 3)
		lib.add_animation(n, a)
	base.free()
	print(lib.get_animation_list().size(), " clips, saved ", ResourceSaver.save(lib, "res://slice/assets/anim/forged.res", ResourceSaver.FLAG_COMPRESS))
	quit()
