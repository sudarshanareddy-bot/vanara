extends SliceExtra
## A name for "this has been done": another extra of the same level calls finish() on it, and a step "solve" that it
## opens is over. "up": metres over the ground where the sign of the goal hovers. "from": facts that finish it alone.


func first() -> Dictionary:
	return {"up": 0.0, "from": []}


func tick(_dt: float) -> void:
	if not on and not d.from.is_empty() and lv.story.holds(d.from):
		finish()


func sign_at() -> Vector3:
	return global_position + Vector3(0, float(d.up), 0)


## Of this level, by name; null: there is none.
static func of(level: SliceLevel, called: String) -> SliceExtra:
	for x in level.extras:
		if x.id == called:
			return x
	return null
