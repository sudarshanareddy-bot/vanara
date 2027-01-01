extends "res://slice/tests/wind_tests.gd"
## The March of the Bears played from the first word to the last fire, with real keys where the wind is needed:
## part=own file=march_tests level=rw_march [film every=60]


func _parts() -> Array:
	return ["march"]


func task(id: String) -> SliceTask:
	for m in lv.missions:
		if m.id == id:
			return m
	return null


func done(id: String) -> bool:
	return task(id).done


func tap(a: String, secs := 0.05) -> void:
	press(a)
	await wait(secs)
	press(a, false)
	await wait(0.05)


func hear(id: String, at: Vector3) -> void:
	await stand(at)
	await wait(0.6)
	for i in 160:
		if id in lv.story.said:
			break
		await tap("s_interact")
		await wait(0.2)
	t._check(id in lv.story.said, "heard: " + id)
	await wait(0.5)


func beat(id: String) -> void:
	var all := lv.demons.filter(func(e): return is_instance_valid(e) and e.group == id and not e.dead)
	t._check(all.size() > 0, "%s: %d stand there" % [id, all.size()])
	for k in 12: # shields and wards take some of it, and a second wave comes
		all = lv.demons.filter(func(e): return is_instance_valid(e) and e.group == id and not e.dead)
		for e in all:
			if is_instance_valid(e) and not e.dead:
				e.take_hit(9999.0, e.position - e.basis.z, 1.0, "", 10.0)
		await wait(0.5)
	t._check(await until(func(): return done(id), 8.0), "won: " + id)


## A leap with the wind in the middle of it, by the keys.
func leap(from: Vector3, dir: Vector3) -> void:
	await stand(from)
	await wait(0.4)
	point(Vector3.INF)
	press("s_jump")
	for i in 260:
		if i == 28:
			press("s_jump", false)
		if i == 32:
			press("s_jump")
		if i == 62:
			press("s_gift")
		if i == 65:
			press("s_gift", false)
		h.mover.vel.x = dir.x * SliceMover.AIR_SPEED
		h.mover.vel.z = dir.z * SliceMover.AIR_SPEED
		await wait(1.0 / 60.0)
		if i > 10 and h.mover.grounded():
			break
		if i % 20 == 0 and "trace" in OS.get_cmdline_user_args():
			print("    ", i, " ", h.position, " ", h.mover.state, " ", lv.gifts.wait)
	press("s_jump", false)


func _march() -> void:
	var bears: SliceBears = extra("bears")
	t._check(await until(func(): return done("opening"), 75.0), "Rama and Sugriva on the road below the cave")
	await hear("silent", Vector3(1, 0, 1.5))
	await stand(Vector3(14, 0, 28))
	await wait(1.0)
	await beat("snarers")
	for m in task("cages").d.marks:
		await stand(Vector3(m[0] - 1.2, 0, m[1] - 1.2))
		await wait(0.2)
		for k in 3:
			point(Vector3(m[0], 0, m[1]))
			await tap("s_attack")
			await wait(0.5)
	t._check(done("cages"), "the cages are open (%d of 5)" % task("cages").got.size())
	await stand(Vector3(22, 0, 44))
	t._check(not lv.gifts.owns("vayu") if lv.gifts.has_method("owns") else not "vayu" in lv.gifts.have, "no wind yet")
	await until(func(): return lv.tip.contains("hand"), 40.0)
	press("s_interact")
	await wait(1.8)
	press("s_interact", false)
	t._check("vayu" in lv.gifts.have, "he opens his hand and has the wind")
	t._check(await until(func(): return done("wind_given"), 12.0), "Vayu has spoken")
	await leap(Vector3(39.1, 0, 63.9), Vector3(16, 0, 23).normalized())
	t._check(h.position.z > 73.5 and h.position.y > lv.height_at(51, 81) - 1.5, "over the cut bridge with the wind (%s)" % h.position)
	await stand(Vector3(57, 0, 91))
	t._check(await until(func(): return done("t_bear"), 60.0), "Jambavan wakes")
	await wait(2.0)
	await stand(Vector3(62.5, 0, 108))
	t._check(await until(func(): return bears.reached() == 2, 25.0), "the bears come as far as the gap")
	await wait(2.0)
	await stand(Vector3(60, 0, 106.5))
	await wait(0.3)
	await blow(Vector3(60.3, 0, 114))
	t._check(await until(func(): return done("bridge_a"), 8.0), "the pine lies across")
	await stand(Vector3(64, 0, 130))
	t._check(await until(func(): return bears.all_at() >= 3, 60.0), "all are over the pine (%d)" % bears.all_at())
	await stand(Vector3(74, 0, 146))
	t._check(await until(func(): return bears.reached() == 5, 40.0), "they wait at the drawbridge")
	await stand(Vector3(77.6, 0, 149.2))
	var blows := 0
	if "trace" in OS.get_cmdline_user_args():
		await wait(0.5)
		pass
	while bears.all_at() < 6 and blows < 9:
		await blow(Vector3(80.2, 0, 154.6))
		blows += 1
		await wait(1.2)
		if "trace" in OS.get_cmdline_user_args():
			print("    TRACE turn %.2f left %.2f k %.2f load %d hero %s bears %s" % [extra("wheel_b").turn, extra("wheel_b")._left, extra("deck_b").k, extra("deck_b").load, h.position, bears.walkers.map(func(q): return [q.leg, q.on, q.v.position.round()])])
		await wait(5.8)
	t._check(bears.all_at() >= 6, "all are over the drawbridge after %d gusts (%s)" % [blows, bears.walkers.map(func(q): return [q.leg, q.on, q.v.position.round()])])
	await stand(Vector3(110, 0, 168))
	t._check(await until(func(): return bears.reached() >= 7, 40.0), "they come into the pass")
	await wait(1.0)
	t._check(bears.reached() == 7, "and stand there while it is fought")
	await beat("walls")
	await stand(Vector3(115, 0, 186))
	await until(func(): return bears.reached() == 8, 40.0)
	await wait(4.0)
	await blow(Vector3(118.5, 0, 191.5))
	await wait(1.0)
	await stand(Vector3(113, 0, 191))
	await blow(Vector3(113, 0, 198))
	if not extra("log_c").on:
		await stand(Vector3(115, 0, 186))
		await wait(6.0)
		await blow(Vector3(118.5, 0, 191.5))
		await wait(3.0)
		await blow(Vector3(113, 0, 194))
	t._check(await until(func(): return done("bridge_c"), 8.0), "the hanging trunk lies across (up %.2f turn %.2f)" % [extra("log_c")._up, extra("log_c")._turn])
	await stand(Vector3(111, 0, 213))
	t._check(await until(func(): return bears.all_at() >= 9, 60.0), "all are over the last gap (%d)" % bears.all_at())
	await stand(Vector3(103, 0, 233))
	t._check(await until(func(): return done("summit"), 60.0), "all are on the top")
	await stand(Vector3(98.2, 0, 251))
	await wait(0.5)
	press("s_interact")
	await wait(2.0)
	press("s_interact", false)
	t._check(done("beacon"), "the beacon burns")
	await stand(Vector3(98, 0, 247))
	t._check(await until(func(): return done("fires"), 70.0), "fires on the hills, and the end")


