extends SliceTrap
## A trip line across the way, and a trunk that rolls down when it is touched.
## Jump over it, or step over the line crouching. Any blow or stone at the
## stakes that hold the trunk lets it go: at whoever stands below.

const R := 0.42

var a := Vector3.ZERO ## the two ends of the line
var b := Vector3.ZERO
var line: Node3D
var trunk: Node3D
var props: Node3D
var top := Vector3.ZERO
var end := Vector3.ZERO
var speed := 0.0
var gone := 0.0
var struck: Array = []


func first() -> Dictionary:
	return {"wire": [], "from": [0, 0], "to": [0, 0], "dmg": 28.0, "hurts": 45.0, "fast": 11.0, "long": 3.4}


func title() -> String:
	return "rolling log"


func build() -> void:
	a = lv.ground(d.wire[0]) if d.wire else at
	b = lv.ground(d.wire[1]) if d.wire else at
	if d.wire:
		at = (a + b) * 0.5
		position = at
		line = wire(a, b)
	top = lv.ground(d.from)
	end = lv.ground(d.to)
	trunk = Node3D.new()
	add_child(trunk)
	var g := SliceGoods
	var bark := g.mat("trapbark", Color(0.31, 0.21, 0.13), 0.95)
	var half: float = d.long * 0.5
	var m := g._turn(trunk, [[0.0, -half], [R * 0.95, -half], [R, -half * 0.6], [R * 0.93, 0.0], [R, half * 0.5], [R * 0.9, half], [0.0, half]], bark, 13)
	m.rotation.z = PI / 2
	for s in [-1.0, 1.0]:
		for q in [[R * 0.92, 0.0, Color(0.78, 0.58, 0.33)], [R * 0.6, 0.004, Color(0.6, 0.41, 0.22)], [R * 0.3, 0.008, Color(0.74, 0.54, 0.3)]]:
			var cut := g._turn(trunk, [[0.0, 0.0], [q[0], 0.0]], g.mat("trapcut%s" % q[0], q[2], 0.85), 13)
			cut.rotation.z = -PI / 2 * s
			cut.position.x = (half + 0.002 + q[1]) * s
		# iron bands with points: a rakshasa made this
		var iron := g.mat("trapiron", Color(0.2, 0.19, 0.2), 0.45, 0.8)
		var band := g._turn(trunk, [[R, -0.07], [R * 1.05, -0.06], [R * 1.05, 0.06], [R, 0.07]], iron, 13)
		band.rotation.z = PI / 2
		band.position.x = half * 0.62 * s
		for i in 7:
			var sp := g._turn(trunk, [[0.045, 0.0], [0.0, 0.2]], iron, 6)
			sp.position = Vector3(half * 0.62 * s, 0, 0) + Vector3(0, R, 0).rotated(Vector3.RIGHT, TAU * i / 7.0)
			sp.rotation.x = TAU * i / 7.0
	props = Node3D.new()
	add_child(props)
	var way := (end - top) * Vector3(1, 0, 1)
	way = way.normalized()
	var side := way.cross(Vector3.UP)
	for s in [-1.0, 1.0]:
		var peg := g._turn(props, [[0.06, -0.3], [0.05, 0.75], [0.0, 0.8]], g.mat("peg", Color(0.36, 0.25, 0.15), 0.9), 7)
		peg.global_position = ground_at(top + way * (R + 0.12) + side * s * half * 0.55)
	if line and minf(a.distance_to(top), b.distance_to(top)) < 9.0: # else it runs hidden in the grass
		var peg_top := ground_at(top + way * (R + 0.12) + side * half * 0.55) + Vector3(0, 0.6, 0)
		rope(props, props.to_local(peg_top), props.to_local((a if a.distance_to(peg_top) < b.distance_to(peg_top) else b) + Vector3(0, 0.26, 0)), 0.014)
	reset()


func ground_at(p: Vector3) -> Vector3:
	return Vector3(p.x, lv.height_at(p.x, p.z), p.z)


func _face() -> void:
	var way := (end - top) * Vector3(1, 0, 1)
	trunk.rotation = Vector3(0, atan2(way.x, way.z), 0)


func reset() -> void:
	trunk.visible = true
	trunk.global_position = ground_at(top) + Vector3(0, R, 0)
	_face()
	props.visible = true
	if line:
		line.visible = true
	speed = 0.0
	gone = 0.0
	struck.clear()


