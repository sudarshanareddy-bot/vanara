extends "res://slice/tests/robots/home_robot.gd"
## The end of the whole game: he sits down on the hill, and says good night.

func stay() -> void:
	await pic("free")
	await go([[30, 205.5]], 1.0, 20.0)
	ok(await offered("Sit down and look"), "a place to sit")
	await touch()
	await t._frames(420)
	await pic("sits")
	ok(await offered("Good night"), "he may stay as long as he likes")
	await touch()
