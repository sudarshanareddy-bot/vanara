class_name SliceSave
## The file that keeps the player's journey: user://saves/journey.json
## (on Windows %APPDATA%\Godot\app_userdata\Vanara\saves).
##
## Anything that wants to be remembered asks for its own part, naming every
## value and what it is at first:
##     var bag := SliceSave.part("bag", {"wood": 0, "herbs": {}})
##     bag.wood += 1
## and the part is written with the next save. Rules that keep old saves alive:
##   * a new value simply gets its first value in an old save
##   * never change what a name means; take a new name instead
##   * what this game does not know (from a later one) is left as it is
## When a new shape cannot be avoided, raise FORMAT and add a step to _mend().

const FORMAT := 1
const FILE := "journey.json"
const LAST := "journey.last.json" ## the save before, if the newest is torn

static var dir := "user://saves/"
static var data := {}
static var trouble := "" ## what went wrong when it was opened, in plain words


static func open() -> void:
	SliceScribe.finish()
	trouble = ""
	data = {}
	var found: Variant = _read(FILE)
	if found == null and FileAccess.file_exists(dir + FILE):
		_aside()
		trouble = "The newest save was damaged."
	if found == null:
		found = _read(LAST)
		if found != null:
			trouble = "The newest save was damaged. The one before it is used."
	if found == null:
		data = {"format": FORMAT, "game": _game()}
		return
	data = found
	if not (data.get("format") is float or data.get("format") is int):
		data.format = 1
	data.format = int(data.format)
	if str(data.get("game", "")) != _game():
		_copy_before()
	_mend()


## This part of the save. shape names its values and what they are at first;
## a value that is missing or of the wrong kind gets that.
static func part(name: String, shape: Dictionary) -> Dictionary:
	if not data.get(name) is Dictionary:
		data[name] = {}
	fit(data[name], shape)
	return data[name]


static func fit(d: Dictionary, shape: Dictionary) -> Dictionary:
	for k in shape:
		var first: Variant = shape[k]
		var v: Variant = d.get(k)
		if first is int and v is float:
			d[k] = int(v)
		elif first is float and v is int:
			d[k] = float(v)
		elif typeof(v) != typeof(first):
			d[k] = first.duplicate(true) if first is Dictionary or first is Array else first
	return d


## Written beside the old one first and read back, so that a crash or a power
## cut in the middle never costs more than the last few moments.
static func write() -> bool:
	SliceScribe.finish()
	return _put(_text(), dir)


## The same without holding the game up. If it fails, "failed" says so soon after.
static var failed := false
static var checked := false ## a script is checking the game: every save is on the disk at once
static func write_later() -> void:
	SliceScribe.later("journey", _put_later.bind(_text(), dir))


static func _put_later(text: String, to: String) -> void:
	if not _put(text, to):
		failed = true


static func _text() -> String:
	data.format = maxi(int(data.get("format", FORMAT)), FORMAT)
	data.game = _game()
	data.when = int(Time.get_unix_time_from_system())
	return JSON.stringify(data, "\t", true, true)


static func _put(text: String, at: String) -> bool:
	DirAccess.make_dir_recursive_absolute(at)
	var f := FileAccess.open(at + "journey.new", FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.flush()
	f.close()
	if FileAccess.get_file_as_string(at + "journey.new") != text:
		return false # the disk is full
	if FileAccess.file_exists(at + FILE):
		if FileAccess.file_exists(at + LAST):
			DirAccess.remove_absolute(at + LAST)
		DirAccess.rename_absolute(at + FILE, at + LAST)
	if DirAccess.rename_absolute(at + "journey.new", at + FILE) == OK:
		return true
	# another program (a virus scanner) holds the file: write straight into it
	f = FileAccess.open(at + FILE, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.close()
	return FileAccess.get_file_as_string(at + FILE) == text


## Only the automated checks use this.
static func wipe() -> void:
	SliceScribe.finish()
	DirAccess.make_dir_recursive_absolute(dir)
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir + f)
	data = {}


static func _game() -> String:
	return ProjectSettings.get_setting("application/config/version")


static func _read(file: String) -> Variant:
	if not FileAccess.file_exists(dir + file):
		return null
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(dir + file)) != OK or not j.data is Dictionary:
		return null
	return j.data


static func _aside() -> void:
	DirAccess.rename_absolute(dir + FILE, dir + "journey.damaged.json")


## Another version made this save: keep a copy from before this one touches it.
static func _copy_before() -> void:
	var to := dir + "journey.before-%s.json" % _game().validate_filename()
	if not FileAccess.file_exists(to) and FileAccess.file_exists(dir + FILE):
		DirAccess.copy_absolute(dir + FILE, to)


## Steps from older formats, one after the other:
##     if data.format < 2: ... ; data.format = 2
static func _mend() -> void:
	pass
