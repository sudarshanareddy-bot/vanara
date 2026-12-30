class_name SliceLeafStalker
extends SliceArts
## Indrajit under the great banyan, whom nobody sees: he walks, and the fallen leaves move under his feet (extras/great_banyan.gd).
## Kind of move "leaves": he goes round Angada, "walk" seconds, then stands and aims ("shots" times). Whoever strikes where the
## leaves move finds him. An arrow that a raised stone stops stays in it and points back: he stands still for "fooled" seconds.
## With every stage ("near": metres from the trunk) he keeps closer to the tree. Of his false images only he himself treads leaves.
## Beaten he does not kneel: he goes into hiding for good, and only the trunk can show him.

const TREAD := 0.46 ## seconds between two steps

var tree: SliceExtra
var _phase := ""
var _p_t := 0.0
var _round := 1.0
var _tread_t := 0.0
var _side_ := 1.0
var _held := 0.0 ## how long he has not got on
var _in_hiding := false
var _shown := false


func lives_among(x: SliceExtra) -> void:
	tree = x


func _once(key: String, words: String) -> void: # what is said of other smoky ones does not fit him
	super(key, {"smoke": "Your blows go through him. Watch the leaves, and strike where he walks", "gust": "He is torn out of hiding. Strike!"}.get(key, words))


func has_gone() -> bool:
	return _in_hiding and not _shown


func _tread_leaves(dt: float, every := TREAD) -> void:
	_tread_t -= dt
	if _tread_t > 0.0:
		return
	_tread_t = every
	_side_ = -_side_
	var at := position + forward().cross(Vector3.UP) * 0.22 * _side_
	at.y = level.height_at(at.x, at.z)
	if tree:
		tree.stir(at)
	else:
		SliceFx.burst(level, at, "leaves", Vector3.UP, 0.5)


# ------------------------------------------------------------------ the walk
func _go_leaves() -> void:
	_go_unseen()
	_turn_way("walk")
	_round = -1.0 if randf() < 0.5 else 1.0


func _turn_way(p: String) -> void:
	_phase = p
	_p_t = 0.0


func _on_unseen(dt: float, to: Vector3, dist: float) -> void:
	if _in_hiding:
		return
	if move.get("kind", "") != "leaves":
		return super(dt, to, dist)
	_p_t += dt
	match _phase:
		"walk":
			var out := to.normalized() if to.length() > 0.1 else Vector3.FORWARD
			var go := (out.cross(Vector3.UP) * _round + out * clampf((dist - float(move.get("round", 5.5))) * 0.5, -0.8, 0.9)).normalized()
			var next := position + go * float(move.get("pace", 3.1)) * dt
			var home := tree.position if tree else arena.centre
			var keep: float = plan.stages[stage].get("near", 99.0)
			var off := (next - home) * Vector3(1, 0, 1)
			if off.length() > keep:
				next -= off.normalized() * minf(off.length() - keep, 4.0 * dt)
			var c := (next - arena.centre) * Vector3(1, 0, 1)
			if c.length() > arena.ring_r - 1.6:
				next = arena.centre + c.normalized() * (arena.ring_r - 1.6)
				_round = -_round if randf() < dt * 2.0 else _round
			var free: Vector3 = level.world.collide(Vector3(next.x, position.y, next.z), radius).p
			var went := (free - position).slide(Vector3.UP).dot(go) / maxf(float(move.get("pace", 3.1)) * dt, 0.001)
			_held = _held + dt if went < 0.4 else 0.0
			if _held > 0.25: # a root stands in his way: the other way round
				_held = 0.0
				_round = -_round
			position = Vector3(free.x, level.world.height(free.x, free.z), free.z)
			facing = atan2(go.x, go.z)
			_tread_leaves(dt)
			if _p_t > float(move.get("walk", 3.6)):
				_turn_way("aim")
				st_t = 0.7
				wind = move.wind / quick
				facing = atan2(to.x, to.z)
				if tree:
					tree.stir(position, 1.6)
		"aim":
			if marks.is_empty():
				_mark("lane", position, facing, {"far": 26.0, "wide": 1.3})
				level.audio.play_at("growl%d" % (randi() % 2), position, 0.0, 1.2)
			var k := clampf(_p_t / wind, 0, 1)
			if k < 0.8:
				facing = lerp_angle(facing, atan2(to.x, to.z), 0.12)
				marks[0].turn(position, facing)
			marks[0].fill(k)
			if k >= 1.0:
				_clear_marks()
				_looses_one(to)
		"fooled":
			_tread_leaves(dt, 0.8) # he shifts his weight
			if _p_t > float(move.get("fooled", 2.6)):
				_on_again()


func _looses_one(to: Vector3) -> void:
	var from := position + Vector3(0, tall() * 0.6, 0) + forward() * 0.8
	var h: SliceHero = level.hero
	level.loose_arrow(from, Vector3(from.x, h.position.y + 0.95, from.z) + forward() * maxf(to.length(), 4.0), move.dmg)
	level.audio.play_at("swing1", position, 2.0, 1.2)
	_shots -= 1
	var wall: Dictionary = level.gifts.stone_between(from, h.position + Vector3(0, 1.0, 0)) if level.gifts.has_method("stone_between") else {}
	if wall.is_empty():
		return _on_again()
	_turn_way("fooled")
	_tread_t = 0.3
	_once("points", "The arrow sticks in the stone and points back at him")
	var back := from - h.position
	var c := Vector3(wall.box.c.x, h.position.y, wall.box.c.y)
	var line := (position - c) * Vector3(1, 0, 1)
	for i in 14: # from the stone to his feet
		SliceBits.of(level).throw("glow", 3, c + line * (i + 1) / 14.0 + Vector3(0, minf(back.y, 0.4), 0), {"spread": 20.0, "speed": [0.1, 0.4], "fall": -0.4, "delay": i * 0.05, "life": [1.2, 1.8], "size": [0.05, 0.10], "colours": [Color(2.6, 2.1, 1.0)]})


func _on_again() -> void:
	if _shots <= 0:
		_show_himself()
		_over(0.8)
	else:
		_turn_way("walk")


func _on_among(dt: float, to: Vector3, dist: float) -> void:
	if dist > 3.0:
		_tread_leaves(dt, 0.36)
	super(dt, to, dist)


# ------------------------------------------------------------------ the end
func _to_his_knees() -> void:
	hp = 1.0
	_end_copies()
	for t in _things:
		t.node.queue_free()
	_things.clear()
	_clear_rings()
	_clear_marks()
	_end_stars()
	guard = {}
	_show_shell(false)
	level.gifts.silent = false
	stop_action()
	_puff(2.4)
	hidden = true
	_in_hiding = true
	_set_state("unseen")
	knelt.emit()
	for d in level.demons.duplicate():
		if is_instance_valid(d) and d != self and d.group == group and not d.dead:
			d.die(Vector3.UP)
	level.hud.boss_bar("", -1.0, false)
	level.audio.play_at("roar", position, -4.0, 1.3)
	level.hud.say("Lakshmana", "Where is he?", 4.0)


func take_hit(amount: float, from: Vector3, power := 1.0, effect := "", wear := 5.0) -> void:
	if not _in_hiding:
		super(amount, from, power, effect, wear)


func seen(secs := 3.4) -> void:
	if not _in_hiding:
		super(secs)


## The tree has let its leaves go: what follows is Lakshmana's (the level's epilogue).
func is_shown() -> void:
	_shown = true
	died.emit(self)
	dead = true
	visible = false
	_set_state("dead")
