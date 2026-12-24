class_name SliceCampaign
## The order of the journey. Every level of the game has a "number" in its file
## (as in the story: the prologue is 1, Kishkindha's groves 3, the war 65 and up).
## After one comes the next that is built, so a level can be added at any time.

static var _all: Array = []


## [{id, number, chapter, name}], in the order they are played.
static func all() -> Array:
	if _all.is_empty():
		for id in SlicePlan.list():
			if id.begins_with("my_"):
				continue
			var d: Dictionary = SlicePlan.open(id).d
			if d.number > 0:
				_all.append({"id": id, "number": int(d.number), "chapter": int(d.chapter), "name": d.name})
		_all.sort_custom(func(a, b): return a.number < b.number)
	return _all


## The level after this one: "" after the last.
static func after(id: String) -> String:
	var n := 0
	for l in all():
		if l.id == id:
			n = l.number
	if n > 0:
		for l in all():
			if l.number > n:
				return l.id
	return ""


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
