extends "res://slice/tests/march_tests.gd"
## The Stolen Shadows for the honest robot: out of the sea to the lamp.

const STEPS := ["lamp"]


func solve(_w: Variant, m: SliceTask) -> void:
	for q in [[30, 262], [20, 250], [12, 236]]:
		for i in 5:
			if await walker.line(Vector3(q[0], 0, q[1]), 1.5, 12.0) or walker._there(Vector3(12, 0, 236)):
				break
			await walker._leap_over(Vector3(q[0], 0, q[1]), [0.0, 0.6, -0.6][i % 3])
		print("    lamp: on the way to %s he is at %s %s" % [q, h.position.snappedf(0.1), h.mover.state])
	await until(func(): return m.done, 60.0)
