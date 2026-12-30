extends SliceExtra
## A ring of dead trees that all lean one way, as if they had listened to somebody. "r": radius, "lean": towards [x, z]

func first() -> Dictionary:
	return {"r": 6.0, "many": 9, "lean": [0, 1]}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < float(d.r) + 2.0


func begin() -> void:
	var way := Vector3(d.lean[0], 0, d.lean[1]).normalized()
	for i in int(d.many):
		var a := TAU * i / float(d.many)
		if cos(a) + sin(a) < -0.7: # open towards the camera, so that one looks into it
			continue
		var p := lv.ground([d.at[0] + cos(a) * d.r, d.at[1] + sin(a) * d.r])
		var before := lv.get_child_count()
		lv._dead_tree(p + Vector3(0, -0.25, 0), 0.95 + 0.12 * (i % 3), 40 + i, false)
		var n := lv.get_child(before) as Node3D
		n.rotate(Vector3.UP.cross(way), 0.30 + 0.05 * (i % 3))
