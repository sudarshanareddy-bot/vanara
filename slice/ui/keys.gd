class_name SliceKeys
extends RefCounted
## Every button of the game: what it does, what it is bound to and how it is
## shown. Words on screen name an action in brackets, "[s_jump] Jump", and
## SliceUi draws the key, mouse button or pad button that does it right now.
##
## A binding is a short word: k:69 a key, m:1 a mouse button, b:0 a pad button,
## a:5+ a pad axis pushed one way.

## [action, name, keyboard and mouse, pad, may the player change it?]
const ACTIONS := [
	["s_up", "Move up", "k:87", "a:1-", true],
	["s_down", "Move down", "k:83", "a:1+", true],
	["s_left", "Move left", "k:65", "a:0-", true],
	["s_right", "Move right", "k:68", "a:0+", true],
	["s_jump", "Jump", "k:32", "b:0", true],
	["s_dodge", "Dodge, or let go", "k:4194325", "b:1", true],
	["s_attack", "Light attack", "m:1", "b:10", true],
	["s_heavy", "Heavy attack", "m:2", "a:5+", true],
	["s_parry", "Parry, or hold to block", "k:90", "b:9", true],
	["s_interact", "Interact, finish, take down", "k:69", "b:3", true],
	["s_hang", "Hang by the tail, or lock on to an enemy", "k:67", "a:4+", true],
	["s_power", "Bhakti Wave", "k:81", "b:11", true],
	["s_shield", "Rama Nama shield", "k:82", "b:13", true],
	["s_ally", "Call companions", "k:71", "b:12", true],
	["s_gift", "Use the god's gift", "k:88", "b:14", true],
	["s_heal", "Medicine", "k:70", "b:2", true],
	["s_crouch", "Crouch", "k:4194326", "b:7", true],
	["s_call", "Koel call", "k:86", "b:12", true],
	["s_wheel", "Next weapon, or the wheel", "k:4194306", "b:9", true],
	["s_weapon1", "Gada", "k:49", "", true],
	["s_weapon2", "Spear", "k:50", "", true],
	["s_weapon3", "Sling", "k:51", "", true],
	["s_weapon4", "Fourth weapon", "k:52", "", true],
	["s_weapon5", "Fifth weapon", "k:53", "", true],
	["s_weapon6", "Sixth weapon", "k:54", "", true],
	["s_bag", "Satchel", "k:66", "b:8", true],
	["s_trap", "Set a trap", "k:84", "b:13", true],
	["s_next", "Next weapon", "m:5", "", false],
	["s_prev", "Previous weapon", "m:4", "", false],
	["s_map", "Map", "k:77", "b:4", true],
	["s_moves", "List of moves", "k:72", "", true],
	["s_pause", "Pause", "k:4194305", "b:6", false],
	["s_aim_left", "", "", "a:2-", false],
	["s_aim_right", "", "", "a:2+", false],
	["s_aim_up", "", "", "a:3-", false],
	["s_aim_down", "", "", "a:3+", false],
]
## A pad has fewer buttons than he has moves. These two work only while he
## crouches, and there they take the place of the move that shares their button.
const LOW := {"s_call": "s_ally", "s_trap": "s_shield"}
const ALWAYS := {"s_up": KEY_UP, "s_down": KEY_DOWN, "s_left": KEY_LEFT, "s_right": KEY_RIGHT} ## the arrow keys always move him too

static var pad := false ## is he played with a gamepad just now?
static var style := "xbox" ## xbox or ps: how the pad's buttons look
static var low := false ## is he crouching? (set by the hero)
static var idle := {} ## a crouched move there is nothing to do with just now: its button keeps the standing one
static var dead_zone := 0.2 ## how far a stick must lean before it counts
static var vibrates := true
static var custom := {} ## "s_jump/kb" -> binding, only what the player changed


static func standard(action: String, on_pad: bool) -> String:
	for a in ACTIONS:
		if a[0] == action:
			return a[3] if on_pad else a[2]
	return ""


static func title(action: String) -> String:
	for a in ACTIONS:
		if a[0] == action:
			return a[1]
	return ""


