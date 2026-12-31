extends "res://slice/tests/robots/home_robot.gd"
## On the flying chariot: from rail to rail, looks down, hears what they say, and waits until the next place has come.

const RAIL := [[-3.7, -1.2], [3.6, -0.6], [-3.6, 2.6], [1.2, -6.1]]
var _n := 0


func fly_1() -> void: await fly("fly_1")
func fly_2() -> void: await fly("fly_2")
func fly_3() -> void: await fly("fly_3")


func fly(id: String) -> void:
	var deck: Variant = extra("deck")
	var m: SliceTask = lv.missions.filter(func(x): return x.id == id)[0]
	await pic(id + "_deck")
	while not m.done and _n < 40:
		var before: int = deck.told.size()
		if not await go([RAIL[_n % RAIL.size()]], 0.5, 12.0):
			ok(false, "he reaches the rail")
			return
		_n += 1
		if not await offered("Look down", 2.0):
			continue
		await touch()
		if not ok(deck.looks, "he looks down (%s)" % deck.tell()):
			return
		await t._frames(150)
		await pic("%s_down_%d" % [id, _n])
		if deck.told.size() == before:
			await t._frames(240)
		await touch()
		if not ok(not deck.looks and h.input_enabled, "and up again"):
			return
	print("    ", deck.tell())
	ok(m.done, id + " has come")
