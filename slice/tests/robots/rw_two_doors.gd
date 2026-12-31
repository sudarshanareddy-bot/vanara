extends "res://slice/tests/twin_tests.gd"
## The Hall of Two Doors for the honest robot: its courts with the twin, on his own feet.

const STEPS := ["waiting", "galleries", "changing", "moment", "door", "bar_men", "guards"]


func solve(_w: Variant, m: SliceTask) -> void:
	if m.id in ["bar_men", "guards"]: # on foot out of the court; the fight itself is the robot's own
		if m.id == "bar_men":
			await _go(lv.ground([0.0, 72.0]), 1.5)
			print("    out of the gallery: %s" % h.position.snappedf(0.1))
		else:
			await _go(lv.ground([0.0, 106.0]), 2.0)
		return
	lv.using_pad = false
	await call({"waiting": "_first", "galleries": "_galleries", "changing": "_second", "moment": "_third", "door": "_door"}[m.id])
	lv.using_pad = true


func _door() -> void:
	await _go(_x("great").out(Vector3(-1.75, 0, 2.2)), 0.5)
	await _send(_x("great").out(Vector3(1.75, 0, 1.4)))
	Input.action_press("s_interact")
	await t._frames(200)
	Input.action_release("s_interact")
