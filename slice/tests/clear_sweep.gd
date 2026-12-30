extends "res://slice/tests/strike_row.gd"
## Everybody in the gallery strikes with every blow there is, once without and once with SliceClear: how deep
## do arms and weapon lie in the body? No pictures.
##   godot --headless --fixed-fps 30 res://slice/tests/clear_sweep.tscn -- --blocky old-world [part=0/3] [only=r_brute]

const BLOWS := ["Overhead_Slam", "Boss_Cleave", "Boss_Hew", "Boss_Back", "Boss_Lunge", "Boss_Rise", "Boss_Slam", "Boss_Throw", "Two_Hand_Swing", "Sword_Regular_C", "Spell_Simple_Shoot", "Zombie_Scratch", "Melee_Hook", "Spear_Thrust"]

var joints := []


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	PolyGame.on = true
	var part: PackedStringArray = o.get("part", "0/1").split("/")
	var i := -1
	var sum := [0, 0, 0]
	var spent := 0
	var steps := 0
	for row in SlicePlaygroundGallery.ROWS:
		for q in row[2]:
			var armed: bool = q.size() > 2 and q[2] != ""
			if o.has("only") and q[0] != o.only or q[0] in ["angada", "kumbhakarna"] or not (armed or String(q[0]).begins_with("r_")):
				continue
			i += 1
			if i % int(part[1]) != int(part[0]):
				continue
			var tall: float = q[4] if q.size() > 4 else 1.86
			var f := _make(PackedStringArray([q[0], q[2] if q.size() > 2 else "", ""]), tall)
			await get_tree().process_frame
			var anim := f.get_meta("anim") as AnimationPlayer
			var c := (f.get_meta("skel") as Skeleton3D).get_node("Clear") as SliceClear
			c.set_meta("check", true)
			(f.get_meta("skel") as Skeleton3D).skeleton_updated.connect(func() -> void:
				var sk: Skeleton3D = f.get_meta("skel")
				joints = ["DEF-forearm.L", "DEF-hand.L", "DEF-forearm.R", "DEF-hand.R"].map(func(b: String) -> Vector3: return sk.get_bone_global_pose(sk.find_bone(b)).origin))
			for clip in BLOWS:
				if not anim.has_animation(clip):
					continue
				var deep := []
				for way in [true, false]:
					SliceClear.off = way
					anim.stop()
					anim.play(clip)
					var most := [0.0, 0.0, 0.0, 0.0]
					var t := 0.0
					var last := []
					var jump := 0.0
					while t < anim.get_animation(clip).length - 0.04:
						anim.advance(0.033)
						t += 0.033
						await get_tree().process_frame
						if t > 0.2: # the greatest change of speed from one picture to the next: a twitch
							last.append(joints)
							joints = []
							if last.size() > 2:
								for k in last[-1].size():
									jump = maxf(jump, (last[-1][k] - 2.0 * last[-2][k] + last[-3][k]).length())
						for k in 2:
							var d: float = [c.worst.arm, c.worst.shaft][k] * tall / 1.86
							if d > most[k]:
								most[k] = d
								most[k + 2] = t
					most.append(jump)
					deep.append(most)
				sum[0] += 1
				var was: float = maxf(deep[0][0], deep[0][1])
				var now: float = maxf(deep[1][0], deep[1][1])
				sum[1] += int(was > 0.06)
				sum[2] += int(now > 0.06)
				if deep[1][4] > deep[0][4] + 0.12:
					print("twitch %-14s %-18s %.2f (was %.2f)" % [q[0], clip, deep[1][4], deep[0][4]])
				if now > 0.06:
					print("still %-14s %-18s arm %2.0f (was %2.0f) at %.2f, weapon %2.0f (was %2.0f) at %.2f" % [q[0], clip, deep[1][0] * 100, deep[0][0] * 100, deep[1][2], deep[1][1] * 100, deep[0][1] * 100, deep[1][3]])
			f.queue_free()
	print("sweep: %.2f ms for one of them in one picture" % (SliceClear.spent[0] / 1000.0 / maxi(1, SliceClear.spent[1])))
	print("sweep: %d blows, deeper than 6 cm before: %d, now: %d" % sum)
	get_tree().quit()
