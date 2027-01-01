extends RefCounted
## What the screen asks for: one step at a time, in order, and never a crowd.
##   godot --headless --fixed-fps 60 -- --slice-tests part=goals

var t: Node
var lv: SliceLevel


func _ids() -> Array:
	return lv.objectives.list.map(func(o): return o.id)


func _marks() -> int:
	return lv.objectives.list.filter(func(o): return o.on).size()


func _stand(x: float, z: float) -> void:
	lv.stand_at(Vector3(x, 0, z))
	await t._frames(3)


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	await t.main._begin("start")
	lv.hero.input_enabled = false
	for d in lv.demons: # they may not come for him while he is moved about
		d.set_process(false)
	await _stand(0, -4)
	var o := lv.objectives
	t._check(_ids() == ["said:meet"], "first: talk to Chapala, and nothing else %s" % [_ids()])
	await _signs(t)
	var names := []
	for c in SliceChapters.ALL:
		names.append_array(c.levels.map(func(l): return l.name))
	t._check(names.size() == 35 and SliceChapters.ALL.size() == 11, "35 levels in 11 chapters (%d in %d)" % [names.size(), SliceChapters.ALL.size()])
	t._check(names.all(func(n): return names.count(n) == 1), "and no name comes twice")
	t._check(o.list[0].kind == "talk" and o.list[0].at.size() == 1, "one green mark")
	lv.story.said.append("meet")
	await t._frames(3)
	t._check(_ids() == ["camp:a1"] and o.list[0].goal == "Defeat the rakshasas on the road", "then the first camp %s" % [_ids()])
	await _clear("a1")
	t._check(_ids()[0] == "lamp:shrine", "then the old shrine %s" % [_ids()])
	lv.light_shrine()
	await t._frames(3)
	await _stand(8, 40)
	t._check(_ids()[0] == "done:watchers" and _ids().size() <= 2, "then the captive scouts, as he promised %s" % [_ids()])
	lv.story.said.append("shrine")
	await t._frames(3)
	t._check(_ids() == ["done:watchers"], "and nothing beside them %s" % [_ids()])
	t._check(o.list[0].kind == "quiet" and not o.list[0].at.is_empty(), "which can be found from afar")
	await _stand(-41.5, 48.5)
	await _stand(-43.5, 50)
	t._check(_ids()[0] == "done:watchers" and _marks() == 1, "inside it, only its own marks %s %d" % [_ids(), _marks()])
	t._check("Unseen" in o.list[0].state or "Seen" in o.list[0].state, "and it says how it goes (%s)" % o.list[0].state)
	await _stand(2, 77)
	t._check(_ids() == ["done:watchers", "camp:a2"] and o.list[0].look == "goal" and o.list[1].look == "side", "in the second camp the main goal keeps its place, the camp stands small under it %s" % [_ids()])
	await _clear("a2")
	await _stand(2, 96)
	t._check("lamp:smoke" in _ids(), "then the lamp at the gate %s" % [_ids()])
	lv.progress.lamp("smoke").kindle(true)
	await t._frames(3)
	t._check("stage:won" in _ids(), "then Vikata %s" % [_ids()])
	t._check(lv.objectives.list.all(func(x): return SliceObjectives.KINDS.has(x.kind)), "every kind has a colour")
	var c: SliceChart = t.main.hud.chart
	t._check(c.land != null and c.land.get_width() > 60, "the map is drawn")
	lv.snap_camera()
	await t._frames(3)
	var hp := lv.hero.position
	for way in [Vector3(4, 0, 0), Vector3(0, 0, 4), Vector3(-3, 0, 2)]: # the map must turn as the camera does
		var seen := lv.cam.unproject_position(hp + way) - lv.cam.unproject_position(hp)
		t._check(absf(seen.angle_to(SliceChart.turn(way.x, way.z))) < 0.6, "the map points the way the screen does (%s)" % way)


## The sign of an objective floats over the top of what it means, never in the ground.
func _signs(tests: Node) -> void:
	t = tests
	var tops := SliceTops.new(lv)
	var who: Node3D = lv.story.fig_of("chapala")
	if who:
		t._check(tops.top(who.position) > who.position.y + 1.3, "the sign is over her head (%.1f m)" % (tops.top(who.position) - who.position.y))
	var lamp: Node3D = lv.lamps[0]
	t._check(tops.top(lamp.position) > lamp.position.y + 0.8, "over the top of the lamp (%.1f m)" % (tops.top(lamp.position) - lamp.position.y))
	var d := lv._spawn("grunt", Vector3(1, 0, 2), "film", false)
	await t._frames(3)
	var was := tops.over(d.position, "x", 0.016)
	d.position += Vector3(0.4, 0, 0.3)
	var now := tops.over(d.position, "x", 0.016)
	t._check(was.y > d.position.y + 1.3 and Vector2(now.x - d.position.x, now.z - d.position.z).length() < 0.01, "over a rakshasa's head, and it goes with him")
	lv.demons.erase(d)
	d.queue_free()
	var open := Vector3(0, lv.height_at(0, -4), -4)
	t._check(tops.top(open) >= open.y + 2.0, "over an open place it hangs above a man's height")


func _clear(g: String) -> void:
	for wave in 2: # a camp may have a second line
		for d in lv.demons.duplicate():
			if d.group == g:
				lv.demons.erase(d)
				d.queue_free()
		await t._frames(3)
