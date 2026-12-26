extends "res://slice/tests/soak_tests.gd"
## A careless person with a pad: goes up to everybody, breaks talks off, opens
## the satchel in the middle of a jump, presses two buttons at once, asks for a
## gift with a foe on his back. Real pad presses, as the game gets them from a hand.
##   godot --headless --fixed-fps 60 -- --blocky old-world --slice-tests part=careless level=<id> [secs=120] [seed=1]
## What counts as broken: a screen that will not close, hands that stay tied,
## a camera that stays elsewhere, time that stays slow, and all that soak_tests looks for.

const PADS := [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_BACK, JOY_BUTTON_START, JOY_BUTTON_LEFT_STICK, JOY_BUTTON_RIGHT_STICK, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]
var _down := {} ## button -> frames it is still held
var _log: Array = []


func _button(b: int, down: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = b as JoyButton
	e.pressed = down
	e.pressure = 1.0 if down else 0.0
	Input.parse_input_event(e)


func _lever(v: float) -> void:
	var m := InputEventJoypadMotion.new()
	m.axis = JOY_AXIS_TRIGGER_RIGHT if _rng.randf() < 0.6 else JOY_AXIS_TRIGGER_LEFT
	m.axis_value = v
	Input.parse_input_event(m)


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	h.max_hp = 99999.0
	h.hp = 99999.0
	lv.using_pad = true
	var secs := 120.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("secs="):
			secs = float(a.substr(5))
		elif a.begins_with("seed="):
			_rng.seed = int(a.substr(5))
	seed(_rng.seed)
	var tree := t.get_tree()
	var goal := h.position
	var goal_t := 0.0
	var next := 0.5
	var shut := 0.0 ## seconds a screen has been up
	var tied := 0.0 ## seconds his hands have been tied without a reason
	var slow := 0.0
	var talks := 0
	var broken := 0
	var talking := false
	var screens := {}
	for f in int(secs * 60.0):
		if not is_instance_valid(lv) or lv.stage in ["won", "lost"]:
			break
		for b in _down.keys():
			_down[b] -= 1
			if _down[b] <= 0:
				_down.erase(b)
				_button(b, false)
		var main: Node = lv.get_parent()
		var up: bool = tree.paused
		next -= 1.0 / 60.0
		if next <= 0.0:
			next = _rng.randf_range(0.08, 0.9)
			if up:
				# in a screen he wanders about and leaves it by B or the button that opened it
				var some := [JOY_BUTTON_B, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_X, JOY_BUTTON_Y]
				_poke(JOY_BUTTON_B if shut > 3.0 else some[_rng.randi() % some.size()], 6)
			else:
				var b: int = PADS[_rng.randi() % PADS.size()]
				if _rng.randf() < 0.4 and not lv.story._talk_here().is_empty():
					b = JOY_BUTTON_Y
				if b == JOY_BUTTON_START and _rng.randf() < 0.6:
					b = JOY_BUTTON_A
				_poke(b, _rng.randi_range(2, 40))
				if _rng.randf() < 0.3:
					_poke(PADS[_rng.randi() % PADS.size()], _rng.randi_range(2, 20))
				if _rng.randf() < 0.3:
					_lever(1.0)
				elif _rng.randf() < 0.5:
					_lever(0.0)
		if up:
			_was.clear() # what moved while a screen opened or closed was not watched
			_stop()
			shut += 1.0 / 60.0
			screens[str(main.menu.get("page")) if main.get("menu") else "?"] = true
			if shut > 14.0:
				_fault("a screen will not close", "pressed: %s" % [_log.slice(-8)])
				shut = 0.0
				if main.get("paused"):
					main.toggle_pause()
			await tree.process_frame
			continue
		shut = 0.0
		if f % 900 == 300 and not talking and lv.mode == "play": # now and then he turns up beside somebody
			var near := []
			for who in lv.story._cast:
				var fig: Node3D = lv.story.fig_of(who)
				if fig and fig.visible:
					near.append(fig)
			if not near.is_empty():
				lv.stand_at((near[_rng.randi() % near.size()] as Node3D).position + Vector3(1.4, 0.3, 0.6))
				_was.clear()
		goal_t -= 1.0 / 60.0
		if goal_t <= 0.0 or _flat(goal, h.position) < 1.2:
			goal = _somewhere()
			goal_t = _rng.randf_range(3.0, 10.0)
		_steer(h.position + ((goal - h.position) * Vector3(1, 0, 1)).normalized() * 5.0)
		await t._frames(1)
		if not is_instance_valid(lv) or tree.paused:
			_was.clear()
			continue
		if talking != not lv.story.talk.is_empty():
			talking = not talking
			talks += 1 if talking else 0
			if talking and _rng.randf() < 0.5: # half of them he breaks off
				_poke(JOY_BUTTON_START, 5)
				broken += 1
		_look(1.0 / 60.0)
		var free: bool = lv.mode == "play" and not talking and not lv.hud._in_scene and h.takedown.is_empty() and not h.dead
		tied = tied + 1.0 / 60.0 if free and not h.input_enabled else 0.0
		if tied > 5.0:
			_fault("his hands stay tied", "%s, %s, pressed %s" % [h.mover.state, lv.stage, _log.slice(-8)])
			tied = 0.0
			h.input_enabled = true
		slow = slow + 1.0 / 60.0 if Engine.time_scale < 0.7 and free else 0.0
		if slow > 4.0:
			_fault("time stays slow", "%.2f, pressed %s" % [Engine.time_scale, _log.slice(-8)])
			slow = 0.0
	_stop()
	for b in _down:
		_button(b, false)
	for f in _seen:
		print("  FAULT %dx %s: %s" % [_seen[f][0], f, _seen[f][1]])
	print("  %d talks, %d of them broken off" % [talks, broken])
	t._check(_seen.is_empty(), "nothing breaks in careless hands")


func _poke(b: int, frames: int) -> void:
	if _down.has(b):
		return
	_down[b] = frames
	_log.append(b)
	_button(b, true)


## Rather to people and foes than to walls.
func _somewhere() -> Vector3:
	var out := []
	for who in lv.story._cast:
		var f: Node3D = lv.story.fig_of(who)
		if f:
			out.append(f.position)
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead:
			out.append(d.position)
	out.sort_custom(func(a: Vector3, b: Vector3) -> bool: return _flat(a, h.position) < _flat(b, h.position))
	var some := _places()
	if out.is_empty() or _rng.randf() < 0.35:
		return some[_rng.randi() % some.size()]
	return out[_rng.randi() % mini(out.size(), 6)]
