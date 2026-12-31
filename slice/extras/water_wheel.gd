class_name SliceWaterWheel
extends SliceExtra
## A great wooden wheel that falling or running water turns, and what it winds up by its rope.
##   "at": where it stands, "yaw": which way the water leaves it, "r": its size
##   "fall": [id of a living_wall, lip]     this water falls on it; or
##   "river": [id of a river_home, way, metres]  the head of the river has come so far
##   "lift": {"at", "wide", "deep", "high", "secs"}   a platform goes up and down as long as it turns, and waits at both ends;
##           "landing": metres of fixed bridge that lead on from its front (minus: from its back) at the upper stop
##   "gate": {"at", "yaw", "wide", "high", "secs"}    it raises a stone gate that shuts the river ("weirs" in river_home)
##   "block": {"at", "yaw", "to": [x, z]}: a hewn stone has been wedged into it, with dead roots under it: rain wakes them, they lift it over to `to`
## The wheel winds while water turns it; without water what it holds sinks back, slowly. Nothing can get stuck.

const HOLDS := 7.0 ## seconds a gate stands before it sinks
const WAITS := 3.5 ## seconds the platform stands still above and below

var wheel: Node3D
var held: Array = [] ## what rests on wood and rock, not on the ground (the check "shut" asks)
var spin := 0.0 ## how fast it turns
var up := 0.0 ## 0 to 1: how far it has wound
var turned := false ## it has turned once: "extra:<id>"
var free := true
var roots := 0.0
var wet := 0.0
var _left := 0.0
var _way := 1.0 ## the platform goes up (1) or down (-1)
var _rest := 0.0
var _load: Node3D
var _box: SliceWorld.Box
var _ropes: Array[MeshInstance3D] = []
var _drum := Vector3.ZERO
var _over: Array[Vector3] = [] ## the beam above the load, over which the rope runs
var _stone: Node3D
var _stone_box: SliceWorld.Box
var _stone_at := Vector3.ZERO
var _tangle: SliceVines
var _creak := 0.0
var _shakes := 0.0
var _top := 0.0
var _y := 0.0


func first() -> Dictionary:
	return {"yaw": 0.0, "r": 1.6, "up": 0.0, "fall": [], "river": [], "lift": {}, "gate": {}, "block": {}}


