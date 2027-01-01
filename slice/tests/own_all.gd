extends SceneTree
## Puts an unchanged builder's copy of every level of the journey in the place of the original, as "Use my version in the
## game" does; then any check with the word "own" plays those: EXTRA="own --blocky old-world" tools/check.sh walk:<level id>
##   godot --headless -s res://slice/tests/own_all.gd          (add "-- away" to take them all out again)
func _init() -> void:
	var n := 0
	for c in SliceChapters.ALL:
		for l in c.levels:
			for id in l.parts:
				if "away" in OS.get_cmdline_user_args():
					SliceOwnLevels.back(id)
				elif SliceOwnLevels.use(id, SliceDesk.write(SliceDesk.full(SlicePlan.open(id, true).d)), "test"):
					n += 1
	print("OWN: %d levels" % n)
	quit()
