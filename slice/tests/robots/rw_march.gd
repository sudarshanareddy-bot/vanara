extends "res://slice/tests/march_tests.gd"
## The March of the Bears for the honest robot: wind, pines, drawbridge, with the bears behind him.

const STEPS := ["wind_given", "t_bear", "bridge_a", "gorge_post", "walls", "bridge_c", "summit"]


func bears() -> SliceBears:
	return extra("bears")


func blow(p: Vector3, secs := 0.08) -> void:
	await walker.power(p, secs)


func solve(w_: Variant, m: SliceTask) -> void:
	match m.id:
		"wind_given":
			await stand(Vector3(22, 0, 44))
			await until(func(): return lv.tip.contains("hand"), 40.0)
			press("s_interact")
			await wait(1.8)
			press("s_interact", false)
			await until(func(): return m.done, 15.0)
		"t_bear":
			for i in 4:
				await stand(Vector3(36.0, 0, 59.5))
				await w_.leap(Vector3(51, 0, 81), true)
				if h.position.z > 73.5:
					break
			print("    over the cut bridge: ", h.position)
			await stand(Vector3(57, 0, 91))
			await until(func(): return m.done, 60.0)
		"bridge_a":
			await stand(Vector3(62.5, 0, 108))
			await until(func(): return bears().reached() == 2, 40.0)
			await wait(2.0)
			await stand(Vector3(60, 0, 106.5))
			await blow(Vector3(60.3, 0, 114))
			await until(func(): return m.done, 8.0)
		"gorge_post":
			await over([[60.2, 107.5], [60.3, 111.5], [60.7, 125.0], [62, 131]])
		"walls":
			await stand(Vector3(74, 0, 146))
			await until(func(): return bears().reached() == 5, 60.0)
			await stand(Vector3(77.6, 0, 149.2))
			var blows := 0
			while bears().all_at() < 6 and blows < 12:
				await blow(Vector3(80.2, 0, 154.6))
				blows += 1
				await wait(7.0)
			await stand(Vector3(77.6, 0, 149.2))
			await blow(Vector3(80.2, 0, 154.6)) # once more for himself: it rises when the wheel stands still
			await until(func(): return extra("drawbridge").on, 6.0)
			await over([[81.5, 149.8], [99.5, 156.6], [104, 160]])
			print("    over the drawbridge after %d gusts: %d" % [blows, bears().all_at()])
		"bridge_c":
			await stand(Vector3(115, 0, 186))
			await until(func(): return bears().reached() == 8, 60.0)
			await wait(4.0)
			for i in 4:
				await stand(Vector3(115, 0, 186))
				await blow(Vector3(118.5, 0, 191.5))
				await wait(1.0)
				await stand(Vector3(113, 0, 191))
				await blow(Vector3(113, 0, 198))
				if await until(func(): return extra("log_c").on, 6.0):
					break
			await until(func(): return m.done, 8.0)
		"summit":
			await over([[113, 191], [113, 210], [111, 213]])
			await stand(Vector3(111, 0, 213))
			await until(func(): return bears().all_at() >= 9, 80.0)
			await stand(Vector3(103, 0, 233))
			await until(func(): return m.done, 80.0)


## Over a trunk or a deck, straight as it lies.
func over(points: Array) -> void:
	for q in points:
		if not await walker.line(Vector3(q[0], 0, q[1]), 0.6, 20.0):
			print("    stopped at %s on the way to %s" % [h.position.snappedf(0.1), q])
