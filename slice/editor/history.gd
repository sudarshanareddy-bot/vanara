class_name SliceEditorHistory
extends RefCounted
## Says in words what is different between two states of a level: "Moved 5 warriors". For the history page of the level
## builder.

const ONE := {"shape": "ground", "lines": "road or river", "plants": "painted plants", "jots": "note", "boulders": "boulder", "folk": "friend", "trail": "path or clearing", "hills": "hill", "ponds": "pond",
	"burnt": "scorched ground", "trees": "tree", "palms": "palm", "great": "great palm", "stones": "name stone", "allies": "companion", "hides": "hiding ferns", "burning": "burning tree", "rocks": "mossy rocks",
	"buildings": "building", "ruins": "ruined house", "stakes": "war banner", "fallen": "fallen vanara", "animals": "animal", "traps": "trap", "loose": "thing to throw", "lamps": "lamp shrine", "camps": "camp", "tasks": "story step", "boughs": "tree", "pieces": "puzzle piece", "views": "camera area", "stacks": "sea rock", "courts": "paved court", "meadows": "flower meadow", "props": "thing", "garlands": "garland", "lookouts": "lookout", "tides": "change of the water", "hazards": "danger"}
const REST := {"name": "Another name", "land": "The size of the land", "sky": "The surroundings", "realm": "The kind of land", "land_look": "The kind of land", "notebook": "The notebook", "boss": "The boss battle", "might": "How hard the rakshasas are",
	"start": "Moved the start", "groves": "The wild trees", "seed": "Another jungle", "goal": "The level's words", "intro": "The level's words", "kicker": "The level's words", "ending": "The level's words", "gift": "The god's power"}
const DONE := {"raise": "raised ground", "lower": "lowered ground", "flat": "flattened ground", "smooth": "smoothed ground", "cliff": "cliff", "gorge": "gorge", "river": "river", "path": "earth road", "stone": "stone road"}


static func tell(a: Dictionary, b: Dictionary) -> String:
	var out := []
	for k in ONE:
		var was: Array = a.get(k, [])
		var now: Array = b.get(k, [])
		if JSON.stringify(was) == JSON.stringify(now):
			continue
		if k == "camps" and was.size() == now.size():
			out.append(_camps(was, now))
		elif now.size() > was.size():
			out.append("Added %s" % _many(k, now.slice(was.size())))
		elif now.size() < was.size():
			out.append("Took away %s" % _many(k, was.filter(func(x): return not now.any(func(y): return JSON.stringify(x) == JSON.stringify(y)))))
		else:
			out.append(_changed(k, was, now))
	for k in REST:
		if JSON.stringify(a.get(k)) != JSON.stringify(b.get(k)) and not REST[k] in out:
			out.append(REST[k])
	return ", ".join(out.slice(0, 3)) + (" and more" if out.size() > 3 else "") if not out.is_empty() else "A small change"


static func _changed(k: String, was: Array, now: Array) -> String:
	var other := []
	var moved := true
	for i in now.size():
		if JSON.stringify(was[i]) != JSON.stringify(now[i]):
			other.append(now[i])
			moved = moved and _settings(was[i]) == _settings(now[i])
	return "%s %s" % ["Moved" if moved else "Changed", _many(k, other)]


## Rakshasas are added, moved and changed inside their camps.
static func _camps(was: Array, now: Array) -> String:
	var a := []
	var b := []
	for i in now.size():
		a.append_array(was[i].get("guards", []))
		b.append_array(now[i].get("guards", []))
	var home := range(now.size()).any(func(i): return JSON.stringify(was[i].get("at")) != JSON.stringify(now[i].get("at")))
	if home:
		return "Moved a camp"
	if b.size() > a.size():
		return "Added %s" % ("a rakshasa" if b.size() == a.size() + 1 else "%d rakshasas" % (b.size() - a.size()))
	if b.size() < a.size():
		return "Took away %s" % ("a rakshasa" if a.size() == b.size() + 1 else "%d rakshasas" % (a.size() - b.size()))
	return _changed("guards", a, b) if JSON.stringify(a) != JSON.stringify(b) else "Changed a camp"


## All of a thing but its places: numbers with a neighbour are taken for places.
static func _settings(x: Variant) -> String:
	if x is Dictionary:
		var out := {}
		for k in x:
			if not k in ["at", "from", "to", "way", "beat", "wake", "area", "entry", "path", "wire", "plate", "peg"]:
				out[k] = x[k]
		return JSON.stringify(out)
	var i := 1 if x[0] is String else 0
	return JSON.stringify(x.slice(0, i) + x.slice(i + 2))


static func _many(k: String, list: Array) -> String:
	var word: String = ONE.get(k, "rakshasa")
	if k in ["shape", "lines"] and not list.is_empty() and list.all(func(x): return x.do == list[0].do):
		word = DONE.get(list[0].do, word)
	if not list.is_empty():
		var kinds := {}
		for x in list:
			var kind: Variant = x[0] if x is Array and x[0] is String else x.get("kind", x.get("who", "")) if x is Dictionary else ""
			kinds[str(kind)] = true
		var group: String = {"trees": "tree", "buildings": "building", "animals": "animal", "traps": "trap", "loose": "loose", "folk": "friend", "allies": "ally", "guards": "foe", "pieces": "piece"}.get(k, "")
		if kinds.size() == 1 and group != "" and kinds.keys()[0] != "":
			word = SliceThings._name(group, kinds.keys()[0])
	return word if list.size() == 1 else "%d x %s" % [list.size(), word]
