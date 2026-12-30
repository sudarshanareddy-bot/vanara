extends SceneTree
## Looks for what a player would see as wrong in people's own movements: feet in the ground or in the air while they
## stand, feet that slide in a gesture, hands inside the body. Prints one line per clip with a fault.
##   godot --headless -s res://tools/pose_check.gd -- chapala,laghu [all]      without names: everybody in slice/anim/people
## all: also what is made for the ground (sitting, kneeling), where feet may leave it.

const LOW := ["Sit", "Bench", "Knee", "Feet", "Hug_Low", "Wounded", "Bear", "Lift", "Crouch", "Borne"]


func _init() -> void:
	_run()


func _run() -> void:
	await process_frame
	PolyGame.on = true
	var args := OS.get_cmdline_user_args()
	var everything := "all" in args
	var who: Array = SliceManners.all()
	for a in args:
		if a != "all":
			who = Array(a.split(","))
	var faults := 0
	for w in who:
		if not ResourceLoader.exists(SliceManners.DIR + w + ".res"):
			continue
		var v := SliceVanara.new()
		v.set_meta("who", w)
		root.add_child(v)
		v.setup(w if SliceVanara.LOOKS.has(w) else "runner")
		v.set_process(false)
		var top := 0.0 # to see that the clips really move him
		var big := v.model.scale.y
		var trunk := SliceTrunk.trunk(v)
		var lib: AnimationLibrary = load(SliceManners.DIR + w + ".res")
		for n in lib.get_animation_list():
			var a := lib.get_animation(n)
			var low: bool = LOW.any(func(l): return n.begins_with(l)) or a.get_meta("then", "") != "" and LOW.any(func(l): return String(a.get_meta("then")).begins_with(l))
			if low and not everything:
				continue
			var walks: bool = a.has_meta("pace")
			var under := 0.0
			var over := 0.0
			var slid := 0.0
			var inside := 0.0
			var when := 0.0
			var first := {}
			v.anim.play(n, 0.0, 0.0)
			var steps := int(a.length * 10.0)
			for i in steps + 1:
				v.anim.seek(minf(i / 10.0, a.length), true)
				var lowest := 9.0
				for s in ["L", "R"]:
					var bone := v.skel.find_bone("DEF-toe." + s)
					var p := v.skel.get_bone_global_pose(bone).origin
					top = maxf(top, absf(v.skel.get_bone_global_pose(v.skel.find_bone("DEF-hand.R")).origin.y - v.skel.get_bone_global_rest(v.skel.find_bone("DEF-hand.R")).origin.y))
					var up := p.y - v.skel.get_bone_global_rest(bone).origin.y
					lowest = minf(lowest, up)
					under = minf(under, up)
					if not first.has(s):
						first[s] = p
					if up < 0.02:
						slid = maxf(slid, Vector2(p.x - first[s].x, p.z - first[s].z).length())
					else: # lifted: he sets it down elsewhere
						first.erase(s)
					var d := SliceTrunk.depth(v, trunk, s)
					if d > inside:
						inside = d
						when = i / 10.0
				over = maxf(over, lowest)
			var says := []
			if under < -0.02:
				says.append("foot %d cm in the ground" % roundi(-under * 100.0 * big))
			if over > 0.03 and not walks and not a.has_meta("air") and not "Blow" in n and not "Cheer" in n:
				says.append("both feet %d cm in the air" % roundi(over * 100.0 * big))
			if slid > 0.04 and not walks and not "Blow" in n and not n.ends_with("_Down") and not n.ends_with("_Up"):
				says.append("foot slides %d cm" % roundi(slid * 100.0 * big))
			if inside > 0.0:
				says.append("hand %d cm in the body at %.1f s" % [roundi(inside * 100.0 * big), when])
			if not says.is_empty():
				faults += 1
				print("%s %s: %s" % [w, n, ", ".join(says)])
		if top < 0.1:
			print("NOT MOVED ", w)
		v.free()
	print("FAULTS ", faults)
	quit()
