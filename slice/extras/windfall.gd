extends SliceExtra
## Trunks that become bridges for those who are too heavy to fly.
## how "tip": a dead pine, half cut through, leans over a gap. A wind from behind throws it across; any other only rocks it.
## how "sling": a trunk hangs on the rope of a wind wheel (`by`). While the wheel turns it is up between the edges; a
##   wind then swings it round, and it comes down across the gap. Too late, and it sinks again: nothing is lost.
## at: its foot, or the near edge; to: the far edge. thick: its radius.

var _dir := Vector3.BACK
var _a := Vector3.ZERO
var _b := Vector3.ZERO
var _long := 10.0
var _tree: Node3D
var _flag: ShaderMaterial
var _limb: SliceWorld.Limb
var _lean := 0.0 ## radians from upright, towards the gap
var _fall := 0.0
var _rest := 0.0
var _bent := 0.0 ## how it lies in the end
var _state := "waits" ## waits, falls, lies
var _bounce := 0
# the sling
var _turn := PI / 2 ## 0: across the gap
var _spin := 0.0
var _up := 0.0
var _rope: Node3D
var _tackle: Array[Node3D] = []
var _head := Vector3.ZERO


func first() -> Dictionary:
	return {"how": "tip", "to": [0, 10], "thick": 0.75, "by": "", "deep": 6.0}


func keeps_clear(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	return Geometry2D.get_closest_point_to_segment(p, Vector2(d.at[0], d.at[1]), Vector2(d.to[0], d.to[1])).distance_to(p) < 4.0


func begin() -> void:
	_a = lv.ground(d.at)
	_b = lv.ground(d.to)
	var flat := (_b - _a) * Vector3(1, 0, 1)
	_dir = flat.normalized()
	rotation.y = atan2(_dir.x, _dir.z)
	if d.how == "sling":
		_build_sling(flat.length())
	else:
		_build_tip(flat.length())
	if on:
		_lay(true)


## Its own weight in the way of a wind: how hard it blows on it, along and across.
func _wind(p: Vector3) -> Vector3:
	var w := SliceWind.of(lv)
	return w.at(p, 1.6 if d.how == "tip" else 4.0) if w else Vector3.ZERO


func _solid(a: Vector3, b: Vector3) -> void:
	if _limb:
		for k in lv.world.limbs:
			lv.world.limbs[k].erase(_limb)
	_limb = lv.world.add_limb(a, b, d.thick, d.thick * 0.92)


func _banner(on_: Node3D, at: Vector3, high: float) -> void:
	_flag = SliceCarved.cloth(0.2)
	_flag.set_shader_parameter("a", Color(0.70, 0.08, 0.04))
	_flag.set_shader_parameter("b", Color(0.86, 0.50, 0.10))
	var q := PlaneMesh.new()
	q.orientation = PlaneMesh.FACE_Z
	q.size = Vector2(1.7, high)
	q.subdivide_width = 10
	q.subdivide_depth = 4
	SliceCarved.put(on_, q, _flag, at)


# ------------------------------------------------------------------ the leaning pine
func _build_tip(gap: float) -> void:
	_long = gap + 2.4
	_bent = PI / 2 - atan2(_b.y - _a.y, gap)
	_rest = deg_to_rad(7.0)
	_lean = _rest
	_tree = Node3D.new()
	add_child(_tree)
	var body := Node3D.new() # built along +z, stood up
	body.rotation.x = -PI / 2
	_tree.add_child(body)
	body.add_child(SliceCarved.trunk(_long, d.thick, hash(id)))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id) + 5
	for i in 9: # dead boughs, more and shorter towards the top; they break when it falls
		var y := lerpf(_long * 0.45, _long * 0.97, i / 8.0)
		var b := SliceCarved.put(_tree, SliceCarved.rod(0.11, 2.6 - i * 0.17, 0.02, 6), SliceCarved.wood(Color(0.40, 0.32, 0.25)))
		var a := i * 2.4 + rng.randf_range(-0.3, 0.3)
		var way := Vector3(cos(a), 0.5, sin(a)).normalized()
		b.transform = Transform3D(Basis(Quaternion(Vector3.UP, way)), Vector3(0, y, 0) + way * (1.3 - i * 0.085 + 0.4))
		b.set_meta("bough", true)
	for i in 3: # the woodcutters' notch, white wood
		SliceCarved.put(_tree, SliceCarved.rod(d.thick * (0.80 - i * 0.14), 0.2, d.thick * (0.94 - i * 0.14), 14), SliceCarved.wood(Color(0.82, 0.66, 0.42)), Vector3(0, 0.75 + i * 0.12, 0.12 + i * 0.1))
	SliceCarved.put(self, SliceCarved.turned([[d.thick * 1.5, -1.0], [d.thick * 1.25, 0.25], [d.thick * 1.08, 0.6], [0.0, 0.6]], 14), SliceCarved.wood(Color(0.42, 0.33, 0.26)))
	_banner(_tree, Vector3(0.9 + d.thick, 2.6, 0), 0.8)
	_solid(_a, _a + Vector3.UP * (_long - 0.5))
	_tilt()


