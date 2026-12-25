class_name SliceVanguard
extends SliceActor
## A rakshasa who only stands in the picture: the far side of a battle line.


static func make(kind: String) -> SliceVanguard:
	var v := SliceVanguard.new()
	v._build(SliceRakshasa.KINDS[SlicePlan.rakshasa(kind)])
	return v


func _build(look: Dictionary) -> void:
	if PolyGame.on and PolyDemon.can(look):
		PolyDemon.build(self, look)
		for side in [["R", look.right], ["L", look.left]]:
			if side[1] != "":
				PolyDemon.give(skel, side[1], side[0])
		play_clip(look.idle)
		return
	model = (load(SliceRakshasa.DIR + look.body + ".glb") as PackedScene).instantiate()
	add_child(model)
	skel = _find(model, "Skeleton3D")
	for m in _all(model, "MeshInstance3D"):
		meshes.append(m)
	SliceRakshasa.dress(meshes, look.body, look.tints[0])
	anim = AnimationPlayer.new()
	model.add_child(anim)
	anim.add_animation_library("", SliceRakshasa.clips(skel, look.body))
	for side in [["R", look.right], ["L", look.left]]:
		if side[1] != "":
			SliceRakshasa.give(skel, side[1], side[0], SliceRakshasa.grip(look))
	play_clip(look.idle)


func _process(dt: float) -> void:
	if action != "":
		action_left -= dt
		if action_left <= 0.0:
			action = ""
