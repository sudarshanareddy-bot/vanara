extends SliceExtra
## A stone to sit on, worn flat on top. "size": [wide, deep], "high": metres above the ground, "yaw", "seed"


func first() -> Dictionary:
	return {"size": [1.45, 1.05], "high": 0.46, "yaw": 0.0, "seed": 5}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(d.at[0] - x, d.at[1] - z).length() < 1.6


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	var p := lv.ground(d.at)
	var m := SliceRockwork.put(self, SliceRockwork.slab(Vector3(d.size[0], float(d.high) + 0.5, d.size[1]), int(d.seed), 0.34), SliceRockwork.stuff())
	m.position = p + Vector3(0, float(d.high) * 0.5 - 0.25, 0)
	m.rotation.y = deg_to_rad(d.yaw)
	lv.world.add_box(Vector2(p.x, p.z), Vector2(d.size[0], d.size[1]) * 0.45, m.rotation.y, p.y - 0.5, p.y + float(d.high))
