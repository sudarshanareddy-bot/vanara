extends SliceExtra
## The land's end: dunes, a wide beach, and a sea floor so flat that the sea can draw back far over it (Rama and the Ocean).
## "line" [[z, metres above the still water], ...]: the ground from the dunes out into the sea, the same all along the shore;
## "dunes" [how high, up to which z]: hills of sand left and right of the way; "tops" [[x, z, radius, metres above the still water], ...].


func first() -> Dictionary:
	return {"line": [], "dunes": [1.6, -20.0], "tops": []}


func _line(z: float) -> float:
	var l: Array = d.line
	for i in range(1, l.size()):
		if z <= l[i][0]:
			return lerpf(l[i - 1][1], l[i][1], smoothstep(l[i - 1][0], l[i][0], z))
	return l[-1][1]


func shape(w: SliceWorld) -> void:
	var n := FastNoiseLite.new()
	n.seed = 23
	n.frequency = 0.035
	for j in w.deep + 1:
		var z := float(w.z0 + j)
		var near := smoothstep(float(d.line[0][0]) - 14.0, float(d.line[0][0]), z) * (1.0 - smoothstep(float(d.line[-1][0]), float(d.line[-1][0]) + 14.0, z))
		if near <= 0.0:
			continue
		for i in w.wide + 1:
			var x := float(w.x0 + i)
			var y := _line(z + 2.2 * n.get_noise_2d(x * 0.8, 7.0) * smoothstep(20.0, 60.0, z))
			var hills := (1.0 - smoothstep(d.dunes[1] - 16.0, d.dunes[1] + 6.0, z)) * smoothstep(9.0, 26.0, absf(x))
			y += hills * d.dunes[0] * (0.6 + n.get_noise_2d(x * 1.3, z * 1.9) * 1.6) + 0.10 * n.get_noise_2d(x * 4.0, z * 4.0)
			for q in d.tops:
				var r := Vector2(x - q[0], z - q[1]).length()
				y = lerpf(maxf(y, q[3]), y, smoothstep(q[2], q[2] * 2.6, r))
			var edge := smoothstep(w.wide * 0.5 - 12.0, w.wide * 0.5 - 2.0, absf(x - (w.x0 + w.wide * 0.5)))
			var k := j * (w.wide + 1) + i
			w.heights[k] = lerpf(w.heights[k], SliceCountry.WATER + y, near * (1.0 - edge))
