class_name SliceStakes
extends Node3D
## Sharpened stakes that a man's people shove across the ways out, so that a fight with a man needs no wall of smoke.
## "wall": "stakes" in the boss file closes the whole ring. With "bars": [[x, z, yaw in degrees], ...] from the middle only
## those ways are closed, the place's own walls do the rest, and "hold" is how far he may go (arena.gd).

const LONG := 3.3
const COME := 0.55 ## seconds one of them needs to slide into its place

var level: Node3D
var _rows: Array = [] ## {node, at, out, box}
var _t := -1.0
var _going := false


func build(lv: Node3D, centre: Vector3, ring_r: float, bars: Array) -> void:
	level = lv
	var at: Array = bars.duplicate()
	if at.is_empty():
		var n := int(ceil(TAU * (ring_r + 0.7) / LONG))
		for i in n:
			var a := TAU * i / n
			at.append([sin(a) * (ring_r + 0.7), cos(a) * (ring_r + 0.7), rad_to_deg(a)])
	for i in at.size():
		var yaw := deg_to_rad(at[i][2])
		var p := centre + Vector3(at[i][0], 0, at[i][1])
		var m := PolyArms.make("stakes")
		m.position = p
		m.rotation.y = yaw + (0.06 if i % 2 else -0.05)
		m.visible = false
		add_child(m)
		_rows.append({"node": m, "at": p, "out": Vector3(at[i][0], 0, at[i][1]).normalized(), "yaw": yaw, "solid": not bars.is_empty(), "box": null})
	set_process(false)


func raise() -> void:
	_going = false
	_t = 0.0
	for q in _rows: # only now the floors of the place are all there
		q.at.y = level.world.floor_at(q.at, 1.6, false).y
		if q.solid and q.box == null: # higher than anybody leaps
			q.box = level.world.add_box(Vector2(q.at.x, q.at.z), Vector2(LONG * 0.55, 0.45), q.yaw, q.at.y - 1.0, q.at.y + 30.0)
		q.done = false
	set_process(true)


func drop() -> void:
	if _t < 0.0 and not is_processing() and not (_rows.size() and _rows[0].node.visible):
		return
	_going = true
	_t = 0.0
	for q in _rows:
		if q.box != null:
			level.world.boxes.erase(q.box)
			q.box = null
	set_process(true)


func _process(dt: float) -> void:
	_t += dt
	var all := true
	for i in _rows.size():
		var q: Dictionary = _rows[i]
		var k := clampf((_t - (i * 7 % 10) * 0.07) / COME, 0.0, 1.0)
		all = all and k >= 1.0
		q.node.visible = k > 0.0 and not (_going and k >= 1.0)
		var off := k * k if _going else (1.0 - k) * (1.0 - k)
		q.node.position = q.at + q.out * off * 3.0
		if k >= 1.0 and not q.done and not _going:
			q.done = true
			SliceBits.of(level).throw("puff", 5, q.at, {"spread": 80.0, "speed": [0.4, 1.4], "round": 1.2, "fall": -0.1, "drag": 2.0, "life": [0.5, 1.0], "size": [0.3, 0.6], "colours": [Color(0.42, 0.36, 0.28, 0.45)]})
			if i % 5 == 0:
				level.audio.play_at("slam", q.at, -10.0, 1.7)
	if all:
		_t = -1.0
		set_process(false)
