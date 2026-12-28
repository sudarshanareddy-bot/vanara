extends "res://slice/tests/pieces_tests.gd"
## Level builder 4 (part=steps): the story steps that can be placed are put in a new level with the builder's own calls,
## just as they come, and then the walking robot plays them all to the end. "only=carry,span" lays only these.

const ALL_STEPS := ["carry", "alike", "stand", "remedy", "gift", "line", "span", "flight"]
const LONG := {"line": 48.0, "span": 40.0, "flight": 45.0, "remedy": 34.0}


func _lay_all() -> void:
	ed.d.start = [0, 0]
	ed.d.plants = [{"mix": "clear", "all": true, "wide": 5.0, "thick": 100.0, "seed": 1, "way": [[0, 40]]}]
	ed.d.groves = [{"trees": [["k_mango", 0.0]]}]
	var some: Array = ALL_STEPS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			some = Array(a.substr(5).split(","))
	var z := 18.0
	ed.d.gift = "ocean" if "surge" in some else "vayu"
	if "surge" in some:
		ed.take("sea:beach")
		ed.d.land_look.side = "x"
	var x := 0.0 if some.size() < 5 else -26.0
	for kind in some:
		_new("step:" + kind, x, z)
		z += LONG.get(kind, 30.0)
		if z > 125.0: # the land has no room for more in one row
			z = 18.0
			x += 52.0
	ed.done("")
	ed.generate()
	await t._frames(3)
	var bad := ed.check().filter(func(q): return q.bad)
	t._check(bad.is_empty(), "nothing is wrong with the level: %s" % str(bad.map(func(q): return q.says)))


func _play() -> void:
	await main._begin()
	await _secs(0.5)
	await load("res://slice/tests/walk_tests.gd").new().run(t, lv)
