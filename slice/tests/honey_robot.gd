extends RefCounted
## Plays The Honey Grove with the real buttons (part=walk level=rw_honey_grove): leaps from crown to crown, waits for the
## keepers, throws combs to friends and bears. It never sets itself anywhere.

var w
var g
var lv: SliceLevel
var h: SliceHero
var hops := 0


func play(walker: Object, grove: Object, p: Dictionary) -> void:
	w = walker
	g = grove
	lv = g.lv
	h = lv.hero
	var from := lv.elapsed
	var rounds := 0
	while not g.over.get(p.step, false) and rounds < 60 and lv.elapsed - from < 600.0:
		rounds += 1
		if int(p.get("helps", 1)) in [1, 4]:
			await _bears(p)
		else:
			await _comb(p)
	w._stop()
	await w.t._frames(30)
	w.t._check(g.over.get(p.step, false), "%s: %d of %d combs, %d leaps, %.0f s, with the buttons alone%s" % [p.step, g.got[p.step], int(p.need), hops, lv.elapsed - from, "" if g.over.get(p.step, false) else " (stuck at %s in '%s', carries '%s')" % [h.position, g.here(), g.carried]])


## One leap, or up from the ground.
func _hop(n: String) -> bool:
	if g.here() == n:
		return true
	if g.here() == "":
		var stem: Vector3 = g.crowns[n].stem
		await w._go(stem + (h.position - stem).normalized() * Vector3(3.2, 0, 3.2), 0.8)
		if g.here() != "":
			return g.here() == n
		w._steer(stem)
		await w.t._frames(5)
		await w._press("s_jump")
	else:
		w._steer(g.crowns[n].perch.top)
		await w.t._frames(12)
		await w._press("s_jump")
	hops += 1
	for i in 150:
		await w.t._frames(1)
		if h.mover.perch != null and h.mover.state != "vault" and i > 10:
			break
	w._stop()
	await w.t._frames(12)
	return g.here() == n


func _to(names: Array) -> bool:
	for i in 14:
		if g.here() in names:
			return true
		var n: String = g.next_crown(names)
		if n == "":
			if g.here() == "":
				return false
			await w._press("s_dodge") # down, as the screen says, and up again over there
			await w.t._frames(70)
			continue
		if not await _hop(n):
			await w.t._frames(20)
	return false


func _loosen() -> bool:
	for i in 40: # until the keeper has gone past
		if g._listener(g.crowns[g.here()].stem).is_empty():
			break
		await w.t._frames(30)
	w._key("s_interact", true)
	for i in 110:
		await w.t._frames(1)
		if g.carried != "":
			break
	w._key("s_interact", false)
	await w.t._frames(4)
	return g.carried != ""


func _throw(p: Dictionary) -> bool:
	if g.catcher(p).is_empty():
		return false
	await w._press("s_interact")
	await w.t._frames(70)
	return true


func _comb(p: Dictionary) -> void:
	if g.carried == "":
		if not await _to(p.from.filter(func(n): return g.crowns[n].left > 0)) or not await _loosen():
			return
	if not await _throw(p):
		await _to(p.from.filter(func(n): return Vector2(g.crowns[n].perch.top.x - p.mat[0], g.crowns[n].perch.top.z - p.mat[1]).length() < g.FAR - 0.5))
		await _throw(p)


func _bears(p: Dictionary) -> void:
	var young: Array = g._young(p)
	var great: String = p.from[-1]
	if not await _to([p.from[0]]) or not await _loosen() or not await _throw(p):
		return
	await w.t._frames(130)
	for i in young.size():
		if i + 1 < young.size(): # the second comb goes with him
			await _loosen()
		if not await _hop(young[i]):
			return
		if i > 0:
			await _throw(p)
			await w.t._frames(150)
	if not await _hop(great):
		return
	await _loosen()
	await _throw(p)
