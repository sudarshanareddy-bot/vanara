extends SliceExtra
## A plain yes or no with a name, for the other extras of a level: true once its facts hold ("when"), or once one of
## them raises it. "extra:<id>" in any "when" asks for it.


func first() -> Dictionary:
	return {"when": [], "near": []}


func tick(_dt: float) -> void:
	if not on and not d.when.is_empty() and lv.story.holds(d.when):
		finish()
	if not on and not d.near.is_empty() and Vector2(lv.hero.position.x - d.near[0], lv.hero.position.z - d.near[1]).length() < d.near[2]:
		finish()


## The flag of that name; its state now and, when it changes, the news of it.
static func raise(lv_: SliceLevel, name_: String, up := true) -> void:
	for x: SliceExtra in lv_.extras:
		if x.id == name_ and x.on != up:
			if up:
				x.finish()
			else:
				x.on = false
