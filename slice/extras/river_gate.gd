class_name SliceRiverGate
extends SliceExtra
## A chain with spiked logs across the river between two stone drums. Wind wheels hold it down: while they turn it sinks,
## and `hold` seconds after they stand still it comes up again. The boat (river_boat.gd) asks open(), and what is
## over it keeps it down.
##   s: where on the river. gap: metres from the middle to each drum's face. by: [wheel, or left wheel and right wheel]
##   sink, rise: seconds down and up. eddy: so many metres before it the water runs back, at `back` metres a second.
##   needs: [facts] until which the drums are wedged. says: how the wedge looks: "banner".

const DOWN := 3.4
var k := [0.0, 0.0] ## each half: 0 up, 1 under the water
var load := false ## the boat is over it
var _left := [0.0, 0.0]
var _way: SliceRiverWay
var _logs := [[], []]
var _drums: Array[Node3D] = []
var _tops: Array[Vector3] = []
var _tied := false
var _wedges: Array[Node3D] = []
var _foam := 0.0


func first() -> Dictionary:
	return {"s": 100.0, "gap": 5.0, "by": [], "sink": 1.4, "rise": 1.4, "hold": 6.0, "eddy": 0.0, "back": 0.9, "needs": [], "y": 0.0}


func begin() -> void:
	_way = SliceRiverWay.of(lv.plan)
	var m := _way.at(d.s)
	position = Vector3(m.x, 0, m.z)
	rotation.y = _way.yaw(d.s)
	var s := SliceCarved.stone(lv)
	var dark := SliceCarved.wood(Color(0.33, 0.22, 0.14))
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.20, 0.17, 0.15)
	iron.metallic = 0.6
	iron.roughness = 0.55
	for i in 2:
		var x: float = [1.0, -1.0][i] * (float(d.gap) + 1.15) # 0 left, 1 right
		var y: float = d.y
		SliceCarved.put(self, SliceCarved.turned([[1.02, y - 0.1], [1.02, y + 0.24], [0.94, y + 0.30], [0.86, y + 0.5], [0.94, y + 0.58], [0.94, y + 0.70], [0.78, y + 0.76]], 8), s, Vector3(x, 0, 0))
		var drum := Node3D.new()
		drum.position = Vector3(x, y + 0.76, 0)
		add_child(drum)
		SliceCarved.put(drum, SliceCarved.turned([[0.62, 0.0], [0.62, 0.12], [0.46, 0.20], [0.42, 0.66], [0.46, 1.10], [0.62, 1.18], [0.62, 1.30]], 14), dark)
		for r in 3:
			var c := TorusMesh.new()
			c.inner_radius = 0.42
			c.outer_radius = 0.54
			c.rings = 20
			c.ring_segments = 6
			SliceCarved.put(drum, c, SliceCarved.wood(Color(0.62, 0.50, 0.32)), Vector3(0, 0.36 + r * 0.2, 0))
		SliceCarved.put(self, SliceCarved.turned([[0.70, y + 2.06], [0.80, y + 2.12], [0.80, y + 2.26], [0.60, y + 2.34], [0.56, y + 2.5], [0.40, y + 2.72], [0.18, y + 2.82], [0.22, y + 2.95, 1.0], [0.08, y + 3.1, 1.0], [0.0, y + 3.3, 1.0]], 8), s, Vector3(x, 0, 0))
		_drums.append(drum)
		_tops.append(global_transform * Vector3(x, y + 1.6, 0))
		var g := global_transform * Vector3(x, 0, 0)
		lv.world.add_box(Vector2(g.x, g.z), Vector2(0.9, 0.9), rotation.y, y - 0.5, y + 2.8)
		# its half of the chain: five spiked logs, rings between them
		for j in 5:
			var n := Node3D.new()
			add_child(n)
			SliceCarved.put(n, SliceCarved.rod(0.24, 0.86, 0.21, 10), dark, Vector3.ZERO, Vector3(0, 0, PI / 2))
			for q in 3:
				var a := q * TAU / 3.0 + j
				SliceCarved.put(n, SliceCarved.rod(0.055, 0.5, 0.0, 6), iron, Vector3((q - 1) * 0.26, cos(a) * 0.38, sin(a) * 0.38), Vector3(a, 0, 0))
			var ring := TorusMesh.new()
			ring.inner_radius = 0.08
			ring.outer_radius = 0.15
			ring.rings = 14
			ring.ring_segments = 6
			SliceCarved.put(n, ring, iron, Vector3(0.52, 0, 0), Vector3(PI / 2, 0, 0))
			_logs[i].append(n)
		if not d.needs.is_empty():
			var w := Node3D.new()
			add_child(w)
			SliceCarved.put(w, SliceCarved.rod(0.11, 2.3, 0.09, 8), dark, Vector3(x, y + 1.3, -0.62), Vector3(0, 0, 0.9))
			var red := SliceCarved.cloth(0.2)
			red.set_shader_parameter("a", Color(0.42, 0.05, 0.03))
			red.set_shader_parameter("b", Color(0.12, 0.08, 0.08))
			var p := PlaneMesh.new()
			p.size = Vector2(0.8, 1.3)
			p.subdivide_width = 6
			p.subdivide_depth = 8
			p.orientation = PlaneMesh.FACE_Z
			SliceCarved.put(w, p, red, Vector3(x, y + 1.35, -0.92))
			_wedges.append(w)
	_tied = not d.needs.is_empty()
	_pose()


