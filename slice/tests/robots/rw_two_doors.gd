extends "res://slice/tests/twin_tests.gd"
## The Hall of Two Doors for the honest robot: its courts with the twin, on his own feet, every power by its button.

const STEPS := ["waiting", "galleries", "bar_men", "changing", "moment", "bell_men", "door", "guards"]


func solve(_w: Variant, m: SliceTask) -> void:
	if m.id in ["bar_men", "bell_men", "guards"]: # on foot out of the court; the fight itself is the robot's own
		match m.id:
			"bar_men": await _out_of_gallery()
			"bell_men":
				await _go(lv.ground([-15.0, 82.0]), 1.0)
				await _go(lv.ground([-3.0, 91.0]), 1.5)
			"guards": await _go(lv.ground([0.0, 106.0]), 2.0)
		print("    on foot to the fight %s: %s" % [m.id, h.position.snappedf(0.1)])
		return
	if not "ashvins" in lv.gifts.have: # begun later than the altar (from=): he would have the gift by now
		lv.gifts.have.append("ashvins")
		print("    from=: the gift is given")
		await t._frames(60)
	lv.using_pad = false
	if m.id == "changing": # round the far end of the galleries
		for p in [[2.0, 91.0], [14.0, 93.0], [20.0, 88.0]]:
			await _go(lv.ground(p), 1.0)
	await call({"waiting": "_first", "galleries": "_galleries", "changing": "_second", "moment": "_third", "door": "_door"}[m.id])
	lv.using_pad = true


## The gate at the far end is open: on along the upper floor, and down.
func _out_of_gallery() -> void:
	var g := _x("gallery")
	if h.position.y > g.position.y + 3.0 and _flat(h.position, g.position) < 50.0:
		await _along(g, 45.0, 1)
	await _go(lv.ground([2.0, 91.0]), 1.5)
	await _go(lv.ground([0.0, 72.0]), 1.5)


## The button itself. A twin who stands already is called back (his first step) or sent anew with the button held.
func _send(p: Vector3) -> void:
	_stop()
	var held: bool = lv.gifts.sends_anew()
	if is_instance_valid(lv.gifts.twin) and not held:
		await _press("s_gift", 3)
		await t._frames(6)
	for i in 400:
		if lv.gifts.wait.get("ashvins", 0.0) <= 0.0:
			break
		await t._frames(3)
	lv.gifts.aim.fixed = p # where the mouse points
	await _press("s_gift", 26 if held else 3)
	await t._frames(6)
	t._check(lv.gifts.aim.on, "the button lets him choose a place")
	await _press("s_attack", 4)
	await t._frames(4)
	for i in 100:
		if not is_instance_valid(lv.gifts.twin) or _flat(lv.gifts.twin.position, p) < 0.6:
			break
		await t._frames(3)
	lv.gifts.aim.fixed = Vector3.INF
	print("    sent%s to %s, stands at %s" % [" anew" if held else "", p.snappedf(0.1), lv.gifts.twin.position.snappedf(0.1) if is_instance_valid(lv.gifts.twin) else "nowhere"])


func _change() -> void:
	await _press("s_gift", 3)
	await t._frames(4)


func _door() -> void:
	await _go(_x("great").out(Vector3(-1.75, 0, 2.2)), 0.5)
	await _send(_x("great").out(Vector3(1.75, 0, 1.4)))
	Input.action_press("s_interact")
	await t._frames(200)
	Input.action_release("s_interact")
