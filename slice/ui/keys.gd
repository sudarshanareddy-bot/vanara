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
	["s_hang", "Hang by the tail", "k:67", "b:7", true],
	["s_lock", "Lock on to an enemy", "", "b:8", true],
	["s_power", "Bhakti Wave", "k:81", "b:11", true],
	["s_shield", "Rama Nama shield", "k:82", "b:13", true],
	["s_ally", "Call companions", "k:71", "b:12", true],
	["s_gift", "Use or aim the god's gift", "k:88", "a:4+", true],
	["s_heal", "Medicine. Hold: meditate", "k:70", "b:2", true],
	["s_crouch", "Crouch", "k:4194326", "b:7", true],
	["s_call", "Koel call", "k:86", "b:12", true],
	["s_wheel", "Next weapon, or the wheel", "k:4194306", "b:14", true],
	["s_weapon1", "Gada", "k:49", "", true],
	["s_weapon2", "Spear", "k:50", "", true],
	["s_weapon3", "Sling", "k:51", "", true],
	["s_weapon4", "Fourth weapon", "k:52", "", true],
	["s_weapon5", "Fifth weapon", "k:53", "", true],
	["s_weapon6", "Sixth weapon", "k:54", "", true],
	["s_bag", "Satchel", "k:66", "b:4", true],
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
	["s_pick_up", "", "", "b:11", false], # these four only while he aims a god's power
	["s_pick_down", "", "", "b:12", false],
	["s_pick_left", "", "", "b:13", false],
	["s_pick_right", "", "", "b:14", false],
]
## A pad has fewer buttons than he has moves. These two work only while he
## crouches, and there they take the place of the move that shares their button.
const LOW := {"s_call": "s_ally", "s_trap": "s_shield"}
## On a tree the button that crouches hangs him by the tail. The one that opens the map opens the satchel when held.
const TREE := {"s_hang": "s_crouch"}
const HELD := {"s_bag": "s_map"}
const LONG := 0.3 ## seconds after which a press of such a button counts as held
const ALWAYS := {"s_up": KEY_UP, "s_down": KEY_DOWN, "s_left": KEY_LEFT, "s_right": KEY_RIGHT} ## the arrow keys always move him too

## Ready-made layouts to choose from: only what differs from the table above.
## The player may change any of them, and each keeps its own changes (own).
const LAYOUTS := {
	"kb": [{"name": "Standard"}, {"name": "Keys strike", "s_attack": "k:74", "s_heavy": "k:75", "s_parry": "k:76"}, {"name": "My own"}],
	"pad": [
		{"name": "Standard"},
		{"name": "Face buttons strike", "s_attack": "b:2", "s_heavy": "b:3", "s_interact": "b:10", "s_heal": "a:5+"},
		{"name": "Triggers strike", "s_attack": "a:5+", "s_heavy": "b:10", "s_parry": "a:4+", "s_gift": "b:9"},
		{"name": "My own"},
	],
}
const NOT_OURS := {"k:4194339": "F8 is for writing notes."} ## keys that belong to something else (notes.gd)

static var pad := false ## is he played with a gamepad just now?
static var style := "xbox" ## xbox or ps: how the pad's buttons look
static var low := false ## is he crouching? (set by the hero)
static var aloft := false ## on a tree, hanging or in the air? (set by the hero)
static var idle := {} ## a crouched move there is nothing to do with just now: its button keeps the standing one
static var dead_zone := 0.2 ## how far a stick must lean before it counts
static var strength := 0.75 ## of all that the hands feel; 0: nothing
static var slot := {"kb": 0, "pad": 0} ## the layouts in use
static var own := {} ## "pad1" -> {"s_jump": "b:0"}: what the player changed in each layout
static var aim_speed := 1.0 ## of the right stick, moving the spot of a god's power
static var aim_up := 1.0 ## -1: the right stick looks and aims the other way up and down


static func standard(action: String, on_pad: bool) -> String:
	for a in ACTIONS:
		if a[0] == action:
			return a[3] if on_pad else a[2]
	return ""


