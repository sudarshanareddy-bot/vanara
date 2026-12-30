extends RefCounted
## Goes over the roofs of Lanka with the real buttons (part=walk level=rw_ravanas_court): walks to the edge, leaps, leaps
## again in the air. What it proves: every roof can be reached from the one before it.

var w
var lv: SliceLevel
var h: SliceHero


func path(walker: Object, roofs: Object, ids: Array) -> void:
	w = walker
	lv = roofs.lv
	h = lv.hero
	for id in ids:
		var ok := false
		for i in 4: # he may miss: then he is back on the last roof
			ok = await _to(roofs.tops[id], roofs, id)
			if ok:
				break
		w.t._check(ok, "over the roofs to " + id + ("" if ok else " (he is at %s)" % h.position))


func _on(p: Vector3, y: float) -> bool:
	return h.mover.grounded() and absf(h.position.y - y) < 3.2 and Vector2(h.position.x - p.x, h.position.z - p.z).length() < 1.4


func _to(p: Vector3, roofs: Object, id: String) -> bool:
	var t := 0
	var leapt := 0
	while t < 420:
		if _on(p, p.y) or h.mover.grounded() and absf(h.position.y - p.y) < 0.2 and roofs.roof_at(h.position) == id:
			w._stop()
			await w.t._frames(4)
			return true
		w._steer(p)
		w._slay()
		var f := (p - h.position) * Vector3(1, 0, 1)
		var ahead := h.position + f.normalized() * 0.7
		if h.mover.grounded():
			leapt = 0
			if lv.world.floor_at(ahead + Vector3(0, 0.3, 0), 0.0, false).y < h.position.y - 1.0 or p.y > h.position.y + 0.5 and f.length() < 4.0:
				await w._press("s_jump", 14)
				t += 14
				leapt = 1
		elif leapt == 1 and h.vel.y < 1.0 if "vel" in h else leapt == 1:
			await w._press("s_jump", 10)
			t += 10
			leapt = 2
		await w.t._frames(2)
		t += 2
	w._stop()
	return false
