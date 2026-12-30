class_name SpeedWatch
extends Node
## Lists every picture in which the script took too long (word "watch" with any robot): which
## part of the level, or "all" when it was something outside of the level's own turn.

var lv: SliceLevel
var most := 15.0 ## milliseconds
var said := 0
var _t := 0


static func on(level: SliceLevel) -> SpeedWatch:
	var w := SpeedWatch.new()
	w.lv = level
	w.process_priority = 1000
	level.add_child(w)
	return w


func _process(_dt: float) -> void:
	var parts := 0
	for k in SlicePace.laps:
		parts += SlicePace.laps[k]
		if SlicePace.laps[k] > most * 1000.0:
			_say(k, SlicePace.laps[k])
	SlicePace.laps.clear() # a picture in which the level stood still counts nothing twice
	var now := Time.get_ticks_usec()
	if _t > 0 and now - _t - parts > most * 2000.0:
		_say("outside", now - _t - parts)
	_t = now


func _say(what: String, us: int) -> void:
	said += 1
	print("  SLOW %s %.0f ms at %.1f s, he is at %d,%d, talk %s" % [what, us / 1000.0, lv.elapsed, lv.hero.position.x, lv.hero.position.z, lv.story.talk.get("id", "-")])
