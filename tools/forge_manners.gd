extends SceneTree
## Turns slice/anim/manners.gd into clips, each on the body of the one it is for.
##   godot --headless -s res://tools/forge_manners.gd [-- hanuman,jambavan] [only=Idle,Walk]


func _init() -> void:
	PolyGame.on = true
	SliceManners.off = true
	var who: Array = SliceManners.all()
	for a in OS.get_cmdline_user_args():
		who = Array(a.split(","))
	if OS.get_cmdline_user_args().is_empty():
		print("everybody: ", ",".join(PackedStringArray(who)))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SliceManners.DIR))
	for w in who:
		var v := SliceVanara.new()
		v.set_meta("who", w)
		root.add_child(v)
		v.setup(w if SliceVanara.LOOKS.has(w) else "runner")
		var fists: Animation = v.anim.get_animation("Sword_Idle")
		var hips := ""
		for t in fists.get_track_count():
			if fists.track_get_type(t) == Animation.TYPE_POSITION_3D:
				hips = str(fists.track_get_path(t)).get_slice(":", 0)
		var forge := SliceForge.new()
		forge.setup(v.skel, hips, fists)
		forge.measure()
		forge.fps = 30.0
		var lib := AnimationLibrary.new()
		var clips := SliceManners.of(w)
		var done := {}
		for n in clips:
			var c: Dictionary = clips[n]
			if done.has(c.at):
				lib.add_animation(n, done[c.at])
				continue
			var loop: float = c.get("loop", 0.0)
			forge.life = {} if c.has("pace") or c.has("hit") or c.get("still", false) else _fitting(SliceManners.life(w), loop)
			var a := forge.make(c.at, loop)
			for t in a.get_track_count(): # the game makes the way of the hips longer for a taller body; ours is measured already
				if a.track_get_type(t) == Animation.TYPE_POSITION_3D:
					for k in a.track_get_key_count(t):
						a.track_set_key_value(t, k, (a.track_get_key_value(t, k) as Vector3) / v.skel.motion_scale)
			a.optimize(0.002, 0.004, 3)
			a.loop_mode = Animation.LOOP_LINEAR if loop > 0.0 else Animation.LOOP_NONE
			if c.has("pace"):
				a.set_meta("pace", c.pace)
			if c.has("then"): # what he goes on with when this is over
				a.set_meta("then", c.then)
			done[c.at] = a
			lib.add_animation(n, a)
		print(w, ": ", lib.get_animation_list().size(), " clips, saved ", ResourceSaver.save(lib, SliceManners.DIR + w + ".res", ResourceSaver.FLAG_COMPRESS))
		v.free()
	quit()


## Breath and sway must come round with a loop.
func _fitting(l: Dictionary, loop: float) -> Dictionary:
	var out := l.duplicate()
	if loop > 0.0:
		for k in ["breath", "sway"]:
			out[k] = loop / maxf(1.0, roundf(loop / float(l[k])))
	return out