func keeps_clear(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	for q in [d, d.lift, d.gate]:
		if q.has("at") and p.distance_to(Vector2(q.at[0], q.at[1])) < float(d.r) + 1.4:
			return true
	return false


func no_grass(x: float, z: float) -> bool:
	return d.lift.has("at") and Vector2(x, z).distance_to(Vector2(d.lift.at[0], d.lift.at[1])) < float(d.lift.wide) * 0.8


# ------------------------------------------------------------------ building it
static func _wood() -> Material:
	if not SliceGoods._mats.has("wheelwood"):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load(SliceLevel.ENV + "dark_wooden_planks/dark_wooden_planks_diff_1k.jpg")
		m.albedo_color = Color(0.95, 0.82, 0.68)
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * 0.8
		m.roughness = 0.9
		SliceGoods._mats["wheelwood"] = m
	return SliceGoods._mats["wheelwood"]


## A beam from a to b, `w` wide and `t` thick (t towards `face`), its ends a little drawn in as an adze leaves them.
static func beam(st: SurfaceTool, a: Vector3, b: Vector3, w: float, t: float, face := Vector3.UP) -> void:
	var on := (b - a).normalized()
	var s := on.cross(face)
	s = s.normalized() if s.length() > 0.05 else on.cross(Vector3.RIGHT).normalized()
	var f := s.cross(on)
	var ring := func(p: Vector3, k: float) -> Array:
		return [p + s * w * 0.5 * k + f * t * 0.5 * k, p - s * w * 0.5 * k + f * t * 0.5 * k, p - s * w * 0.5 * k - f * t * 0.5 * k, p + s * w * 0.5 * k - f * t * 0.5 * k]
	var bevel := minf(0.04, a.distance_to(b) * 0.2)
	var rings := [ring.call(a, 0.82), ring.call(a + on * bevel, 1.0), ring.call(b - on * bevel, 1.0), ring.call(b, 0.82)]
	var quad := func(p: Vector3, q: Vector3, r: Vector3, u: Vector3, out: Vector3) -> void:
		var n := (q - p).cross(u - p).normalized()
		var pts := [p, q, r, p, r, u] if n.dot(out) < 0.0 else [p, r, q, p, u, r]
		for v in pts:
			st.set_normal(n if n.dot(out) > 0.0 else -n)
			st.add_vertex(v)
	for i in 3:
		for j in 4:
			var k := (j + 1) % 4
			var mid: Vector3 = (rings[i][j] + rings[i][k] + rings[i + 1][j] + rings[i + 1][k]) * 0.25
			var axis := a + on * (mid - a).dot(on)
			quad.call(rings[i][j], rings[i][k], rings[i + 1][k], rings[i + 1][j], mid - axis)
	quad.call(rings[0][0], rings[0][1], rings[0][2], rings[0][3], -on)
	quad.call(rings[3][0], rings[3][1], rings[3][2], rings[3][3], on)


func _wooden(on: Node3D, build: Callable) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	build.call(st)
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = _wood()
	n.set_meta("dressed", true)
	on.add_child(n)
	return n


func begin() -> void:
	var at := lv.ground(d.at)
	var r: float = d.r
	rotation.y = deg_to_rad(d.yaw)
	position = Vector3(at.x, at.y + r * 0.86 + float(d.up), at.z)
	wheel = Node3D.new()
	add_child(wheel)
	_wooden(wheel, func(st: SurfaceTool) -> void:
		beam(st, Vector3(-0.95, 0, 0), Vector3(0.95, 0, 0), 0.24, 0.24)
		beam(st, Vector3(-0.95, 0, 0), Vector3(0.95, 0, 0), 0.24, 0.24, Vector3(0, 1, 1).normalized())
		for x: float in [-0.42, 0.42]:
			for i in 12:
				var a := TAU * i / 12.0
				var b := TAU * (i + 1) / 12.0
				beam(st, Vector3(x, cos(a), sin(a)) * Vector3(1, r * 0.86, r * 0.86), Vector3(x, cos(b), sin(b)) * Vector3(1, r * 0.86, r * 0.86), 0.09, 0.20, Vector3(0, cos(a), sin(a)))
			for i in 4:
				var a := TAU * i / 8.0
				beam(st, Vector3(x, cos(a) * r * 0.84, sin(a) * r * 0.84), Vector3(x, -cos(a) * r * 0.84, -sin(a) * r * 0.84), 0.11, 0.09, Vector3.RIGHT)
		for i in 12: # boards that catch the water, each set a little against its stream
			var a := TAU * (i + 0.5) / 12.0
			var way := Vector3(0, cos(a), sin(a))
			beam(st, way * r * 0.90 + Vector3(-0.60, 0, 0), way * r * 0.90 + Vector3(0.60, 0, 0), 0.36, 0.05, Vector3(0, -sin(a), cos(a)).rotated(Vector3.RIGHT, 0.35)))
	for s: float in [-1.0, 1.0]: # two crutches carry the axle
		for z: float in [-0.75, 0.75]:
			var foot := to_global(Vector3(s * 0.80, 0, z))
			foot.y = lv.height_at(foot.x, foot.z) - 0.25
			var f := to_local(foot)
			_wooden(self, func(st: SurfaceTool) -> void: beam(st, f, Vector3(s * 0.80, 0.22, -z * 0.12), 0.17, 0.17, Vector3.RIGHT))
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.95, r * 0.8), rotation.y, at.y - 1.0, position.y + r * 0.9)
	_drum = to_global(Vector3(0.95, 0, 0))
	if not d.lift.is_empty():
		_build_lift()
	elif not d.gate.is_empty():
		_build_gate()
	if not d.block.is_empty():
		_build_block()


func _rope() -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.035
	c.bottom_radius = 0.035
	c.height = 1.0
	c.radial_segments = 6
	n.mesh = c
	if not SliceGoods._mats.has("wheelrope"):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.46, 0.35, 0.20)
		m.roughness = 1.0
		SliceGoods._mats["wheelrope"] = m
	n.material_override = SliceGoods._mats["wheelrope"]
	n.set_meta("dressed", true)
	lv.add_child(n)
	_ropes.append(n)
	return n


