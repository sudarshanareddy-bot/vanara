extends RefCounted
## part=own file=champion_tests level=<id> step=<champion step>: a sub boss in the open: no wall, he follows, waits and mends, lets go.

var t: Node
var lv: SliceLevel


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	var h := lv.hero
	var id := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("step="):
			id = a.substr(5)
	for m in lv.missions: # everything before him is done
		if m.id == id:
			break
		m.done = true
	var m: SliceTask = lv.missions.filter(func(q): return q.id == id)[0]
	var at := Vector3(m.d.boss.at[0], 0, m.d.boss.at[1])
	_put(at + Vector3(0, 0, -5))
	h.max_hp = 99999.0
	h.hp = h.max_hp
	for i in 600:
		await t._frames(1)
		if lv.champion != null:
			break
	t._check(lv.champion != null, "he comes")
	if lv.champion == null:
		return
	t._check(lv.world.ring_r == 0.0 and lv.arena.wall == null and h.input_enabled and lv.boss.visible, "no wall, no film, Angada keeps his hands")
	await t._frames(120)
	var b: SliceDemon = lv.boss
	b.hp = b.max_hp * 0.9
	var ring: float = lv.arena.ring_r
	_put(at + Vector3(0, 0, -(ring + 5.0)))
	var far := 0.0
	for i in 900:
		await t._frames(1)
		h.hp = h.max_hp
		far = maxf(far, Vector2(b.position.x - at.x, b.position.z - at.z).length())
	t._check(far > ring - 3.0, "he comes after him out of his ground (%.1f m, ring %.1f)" % [far, ring])
	_put(at + Vector3(0, 0, -(ring + 16.0)))
	var was: float = b.hp
	for i in 1200:
		await t._frames(1)
		h.hp = h.max_hp
	t._check(is_instance_valid(b) and Vector2(b.position.x - at.x, b.position.z - at.z).length() < 4.0, "left alone he goes home")
	t._check(b.hp > was, "and mends (%.0f to %.0f)" % [was, b.hp])
	_put(at + Vector3(0, 0, -52.0))
	await t._frames(90)
	t._check(lv.stage == "roam" and lv.champion == null, "very far away the fight is over")
	_put(at + Vector3(0, 0, -5))
	await t._frames(90)
	t._check(lv.champion != null, "he comes back, and the fight begins again")


func _put(p: Vector3) -> void:
	p.y = lv.height_at(p.x, p.z)
	lv.hero.position = p
	lv.snap_camera()
