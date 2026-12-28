class_name SliceHandOver
extends RefCounted
## "Ready for Claude" in the level builder: puts all there is to know about a level into one folder,
## <My levels>/Ready for Claude/<name of the file>/. What lies in it: docs/MAKING-LEVELS.md, "A level from the builder".

const FOLDER := "Ready for Claude/"
const PARTS := [["shape", "The ground, as it was shaped"], ["trail", "Paths and clearings"], ["lines", "Roads and rivers along points (the points in order)"], ["plants", "Plants, as they were painted (elsewhere the jungle grows by itself)"], ["hills", "Hills"], ["ponds", "Ponds"], ["burnt", "Scorched ground"], ["boulders", "Great boulders"], ["rocks", "Mossy rocks"], ["buildings", "Buildings and caves"],
	["ruins", "Ruined houses"], ["lamps", "Lamp shrines"], ["stones", "Name stones"], ["allies", "Companions"], ["folk", "Friends"], ["camps", "Camps and rakshasas"], ["traps", "Traps"], ["loose", "Things to throw"], ["animals", "Animals"], ["tasks", "Steps of the level, in order"],
	["hides", "Hiding ferns"], ["burning", "Burning trees"], ["stakes", "War banners"], ["fallen", "Fallen vanaras"], ["pieces", "Puzzle pieces, chests, fires, boats (\"opens\": what each one opens)"], ["views", "Camera areas"], ["stacks", "Rocks in the sea"], ["courts", "Paved courts"], ["meadows", "Flower meadows"], ["props", "Goods and battle remains"], ["garlands", "Garlands"], ["lookouts", "Lookouts"], ["tides", "Where the water rises or falls"], ["hazards", "Falling rocks, lightning, arrows"]]


static func path_of(id: String) -> String:
	return SlicePlan.dir + FOLDER + id + "/"


## Writes the folder anew. `pictures`: file name -> Image. Returns where it is, "" when the disk refuses.
static func write(ed: SliceEditor, pictures: Dictionary) -> String:
	var to := path_of(SliceDesk.id)
	var text := SliceDesk.write(ed.d)
	var ok := SliceDesk.whole(text) and SliceDesk._put(to + "level.json", text) and SliceDesk._put(to + "notebook.md", SliceNotebook.as_text(ed.d)) \
		and SliceDesk._put(to + "summary.md", summary(ed, pictures))
	for f: String in pictures:
		ok = pictures[f].save_png(to + f) == OK and ok
	return to if ok else ""


static func _at(p: Vector2) -> String:
	return "(%.0f, %.0f)" % [p.x, p.y]


## What stands nearest to a place, in a word or two.
static func _near(ed: SliceEditor, t: SliceThings.Thing) -> String:
	var best: SliceThings.Thing = null
	for o: SliceThings.Thing in ed.things:
		if o != t and not o.small and o.look not in ["note", "plant"] and (best == null or o.at().distance_to(t.at()) < best.at().distance_to(t.at())):
			best = o
	return "" if best == null else ", %.0f m from: %s" % [best.at().distance_to(t.at()), best.says]


## "How wide 6 m, How high 4 m": the settings of a thing as the builder shows them.
static func _settings(t: SliceThings.Thing) -> String:
	var out := []
	for p: Dictionary in t.props:
		if not p.has("of") or p.type == "more":
			continue
		var v: Variant = p.of.get(p.at, "") if p.of is Dictionary else p.of[p.at]
		if p.type == "num":
			v = str(snappedf(float(v if v is float or v is int else 0.0), 0.01)) + p.get("unit", "")
		elif p.type == "tick":
			v = "yes" if v is bool and v else "no"
		elif str(v) == "":
			continue
		out.append("%s: %s" % [p.says, v])
	return "" if out.is_empty() else "; " + "; ".join(out)