static func _span(n: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var y := b - a
	var x := y.cross(Vector3.RIGHT if absf(y.normalized().x) < 0.8 else Vector3.BACK).normalized()
	n.global_transform = Transform3D(Basis(x, y, x.cross(y).normalized()), (a + b) * 0.5)


func _build_lift() -> void:
	var q: Dictionary = SlicePlan.filled(d.lift, {"at": [0, 0], "yaw": d.yaw, "wide": 2.6, "deep": 2.6, "high": 5.0, "secs": 5.0, "landing": 0.0})
	d.lift = q
	var at := lv.ground(q.at)
	_y = at.y + 0.16
	_top = _y
	var turn := Basis(Vector3.UP, deg_to_rad(q.yaw))
	_load = Node3D.new()
	lv.add_child(_load)
	_load.global_transform = Transform3D(turn, Vector3(at.x, _y, at.z))
	var w: float = q.wide * 0.5
	var l: float = q.deep * 0.5
	_wooden(_load, func(st: SurfaceTool) -> void:
		for i in 7:
			var z := lerpf(-l + 0.18, l - 0.18, i / 6.0)
			beam(st, Vector3(-w, -0.04, z), Vector3(w, -0.04, z), l * 2.0 / 7.0 - 0.03, 0.08)
		for x: float in [-w + 0.25, w - 0.25]:
			beam(st, Vector3(x, -0.15, -l), Vector3(x, -0.15, l), 0.16, 0.14))
	_box = lv.world.add_box(Vector2(at.x, at.z), Vector2(w, l), deg_to_rad(q.yaw), _y - 0.22, _y)
	# four posts and two beams, high enough that he stands under them
	var head: float = _y + q.high + 2.7
	var frame := Node3D.new()
	lv.add_child(frame)
	frame.global_transform = Transform3D(turn, at)
	for x: float in [-w - 0.22, w + 0.22]:
		var ends: Array[Vector3] = []
		for z: float in [-l + 0.2, l - 0.2]:
			var g := frame.to_global(Vector3(x, 0, z))
			var foot := frame.to_local(Vector3(g.x, lv.height_at(g.x, g.z) - 0.4, g.z))
			var tip := Vector3(x, head - at.y, z * 0.55)
			ends.append(tip)
			_wooden(frame, func(st: SurfaceTool) -> void: beam(st, foot, tip, 0.20, 0.20, Vector3.RIGHT))
			lv.world.add_box(Vector2(g.x, g.z), Vector2(0.12, 0.12), deg_to_rad(q.yaw), at.y - 1.0, head)
		_wooden(frame, func(st: SurfaceTool) -> void:
			beam(st, ends[0] + Vector3(0, 0, -0.35), ends[1] + Vector3(0, 0, 0.35), 0.18, 0.18)
			var k := 0.45 # a tie half way
			var z0 := (l - 0.2) * lerpf(1.0, 0.55, k)
			beam(st, Vector3(x, (head - at.y) * k, -z0), Vector3(x, (head - at.y) * k, z0), 0.12, 0.12))
	_wooden(frame, func(st: SurfaceTool) -> void: beam(st, Vector3(-w - 0.5, head - at.y + 0.17, 0), Vector3(w + 0.5, head - at.y + 0.17, 0), 0.22, 0.22))
	if q.landing != 0.0: # a short bridge from the platform to the rock, fixed at the height where it stops
		var way := signf(q.landing)
		var end := l + absf(q.landing)
		var deck := _y - at.y + float(q.high) - 0.02
		_wooden(frame, func(st: SurfaceTool) -> void:
			for i in int(ceilf((end - l) / 0.34)):
				var z := way * minf(l + 0.24 + i * 0.34, end - 0.1)
				beam(st, Vector3(-0.85, deck - 0.05, z), Vector3(0.85, deck - 0.05, z), 0.29, 0.09)
			for x: float in [-0.62, 0.62]:
				beam(st, Vector3(x, deck - 0.17, way * (l + 0.1)), Vector3(x, deck - 0.17, way * end), 0.14, 0.15)
				beam(st, Vector3(x, deck - 1.5, way * (end - 0.2)), Vector3(x, deck - 0.2, way * (l + 0.35)), 0.13, 0.13))
		var mid := frame.to_global(Vector3(0, 0, way * (l + end) * 0.5 + way * 0.04))
		held.append(lv.world.add_box(Vector2(mid.x, mid.z), Vector2(0.85, (end - l) * 0.5 - 0.02), deg_to_rad(q.yaw), at.y + deck - 0.22, at.y + deck))
	_over = [frame.to_global(Vector3(-w + 0.1, head - at.y + 0.06, 0)), frame.to_global(Vector3(w - 0.1, head - at.y + 0.06, 0))]
	for i in 5:
		_rope()


func _build_gate() -> void:
	var q: Dictionary = SlicePlan.filled(d.gate, {"at": [0, 0], "yaw": 0.0, "wide": 6.4, "high": 2.3, "secs": 4.0, "sinks": 0.9})
	d.gate = q
	var at := lv.ground(q.at)
	var turn := Basis(Vector3.UP, deg_to_rad(q.yaw))
	_load = Node3D.new()
	lv.add_child(_load)
	_y = at.y
	_load.global_transform = Transform3D(turn, at)
	SliceOrnatePieces.great_stone(_load, q.wide, q.high, lv)
	_box = lv.world.add_box(Vector2(at.x, at.z), Vector2(q.wide * 0.5, 0.35), deg_to_rad(q.yaw), _y - 0.6, _y + q.high)
	var frame := Node3D.new()
	lv.add_child(frame)
	frame.global_transform = Transform3D(turn, at)
	var head: float = q.high * 2.0 + 0.35
	for x: float in [-q.wide * 0.5 - 0.35, q.wide * 0.5 + 0.35]:
		var g := frame.to_global(Vector3(x, 0, 0))
		var low := lv.height_at(g.x, g.z) - at.y
		SliceOrnatePieces.post(frame, head - low, lv, Vector3(x, low, 0))
		lv.world.add_box(Vector2(g.x, g.z), Vector2(0.4, 0.4), deg_to_rad(q.yaw), at.y - 1.0, at.y + head)
	_wooden(frame, func(st: SurfaceTool) -> void: beam(st, Vector3(-q.wide * 0.5 - 0.9, head + 0.12, 0), Vector3(q.wide * 0.5 + 0.9, head + 0.12, 0), 0.34, 0.30))
	_over = [frame.to_global(Vector3(-q.wide * 0.3, head, 0)), frame.to_global(Vector3(q.wide * 0.3, head, 0))]
	for i in 3:
		_rope()


func _build_block() -> void:
	free = false
	var at := lv.ground(d.block.at)
	_stone_at = at + Vector3(0, 0.55, 0)
	_stone = Node3D.new()
	lv.add_child(_stone)
	_stone.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(d.block.get("yaw", 20.0))) * Basis(Vector3.RIGHT, 0.10), _stone_at)
	SliceOrnatePieces.block(_stone, {"wide": 1.5, "deep": 1.3, "high": 0.6, "up": 0.0, "roof": false, "stone": "sandstone"}, -0.6, lv)
	_stone_box = lv.world.add_box(Vector2(at.x, at.z), Vector2(0.75, 0.65), deg_to_rad(d.block.get("yaw", 20.0)), at.y - 0.5, at.y + 1.15)
	_tangle = SliceVines.new()
	lv.add_child(_tangle)
	_tangle.tangle(_stone_at - Vector3(0, 0.25, 0), global_basis.z, global_basis.x, hash(id) + 3)


