extends SliceExtra
## The old north bridge, taken by the river: the head of it on this bank, two piers that still stand in the water, and the
## far end. Only to be seen. "at": where it leaves the bank, "yaw": the way it went.


func first() -> Dictionary:
	return {"yaw": 270.0, "top": 2.6}


func keeps_clear(x: float, z: float) -> bool:
	var way := Vector2(sin(deg_to_rad(d.yaw)), cos(deg_to_rad(d.yaw)))
	var p := Vector2(x - d.at[0], z - d.at[1])
	return p.dot(way) > -10.0 and absf(p.dot(way.orthogonal())) < 4.0


func begin() -> void:
	var way := Vector2(sin(deg_to_rad(d.yaw)), cos(deg_to_rad(d.yaw)))
	var a := Vector2(d.at[0], d.at[1])
	var y := lv.height_at(a.x - way.x * 6.0, a.y - way.y * 6.0)
	var top: float = y + d.top
	SliceBronze.wall(lv, self, a - way * 8.0, a + way * 2.0, y - 9.0, top, 4.2, true) # the head of the bridge
	SliceBronze.wall(lv, self, a + way * 2.0, a + way * 4.6, y - 9.0, top, 4.0, false, 0.75) # where it broke off
	for m in [11.0, 20.0]:
		SliceBronze.wall(lv, self, a + way * m, a + way * (m + 2.6), y - 13.0, top - (0.5 if m < 15.0 else 1.6), 3.8, false, 0.6)
	SliceBronze.wall(lv, self, a + way * 30.0, a + way * 40.0, y - 13.0, top, 4.2, false, 0.35)
