extends "res://slice/tests/real_tests.gd"
## The Smoke Captain for the honest robot: wind on the smoking pits.

const STEPS := ["wind_given", "first_pit", "two_pits", "third_pit"]


func solve(_w: Variant, m: SliceTask) -> void:
	match m.id:
		"wind_given":
			await stand(lv.ground([0, 34]))
			await until(func(): return lv.tip.contains("hand"), 40.0)
			await tap("s_interact", 1.8)
		"first_pit":
			await _tip(extra("pit_a"), 0, lv.ground([0, 103]))
		"two_pits":
			await _tip(extra("pits_b"), 0, lv.ground([-8, 180]))
			await _tip(extra("pits_b"), 1, lv.ground([8, 180]))
		"third_pit":
			var c = extra("pit_c")
			for i in 4:
				if c._pits[0].out:
					break
				await until(func(): return not h.dead and h.hp > h.max_hp * 0.8, 40.0) # he waits before the smoke until he is well
				await stand(lv.ground([-8, 256]))
				await stand(lv.ground([-8, 262]))
				await wait(0.5)
				await hold(lv.ground([-15, 272]), func(): return c._lifted > 0.0, 6.0)
				await _tip(c, 0, lv.ground([-8, 262]))
	await until(func(): return m.done, 6.0)
