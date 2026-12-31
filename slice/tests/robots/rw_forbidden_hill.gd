extends "res://slice/tests/march_tests.gd"
## The Forbidden Hill for the honest robot: down into the stepwell, the three lions, up with the pot on the raft.

const STEPS := ["crossing", "water", "tower_top", "washed"]
var well: SliceExtra


func solve(_w: Variant, m: SliceTask) -> void:
	await call({"crossing": "gorge", "water": "lions", "tower_top": "tower", "washed": "altar"}[m.id])
	await until(func(): return m.done, 5.0)


## From crown to crown over the gorge.
func gorge() -> void:
	for again in 5:
		await walker._go(Vector3(57.8, 0, 96.0), 0.6)
		var over_ := true
		for q in [extra("way_out").trees[0]] + extra("crossing_trees").trees:
			for i in 3:
				walker._steer(q.perch.top)
				await tap("s_jump", 0.07)
				if await until(func(): return h.mover.perch == q.perch, 2.5) or h.position.y < 8.0:
					break
			walker._stop()
			await wait(0.4)
			if h.mover.perch != q.perch:
				print("    crossing: not in the crown at %s, he is at %s" % [q.at.snappedf(0.1), h.position.snappedf(0.1)])
				over_ = false
				break
		if over_:
			for i in 50:
				walker._steer(Vector3(67.0, 0, 112.6))
				if i == 3 or i == 9:
					await tap("s_jump", 0.07)
				await wait(0.05)
			walker._stop()
			break
	await walker._go(Vector3(73, 0, 117), 2.0)


## From ledge to ledge up the front of the gate; falls are begun again from the ground.
func tower() -> void:
	var x := extra("tower")
	var way := [[-2.0, 0, -6.0, 1], [-4.4, 1, 0.0, 2], [1.4, 2, 6.0, 3], [4.4, 3, 0.5, 4], [0.0, 4, -5.0, 5], [-4.0, 5, -9.2, 5], [-9.4, 5, -1.5, 6]]
	var falls := 0
	var at := 0
	while at < way.size() and falls < 12:
		var q: Array = way[at]
		if at == 0:
			await walker._go(Vector3(x.position.x - q[0], 0, x.position.z - 1.0), 0.7)
		await walker.line(Vector3(x.position.x - q[0], 0, x.position.z - x.OUT * 0.5), 0.3, 3.0)
		var goal := Vector3(x.position.x - q[2], 0, h.position.z)
		press("s_jump")
		for i in 100:
			if i == 14:
				press("s_jump", false)
			elif i == 16:
				press("s_jump")
			if absf(h.position.x - goal.x) > 0.5:
				walker._steer(goal)
			else:
				walker._stop()
			await t._frames(1)
			if i > 20 and h.mover.state == "ground":
				break
		press("s_jump", false)
		walker._stop()
		await wait(0.1)
		if absf(h.position.y - (x._base + q[3] * x.UP)) < 0.6:
			at += 1
			continue
		falls += 1
		print("    tower: leap %d fails, he is %.1f m up, %d hp" % [at, h.position.y - x._base, int(h.hp)])
		await wait(1.0)
		var up: int = roundi((h.position.y - x._base) / x.UP)
		at = 0
		if up > 0:
			for i in way.size():
				if way[i][1] == up and absf(h.position.x - x.position.x + way[i][0]) < 3.0:
					at = i
					break
	await walker._go(Vector3(46, 0, 209), 2.0)


func altar() -> void:
	var a := extra("altar")
	await walker._go(a.position + Vector3(0, 0, -2.6), 0.6)
	await wait(0.3)
	await press_it()
	await until(func(): return a.on, 16.0)


func lions() -> void:
	well = lv.extras.filter(func(x): return x.id == "well")[0]
	await walker._go(well._mid + Vector3(4.5, 19, 0), 0.8)
	await to(0.0) # over the edge, from ledge to ledge
	await rest()
	print("    down in the well at %s, %d hp" % [here(), int(h.hp)])
	await up_to(2)
	await lion(0, func(): return well.beam >= 1.0)
	await lion(0, func(): return well.level_ < 0.05)
	await to(0.0)
	await up_to(1)
	await lion(1, func(): return well.level_ > 1.95)
	await up_to(2)
	await lion(0, func(): return well.level_ > 3.95)
	await up_to(4)
	await lion(2, func(): return well.level_ > 4.0)
	await to(0.0)
	await until(func(): return well.level_ > 5.95, 12.0)
	await to(1.0)
	await until(func(): return well.on or lv.tip.contains("s_interact"), 3.0)
	if not well.on:
		print("    at the top: %s, tip %s" % [here(), lv.tip])
		await press_it()
		await wait(1.0)
		await to(8.0)
	await until(func(): return well.on, 5.0)


func here() -> String:
	var p: Vector3 = h.position - well._mid
	return "%.1f, floor %.1f" % [p.x, p.y / well.FLOOR]


func rest() -> void:
	await until(func(): return h.mover.grounded(), 6.0)
	await wait(0.4)


func press_it() -> void:
	press("s_interact")
	await wait(0.06)
	press("s_interact", false)


func to(x: float) -> void:
	await walker.line(well._mid + Vector3(x, 0, 0), 0.35, 8.0)
	await rest()


## To the ledge of this floor: each leap goes over the shaft to the other side.
func up_to(floor_: int) -> void:
	for i in 14:
		var now: int = roundi((h.position.y - well._mid.y) / well.FLOOR - 0.05)
		if now >= floor_:
			break
		var side := -1.0 if now % 2 == 0 else 1.0
		var rel: float = h.position.x - well._mid.x
		if rel * side > 2.6: # on the wrong side: down to the raft and begin anew
			await to(0.0)
			continue
		if absf(rel) > 3.4:
			await to(signf(rel) * 3.5)
		var goal: Vector3 = well._mid + Vector3(side * 6.0, 0, 0)
		walker._steer(goal)
		press("s_jump")
		await wait(0.23)
		press("s_jump", false)
		await wait(0.1)
		press("s_jump")
		for k in 35:
			walker._steer(goal)
			await wait(0.033)
		press("s_jump", false)
		walker._stop()
		await rest()
	print("    wants floor %d, stands at %s" % [floor_, here()])


## Opens or shuts a lion's mouth and waits for the water.
func lion(i: int, what: Callable) -> void:
	var side: float = well.LIONS[i][1]
	await to(side * 7.5)
	var was: bool = well.open[i]
	for k in 4:
		if well.open[i] != was:
			break
		await press_it()
		await wait(0.4)
	print("    lion %d: %s at %s, tip %s" % [i, well.open[i], here(), lv.tip])
	if i == 2: # up with the water
		await to(0.0)
	await until(what, 12.0)
	await rest()
