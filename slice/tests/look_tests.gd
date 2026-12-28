extends "res://slice/tests/pieces_tests.gd"
## Level builder 4 (part=look, with the words "look" and beach, cliff or isle): a level by the sea made in the
## builder, and what he sees when he plays it. Nothing is judged here but that there is water; the pictures are for the eye.

var side := "beach"


func _lay_all() -> void:
	for a in ["cliff", "isle"]:
		if a in OS.get_cmdline_user_args():
			side = a
	ed.d.start = [0, 26]
	ed.take("sea:" + side)
	if side != "isle":
		ed.d.land_look.side = "x"
	ed.done("")
	ed.generate()
	await t._frames(3)
	await _see(side + "_builder")


func _play() -> void:
	await main._begin()
	for x in [22, 34]:
		await _to(x, 26)
		lv.snap_camera()
		await _secs(0.8)
		await _see("%s_%d" % [OS.get_cmdline_user_args()[-1], x])
	t._check(lv.sea != null, "there is a sea")
