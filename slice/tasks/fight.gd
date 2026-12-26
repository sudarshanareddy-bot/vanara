class_name SliceFight
extends SliceTask
## The task "fight": drive every one of its guards out of the place.


var _owed := false ## the guards are still to come


func first() -> Dictionary:
	return {"goal": "Drive the rakshasas out"}


## "late": true: they come only when their hour has come, and stand in nobody's way before it.
func start() -> void:
	_owed = d.get("late", false) and waits()
	if not _owed:
		super()


func tick(_dt: float) -> bool:
	if done:
		return false
	if _owed:
		_owed = false
		super.start()
	var near := area_dist(lv.hero.position)
	if not entered and near < 6.0:
		_enter()
	var left := foes().size()
	if entered and left == 0:
		_finish()
		return false
	if near < 14.0:
		lv.hud.objective("%s    %d left" % [d.goal, left] if left > 0 else d.goal)
		return true
	return false
