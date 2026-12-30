extends SceneTree
## Turns slice/anim/manners.gd into clips, each on the body of the one it is for.
##   godot --headless -s res://tools/forge_manners.gd [-- hanuman,jambavan] [only=Idle,Walk]


func _init() -> void:
	PolyGame.on = true
	SliceManners.off = true
	var who: Array = SliceManners.all()
	for a in OS.get_cmdline_user_args():
		who = Array(a.split(",")) if a != "rakshasas" else who.filter(func(w): return w.begins_with("r_") or w in ["kumbhakarna", "ravana"])
	if OS.get_cmdline_user_args().is_empty():
		print("everybody: ", ",".join(PackedStringArray(who)))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SliceManners.DIR))
	for w in who:
		var v: SliceActor
		var foe: bool = w.begins_with("r_") or w in ["kumbhakarna", "ravana"]
		if foe: # a rakshasa: a body without a card of his own among the people
			v = SliceActor.new()
			root.add_child(v)
			PolyDemon.build(v, {"poly": SliceManners.body_of(w) if w.begins_with("r_") else w + "_empty", "ways": w, "tall": PolyDemon.MAN})
		else:
			v = SliceVanara.new()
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
		if foe: # weapon and arms stay out of the body
			forge.clear = SliceClear.new()
			forge.clear._m = SliceClear.measure(v.skel, SliceManners.body_of(w))
			var arms: Array = (load("res://slice/tests/brood_film.gd") as GDScript).get_script_constant_map().ARMS.get(w, ["", ""])
			if arms[0] != "":
				PolyDemon.give(v.skel, arms[0], "R")
				var held := forge.clear._held(v.skel, "R")
				if not held.is_empty():
					var size: float = (held[0] as Node3D).transform.basis.y.length()
					forge.weapon = [held[0], held[1] * size, held[2] * size]
		var lib := AnimationLibrary.new()
		var clips := SliceManners.of(w)
		forge.joints = SliceForge.JOINTS if SliceManners.life(w).get("joints", false) else {}
		if not foe: # (a rakshasa is measured all round by SliceClear)
			SliceTrunk.fit(v, clips)
			forge.trunk = SliceTrunk.trunk(v)
		var done := {}
		for n in clips:
			var c: Dictionary = clips[n]
			if done.has(c.at):
				lib.add_animation(n, done[c.at])
				continue
			var loop: float = c.get("loop", 0.0)
			forge.life = {} if c.has("pace") or c.has("hit") or c.get("still", false) else _fitting(SliceManners.life(w), loop)
			forge.fps = 30.0 if foe or c.has("hit") or c.has("pace") or c.has("beat") else 15.0
			var held_back := forge.weapon
			if n in ["Bow_Ride", "Bow_Loose"]: # the sword is away while he shoots
				forge.weapon = []
			forge.limit(n, w == "angada")
			var a := forge.make(c.at, loop, 0.14 if n in ["Boss_Slam", "Boss_Stuck"] else 0.06 if n in ["Boss_Hew", "Overhead_Slam", "Boss_Spent", "Fixing_Kneeling"] else 0.0, -1.0 if c.has("pace") or "Blow" in n else 0.28 if foe else 0.0)
			forge.weapon = held_back
			for t in a.get_track_count(): # the game makes the way of the hips longer for a taller body; ours is measured already
				if a.track_get_type(t) == Animation.TYPE_POSITION_3D:
					for k in a.track_get_key_count(t):
						a.track_set_key_value(t, k, (a.track_get_key_value(t, k) as Vector3) / v.skel.motion_scale)
			if c.has("hit") or c.has("pace"):
				a.optimize(0.002, 0.004, 3)
			else: # slow ones: a third of a degree is not seen, and the files stay small
				a.optimize(0.004, 0.012, 3)
			a.loop_mode = Animation.LOOP_LINEAR if loop > 0.0 else Animation.LOOP_NONE
			if c.has("pace"):
				a.set_meta("pace", c.pace)
			if c.has("hit"):
				a.set_meta("hit", c.hit)
			if c.has("bare"): # his stick lies on the ground meanwhile
				a.set_meta("bare", true)
			if c.has("prop"): # what he does it with (slice/vanara.gd)
				a.set_meta("prop", c.prop)
			if c.has("then"): # what he goes on with when this is over
				a.set_meta("then", c.then)
			done[c.at] = a
			lib.add_animation(n, a)
		print(w, ": ", lib.get_animation_list().size(), " clips, saved ", ResourceSaver.save(lib, SliceManners.DIR + w + ".res", ResourceSaver.FLAG_COMPRESS))
		if forge.clear:
			forge.clear.free()
		v.free()
	quit()


## Breath and sway must come round with a loop.
func _fitting(l: Dictionary, loop: float) -> Dictionary:
	var out := l.duplicate()
	if loop > 0.0 and not l.is_empty():
		for k in ["breath", "sway"]:
			out[k] = loop / maxf(1.0, roundf(loop / float(l[k])))
	return out
