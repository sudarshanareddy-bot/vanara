class_name SliceSolve
extends SliceTask
## The task "solve": it is done when the puzzle pieces (or camps) that open it have done their part (pieces.gd).
## needs: "all" of them, or "one". "lead": true: until he has been at "entry", the screen points there and not at the pieces.

var _led := false


func first() -> Dictionary:
	return {"goal": "Find out how it works", "needs": "all"}


## The pieces that still wait, else the place itself.
func goals() -> Array:
	if done or waits():
		return []
	if d.get("lead", false) and not _led: # first the way in (the foot of a stair), then what is to be done inside
		var door := _at(d.entry)
		if door.distance_to(lv.hero.position) > 3.5 and not entered:
			return [door]
		_led = true
	var left: Array = lv.pieces.missing(id) if lv.pieces else []
	return left if not left.is_empty() else [_at(d.entry)]


func tick(_dt: float) -> bool:
	if done or lv.pieces == null:
		return false
	var near := area_dist(lv.hero.position)
	if near < 0.0 and not entered:
		_enter()
	if lv.pieces.asked(id, d.needs):
		entered = true
		_finish()
		return false
	if near < 12.0 or d.main:
		lv.hud.objective(d.goal)
		return true
	return false