# ------------------------------------------------------------------ the water, the roots, the winding
func _runs() -> bool:
	if not d.fall.is_empty():
		var w := _other(d.fall[0])
		return w != null and w.lips[d.fall[1]].fall.there()
	if not d.river.is_empty():
		var w := _other(d.river[0])
		return w != null and w.has_come(d.river[1], float(d.river[2]))
	return false


func _other(name_: String) -> SliceExtra:
	for x in lv.extras:
		if x.id == name_:
			return x
	return null


func tick(dt: float) -> void:
	if not free:
		_lift_block(dt)
	var water := _runs()
	var turns := water and free
	spin = move_toward(spin, 1.5 if turns else 0.0, dt * (1.2 if turns else 0.7))
	if water and not free: # it wants to, and cannot
		_shakes += dt
		wheel.rotation.x = 0.03 * sin(_shakes * 6.0)
	wheel.rotate_x(spin * dt)
	if turns and not turned:
		turned = true
		finish()
	if turns:
		_left = HOLDS
	else:
		_left -= dt
	if _load == null:
		return
	var q: Dictionary = d.lift if not d.lift.is_empty() else d.gate
	var was := up
	if not d.lift.is_empty() and turns:
		_rest -= dt
		if spin > 0.8 and _rest <= 0.0:
			up = clampf(up + _way * dt / float(q.secs), 0.0, 1.0)
			if up == (1.0 if _way > 0.0 else 0.0):
				_way = -_way
				_rest = WAITS
	elif turns and spin > 0.8:
		up = minf(up + dt / float(q.secs), 1.0)
	elif _left <= 0.0:
		up = maxf(up - dt / (float(q.secs) * 2.0), 0.0)
		_way = 1.0
	_creak -= dt
	if up != was and _creak <= 0.0:
		_creak = 1.3
		lv.audio.play_at("slam", position, -16.0, 0.45)
	_carry(q)


