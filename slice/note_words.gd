class_name SliceNoteWords
extends RefCounted
## Reddy's short words for notes: "cam far spin! at the bridge, obj lost" is read into what it is about, what is wrong
## and free words, and written back short, or in full for people. Also writes "My notes.txt" and keeps the files.

const WHAT := [["cam", "Camera"], ["cut", "Cutscene"], ["fi", "Fight"], ["boss", "Boss"], ["pow", "God's power"], ["puz", "Puzzle"],
	["obj", "Goal, marker"], ["map", "Map"], ["char", "Character"], ["env", "Place, buildings"], ["snd", "Sound, music"]]
const WRONG := [["+", "More"], ["-", "Less"], ["far", "Too far"], ["close", "Too close"], ["high", "Too high"], ["low", "Too low"],
	["block", "Can't see"], ["spin", "Turns too much"], ["float", "Floating"], ["clip", "Clipping"], ["lost", "No idea what to do"],
	["bore", "Boring"], ["easy", "Too easy"], ["hard", "Too hard"], ["small", "Not epic enough"], ["goofy", "Goofy"], ["ugly", "Ugly"],
	["bug", "Broken"], ["love", "Love it, keep it"]]
const ALSO := {"camera": "cam", "cutscene": "cut", "scene": "cut", "fight": "fi", "power": "pow", "puzzle": "puz", "objective": "obj", "marker": "obj",
	"goal": "obj", "character": "char", "place": "env", "building": "env", "buildings": "env", "sound": "snd", "music": "snd", "more": "+", "less": "-",
	"blocked": "block", "spins": "spin", "floating": "float", "floats": "float", "clipping": "clip", "clips": "clip", "boring": "bore", "broken": "bug", "confusing": "lost"}
## for the list that is sorted by area (docs/FEEDBACK.md)
const AREA := {"cam": "Movement and camera", "cut": "Story and text", "fi": "Fighting and bosses", "boss": "Fighting and bosses", "pow": "Fighting and bosses",
	"puz": "Objectives and map", "obj": "Objectives and map", "map": "Objectives and map", "char": "Models and textures", "env": "Models and textures", "snd": "Sound"}


static func _in(list: Array, w: String) -> bool:
	return list.any(func(q): return q[0] == w)


static func full(w: String) -> String:
	for q in WHAT + WRONG:
		if q[0] == w:
			return q[1]
	return w


static func empty() -> Dictionary:
	return {"about": [], "ruins": false, "fun": 0}


## "about" is a list of {what, wrong: [], words}: each word for what it is about begins a new one.
static func read(text: String) -> Dictionary:
	var out := empty()
	var now := {}
	var fresh := true ## short words are taken here; after the first free word only ", cam" begins anew
	var after := false ## the word before ended with a comma
	var parts := text.replace("\n", " , ").replace(",", " , ").replace(";", " , ").split(" ", false)
	var i := -1
	while i + 1 < parts.size():
		i += 1
		var raw := parts[i]
		if raw == ",":
			after = true
			continue
		var w := raw.to_lower().trim_suffix(".").trim_suffix(":")
		var loud := w.ends_with("!")
		w = w.trim_suffix("!")
		w = ALSO.get(w, w)
		var starts := _in(WHAT, w)
		if fresh or after and starts:
			if loud and w == "":
				out.ruins = true
				continue
			if w == "fun" and i + 1 < parts.size() and _ten(parts[i + 1]) > 0:
				out.fun = _ten(parts[i + 1])
				i += 1
				after = false
				continue
			if starts or _in(WRONG, w):
				if starts or now.is_empty():
					now = {"what": w if starts else "", "wrong": [], "words": ""}
					out.about.append(now)
				if not starts and not w in now.wrong:
					now.wrong.append(w)
				out.ruins = out.ruins or loud
				fresh = true
				after = false
				continue
		if raw == "!" and i == parts.size() - 1:
			out.ruins = true
			continue
		if now.is_empty():
			now = {"what": "", "wrong": [], "words": ""}
			out.about.append(now)
		now.words += (", " if after and now.words != "" else " " if now.words != "" else "") + raw
		fresh = false
		after = false
	return out


static func _ten(w: String) -> int:
	w = w.get_slice("/", 0).trim_suffix(".").trim_suffix("!")
	return int(w) if w.is_valid_int() and int(w) >= 1 and int(w) <= 10 else 0


static func short(n: Dictionary) -> String:
	var out := []
	for a in n.about:
		var one: Array = ([a.what] if a.what != "" else []) + a.wrong + (["!"] if n.ruins and out.is_empty() else [])
		out.append(" ".join(one + ([a.words] if a.words != "" else [])))
	if out.is_empty() and n.ruins:
		out.append("!")
	return ("fun %d%s" % [n.fun, " " if not out.is_empty() else ""] if n.fun > 0 else "") + ", ".join(out)


