class_name SliceReach
extends SliceTask
## The task "reach": go there. up: how far above the ground he must stand (a
## roof, a treetop); 0 asks for nothing.


func first() -> Dictionary:
	return {"goal": "Find the way there", "up": 0.0}


func tick(_dt: float) -> bool:
	if done:
		return false
	var p := lv.hero.position
	var near := area_dist(p)
	if near < 0.0 and lv.hero.mover.grounded() and p.y - lv.height_at(p.x, p.z) >= d.up:
		entered = true
		_finish()
		return false
	if near < 12.0 or d.main:
		lv.hud.objective(d.goal)
		return true
	return false
