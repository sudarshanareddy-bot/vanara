extends RefCounted
## Bharata, who ruled fourteen years for his brother and slept on the floor beside the throne. He
## moves as Rama does, for he learned it from him, but slower and a little bowed: thin, tired, at peace.

const RAMA := preload("res://slice/anim/people/rama.gd")
const LIFE := {"breath": 5.0, "deep": 0.8, "sway": 9.6, "wide": 0.007}
const TEMPER := {"slow": 1.45, "soft": 0.8}
const WORN := {"hip": [0.0, -0.012, 0.0], "cr": [0, 6, 0], "look": [0, 3, 0]}
const SLOW := 1.18


static func _bowed(m: Dictionary) -> Dictionary:
	var out := m.duplicate(true)
	for ch in WORN:
		if out.has(ch):
			for i in 3:
				out[ch][i] = float(out[ch][i] if i < out[ch].size() else 0.0) + WORN[ch][i] if i < out[ch].size() else WORN[ch][i]
	return out


static func clips() -> Dictionary:
	var his := RAMA.clips()
	var c := {}
	for n in ["Idle", "Idle_1", "Idle_2", "Idle_3", "Talk_1", "Talk_2", "Talk_3", "Talk_Ask", "Talk_Loud", "Hear_1", "Hear_2"]:
		var q: Dictionary = his[n].duplicate()
		q.at = his[n].at.map(func(m: Array) -> Array: return [m[0] * SLOW, _bowed(m[1])])
		if q.has("loop"):
			q.loop = q.loop * SLOW
		c[n] = q
	var stand := _bowed(RAMA.stand())
	c["Walk"] = SliceGait.make({"pace": 1.12, "round": 1.22, "carry": 0.65, "wide": 0.080, "out": 8.0, "lift": 0.050, "kick": 20.0, "strike": 10.0, "push": 34.0, "low": 0.040, "bob": 0.011, "roll": 0.018,
		"twist": 5.0, "chest": 4.0, "tilt": 2.0, "lean": 2.0, "bend": 4.0, "nod": 5.0, "late": 0.07, "arm": [0.31, -0.585, 0.05, 0.11, 0.03], "re": [-0.4, -0.05, -0.95], "le": [0.4, -0.05, -0.95], "op": [0.6, 0.6]})
	c["Walk_Formal"] = c["Walk"]
	c.merge(SliceShared.of(stand, TEMPER))
	return c
