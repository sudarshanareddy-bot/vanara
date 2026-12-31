extends RefCounted
## part=veil: the window that opens in walls before Angada (slice/veil.gd). In The Drowned Fort, right behind its first cross wall, it
## grows until the wall is a stump; in the open court it is small again.


func run(t: Node, lv: SliceLevel) -> void:
	lv.cam.make_current()
	for q in [[[-12.0, 16.5], 1.0, "behind the wall it is wide"], [[-6.0, -4.0], 0.0, "in the open it is small"]]:
		for i in 150:
			if lv.in_scene():
				lv.played.stop()
				lv.cam.make_current()
			lv.hero.position = lv.ground(q[0])
			await t.get_tree().process_frame
		t._check(absf(lv.veil._more - q[1]) < 0.05, "%s (%.2f)" % [q[2], lv.veil._more])
