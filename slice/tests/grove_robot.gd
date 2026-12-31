extends RefCounted
## Goes through Sita's grove from crown to crown with the real buttons (slice/extras/grove_watch.gd): waits until no
## lamp is near, turns towards the next tree, leaps.


func path(w: Object, watch: Object, way: Array) -> void:
	var h: SliceHero = w.h
	var caught := 0
	for q: Array in way:
		var at: Vector3 = watch.global_position + Vector3(q[0], 0, q[1])
		var ok := false
		for go in 900:
			if h.mover.perch and Vector2(h.position.x - at.x, h.position.z - at.z).length() < 4.5:
				ok = true
				break
			w._steer(at)
			await w.t._frames(3)
			if h.mover.grounded() and watch.clear(h.position, at):
				await w._press("s_jump", 10)
				for i in 60:
					w._steer(at)
					await w.t._frames(2)
					if h.mover.grounded() or watch._back >= 0.0:
						break
				if watch._back >= 0.0:
					caught += 1
					await w.t._frames(60)
		w._stop()
		w.t._check(ok, "from tree to tree to %s%s" % [q, "" if ok else " (he is at %s)" % (h.position - watch.global_position)])
		if not ok:
			break
		await w.t._frames(20)
	print("    seen %d times" % caught)
