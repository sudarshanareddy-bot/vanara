extends RefCounted
## part=arrive: nobody rises out of the ground or pops up in the picture. Walks him to every fight of a level, calls every wave and
## looks at each new enemy in the picture where he is first visible: out of the picture, or coming down from above.

func run(t: Node, lv: SliceLevel) -> void:
	await t.main._begin()
	await t._frames(5)
	var h := lv.hero
	var seen := {}
	var bad := 0
	var fell := 0
	var came := 0
	for m in lv.missions:
		if not m.d.type in ["fight", "champion"]:
			continue
		for o in lv.missions: # everything before it is over
			if o == m:
				break
			o.done = true
		for d in lv.demons.duplicate():
			if is_instance_valid(d) and d.group != m.d.id:
				lv.demons.erase(d)
				d.queue_free()
		var at: Vector3 = lv.ground([m.d.area[0] - 2.0, m.d.area[1] - 5.0])
		h.position = at
		h.global_position = at
		lv.snap_camera()
		for i in 60 * 16:
			h.hp = h.max_hp
			h.position = at
			await t.get_tree().process_frame
			for d in lv.demons:
				if not is_instance_valid(d) or d.dead or not d.visible or seen.has(d):
					continue
				seen[d] = true
				var sight := SliceArrive.seen(lv, d.position)
				if d.state == "emerge" and d.group != "boss":
					fell += 1
					print("    from above: %s in %s at %s" % [d.kind, m.d.id, d.position])
				elif i > 30 and sight:
					bad += 1
					print("    POPS UP: %s in %s at %s, %s, he at %s" % [d.kind, m.d.id, d.position, d.state, h.position])
				elif i > 30:
					came += 1
			if i % 150 == 149 and m.d.type == "fight": # they fall, so that the next come
				for d in lv.demons.duplicate():
					if is_instance_valid(d) and not d.dead and d.group == m.d.id:
						d.take_hit(d.hp * 60.0 + 100.0, h.position)
				print("    %s: %d in sight so far" % [m.d.id, seen.size()])
			if m.done or m.d.type == "champion" and i > 400:
				break
		if m.d.type == "champion":
			break
	t._check(bad == 0, "nobody pops up in the picture (%d do, %d come on foot, %d from above)" % [bad, came, fell])
	t._check(came > 0, "they come in from out of the picture")
