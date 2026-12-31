extends RefCounted
## The robot's way through Indrajit's four rings with the real buttons: he walks to every place, his foes fight back, nothing is set.
## What he does is what rings_live.gd does, without its help.

const PLAN := preload("res://slice/tests/rings_live.gd").PLAN
var w: Variant
var t: Node
var lv: SliceLevel
var h: SliceHero


func solve(walker: Variant, m: SliceTask) -> Variant:
	w = walker
	t = w.t
	lv = w.lv
	h = lv.hero
	var some := lv.extras.filter(func(x): return x.d.do == "fed_posts" and m.id in x.d.opens)
	if some.is_empty():
		return false
	var a: Variant = some[0]
	await w._go(lv.ground(m.d.entry), 2.0)
	await w._go(lv.ground(m.d.area), 7.0)
	await w._slay_all(lv.demons)
	for tries in 6: # whoever is disturbed begins again
		if a.on:
			break
		if PLAN[a.id].hold and not a.wagon.held:
			await hold_wagon(a)
		for f: int in PLAN[a.id].walls:
			if a.feeds[f].open:
				var p: Vector3 = (a.posts[a.feeds[f].a].at + a.posts[a.feeds[f].b].at) * 0.5
				await w._go(p + ((h.position - p) * Vector3(1, 0, 1)).normalized() * 5.0, 1.0)
				await stone(p, 0.6)
				await t._frames(50)
		for i: int in PLAN[a.id].blows:
			await strike(a, i)
		await t._frames(80)
		print("    %s try %d: burning %s, threads open %s, wagon held %s, stones %d" % [a.id, tries + 1, a.burning(), a.feeds.map(func(f): return f.open), a.wagon.get("held"), lv.gifts.stones_used()])
	return true


## The power button, pointed there (as with the mouse), the strike button held for a wall.
func stone(at: Vector3, secs: float) -> void:
	w._stop()
	await w._press("s_gift", 2)
	if not lv.gifts.aim.on:
		lv.gifts.choose_aim()
	lv.gifts.aim.fixed = lv.gifts.aim.on_top(at)
	await t._frames(4)
	Input.action_press("s_attack")
	await t._frames(3 + int(secs * 60))
	Input.action_release("s_attack")
	await t._frames(6)
	lv.gifts.aim.fixed = Vector3.INF


func hold_wagon(a: Variant) -> void:
	var mid := Vector3(a.d.wagon.mid[0], 0, a.d.wagon.mid[1])
	var best := 0.0
	var most := -INF
	for i in 60: # where on its round it is far from every post, and near to him
		var p: Vector3 = a._way(i / 60.0)
		var far := INF
		for q in a.posts:
			far = minf(far, w._flat(q.at, p))
		var good: float = minf(far, 11.0) * 3.0 - w._flat(p, h.position) * 0.2
		if good > most:
			most = good
			best = i / 60.0
	var spot: Vector3 = a._way(best)
	await w._go(spot + (spot * Vector3(1, 0, 1) - mid).normalized() * 3.5, 0.8)
	w._stop()
	for i in 3000:
		var gone: float = fposmod(best - a.wagon.k, 1.0) * a._round_long()
		if gone > 4.0 and gone < 6.5:
			await stone(spot, 0.05)
			break
		await t._frames(1)
	await t._frames(150)


func strike(a: Variant, i: int) -> void:
	var p: Vector3 = a.posts[i].at
	for tries in 6:
		if not a.posts[i].lit:
			return
		await w._go(p, 1.9)
		w._steer(p)
		await t._frames(3)
		w._stop()
		await w._press("s_attack")
		await t._frames(24)
