extends SliceExtra
## A gap in the test level: over it a raised stone stands level with its two banks, beside the last one, never crooked.

const HALF := 4.75 ## five stones of 1.9 across


func first() -> Dictionary:
	return {"at": [0, 30], "deep": 5.0, "wide": 5.0}


func shape(w: SliceWorld) -> void:
	for z in range(int(d.at[1]) - 9, int(d.at[1]) + 10):
		for x in range(-14, 15):
			var i := (z - w.z0) * (w.wide + 1) + int(d.at[0]) + x - w.x0
			w.heights[i] -= d.deep * clampf(HALF - absf(z - d.at[1]), 0.0, 1.0)


func _in(p: Vector3) -> bool:
	return absf(p.x - d.at[0]) < d.wide and absf(p.z - d.at[1]) < HALF


func _bank() -> float:
	return lv.height_at(d.at[0], d.at[1] - HALF - 1.6)


func stone_level(p: Vector3) -> float:
	return _bank() - lv.gifts.stone_heights()[0] if _in(p) else -INF


func stone_spot(p: Vector3, wall: bool) -> Dictionary:
	if wall or not _in(p):
		return {}
	var k := floorf((p.z - d.at[1] + HALF) / 1.9)
	return {"at": Vector3(d.at[0], stone_level(p), d.at[1] - HALF + 1.9 * (clampf(k, 0, 4) + 0.5)), "yaw": 0.0}
