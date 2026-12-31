extends SliceExtra
## After a great fight he gets his breath back: once "when" (facts) holds, his petals fill again within a few seconds.
## For fights that follow one another without a lamp between them.

var _left := -1.0
var _done := false


func first() -> Dictionary:
	return {"when": [], "secs": 3.0}


func tick(dt: float) -> void:
	if _done or lv.hero.dead or not lv.story.holds(d.when) or lv.played:
		return
	var h := lv.hero
	if _left < 0.0:
		_left = float(d.secs)
		if h.hp < h.max_hp:
			SliceGodFx.glow(self, h.position + Vector3(0, 1.1, 0) - global_position, 0.5, Color(1.0, 0.72, 0.34), _left)
	_left -= dt
	h.hp = minf(h.max_hp, h.hp + h.max_hp * dt / float(d.secs))
	_done = _left <= 0.0
