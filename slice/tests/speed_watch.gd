class_name SpeedWatch
extends Node
## Lists every picture in which one part of the level took too long in script (word "watch" with any robot).

var lv: SliceLevel
var most := 15.0 ## milliseconds
var said := 0


static func on(level: SliceLevel) -> SpeedWatch:
	var w := SpeedWatch.new()
	w.lv = level
	w.process_priority = 1000
	level.add_child(w)
	return w


func _process(_dt: float) -> void:
	for k in SlicePace.laps:
		if SlicePace.laps[k] > most * 1000.0:
			said += 1
			print("  SLOW %s %.0f ms at %.1f s, he is at %d,%d, talk %s" % [k, SlicePace.laps[k] / 1000.0, lv.elapsed, lv.hero.position.x, lv.hero.position.z, lv.story.talk.get("id", "-")])
