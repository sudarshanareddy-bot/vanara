extends RefCounted
## part=own file=start_tests level=<id>: the level begins as in the real game (he walks in); does he go where each direction is held?

func run(t: Node, lv: SliceLevel) -> void:
	SlicePassage.walks = true
	lv.start_play("start")
	var most := 0.0
	for k in ["s_up", "s_down", "s_left", "s_right"]:
		for i in 1200: # a talk or a scene at the start has its time
			if not lv.in_scene() and lv.hero.input_enabled:
				break
			await t.get_tree().process_frame
		var was: Vector3 = lv.hero.position
		Input.action_press(k)
		await t._frames(150)
		Input.action_release(k)
		var gone := Vector2(lv.hero.position.x - was.x, lv.hero.position.z - was.z).length()
		print("    %s: %.1f m from %s, input %s, scene %s, mode %s, state %s" % [k, gone, was.snappedf(0.1), lv.hero.input_enabled, lv.in_scene(), lv.mode, lv.hero.mover.state])
		most = maxf(most, gone)
		await t._frames(20)
	t._check(most > 4.0, "%s: he goes where he is told at the start (%.1f m)" % [lv.plan.id, most])
