extends "res://slice/tests/streets_tests.gd"
## Brother Against Brother for the honest robot: the mother's way through the streets, with the twin as a player sends him.

const STEPS := ["gatehouse"]


func ready() -> void:
	e = _m("gatehouse") as SliceEscort


func solve(_w: Variant, _m_: SliceTask) -> void:
	for part in ["_beam", "_cart", "_gate", "_rock"]:
		await call(part)
		await t._frames(20)


func _send(p: Vector3) -> void:
	await walker.power(p)
	for i in 80:
		await t._frames(3)
		if is_instance_valid(lv.gifts.twin) and _flat(lv.gifts.twin.position, p) < 0.8:
			break
	print("    twin sent to %s, is %s" % [p, lv.gifts.twin.position if is_instance_valid(lv.gifts.twin) else "not there"])


func _change() -> void:
	for i in 600:
		if lv.gifts.wait.get("ashvins", 0.0) <= 0.0:
			break
		await t._frames(3)
	await _press("s_gift", 2)
	await t._frames(4)


func _over(x: SliceExtra) -> void:
	for i in 6:
		await walker._leap_over(x.out(Vector3(3.0, 0, 4.0)), [0.0, 0.3, -0.3][i % 3])
		if x.out(Vector3.ZERO).distance_to(h.position) < 30.0 and (x.global_transform.affine_inverse() * h.position).z > 1.0:
			break
	await _line(x.out(Vector3(3.0, 0, 4.0)), 1.0)
