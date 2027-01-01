class_name SliceDesk
extends RefCounted
## What lies on the level editor's desk: the level being made, every change
## made to it (so that all of them can be undone), and its files. It outlives
## the editor's window, so that trying the level out and coming back loses
## nothing. Nothing in here draws anything.

const KEEP := 60 ## older copies of a level that are kept
const STEPS := 300 ## changes that can be undone

static var on := false ## the editor is open (or its level is being tried out)
static var trying := false ## the level is being played
static var only_play := false ## chosen from the menu to be played, not changed
static var from := Vector3.INF ## where the trial begins; INF: at the start
static var id := "" ## "" until it is saved for the first time
static var saved := "" ## how it is on disk
static var steps: Array[String] = []
static var at := 0
static var view := [0.0, 0.0, 34.0] ## where the editor's camera was: x, z, how far
static var chosen := ""
static var turned := 0.0 ## how far the view is turned from the game's own, and how steeply it looks down
static var tilt := 58.0
static var card := false ## the short help is shown
static var wide := {} ## how wide each brush for the ground was set last
static var recent: Array = [] ## what was placed last, the newest first
static var open_groups := {"Land": true} ## what is open in the list on the left
static var saved_at := "" ## the time of day of the last save
static var whole_way := false ## the trial goes from the start of the level to its end
static var fight := false ## the trial begins with the boss
static var news := "" ## to tell when the window opens
static var brush := {"wide": 7.0, "thick": 100.0, "sky": false} ## the plant brush, as it was set last, and whether the level's own light is shown while building
static var by_itself := true ## the level is saved without being asked
static var _laid_at := 0 ## when an older copy was kept last, in seconds
static var _laid_for := "" ## and of which level
static var _spare := PackedByteArray() ## the level as it was last changed, once more, in case the text in "steps" is damaged


## Levels live in "My levels", in the folder that holds the game's builds and its code, so that every build finds
## the same ones and they can be read without it. On a computer without that folder: in the player's Documents.
static func settle() -> void:
	var to := home([OS.get_executable_path().get_base_dir(), ProjectSettings.globalize_path("res://")])
	for a: String in OS.get_cmdline_user_args(): # levels=<folder>: for trying things out without touching the real ones
		if a.begins_with("levels="):
			to = a.trim_prefix("levels=").trim_suffix("/") + "/"
	if to == "" or DirAccess.make_dir_recursive_absolute(to) != OK:
		return
	var was := "user://levels/"
	if DirAccess.dir_exists_absolute(was) and not FileAccess.file_exists(to + "history/brought_over.txt"): # once: from builds before this one
		for f in DirAccess.get_files_at(was):
			if f.ends_with(".json") and not FileAccess.file_exists(to + f):
				DirAccess.copy_absolute(was + f, to + f)
		_put(to + "history/brought_over.txt", "The levels of earlier builds were copied here.\n")
	SlicePlan.dir = to


## Where "My levels" belongs, seen from these folders.
static func home(from_: Array) -> String:
	for p: String in from_:
		p = p.replace("\\", "/").trim_suffix("/")
		while p != "" and p != p.get_base_dir():
			if DirAccess.dir_exists_absolute(p + "/My levels") or DirAccess.dir_exists_absolute(p + "/game code"):
				return p + "/My levels/"
			p = p.get_base_dir()
	var docs := OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	return "" if docs == "" else docs.path_join("Vanara levels") + "/"


# ------------------------------------------------------------------ opening
## A new, small, empty level.
static func fresh() -> void:
	_lay("", {
		"name": "My level", "chapter": -1, "seed": randi() % 9000 + 1, "land": {"middle": [0, 26], "half": [40, 46]}, "start": [0, 0],
		"trail": [[0, -2, 0, 20, 4], [0, 28, 0, 28, 8]], "tasks": [SliceThings.finish([0, 32])], "hills": [[18, 10, 7, 4.5], [-20, 34, 8, 5.5]],
		"trees": [["k_mango", -7, 14, 9], ["k_banyan", 13, 32, 12]],
	})
	news = "A new level. Choose something on the left, then click on the land"


