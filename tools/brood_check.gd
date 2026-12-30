extends SceneTree
## Measures every movement of the rakshasas (slice/anim/people/r_*.gd) on their own bodies: feet through the
## ground or off it, a weapon in the ground or in his own body, a forearm in his chest, a joint that jumps, a foot that slides.
##   godot --headless -s res://tools/brood_check.gd [-- r_warrior,r_scout]      one line per fault; metres
## Blows are looser: there slice/clear.gd moves arm and weapon out while he plays.


func _init() -> void:
	await process_frame # before that no clip moves anybody
	PolyGame.on = true
	var arms: Dictionary = (load("res://slice/tests/brood_film.gd") as GDScript).get_script_constant_map().ARMS
	var who: Array = SliceManners.all().filter(func(w): return w.begins_with("r_") or w in ["kumbhakarna", "ravana"])
	var live := false ## as the game shows it, after slice/clear.gd
	for a in OS.get_cmdline_user_args():
		if a == "live":
			live = true
		else:
			who = Array(a.split(","))
	var faults := 0
	for w in who:
		var a := SliceActor.new()
		root.add_child(a)
		PolyDemon.build(a, {"poly": SliceManners.body_of(w) if w.begins_with("r_") else w + "_empty", "ways": w, "tall": PolyDemon.MAN})
		for i in 2:
			if arms.get(w, ["", ""])[i] != "":
				PolyDemon.give(a.skel, arms[w][i], ["R", "L"][i])
		var sk := a.skel
		var c := SliceClear.new()
		c._much = 1.0
		c._m = SliceClear.measure(sk, SliceManners.body_of(w))
		var own: AnimationLibrary = load(SliceManners.DIR + w + ".res")
		var sole := {}
		for b in ["DEF-toe.L", "DEF-toe.R"]:
			sole[b] = sk.get_bone_global_rest(sk.find_bone(b)).origin.y
		var names := Array(own.get_animation_list())
		if c._m.has("row"): # his heads are in the way of the common blows too
			names += Array(a.anim.get_animation_list()).filter(func(x: String) -> bool: return x.begins_with("Boss_") and not x in names)
		for n: String in names:
			if n.begins_with("Own_Fall"):
				continue
			var an := a.anim.get_animation(n)
			var rest: bool = SliceClear.REST.any(func(r: String) -> bool: return n.begins_with(r)) or n in ["Own_Ready", "Dizzy", "Fixing_Kneeling"]
			var bad := {}
			var say := func(what: String, much: float, t: float) -> void:
				if much > (bad.get(what, [0.0, 0.0]) as Array)[0]:
					bad[what] = [much, t]
			a.anim.play(n)
			var was := {}
			var set_down := {} ## where a foot came to the ground
			var t := 0.0
			while t < an.length:
				a.anim.seek(t, true)
				c._rings.clear()
				for q: Dictionary in c._m.rings:
					var now := sk.get_bone_global_pose(sk.find_bone(q.bone)) * (q.rest as Transform3D)
					q.now = now
					q.inv = now.affine_inverse()
					c._rings.append(q)
				c._see_row(sk)
				if live and not SliceClear.REST.any(func(r: String) -> bool: return n.begins_with(r)): # what the game does about it (slice/clear.gd)
					var r := c._held(sk, "R")
					c._arm(sk, "R", c._m.arm.get("R", 0.05), 0.0334)
					if not r.is_empty():
						c._shaft(sk, "R", r, 0.0334)
						c._arm(sk, "R", c._m.arm.get("R", 0.05), 0.0334, false)
					c._arm(sk, "L", c._m.arm.get("L", 0.05), 0.0334)
				var low := INF
				for b in sole:
					var at_ := sk.get_bone_global_pose(sk.find_bone(b)).origin
					if at_.y - float(sole[b]) > 0.02:
						set_down.erase(b)
					elif not set_down.has(b):
						set_down[b] = at_
					elif not an.has_meta("pace") and Vector2(at_.x - set_down[b].x, at_.z - set_down[b].z).length() > 0.12:
						say.call("foot slides", Vector2(at_.x - set_down[b].x, at_.z - set_down[b].z).length(), t)
					var h := sk.get_bone_global_pose(sk.find_bone(b)).origin.y - float(sole[b])
					low = minf(low, h)
					if h < -0.03:
						say.call("toe in the ground", -h, t)
				if low > 0.05 and not n in ["Jog_Fwd", "Sprint", "Boss_Lunge", "Notice"]:
					say.call("both feet off the ground", low, t)
				for s in ["R", "L"]:
					if c._m.has("row"): # what still lies among the heads themselves
						var e0 := sk.get_bone_global_pose(sk.find_bone("DEF-forearm." + s)).origin
						var h0 := sk.get_bone_global_pose(sk.find_bone("DEF-hand." + s)).origin
						for k in [0.2, 0.6, 1.0, 1.3]:
							var l: Vector3 = c._wall_inv * e0.lerp(h0, k)
							if (c._m.row.box as AABB).has_point(l):
								say.call("arm " + s + " among his heads", minf(c._m.row.box.end.z - l.z, l.y - c._m.row.box.position.y), t)
					var held := c._held(sk, s)
					if not held.is_empty():
						var x := sk.get_bone_global_pose(sk.find_bone("DEF-hand." + s)) * (held[0] as Node3D).transform
						var y := x.basis.y.normalized()
						for i in 13:
							var at := lerpf(held[1], held[2], i / 12.0) * x.basis.y.length()
							var p := x.origin + y * at
							if p.y < -(0.2 if n in ["Boss_Slam", "Boss_Stuck"] else 0.1 if n in ["Boss_Hew", "Overhead_Slam", "Boss_Spent", "Fixing_Kneeling"] else 0.05):
								say.call("weapon in the ground", -p.y, t)
							if absf(at) > 0.15:
								var into := c._out(p, 0.02, true).length()
								if into > (0.04 if rest else 0.14):
									say.call("weapon in his body", into, t)
					var e := sk.get_bone_global_pose(sk.find_bone("DEF-forearm." + s)).origin
					var h := sk.get_bone_global_pose(sk.find_bone("DEF-hand." + s)).origin
					for k in [0.4, 0.8]:
						var into := c._out(e.lerp(h, k), float(c._m.arm.get(s, 0.05)) * 0.6, false).length()
						if into > (0.05 if rest else 0.13):
							say.call("arm " + s + " in his body", into, t)
				for b in ["DEF-hand.R", "DEF-hand.L", "DEF-foot.L", "DEF-foot.R", "DEF-head", "DEF-hips"]: # a jump: more than 28 m/s
					var p := sk.get_bone_global_pose(sk.find_bone(b)).origin
					if was.has(b) and (p - (was[b] as Vector3)).length() / 0.0334 > (16.0 if rest else 28.0):
						say.call(b + " jumps", (p - (was[b] as Vector3)).length(), t)
					was[b] = p
				t += 0.0334
			for f in bad:
				faults += 1
				print("%s %s: %s %.2f at %.2f" % [w, n, f, bad[f][0], bad[f][1]])
		a.free()
		c.free()
	print("BROOD CHECK: ", faults, " faults")
	quit()
