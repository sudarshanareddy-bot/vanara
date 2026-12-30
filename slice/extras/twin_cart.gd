extends SliceExtra
## A heavy stone cart on two rails that needs two to push it: Angada at one handle, the twin (or he) at the other, both
## while [s_interact] is held. At its end it stands fast and is a step to a place that was too high.
##   {"do": "twin_cart", "id", "at": [x, z], "to": [x, z], "high": 2.4}

const HALF := Vector2(1.5, 1.3) ## across the way, along it
const PACE := 1.5

var way := Vector3.BACK
var long := 1.0
var gone := 0.0
var _box: SliceWorld.Box
var _body: Node3D
var _wheels: Array[Node3D] = []
var _creak := 0.0


func first() -> Dictionary:
	return {"high": 2.4, "to": [0, 0]}


func keeps_clear(x: float, z: float) -> bool:
	return Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(d.at[0], d.at[1]), Vector2(d.to[0], d.to[1])).distance_to(Vector2(x, z)) < 4.0


## The rails lie level.
func shape(w: SliceWorld) -> void:
	var row := w.wide + 1
	var a := Vector2(d.at[0], d.at[1])
	var b := Vector2(d.to[0], d.to[1])
	var y := w.heights[(int(a.y) - w.z0) * row + int(a.x) - w.x0]
	for j in range(maxi(0, int(minf(a.y, b.y)) - w.z0 - 6), mini(w.deep, int(maxf(a.y, b.y)) - w.z0 + 6) + 1):
		for i in range(maxi(0, int(minf(a.x, b.x)) - w.x0 - 6), mini(w.wide, int(maxf(a.x, b.x)) - w.x0 + 6) + 1):
			var p := Vector2(w.x0 + i, w.z0 + j)
			var far := p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))
			var k := j * row + i
			if absf(w.heights[k] - y) < 1.5:
				w.heights[k] = lerpf(y, w.heights[k], smoothstep(2.0, 3.4, far))


func begin() -> void:
	var to := lv.ground(d.to) - position
	to.y = 0.0
	long = to.length()
	way = to / long
	rotation.y = atan2(way.x, way.z)
	var m := SliceMason.new()
	for s in [-0.95, 0.95]: # rails of stone with bronze let into them
		m.box("deep", Vector3(s, -0.25, long * 0.5), Vector3(0.6, 0.31, long + 3.4))
		m.box("bronze", Vector3(s, 0.05, long * 0.5), Vector3(0.16, 0.05, long + 3.2))
	m.put(self)
	_body = Node3D.new()
	add_child(_body)
	var h: float = d.high
	m.box("stone", Vector3(0, 0.62, 0), Vector3(HALF.x * 2, 0.35, HALF.y * 2))
	m.box("pale", Vector3(0, 0.95, 0), Vector3(HALF.x * 1.86, 0.16, HALF.y * 1.86))
	m.box("stone", Vector3(0, 1.1, 0), Vector3(HALF.x * 1.7, h - 1.4, HALF.y * 1.7))
	m.box("pale", Vector3(0, h - 0.32, 0), Vector3(HALF.x * 2, 0.32, HALF.y * 2))
	for side in 4: # a lotus on every side
		var b := Basis(Vector3.UP, side * PI / 2) * Basis(Vector3.RIGHT, PI / 2)
		m.at = Transform3D(b, Basis(Vector3.UP, side * PI / 2) * Vector3(0, 0, (HALF.y if side % 2 == 0 else HALF.x) * 0.85 + 0.02) + Vector3(0, 1.1 + (h - 1.4) * 0.5, 0))
		m.lotus("gold", Vector3.ZERO, minf((h - 1.4) * 0.42, 0.5), 12, "bronze")
	m.at = Transform3D()
	for s in [-0.75, 0.75]: # the two handles behind
		m.bar("bronze", Vector3(s, 1.12, -HALF.y * 0.8), Vector3(s, 1.12, -HALF.y - 0.55), 0.06)
		m.bar("bronze", Vector3(s - 0.4, 1.12, -HALF.y - 0.55), Vector3(s + 0.4, 1.12, -HALF.y - 0.55), 0.07)
	m.put(_body)
	for x in [-1.0, 1.0]:
		for z in [-0.75, 0.75]:
			var n := Node3D.new()
			_body.add_child(n)
			n.position = Vector3(x * 0.95, 0.54, z)
			m.at = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(0.09, 0, 0))
			m.turned("bronze", Vector3.ZERO, [[0.0, 0], [0.44, 0.0], [0.44, 0.18], [0.0, 0.18]], 20)
			m.at = Transform3D(Basis(Vector3.BACK, PI / 2 if x < 0 else -PI / 2), Vector3(x * 0.1, 0, 0))
			m.lotus("gold", Vector3.ZERO, 0.32, 8, "bronze")
			m.at = Transform3D()
			m.put(n)
			_wheels.append(n)
	_box = lv.world.add_box(Vector2(position.x, position.z), HALF, rotation.y, position.y - 0.2, position.y + h)
	_stand()


func _stand() -> void:
	_body.position.z = gone
	for n in _wheels:
		n.rotation.x = gone / 0.44
	var c := position + way * gone
	_box.c = Vector2(c.x, c.z)
	lv.world.moved(_box)


func handle(i: int) -> Vector3:
	return position + Vector3(-0.75 if i == 0 else 0.75, 0, gone - HALF.y - 0.85).rotated(Vector3.UP, rotation.y)


func _at_handle(p: Vector3) -> int:
	for i in 2:
		if Vector2(p.x - handle(i).x, p.z - handle(i).z).length() < 0.95 and absf(p.y - position.y) < 1.0:
			return i
	return -1


func tick(dt: float) -> void:
	if on:
		return
	var h := lv.hero
	var mine := _at_handle(h.position)
	var twin := lv.gifts.twin
	var his := _at_handle(twin.position) if is_instance_valid(twin) else -1
	if mine < 0 or not h.input_enabled:
		return
	var both := his >= 0 and his != mine
	lv.tip = "Hold [s_interact]  Push together" if both else "Too heavy for one. There is a second handle beside you"
	_creak = maxf(_creak - dt, 0.0)
	if not both:
		if Input.is_action_just_pressed("s_interact"):
			lv.audio.play_at("slam", position, -10.0, 1.3)
		return
	if not Input.is_action_pressed("s_interact"):
		return
	var step := minf(PACE * dt, long - gone)
	gone += step
	_stand()
	for i in 2: # both walk with it, their hands on the bronze
		var who: Node3D = h if i == mine else twin
		var to := handle(i)
		who.position = Vector3(move_toward(who.position.x, to.x, dt * 2.5), who.position.y, move_toward(who.position.z, to.z, dt * 2.5))
		who.facing = atan2(way.x, way.z)
		if who.anim.has_animation("Push"):
			who.play_clip("Push", 0.2)
	h.mover.place(h.position)
	lv.gifts.set("_twin_t", maxf(float(lv.gifts.get("_twin_t")), 9.0))
	lv.gifts.set("_twin_foe", null)
	if _creak <= 0.0:
		_creak = 0.7
		lv.audio.play_at("slam", position + way * gone, -8.0, 0.4)
		SliceFx.burst(lv, position + way * gone, "dust", Vector3.UP, 0.4)
	if gone >= long - 0.01:
		lv.kick(0.3)
		lv.audio.play_at("slam", position + way * gone, 2.0, 0.5)
		finish()


func sign_at() -> Vector3:
	return position + way * gone + Vector3(0, float(d.high) + 0.8, 0)


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		gone = long
		_stand()
