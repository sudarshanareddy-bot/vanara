extends "res://slice/tests/robots/home_robot.gd"
## He sits down by the river, and the night goes by.

func river() -> void:
	ok(await offered("Sit down by the water") or await go([[-29.5, 50]], 1.0, 20.0) and await offered("Sit down by the water"), "a place by the water")
	await touch()
	await t._frames(800)
