class_name SliceGiftStep
extends SliceTask
## The step "gift": the place of prayer where a god lends Angada his power.
## gives: a name from slice/gifts/gifts.json. The good deed that earns it is
## the step this one comes "after".

var _stone: Node3D
var _light: OmniLight3D


func first() -> Dictionary:
	return {"goal": "", "gives": "surya", "says": ""}


func build() -> void:
	super()
	var at := _at(d.area)
	_stone = SliceProps.make("altar")
	add_child(_stone)
	_stone.position = at
	_stone.rotation.y = PI / 4
	var c := SliceRealm.col(SliceGifts.book()[d.gives].col)
	var f := SliceFx.fire(0.22, false)
	f.position.y = 1.14
	_stone.add_child(f)
	_light = OmniLight3D.new()
	_light.light_color = c
	_light.light_energy = 1.5
	_light.omni_range = 6.0
	_light.position.y = 2.0
	_stone.add_child(_light)
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.75, 0.75), PI / 4, at.y - 0.3, at.y + 1.1)
	if d.goal == "":
		d.goal = "Pray to " + SliceGifts.book()[d.gives].god


var _sat := false ## he sits here now, his weapon put away


func goals() -> Array:
	return [] if done or waits() else [_at(d.area)]


func tick(dt: float) -> bool:
	if done:
		return false
	var h := lv.hero
	var at := _at(d.area)
	var far := (h.position - at).length()
	if _sat and not PolyStance.seated(h.skel) and _hold <= 0.0:
		_sat = false
		h._hands_free(false)
	_light.light_energy = 1.5 + 0.5 * sin(lv.elapsed * 2.0)
	if not entered and far < 9.0:
		_enter()
	if far < 2.6 and h.mover.grounded():
		if _held("Pray", at, dt, 2.4):
			PolyStance.sit(h.skel, 2.2)
			get_tree().create_timer(2.9).timeout.connect(func() -> void: h._hands_free(false))
			pray()
		elif _hold > 0.0: # seated before the stone, legs crossed
			PolyStance.sit(h.skel, 0.3)
			if not _sat:
				_sat = true
				h._hands_free(true)
	lv.hud.objective(d.goal)
	return not done


func pray() -> void:
	var g: Dictionary = SliceGifts.book()[d.gives]
	var c := SliceRealm.col(g.col)
	if d.says != "": # the god answers him, from the stone
		lv.hud.say(g.god, d.says, 7.0, _stone)
	else:
		lv.hud.say("Angada", g.pray, 5.0)
	SliceGifts.streak(lv, _at(d.area), _at(d.area) + Vector3(0, 30, 0), 1.5, Color(c, 0.42), 2.6)
	for i in 4:
		SliceFx.burst(lv, _at(d.area) + Vector3(0, 1.0 + i, 0), "gold", Vector3.UP, 1.6)
	lv.kick(0.3)
	d.done = SlicePlan.filled(d.done, {"kicker": "GIFT OF THE GODS", "title": g.name, "lore": g.does})
	_finish()
	lv.gifts.grant(d.gives)
