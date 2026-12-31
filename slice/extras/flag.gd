extends SliceExtra
## A plain yes or no with a name, for the other extras of a level: true once its facts hold ("when" or "from"), once he
## stands at "near" ([x, z, metres] or [x, y, z, metres]), or once another extra raises it (raise(), or finish() on it).
## "extra:<id>" in any "when" asks for it, and a step "solve" that it opens is over. "up": metres over the ground where
## the sign of the goal hovers.


func first() -> Dictionary:
	return {"when": [], "from": [], "near": [], "up": 0.0}


func tick(_dt: float) -> void:
	if on:
		return
	if not d.when.is_empty() and lv.story.holds(d.when):
		finish()
	elif not d.from.is_empty() and lv.story.holds(d.from):
		finish()
	elif d.near.size() == 3 and Vector2(lv.hero.position.x - d.near[0], lv.hero.position.z - d.near[1]).length() < float(d.near[2]):
		finish()
	elif d.near.size() >= 4 and lv.hero.mover.grounded() and lv.hero.position.distance_to(Vector3(d.near[0], d.near[1], d.near[2])) < float(d.near[3]):
		finish()


func sign_at() -> Vector3:
	for x in lv.extras: # the mechanic that raises this flag may lead him there bit by bit: leads(id) says where to go now
		if x != self and x.has_method("leads"):
			var to: Vector3 = x.leads(id)
			if to != Vector3.INF:
				return to
	return super.sign_at() + Vector3(0, float(d.up), 0)


## The flag of that name; its state now and, when it changes, the news of it.
static func raise(lv_: SliceLevel, name_: String, up := true) -> void:
	for x: SliceExtra in lv_.extras:
		if x.id == name_ and x.on != up:
			if up:
				x.finish()
			else:
				x.on = false


## Of this level, by name; null: there is none.
static func of(level: SliceLevel, called: String) -> SliceExtra:
	for x in level.extras:
		if x.id == called:
			return x
	return null