static func title(action: String) -> String:
	for a in ACTIONS:
		if a[0] == action:
			return SliceDevotion.plain(a[1])
	return ""


static func bound(action: String, on_pad: bool) -> String:
	var mine: Dictionary = own.get(_slot_key(on_pad), {})
	if mine.has(action):
		return mine[action]
	var kind := "pad" if on_pad else "kb"
	return LAYOUTS[kind][slot[kind]].get(action, standard(action, on_pad))


static func _slot_key(on_pad: bool) -> String:
	var kind := "pad" if on_pad else "kb"
	return "%s%d" % [kind, slot[kind]]


## The right stick for looking about and for moving a spot, turned over if the player wants it so.
static func look_stick() -> Vector2:
	return Input.get_vector("s_aim_left", "s_aim_right", "s_aim_up", "s_aim_down") * Vector2(1.0, aim_up)


static func setup() -> void:
	for a in ACTIONS:
		if InputMap.has_action(a[0]):
			InputMap.erase_action(a[0])
		var stick: bool = a[0].begins_with("s_aim") or a[0] in ["s_up", "s_down", "s_left", "s_right"]
		InputMap.add_action(a[0], dead_zone if stick else 0.35) # a finger resting on a trigger presses nothing
		for on_pad in [false, true]:
			var e := to_event(bound(a[0], on_pad))
			if e:
				InputMap.action_add_event(a[0], e)
		if ALWAYS.has(a[0]):
			InputMap.action_add_event(a[0], to_event("k:%d" % ALWAYS[a[0]]))
	if bound("s_parry", false) == standard("s_parry", false) and not ACTIONS.any(func(a): return bound(a[0], false) == "m:8"): # the thumb button of a mouse that has one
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


## What giving an action this button would mean: {"no": why it cannot be} or
## {"moves": {action: its new button}, "with": [the actions it changes places with]}.
## Moves that share the old button come along when they could not stay beside the one that takes it.
static func plan(action: String, code: String, on_pad: bool) -> Dictionary:
	var old := bound(action, on_pad)
	if code == old:
		return {"moves": {}, "with": []}
	if code.begins_with("k:") and int(code.substr(2)) in ALWAYS.values():
		return {"no": "The arrow keys always move him."}
	if NOT_OURS.has(code):
		return {"no": NOT_OURS[code]}
	var moves := {action: code}
	var others := []
	for a in ACTIONS:
		if a[0] == action or bound(a[0], on_pad) != code or on_pad and may_share(action, a[0]):
			continue
		if not a[4]:
			return {"no": "That one is always for %s." % (a[1].to_lower() if a[1] != "" else "looking and aiming")}
		if old == "":
			return {"no": "%s would be left with no button." % a[1]}
		others.append(a[0])
		moves[a[0]] = old
	for a in ACTIONS:
		if a[4] and not moves.has(a[0]) and old != "" and bound(a[0], on_pad) == old and others.any(func(o): return not (on_pad and may_share(o, a[0]))):
			moves[a[0]] = code
	return {"moves": moves, "with": others}


## Gives an action a new button. If another action had it, the two change
## places, so that nothing is ever left without a button.
## Returns the action that had to move, or "" if none did, or "no" if that
## button is spoken for.
static func rebind(action: String, code: String, on_pad: bool) -> String:
	var p := plan(action, code, on_pad)
	if p.has("no"):
		return "no"
	var k := _slot_key(on_pad)
	if not own.has(k):
		own[k] = {}
	own[k].merge(p.moves, true)
	setup()
	return "" if p.with.is_empty() else p.with[0]


## Everything as the game came, in every layout.
static func reset() -> void:
	own.clear()
	slot = {"kb": 0, "pad": 0}
	setup()


## The two layouts in use get their first buttons back; the others keep theirs.
static func restore() -> void:
	for on_pad in [false, true]:
		own.erase(_slot_key(on_pad))
	setup()


static func choose(n: int, on_pad: bool) -> void:
	slot["pad" if on_pad else "kb"] = n
	setup()


## What the settings file keeps, and back from it. "before" is what older versions kept.
static func to_keep() -> Dictionary:
	return {"slot": slot, "own": own}


