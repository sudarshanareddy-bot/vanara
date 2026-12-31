extends RefCounted
## The robot's way through the three lines of The Waking Giant with the real buttons: he walks to where the line is and takes a runner by the arm.

var w: Variant
var t: Node
var lv: SliceLevel
var h: SliceHero


func solve(walker: Variant, m: SliceTask) -> Variant:
	w = walker
	t = w.t
	lv = w.lv
	h = lv.hero
	for x in lv.extras:
		if x.d.do == "hold_line" and m.id in x.d.opens:
			await line(x)
			return true
	return false


func line(x: Variant) -> void:
	await w._go(x.place(0, -2.0), 1.0)
	var began: float = lv.elapsed
	var tries := 0
	while not x.on and lv.elapsed - began < 200.0:
		var g: Array = x.gaps(true)
		if g.is_empty() or x.men.any(func(q): return q.state == "comes"):
			w._stop()
			await t._frames(6)
			continue
		tries += 1
		var q: Array = g[-1] if tries % 2 else g[0]
		var half: float = x.d.wide * 0.5
		var u: float = q[0] + 3.0 if q[0] > -half + 0.5 or x._fast().size() < 3 else q[1] - 3.0 # beside what already stands
		await take(x, minf(u, q[1] - 0.4) if u > q[0] else u)
	w._stop()
	print("    %s: %s after %d s, %d times asked" % [x.id, "stands" if x.on else "does not stand", lv.elapsed - began, tries])


func take(x: Variant, u: float) -> void:
	var from: float = lv.elapsed
	var n: int = x.men.size()
	while not x.on and lv.elapsed - from < 14.0:
		var to: Vector3 = x.place(u, -2.0)
		for r in x.runs: # who comes by there
			if r.v > -7.0 and r.v < 1.0 and absf(r.u - u) < 2.4:
				to = x.place(r.u + 0.7, clampf(r.v + 1.5, -5.0, 1.0))
				break
		if w._flat(to, h.position) > 0.5:
			w._steer(to)
		else:
			w._stop()
		if not x._pick.is_empty() and absf(x._pick.u - u) < 2.6:
			await w._press("s_interact", 2)
			if x.men.size() > n:
				w._stop()
				return
		await t._frames(2)
	w._stop()
