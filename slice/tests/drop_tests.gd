extends RefCounted
## Out of a tree onto a guard: the drop, a big one who only reels, the way back up, and
## how a blow throws him out of his seat.
##   tools/check.sh drops:mango_groves

var t: Node
var lv: SliceLevel
var h: SliceHero


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	h = lv.hero
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()
	lv.trail.clear()
	h.max_hp = 1000.0
	h.hp = 1000.0
	await _wait(1.5)
	var p := _tree()
	t._check(p != null, "a tree with open ground round it")
	if p == null:
		return
	for kind in ["grunt", "walks", "big"]:
		await _drop(p, kind)
	await _thrown(p)


func _wait(sec: float) -> void:
	for i in int(sec * 60):
		await t.get_tree().process_frame


func _tree() -> SliceWorld.Perch:
	for p: SliceWorld.Perch in lv.world.perches:
		var high := p.top.y - p.foot.y
		if high < 5.0 or high > 11.0 or p.kind == "dead":
			continue
		var level_ := true
		for i in 8:
			var q := p.foot + Vector3(sin(TAU * i / 8.0), 0, cos(TAU * i / 8.0)) * 3.6
			if absf(lv.world.height(q.x, q.z) - p.foot.y) > 0.8 or lv.world.floor_at(q + Vector3(0, 3, 0), 0.4, false).y > lv.world.height(q.x, q.z) + 0.3:
				level_ = false
		if level_:
			return p
	return null


func _sit(p: SliceWorld.Perch) -> void:
	Engine.time_scale = 1.0
	h.invuln = 0.0
	h.takedown = {}
	h.mover.place(p.top)
	h.mover._sit(p)
	h.facing = 0.0
	await _wait(0.6)


func _drop(p: SliceWorld.Perch, kind: String) -> void:
	await _sit(p)
	# counted from his seat, as the game does: the top of a tree may lean metres away from its foot
	var over := Vector3(p.top.x, 0, p.top.z)
	var in_ := (p.foot - p.top) * Vector3(1, 0, 1)
	var at := over + (in_.normalized() * 2.57 if in_.length() > 0.5 else Vector3(0.6, 0, 2.5))
	at.y = lv.world.height(at.x, at.z)
	var d := lv._spawn("captain" if kind == "big" else "grunt", at, "t", false)
	d.looks = [0.0]
	d.stand_guard()
	if kind == "big":
		d.max_hp = 400.0
		d.hp = 400.0
	if kind == "grunt": # a little way off he is not underneath: no mark, no words
		d.position = over + (at - over).normalized() * 5.2
		d.position.y = lv.world.height(d.position.x, d.position.z)
		await _wait(0.4)
		t._check(h._silent_prey().is_empty() and not lv.canopy._prey.visible and not "takedown" in lv.tip, "5.2 m aside: nothing is offered (%s)" % lv.tip)
		d.position = at
	await _wait(0.2)
	var q := h._silent_prey()
	if kind != "walks":
		await _wait(0.2)
		t._check(lv.canopy._prey.visible and "[s_interact] or [s_attack]" in lv.tip, "%s: he is marked, and the words name both buttons (%s)" % [kind, lv.tip])
	t._check(not q.is_empty() and q.d == d, "%s: he can be dropped on from %.1f m up, %.1f m aside" % [kind, p.top.y - at.y, 2.57])
	if q.is_empty():
		d.queue_free()
		lv.demons.erase(d)
		return
	h._begin_takedown(q)
	var hit := -1.0
	var gap := 0.0
	for i in 180:
		if kind == "walks" and not d.dead:
			d.position += Vector3(1.6 / 60.0, 0, 0)
		await t.get_tree().process_frame
		if hit < 0.0 and h.takedown.get("step", 0) == 1:
			hit = i / 60.0
			gap = Vector2(h.position.x - d.position.x, h.position.z - d.position.z).length()
		if hit >= 0.0 and h.takedown.is_empty() and h.mover.grounded():
			t._check(i / 60.0 - hit < 0.7, "%s: %.2f s after the blow he is free again" % [kind, i / 60.0 - hit])
			break
	t._check(hit > 0.0 and hit < 1.6 and gap > 0.25 and gap < 1.5, "%s: he comes down beside him, not in him (%.2f s, %.2f m)" % [kind, hit, gap])
	if kind == "big":
		t._check(not d.dead and d.state == "dazed", "big: he only reels (%s, %.0f of %.0f)" % [d.state, d.hp, d.max_hp])
	else:
		t._check(d.dead, "%s: one blow was enough" % kind)
	Engine.time_scale = 1.0
	await _wait(0.1)
	t._check(h.mover.home() == p, "%s: the tree waits for him" % kind)
	h.jump(Vector3(0, 0, 1) if kind == "walks" else Vector3.ZERO)
	await _wait(1.4)
	t._check(h.mover.perch == p, "%s: one jump and he is up again (%s)" % [kind, h.mover.state])
	if is_instance_valid(d):
		d.queue_free()
	lv.demons.erase(d)


func _thrown(p: SliceWorld.Perch) -> void:
	await _sit(p)
	h.take_hit(4.0, p.top + Vector3(0, 0, 8))
	await _wait(0.1)
	t._check(h.mover.perch == p, "a scratch does not move him")
	h.invuln = 0.0
	h.take_hit(20.0, p.top + Vector3(0, 0, 8))
	await _wait(0.1)
	t._check(h.mover.perch == null and h.action == "Thrown_Off", "a hard blow throws him out of the tree")
	for i in 180:
		await t.get_tree().process_frame
		if h.mover.grounded():
			break
	t._check(h.mover.grounded() and h.position.y < p.top.y - 3.0 and h.position.z < p.top.z, "he lands below, away from the blow (%.1v from the seat)" % (h.position - p.top))
