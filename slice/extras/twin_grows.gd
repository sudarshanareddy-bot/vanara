extends SliceExtra
## A god's power learns ("god", "name"; as it stands: the Ashvins' twin): "steps": [{"when": facts, "to": 2, "title", "says"}, ...]. A light goes up where he stands.
## "ends": facts from which on the gods are silent and he does not come again.

var _told := 0


func first() -> Dictionary:
	return {"steps": [], "ends": [], "god": "ashvins", "name": "THE ASHVINS"}


func tick(_dt: float) -> void:
	if not d.ends.is_empty() and lv.story.holds(d.ends):
		if not lv.gifts.silent:
			lv.gifts.silent = true
			if is_instance_valid(lv.gifts.twin):
				lv.gifts._drop_twin()
		return
	while _told < d.steps.size() and lv.story.holds(d.steps[_told].when):
		var s: Dictionary = d.steps[_told]
		_told += 1
		if lv.gifts.grown(d.god) >= int(s.to):
			continue
		lv.gifts.grow(d.god, int(s.to))
		var h := lv.hero
		SliceBits.of(lv).star(h.position + Vector3(0, 1.3, 0), 2.6, Color(2.8, 2.0, 0.9), 0.35)
		SliceBits.of(lv).wave(h.position + Vector3(0, 0.2, 0), 7.0, Color(2.2, 1.6, 0.7), 0.8, true)
		lv.audio.tone("bell", -4.0, 1.2)
		lv.hud.note(d.name, s.title, s.says, 7.0)


func memory() -> Dictionary:
	return {"on": on, "told": _told}


func recall(m: Dictionary) -> void:
	super(m)
	_told = int(m.get("told", 0))
	for i in _told:
		lv.gifts.grow(d.god, int(d.steps[i].to))
