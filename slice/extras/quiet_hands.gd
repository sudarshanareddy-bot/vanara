extends SliceExtra
## Small things he can do with his hands where nobody fights: lift a beam aside, hold something for somebody. Never asked for,
## never counted.
## "deeds": [{"at": [x, z], "face": [x, z], "near": 1.8, "tip": "Lift the beam", "clips": ["Haul"], "secs": 3.0,
##            "thing": beam | shutter | basket, "from": [x, up, z, turn, tip, roll], "to": the same, "moves": [start, end] seconds, "solid": true (it is in the way until then),
##            "thanks": [who (a body of street_life near it), clip]}]
## Each is done once and stays done.

var _all: Array[Dictionary] = []
var _busy := {}
var _t := 0.0
var _life: SliceExtra


func first() -> Dictionary:
	return {"deeds": []}


func begin() -> void:
	position = Vector3.ZERO
	for q in d.deeds:
		var o := {"d": q, "done": false, "node": null, "box": null}
		if q.has("thing"):
			o.node = _make(q.thing)
			add_child(o.node)
			o.node.global_transform = _place(q.from)
			if q.get("solid", false):
				o.box = lv.world.add_box(Vector2(q.from[0], q.from[2]), Vector2(1.5, 0.2), deg_to_rad(q.from[3]), lv.height_at(q.from[0], q.from[2]) - 0.2, lv.height_at(q.from[0], q.from[2]) + float(q.from[1]) + 0.2)
		_all.append(o)
	for x in lv.extras:
		if x.has_method("_by_name"):
			_life = x


func _place(p: Array) -> Transform3D:
	var b := Basis.from_euler(Vector3(deg_to_rad(p[4] if p.size() > 4 else 0.0), deg_to_rad(p[3]), deg_to_rad(p[5] if p.size() > 5 else 0.0)))
	return Transform3D(b, Vector3(p[0], lv.height_at(p[0], p[2]) + float(p[1]), p[2]))


func _make(kind: String) -> Node3D:
	var n := Node3D.new()
	var m := SliceMason.new()
	match kind:
		"beam":
			m.bar("wood", Vector3(-1.5, 0, 0), Vector3(1.5, 0, 0), 0.15, 5)
			for x in [-1.1, 0.9]:
				m.bar("iron", Vector3(x, 0, 0), Vector3(x + 0.09, 0, 0), 0.165, 5)
		"shutter":
			m.box("wood", Vector3(0, 0, 0), Vector3(1.0, 1.3, 0.06))
			for y in [0.12, 0.62, 1.1]:
				m.box("brick", Vector3(0, y, -0.045), Vector3(1.0, 0.08, 0.04))
	m.put(n)
	return n


func tick(dt: float) -> void:
	var h := lv.hero
	if not _busy.is_empty():
		_t += dt
		var q: Dictionary = _busy.d
		if _busy.node and q.has("to"):
			var w: Array = q.get("moves", [0.6, 2.2])
			var k := smoothstep(float(w[0]), float(w[1]), _t)
			var a := _place(q.from)
			var b := _place(q.to)
			var o := a.origin.lerp(b.origin, k) + Vector3.UP * sin(k * PI) * 0.35
			_busy.node.global_transform = Transform3D(Basis(a.basis.get_rotation_quaternion().slerp(b.basis.get_rotation_quaternion(), k)), o)
		if _t >= float(q.get("secs", 3.0)):
			_settle(_busy)
			_busy = {}
			h.stop_action()
			h.input_enabled = true
		return
	if not h.input_enabled or lv.tip != "" or not h.mover.grounded() or h.action != "":
		return
	for o in _all:
		if o.done or Vector2(h.position.x - o.d.at[0], h.position.z - o.d.at[1]).length() > float(o.d.get("near", 1.8)):
			continue
		lv.tip = "[s_interact]  " + str(o.d.tip)
		if Input.is_action_just_pressed("s_interact"):
			_do(o)
		return


func _do(o: Dictionary) -> void:
	var h := lv.hero
	_busy = o
	_t = 0.0
	h.input_enabled = false
	h.mover.vel = Vector3.ZERO
	h.turn_towards(Vector3(o.d.face[0], h.position.y, o.d.face[1]) - h.position, 1.0, 30.0)
	if _life:
		_life._act(h, o.d.get("clips", ["Haul"]), 1.0)
		h.action_left = float(o.d.get("secs", 3.0))
		if o.d.has("thanks"):
			var who: Node3D = _life._by_name(o.d.thanks[0])
			if who:
				(who as SliceVanara).gesture(o.d.thanks[1])


func _settle(o: Dictionary) -> void:
	o.done = true
	if o.node and o.d.has("to"):
		o.node.global_transform = _place(o.d.to)
	if o.box:
		lv.world.boxes.erase(o.box)
		o.box = null


func memory() -> Dictionary:
	return {"on": on, "done": range(_all.size()).filter(func(i): return _all[i].done)}


func recall(m: Dictionary) -> void:
	super(m)
	for i in m.get("done", []):
		if int(i) < _all.size():
			_settle(_all[int(i)])
