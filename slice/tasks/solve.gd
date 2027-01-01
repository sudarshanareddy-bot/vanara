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
	if d.has("sign"): # the level's file says it: [x, z]
		return [_at(d.sign)]
	if lv.pieces == null:
		return [_at(d.entry)]
	if d.get("search", false) and entered: # what he looks for is for him to find: the map shows only where to look (objectives.gd)
		return []
	var out := []
	for x in lv.extras:
		if id in x.d.opens and not x.on:
			var p: Vector3 = x.sign_at()
			# one that says where it is, is believed. One that does not, and works in many places (a river, a road), may stand far
			# from where this step is done: that is no sign
			if p.is_finite() and (Vector2(p.x - x.global_position.x, p.z - x.global_position.z).length() > 0.5 or area_dist(p) < 14.0):
				out.append(p)
	for p in lv.pieces.missing(id):
		if not out.has(p) and not lv.extras.any(func(x): return id in x.d.opens and p.is_equal_approx(x.sign_at())) and (entered or area_dist(p) < 6.0):
			out.append(p)
	return out if not out.is_empty() else [_at(d.area if entered else d.entry)]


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
