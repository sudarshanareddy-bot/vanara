extends SliceTrap
## A bundle of rocks hung over the way from two poles. The rope that holds it
## runs to a peg: cut it with E, a blow, an arrow or a thrown stone, and it
## comes down on whoever stands under it. With "wire" a trip line does it, and
## Angada's own drops by itself when a rakshasa walks beneath.

const HIGH := 4.0

var bundle: Node3D
var ropes: Node3D
var line: Node3D
var peg := Vector3.ZERO
var a := Vector3.ZERO
var b := Vector3.ZERO
var fall := -1.0


func first() -> Dictionary:
	return {"turn": 0.0, "peg": [], "wire": [], "hurts": 80.0, "dmg": 34.0, "wide": 1.8}


func title() -> String:
	return "rockfall"


func build() -> void:
	var g := SliceGoods
	var turn := deg_to_rad(d.turn)
	var side := Vector3(cos(turn), 0, -sin(turn))
	var pole := g.mat("rockpole", Color(0.5, 0.52, 0.26), 0.65) if mine else g.mat("rockpost", Color(0.3, 0.21, 0.13), 0.9)
	for s in [-1.0, 1.0]:
		var foot: Vector3 = ground(at.x + side.x * 2.1 * s, at.z + side.z * 2.1 * s)
		var head: Vector3 = at + Vector3(0, HIGH + 0.75, 0) + side * 0.35 * s
		_beam(foot - Vector3(0, 0.3, 0), head + (head - foot).normalized() * 0.5, 0.075, pole)
	ropes = Node3D.new()
	add_child(ropes)
	var tip := at + Vector3(0, HIGH + 0.75, 0)
	peg = lv.ground(d.peg) if d.peg else ground(at.x + side.x * 2.1, at.z + side.z * 2.1)
	rope(ropes, ropes.to_local(tip), ropes.to_local(at + Vector3(0, HIGH + 0.3, 0)), 0.03)
	if d.peg:
		var stake := g._turn(self, [[0.07, -0.3], [0.06, 0.55], [0.0, 0.6]], g.mat("peg", Color(0.36, 0.25, 0.15), 0.9), 7)
		stake.global_position = peg
	rope(ropes, ropes.to_local(tip), ropes.to_local(peg + Vector3(0, 0.45, 0)), 0.024)
	if d.wire:
		a = lv.ground(d.wire[0])
		b = lv.ground(d.wire[1])
		line = wire(a, b)
	bundle = Node3D.new()
	add_child(bundle)
	for i in 6:
		var r := g._rock(0.34 + 0.07 * sin(i * 2.0), i + 3, SliceLooseModels._stone(), Vector3(1.1, 0.9, 1.0))
		r.position = Vector3(cos(i * 1.26) * 0.36, 0.1 * (i % 2) - 0.1, sin(i * 1.26) * 0.36) if i < 5 else Vector3(0, 0.36, 0)
		bundle.add_child(r)
	var net := MeshInstance3D.new()
	var e := SphereMesh.new()
	e.radius = 0.72
	e.height = 1.25
	net.mesh = e
	net.material_override = preload("res://slice/traps/snare.gd")._net_mat()
	bundle.add_child(net)
	reset()


func _beam(p: Vector3, q: Vector3, r: float, m: Material) -> void:
	var s := SliceGoods._turn(self, [[r, 0.0], [r * 0.85, p.distance_to(q)], [0.0, p.distance_to(q) + 0.02]], m, 8)
	var up := (q - p).normalized()
	var side := up.cross(Vector3.FORWARD).normalized()
	s.global_transform = Transform3D(Basis(side, up, side.cross(up)), p)


func reset() -> void:
	fall = -1.0
	bundle.visible = true
	bundle.position = Vector3(0, HIGH, 0)
	ropes.visible = true
	if line:
		line.visible = true


func release() -> void:
	if state != "set":
		return
	go("sprung")
	fall = 0.0
	ropes.visible = false
	if line:
		line.visible = false
	lv.audio.play_at("swing1", at + Vector3(0, 3, 0), 2.0, 0.6)


func tick(dt: float) -> void:
	if state == "set":
		bundle.rotation = Vector3(sin(lv.elapsed * 1.3) * 0.05, 0, cos(lv.elapsed * 1.1) * 0.05)
		if line and not tripped(a, b).is_empty():
			release()
		elif mine and foes(at, 0.9).any(blunders):
			release()
		return
	if fall < 0.0:
		return
	fall += 26.0 * dt
	bundle.position.y -= fall * dt
	if bundle.position.y > 0.35:
		return
	fall = -1.0
	bundle.visible = false
	lv.ground_impact(at, 1.4)
	SliceFx.burst(lv, at + Vector3(0, 0.3, 0), "stones", Vector3.UP, 2.2)
	lv.audio.play_at("slam", at, 3.0, 0.8)
	lv.kick(0.5 if lv.hero.position.distance_to(at) < 16.0 else 0.0)
	lv.noise(at, [18.0, 1.0])
	for o in foes(at, d.wide + 0.5, 2.0):
		var off: float = Vector2(o.position.x - at.x, o.position.z - at.z).length()
		lv._hurt(o, {"dmg": d.hurts, "power": 3.0, "effect": "down", "poise": 55.0}, 1.0 if off < 1.3 else 0.6, at, o.position + Vector3(0, o.tall() * 0.8, 0))
	if hero_in(at, d.wide * 0.8, 1.4):
		lv.hero.take_hit(d.dmg, at + lv.hero.forward() * 0.1)
	for i in 3: # and three of them can be thrown
		if i < 2 or not mine:
			var p := at + Vector3(cos(i * 2.1 + 0.6), 0, sin(i * 2.1 + 0.6)) * 0.8
			if not get_meta("left", false):
				lv.loose.lay("stone", ground(p.x, p.z)).placed = false
	set_meta("left", true)


func hit(p: Vector3, r: float, what: String) -> bool:
	if state != "set":
		return false
	var top := at + Vector3(0, HIGH + 0.75, 0)
	var c := Geometry3D.get_closest_point_to_segment(p, peg + Vector3(0, 0.4, 0), top)
	if p.distance_to(c) < (0.25 if what != "blow" else 0.6) + r or p.distance_to(bundle.global_position) < 0.9 + r:
		if mine and what == "blow":
			return false
		release()
		return what != "blow"
	return false


func hand() -> Vector3:
	return peg


func reach() -> float:
	return 1.5


func disarm_time() -> float:
	return 0.35 if not mine else 0.9


func say() -> String:
	if state != "set":
		return ""
	return "Take the rockfall down again" if mine else "Cut the rope: the rocks fall"


func disarmed() -> void:
	if mine:
		return take_back()
	if lv.progress.going:
		return release()
	go("safe")
	bundle.visible = false
	ropes.visible = false
	if line:
		line.visible = false
