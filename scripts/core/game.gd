extends Node
## Global game state (autoload "Game").
## Holds the catalogue of things that can go in a level, the character
## styles, the list of levels and the player's saved progress.

const VERSION := "0.2.0"
const PROGRESS_FILE := "user://progress.json"

var catalog: Dictionary = {}        # data/catalog.json
var characters: Dictionary = {}     # data/characters/*.json, by id
var cutscenes: Dictionary = {}      # data/cutscenes.json
var levels: Array = []              # [{file, number, chapter, name}] sorted by number
var clock := 0.0                    # seconds since start (for animation)
var boil := 0                       # changes 10x a second: makes lines "boil" like hand drawing

var progress := {}
var testing := false   # automatic tests: never write the player's save file
var _theme: Theme

const POWER_INFO := {
	"tree_club": {"name": "Uprooted tree", "desc": "Swing a torn-up tree as a giant club", "cd": 8.0},
	"shield": {"name": "Rama Nama shield", "desc": "Chant Rama's name: a shield that stops arrows and fire", "cd": 10.0},
	"boulder": {"name": "Boulder hurl", "desc": "Lift and throw a huge boulder", "cd": 6.0},
	"shrink": {"name": "Kama-rupa", "desc": "Shrink: guards cannot see you for a few seconds", "cd": 12.0},
	"leap": {"name": "Mighty leap", "desc": "A long leap in the direction you face", "cd": 4.0},
	"grip": {"name": "Vali's grip", "desc": "Grab the nearest enemy and slam it", "cd": 7.0},
	"rally": {"name": "Rally cry", "desc": "Call two Vanara allies to fight beside you", "cd": 25.0},
	"stance": {"name": "Unmoving stance", "desc": "Nothing can push you; attacks bounce off", "cd": 14.0},
	"thunder": {"name": "Indra's thunder", "desc": "A slam that calls down lightning", "cd": 12.0},
	"feather": {"name": "Garuda's feather", "desc": "Break bindings, poison and serpent magic", "cd": 15.0},
	"sanjeevani": {"name": "Sanjeevani blessing", "desc": "Once per level, revive with full health (automatic)", "cd": 0.0},
}
## Bhakti levels: points needed for levels 1..7
const BHAKTI_LEVELS := [0, 30, 70, 120, 180, 250, 330]
const BHAKTI_POWERS := {2: "shield", 3: "shrink", 5: "thunder"}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var f: Font = load("res://assets/fonts/PatrickHand-Regular.ttf")
	if f:
		ThemeDB.fallback_font = f
	_setup_input()
	reload_data()
	load_progress()
	print("Vanara %s: %d levels, %d characters" % [VERSION, levels.size(), characters.size()])


func _process(dt: float) -> void:
	clock += dt
	boil = int(clock * 10.0)


# ------------------------------------------------------------------ data
func reload_data() -> void:
	catalog = read_json("res://data/catalog.json", {})
	cutscenes = read_json("res://data/cutscenes.json", {})
	characters.clear()
	for dir_path in ["res://data/characters", external_dir("data/characters")]:
		var d := DirAccess.open(dir_path)
		if d == null:
			continue
		for f in d.get_files():
			if f.ends_with(".json"):
				var c: Variant = read_json(dir_path.path_join(f), null)
				if c is Dictionary:
					characters[f.get_basename()] = c
	scan_levels()


func scan_levels() -> void:
	## Levels come from levels/index.json (built into the game) plus any level
	## files saved next to the game by the level editor.
	var found := {}
	var index: Variant = read_json("res://levels/index.json", [])
	if index is Array:
		for rel in index:
			found[str(rel)] = true
	for base in [external_dir("levels")]:
		_scan_dir(base, "", found)
	levels.clear()
	for rel in found.keys():
		var lv: Variant = load_level(rel)
		if lv is Dictionary:
			levels.append({"file": rel, "number": int(lv.get("number", 999)),
				"chapter": int(lv.get("chapter", 0)), "name": str(lv.get("name", rel))})
	levels.sort_custom(func(a, b): return a.number < b.number or (a.number == b.number and a.file < b.file))


func _scan_dir(base: String, rel: String, found: Dictionary) -> void:
	var d := DirAccess.open(base.path_join(rel))
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".json") and f != "index.json":
			found[rel.path_join(f) if rel != "" else f] = true
	for sub in d.get_directories():
		if sub.begins_with("_"):
			continue   # _history and other tool folders
		_scan_dir(base, rel.path_join(sub) if rel != "" else sub, found)


