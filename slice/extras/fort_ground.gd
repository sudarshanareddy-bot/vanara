extends SliceExtra
## Level floors for built places: "floors": [[x0, z0, x1, z1, height], ...], later ones win; each meets the land round it
## in a slope of `bank` metres. "paved" floors are laid with old slabs. Put it before the extras that dig into the floor.


func first() -> Dictionary:
	return {"floors": [], "bank": 1.0, "bare": true}


func shape(w: SliceWorld) -> void:
	for f: Array in d.floors:
		var bank: float = f[5] if f.size() > 5 else d.bank
		for j in range(maxi(floori(f[1] - bank) - w.z0, 0), mini(ceili(f[3] + bank) - w.z0, w.deep) + 1):
			for i in range(maxi(floori(f[0] - bank) - w.x0, 0), mini(ceili(f[2] + bank) - w.x0, w.wide) + 1):
				var x := float(w.x0 + i)
				var z := float(w.z0 + j)
				var off := Vector2(maxf(maxf(f[0] - x, x - f[2]), 0.0), maxf(maxf(f[1] - z, z - f[3]), 0.0)).length()
				if off < bank or off == 0.0:
					var k := j * (w.wide + 1) + i
					w.heights[k] = lerpf(f[4], w.heights[k], smoothstep(0.0, bank, off) if bank > 0.0 else 0.0)


func keeps_clear(x: float, z: float) -> bool:
	return d.bare and d.floors.any(func(f): return x > f[0] and x < f[2] and z > f[1] and z < f[3])
