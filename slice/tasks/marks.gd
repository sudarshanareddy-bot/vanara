class_name SliceMarks
extends SliceTask
## The task "marks": touch every mark, on the ground, on a bough or a roof.
##   secs > 0: a timed run. He starts it at the entry; the marks come one
##             after the other, and the way must be done before the time is up.
##   secs = 0: a gathering, in any order and with no hurry.
## marks: [x, z, metres above the ground (left out: 0)]. what: "garland" (a ring
## of marigolds to go through) or "mango" (a basket of fruit to pick up).

const REACH := 1.9

var left := -1.0 ## seconds still to run; under 0 he does not run
var best := 0.0
var got: Array = [] ## numbers of the marks he has touched
var _nodes: Array[Node3D] = []
var _post: Node3D


func first() -> Dictionary:
	return {"goal": "Touch every garland", "marks": [], "secs": 0.0, "what": "garland", "begin": "Start the run", "late": "Too slow. Try again from the bell"}


func build() -> void:
	super()
	for m in d.marks:
		var n := _mango() if d.what == "mango" else _garland()
		add_child(n)
		n.position = _at(m) + Vector3(0, m[2] if m.size() > 2 else 0.0, 0)
		_nodes.append(n)
	if d.secs > 0.0:
		_post = _bell(_at(d.entry))
	_show()


func start() -> void:
	super()
	_show()


func _show() -> void:
	for i in _nodes.size():
		var on := not done and not i in got and not (lv.mode == "play" and waits())
		_nodes[i].visible = on and (d.secs <= 0.0 or (left > 0.0 and i <= got.size() + 1))
		if d.secs > 0.0 and _nodes[i].visible: # the next one shines, the one after it only shows the way
			_nodes[i].scale = Vector3.ONE * (1.0 if i == got.size() else 0.55)


func _next() -> int:
	return got.size()


func goals() -> Array:
	if done or waits():
		return []
	if d.secs > 0.0:
		return [_nodes[_next()].position] if left > 0.0 else [_at(d.entry)]
	if area_dist(lv.hero.position) > 14.0:
		return [_at(d.entry)]
	var open_ := range(_nodes.size()).filter(func(i): return not i in got).map(func(i): return _nodes[i].position)
	open_.sort_custom(func(a, b): return a.distance_squared_to(lv.hero.position) < b.distance_squared_to(lv.hero.position))
	return open_.slice(0, 2) # the nearest; all at once would only be a crowd of arrows


func tick(dt: float) -> bool:
	if done:
		return false
	var h := lv.hero
	var near := area_dist(h.position)
	if not entered:
		if near > (3.0 if d.secs <= 0.0 else -INF) and h.position.distance_to(_at(d.entry)) > 6.0:
			if d.main:
				lv.hud.objective(d.goal)
			return d.main
		_enter()
		_show()
	for n in _nodes:
		n.rotation.y += dt * 0.9
	if d.secs > 0.0:
		return _run(dt)
	for i in _nodes.size():
		if not i in got and _touches(i):
			_take(i)
	if got.size() == _nodes.size():
		_finish()
		return false
	lv.hud.objective("%s    %d / %d" % [d.goal, got.size(), _nodes.size()])
	return near < 14.0 or d.main


func _touches(i: int) -> bool:
	var chest := lv.hero.position + Vector3(0, 1.0, 0)
	var at := _nodes[i].position + Vector3(0, 1.1, 0)
	return Vector2(chest.x - at.x, chest.z - at.z).length() < REACH and absf(chest.y - at.y) < 2.2


func _take(i: int) -> void:
	got.append(i)
	SliceFx.burst(lv, _nodes[i].position + Vector3(0, 1.1, 0), "gold", Vector3.UP, 0.7)
	lv.audio.play("bell", -9.0, 1.0 + got.size() * 0.06)
	_show()
	if d.secs <= 0.0:
		lv.progress.want()


func _run(dt: float) -> bool:
	var h := lv.hero
	if left <= 0.0:
		var at := _at(d.entry)
		if h.position.distance_to(at) < 2.4:
			lv.tip = "[s_interact]  " + d.begin
			if Input.is_action_just_pressed("s_interact") and h.input_enabled:
				begin_run()
		if h.position.distance_to(at) > 14.0 and not d.main:
			return false
		lv.hud.objective(d.goal + ("    Best %.1f s" % best if best > 0.0 else ""))
		return true
	left -= dt / maxf(Engine.time_scale, 0.01)
	if _touches(_next()):
		_take(_next())
		if got.size() == _nodes.size():
			var took: float = d.secs - left
			best = took if best <= 0.0 else minf(best, took)
			left = -1.0
			lv.hud.toast("%.1f seconds, with %.1f to spare" % [took, d.secs - took])
			_finish()
			return false
	if left <= 0.0:
		stop_run()
		lv.hud.toast(d.late)
		return true
	lv.hud.objective("%s  %d / %d    %.1f s" % [d.goal, got.size(), _nodes.size(), left])
	return true


