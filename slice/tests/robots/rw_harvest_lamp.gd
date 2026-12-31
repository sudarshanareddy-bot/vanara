extends "res://slice/tests/march_tests.gd"
## The First Lamp of Harvest for the honest robot: along the drops of oil, fresh ones and old ones.

const STEPS := ["trail"]


func solve(_w: Variant, m: SliceTask) -> void:
	for way in lv.extras.filter(func(q): return q.id == "oil")[0].d.ways:
		if way.has("end") and not m.done:
			var q: Array = way.way[-1]
			await stand(Vector3(q[0], 0, q[1]))
			await wait(0.6)
			print("    at the %s: %s" % [way.end, lv.tip])
			press("s_interact")
			await wait(0.1)
			press("s_interact", false)
			await wait(1.0)
	await until(func(): return m.done, 8.0)
