extends "res://slice/tests/farewell_tests.gd"
## Farewell to Vali for the honest robot: flowers, log, fire and lamps, on his own feet.

const STEPS := ["flowers", "sandalwood", "fire", "lamps", "four_months"]


func _stand(x: float, z: float) -> void:
	await walker._go(Vector3(x, 0, z), 0.5)
	var up: float = lv.world.floor_at(Vector3(x, 60.0, z), 0.0, false).y
	for i in 8: # onto the roof, by hands and feet
		if h.position.y > up - 1.0:
			break
		await walker._leap_over(Vector3(x, up, z), [0.0, 0.5, -0.5, 0.0][i % 4])
	if h.position.y > up - 1.0:
		await walker.line(Vector3(x, 0, z), 0.4)
	await t._frames(12)


func solve(_w: Variant, m: SliceTask) -> void:
	if m.id == "four_months": # up the river steps again
		for q in [[-17, 222], [-17, 218]]:
			await walker.line(Vector3(q[0], 0, q[1]), 1.0)
		return
	await call({"flowers": "_flowers", "sandalwood": "_log", "fire": "_fire", "lamps": "_lamps"}[m.id])
