class_name SliceSceneStep
extends SliceTask
## The step "scene": a great moment that the people of the story play
## themselves (slice/theatre/scene.gd). It begins when he comes near.

var _scene: SliceScene


func first() -> Dictionary:
	return {"cast": {}, "shots": [], "at": null, "turn": 0.0, "gives": "", "to": 0, "back": [], "floor": null}


func tick(_dt: float) -> bool:
	if done or waits():
		return false
	if _scene == null:
		if area_dist(lv.hero.position) > 0.0 or not lv.story.talk.is_empty() or not lv.hero.mover.grounded() or lv.hud.story_box.modulate.a > 0.05: # what he has just won is read first
			lv.hud.objective(d.goal)
			return false
		entered = true
		lv.events._people() # whoever stood here waiting for it goes: he plays in it himself
		_scene = SliceScene.new()
		lv.add_child(_scene)
		_scene.stays_dark = lv.plan.d.ending.get("quiet", false) and lv.plan.d.epilogue.is_empty() and lv.closes_with(self)
		_scene.over.connect(func() -> void:
			_scene = null
			if d.gives != "": # a god's power, given in this scene
				lv.gifts.grant(d.gives)
				if int(d.to) > 0: # so far it has grown with it
					lv.gifts.grow(d.gives, int(d.to))
			_finish())
		var what := d.duplicate()
		if what.at == null:
			what.at = [d.area[0], d.area[1]]
		_scene.play(lv, what)
	return true


func reset() -> void:
	super()
	if is_instance_valid(_scene):
		_scene.stop()
	_scene = null
