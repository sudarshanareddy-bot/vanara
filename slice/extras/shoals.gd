extends SliceExtra
## Sandbanks in the sea, solid ground to build and to fight on: "list" [[x, z, half wide, half long, metres above the water]].


func first() -> Dictionary:
	return {"list": []}


func shape(w: SliceWorld) -> void:
	var edge := FastNoiseLite.new()
	edge.seed = 41
	edge.frequency = 0.07
	for q in d.list:
		var out := 1.75
		for j in range(maxi(int(q[1] - q[3] * out) - w.z0, 0), mini(int(q[1] + q[3] * out) - w.z0, w.deep) + 1):
			for i in range(maxi(int(q[0] - q[2] * out) - w.x0, 0), mini(int(q[0] + q[2] * out) - w.x0, w.wide) + 1):
				var x := float(w.x0 + i)
				var z := float(w.z0 + j)
				var r := pow(pow(absf(x - q[0]) / q[2], 2.6) + pow(absf(z - q[1]) / q[3], 2.6), 1.0 / 2.6) + edge.get_noise_2d(x, z) * 0.22
				var y: float = SliceCountry.WATER + lerpf(q[4], -5.0, smoothstep(0.70, 1.62, r)) + 0.18 * edge.get_noise_2d(x * 1.7, z * 1.7)
				var k := j * (w.wide + 1) + i
				w.heights[k] = maxf(w.heights[k], y)
