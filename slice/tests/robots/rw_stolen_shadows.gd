extends "res://slice/tests/march_tests.gd"
## The Stolen Shadows for the honest robot: back from the last rock over all the others to the shore, and to the hut.

const STEPS := ["lamp"]
const ROCKS := [[51, 274], [54, 257], [52, 242], [46, 236], [51, 223], [47, 210], [37, 200], [24, 199]]


func solve(_w: Variant, m: SliceTask) -> void:
	await wait(8.0) # the sea falls again
	var near := 0
	for i in ROCKS.size():
		if walker._flat(h.position, Vector3(ROCKS[i][0], 0, ROCKS[i][1])) < walker._flat(h.position, Vector3(ROCKS[near][0], 0, ROCKS[near][1])):
			near = i
	for i in range(near + 1, ROCKS.size()):
		var to := Vector3(ROCKS[i][0], 0, ROCKS[i][1])
		for k in 5:
			if walker._flat(h.position, to) < 4.6 and h.mover.grounded():
				break
			await walker.leap(to)
			await until(func(): return h.mover.grounded(), 4.0)
			await wait(0.4)
			print("    lamp: leap %d to rock %s: he is at %s %s, sea %.1f" % [k + 1, ROCKS[i], h.position.snappedf(0.1), h.mover.state, SliceCountry.WATER])
	await walker._go(Vector3(12, 0, 236), 1.5)
	await until(func(): return m.done, 60.0)
