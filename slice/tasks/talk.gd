class_name SliceTalkStep
extends SliceTask
## The step "talk": hear what somebody has to say.
##   say:   the id of a talk in the level's story file. Done once it is heard.
##   lines: [[who, words, seconds], ...] instead: said one after the other while
##          he is near and free to walk about. For a farewell, or a vow.

var _i := 0
var _t := 0.0


func first() -> Dictionary:
	return {"goal": "Listen", "say": "", "lines": []}


func goals() -> Array:
	if done or waits():
		return []
	for t in lv.story.d.talks:
		if t.id == d.say:
			var c: Dictionary = lv.story._cast.get(t.who, {})
			if is_instance_valid(c.get("fig")):
				# a companion runs along beside Angada: point to the place where he will tell it
				return [lv.story.place_of(t.who) if c.fig is SliceAlly and lv.story.place_of(t.who) != Vector3.INF else c.fig.position]
	return [_at(d.area)]


func tick(dt: float) -> bool:
	if done:
		return false
	if d.say != "":
		entered = true
		if d.say in lv.story.said:
			_finish()
			return false
		lv.hud.objective(d.goal)
		return true
	var near := area_dist(lv.hero.position)
	if not entered:
		if near < 1.0:
			_enter()
			_t = 0.6
		lv.hud.objective(d.goal)
		return true
	if near > 6.0: # they wait for him
		lv.hud.objective(d.goal)
		return true
	_t -= dt
	if _t <= 0.0:
		if _i >= d.lines.size():
			_finish()
			return false
		var l: Array = d.lines[_i]
		_t = l[2] if l.size() > 2 else 1.8 + l[1].length() * 0.06
		lv.hud.say(SliceStory.read("people")[l[0]].name if SliceStory.read("people").has(l[0]) else l[0], l[1], _t)
		_t += 0.4
		_i += 1
	lv.hud.objective(d.goal)
	return true


func reset() -> void:
	super()
	_i = 0
	_t = 0.6
