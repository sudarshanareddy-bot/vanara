extends SliceExtra
## A great double door of carved stone in a frame of pillars. It opens when its facts hold ("when"), or, with "push",
## when that flag is up and he stands before it: then all of them push together. Once open it stays open, unless
## "falls" is true: then it is a slab that sinks away while the facts hold and comes down again when they do not.

var _leaves: Array = []
var _slab: Node3D
var _boxes: Array = []
var _k := 0.0


func first() -> Dictionary:
	return {"yaw": 0.0, "wide": 3.4, "tall": 4.4, "when": [], "push": "", "falls": false, "keep": "", "gold": 0.55}


func begin() -> void:
	rotation.y = deg_to_rad(float(d.yaw))
	var w: float = d.wide
	var t: float = d.tall
	var rock := Carved.stone(d.gold)
	Carved.frame(self, w, t, rock)
	var yaw := rotation.y
	var add := func(x: float, half: Vector2, y1: float) -> SliceWorld.Box:
		var c := position + Vector3(x, 0, 0).rotated(Vector3.UP, yaw)
		return lv.world.add_box(Vector2(c.x, c.z), half, yaw, position.y - 1.0, position.y + y1)
	for s in [-1.0, 1.0]:
		add.call(s * (w * 0.5 + 0.55), Vector2(0.55, 0.6), t + 1.6)
	_boxes = [add.call(0.0, Vector2(w * 0.5, 0.35), t + 1.6)] # nobody leaps over the lintel
	if d.falls:
		_slab = Node3D.new()
		add_child(_slab)
		Carved.panel(_slab, Vector3(w, t, 0.5), Vector3(0, t * 0.5, 0), Carved.stone(d.gold, "sun"))
		return
	for s in [-1.0, 1.0]:
		var hinge := Node3D.new()
		add_child(hinge)
		hinge.position = Vector3(s * w * 0.5, 0, 0)
		Carved.panel(hinge, Vector3(w * 0.5 - 0.03, t, 0.32), Vector3(-s * w * 0.25, t * 0.5, 0), Carved.stone(d.gold, "lotus"))
		_leaves.append([hinge, s])


func _may() -> bool:
	if d.push != "":
		return lv.story.holds(["extra:" + d.push]) and lv.hero.position.distance_to(global_position) < 7.0
	if d.keep != "" and not lv.story.holds(["extra:" + d.keep]): # never between him and his people: they hold it up till the last is through
		var party := other("party")
		if party:
			var here: float = party.along(global_position)
			if party.along(lv.hero.position) > here + 0.8 or party.folk[0].s > here - 3.0 and party.last() < here + 1.6:
				return true
	return lv.story.holds(d.when)


func tick(dt: float) -> void:
	var up: bool = _may() if d.falls else on
	if not d.falls and not on and _may():
		finish()
		lv.audio.play_at("slam", global_position, -3.0, 0.5)
		lv.kick(0.12)
	if d.falls and up != on:
		on = up
		lv.audio.play_at("slam", global_position, -2.0, 0.55 if up else 0.45)
		lv.kick(0.1 if up else 0.3)
	var was := _k
	_k = move_toward(_k, 1.0 if up else 0.0, dt * (0.55 if up else 1.6))
	if _k == was and was in [0.0, 1.0] and not is_equal_approx(was, 0.0):
		return
	_show()


func _show() -> void:
	var k := smoothstep(0.0, 1.0, _k)
	if _slab:
		_slab.position.y = -(float(d.tall) + 0.3) * k
		_boxes[0].y1 = position.y + (float(d.tall) + 1.6) * (1.0 - k) - 0.6 * k
	else:
		for l in _leaves:
			l[0].rotation.y = l[1] * 1.45 * k
		_boxes[0].y1 = position.y + (float(d.tall) + 1.6 if k < 0.6 else -0.6)


func recall(m: Dictionary) -> void:
	super.recall(m)
	if on and not d.falls:
		_k = 1.0
		_show()


func stands_open() -> void:
	_boxes[0].y1 = _boxes[0].y0
