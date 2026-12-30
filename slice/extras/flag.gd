extends SliceExtra
## A plain yes or no with a name, for the other extras of a level: true once its facts hold ("when" or "from"), once
## he stands at "near" ([x, z, metres] or [x, y, z, metres]), or once another extra raises it. "extra:<id>" in any
## "when" asks for it, and a step "solve" that it opens is over. "up": metres over the ground where the goal's sign hovers.


func first() -> Dictionary:
	return {"when": [], "from": [], "near": [], "up": 0.0}


func tick(_dt: float) -> void:
	if on:
		return
	var facts: Array = d.when + d.from
	if not facts.is_empty() and lv.story.holds(facts):
		finish()
	elif d.near.size() == 3 and Vector2(lv.hero.position.x - d.near[0], lv.hero.position.z - d.near[1]).length() < d.near[2]:
		finish()
	elif d.near.size() == 4 and lv.hero.mover.grounded() and lv.hero.position.distance_to(Vector3(d.near[0], d.near[1], d.near[2])) < float(d.near[3]):
		finish()


func sign_at() -> Vector3:
	return global_position + Vector3(0, float(d.up), 0)


## Of this level, by name; null: there is none.
static func of(level: SliceLevel, called: String) -> SliceExtra:
	for x in level.extras:
		if x.id == called:
			return x
	return null


## The flag of that name; its state now and, when it changes, the news of it.
static func raise(lv_: SliceLevel, name_: String, up := true) -> void:
	for x: SliceExtra in lv_.extras:
		if x.id == name_ and x.on != up:
			if up:
				x.finish()
			else:
				x.on = false
