extends SliceGiant
## Kumbhakarna on the plain (chapter 10, The Waking Giant). He wades through the host, friendly and tired, and nothing on the
## ground can stop him. Ropes and stones can (slice/extras/rope_stones.gd): he is climbed only while he kneels.
##   first   one leg bound to a stone: he goes down on his hand
##   second  both legs at the same time. He holds Sugriva; who bites his ear, and is free
##   third   one stone no longer holds him: he pulls a war tower down on himself
## In the file: stages may say "binds": 1, 2 or "tower"; "kneels": seconds he stays down.

var works: Node ## the ropes: slice/extras/rope_stones.gd
var bound := {} ## leg -> true
var _kneels := 0.0 ## seconds he stays down, counted while nobody climbs
var _due := false
var _king: SliceVanara
var _word := -1 ## which line of TALK comes next; -1 not begun
var _word_in := 0.0

## On his shoulder, in the third climb: who speaks, what, seconds.
const TALK := [
	["Angada", "You told him he's wrong! Why are you doing it then?", 3.6],
	["Kumbhakarna", "He's my brother.", 2.6],
	["Angada", "So is Vibhishana!", 3.4],
	["Kumbhakarna", "It's too late for me to think, little one. I'm only ever awake for a day.", 5.5]]


func bound_by(leg: String, tower: bool) -> void:
	bound[leg] = true
	if tower:
		return
	var n: Variant = needs()
	level.audio.play_at("roar", position, 0.0, 0.5)
	if n is String:
		return
	if bound.size() >= int(n):
		_due = true
	else:
		level.hud.toast("One leg is bound. Quick, the other one!")


## What it takes to bring him down now.
func needs() -> Variant:
	var n: Variant = plan.stages[mini(stage, plan.stages.size() - 1)].get("binds", 1)
	return n if n is String else int(n)


func wants_tower() -> bool:
	return needs() is String


func kneeling() -> bool:
	return _due or _kneels > 0.0 or state in ["ridden", "turn"]


## The tower has fallen across his shoulders.
func struck_down() -> void:
	_due = true
	flash(0.6)


func _every_frame(dt: float) -> void:
	if _due and not rider and not state in ["dormant", "emerge", "turn", "stunned", "held", "ridden"]:
		if state == "rest":
			_set_state("chase")
		_kneels = float(plan.get("kneels", 13.0)) * (1.6 if wants_tower() else 1.0) # the tower lies on him
		if hold_arm(_kneels):
			_due = false
			level.audio.play_at("slam", position, 6.0, 0.45)
			level.kick(1.0)
			_tell("kneel", "He is on his knees. Climb him!")
	super(dt)
	if _kneels > 0.0 and not rider:
		_kneels -= dt
		if _kneels <= 0.0 and state != "held":
			_up_again()
	if _king and is_instance_valid(_king):
		_carry_king()
	_talk(dt)


func _talk(dt: float) -> void:
	if _word < 0:
		if wants_tower() and rider and level.hero.mover.pos.y - position.y > tall() * 0.3:
			_word = 0
		return
	_word_in -= dt
	if _word < TALK.size() and _word_in <= 0.0 and not state in ["turn", "dead"]:
		var l: Array = TALK[_word]
		level.hud.say(l[0], l[1], l[2] - 0.2, self if l[0] == "Kumbhakarna" else null)
		_word_in = l[2]
		_word += 1


func _up_again() -> void:
	_kneels = 0.0
	bound.clear()
	if is_instance_valid(works):
		works.let_go()
	if state == "rest":
		_rise()


## Only on his knees; and who slips off may leap at him again as long as he kneels.
func _may_climb(h: SliceHero) -> bool:
	return _kneels > 0.0 and super(h)


func _tell(what: String, words: String) -> void:
	if what == "climb":
		words = "He leans on his hand, and his feet stand still. Now, with the rope!"
	super(what, words)


## With a leg bound he cannot walk over anybody.
func _can(m: Dictionary) -> bool:
	return super(m) and not (not bound.is_empty() and m.get("kind", "") == "trample")


func _on_chase(dt: float, to: Vector3, dist: float) -> void:
	if _kneels > 0.0: # Angada slipped off: he is still down
		_held = true
		_set_state("rest")
		return
	var was := speed
	if not bound.is_empty():
		speed = 0.0
	super(dt, to, dist)
	speed = was


func _turn_stage() -> void:
	_kneels = 0.0
	_due = false
	super()
	bound.clear()
	if is_instance_valid(works):
		works.let_go()
	if stage == 1:
		_take_king()
	elif _king:
		_king_bites()


func _to_his_knees() -> void:
	_word = TALK.size() # what is not said by now stays unsaid
	_kneels = 0.0
	if is_instance_valid(_king):
		_king.queue_free()
	super()


# ------------------------------------------------------------------ Sugriva under his arm
func _take_king() -> void:
	_king = SliceVanara.new()
	_king.set_meta("who", "sugriva")
	level.add_child(_king)
	_king.setup("king")
	level.audio.play_at("hurt", position, 0.0, 0.8)
	level.hud.say("Kumbhakarna", "You're the king? You're very light.", 4.0)
	_carry_king()


func _carry_king() -> void:
	if _king.leaping() or not _king.has_meta("held") and _king.has_meta("free"):
		return
	_king.set_meta("held", true)
	var hand := _joint("DEF-hand.L")
	var arm := (hand - _joint("DEF-forearm.L")).normalized()
	_king.global_position = hand + arm * 0.35 - Vector3(0, 0.9, 0)
	_king.rotation.y = facing + 0.6
	_king.play_clip("Wounded", 0.2)


func _king_bites() -> void:
	_king.remove_meta("held")
	_king.set_meta("free", true)
	SliceFx.burst(level, _joint("DEF-head"), "ichor", Vector3.UP, 1.4)
	level.audio.play_at("roar", position, 4.0, 0.7)
	level.hud.toast("Sugriva has bitten through his ear, and is free!")
	var away := position - forward().rotated(Vector3.UP, 0.7) * (tall() * 1.6)
	away = level.world.in_ring(away, 2.0)
	away.y = level.height_at(away.x, away.z)
	var k := _king
	k.leap(away, 0.0, 1.3, func() -> void:
		if is_instance_valid(k):
			get_tree().create_timer(5.0, false).timeout.connect(k.queue_free))
	_king = null


func _exit_tree() -> void:
	super()
	if is_instance_valid(_king):
		_king.queue_free()