static func take_back(kept: Dictionary, before := {}) -> void:
	slot = {"kb": 0, "pad": 0}
	own = {}
	for k in slot:
		slot[k] = clampi(int(kept.get("slot", {}).get(k, 0)), 0, LAYOUTS[k].size() - 1)
	own = kept.get("own", {}).duplicate(true)
	if kept.is_empty():
		for q in before: # "s_jump/kb"
			var kind: String = q.get_slice("/", 1)
			slot[kind] = LAYOUTS[kind].size() - 1
			var k := "%s%d" % [kind, slot[kind]]
			if not own.has(k):
				own[k] = {}
			own[k][q.get_slice("/", 0)] = before[q]


## Was this action pressed by this very event? A stick or trigger sends many
## events for one push, and only the first of them counts.
static func hit(ev: InputEvent, action: String, again := false) -> bool:
	if ev is InputEventJoypadMotion:
		return Input.is_action_just_pressed_by_event(action, ev)
	return ev.is_action_pressed(action, again)


## May these two stand on one pad button, because they are never wanted at the same moment?
static func may_share(a: String, b: String) -> bool:
	return a.begins_with("s_pick") or b.begins_with("s_pick") or [LOW, TREE, HELD].any(func(q): return q.get(a, "") == b or q.get(b, "") == a)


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
	if pad and action in ["s_hang", "s_crouch"] and bound("s_hang", true) == bound("s_crouch", true):
		return aloft == (action == "s_hang")
	if not pad or not shares(action):
		return true
	if LOW.has(action):
		return low and not idle.get(action, false)
	return not low or idle.get(LOW.find_key(action), false)


## Is this the held half of a button of the pad that does something else when tapped?
static func held(action: String) -> bool:
	return pad and HELD.has(action) and bound(action, true) != "" and bound(action, true) == bound(HELD[action], true)


# ------------------------------------------------------------------ what the hands feel
## Every shiver of the gamepad, by name: how much it matters, then beats of
## [the quick light motor, the slow heavy one, seconds]. Short, each unlike the
## others, and never a hum: a beat of nothing between two makes them crisp.
const FEEL := {
	"light": [1, [0.35, 0.0, 0.05]],
	"heavy": [3, [0.55, 0.75, 0.13]],
	"finish": [4, [0.7, 1.0, 0.10], [0.0, 0.0, 0.04], [0.0, 0.6, 0.12]],
	"ready": [2, [0.45, 0.0, 0.04], [0.0, 0.0, 0.05], [0.45, 0.0, 0.04]], ## the heavy blow is charged
	"hurt": [5, [0.2, 0.9, 0.2]],
	"parry": [9, [1.0, 1.0, 0.05], [0.0, 0.0, 0.04], [1.0, 0.15, 0.09], [0.3, 0.0, 0.08]], ## the clash, then the ring of metal
	"tree": [1, [0.0, 0.35, 0.06], [0.0, 0.0, 0.05], [0.15, 0.15, 0.07]], ## the branch gives and springs back
	"ground": [2, [0.1, 0.6, 0.11]],
	"quake": [6, [0.4, 1.0, 0.16], [0.1, 0.4, 0.14]], ## a boss strikes the ground, something great falls
	"surya": [7, [0.15, 0.0, 0.08], [0.4, 0.0, 0.08], [0.8, 0.1, 0.10]], ## a light that swells
	"indra": [7, [1.0, 1.0, 0.04], [0.0, 0.0, 0.06], [1.0, 0.5, 0.04], [0.0, 0.0, 0.03], [0.6, 0.0, 0.05]], ## a crack and its echo
	"vayu": [7, [0.5, 0.0, 0.12], [0.3, 0.0, 0.12], [0.15, 0.0, 0.12]], ## a gust that dies away
	"agni": [7, [0.3, 0.5, 0.08], [0.6, 0.2, 0.10], [0.25, 0.0, 0.10]],
	"ashvins": [7, [0.0, 0.6, 0.07], [0.0, 0.0, 0.09], [0.0, 0.6, 0.07]], ## two hearts
	"varuna": [7, [0.3, 0.0, 0.03], [0.0, 0.0, 0.05], [0.3, 0.0, 0.03], [0.0, 0.0, 0.05], [0.3, 0.0, 0.03], [0.0, 0.0, 0.05], [0.3, 0.0, 0.03]], ## drops
	"vishvakarma": [7, [0.1, 0.5, 0.14], [0.4, 1.0, 0.07]], ## stone rises and stops
	"garuda": [7, [0.1, 0.55, 0.10], [0.0, 0.0, 0.10], [0.1, 0.55, 0.10]], ## two beats of wings
	"ocean": [7, [0.0, 0.3, 0.12], [0.1, 0.6, 0.12], [0.2, 1.0, 0.16]], ## the wave comes
	"wave": [7, [0.5, 0.6, 0.10], [0.25, 0.2, 0.12]], ## the Bhakti Wave
	"choice": [9, [0.55, 0.55, 0.12], [0.0, 0.0, 0.06], [0.9, 0.9, 0.12]], ## what the setting feels like
}
const TIRED := 0.9 ## so many seconds of shivers within a short while, and only what matters is felt

