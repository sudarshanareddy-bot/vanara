extends SceneTree
## Can an arm do that? Every movement of Angada and of everybody else, elbow by elbow: folded too far, or
## held up like a broken wing (the elbow over the shoulder while the hand hangs below it).
##   godot --headless -s res://tools/arms_check.gd -- [who=hero,hanuman] [only=Bound_Run,Idle] [all]
## Prints one line per fault and ends with "arms ok" or "arms: n faults" (exit 1). `all`: every movement, faulty or not.

const FOLD := 146.0 ## degrees an elbow bends at most
const WING := 25.0 ## degrees the upper arm may stand over the chest's level while the hand is lower than the elbow and the shoulder
const LONG := 0.09 ## seconds: shorter than this nobody sees it
const GAITS := ["Bound_Run", "Jog_Fwd", "Walk", "Walk_Formal", "Sprint", "Crouch_Fwd", "Polearm_Run", "Wade", "Arms_Run", "Arms_Walk", "Side_L", "Side_R"]
const GAIT_WING := 0.0 ## who walks or runs carries his elbows below his shoulders, however far he leans
const GAIT_FOLD := 128.0

var faults := 0
var show_all := false


func _arm(sk: Skeleton3D, s: String, gait: bool) -> Array:
	var up := sk.get_bone_global_pose(sk.find_bone("DEF-upper_arm." + s)).origin
	var low := sk.get_bone_global_pose(sk.find_bone("DEF-forearm." + s)).origin
	var hand := sk.get_bone_global_pose(sk.find_bone("DEF-hand." + s)).origin
	var y := sk.get_bone_global_pose(sk.find_bone("DEF-spine.003")).basis.y.normalized() if not gait else Vector3.UP
	var a := (low - up).normalized()
	var wing := rad_to_deg(asin(clampf(a.dot(y), -1, 1))) if (hand - low).dot(y) < 0.0 and (hand - up).dot(y) < -0.04 else -90.0
	return [rad_to_deg(a.angle_to(hand - low)), wing]


func _look(who: String, sk: Skeleton3D, ap: AnimationPlayer, clips: Array) -> void:
	for c: String in clips:
		var long: float = ap.get_animation(c).length
		var steps := clampi(int(long * 30), 4, 90)
		var gait := c in GAITS
		var most := [0.0, -90.0]
		var bad := [0.0, 0.0]
		ap.play(c)
		for i in steps:
			ap.seek(long * i / steps, true)
			ap.advance(0.0)
			var worst := [0.0, -90.0]
			for s in ["L", "R"]:
				var v := _arm(sk, s, gait)
				worst = [maxf(worst[0], v[0]), maxf(worst[1], v[1])]
			for k in 2:
				most[k] = maxf(most[k], worst[k])
				if worst[k] > ([GAIT_FOLD, GAIT_WING] if gait else [FOLD, WING])[k]:
					bad[k] += long / steps
		var wrong: bool = bad[0] >= LONG or bad[1] >= LONG
		if wrong:
			faults += 1
		if wrong or show_all:
			print("%s %s %s: elbow folded %d (%.2f s too far), elbow over shoulder %d (%.2f s)" % ["FAULT" if wrong else "ok   ", who, c, most[0], bad[0], most[1], bad[1]])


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
