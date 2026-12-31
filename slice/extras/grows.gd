extends SliceExtra
## A god's power grows within a level: "power", "colour" [r, g, b], "god" (the name shown), "steps": [{"when": facts, "to": 2 or 3,
## "title", "says"}, ...]. The hero gets new strength, a light goes up where he stands, a short line says what is new.

var _told: Array = []


func first() -> Dictionary:
	return {"power": "varuna", "god": "VARUNA", "colour": [0.7, 1.9, 2.6], "steps": []}


func tick(_dt: float) -> void:
	if not lv.story.talk.is_empty():
		return
	for i in d.steps.size():
		var s: Dictionary = d.steps[i]
		if i in _told or not lv.story.holds(s.when):
			continue
		_told.append(i)
		if lv.gifts.grown(d.power) >= int(s.to):
			continue
		lv.gifts.grow(d.power, int(s.to))
		var c := Color(d.colour[0], d.colour[1], d.colour[2])
		var at := lv.hero.position
		SliceBits.of(lv).star(at + Vector3(0, 1.3, 0), 2.6, c, 0.35)
		SliceBits.of(lv).wave(at + Vector3(0, 0.2, 0), 7.0, c * 0.8, 0.8, true)
		lv.audio.tone("bell", -4.0, 0.9)
		lv.hud.note(d.god, s.title, s.says, 7.0)


func memory() -> Dictionary:
	return {"on": on, "told": _told}


func recall(m: Dictionary) -> void:
	super(m)
	_told = m.get("told", []).map(func(i): return int(i))
	for i in _told:
		lv.gifts.grow(d.power, int(d.steps[i].to))