func begin_run() -> void:
	left = d.secs
	got.clear()
	lv.audio.play_at("bell", _at(d.entry), 0.0, 0.8)
	_show()


func stop_run() -> void:
	left = -1.0
	got.clear()
	_show()


func _finish() -> void:
	super()
	_show()


func reset() -> void:
	super()
	if d.secs > 0.0 and not done:
		stop_run()


func memory() -> Dictionary:
	var m := super()
	m.got = got.duplicate() if d.secs <= 0.0 else []
	m.best = best
	return m


func recall(s: Dictionary) -> void:
	super(s)
	got = []
	if s.get("got") is Array:
		for i in s.got:
			if int(i) < _nodes.size():
				got.append(int(i))
	best = float(s.get("best", 0.0))
	_show()


# ------------------------------------------------------------------ what they look like
static var _bloom: Array = []


## A ring of marigolds, upright, wide enough to run through.
func _garland() -> Node3D:
	var n := Node3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var s := SphereMesh.new()
	s.radius = 0.11
	s.height = 0.17
	s.radial_segments = 8
	s.rings = 4
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.8
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.45, 0.05)
	mat.emission_energy_multiplier = 0.35
	s.material = mat
	mm.mesh = s
	const N := 44
	mm.instance_count = N
	for i in N:
		var a := TAU * i / N
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.BACK, a), Vector3(cos(a) * 1.05, 1.25 + sin(a) * 1.05, sin(i * 2.4) * 0.05)))
		mm.set_instance_color(i, Color(1.0, 0.62, 0.04) if i % 3 else Color(0.95, 0.3, 0.02))
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	n.add_child(m)
	_glow(n)
	return n


## A woven basket with mangoes in it.
func _mango() -> Node3D:
	var n := Node3D.new()
	var basket := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.36
	c.bottom_radius = 0.24
	c.height = 0.34
	basket.mesh = c
	basket.material_override = _mat(Color(0.5, 0.33, 0.15))
	basket.position.y = 0.17
	n.add_child(basket)
	for i in 8:
		var f := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.105
		s.height = 0.27
		f.mesh = s
		f.material_override = _mat([Color(0.95, 0.6, 0.06), Color(0.85, 0.32, 0.05), Color(0.6, 0.62, 0.1)][i % 3], 0.45)
		var a := i * 2.4
		f.position = Vector3(cos(a) * 0.17, 0.38 + (0.09 if i < 3 else 0.0), sin(a) * 0.17)
		f.rotation = Vector3(1.2, a, 0.3)
		n.add_child(f)
	_glow(n)
	return n


func _glow(n: Node3D) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.72, 0.3)
	l.light_energy = 1.0
	l.omni_range = 3.2
	l.position.y = 1.2
	n.add_child(l)


## A bronze bell in a wooden frame, where a run begins.
func _bell(at: Vector3) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.position = at + Vector3(1.3, 0, 1.3)
	n.rotation.y = -PI / 4
	var wood := _mat(Color(0.26, 0.15, 0.08))
	for x in [-0.6, 0.6]:
		_rod(Vector3(x, -0.2, 0), Vector3(x, 2.3, 0), 0.07, wood, n)
	_rod(Vector3(-0.85, 2.2, 0), Vector3(0.85, 2.2, 0), 0.07, wood, n)
	var brass := _mat(Color(0.8, 0.52, 0.18), 0.35)
	brass.metallic = 0.7
	for q in [[0.17, 0.25, 0.34, 1.78], [0.25, 0.33, 0.12, 1.55]]:
		var b := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = q[0]
		c.bottom_radius = q[1]
		c.height = q[2]
		b.mesh = c
		b.material_override = brass
		b.position.y = q[3]
		n.add_child(b)
	lv.world.add_box(Vector2(n.position.x, n.position.z), Vector2(0.7, 0.12), n.rotation.y, at.y - 0.3, at.y + 2.3)
	return n
