extends Node
## The whole journey in a row, through the real way the game takes from one level to the next: no level is played, each is
## called done after a few seconds. Checks that every one opens (light, Angada there, his buttons his or a scene running),
## that it ends, and that "Next" or the change to the next part opens the one that follows. tools/chain.sh runs it.
##   godot --headless --fixed-fps 60 -- --slice-chain chain passage loading from=<level id> count=12 --blocky old-world

static var id := "" ## the level that must open now
static var left := 999
static var fails := 0
static var seen := 0
var main: Node
var lv: SliceLevel
var _phase := "wait"
var _t := 0.0
var _real := 0
var _over := false


func _ready() -> void:
	main = get_parent()
	process_mode = Node.PROCESS_MODE_ALWAYS
	_real = Time.get_ticks_msec()
	if id != "":
		return
	id = SliceCampaign.first()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("from="):
			id = a.substr(5)
		if a.begins_with("count="):
			left = int(a.substr(6))
	await get_tree().create_timer(0.5).timeout
	main.begin_from("start", id)


func _say(ok: bool, what: String) -> void:
	fails += int(not ok)
	print("CHAIN %s %s: %s" % ["ok  " if ok else "FAIL", id, what])


func _process(dt: float) -> void:
	lv = main.level
	if lv == null:
		return
	_t += dt
	var h := lv.hero
	match _phase:
		"wait":
			if lv.mode == "play" and lv.plan.id == id:
				_go("in")
				lv.finished.connect(func(_s): _over = true)
			elif lv.mode == "play" and _t > 2.0:
				_say(false, "%s opened instead" % lv.plan.id)
				_stop()
			elif Time.get_ticks_msec() - _real > 240000:
				_say(false, "does not open")
				_stop()
		"in":
			if _t > 5.0:
				var dark: float = main.hud.fade.color.a
				var far := lv.cam.global_position.distance_to(h.global_position)
				_say(dark < 0.05 or lv.in_scene(), "the picture is open (%.2f)" % dark)
				_say(h.input_enabled or lv.in_scene() or not lv.story.talk.is_empty(), "he can be steered, or a scene runs")
				_say(h.position.is_finite() and h.position.y > -20.0 and (far < 90.0 or lv.in_scene()), "he stands there and is seen (at %s, picture %.0f m away)" % [h.position.round(), far])
				seen += 1
				_go("out")
				lv._level_done()
		"out":
			if _over:
				_go("page")
			elif _t > 400.0:
				_say(false, "never ends")
				_stop()
		"page":
			var next := SliceCampaign.after(id)
			left -= 1
			if next == "" and "last_words" in OS.get_cmdline_user_args(): # the end of the game: names, then the home screen
				_words()
				return
			if next == "" or left <= 0:
				if _t > 2.0:
					_say(main.menu.page == "finished" or SliceCampaign.goes_on(id) != "", "the last page stands")
					_stop()
				else:
					left += 1
				return
			if SliceCampaign.goes_on(id) == "":
				if _t < 1.5:
					left += 1
					return
				_say(main.menu.page == "finished", "its last page stands")
				var on := get_viewport().gui_get_focus_owner()
				_say(on != null, "a button waits for him")
				for down in [true, false]:
					var ev := InputEventAction.new()
					ev.action = "ui_accept"
					ev.pressed = down
					Input.parse_input_event(ev)
			print("CHAIN next after %s: %s, %d nodes, %d MB, %.0f s" % [id, next, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), OS.get_static_memory_usage() / 1048576, (Time.get_ticks_msec() - _real) / 1000.0])
			id = next
			_go("wait")
			_real = Time.get_ticks_msec()


## The names go up; with "last_words" they run to their end by themselves, with "last_words skip" he presses Enter.
func _words() -> void:
	var w := main.get_children().filter(func(c): return c is SliceLastWords)
	left = 1
	if w.is_empty() and _t > 3.0:
		_say(main.menu.page == "title" and w.is_empty(), "the names have gone and the home screen stands (%s, after %.0f s)" % [main.menu.page, _t])
		var on := get_viewport().gui_get_focus_owner()
		_say(on != null, "a button waits for him on it (%s)" % (on.name if on else "none"))
		_stop()
	elif _t > 120.0:
		_say(false, "the names never end")
		_stop()
	elif "skip" in OS.get_cmdline_user_args() and _t > 4.0 and _t < 5.0: # again and again, as an impatient hand does
		for down in [true, false]:
			var ev := InputEventAction.new()
			ev.action = "ui_accept"
			ev.pressed = down
			Input.parse_input_event(ev)


func _go(what: String) -> void:
	_phase = what
	_t = 0.0


func _stop() -> void:
	print("CHAIN DONE: %d levels opened, %d faults" % [seen, fails])
	_phase = "done"
	get_tree().quit(int(fails > 0))
