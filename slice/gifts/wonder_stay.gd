class_name SliceWonderStay
extends Node3D
## A wonder that stays (wonder.gd): it may follow somebody, move, shed pieces at a steady
## pace, and carry a light. end() lets it go out; a level that ends takes it along.

signal ended

var lv: SliceLevel
var t := 0.0
var flows: Array[MeshInstance3D] = []
var turns := {} ## one of the flows -> radians a second
var _beats := [] ## [every, left, what]
var _on: Node3D
var _where: Variant
var _way: Callable
var _lamp: OmniLight3D
var _bright := 0.0
var _left := INF
var _over := false


func begin(level: SliceLevel, at: Vector3) -> void:
	lv = level
	lv.add_child(self)
	global_position = at


func follow(on: Node3D, where: Variant) -> void:
	_on = on
	_where = where


func moves(way: Callable) -> void:
	_way = way


func every(secs: float, what: Callable) -> void:
	_beats.append([secs, 0.0, what])


func lamp(c: Color, energy: float, far: float) -> OmniLight3D:
	_bright = energy
	_lamp = SliceGlory.shine(self, global_position + Vector3(0, 0.6, 0), c, 0.0, far)
	return _lamp


func ends_in(secs: float) -> void:
	_left = secs


func end(secs := 0.6) -> void:
	if _over:
		return
	_over = true
	ended.emit()
	for f in flows:
		SliceFlow.end(f, secs)
	var tw := create_tween()
	if _lamp:
		tw.tween_property(_lamp, "light_energy", 0.0, secs)
	else:
		tw.tween_interval(secs)
	tw.tween_callback(queue_free)


func _process(dt: float) -> void:
	t += dt
	if _on:
		if not is_instance_valid(_on):
			end(0.2)
			_on = null
		else:
			global_position = (_where as Callable).call() if _where is Callable else _on.global_transform * (_where as Vector3)
	elif _way.is_valid():
		global_position = _way.call(t)
	for f in turns:
		if is_instance_valid(f):
			f.rotation.y += turns[f] * dt
	if _over:
		return
	if _lamp:
		_lamp.light_energy = _bright * minf(t / 0.25, 1.0) * (0.88 + 0.12 * sin(t * 17.0) * sin(t * 7.3))
	for b in _beats:
		b[1] -= dt
		var n := 0
		while b[1] <= 0.0 and n < 4:
			b[1] += b[0]
			n += 1
			(b[2] as Callable).call()
	_left -= dt
	if _left <= 0.0:
		end()