func external_dir(sub: String) -> String:
	## A writable folder for files the editor saves.
	## Running from the Godot editor: the project folder itself (so saved levels go into the repo).
	## Running the exported game: the folder next to Vanara.exe.
	if OS.has_feature("editor"):
		return ProjectSettings.globalize_path("res://").path_join(sub)
	return OS.get_executable_path().get_base_dir().path_join(sub)


func load_level(rel: String) -> Variant:
	var ext := external_dir("levels").path_join(rel)
	if FileAccess.file_exists(ext):
		var v: Variant = read_json(ext, null)
		if v is Dictionary:
			return v
	return read_json("res://levels/".path_join(rel), null)


func save_level(rel: String, data: Dictionary) -> String:
	## Saves a level file and keeps the old version in levels/_history/.
	## Returns "" on success or an error message.
	var dir := external_dir("levels")
	var path := dir.path_join(rel)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	if FileAccess.file_exists(path):
		var hist := dir.path_join("_history")
		DirAccess.make_dir_recursive_absolute(hist)
		var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
		var old := FileAccess.get_file_as_string(path)
		var hf := FileAccess.open(hist.path_join(rel.replace("/", "__").get_basename() + "__" + stamp + ".json"), FileAccess.WRITE)
		if hf:
			hf.store_string(old)
	data["revision"] = int(data.get("revision", 0)) + 1
	data["edited"] = Time.get_datetime_string_from_system()
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return "Could not write %s (error %d)" % [path, FileAccess.get_open_error()]
	f.store_string(level_to_text(data))
	f.close()
	# keep index.json in step when running from the project
	if OS.has_feature("editor"):
		var index: Variant = read_json("res://levels/index.json", [])
		if index is Array and not index.has(rel):
			index.append(rel)
			index.sort()
			var fi := FileAccess.open(ProjectSettings.globalize_path("res://levels/index.json"), FileAccess.WRITE)
			if fi:
				fi.store_string(JSON.stringify(index, "  "))
	scan_levels()
	return ""


func level_to_text(data: Dictionary) -> String:
	## Readable JSON: one entity / terrain stroke per line, so changes are easy
	## to see in GitHub.
	var keys := data.keys()
	var out := "{\n"
	var first := true
	for k in keys:
		if not first:
			out += ",\n"
		first = false
		var v: Variant = data[k]
		if (k == "entities" or k == "terrain" or k == "story") and v is Array:
			out += "  " + JSON.stringify(k) + ": [\n"
			for i in v.size():
				out += "    " + JSON.stringify(v[i], "", false) + (",\n" if i < v.size() - 1 else "\n")
			out += "  ]"
		else:
			out += "  " + JSON.stringify(k) + ": " + JSON.stringify(v, "", false)
	return out + "\n}\n"


func read_json(path: String, fallback: Variant) -> Variant:
	if not FileAccess.file_exists(path):
		return fallback
	var txt := FileAccess.get_file_as_string(path)
	var j := JSON.new()
	if j.parse(txt) != OK:
		push_warning("Bad JSON in %s line %d: %s" % [path, j.get_error_line(), j.get_error_message()])
		return fallback
	return j.data


func char_style(id: String) -> Dictionary:
	if characters.has(id):
		return characters[id]
	return characters.get("_default", {})


func type_info(t: String) -> Dictionary:
	return catalog.get("types", {}).get(t, {})


func variant_info(t: String, v: String) -> Dictionary:
	return catalog.get(t + "_variants", {}).get(v, {})


# ------------------------------------------------------------------ progress
func load_progress() -> void:
	var p: Variant = read_json(PROGRESS_FILE, {})
	progress = {"unlocked": 1, "done": {}, "bhakti": 0, "powers": [], "inventory": {},
		"gear": {}, "weapon": "gada", "settings": DEFAULT_SETTINGS.duplicate()}
	if p is Dictionary:
		for k in p:
			progress[k] = p[k]
	for k in DEFAULT_SETTINGS:
		if not progress.settings.has(k):
			progress.settings[k] = DEFAULT_SETTINGS[k]
	apply_settings()


# ------------------------------------------------------------------ settings
const DEFAULT_SETTINGS := {"master": 0.8, "music": 0.6, "effects": 0.8, "screen_shake": false, "fullscreen": false}


func setting(key: String, fallback: Variant = null) -> Variant:
	return progress.get("settings", {}).get(key, DEFAULT_SETTINGS.get(key, fallback))


func set_setting(key: String, value: Variant) -> void:
	progress.settings[key] = value
	apply_settings()
	save_progress()


