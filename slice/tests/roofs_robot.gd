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
	if ids[0] == "l1" and not (w.get("honest") and h.position.distance_to(Vector3(43, 15.1, 162)) < 8.0): # else he goes on from the roof where he stands
		h.position = Vector3(43, 15.1, 162)
		h.mover.place(h.position)
	var i := 0
	var tries := 0
	while i < ids.size() and tries < 40:
		tries += 1
		if await _to(roofs.tops[ids[i]], roofs, ids[i]):
			i += 1
			continue
		await w.t._frames(240) # he fell, or an arrow felled him: from the roof where he stands now
		var at: String = roofs.roof_at(h.position)
		i = ids.find(at) + 1 if at in ids else 0
	w.t._check(i == ids.size(), "over the roofs to %s, %d ways, %d tries%s" % [ids[-1], ids.size(), tries, "" if i == ids.size() else " (stuck before %s at %s)" % [ids[i], h.position]])


func _on(p: Vector3, y: float) -> bool:
	return h.mover.grounded() and absf(h.position.y - y) < 3.2 and Vector2(h.position.x - p.x, h.position.z - p.z).length() < 1.4


func _to(p: Vector3, roofs: Object, id: String) -> bool:
	var t := 0
	var leapt := 0
	var here: String = roofs.roof_at(h.position)
	for r: Dictionary in roofs.d.roofs: # first to the edge that lies nearest to it, as anybody would
		if r.id == here and r.has("half") and id != here:
			var edge := Vector3(clampf(p.x, r.at[0] - r.half[0] + 0.7, r.at[0] + r.half[0] - 0.7), 0, clampf(p.z, r.at[1] - r.half[1] + 0.7, r.at[1] + r.half[1] - 0.7))
			for i in 240:
				if w._flat(edge, h.position) < 0.5 or h.position.y < p.y - 6.0:
					break
				w._steer(edge)
				await w.t._frames(2)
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