static func bound(action: String, on_pad: bool) -> String:
	return custom.get(action + ("/pad" if on_pad else "/kb"), standard(action, on_pad))


static func setup() -> void:
	for a in ACTIONS:
		if InputMap.has_action(a[0]):
			InputMap.erase_action(a[0])
		InputMap.add_action(a[0], 0.2 if not a[0].begins_with("s_aim") and not a[0] in ["s_up", "s_down", "s_left", "s_right"] else dead_zone)
		for on_pad in [false, true]:
			var e := to_event(bound(a[0], on_pad))
			if e:
				InputMap.action_add_event(a[0], e)
		if ALWAYS.has(a[0]):
			InputMap.action_add_event(a[0], to_event("k:%d" % ALWAYS[a[0]]))
	if not custom.has("s_parry/kb"): # the thumb button of a mouse that has one
		InputMap.action_add_event("s_parry", to_event("m:8"))
	# Godot's own menus know the D-pad but not A and B
	for q in [["ui_accept", "b:0"], ["ui_cancel", "b:1"]]:
		var e := to_event(q[1])
		if not InputMap.action_has_event(q[0], e):
			InputMap.action_add_event(q[0], e)


static func to_event(code: String) -> InputEvent:
	if code == "":
		return null
	var what := code.substr(2)
	match code[0]:
		"k":
			var e := InputEventKey.new()
			e.physical_keycode = int(what) as Key
			return e
		"m":
			var e := InputEventMouseButton.new()
			e.button_index = int(what) as MouseButton
			return e
		"b":
			var e := InputEventJoypadButton.new()
			e.device = -1 # any gamepad
			e.button_index = int(what) as JoyButton
			return e
		"a":
			var e := InputEventJoypadMotion.new()
			e.device = -1
			e.axis = int(what.left(-1)) as JoyAxis
			e.axis_value = 1.0 if what.ends_with("+") else -1.0
			return e
	return null


## The binding an input stands for, or "" when it cannot be one.
static func from_event(ev: InputEvent, on_pad: bool) -> String:
	if on_pad:
		if ev is InputEventJoypadButton and ev.pressed:
			return "b:%d" % ev.button_index
		if ev is InputEventJoypadMotion and absf(ev.axis_value) > 0.6:
			return "a:%d%s" % [ev.axis, "+" if ev.axis_value > 0.0 else "-"]
		return ""
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var k: int = ev.physical_keycode if ev.physical_keycode != 0 else ev.keycode
		return "k:%d" % k if k != 0 else ""
	if ev is InputEventMouseButton and ev.pressed and not ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]:
		return "m:%d" % ev.button_index
	return ""


## Gives an action a new button. If another action had it, the two change
## places, so that nothing is ever left without a button.
## Returns the action that had to move, or "" if none did, or "no" if that
## button is spoken for.
static func rebind(action: String, code: String, on_pad: bool) -> String:
	var tail := "/pad" if on_pad else "/kb"
	var old := bound(action, on_pad)
	if code == old:
		return ""
	if code.begins_with("k:") and int(code.substr(2)) in ALWAYS.values():
		return "no"
	var moved := ""
	for a in ACTIONS:
		if on_pad and (LOW.get(action, "") == a[0] or LOW.get(a[0], "") == action):
			continue # one standing, one crouched: they may share
		if a[0] != action and bound(a[0], on_pad) == code:
			if not a[4] or old == "": # it would be left with nothing
				return "no"
			custom[a[0] + tail] = old
			moved = a[0]
	custom[action + tail] = code
	setup()
	return moved


static func reset() -> void:
	custom.clear()
	setup()


## Was this action pressed by this very event? A stick or trigger sends many
## events for one push, and only the first of them counts.
static func hit(ev: InputEvent, action: String, again := false) -> bool:
	if ev is InputEventJoypadMotion:
		return Input.is_action_just_pressed_by_event(action, ev)
	return ev.is_action_pressed(action, again)


## Do two moves share a pad button, one standing and one crouched?
static func shares(action: String) -> bool:
	if LOW.has(action):
		return bound(action, true) != "" and bound(action, true) == bound(LOW[action], true)
	var twin: Variant = LOW.find_key(action)
	return twin != null and shares(twin)