func _tilt() -> void:
	_tree.rotation.x = _lean
	_tree.position.y = -_sinks() * smoothstep(0.6, 1.0, _lean / maxf(_bent, 0.1))


## So deep a trunk that lies has pressed itself into both edges: low enough to step onto. Whoever walked at it fell past it before.
func _sinks() -> float:
	return maxf(0.0, float(d.thick) + 0.05 - 0.36)


func _tick_tip(dt: float) -> void:
	var top := _a + Vector3(0, 1.0, 0)
	var by := _wind(top)
	var push := by.dot(_dir)
	if _state == "waits":
		_fall += (_rest + 0.02 * sin(lv.elapsed * 1.3) - _lean) * 9.0 * dt
		_fall *= exp(-1.4 * dt)
		if by.length() > 0.3:
			_fall += (push * 2.6 if push > 0.45 else -0.55) * dt
			if randf() < dt * 5.0:
				lv.rustle(_a + Vector3.UP * _long * 0.8, 0.6)
		_lean = maxf(_lean + _fall * dt, deg_to_rad(-6.0))
		if _lean > deg_to_rad(15.0): # past this nothing holds it
			_state = "falls"
			lv.audio.play_at("slam", _a, 0.0, 1.5)
			SliceBits.of(lv).throw("shard", 16, _a + Vector3(0, 0.8, 0), {"spread": 70.0, "speed": [2.0, 5.0], "life": [0.6, 1.0], "size": [0.05, 0.14], "colours": [Color(0.8, 0.62, 0.4)]})
	elif _state == "falls":
		_fall += sin(minf(_lean, PI / 2)) * 2.7 * dt
		_lean += _fall * dt
		var h := lv.hero
		var rel := h.position - _a # nobody is crushed: it throws him aside
		if _lean > _bent - 0.5 and absf(rel.dot(_dir.cross(Vector3.UP))) < 1.2 and rel.dot(_dir) > 0.8 and rel.dot(_dir) < _long and absf(rel.y) < 2.0:
			h.mover.shove(_dir.cross(Vector3.UP) * 6.0 * dt)
		if _lean >= _bent:
			_lean = _bent
			_bounce += 1
			var hard := _fall
			_fall = -_fall * 0.16
			_crash(hard)
			if _bounce >= 3 or absf(_fall) < 0.12:
				_lay(false)
	_tilt()


func _crash(hard: float) -> void:
	if hard < 0.25:
		return
	lv.kick(clampf(hard * 0.35, 0.1, 0.6))
	lv.audio.play_at("slam", _b, 2.0, 0.7)
	SliceKeys.feel("wave")
	if _bounce == 1:
		for m in _tree.get_children():
			if m.has_meta("bough"):
				m.visible = false
	for i in 5:
		var p := _b + _dir * 0.5 + _dir.cross(Vector3.UP) * (i - 2) * 0.7
		SliceBits.of(lv).throw("puff", 9, p + Vector3(0, 0.2, 0), {"dir": Vector3.UP, "spread": 80.0, "speed": [1.0, 4.5], "out": [1.0, 3.0], "fall": 0.4, "drag": 2.2, "life": [0.7, 1.5], "size": [0.3, 0.8], "colours": SliceFx.earth_at(lv, p)})
	SliceBits.of(lv).throw("leaf", 26, _b + Vector3(0, 0.6, 0), {"spread": 90.0, "speed": [2.0, 7.0], "round": 1.6, "fall": 2.0, "drag": 1.4, "life": [1.0, 2.2], "size": [0.12, 0.26], "spin": 2.0, "colours": [Color(0.5, 0.36, 0.16), Color(0.36, 0.40, 0.14)]})


func _lay(quiet: bool) -> void:
	_state = "lies"
	if d.how == "sling":
		_turn = 0.0
		_up = 1.0
		_hang()
		_solid(_a - _dir * 1.3 + Vector3(0, 0.05 - _sinks(), 0), _b + _dir * 1.3 + Vector3(0, 0.05 - _sinks(), 0))
	else:
		_lean = _bent
		_tilt()
		for m in _tree.get_children():
			if m.has_meta("bough"):
				m.visible = false
		_solid(_a + Vector3(0, 0.05 - _sinks(), 0), _a + Vector3(0, 0.05 - _sinks(), 0) + Vector3(_dir.x * sin(_bent), cos(_bent), _dir.z * sin(_bent)) * _long)
	if not quiet:
		finish()


