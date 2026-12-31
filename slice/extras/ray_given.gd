extends SliceExtra
## When the last mirror stands right, the small sun has learned the long ray: "when" facts, "power", "to" (the step), and the
## words on the card. The light goes up once where he stands.


func first() -> Dictionary:
	return {"when": [], "power": "surya", "to": 2, "head": "SURYA", "title": "", "says": ""}


func tick(_dt: float) -> void:
	if on or not lv.story.holds(d.when):
		return
	finish()
	lv.gifts.grow(d.power, int(d.to))
	SliceGlory.dawn_burst(lv, lv.hero.position, 6.0)
	lv.audio.tone("bell", -4.0, 1.0)
	lv.hud.note(d.head, d.title, d.says, 7.0)


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		lv.gifts.grow(d.power, int(d.to))
