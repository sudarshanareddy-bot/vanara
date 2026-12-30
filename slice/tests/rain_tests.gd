extends "res://slice/tests/lightning_tests.gd"
## Four Months of Rain: part=rain level=rw_four_months [order=mill,weaver,shy]. A robot carries the children in any order, strikes the
## trees right and wrong, and tries the ways that must be shut.

func go(x: float, z: float, secs := 14.0) -> bool:
	return await _walk(x, z)


func ways(k: Dictionary) -> Array: ## from the high ground to the house
	match k.d.id:
		"mill": return [[52, 50], [45, 40], [45, 62.5], [34.4, 71.6]]
		"weaver": return [[55.5, 62.5], [53, 70], [55.2, 77], [57.6, 92.5]]
	return [[67, 54], [72, 51], [78, 52], [92.5, 52.9]]


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	g = lv.gifts as SlicePowers
	await t.main._begin()
	await t._frames(20)
	for e in lv.demons:
		e.set_physics_process(false)
	var v = ex("children")
	print("heights: ", [[14, 10], [26, 26], [40, 34], [62, 58], [80.4, 76.4], [30, 76], [60, 100], [98, 53], [124, 120], [150, 142]].map(func(p): return snappedf(lv.height_at(p[0], p[1]), 0.1)))
	print("roofs: ", v.kids.map(func(k): return k.roof), " water ", SliceCountry.WATER)
