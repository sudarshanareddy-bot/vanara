class_name SliceTideWarden
extends SliceArts
## The Warden of the Shore (The Far Shore). First he stands behind his shield: blows glance off, a parried thrust or the sea opens him.
## Halfway he throws spear and shield away, takes two swords, and the tide comes in round them both.
##   swell   he calls a great wave up the beach: leap over its crest. Whoever sends his own wave against it turns it on the Warden
##   a stage with "tide": metres the sea rises, "secs"

var _sea := {} ## {t, z, node, turned, hit}
var _low := INF ## the still water, as it was
var _rise := 0.0
var _rise_to := 0.0
var _rate := 0.1


func prepare(p: Dictionary, a: SliceArena, from_stage := 0) -> void:
	super(p, a, from_stage)
	_low = SliceCountry.WATER
	_tide_of(from_stage, true)


func _tide_of(n: int, at_once := false) -> void:
	_rise_to = float(plan.stages[n].get("tide", 0.0))
	_rate = maxf(_rise_to, 0.2) / float(plan.stages[n].get("secs", 9.0))
	if at_once:
		_rise = _rise_to


func _turn_stage() -> void:
	super()
	_end_swell()
	_tide_of(stage)


func _every_frame(dt: float) -> void:
	super(dt)
	_rise = move_toward(_rise, _rise_to, _rate * dt)
	if level.gifts._tide.is_empty(): # his own wave moves the same water
		_level(_low + _rise)
	if not _sea.is_empty():
		_run(dt)


func _level(y: float) -> void:
	SliceCountry.WATER = y
	if level.sea:
		level.sea.position.y = y


func _gift_at(what: String, from: Vector3, dir: Vector3, reach: float) -> void:
	super(what, from, dir, reach)
	if what == "ocean" and not _sea.is_empty() and not _sea.turned:
		_sea.turned = true
		level.hud.toast("The sea listens to you, not to him!")


func _go_swell() -> void:
	wind = move.wind / quick
	_glint = false
	move_name = "swell"
	_set_state("swell")
	_attack_clip("Boss_Roar")
	level.audio.play_at("roar", position, -2.0, 1.1)
	_once("swell", "He calls the sea! Leap over the crest when it reaches you")
	var from: float = float(plan.get("shore", 108.0)) - 6.0
	_sea = {"t": 0.0, "z": from, "from": from, "node": null, "turned": false, "hit": false, "me": false}


func _on_swell(dt: float, to: Vector3, _dist: float) -> void:
	turn_towards(to, dt, 3.0)
	if _sea.is_empty() and st_t > wind:
		if move.get("open", 0.0) > 0.0:
			open_up(move.open, "spent")
		else:
			_over(0.4)


func _run(dt: float) -> void:
	_sea.t += dt
	if _sea.t < wind:
		return
	if _sea.node == null:
		_sea.node = SliceGlory.roller(level, arena.ring_r * 1.9)
		level.audio.play_at("slam", Vector3(position.x, position.y, _sea.from), 0.0, 0.5)
	var was: float = _sea.z
	_sea.z += float(move.get("pace", 9.5)) * dt
	var far: float = arena.centre.z + arena.ring_r
	var y := maxf(level.height_at(arena.centre.x, _sea.z), SliceCountry.WATER)
	_sea.node.global_position = Vector3(arena.centre.x, y - 0.15, _sea.z)
	SliceGodFx.sea_level(_sea.node, clampf((far - _sea.z) / 5.0, 0.0, 1.0), _sea.t - wind + 0.25)
	var h: SliceHero = level.hero
	if not _sea.hit and h.position.z >= was - 0.4 and h.position.z < _sea.z + 0.4:
		_sea.hit = true
		if h.position.y - y < 0.75 and not _sea.turned:
			_hit_hero(move.dmg, h.position - Vector3.BACK, 8.0, Vector3.BACK)
	if _sea.turned and not _sea.me and position.z < _sea.z:
		_sea.me = true
		_end_swell()
		break_guard()
		open_up(4.0, "sea")
		return
	if _sea.z > far:
		_end_swell()


func _end_swell() -> void:
	if not _sea.is_empty() and is_instance_valid(_sea.node):
		_sea.node.queue_free()
	_sea = {}


func turned_aside(clean: bool, from: Vector3) -> void:
	super(clean, from)
	if clean and not guard.is_empty() and broken <= 0.0: # a thrust turned aside in the last moment tears the shield open
		_n += 1
		if _n >= int(guard.get("parries", 2)):
			_n = 0
			break_guard()


func _clean() -> void:
	super()
	_end_swell()
	if _low < INF:
		_level(_low)
