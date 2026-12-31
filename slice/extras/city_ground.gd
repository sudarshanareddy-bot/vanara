extends SliceExtra
## The even ground of a city, before anything stands on it.
## "flat": [[x0, z0, x1, z1, height, metres over which the wild land eases into it], ...]
## "river_steps": [[x of the bank, z0, z1, -1 or 1: which way the water lies, how deep the bed is], ...]
##   the bank is dug away there, so that the steps (building "ghat" with "y") show from top to bottom


func first() -> Dictionary:
	return {"flat": [], "river_steps": []}


func shape(w: SliceWorld) -> void:
	for j in w.deep + 1:
		for i in w.wide + 1:
			var x := w.x0 + i
			var z := w.z0 + j
			var k := j * (w.wide + 1) + i
			for f in d.flat:
				var out := Vector2(maxf(f[0] - x, x - f[2]), maxf(f[1] - z, z - f[3])).max(Vector2.ZERO).length()
				if out < f[5]:
					w.heights[k] = lerpf(f[4], w.heights[k], smoothstep(0.0, f[5], out))
			for s in d.river_steps:
				var past: float = (x - s[0]) * s[3] # metres out over the water
				if z >= s[1] and z <= s[2] and past > 0.5 and past < 24.0:
					var low := maxf(-0.45 * past - 0.3, s[4])
					w.heights[k] = low if past < 9.0 else minf(w.heights[k], low)


func keeps_clear(x: float, z: float) -> bool:
	return d.flat.any(func(f): return x > f[0] and x < f[2] and z > f[1] and z < f[3])
