extends SliceExtra
## Flat rock that the ebb has laid bare, out from the shore into the sea: one can walk on it.
## "ways": [[[x, z, metres above the water, half its width], ...], ...]. The rock is ridged along its length and falls away steeply.


func first() -> Dictionary:
	return {"ways": []}


func shape(w: SliceWorld) -> void:
	var rough := FastNoiseLite.new()
	rough.seed = 23
	rough.frequency = 0.11
	for way: Array in d.ways:
		for i in way.size() - 1:
			var a: Array = way[i]
			var b: Array = way[i + 1]
			var pa := Vector2(a[0], a[1])
			var pb := Vector2(b[0], b[1])
			var r := maxf(a[3], b[3]) + 5.0
			for z in range(maxi(int(minf(pa.y, pb.y) - r), w.z0), mini(int(maxf(pa.y, pb.y) + r), w.z0 + w.deep) + 1):
				for x in range(maxi(int(minf(pa.x, pb.x) - r), w.x0), mini(int(maxf(pa.x, pb.x) + r), w.x0 + w.wide) + 1):
					var p := Vector2(x, z)
					var on_it := Geometry2D.get_closest_point_to_segment(p, pa, pb)
					var k := on_it.distance_to(pa) / maxf(pa.distance_to(pb), 0.01)
					var past := p.distance_to(on_it) - lerpf(a[3], b[3], k) + rough.get_noise_2d(x * 1.7, z * 1.7) * 2.2
					if past > 3.2:
						continue
					var y := SliceCountry.WATER + lerpf(a[2], b[2], k) + rough.get_noise_2d(x * 1.2, z * 2.6) * 0.35
					var at := (z - w.z0) * (w.wide + 1) + x - w.x0
					w.heights[at] = maxf(w.heights[at], lerpf(y, SliceCountry.BED, smoothstep(0.0, 3.2, past)))


## Land under his feet beyond the land's edge, for the check of the level's plan.
func carries(x: float, z: float) -> bool:
	return lv.world.height(x, z) > SliceCountry.WATER + 0.1 and keeps_clear(x, z)


func keeps_clear(x: float, z: float) -> bool:
	for way: Array in d.ways:
		for i in way.size() - 1:
			var p := Vector2(x, z)
			if Geometry2D.get_closest_point_to_segment(p, Vector2(way[i][0], way[i][1]), Vector2(way[i + 1][0], way[i + 1][1])).distance_to(p) < maxf(way[i][3], way[i + 1][3]) + 1.0:
				return true
	return false