## Opens a level. One of the game's own is copied: the game keeps its own.
static func open(name_: String) -> void:
	var p := SlicePlan.open(name_, true)
	var d := p.d
	if not p.mine:
		d.name = "My " + p.title.trim_prefix("The ")
		d.chapter = -1
		d.erase("about")
		d.from = name_ # which one it was: the notes on it are shown here too
	var broken := p.mine and FileAccess.file_exists(SlicePlan.dir + name_ + ".json") and not whole(FileAccess.get_file_as_string(SlicePlan.dir + name_ + ".json"))
	var good := newest(name_) if broken else ""
	if good != "":
		d = JSON.parse_string(good)
	elif broken: # begun again as a new level; the damaged file stays where it is
		d.name = "My level, begun again"
	_lay(name_ if p.mine and (not broken or good != "") else "", d)
	if broken: # it is kept as it is, for whoever wants to look at it, and the newest whole copy takes its place
		DirAccess.make_dir_recursive_absolute(SlicePlan.dir + "history/broken")
		DirAccess.copy_absolute(SlicePlan.dir + name_ + ".json", SlicePlan.dir + "history/broken/%s %s.json" % [name_, _stamp()])
		saved = ""
		news = "The file of this level was damaged. This is the newest whole copy" if good != "" else "The file of this level is damaged and there is no older copy. Its file is left as it is, and this is a new, empty level"
	elif p.trouble != "":
		news = p.trouble + ". An older copy may be under More, Older copies"
	if p.mine and not broken:
		_recall()
	var lost := _unsaved(id)
	if p.mine and FileAccess.file_exists(lost):
		var text := FileAccess.get_file_as_string(lost)
		if whole(text) and text != saved and text != steps[at]:
			steps.resize(at + 1)
			steps.append(text)
			at = steps.size() - 1
			_spare = text.to_utf8_buffer()
			news = "Brought back what was not saved last time. Undo takes it away again"


static func _lay(name_: String, d: Dictionary) -> void:
	on = true
	trying = false
	id = name_
	from = Vector3.INF
	chosen = ""
	news = ""
	steps = [write(full(d))]
	saved = steps[0] if id != "" else ""
	at = 0
	_spare = steps[0].to_utf8_buffer()
	turned = 0.0
	tilt = 58.0
	view = [float(d.start[0]), float(d.start[1]) + 12.0, 34.0] if d.has("start") else [0.0, 12.0, 34.0]


# ------------------------------------------------------------------ undo that lasts
const HEAVY := 8000000 ## letters of old states kept on disk; what is older goes first


static func _steps_file(name_: String) -> String:
	return SlicePlan.dir + "history/" + name_ + ".undo"


