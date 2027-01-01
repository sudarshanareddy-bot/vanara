class_name SliceChampion
extends SliceTask
## The task "champion": a named foe with moves of his own, halfway through a level (a sub boss). As many as a level wants.
## He fights with the whole machinery of a level's boss: "boss": {"file", "at", "ring", "wake", "goal", "lamp", "own"} as in
## the level's own "boss". He fights in the open (arena.gd, "free"): no wall round him and no camera of his own; who runs off far is
## followed a little way, then he waits; companions and other foes join in. While they fight he IS the level's boss (level.gd, plan.boss and arena); then the own one comes back.

var arena: SliceArena ## his ground, built with the level
var plan_ := {}
var fell := false
var _after := 0.0
var _was := [] ## the level's own boss, his place, his ring and his ground


func first() -> Dictionary:
	return {"boss": {}}


func start() -> void:
	super()
	plan_ = SlicePlan.filled(d.boss, SlicePlan.BOSS)
	if d.goal == "":
		d.goal = plan_.goal
	else:
		plan_.goal = d.goal
	arena = SliceArena.new()
	arena.free = true
	lv.add_child(arena)
	_swap()
	arena.build(lv, lv.plan.boss_book(), lv.plan.boss_at, lv.plan.ring)
	_swap_back()


func _swap() -> void:
	_was = [lv.plan.boss, lv.plan.boss_at, lv.plan.ring, lv.arena, lv.boss_met]
	lv.plan.boss = plan_
	lv.plan.boss_at = SlicePlan.v3(plan_.at)
	lv.plan.ring = float(plan_.ring)
	lv.arena = arena


func _swap_back() -> void:
	if _was.is_empty():
		return
	lv.plan.boss = _was[0]
	lv.plan.boss_at = _was[1]
	lv.plan.ring = _was[2]
	lv.arena = _was[3]
	lv.boss_met = _was[4]
	_was = []


func tick(_dt: float) -> bool:
	if done or waits() or lv.champion != null or lv.stage != "roam" or lv.in_scene() or not lv.story.talk.is_empty() or lv.hero.dead:
		return false
	var h := lv.hero
	if not entered and area_dist(h.position) < 4.0:
		_enter()
	if Vector2(h.position.x - plan_.at[0], h.position.z - plan_.at[1]).length() > float(plan_.wake) or h.mover.state in ["swim", "air"]:
		return false
	if not entered:
		_enter()
	_swap()
	fell = false
	_after = 0.0
	lv.champion = self
	lv._start_boss()
	return true


## The level tells him that he is beaten.
func beaten() -> void:
	fell = true
	_after = 0.0
	_finish()


## The hero fell: he waits for him again. Called once he is gone from the field.
func again() -> void:
	_swap_back()
	lv.champion = null


## Every frame while the level is his, and a moment longer: the last blow is still being shown.
func leave(dt: float) -> void:
	_after += dt
	if fell and _after > 1.6 and not (is_instance_valid(lv.last_blow) and not lv.last_blow.is_queued_for_deletion()):
		again()
