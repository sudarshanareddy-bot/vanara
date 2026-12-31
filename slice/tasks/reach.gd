class_name SliceReach
extends SliceTask
## The task "reach": go there. up: how far above the ground he must stand (a
## roof, a treetop), the ground under him or at the entry, whichever is lower: a terrace that is
## shaped into the land is itself ground, and nobody ever stood 4 m above it (The Drowned Fort,
## 31 Dec: the level could not be finished); high: how far above the ground at the entry (the top of a
## hill or a cliff). 0 asks for nothing.


func first() -> Dictionary:
	return {"goal": "Find the way there", "up": 0.0, "high": 0.0}


## The place itself, which may be the top of a gate or a cliff, not the way up to it.
func goals() -> Array:
	return [] if done or waits() else [_at(d.area)]


func tick(_dt: float) -> bool:
	if done:
		return false
	var p := lv.hero.position
	var near := area_dist(p)
	if near < 0.0 and lv.hero.mover.grounded() and _up(p) >= d.up and _high_enough(p.y):
		entered = true
		_finish()
		return false
	if near < 12.0 or d.main:
		lv.hud.objective(d.goal)
		return true
	return false


func _up(p: Vector3) -> float:
	return p.y - minf(lv.height_at(p.x, p.z), lv.height_at(d.entry[0], d.entry[1]))


func _high_enough(y: float) -> bool:
	return d.high <= 0.0 or y - lv.height_at(d.entry[0], d.entry[1]) >= d.high