## The same for people: "Camera: too far, turns too much (at the bridge)".
static func says(n: Dictionary) -> String:
	var out := []
	if n.fun > 0:
		out.append("Fun to play: %d of 10" % n.fun)
	for a in n.about:
		var wrong := ", ".join(a.wrong.map(func(w): return full(w).to_lower()))
		var t: String = full(a.what) if a.what != "" else ""
		if wrong != "":
			t += ": " + wrong if t != "" else wrong.left(1).to_upper() + wrong.substr(1)
		if a.words != "":
			t += (": " if wrong == "" else ". ") + a.words if t != "" else a.words
		out.append(t)
	if n.ruins:
		out.append("RUINS THE LEVEL")
	return ". ".join(out)


static func is_empty(n: Dictionary) -> bool:
	return n.about.is_empty() and not n.ruins and n.fun == 0


## A button was pressed: the short word comes into the note, or goes out of it.
static func press(n: Dictionary, w: String) -> void:
	if w == "!":
		n.ruins = not n.ruins
		return
	var last: Dictionary = n.about[-1] if not n.about.is_empty() else {}
	if _in(WHAT, w):
		for a in n.about:
			if a.what == w:
				if a.words == "":
					n.about.erase(a)
				else:
					a.what = ""
					a.wrong = []
				return
		if not last.is_empty() and (last.what == "" or last.wrong.is_empty() and last.words == ""):
			last.what = w
		else:
			n.about.append({"what": w, "wrong": [], "words": ""})
		return
	if last.is_empty():
		last = {"what": "", "wrong": [], "words": ""}
		n.about.append(last)
	if w in last.wrong:
		last.wrong.erase(w)
		if last.what == "" and last.wrong.is_empty() and last.words == "":
			n.about.erase(last)
	else:
		last.wrong.append(w)


static func lit(n: Dictionary, w: String) -> bool:
	if w == "!":
		return n.ruins
	if _in(WHAT, w):
		return n.about.any(func(a): return a.what == w)
	return not n.about.is_empty() and w in n.about[-1].wrong


## The older words for the same, so that every list can be sorted.
static func verdict(n: Dictionary) -> String:
	var all: Array = []
	for a in n.about:
		all += a.wrong
	if all.any(func(w): return w in ["bug", "float", "clip"]):
		return "Broken"
	if all == ["love"]:
		return "Good"
	return "Bad" if n.ruins or all.any(func(w): return not w in ["love", "+", "-"]) else "Idea" if not n.about.is_empty() else ""


static func area(n: Dictionary) -> String:
	for a in n.about:
		if AREA.has(a.what):
			return AREA[a.what]
	return ""


# ------------------------------------------------------------------ the files
## Every note that is kept, the newest first.
static func all(dir: String) -> Array:
	var out := []
	if not DirAccess.dir_exists_absolute(dir):
		return out
	var names := Array(DirAccess.get_files_at(dir)).filter(func(f): return f.begins_with("note_") and f.ends_with(".json"))
	names.sort()
	names.reverse()
	for f in names:
		var got: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(f)))
		if got is Dictionary:
			got.id = f.trim_suffix(".json")
			out.append(got)
	return out


static func line(n: Dictionary) -> String:
	if n.has("about"):
		return says({"about": n.about, "ruins": n.get("ruins", false), "fun": int(n.get("fun", 0))})
	var old := ". ".join([n.get("verdict", ""), n.get("area", ""), n.get("words", "")].filter(func(q): return q != ""))
	return old if old != "" else "A picture without words"


static func put(dir: String, n: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(dir)
	var path := dir.path_join(str(n.id) + ".json")
	var text := JSON.stringify(n, "\t", false)
	var f := FileAccess.open(path + ".part", FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.close()
	if FileAccess.get_file_as_string(path + ".part") != text: # the disk is full: the old note stays as it is
		DirAccess.remove_absolute(path + ".part")
		return false
	if DirAccess.rename_absolute(path + ".part", path) != OK:
		return false
	tell(dir)
	return true


static func drop(dir: String, id: String) -> void:
	for f in DirAccess.get_files_at(dir):
		if f == id + ".json" or f == id + ".jpg" or f.begins_with(id + "__"): # its other pictures
			DirAccess.remove_absolute(dir.path_join(f))
	tell(dir)


## "My notes.txt": all of them, level by level, to be read without the game.
static func tell(dir: String) -> void:
	var by := {}
	for n in all(dir):
		var name_ := str(n.get("level_name", "?"))
		if not by.has(name_):
			by[name_] = []
		by[name_].push_front(n)
	var f := FileAccess.open(dir.path_join("My notes.txt"), FileAccess.WRITE)
	if f == null:
		return
	f.store_line("NOTES ON THE GAME, level by level. The pictures of a note have its name.\r\n")
	for name_ in by:
		f.store_line("== %s ==\r" % name_)
		for n in by[name_]:
			var at: Array = n.get("pin", n.get("place", [0, 0, 0]))
			var extra := []
			if n.get("thing", "") != "":
				extra.append("at: " + n.thing)
			if n.get("objective", "") != "":
				extra.append("goal: " + n.objective)
			if n.has("camera_wanted"):
				extra.append("shows the camera as it should be")
			f.store_line("- %s\r\n    %s, place %d %d %d%s, version %s, %s\r" % [line(n), str(n.get("when", "")).replace("T", " "), at[0], at[1], at[2], "".join(extra.map(func(q): return ", " + q)), n.get("version", "?"), n.id])
		f.store_line("\r")
	f.close()
