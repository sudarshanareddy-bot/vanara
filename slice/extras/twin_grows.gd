extends SliceExtra
## A god's power learns ("god", "name"; as it stands: the Ashvins' twin): "steps": [{"when": facts, "to": 2, "title", "says", "news"}, ...]. A light goes up where he
## stands. "news": the button and what it does now, shown low in the picture until he has done it once (gift_news.gd).
## "ends": facts from which on the gods are silent and he does not come again.
## "hints": [{"when": facts, "until": facts, "near": [x, z, metres], "says": [a plain hint, a clearer one]}]: for somebody
## who stands in that place and gets no further: the first after a minute, the second 45 seconds later, each once.

const FIRST_HINT := 60.0
const NEXT_HINT := 45.0

var _told := 0
var _stuck := 0.0
var _hint := -1 ## which entry of "hints" he is at
var _said := 0 ## how many of its lines he has read


func first() -> Dictionary:
	return {"steps": [], "ends": [], "hints": [], "god": "ashvins", "name": "THE ASHVINS"}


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
		var news: Dictionary = s.get("news", {})
		lv.gifts.grow(d.god, int(s.to), true, news)
		var h := lv.hero
		SliceBits.of(lv).star(h.position + Vector3(0, 1.3, 0), 2.6, Color(2.8, 2.0, 0.9), 0.35)
		SliceBits.of(lv).wave(h.position + Vector3(0, 0.2, 0), 7.0, Color(2.2, 1.6, 0.7), 0.8, true)
		lv.audio.tone("bell", -4.0, 1.2)
		lv.hud.note(d.name, s.title, s.says if news.is_empty() else "", 9.0 if news.is_empty() else 5.0) # the card below says the rest
	_hints(_dt)
	# while he stands and waits in a court that is not yet solved, the twin does not grow tired
	var g := lv.gifts
	if is_instance_valid(g.twin) and g.get("_twin_goal") == Vector3.INF and g.get("_twin_foe") == null:
		for m in lv.missions:
			if m is SliceSolve and not m.done and m.d.area.size() >= 3 and Vector2(g.twin.position.x - m.d.area[0], g.twin.position.z - m.d.area[1]).length() < float(m.d.area[2]) + 4.0:
				g.set("_twin_t", maxf(float(g.get("_twin_t")), 9.0))


func _hints(dt: float) -> void:
	var h := lv.hero.position
	var now := -1
	for i in d.hints.size():
		var q: Dictionary = d.hints[i]
		if lv.story.holds(q.get("when", [])) and not lv.story.holds(q.until) and Vector2(h.x - q.near[0], h.z - q.near[1]).length() < q.near[2]:
			now = i
			break
	if now != _hint: # he got further, or went away
		_hint = now
		_stuck = 0.0
		_said = 0
	if now < 0 or lv.hud.speaking() or lv.demons.any(func(e): return is_instance_valid(e) and not e.dead and e.aware > 0.5):
		return
	_stuck += dt
	var says: Array = d.hints[now].says
	if _said < says.size() and _stuck > FIRST_HINT + NEXT_HINT * _said:
		lv.hud.note("A HINT", d.hints[now].get("title", "The Ashvins' twin"), says[_said], 10.0)
		_said += 1


func memory() -> Dictionary:
	return {"on": on, "told": _told}


func recall(m: Dictionary) -> void:
	super(m)
	_told = int(m.get("told", 0))
	for i in _told:
		lv.gifts.grow(d.god, int(d.steps[i].to))
