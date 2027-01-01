class_name SliceSceneStep
extends SliceTask
## The step "scene": a great moment that the people of the story play
## themselves (slice/theatre/scene.gd). It begins when he comes near.

## plays: names of files in slice/stories/scenes, one straight after the other, instead of cast and shots here. With "quiet"
## in the level's ending the last of them closes the level in the dark.

var _scene: SliceScene
var _part := 0
var _since := 0.0


func first() -> Dictionary:
	return {"cast": {}, "shots": [], "at": null, "turn": 0.0, "gives": "", "to": 0, "back": [], "even": null, "plays": [], "rest": 0.0} ## rest: so many seconds after he could begin


## It begins in its area: an entry that lies outside is not where the sign belongs.
func goals() -> Array:
	return [] if done or waits() else [_at(d.entry if area_dist(_at(d.entry)) <= 0.0 else d.area)]


func tick(dt: float) -> bool:
	if done or waits():
		return false
	if _scene == null:
		_since += dt
		if _since < float(d.rest):
			return false
		if area_dist(lv.hero.position) > 0.0 or not lv.story.talk.is_empty() or not lv.hero.mover.grounded() or lv.hud.story_box.modulate.a > 0.05: # what he has just won is read first
			lv.hud.objective(d.goal)
			return false
		entered = true
		lv.events._people() # whoever stood here waiting for it goes: he plays in it himself
		_part = 0
		_begin()
	return true


func _begin() -> void:
	_scene = SliceScene.new()
	lv.add_child(_scene)
	var what := d.duplicate()
	var last := true
	if not d.plays.is_empty():
		var of: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://slice/stories/scenes/%s.json" % d.plays[_part]))
		what.merge({"cast": of.cast, "shots": of.shots}, true)
		if of.has("set"):
			what["set"] = of["set"]
		last = _part == d.plays.size() - 1
		what["goes_on"] = not last
	_scene.stays_dark = last and lv.plan.d.ending.get("quiet", false) and lv.plan.d.epilogue.is_empty() and lv.closes_with(self)
	_scene.over.connect(func() -> void:
		_scene = null
		if last:
			if d.gives != "": # a god's power, given in this scene
				lv.gifts.grant(d.gives)
				if int(d.to) > 0: # so far it has grown with it
					lv.gifts.grow(d.gives, int(d.to))
			_finish()
		else:
			_part += 1
			_begin())
	if what.at == null:
		what.at = [d.area[0], d.area[1]]
	_scene.play(lv, what)
	if lv.allies: # whoever goes home now does so while the picture is elsewhere
		lv.allies._roll()


func reset() -> void:
	super()
	if is_instance_valid(_scene):
		_scene.stop()
	_scene = null