func apply_settings() -> void:
	## Volume sliders drive the Master, Music and Effects sound buses.
	for b in ["Music", "Effects"]:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	for pair in [["Master", "master"], ["Music", "music"], ["Effects", "effects"]]:
		var i := AudioServer.get_bus_index(pair[0])
		var v := clampf(float(setting(pair[1], 0.8)), 0.0, 1.0)
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))
		AudioServer.set_bus_mute(i, v <= 0.001)
	if DisplayServer.get_name() != "headless":
		var want := DisplayServer.WINDOW_MODE_FULLSCREEN if setting("fullscreen", false) else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != want and not (want == DisplayServer.WINDOW_MODE_WINDOWED and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MAXIMIZED):
			DisplayServer.window_set_mode(want)


func save_progress() -> void:
	if testing:
		return
	var f := FileAccess.open(PROGRESS_FILE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(progress, "  "))


func reset_progress() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PROGRESS_FILE))
	load_progress()


func bhakti_level(points: int = -1) -> int:
	if points < 0:
		points = int(progress.bhakti)
	var l := 1
	for i in BHAKTI_LEVELS.size():
		if points >= BHAKTI_LEVELS[i]:
			l = i + 1
	return l


func has_power(p: String) -> bool:
	if p in progress.powers:
		return true
	for lv in BHAKTI_POWERS:
		if BHAKTI_POWERS[lv] == p and bhakti_level() >= lv:
			return true
	return false


func owned_powers() -> Array:
	var out := []
	for p in POWER_INFO:
		if p != "sanjeevani" and has_power(p):
			out.append(p)
	return out


func grant_power(p: String) -> void:
	if p != "" and not (p in progress.powers):
		progress.powers.append(p)


func ui_theme() -> Theme:
	## Dark ink text on the paper-coloured panels.
	if _theme == null:
		_theme = Theme.new()
		var ink := Color("2b1d14")
		for t in ["Label", "CheckBox", "CheckButton"]:
			_theme.set_color("font_color", t, ink)
		_theme.set_color("font_hover_color", "CheckBox", Color("6b4423"))
		_theme.set_color("font_pressed_color", "CheckBox", ink)
	return _theme


# ------------------------------------------------------------------ input
func _setup_input() -> void:
	var keys := {
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN],
		"jump": [KEY_SPACE], "attack": [KEY_J], "roll": [KEY_SHIFT, KEY_K],
		"use": [KEY_E], "power": [KEY_Q], "power_next": [KEY_TAB],
		"craft": [KEY_C], "weapon_next": [KEY_R], "weapon_prev": [KEY_F], "med1": [KEY_1], "med2": [KEY_2], "med3": [KEY_3],
		"pause": [KEY_ESCAPE, KEY_P], "toggle_editor": [KEY_F2],
	}
	var pad := {"jump": JOY_BUTTON_A, "attack": JOY_BUTTON_X, "roll": JOY_BUTTON_B,
		"use": JOY_BUTTON_Y, "power": JOY_BUTTON_RIGHT_SHOULDER, "power_next": JOY_BUTTON_LEFT_SHOULDER,
		"pause": JOY_BUTTON_START, "craft": JOY_BUTTON_BACK,
		"weapon_next": JOY_BUTTON_DPAD_RIGHT, "weapon_prev": JOY_BUTTON_DPAD_LEFT}
	for a in keys:
		if not InputMap.has_action(a):
			InputMap.add_action(a, 0.2)
		for k in keys[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)
		if pad.has(a):
			var j := InputEventJoypadButton.new()
			j.button_index = pad[a]
			InputMap.action_add_event(a, j)
	for ax in [["move_left", JOY_AXIS_LEFT_X, -1.0], ["move_right", JOY_AXIS_LEFT_X, 1.0], ["move_up", JOY_AXIS_LEFT_Y, -1.0], ["move_down", JOY_AXIS_LEFT_Y, 1.0]]:
		var m := InputEventJoypadMotion.new()
		m.axis = ax[1]
		m.axis_value = ax[2]
		InputMap.action_add_event(ax[0], m)
	var mb := InputEventMouseButton.new()
	mb.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("attack", mb)
	for wheel in [[MOUSE_BUTTON_WHEEL_DOWN, "weapon_next"], [MOUSE_BUTTON_WHEEL_UP, "weapon_prev"]]:
		var wm := InputEventMouseButton.new()
		wm.button_index = wheel[0]
		InputMap.action_add_event(wheel[1], wm)


# ------------------------------------------------------------------ weapons
func owns_weapon(id: String) -> bool:
	var w: Dictionary = catalog.get("weapons", {}).get(id, {})
	return w.get("always", false) or progress.get("gear", {}).get(id, false)


func owned_weapons() -> Array:
	var out := []
	for id in catalog.get("weapons", {}):
		if owns_weapon(id):
			out.append(id)
	return out
