extends Node
## The word "fallonce" beside the strict robot (part=honest): he falls once in every fight, defend step, sub boss and boss, comes back at the lamp, and must still win. Finds steps that never begin again after a fall. tools/fall_once.sh
## FELL: where he fell. WON AGAIN: the step was done after it. NOTHING COMES: 45 s after the fall no foe is awake, no button is on the screen and the step is still open: a player is stuck or lost there.

const FIGHTS := ["fight", "line", "defend", "stand", "bout", "seized", "chase", "vanguard", "surge"]

var lv: SliceLevel
var fell := {} ## what -> time
var won := {}
var mute := {}
var _hot := {}
var _deaths := 0
var _t := 0.0
var _dull := 0.0
var _last := ""


static func on(level: SliceLevel) -> void:
	var s: Node = load("res://slice/tests/fall_once.gd").new()
	s.lv = level
	level.get_tree().root.add_child.call_deferred(s)


func _open(id: String) -> bool:
	if id == "boss":
		return lv.stage != "won"
	return lv.missions.any(func(m: SliceTask) -> bool: return m.id == id and not m.done)


func _process(dt: float) -> void:
	if not is_instance_valid(lv) or lv.mode != "play":
		return
	_t += dt
	var h := lv.hero
	for id in fell:
		if not won.has(id) and not _open(id):
			won[id] = true
			print("FALL %s | WON AGAIN %s, %d s after the fall" % [lv.plan.id, id, _t - fell[id]])
	if lv.in_scene() or not lv.story.talk.is_empty() or h.hp <= 0.0:
		return
	var near := lv.demons.filter(func(f: Variant) -> bool: return is_instance_valid(f) and not f.dead and f.visible and not f.unaware() and f.position.distance_to(h.position) < 16.0)
	var now := "boss" if lv.stage == "boss" else ""
	if now == "":
		for m in lv.missions:
			if not m.done and m.entered and m.d.type in FIGHTS:
				now = m.id
				break
	if h.deaths > _deaths: # he has fallen, by our hand or theirs
		_deaths = h.deaths
		if _last != "" and not fell.has(_last):
			fell[_last] = _t
			print("FALL %s | FELL in %s at %s" % [lv.plan.id, _last, h.position.snappedf(0.1)])
		_dull = 0.0
	if now != "" and not near.is_empty():
		_last = now
		_hot[now] = _hot.get(now, 0.0) + dt
		_dull = 0.0
		if _hot[now] > 5.0 and not fell.has(now):
			h.take_hit(99999.0, near[0].position)
	elif not near.is_empty() or lv.tip != "":
		_dull = 0.0
	else:
		_dull += dt
	if _dull > 45.0 and _last != "" and fell.has(_last) and not won.has(_last) and not mute.has(_last):
		mute[_last] = true
		print("FALL %s | NOTHING COMES after the fall in %s: he is at %s, task \"%s\"" % [lv.plan.id, _last, h.position.snappedf(0.1), lv.hud._task])