## Everything that can be undone and done again is kept beside the level, and from where it was looked at.
static func keep_steps() -> void:
	if id == "" or not by_itself or not on or steps.is_empty() or changed():
		return
	_steps_kept = Time.get_ticks_msec()
	var from_ := 0
	var sum := 0
	for i in range(steps.size() - 1, -1, -1):
		sum += steps[i].length()
		if sum > HEAVY and i < at:
			from_ = i + 1
			break
	var f := FileAccess.open_compressed(_steps_file(id) + ".part", FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	if f:
		f.store_var({"at": at - from_, "steps": Array(steps.slice(from_)), "view": view, "turned": turned, "tilt": tilt})
		f.close()
		DirAccess.rename_absolute(_steps_file(id) + ".part", _steps_file(id))


## The other way round. The file of the level counts: when somebody else has changed it, that is one step more.
static func _recall() -> void:
	if not by_itself or not FileAccess.file_exists(_steps_file(id)):
		return
	var f := FileAccess.open_compressed(_steps_file(id), FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	var got: Variant = f.get_var() if f else null
	if not got is Dictionary or not got.get("steps") is Array or got.steps.is_empty():
		return
	var old: Array[String] = []
	for t in got.steps:
		if not t is String or not t.begins_with("{"):
			return
		old.append(t)
	var now_ := steps[0]
	at = clampi(int(got.get("at", 0)), 0, old.size() - 1)
	steps = old
	if steps[at] != now_:
		steps.resize(at + 1)
		steps.append(now_)
		at += 1
	view = got.get("view", view)
	turned = got.get("turned", turned)
	tilt = got.get("tilt", tilt)


static var _steps_kept := 0


## Straight to one of the states in the history.
static func go_to(k: int) -> void:
	at = clampi(k, 0, steps.size() - 1)
	mend()
	_spare = steps[at].to_utf8_buffer()


static func used(tool: String) -> void:
	recent.erase(tool)
	recent.push_front(tool)
	recent = recent.slice(0, 8)


static func close() -> void:
	var ok := true
	if by_itself and on and not steps.is_empty():
		ok = keep()
		keep_steps()
	if ok and (id != "" or steps.size() > 1): # what could not be saved stays for the next time
		_forget()
	on = false
	trying = false
	only_play = false
	steps = []


## A level with nothing left out, so that all of it can be changed.
static func full(d: Dictionary) -> Dictionary:
	var out := SlicePlan.filled(d, SlicePlan.FIRST)
	out.sky = SlicePlan.filled(out.sky, SlicePlan.FIRST.sky)
	out.camps = out.camps.map(func(c): return SlicePlan.filled(c, SlicePlan.CAMP))
	if not out.boss.is_empty():
		out.boss = SlicePlan.filled(out.boss, SlicePlan.BOSS)
	out.tasks = out.tasks.map(func(t):
		var one := SliceTask.open(t) # a step that has a file of its own is written in full
		var s: Dictionary = one.d
		one.free()
		s.done = SlicePlan.filled(s.done, {"title": "", "lore": ""})
		for m in s.get("marks", []):
			if m.size() < 3:
				m.append(0.0)
		return s)
	out.ending = {"page": out.ending.get("page", out.ending.get("title", "Well done")), "says": out.ending.get("says", out.ending.get("text", ""))}.merged(out.ending)
	if out.groves.is_empty():
		out.groves = SlicePlan.GROVES.duplicate(true)
	return out


# ------------------------------------------------------------------ changes
static func now() -> Dictionary:
	mend()
	return full(JSON.parse_string(steps[at]))


## Is this text a whole level? Everything that is written or read back is asked this.
static func whole(text: String) -> bool:
	if text.length() < 12 or not text.strip_edges().ends_with("}"):
		return false
	var j := JSON.new()
	return j.parse(text) == OK and j.data is Dictionary and (j.data.has("land") or j.data.has("tasks") or j.data.has("trail") or j.data.has("name"))


## The text of the level on the desk is damaged (it happened once, 27 Dec): the second copy takes its place.
## False when that one is damaged too.
static func mend() -> bool:
	if whole(steps[at]):
		return true
	push_warning("The level in memory was damaged: %s" % steps[at].left(60))
	var other := _spare.get_string_from_utf8()
	if not whole(other):
		other = newest(id)
	if other == "":
		return false
	steps[at] = other
	return true


static func plan() -> SlicePlan:
	var p := SlicePlan.new()
	p.take(now())
	p.id = id if id != "" else "my_new"
	p.mine = true
	return p


## Remembers how the level is now. False when nothing has changed.
static func remember(d: Dictionary) -> bool:
	var text := write(d)
	if text == steps[at] or not whole(text):
		return false
	steps.resize(at + 1)
	steps.append(text)
	if steps.size() > STEPS:
		steps.pop_front()
	at = steps.size() - 1
	_spare = text.to_utf8_buffer()
	_put(_unsaved(id), text) # in case the power fails
	return true


static func undo() -> bool:
	at -= 1
	if at < 0:
		at = 0
		return false
	_spare = steps[at].to_utf8_buffer()
	return true


static func redo() -> bool:
	at += 1
	if at >= steps.size():
		at = steps.size() - 1
		return false
	_spare = steps[at].to_utf8_buffer()
	return true


static func changed() -> bool:
	return steps[at] != saved


# ------------------------------------------------------------------ files
static func _past(name_: String) -> String:
	return SlicePlan.dir + "history/" + name_ + "/"


static func _unsaved(name_: String) -> String:
	return SlicePlan.dir + "history/" + (name_ if name_ != "" else "my_new") + ".unsaved.json"


static func _put(path: String, text: String) -> bool:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path + ".part", FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.flush()
	f.close()
	# only a whole file takes the place of the old one: it is read back first
	if FileAccess.get_file_as_string(path + ".part") != text:
		return false
	return DirAccess.rename_absolute(path + ".part", path) == OK


static func _forget() -> void:
	if FileAccess.file_exists(_unsaved(id)):
		DirAccess.remove_absolute(_unsaved(id))


## Saves the level, and keeps the copy it replaces. Its file is called what the level is called.
## False when the disk refuses.
static func save() -> bool:
	if id == "":
		_forget()
		id = _new_id(now().name)
	else:
		_lay_aside()
		_rename()
	_lay_aside()
	return _write()


## Saves without being asked, when something has changed. An older copy is laid aside every five minutes.
static func keep() -> bool:
	if not changed() or id == "" and steps.size() == 1:
		if id != "": # undone again: what lies on the disk is right
			_forget()
		return true
	if id == "":
		_forget()
		id = _new_id(now().name)
	elif Time.get_ticks_msec() - _steps_kept > 60000 and not steps.is_empty():
		var fine := _keep_one()
		keep_steps()
		return fine
	return _keep_one()


static func _keep_one() -> bool:
	if _laid_for != id or Time.get_ticks_msec() / 1000 - _laid_at > 300:
		_lay_aside()
	return _write()


static func _lay_aside() -> void:
	var path := SlicePlan.dir + id + ".json"
	if not FileAccess.file_exists(path):
		return
	var text := FileAccess.get_file_as_string(path)
	if not whole(text): # it would only push a good copy out
		return
	_laid_for = id
	var all := past()
	if not all.is_empty() and FileAccess.get_file_as_string(_past(id) + all[0]) == text:
		return
	_laid_at = Time.get_ticks_msec() / 1000
	_put(_past(id) + _stamp() + ".json", text)
	for old in all.slice(KEEP - 1):
		DirAccess.remove_absolute(_past(id) + old)


static func _stamp() -> String:
	return Time.get_datetime_string_from_system(false).replace(":", "-").replace("T", " ")


## The level was given another name: its file, its older copies and what was handed over follow.
static func _rename() -> void:
	var want := _stem(now().name)
	if id == want or id.begins_with(want + "_") and id.trim_prefix(want + "_").is_valid_int():
		return
	var to := _new_id(now().name)
	_forget()
	for q in [[SlicePlan.dir + id + ".json", SlicePlan.dir + to + ".json"], [_past(id).trim_suffix("/"), _past(to).trim_suffix("/")],
			[_steps_file(id), _steps_file(to)], [SliceHandOver.path_of(id).trim_suffix("/"), SliceHandOver.path_of(to).trim_suffix("/")]]:
		if FileAccess.file_exists(q[0]) or DirAccess.dir_exists_absolute(q[0]):
			DirAccess.rename_absolute(q[0], q[1])
	id = to


static func _write() -> bool:
	var path := SlicePlan.dir + id + ".json"
	if not mend() or not _put(path, steps[at]):
		return false
	saved = steps[at]
	saved_at = Time.get_time_string_from_system().left(5)
	if past().is_empty(): # from the first save on there are two of it
		_lay_aside()
	_forget()
	return true


## The level on the desk goes on as another one, with a name of its own.
static func save_as(name_: String) -> bool:
	_forget()
	id = ""
	var d := now()
	d.name = name_
	remember(d)
	return save()


## Another level just like it. Returns its id, "" when the disk refuses.
static func copy(name_: String) -> String:
	var d := full(SlicePlan.open(name_).d)
	d.name = "%s, copy" % d.name
	var to := _new_id(d.name)
	return to if _put(SlicePlan.dir + to + ".json", write(d)) else ""


## The newest whole copy of a level: what was not saved yet, or one laid aside. "" when there is none.
static func newest(name_: String) -> String:
	var from_ := [_unsaved(name_)]
	if DirAccess.dir_exists_absolute(_past(name_)):
		var all := Array(DirAccess.get_files_at(_past(name_)))
		all.sort()
		all.reverse()
		from_.append_array(all.map(func(f): return _past(name_) + f))
	for f: String in from_:
		if FileAccess.file_exists(f):
			var text := FileAccess.get_file_as_string(f)
			if whole(text):
				return text
	return ""


## Takes a level off the list. Its file is only laid aside, in history/deleted.
static func discard(name_: String) -> bool:
	var stamp := _stamp()
	var to := SlicePlan.dir + "history/deleted/"
	if FileAccess.file_exists(_steps_file(name_)): # another level of this name must not begin with its past
		DirAccess.remove_absolute(_steps_file(name_))
	DirAccess.make_dir_recursive_absolute(to)
	return DirAccess.rename_absolute(SlicePlan.dir + name_ + ".json", to + name_ + " " + stamp + ".json") == OK

## Older copies, the newest first.
static func past() -> Array:
	if id == "" or not DirAccess.dir_exists_absolute(_past(id)):
		return []
	var out := Array(DirAccess.get_files_at(_past(id)))
	out.sort()
	out.reverse()
	return out


static func bring_back(file: String) -> bool:
	var text := FileAccess.get_file_as_string(_past(id) + file)
	return whole(text) and remember(full(JSON.parse_string(text)))


static func _stem(name_: String) -> String:
	var stem := ""
	for c in name_.to_lower():
		stem += c if c in "abcdefghijklmnopqrstuvwxyz0123456789" else "_"
	stem = "my_" + stem.trim_prefix("my ").trim_prefix("my_").replace("__", "_").trim_suffix("_").left(30)
	if stem in ["my_", "my_new"]:
		stem = "my_level"
	return stem


static func _new_id(name_: String) -> String:
	var stem := _stem(name_)
	var out := stem
	var n := 2
	while SlicePlan.exists(out):
		out = "%s_%d" % [stem, n]
		n += 1
	return out


# ------------------------------------------------------------------ writing
## The file as a person would write it: one thing on each line, whole numbers
## without a point, and nothing that is as it would be anyway.
static func write(d: Dictionary) -> String:
	var lines := []
	for k in d:
		if k != "format" and k != "id" and SlicePlan.FIRST.has(k) and _same(d[k], SlicePlan.FIRST[k]):
			continue
		if k == "id":
			continue
		var v: Variant = d[k]
		if v is Array and not v.is_empty() and (v[0] is Array or v[0] is Dictionary):
			lines.append("\t%s: [\n\t\t%s\n\t]" % [JSON.stringify(k), ",\n\t\t".join(v.map(func(x): return JSON.stringify(_tidy(x), "", false)))])
		else:
			lines.append("\t%s: %s" % [JSON.stringify(k), JSON.stringify(_tidy(v), "", false)])
	return "{\n%s\n}\n" % ",\n".join(lines)


static func _same(a: Variant, b: Variant) -> bool:
	return JSON.stringify(_tidy(a)) == JSON.stringify(_tidy(b))


static func _tidy(v: Variant) -> Variant:
	if v is float:
		return int(v) if v == roundf(v) and absf(v) < 1e9 else snappedf(v, 0.001)
	if v is Array:
		return v.map(_tidy)
	if v is Dictionary:
		var out := {}
		for k in v:
			out[k] = _tidy(v[k])
		return out
	return v
