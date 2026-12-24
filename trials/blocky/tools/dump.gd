extends SceneTree
func _init():
	var m = load("res://slice/assets/anim/UAL1.glb").instantiate()
	root.add_child(m)
	var s: Skeleton3D = m.find_children("*","Skeleton3D",true,false)[0]
	print(m.get_path_to(s), s.transform, s.get_parent().transform)
	for i in s.get_bone_count():
		var g = s.get_bone_global_rest(i)
		if not "f_" in s.get_bone_name(i): print(i," ",s.get_bone_name(i)," ",g.origin.snapped(Vector3.ONE*.001)," y",g.basis.y.snapped(Vector3.ONE*.01)," p",s.get_bone_parent(i))
	AnimLib.prepare(m)
	print(AnimLib.library.get_animation_list())
	quit()