static var device := 0 ## the gamepad he holds
static var felt: Array[String] = [] ## the last ones, for the checks
static var _beats: Array = []
static var _beat_end := 0
static var _weight := 0
static var _worn := 0.0 ## seconds felt of late, slowly forgotten
static var _worn_at := 0


## A stronger one breaks off a weaker one, never the other way round.
static func feel(what: String, k := 1.0) -> void:
	if not pad or strength <= 0.0:
		return
	var f: Array = FEEL[what]
	var now := Time.get_ticks_msec()
	_worn = maxf(0.0, _worn - (now - _worn_at) * 0.0005)
	_worn_at = now
	if (now < _beat_end or not _beats.is_empty()) and f[0] < _weight or _worn > TIRED and f[0] < 5:
		return
	_weight = f[0]
	_beats = f.slice(1).map(func(b): return [b[0] * k * strength, b[1] * k * strength, b[2]])
	for b in _beats:
		_worn += b[2] if b[0] + b[1] > 0.0 else 0.0
	felt.append(what)
	if felt.size() > 40:
		felt.pop_front()
	_beat_end = now
	beat()


## Every frame, also while the game stands still (slice_main.gd): on to the next beat.
static func beat() -> void:
	if _beats.is_empty() or Time.get_ticks_msec() < _beat_end:
		return
	var b: Array = _beats.pop_front()
	_beat_end = Time.get_ticks_msec() + int(b[2] * 1000.0)
	if b[0] + b[1] > 0.0:
		Input.start_joy_vibration(device, clampf(b[0], 0, 1), clampf(b[1], 0, 1), b[2])
	else:
		Input.stop_joy_vibration(device)


static func still() -> void:
	_beats.clear()
	_beat_end = 0
	_weight = 0
	for d in Input.get_connected_joypads():
		Input.stop_joy_vibration(d)


static var _nudged := 0.0
static var _nudged_at := 0


## Which device was touched last? True when that changed.
static func notice(ev: InputEvent) -> bool:
	var was := pad
	if ev is InputEventJoypadButton or (ev is InputEventJoypadMotion and absf(ev.axis_value) > 0.4):
		pad = true
		device = ev.device
		_nudged = 0.0
		var n := Input.get_joy_name(ev.device).to_lower()
		style = "ps" if n.contains("ps3") or n.contains("ps4") or n.contains("ps5") or n.contains("sony") or n.contains("dualshock") or n.contains("dualsense") or n.contains("playstation") else "xbox"
	elif ev is InputEventMouseButton or ev is InputEventKey:
		pad = false
	elif ev is InputEventMouseMotion and pad: # a knock against the desk is no hand on the mouse
		if Time.get_ticks_msec() - _nudged_at > 400:
			_nudged = 0.0
			_nudged_at = Time.get_ticks_msec()
		_nudged += ev.screen_relative.length()
		pad = _nudged < 60.0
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
	if on_pad and HELD.has(action) and c == bound(HELD[action], true):
		return "hold " + button_words(c)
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
