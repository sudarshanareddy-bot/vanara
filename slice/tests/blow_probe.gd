extends RefCounted
## Where the weapon really is while each blow is under way: does the hit fall when
## the weapon goes through the place in front of him, and does it move then?
##   godot --headless --fixed-fps 60 -- --blocky old-world --slice-tests part=blows


func run(tests: Node, lv: SliceLevel) -> void:
	var h := lv.hero
	var bone := (h.arsenal.hand as BoneAttachment3D).bone_idx if h.arsenal.hand is BoneAttachment3D else h.arsenal.sk.find_bone("DEF-hand.R")
	for w in SliceMoves.KIT:
		var kit: Dictionary = SliceMoves.KIT[w]
		if w in ["bow", "sling"]:
			continue
		h.arsenal.draw(w)
		h.anim.play("RESET" if h.anim.has_animation("RESET") else SliceMoves.M.g1.clip)
		await tests.get_tree().process_frame
		await tests.get_tree().process_frame
		var from_bone: Vector3 = (h.arsenal.hand as Node3D).global_transform.affine_inverse() * h.arsenal.tip()
		var ids: Array = kit.light + [kit.heavy] + kit.after + [kit.get("dash", kit.heavy)]
		var seen := {}
		for id in ids:
			if seen.has(id):
				continue
			seen[id] = true
			var mv: Dictionary = SliceMoves.M[id]
			h.anim.play(mv.clip)
			var rows := []
			var t: float = mv.from
			while t <= minf(mv.to, h.anim.current_animation_length):
				h.anim.seek(t, true)
				h.arsenal.sk.force_update_all_bone_transforms()
				var p: Vector3 = h.model.global_transform.affine_inverse() * (h.arsenal.sk.global_transform * h.arsenal.sk.get_bone_global_pose(bone) * from_bone if not mv.get("limb", false) else h.arsenal.sk.global_transform * h.arsenal.sk.get_bone_global_pose(h.arsenal.sk.find_bone("DEF-foot.L")).origin)
				rows.append([t, p])
				t += 1.0 / 60.0
			await tests.get_tree().process_frame
			var fast := 0.0
			var when := 0.0
			var far := -9.0
			var far_at := 0.0
			var at_hit := 0.0
			var where := Vector3.ZERO
			for i in range(1, rows.size()):
				var v: float = (rows[i][1] - rows[i - 1][1]).length() * 60.0
				if v > fast:
					fast = v
					when = rows[i][0]
				if rows[i][1].z > far:
					far = rows[i][1].z
					far_at = rows[i][0]
				if absf(rows[i][0] - mv.hit) < 0.0085:
					at_hit = v
					where = rows[i][1]
			print("BLOW %-9s %-16s hit %.2f  there: %5.1f m/s at (%.1f right, %.1f up, %.1f ahead)   fastest %.2f (%.1f m/s)   furthest ahead %.2f (%.1f m)" % [id, mv.clip, mv.hit, at_hit, -where.x, where.y, where.z, when, fast, far_at, far])
	for id in ["g3", "p1", "p4", "p_round"]:
		var mv: Dictionary = SliceMoves.M[id]
		var sk := h.arsenal.sk
		h.anim.play(mv.clip)
		for b in ["DEF-foot.L", "DEF-foot.R", "DEF-hand.L", "DEF-hand.R"]:
			var best := [-9.0, 0.0]
			var at_hit := Vector3.ZERO
			var t := 0.0
			while t <= minf(mv.to, h.anim.current_animation_length):
				h.anim.seek(t, true)
				sk.force_update_all_bone_transforms()
				var p: Vector3 = h.model.global_transform.affine_inverse() * sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)).origin
				if p.z > best[0]:
					best = [p.z, t]
				if absf(t - mv.hit) < 0.0085:
					at_hit = p
				t += 1.0 / 60.0
			print("BLOW %s %s: hit %.2f, there %s, furthest ahead %.2f m at %.2f" % [id, b, mv.hit, at_hit, best[0], best[1]])
	print("BLOWS done")
