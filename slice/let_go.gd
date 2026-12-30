class_name SliceLetGo
extends Node
## What a dying one held: it leaves his hand, turns in the air as a stick does, strikes the ground
## and lies there flat. It stays his own mesh, so it burns away together with him.
## Two points, the ends of the shaft, fall by themselves and keep their distance.

const STEP := 1.0 / 90.0

var world: SliceWorld
var it: MeshInstance3D
var lower := 0.0 ## how far he has sunk into the ground by now
var _p: Array[Vector3] = [] ## the low and the high end
var _q: Array[Vector3] = []
var _r: Array[float] = [0.03, 0.03]
var _long := 1.0
var _low := 0.0 ## along his own Y, where the low end is
var _flat := Vector3.RIGHT ## his thinnest side: it ends up looking at the sky
var _basis: Basis
var _left := 0.0
var _still := 0.0
var _touched := false


static func begin(m: MeshInstance3D, w: SliceWorld, push: Vector3, owner_: Node) -> SliceLetGo:
	var l := SliceLetGo.new()
	l.name = "LetGo"
	l.world = w
	l.it = m
	var g := m.global_transform
	var box := m.mesh.get_aabb()
	var big := g.basis.get_scale()
	l._basis = g.basis
	l._low = box.position.y
	l._long = maxf(box.size.y * big.y, 0.1)
	l._flat = Vector3.RIGHT if box.size.x * big.x < box.size.z * big.z else Vector3.BACK
	l._r[1] = clampf(minf(box.size.x * big.x, box.size.z * big.z) * 0.5, 0.015, 0.3)
	l._r[0] = minf(0.03, l._r[1])
	for y in [box.position.y, box.end.y]:
		l._p.append(g * Vector3(0, y, 0))
	# thrown the way he is thrown, the heavy end a little faster
	l._q = [l._p[0] - push * 0.55 * STEP, l._p[1] - (push * 0.8 + Vector3(randf_range(-0.6, 0.6), 0.6, randf_range(-0.6, 0.6))) * STEP]
	owner_.add_child(l)
	m.reparent(owner_)
	m.global_transform = g
	return l


func _process(dt: float) -> void:
	if not is_instance_valid(it):
		queue_free()
		return
	if _still < 0.4:
		_left = minf(_left + dt, 0.1)
		while _left >= STEP:
			_left -= STEP
			_move()
	var along := (_p[1] - _p[0]).normalized()
	var was := _basis.y.normalized()
	if was.cross(along).length() > 0.00001:
		_basis = Basis(Quaternion(was, along)) * _basis
	if _touched: # it tips over on to its flat side
		var side := (_basis * _flat).normalized()
		var up := (Vector3.UP - along * along.y)
		if up.length() > 0.2:
			up = up.normalized() * (1.0 if side.dot(Vector3.UP) >= 0.0 else -1.0)
			_basis = Basis(along, side.signed_angle_to(up, along) * minf(dt * 12.0, 1.0)) * _basis
	it.global_transform = Transform3D(_basis, _p[0] - _basis.y * _low - Vector3(0, lower, 0))


func _move() -> void:
	var most := 0.0
	for i in 2:
		var v := (_p[i] - _q[i]) * 0.994
		_q[i] = _p[i]
		_p[i] += v + Vector3(0, -20.0 * STEP * STEP, 0)
		most = maxf(most, v.length())
	for round_ in 3:
		var d := _p[1] - _p[0]
		if d.length() > 0.001:
			var off := d * ((d.length() - _long) / d.length()) * 0.5
			_p[0] += off
			_p[1] -= off
		for i in 2:
			var y: float = world.floor_at(Vector3(_p[i].x, _q[i].y, _p[i].z), 0.25, false).y + _r[i]
			if _p[i].y < y:
				var fell := _q[i].y - _p[i].y
				_p[i].y = y
				_q[i].y = y - maxf(fell, 0.0) * 0.28 if fell > 0.02 else y # it jumps once, and rings out
				_q[i].x = lerpf(_q[i].x, _p[i].x, 0.25)
				_q[i].z = lerpf(_q[i].z, _p[i].z, 0.25)
				_touched = true
	if absf(_p[1].y - _p[0].y) > _long * 0.9 and _touched: # never stands on its end
		_p[1] += Vector3(0.004, 0, 0.003)
	_still = _still + STEP if most < 0.003 else 0.0