func _carry(q: Dictionary) -> void:
	var y: float = _y + float(q.high) * smoothstep(0.0, 1.0, up)
	if not d.lift.is_empty():
		for a in [lv.hero] + lv.allies.bodies():
			if not is_instance_valid(a) or absf(a.position.y - _top) > 0.35:
				continue
			var in_box: Vector2 = _box.local(a.position).abs()
			if in_box.x > _box.h.x + 0.1 or in_box.y > _box.h.y + 0.1:
				continue
			if a == lv.hero:
				if a.mover.state != "ground":
					continue
				a.mover.pos.y = y
			a.position.y = y
		_box.y0 = y - 0.22
		_box.y1 = y
	else:
		_box.y0 = y - 0.6
		_box.y1 = y + float(q.high)
	_top = y
	_load.global_position.y = y
	_draw_ropes(q, y)


func _draw_ropes(q: Dictionary, y: float) -> void:
	var b := _load.global_basis
	var at := _load.global_position
	if not d.lift.is_empty(): # two slings from the corners to the beam, one rope on to the wheel
		for i in 4:
			var c: Vector3 = at + b.x * (q.wide * 0.5 - 0.1) * (1 if i > 1 else -1) + b.z * (q.deep * 0.5 - 0.12) * (1 if i % 2 else -1)
			_span(_ropes[i], c, _over[i / 2])
		_span(_ropes[4], _near_over(), _drum)
	else:
		for i in 2:
			_span(_ropes[i], Vector3(_over[i].x, y + float(q.high) - 0.1, _over[i].z), _over[i])
		_span(_ropes[2], _near_over(), _drum)


func _near_over() -> Vector3:
	return _over[0] if _over[0].distance_to(_drum) < _over[1].distance_to(_drum) else _over[1]


## Rain on the dead roots under the wedged stone: they swell, lift it out of the wheel and hold it there for good.
func _lift_block(dt: float) -> void:
	if roots <= 0.0:
		var cloud := (lv.gifts as SlicePowers).rain_at() if lv.gifts else Vector3.INF
		if cloud != Vector3.INF and Vector2(cloud.x - _stone_at.x, cloud.z - _stone_at.z).length() < 3.6:
			wet += dt
		_tangle.show_life(clampf(wet / 1.4, 0.0, 1.0) * 0.6, 0.0, 0.0)
		if wet > 1.4:
			roots = 0.001
			lv.audio.play_at("slam", _stone_at, -4.0, 0.5)
		return
	roots += dt
	_raise(clampf(roots / 2.2, 0.0, 1.0))
	if roots >= 2.2:
		free = true
		lv.progress.want()


func _raise(k: float) -> void:
	var to := lv.ground(d.block.get("to", d.block.at)) + Vector3(0, 0.95, 0)
	var on := smoothstep(0.30, 1.0, k)
	var p := _stone_at.lerp(to, on)
	p.y = maxf(p.y, lerpf(_stone_at.y, to.y, on)) + 0.8 * sin(PI * minf(k * 1.1, 1.0))
	_stone.global_position = p
	_tangle.position = p - _stone_at
	_tangle.show_life(lerpf(0.6, 1.0, k), 0.0, 0.0)
	_stone_box.c = Vector2(_stone.global_position.x, _stone.global_position.z)
	_stone_box.y1 = _stone.global_position.y + 0.6
	lv.world.moved(_stone_box)


## Is the gate high enough for the river?
func passes() -> bool:
	return up > 0.8


func gift_spots(what: String) -> Array:
	return [_stone_at] if what == "varuna" and not free and roots <= 0.0 else []


func memory() -> Dictionary:
	return {"on": on, "free": free, "up": up}


func recall(m: Dictionary) -> void:
	super.recall(m)
	turned = on
	up = m.get("up", 0.0)
	if m.get("free", true) and not free:
		roots = 9.0
		free = true
		_raise(1.0)
	_left = HOLDS
	if _load:
		_top = -INF # nobody rides while it is put back
		_carry(d.lift if not d.lift.is_empty() else d.gate)


func report() -> String:
	return "wheel %.1f, wound %.2f, free %s, roots %.1f" % [spin, up, free, roots]