static func summary(ed: SliceEditor, pictures: Dictionary) -> String:
	var d := ed.d
	var out := "# %s\n\nMade in the level builder, handed over %s. File: `level.json` (a whole level, `%s`).\n" % [d.name, Time.get_datetime_string_from_system(false, true).left(16), SliceDesk.id]
	out += "Places are (across, along) in metres. In `from above.png` along (+z) is up, and across (+x) is to the LEFT; the lines are 10 m apart.\n"
	if pictures.is_empty():
		out += "There are no pictures: they could not be taken.\n"
	out += "\n- Land: %s, %.0f by %.0f m, middle %s\n- Start %s\n- Light: %s, %s\n" % [d.realm, d.land.half[0] * 2.0, d.land.half[1] * 2.0, _at(Vector2(d.land.middle[0], d.land.middle[1])), _at(Vector2(d.start[0], d.start[1])), d.sky.time, d.sky.weather]
	out += SliceSurround.in_words(d)
	for q in [["intro", "Told at the beginning"], ["goal", "What the player should do"]]:
		if d[q[0]] != "":
			out += "- %s: %s\n" % [q[1], d[q[0]]]
	out += "\n## Notes on the map\n\n"
	var notes := ed.things.filter(func(t): return t.look == "note")
	for t: SliceThings.Thing in notes:
		out += "- %s %s%s\n" % [_at(t.at()), t.item.says if t.item.says != "" else "(empty)", _near(ed, t)]
	if notes.is_empty():
		out += "None.\n"
	out += _boss(d)
	for part in PARTS:
		var some := ""
		for t: SliceThings.Thing in ed.things:
			if t.key.get_slice("/", 0) == part[0] and (not t.small or part[0] == "trail" or part[0] == "lines" and not "/plus/" in t.key):
				some += "- %s %s%s\n" % [t.says, _at(t.at()), _settings(t)]
		if some != "":
			out += "\n## %s\n\n%s" % [part[1], some]
	var trees := {}
	for t in d.trees:
		trees[SliceThings._name("tree", t[0])] = trees.get(SliceThings._name("tree", t[0]), 0) + 1
	if not trees.is_empty():
		out += "\n## Trees set by hand\n\n%s\n" % ", ".join(trees.keys().map(func(k): return "%d %s" % [trees[k], k]))
	var wrong := ed.check()
	out += "\n## What the builder's own check says\n\n%s\n" % ("\n".join(wrong.map(func(q): return "- %s%s" % ["" if q.bad else "Perhaps: ", q.says])) if not wrong.is_empty() else "Nothing is wrong.")
	return out


## Who he is, what was wished for each phase, and every number that is not his usual one.
static func _boss(d: Dictionary) -> String:
	var b: Dictionary = d.boss
	if b.is_empty():
		return ""
	var out := "\n## Boss battle\n\n- %s (`slice/boss/%s.json`) at %s\n" % [SliceBossPage.name_of(b.file), b.file, _at(Vector2(b.at[0], b.at[1]))]
	for k in ["helpers", "helper", "ground", "pillars"]:
		if b.has(k):
			out += "- %s: %s\n" % [k, b[k]]
	for k in b.get("wishes", {}):
		if str(b.wishes[k]).strip_edges() != "":
			out += "- Wish for phase %d: %s\n" % [int(k) + 1, b.wishes[k]]
	if b.has("own"):
		var book := SliceBoss.read(b.file)
		var other := []
		for k in ["hp", "speed", "stages", "moves"]:
			_unlike(k, book[k], b.own[k], other)
		out += "\nChanged numbers (usual, now):\n\n%s\n" % ("\n".join(other) if not other.is_empty() else "- none")
	return out


static func _unlike(at: String, was: Variant, now: Variant, out: Array) -> void:
	if was is Dictionary and now is Dictionary:
		for k in was.merged(now):
			_unlike("%s.%s" % [at, k], was.get(k), now.get(k), out)
	elif was is Array and now is Array and was.size() == now.size() and not was.is_empty() and (was[0] is Dictionary):
		for i in was.size():
			_unlike("%s[%d]" % [at, i], was[i], now[i], out)
	elif not SliceDesk._same(was, now):
		out.append("- `%s`: %s, now %s" % [at, JSON.stringify(SliceDesk._tidy(was)), JSON.stringify(SliceDesk._tidy(now))])
