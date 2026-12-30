extends SliceExtra
## A name for "this has been done": another extra of the same level calls finish() on it, and a step "solve" that it
## opens is over. "up": metres over the ground where the sign of the goal hovers. "from": facts that finish it alone.
## "near": [x, y, z, metres]: it is done when he stands there.


func first() -> Dictionary:
	return {"up": 0.0, "from": [], "near": []}


func tick(_dt: float) -> void:
	if not on and not d.from.is_empty() and lv.story.holds(d.from):
		finish()
	if not on and not d.near.is_empty() and lv.hero.mover.grounded() and lv.hero.position.distance_to(Vector3(d.near[0], d.near[1], d.near[2])) < float(d.near[3]):
		finish()


func sign_at() -> Vector3:
	return global_position + Vector3(0, float(d.up), 0)


## Of this level, by name; null: there is none.
static func of(level: SliceLevel, called: String) -> SliceExtra:
	for x in level.extras:
		if x.id == called:
			return x
	return null
