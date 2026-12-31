extends SliceExtra
## A valley cut into steps of rock that climb away from `at` in the direction `yaw`, between two cliffs.
## {"do": "terraces", "at": [x, z], "yaw": 0, "steps": [[metres ahead, height of the ground from there on], ...],
##  "half": half as wide as the valley (or a list, one for each step and one for the ground before the first),
##  "sides": height of the cliffs beside it above the ground there, "back": metres behind `at` where it begins,
##  "shut": true: a cliff closes it behind `at` too, "back" metres away,
##  "bend": how far the middle of each edge lies behind its ends, "rough": how uneven the edges are}

const FACE := 1.5 ## metres from the foot of a face to its edge


func first() -> Dictionary:
	return {"yaw": 0.0, "steps": [], "half": 15.0, "sides": 13.0, "back": 30.0, "shut": false, "bend": 2.0, "rough": 1.0, "long": 400.0, "knolls": []}


func shape(w: SliceWorld) -> void:
	var ahead := Vector2(sin(deg_to_rad(d.yaw)), cos(deg_to_rad(d.yaw)))
	var side := ahead.orthogonal()
	var at := Vector2(d.at[0], d.at[1])
	var halves: Array = d.half if d.half is Array else range(d.steps.size() + 1).map(func(_i): return d.half)
	var row := w.wide + 1
	for j in w.deep + 1:
		for i in row:
			var p := Vector2(w.x0 + i, w.z0 + j)
			var u := (p - at).dot(ahead)
			var v := (p - at).dot(side)
			if u < -float(d.back) - 14.0 or u > float(d.long):
				continue
			var n := w._edge.get_noise_2d(p.x * 0.7, p.y * 0.7) * 2.0 + w._edge.get_noise_2d(p.x * 2.1 + 50.0, p.y * 2.1) * 0.7
			var y := 0.0
			var half := float(halves[0])
			var was := 0.0
			for k in d.steps.size():
				var s: Array = d.steps[k]
				var edge: float = float(s[0]) - float(d.bend) * (1.0 - minf(v * v / (half * half), 1.0)) * -1.0 + n * 0.8 * float(d.rough)
				var on := smoothstep(edge, edge + FACE, u)
				y += (float(s[1]) - was) * on
				half = lerpf(half, float(halves[mini(k + 1, halves.size() - 1)]), smoothstep(edge - 1.0, edge + 3.0, u))
				was = float(s[1])
			y += (w.heights[j * row + i] - 0.0) * 0.12 + w._noise.get_noise_2d(p.x * 1.6, p.y * 1.6) * 0.16
			for q in d.knolls: # [x, z, radius of its top, height]: a stump of rock left standing
				y += float(q[3]) * (1.0 - smoothstep(0.0, 1.5, p.distance_to(Vector2(q[0], q[1])) - float(q[2]) - n * 0.35))
			var off := absf(v) - half - n * 0.9
			if d.shut:
				off = maxf(off, -u - float(d.back) - n * 0.9)
			if off > 0.0: # the cliffs beside it, in two or three shelves
				var high := float(d.sides)
				y += high * (0.62 * smoothstep(0.0, 1.8, off) + 0.38 * smoothstep(4.0 + n, 6.5 + n, off))
				y += w._roll.get_noise_2d(p.x, p.y) * 5.0 * smoothstep(6.0, 16.0, off)
			var k_in := (1.0 if d.shut else smoothstep(-float(d.back) - 12.0, -float(d.back), u)) * (1.0 - smoothstep(float(d.long) - 12.0, float(d.long), u))
			w.heights[j * row + i] = lerpf(w.heights[j * row + i], y, k_in)
