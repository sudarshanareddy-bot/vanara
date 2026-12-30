extends SliceExtra
## One thing that only the player can do, at a moment the story waits for: "when": facts, "tip": what the button says,
## "key": the button, "near": metres. "does": "bolt" (Indra strikes the raised mace, without a sound), "sit" or "".

var _t := -1.0


func first() -> Dictionary:
	return {"when": [], "tip": "", "key": "s_interact", "near": 3.0, "does": "", "gives": "", "up": 0.0}


func ready_now() -> bool:
	return not on and _t < 0.0 and lv.story.holds(d.when) and lv.story.talk.is_empty()


func tick(dt: float) -> void:
	if on:
		return
	var h := lv.hero
	if _t >= 0.0:
		_t += dt
		h.reined = 0.0
		if d.does == "bolt" and _t > 1.0 and lv.gifts is SlicePowers:
			var b: SliceCaughtBolt = lv.gifts.bolt_held
			if b.glows <= 0.0:
				b.glows = 9999.0
				var top := h.arsenal.hot_end() + Vector3(0, 0.3, 0)
				SliceGlory.bolt(lv, top, SliceRealm.col(SliceGifts.book()["indra"].col))
				SliceBits.of(lv).star(top, 5.0, Color(2.2, 2.8, 3.6), 0.4)
		if _t > (3.4 if d.does == "bolt" else 1.2):
			if d.does == "bolt": # the thunder comes much later, and it is gentle
				lv.audio.play("slam", -8.0, 0.4)
			if d.gives != "":
				lv.gifts.grant(d.gives)
			finish()
		return
	if not ready_now() or Vector2(h.position.x - position.x, h.position.z - position.z).length() > d.near or not h.mover.grounded():
		return
	lv.tip = "[%s]  %s" % [d.key, d.tip]
	if Input.is_action_just_pressed(d.key):
		_t = 0.0
		if d.does == "bolt":
			h.play_action("Spell_Simple_Shoot", 0.45, 0.2)
		elif d.does == "sit":
			if lv.gifts is SlicePowers:
				lv.gifts.bolt_held.glows = 0.0
			lv.audio.play("step", -4.0, 0.7)


func sign_at() -> Vector3:
	return position + Vector3(0, 2.4 + float(d.up), 0)
