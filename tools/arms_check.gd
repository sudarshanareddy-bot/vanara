extends SceneTree
## Can an arm do that? Every movement of Angada and of everybody else, elbow by elbow: folded too far, or
## held up like a broken wing (the elbow over the shoulder while the hand hangs below it).
##   godot --headless -s res://tools/arms_check.gd -- [who=hero,hanuman] [only=Bound_Run,Idle] [all]
## In a finished game: godot --headless --main-pack "First Feel 2.exe" -s <this file, whole path>
## Prints one line per fault and ends with "arms ok" or "arms: n faults" (exit 1). `all`: every movement, faulty or not.

var faults := 0
var show_all := false


func _look(who: String, sk: Skeleton3D, ap: AnimationPlayer, clips: Array) -> void:
	for c: String in clips:
		var long: float = ap.get_animation(c).length
		var steps := clampi(int(long * 30), 4, 90)
		var gait := c in SliceForge.GOING
		var most := [0.0, -90.0]
		var bad := 0.0
		ap.play(c)
		for i in steps:
			ap.seek(long * i / steps, true)
			ap.advance(0.0)
			var worst := SliceArms.now(sk, gait)
			for k in 2:
				most[k] = maxf(most[k], worst[k])
			if SliceArms.over(worst, gait):
				bad += long / steps
		var wrong: bool = bad >= SliceArms.LONG
		if wrong:
			faults += 1
		if wrong or show_all:
			print("%s %s %s: elbow folded %d, over the shoulder %d (%.2f s wrong)" % ["FAULT" if wrong else "ok   ", who, c, most[0], most[1], bad])


func _initialize() -> void:
	await process_frame
	PolyGame.on = true
	var who := ["hero"] + SliceManners.all()
	var only := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("who="):
			who = Array(a.substr(4).split(","))
		if a.begins_with("only="):
			only = Array(a.substr(5).split(","))
		show_all = show_all or a == "all"
	for w: String in who:
		var body: Node
		if w == "hero":
			body = PolyAngada.figure("angada")
			root.add_child(body)
		elif w.begins_with("r_") or w in ["kumbhakarna", "ravana"]:
			body = SliceActor.new()
			root.add_child(body)
			PolyDemon.build(body, {"poly": SliceManners.body_of(w) if w.begins_with("r_") else w + "_empty", "ways": w, "tall": PolyDemon.MAN})
		else:
			body = SliceVanara.new()
			body.set_meta("who", w)
			root.add_child(body)
			body.setup(w if SliceVanara.LOOKS.has(w) else "runner")
		body.process_mode = Node.PROCESS_MODE_DISABLED
		var sk: Skeleton3D = SliceActor._find(body, "Skeleton3D")
		var ap: AnimationPlayer = SliceActor._find(body, "AnimationPlayer")
		var clips: Array = Array(ap.get_animation_list())
		if w != "hero": # only what was made for him; the common ones are looked at once, on Angada
			var own: AnimationLibrary = load(SliceManners.DIR + w + ".res")
			clips = clips.filter(func(c): return own.has_animation(c))
		_look(w, sk, ap, clips.filter(func(c): return only.is_empty() or c in only))
		body.free()
	print("arms ok" if faults == 0 else "arms: %d faults" % faults)
	quit(1 if faults else 0)
