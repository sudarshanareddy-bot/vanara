extends "res://slice/tests/march_tests.gd"
## Fire in the Sacred Grove for the honest robot: the three sluices, one after the other, and the stone in the channel.

const STEPS := ["rows"]


func sluice(x: SliceExtra, i: int) -> void:
	var r: Dictionary = x.rows[i]
	var was: bool = r.open
	for k in 5:
		if r.open != was:
			break
		await walker._go(Vector3(x.d.trough - 2.9, 0, r.z), 0.6)
		await wait(0.2)
		await tap("s_interact", 0.06)
		await wait(0.4)
	print("    sluice %d: open %s, he is at %s" % [i, r.open, h.position.snappedf(0.1)])


func solve(_w: Variant, m: SliceTask) -> void:
	var x := extra("water")
	for i in 3:
		if x.rows[i].out:
			continue
		await sluice(x, i)
		if x.rows[i].stone > 0.0:
			await until(func(): return x.rows[i].has("said"), 12.0)
			var at: Vector3 = x.rows[i].rock.position
			for k in 14:
				if x.rows[i].stone < 0.0:
					break
				await walker._go(at + Vector3(0, 0, 2.0), 0.5)
				walker._steer(at)
				await wait(0.05)
				walker._stop()
				await tap("s_attack", 0.05)
				await wait(0.7)
			print("    the stone after his blows: %.1f" % x.rows[i].stone)
		await until(func(): return x.rows[i].out, 30.0)
		print("    row %d out: %s" % [i, x.rows[i].out])
		await sluice(x, i)
	await until(func(): return m.done, 10.0)