func release() -> void:
	if state != "set":
		return
	go("sprung")
	props.visible = false
	if line:
		line.visible = false
	speed = 2.0
	lv.audio.play_at("slam", top, -2.0, 1.3)
	SliceFx.burst(lv, top + Vector3(0, 0.3, 0), "chips", Vector3.UP, 1.2)
	lv.noise(top, [17.0, 0.9])


func tick(dt: float) -> void:
	if state == "set":
		if line and lv.hero.position.distance_to(at) < FAR + 20.0 and not tripped(a, b).is_empty():
			lv.hud.toast("A trip line! Jump the log  [s_jump]") if lv.hero.position.distance_to(at) < 3.0 else null
			release()
		return
	if state != "sprung" or not trunk.visible:
		return
	var way := (end - top) * Vector3(1, 0, 1)
	var long := way.length()
	way = way.normalized()
	speed = move_toward(speed, float(d.fast), 9.0 * dt)
	var was := gone
	gone += speed * dt
	var p := top + way * gone
	var y := lv.height_at(p.x, p.z) + R
	var old := trunk.global_position.y
	y = maxf(y, old - 9.0 * dt) # over a lip it flies a little
	trunk.global_position = Vector3(p.x, y, p.z)
	trunk.rotate_object_local(Vector3.RIGHT, speed * dt / R)
	if int(gone / 1.4) != int(was / 1.4):
		SliceFx.burst(lv, trunk.global_position - Vector3(0, R * 0.8, 0), "dust", Vector3.UP, 0.9)
		lv.audio.play_at("step", p, 2.0, 0.45)
		lv.kick(0.06 if lv.hero.position.distance_to(p) < 14.0 else 0.0)
	_sweep(way)
	var c := lv.world.collide(p, 0.3)
	if gone >= long or gone > 3.0 and c.n != Vector3.ZERO and c.n.dot(way) < -0.6:
		_rest()


func _sweep(way: Vector3) -> void:
	var half: float = d.long * 0.5
	var p := trunk.global_position
	var side := way.cross(Vector3.UP)
	var under := func(q: Vector3, r: float) -> bool:
		var to := q - p
		return absf(to.dot(way)) < R + r and absf(to.dot(side)) < half + r * 0.5 and q.y < p.y + R * 0.55 and q.y > p.y - R - 1.0
	var h := lv.hero
	if not h in struck and not h.dead and h.caught == null and under.call(h.position, 0.3):
		struck.append(h)
		if h.take_hit(d.dmg, p - way):
			h.mover.shove(way * 1.2)
			h.play_action("Hit_Knockback", 1.6, 0.05)
			h.land_lock = 0.55
			lv.kick(0.5)
	for o in lv.demons.duplicate():
		if is_instance_valid(o) and not o.dead and not o in struck and o.group != "boss" and o.state != "dormant" and under.call(o.position, o.radius):
			struck.append(o)
			lv._hurt(o, {"dmg": d.hurts, "power": 3.0, "effect": "down", "poise": 30.0}, 1.0, p - way, o.position + Vector3(0, 0.6, 0))
			lv.hitstop(0.05)
			speed *= 0.93


func _rest() -> void:
	var p := trunk.global_position
	SliceFx.burst(lv, p, "chips", Vector3.UP, 2.0)
	SliceFx.burst(lv, p, "dust", Vector3.UP, 1.5)
	lv.audio.play_at("slam", p, 0.0, 1.0)
	trunk.visible = false
	# it breaks; one good piece is left to throw
	if not get_meta("left", false):
		set_meta("left", true)
		var th := lv.loose.lay("log", ground_at(p))
		th.turn = trunk.rotation.y


func hit(p: Vector3, r: float, what: String) -> bool:
	if state != "set":
		return false
	if Vector2(p.x - top.x, p.z - top.z).length() < 1.7 + r and absf(p.y - top.y) < 1.6:
		release()
		return what != "blow"
	return false


func hand() -> Vector3:
	var h := lv.hero.position
	var c := Geometry3D.get_closest_point_to_segment(h, a, b)
	return top if top.distance_to(h) < c.distance_to(h) else c


func say() -> String:
	if state != "set":
		return ""
	return "Let the log roll" if hand() == top else "Untie the trip line"


func disarmed() -> void:
	if lv.hero.position.distance_to(top) < 2.6 and lv.progress.going:
		return release()
	go("safe")
	if line:
		line.visible = false
