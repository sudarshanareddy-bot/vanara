extends SliceExtra
## The ground under river steps (the building "ghat"), half a metre below every step, so that no earth lies on them and none
## of them hangs in the air. {"do": "ghat_bed", "at": where the steps begin, "long", "steps", "top": height there}; they go down towards +z.

const RISE := 0.28
const RUN := 0.62


func first() -> Dictionary:
	return {"long": 8.0, "steps": 10, "top": 0.0}


func keeps_clear(x: float, z: float) -> bool:
	return absf(x - d.at[0]) < float(d.long) * 0.5 + 1.0 and z > d.at[1] - 1.0 and z < d.at[1] + float(d.steps) * RUN + 2.0


func shape(w: SliceWorld) -> void:
	var deep := float(d.steps) * RUN
	for j in w.deep + 1:
		var z := w.z0 + j - float(d.at[1])
		if z < -4.0 or z > deep + 3.0:
			continue
		for i in w.wide + 1:
			var side := absf(w.x0 + i - float(d.at[0])) - float(d.long) * 0.5
			if side > 2.5:
				continue
			var k := j * (w.wide + 1) + i
			var y: float = d.top if z <= 0.0 else float(d.top) - 0.45 - minf(z, deep) / RUN * RISE
			w.heights[k] = lerpf(y, w.heights[k], smoothstep(-0.5, 2.5, side))
