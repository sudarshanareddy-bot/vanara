extends "res://slice/tests/robots/home_robot.gd"
## Flowers from the mango hill, and in the end he sits down beside his mother.

func flowers() -> void:
	await pic("start")
	ok(await go([[0, 206], [10, 200], [19, 203], [24, 207], [30, 210], [32.4, 211.4]], 0.9), "he goes up the mango hill")
	await pic("hill")
	ok(await offered("Pick some flowers"), "flowers to pick")
	await touch()


func stay() -> void:
	await pic("tara")
	await go([[-17, 218.6]], 0.8, 10.0)
	ok(await offered("Sit down beside her"), "a place beside her")
	await touch()
	await t._frames(420)
	await pic("sits")
	ok(await offered("Go back to the chariot"), "he may sit as long as he likes")
	await touch()
