class_name SliceSiegeRam
extends SliceExtra
## The ram before the great gate of Lanka: a whole tree with a head of stone, carried over the fallen bridge by the soldiers of a
## troop of the host (host.gd, "men"). It works while the step "of" (a "defend") is under way: every blow is heard and felt, and
## when that step is won the two leaves of the gate break and fall inwards. Only to be seen; nobody is stopped by it.
##   "of": step, "shut": facts from which on the leaves are closed, "men": id of the troop, "rest": z from where they bring it once the gate is shut, "from": z where it waits, "to": z where it works, "gate": z of the leaves, "wide", "high"

const EVERY := 4.2

var _ram: Node3D
var _leaves: Array[Node3D] = []
var _z := 0.0
var _t := 0.0
var _hit := false
var _blows := 0
var _open := 0.0
var _wood: Material


func first() -> Dictionary:
	return {"of": "ram", "shut": [], "men": "ram", "rest": -30.0, "from": 20.0, "to": 48.0, "gate": 55.6, "wide": 5.4, "high": 7.0}


func begin() -> void:
	position = Vector3.ZERO
	_wood = SliceArsenal._mat(Color(0.23, 0.14, 0.07), 0.9)
	var iron := SliceArsenal._mat(Color(0.34, 0.25, 0.13), 0.45, 0.7)
	_ram = Node3D.new()
	add_child(_ram)
	_ram.set_meta("hangs", true)
	SliceTask._rod(Vector3(0, 0, -5.5), Vector3(0, 0, 4.6), 0.42, _wood, _ram)
	for z: float in [-4.0, -1.5, 1.0, 3.2]: # poles across it, on their shoulders
		SliceTask._rod(Vector3(-1.7, -0.1, z), Vector3(1.7, -0.1, z), 0.08, _wood, _ram)
		SliceTask._rod(Vector3(0, 0, z - 0.14), Vector3(0, 0, z + 0.14), 0.48, iron, _ram)
	var head := MeshInstance3D.new()
	head.mesh = SliceBoulders.models()[1]
	head.material_override = SliceArsenal._mat(Color(0.42, 0.38, 0.33), 0.95)
	head.scale = Vector3.ONE * 0.85
	head.position = Vector3(0, -0.45, 5.0)
	_ram.add_child(head)
	for s: float in [-1.0, 1.0]:
		var hinge := Node3D.new()
		add_child(hinge)
		hinge.position = Vector3(s * d.wide * 0.5, 0.0, d.gate)
		hinge.set_meta("hangs", true)
		var half: float = d.wide * 0.5 - 0.03
		for i in 5:
			_plank(hinge, Vector3(-s * half * (i + 0.5) / 5.0, d.high * 0.5, 0), Vector3(half / 5.0 - 0.03, d.high, 0.28), _wood)
		for y: float in [0.16, 0.5, 0.84]:
			_plank(hinge, Vector3(-s * half * 0.5, d.high * y, -0.17), Vector3(half, 0.34, 0.10), iron)
		_leaves.append(hinge)
	_z = d.rest
	_put()


func _plank(on_: Node3D, at: Vector3, size: Vector3, mat: Material) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	m.position = at
	m.material_override = mat
	on_.add_child(m)


func _step() -> SliceTask:
	for m in lv.missions:
		if m.id == d.of:
			return m
	return null


func _put(push := 0.0, dt := 0.0) -> void:
	var z := _z + push
	var floor_ := maxf(lv.height_at(0.0, z), 0.05)
	_ram.position = Vector3(0, floor_ + 1.55, z)
	var host: SliceHost = null
	for x in lv.extras:
		if x is SliceHost:
			host = x
	if host and host.troops.has(d.men):
		host.lead(d.men, Vector2(0.0, z + 3.4), 0.05 if z > 30.0 else -1000.0, dt)


func tick(dt: float) -> void:
	var m := _step()
	if m == null:
		return
	_ram.visible = lv.story.holds(d.shut) and _open < 0.99
	for n in _leaves:
		n.visible = lv.story.holds(d.shut)
	if m.done:
		if _open <= 0.0:
			lv.kick(1.0)
			lv.audio.play_at("slam", Vector3(0, 2, d.gate), 8.0, 0.35)
			SliceBits.of(lv).throw("shard", 60, Vector3(0, 3.0, d.gate - 0.5), {"spread": 80.0, "speed": [4.0, 13.0], "fall": 14.0, "life": [1.0, 2.0], "size": [0.15, 0.6], "spin": 3.0, "colours": [Color(0.3, 0.18, 0.08), Color(0.2, 0.12, 0.06)]})
			for i in 4:
				SliceFx.burst(lv, Vector3(i * 1.6 - 2.4, 0.6, d.gate - 0.8), "dust", Vector3.UP, 2.2)
		_open = minf(_open + dt * (0.3 + _open * 2.0), 1.0)
		for n in _leaves:
			n.rotation.x = _open * 1.5
		return
	if not m is SliceDefend or not m.on():
		_t = 0.0
		if lv.story.holds(d.shut):
			_z = minf(_z + dt * 2.6, d.from) if _z < d.from else d.from
		_put(0.0, dt)
		return
	if _z < d.to:
		_z = minf(_z + dt * 2.0, d.to)
		_put(0.0, dt)
		return
	_t += dt
	var u := fmod(_t, EVERY) / EVERY
	_put(-2.6 * smoothstep(0.0, 0.55, u) * (1.0 - smoothstep(0.66, 0.80, u)), dt)
	if u < 0.5:
		_hit = false
	elif u > 0.75 and not _hit:
		_hit = true
		_blows += 1
		lv.audio.play_at("slam", Vector3(0, 2, d.gate), 4.0, 0.55)
		lv.kick(0.35)
		SliceFx.burst(lv, Vector3(0, 1.8, d.gate - 0.5), "dust", Vector3.FORWARD, 2.0)
		SliceFx.burst(lv, Vector3(0, 1.8, d.gate - 0.5), "chips", Vector3.FORWARD, 1.8)
		for n in _leaves:
			n.rotation.x = minf(0.02 * _blows, 0.14)


func again() -> void:
	_z = d.from


func recall(m: Dictionary) -> void:
	super(m)
	if _step() and _step().done:
		_open = 1.0
		for n in _leaves:
			n.rotation.x = 1.5
