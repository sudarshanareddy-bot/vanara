class_name SliceAlarmBell
extends SliceExtra
## A great bell that calls the garrison. It hangs from a beam between two posts and swings; its rope is tied to a peg.
## A blow on the peg lets the rope go, and the bell falls on whoever stands under it.
##   "at": [x, z] where it hangs, "foot": the floor the posts stand on, "high": the beam above it, "lands": how high the floor lies under the bell,
##   "yaw": which way the beam runs (0: along x), "span": half its length, "peg": [x, z], "when": facts from which on it rings

var bell: Node3D
var rope: MeshInstance3D
var _clang := 1.0
var _swing := 0.0
var _fall := -1.0
var _peg := Vector3.ZERO
var _y0 := 0.0


func first() -> Dictionary:
	return {"foot": 0.0, "high": 5.0, "lands": 0.0, "yaw": 0.0, "span": 2.4, "peg": [0, 0], "when": [], "size": 1.0, "hint": "Strike the peg that holds the rope"}


func begin() -> void:
	position = Vector3.ZERO # everything here is measured from the middle of the land
	var at := Vector3(d.at[0], d.foot, d.at[1])
	var turn := deg_to_rad(float(d.yaw))
	var span: float = d.span
	var c := SliceCarver.new()
	for s in [-1.0, 1.0]:
		SliceOrnate.pillar(c, Vector3(s * span, 0, 0), d.high, 0.34, 1.0)
		var p := Vector2(s * span, 0).rotated(-turn)
		lv.world.add_box(Vector2(at.x, at.z) + p, Vector2(0.36, 0.36), turn, at.y - 0.2, at.y + d.high)
	c.box(Vector3(0, d.high, 0), Vector3(span * 2.0 + 1.2, 0.5, 0.6), "vine", false, true, true)
	SliceOrnate.shala(c, Vector3(0, d.high + 0.5, 0), span * 2.0 + 0.6, 1.1, 1.3, 1.0)
	var m := MeshInstance3D.new()
	m.mesh = c.mesh()
	m.material_override = SliceOrnate.stone("lanka", lv)
	m.position = at
	m.rotation.y = turn
	add_child(m)
	bell = Node3D.new()
	add_child(bell)
	_y0 = at.y + d.high - 0.1
	bell.position = Vector3(at.x, _y0, at.z)
	bell.rotation.y = turn
	bell.set_meta("hangs", true)
	var b := SliceCarver.new()
	var k: float = d.size
	b.turned([[0.95 * k, -2.1 * k], [1.0 * k, -2.05 * k, "beads", 1.0], [0.92 * k, -1.85 * k], [0.8 * k, -1.6 * k, "vine", 1.0], [0.66 * k, -1.2 * k], [0.6 * k, -0.85 * k, "petals", 1.0], [0.46 * k, -0.6 * k], [0.16 * k, -0.5 * k], [0.12 * k, 0.0]], 20)
	var bm := MeshInstance3D.new()
	bm.mesh = b.mesh()
	bm.material_override = SliceOrnate.stone("bronze", lv)
	bell.add_child(bm)
	SliceTask._rod(Vector3(0, -0.7 * k, 0), Vector3(0, -2.2 * k, 0), 0.06, SliceArsenal._mat(Color(0.2, 0.13, 0.07), 0.5, 0.8), bell)
	_peg = Vector3(d.peg[0], d.get("peg_foot", d.foot), d.peg[1])
	var g := SliceCarver.new()
	g.turned([[0.34, 0.0], [0.34, 0.15], [0.16, 0.25, "petals", 1.0], [0.14, 0.95], [0.26, 1.0, "beads", 1.0], [0.2, 1.12], [0.0, 1.14]], 12)
	var gm := MeshInstance3D.new()
	gm.mesh = g.mesh()
	gm.material_override = SliceOrnate.stone("bronze", lv)
	gm.position = _peg
	add_child(gm)
	lv.world.add_box(Vector2(_peg.x, _peg.z), Vector2(0.2, 0.2), 0.0, _peg.y - 0.1, _peg.y + 1.1)
	# up over the end of the beam, and down to the peg
	rope = MeshInstance3D.new()
	add_child(rope)
	var knot := Vector3(at.x, 0, at.z) + Vector3(span + 0.4, 0, 0).rotated(Vector3.UP, turn)
	var other := Vector3(at.x, 0, at.z) - Vector3(span + 0.4, 0, 0).rotated(Vector3.UP, turn)
	if other.distance_to(_peg) < knot.distance_to(_peg):
		knot = other
	knot.y = at.y + d.high + 0.35
	var mat := SliceArsenal._mat(Color(0.55, 0.42, 0.25), 0.95)
	SliceTask._rod(knot, _peg + Vector3(0, 0.8, 0), 0.05, mat, rope)
	SliceTask._rod(knot, Vector3(at.x, at.y + d.high + 0.35, at.z), 0.05, mat, rope)


