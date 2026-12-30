class_name PartsTests
extends RefCounted
## part=parts level=test_parts: the shared parts of the reworked levels, without a picture: the stage (2D), rock that
## gives no hold, a pillar that carries him, a tall gate that opens when a camp is beaten, what a save keeps of pieces.

static var t
static var lv: SliceLevel


static func secs(s: float) -> void:
	await t._frames(int(s * 60))


static func held(key: String, s: float) -> void:
	Input.action_press(key)
	await secs(s)
	Input.action_release(key)


static func run(from, level: SliceLevel) -> void:
	t = from
	lv = level
	var h := lv.hero
	h.max_hp = 9999.0
	h.hp = 9999.0
	# the pillar
	var lift := lv.pieces.of("lift")
	lv.stand_at(lift.at)
	await secs(3.0)
	t._check(absf(h.position.y - lift.top) < 0.1 and lift.top > lift.at.y + 2.0, "the pillar carries him (he %.2f, it %.2f)" % [h.position.y, lift.top])
	await secs(3.5)
	t._check(h.position.y > lift.at.y + 8.0, "to its top (%.2f m)" % (h.position.y - lift.at.y))
	# loose rock
	var foot := Vector3(-3.2, 0, 24.0)
	for x in range(-3, -30, -1):
		if lv.world.grad(x, 24.0).length() > SliceWorld.STEEP:
			foot = Vector3(x + 1.5, 0, 24.0)
			break
	lv.stand_at(foot)
	await secs(0.5)
	var low := h.position.y
	var most := low
	var into := Vector3(-1, 0, 0)
	for i in 240:
		_steer(into)
		if i % 40 == 5:
			Input.action_press("s_jump")
		if i % 40 == 9:
			Input.action_release("s_jump")
		await t._frames(1)
		most = maxf(most, h.position.y)
	_steer(Vector3.ZERO)
	t._check(lv.rock_holds(Vector3(foot.x - 2.0, low + 2, 24)) == -1, "the rock says it gives no hold")
	t._check(most - low < 5.0 and not h.mover.on_climb(), "and he does not get up it (%.1f m, %s)" % [most - low, h.mover.state])
	# the stage
	var v: Dictionary = lv.views.list[0]
	lv.stand_at(Vector3(0, 0, 55))
	await secs(1.0)
	await _go(Vector3(0, 0, 1), 1.6)
	t._check(lv.views.now.is_empty(), "walking across the stage does not turn the picture")
	lv.stand_at(Vector3(-20, 0, 62))
	await secs(1.0)
	await _go(Vector3(1, 0, 0), 1.5)
	t._check(is_same(lv.views.now, v), "coming in at its end does (%s)" % h.position)
	await secs(1.5)
	var cam := lv.cam.global_position
	await held("s_up", 0.6)
	t._check(absf((h.position - Vector3(0, 0, 62)).dot(SliceViews.ahead_of(v))) < 0.1, "he stands on the line (%.2f off)" % (h.position.z - 62.0))
	var foe: SliceDemon = lv.demons[0]
	foe.process_mode = Node.PROCESS_MODE_DISABLED
	foe.position = h.position + SliceViews.right_of(v) * 5.0 + Vector3(0, 0, 1.6)
	await secs(1.0)
	t._check(absf(foe.position.z - 62.0) < 0.3, "and so does who fights him there (%.2f off)" % (foe.position.z - 62.0))
	foe.process_mode = Node.PROCESS_MODE_INHERIT
	var x := h.position
	await held("s_right", 2.0)
	var size := lv.get_viewport().get_visible_rect().size
	var at := lv.cam.unproject_position(h.global_position + Vector3(0, 1, 0)) / size
	t._check((h.position - x).dot(SliceViews.right_of(v)) > 6.0 and at.x > 0.1 and at.x < 0.9, "right is right and the picture goes along (%s, %.1f m)" % [at, lv.cam.global_position.distance_to(cam)])
	# limits
	lv.stand_at(Vector3(0, 0, 80))
	await secs(1.0)
	t._check("double" in lv.limits.off and lv.limits.alpha > 0.5, "the place takes the double jump, and the strip shows it")
	var foot_ := h.position.y
	var high := 0.0
	Input.action_press("s_jump")
	for i in 50:
		await t._frames(1)
		if i == 14:
			Input.action_release("s_jump")
		if i == 20:
			Input.action_press("s_jump")
		high = maxf(high, h.position.y - foot_)
	Input.action_release("s_jump")
	t._check(high < 2.6 and lv.limits._shake + lv.limits._left > 0.0 and lv.limits._no == "double", "a second jump does not come, and he is told (%.1f m)" % high)
	await secs(0.5)
	x = h.position
	Input.action_press("s_dodge")
	await secs(0.5)
	Input.action_release("s_dodge")
	t._check(h.position.distance_to(x) < 1.0, "nor does the dash (%.1f m)" % h.position.distance_to(x))
	lv.stand_at(Vector3(0, 0, 90))
	await secs(1.0)
	t._check(lv.limits.off.is_empty(), "outside all is free again")
	# the gate
	var gate := lv.pieces.of("gate")
	t._check(not gate.on, "the gate is shut while its camp stands")
	for d in lv.demons:
		if d.group == "guards":
			d.hurt(9999.0, h.position, 0.0) if d.has_method("hurt") else d.take_hit(9999.0, Vector3.ZERO)
	await secs(4.0)
	if not "guards" in lv.camps_broken:
		lv.camps_broken.append("guards")
		await secs(3.0)
	t._check(gate.on and gate.up > 0.9, "and opens when it is beaten")
	# the save
	lv.pieces.pull(lv.pieces.of("lever"))
	var m: Dictionary = JSON.parse_string(JSON.stringify(lv.pieces.memory()))
	lv.pieces.pull(lv.pieces.of("lever"))
	gate.up = 0.0
	lv.pieces.recall(m)
	t._check(lv.pieces.of("lever").pulled and gate.up > 0.9, "a save keeps the lever pulled and the gate open")


static func _steer(way: Vector3) -> void:
	var s := Vector2(way.dot(lv.views.right()), way.dot(lv.views.ahead()))
	for q in [["s_right", s.x], ["s_left", -s.x], ["s_up", s.y], ["s_down", -s.y]]:
		if q[1] > 0.05:
			Input.action_press(q[0], q[1])
		else:
			Input.action_release(q[0])


static func _go(way: Vector3, s: float) -> void:
	for i in int(s * 60):
		_steer(way)
		await t._frames(1)
	_steer(Vector3.ZERO)