func _wheel(i: int) -> SliceExtra:
	if d.by.is_empty():
		return null
	var id_: String = d.by[i % d.by.size()]
	for x in lv.extras:
		if x.id == id_:
			return x
	return null


func open() -> bool:
	return minf(k[0], k[1]) > 0.72


func _pose() -> void:
	for i in 2:
		var side: float = [1.0, -1.0][i]
		for j in 5:
			var t := (j + 0.5) / 5.0 # from the drum to the middle
			var n: Node3D = _logs[i][j]
			var up := SliceWorld.WATER + 0.18 + 0.75 * (1.0 - t) * (1.0 - t)
			n.position = Vector3(side * float(d.gap) * (1.0 - t), up - k[i] * (DOWN - 0.8 * (1.0 - t)) + 0.05 * sin(lv.elapsed * 1.7 + j + i * 3.0) * (1.0 - k[i]), 0)
			n.rotation = Vector3(sin(lv.elapsed * 0.8 + j * 2.0) * 0.25, 0.0 if side < 0.0 else PI, side * 0.32 * (1.0 - t) * (1.0 - k[i]) - side * 0.35 * k[i])
			n.visible = k[i] < 0.98


func tick(dt: float) -> void:
	if _tied and lv.story.holds(d.needs):
		_tied = false
		for w in _wedges: # the wedges are struck out: they fall into the river
			var t := create_tween()
			t.tween_property(w, "position:y", -7.0, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_callback(w.hide)
		lv.audio.play_at("slam", global_position, -3.0, 1.2)
	for i in 2:
		var w := _wheel(i)
		if w and w._rope == null:
			w.draw_to(_tops[i])
		var turns: bool = w != null and w.on and not _tied
		if turns:
			_left[i] = float(d.hold)
		else:
			_left[i] = maxf(0.0, _left[i] - dt)
		var down: bool = _left[i] > 0.0 or load
		var was: float = k[i]
		k[i] = move_toward(k[i], 1.0 if down else 0.0, dt / (float(d.sink) if down else float(d.rise)))
		if k[i] != was:
			_drums[i].rotation.y += (k[i] - was) * 9.0
			if was < 0.35 and k[i] >= 0.35 or was > 0.35 and k[i] <= 0.35:
				lv.audio.play_at("splash", global_position, -5.0, 0.7)
				for j in 5:
					SliceBits.of(lv).throw("drop", 7, Vector3(_logs[i][j].global_position.x, SliceWorld.WATER + 0.05, _logs[i][j].global_position.z), {"spread": 34.0, "speed": [1.5, 3.6], "round": 0.4, "fall": 10.0, "life": [0.4, 0.8], "size": [0.05, 0.12], "colours": [Color(0.86, 0.95, 0.96)]})
	_pose()
	if d.eddy > 0.0 and lv.hero.position.distance_to(global_position) < 45.0:
		_water(dt)


## Where the water runs back one sees it: streaks of froth that go upstream.
func _water(dt: float) -> void:
	_foam -= dt
	if _foam > 0.0:
		return
	_foam = 0.07
	var s: float = d.s - randf() * float(d.eddy)
	var l := randf_range(-1.0, 1.0) * (_way.half(s) - 2.0)
	var p := _way.at(s, l, SliceWorld.WATER + 0.06)
	SliceBits.of(lv).throw("puff", 2, p, {"dir": -_way.ahead(s), "spread": 5.0, "speed": [1.4, 2.4], "round": 0.5, "fall": 0.0, "drag": 0.3, "life": [1.2, 2.2], "size": [0.18, 0.42], "colours": [Color(0.86, 0.93, 0.92, 0.6)]})


func sign_at() -> Vector3:
	return global_position + Vector3(0, float(d.y) + 3.2, 0)


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		_tied = false
		for w in _wedges:
			w.hide()
