class_name SliceOwnLevels
extends RefCounted
## One's own version of a level in the place of the game's: "Use my version in the game" in the level builder keeps a whole
## copy of it in user://own_levels, and SlicePlan.open hands that out. The game's own file is never touched, so the
## original comes back as soon as the copy is taken out. What is changed in the builder later comes in when it is
## chosen again. Also remembers which versions have been played from start to end.

const DIR := "user://own_levels/"
const KEPT := ["id", "name", "number", "chapter", "about", "kicker", "playground"] ## these stay the game's own

static var _book := {} ## {"in": {level: {"from", "when"}}, "finished": [marks]}


## Checks of the game itself always see its own levels (but for the word "own").
static func _off() -> bool:
	var args := OS.get_cmdline_user_args()
	return Array(args).any(func(a): return a.begins_with("--slice-")) and not "own" in args


static func book() -> Dictionary:
	if _book.is_empty():
		var got: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + "book.json")) if FileAccess.file_exists(DIR + "book.json") else null
		_book = got if got is Dictionary and got.get("in") is Dictionary and got.get("finished") is Array else {"in": {}, "finished": []}
	return _book


static func _write() -> bool:
	return SliceDesk._put(DIR + "book.json", JSON.stringify(book(), "\t"))


static func has(level: String) -> bool:
	return not _off() and book()["in"].has(level)


## The level as he made it, in the place of `first`, the game's own; {} when there is none or it cannot be read.
static func of(level: String, first: Dictionary) -> Dictionary:
	if not has(level):
		return {}
	var text := FileAccess.get_file_as_string(DIR + level + ".json")
	if not SliceDesk.whole(text):
		return {}
	var d: Dictionary = JSON.parse_string(text)
	for k in KEPT:
		d.erase(k)
		if first.has(k):
			d[k] = first[k]
	d.erase("from")
	if "own" in OS.get_cmdline_user_args():
		print("OWN VERSION of %s" % level)
	return d


static func use(level: String, text: String, name_: String) -> bool:
	if SliceChapters.of(level) == 0 or not SliceDesk.whole(text) or not SliceDesk._put(DIR + level + ".json", text):
		return false
	book()["in"][level] = {"from": name_, "when": Time.get_datetime_string_from_system(false, true)}
	if _write():
		return true
	book()["in"].erase(level)
	return false


## The game's own level again. The copy stays in the folder, out of use.
static func back(level: String) -> bool:
	var was: Variant = book()["in"].get(level)
	book()["in"].erase(level)
	if _write():
		return true
	book()["in"][level] = was
	return false


# ------------------------------------------------------------------ played to the end?
## Names, notes and ideas do not change whether a level can be finished.
static func _mark(text: String) -> String:
	var d: Variant = JSON.parse_string(text)
	if d is Dictionary:
		for k in KEPT + ["jots", "notebook", "intro"]:
			d.erase(k)
	return JSON.stringify(d).md5_text()


static func finished(text: String) -> void:
	var m := _mark(text)
	if not m in book().finished:
		book().finished.append(m)
		_write()


static func was_finished(text: String) -> bool:
	return _mark(text) in book().finished
