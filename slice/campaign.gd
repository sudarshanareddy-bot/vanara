class_name SliceCampaign
## The order of the journey, as slice/chapters.gd has it: chapter after chapter, level after
## level, and inside a level its files one after the other. What is not made yet is passed
## over, so a level can be added at any time. No number is ever shown to the player.

static var _all: Array = []
static var _small: Variant = null


## The levels of a small build (slice/small_build.json), [] in the whole game.
static func small() -> Array:
	if _small == null:
		_small = []
		if ResourceLoader.exists("res://slice/small_build.json") and not "whole" in OS.get_cmdline_user_args():
			_small = (load("res://slice/small_build.json") as JSON).data.levels
	return _small


## [{id, chapter, level, part, name}], in the order they are played.
static func all() -> Array:
	if _all.is_empty():
		for i in SliceChapters.ALL.size():
			var levels: Array = SliceChapters.ALL[i].levels
			for j in levels.size():
				for k in levels[j].parts.size():
					if small().is_empty() or levels[j].parts[k] in small():
						_all.append({"id": levels[j].parts[k], "chapter": i + 1, "level": j, "part": k, "name": levels[j].name})
	return _all


## The level a new game begins with. A check may name another one (`opens`).
static var opens := ""
static func first() -> String:
	return opens if opens != "" else all()[0].id


## The level after this one: "" after the last.
static func after(id: String) -> String:
	for i in all().size() - 1:
		if all()[i].id == id:
			return all()[i + 1].id
	return ""


## The file that goes on with the same level, "" when it ends here.
static func goes_on(id: String) -> String:
	var next := after(id)
	return next if next != "" and SliceChapters.goes_on(id, next) else ""


static func has(id: String) -> bool:
	return SliceChapters.of(id) > 0


static func title(id: String) -> String:
	for l in all():
		if l.id == id:
			return l.name
	return ""


## Where the story stands: the level after the farthest one finished.
static func now() -> String:
	var records: Dictionary = SliceSave.part("levels", {})
	var out: String = all()[0].id if not all().is_empty() else "prologue"
	for l in all():
		if records.get(l.id) is Dictionary and int(records[l.id].get("done", 0)) > 0:
			var next := after(l.id)
			out = next if next != "" else l.id
	return out


static func begun() -> bool:
	var records: Dictionary = SliceSave.part("levels", {})
	return all().any(func(l): return records.get(l.id) is Dictionary and int(records[l.id].get("done", 0)) > 0)