## Pressed just now, and meant for this move?
static func just(action: String) -> bool:
	if not Input.is_action_just_pressed(action):
		return false
	if not pad or not shares(action):
		return true
	if LOW.has(action):
		return low and not idle.get(action, false)
	return not low or idle.get(LOW.find_key(action), false)


## A short shiver in the hands: `soft` the quick light motor, `deep` the slow heavy one.
static func buzz(soft: float, deep: float, secs: float) -> void:
	if not (pad and vibrates):
		return
	for d in Input.get_connected_joypads():
		var was := Input.get_joy_vibration_strength(d)
		if was.y > deep and Input.get_joy_vibration_duration(d) > 0.0 and _buzz_until > Time.get_ticks_msec(): # a small blow does not cut a great one short
			continue
		Input.start_joy_vibration(d, clampf(soft, 0, 1), clampf(deep, 0, 1), secs)
	_buzz_until = Time.get_ticks_msec() + int(secs * 1000.0)


static var _buzz_until := 0


static func still() -> void:
	for d in Input.get_connected_joypads():
		Input.stop_joy_vibration(d)


## Which device was touched last? True when that changed.
static func notice(ev: InputEvent) -> bool:
	var was := pad
	if ev is InputEventJoypadButton or (ev is InputEventJoypadMotion and absf(ev.axis_value) > 0.4):
		pad = true
		var n := Input.get_joy_name(ev.device).to_lower()
		style = "ps" if n.contains("ps3") or n.contains("ps4") or n.contains("ps5") or n.contains("sony") or n.contains("dualshock") or n.contains("dualsense") or n.contains("playstation") else "xbox"
	elif ev is InputEventMouseButton or ev is InputEventKey or (ev is InputEventMouseMotion and ev.relative.length() > 2.0):
		pad = false
	return was != pad


## What stands on a key, short.
static func key_name(code: int) -> String:
	match code:
		KEY_ESCAPE: return "Esc"
		KEY_CTRL: return "Ctrl"
		KEY_SPACE: return "Space"
		KEY_ENTER: return "Enter"
		KEY_BACKSPACE: return "Back"
		KEY_CAPSLOCK: return "Caps"
		KEY_PAGEUP: return "PgUp"
		KEY_PAGEDOWN: return "PgDn"
		KEY_DELETE: return "Del"
		KEY_INSERT: return "Ins"
	var k := code
	if DisplayServer.get_name() != "headless":
		k = DisplayServer.keyboard_get_keycode_from_physical(code as Key) # an AZERTY keyboard shows its own letters
	return OS.get_keycode_string((k if k != 0 else code) as Key)


## In plain words, for sentences and tests: "E", "Left click", "A".
static func words(action: String, on_pad := pad) -> String:
	var c := bound(action, on_pad)
	if c == "":
		return ""
	if on_pad and LOW.has(action) and shares(action):
		return "crouched, " + button_words(c)
	return button_words(c)


static func button_words(c: String) -> String:
	var n := int(c.substr(2))
	match c[0]:
		"k": return key_name(n)
		"m": return {1: "Left click", 2: "Right click", 3: "Middle click", 4: "Wheel up", 5: "Wheel down"}.get(n, "Mouse %d" % n)
		"b":
			if style == "ps":
				return {0: "Cross", 1: "Circle", 2: "Square", 3: "Triangle", 4: "Create", 6: "Options", 7: "L3", 8: "R3", 9: "L1", 10: "R1", 11: "D-pad up", 12: "D-pad down", 13: "D-pad left", 14: "D-pad right"}.get(n, "Button %d" % n)
			return {0: "A", 1: "B", 2: "X", 3: "Y", 4: "View", 6: "Menu", 7: "L3", 8: "R3", 9: "LB", 10: "RB", 11: "D-pad up", 12: "D-pad down", 13: "D-pad left", 14: "D-pad right"}.get(n, "Button %d" % n)
		"a":
			if n >= 4:
				return (["L2", "R2"] if style == "ps" else ["LT", "RT"])[n - 4]
			return ["Left stick", "Left stick", "Right stick", "Right stick"][n]
	return ""