func rings() -> bool:
	return not on and _fall < 0.0 and lv.story.holds(d.when)


func tick(dt: float) -> void:
	if rings():
		_swing += dt
		bell.rotation.x = 0.35 * sin(_swing * 2.9)
		_clang -= dt
		if _clang <= 0.0:
			_clang = 1.083
			lv.audio.play_at("bell", bell.global_position, 6.0, 0.55)
		if lv.hero.position.distance_to(_peg) < 3.4:
			lv.tip = "[s_attack]  " + d.hint
	elif _fall >= 0.0:
		var was := bell.position.y
		_fall += dt
		var floor_: float = d.lands + 2.05 * float(d.size)
		bell.position.y = maxf(floor_, _y0 - 9.0 * _fall * _fall)
		if bell.position.y <= floor_:
			if was > floor_:
				_lands()
			bell.rotation.x = lerpf(bell.rotation.x, 0.0, clampf(dt * 9.0, 0, 1))
			if _fall > 2.5:
				_fall = -1.0


func _lands() -> void:
	var at := Vector3(bell.position.x, d.lands, bell.position.z)
	lv.audio.play_at("bell", at, 8.0, 0.3)
	lv.audio.play_at("slam", at, 5.0, 0.5)
	if lv.hero.position.distance_to(at) < 25.0:
		lv.kick(1.0)
	SliceFx.burst(lv, at + Vector3(0, 0.4, 0), "dust", Vector3.UP, 3.0)
	for x in lv.demons.duplicate(): # no type here: one of them may be gone already
		if is_instance_valid(x) and Vector2(x.position.x - at.x, x.position.z - at.z).length() < 3.6 and absf(x.position.y - at.y) < 3.0:
			x.take_hit(160.0, at, 2.5)
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.8, 0.8) * float(d.size), 0.0, at.y - 0.2, at.y + 2.0 * float(d.size))


func let_go() -> void:
	if on or _fall >= 0.0:
		return
	_fall = 0.0
	rope.visible = false
	lv.audio.play_at("click", _peg, 6.0, 0.4)
	SliceFx.burst(lv, _peg + Vector3(0, 0.9, 0), "dust", Vector3.UP, 0.8)
	finish()


func struck(h: SliceHero, _c: Dictionary) -> void:
	if lv.story.holds(d.when) and h.position.distance_to(_peg) < 2.7:
		let_go()


func sign_at() -> Vector3:
	for x in lv.extras: # the way there may be one ledge after the other: the sign goes ahead of him
		if x.has_method("next_on"):
			for step in d.get("opens", []):
				var to: Vector3 = x.next_on(step)
				if to != Vector3.INF:
					return to
	return _peg + Vector3(0, 1.6, 0)


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		rope.visible = false
		bell.position.y = d.lands + 2.05 * float(d.size)


func robot(w: Object, m: SliceTask) -> bool:
	if m.d.type != "solve" or not m.id in d.get("opens", []):
		return false
	for i in 200: # on a roof the way is open and level
		if lv.hero.position.distance_to(_peg) < 1.7:
			break
		if d.foot > 3.0:
			w._steer(_peg)
			w._slay()
			await w.t._frames(3)
		else:
			await w._go(_peg, 1.6)
	w._stop()
	for i in 12:
		if on:
			break
		lv.hero.facing = atan2(_peg.x - lv.hero.position.x, _peg.z - lv.hero.position.z)
		await w._press("s_attack")
		await w.t._frames(25)
	return true