# ------------------------------------------------------------------ the trunk on the rope
func _build_sling(gap: float) -> void:
	_long = gap + 2.6
	_tree = Node3D.new()
	add_child(_tree)
	var body := SliceCarved.trunk(_long, d.thick, hash(id))
	body.position.z = -_long * 0.5
	_tree.add_child(body)
	for z in [-1.6, 1.6]:
		var ring := TorusMesh.new()
		ring.inner_radius = d.thick * 0.98
		ring.outer_radius = d.thick * 1.12
		SliceCarved.put(_tree, ring, SliceCarved.wood(Color(0.62, 0.50, 0.32)), Vector3(0, 0, z), Vector3(PI / 2, 0, 0))
	_banner(_tree, Vector3(0, -d.thick - 0.4, _long * 0.5 - 1.2), 0.8)
	# two leaning masts and the beam that carries the rope out over the gap
	var over := gap * 0.5
	var high := 6.4
	for x in [-1.0, 1.0]:
		var foot := Vector3(x * 2.3, -0.3, -1.4)
		var top := Vector3(x * 0.25, high, 0.4)
		_beam(foot, top, 0.17)
		SliceCarved.put(self, SliceCarved.foot(0.5, 0.5, 8), SliceCarved.stone(lv, true), Vector3(foot.x, 0, foot.z))
		lv.world.add_box(Vector2(_a.x, _a.z) + Vector2(foot.x, foot.z).rotated(-rotation.y), Vector2(0.4, 0.4), rotation.y, _a.y - 1.0, _a.y + 2.4)
	_beam(Vector3(0, high - 0.5, -2.6), Vector3(0, high + 0.5, over + 0.3), 0.16)
	_beam(Vector3(0, high - 0.5, -2.6), Vector3(0, 0.2, -4.2), 0.06)
	SliceCarved.put(self, SliceCarved.rod(0.34, 0.22), SliceCarved.bronze(), Vector3(0, high + 0.2, over), Vector3(0, 0, PI / 2))
	_head = global_transform * Vector3(0, high + 0.2, over)
	for i in 3:
		_tackle.append(SliceCarved.rope(self, 0.04))
	_hang()


func _beam(a: Vector3, b: Vector3, r: float) -> void:
	var m := SliceCarved.put(self, SliceCarved.rod(r, a.distance_to(b), r * 0.85, 10), SliceCarved.wood())
	m.transform = Transform3D(Basis(Quaternion(Vector3.UP, (b - a).normalized())), (a + b) * 0.5)


func _hang() -> void:
	var mid := (_a + _b) * 0.5
	var top := (_a.y + _b.y) * 0.5 + (0.05 - _sinks() if _state == "lies" else 1.1)
	var y := lerpf(top - float(d.deep), top, smoothstep(0.0, 1.0, _up))
	_tree.global_position = Vector3(mid.x, y, mid.z)
	_tree.rotation = Vector3(0.0 if _state != "lies" else -atan2(_b.y - _a.y, (_b - _a).length()), _turn, 0)
	var ring := _tree.global_position + Vector3(0, 1.9, 0)
	if ring.y > _head.y - 0.4:
		ring.y = _head.y - 0.4
	SliceCarved.lay_rope(_tackle[0], _head, ring)
	for i in 2:
		SliceCarved.lay_rope(_tackle[1 + i], ring, _tree.global_transform * Vector3(0, d.thick, [-1.6, 1.6][i]))


func _tick_sling(dt: float) -> void:
	if _state == "lies":
		return
	var wheel: SliceExtra = null
	for x in lv.extras:
		if x.id == d.by:
			wheel = x
	var raised: bool = wheel != null and wheel.on
	_up = move_toward(_up, 1.0 if raised else 0.0, dt * (0.85 if raised else 0.22))
	var by := _wind(_tree.global_position)
	if _up > 0.55 and by.length() > 0.4:
		_spin = move_toward(_spin, -1.9, dt * 7.0)
	_spin *= exp(-0.5 * dt)
	_turn += _spin * dt
	if _up > 0.55 and _turn < 0.12: # the edges catch it
		_state = "falls"
	if _state == "falls":
		_turn = move_toward(_turn, 0.0, dt)
		_spin = 0.0
		_bounce += 1
		if _bounce > 12:
			lv.kick(0.35)
			lv.audio.play_at("slam", _a, 2.0, 0.7)
			for p in [_a, _b]:
				SliceBits.of(lv).throw("puff", 16, p + Vector3(0, 0.1, 0), {"dir": Vector3.UP, "spread": 80.0, "speed": [1.0, 3.5], "out": [0.8, 2.4], "fall": 0.4, "drag": 2.2, "life": [0.6, 1.3], "size": [0.25, 0.6], "colours": SliceFx.earth_at(lv, p)})
			_lay(false)
			return
	elif _up < 0.4: # low down it swings back to hang along the gorge
		_turn = move_toward(_turn, PI / 2, dt * 0.7)
	_hang()


func tick(dt: float) -> void:
	if _flag:
		_flag.set_shader_parameter("full", clampf(_wind(_tree.global_position).length(), 0.1, 1.0))
	if d.how == "sling":
		_tick_sling(dt)
	elif _state != "lies":
		_tick_tip(dt)


func recall(m: Dictionary) -> void:
	super(m)
	if on and _tree:
		_lay(true)


func sign_at() -> Vector3:
	return (_a if d.how == "tip" else (_a + _b) * 0.5) + Vector3(0, 3.0, 0)
