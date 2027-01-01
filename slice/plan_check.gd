class_name SlicePlanCheck
extends RefCounted
## Reads through a level the way a careful friend would and says, in plain
## words, what will not work. The editor shows it; the checks run it on every
## level of the game. Each finding: {bad: true when it must be mended, says, at}.

var lv: SliceLevel ## as it was built from the plan
var out: Array = []


static func of(level: SliceLevel) -> Array:
	var c := SlicePlanCheck.new()
	c.lv = level
	c._all()
	return c.out


func _tell(bad: bool, says: String, at: Variant = null) -> void:
	out.append({"bad": bad, "says": says, "at": at})


func _on_land(p: Array) -> bool:
	return lv.world.rim(p[0], p[1]) < -1.0 or lv.extras.any(func(x): return x.has_method("carries") and x.carries(p[0], p[1])) # or on rock that an extra has laid into the sea


## A cage or a pen is solid itself: only other stone counts for its mark.
func _in_other_stone(at: Vector3, p: Array) -> bool:
	for b in lv.world.near_boxes(at):
		if at.y < b.y1 and at.y > b.y0 and b.c.distance_to(Vector2(p[0], p[1])) > 0.1:
			var q: Vector2 = b.local(at).abs()
			if q.x < b.h.x and q.y < b.h.y:
				return true
	return false


## Can somebody stand here, and walk here from the start?
func _reach(what: String, p: Array, must := true, own := false) -> void:
	if not _on_land(p):
		_tell(true, "%s lies outside the land" % what, p)
		return
	var at := lv.ground(p)
	var shallow: bool = lv.plan.d.ponds.any(func(q): return q[3] <= 0.4 and Vector2(q[0] - p[0], q[1] - p[1]).length() < q[2] + 0.5) # a puddle
	if lv.world.pond_at(p[0], p[1]) > 0.0 and not shallow:
		_tell(must and not lv.plan.d.playground, "%s lies in the water" % what, p)
	elif (_in_other_stone(at + Vector3(0, 1, 0), p) if own else lv.world.in_stone(at + Vector3(0, 1, 0))) and lv.extras.all(func(x): return not x.has_method("aloft") or not x.aloft(p)):
		_tell(must, "%s is inside a building or a rock" % what, p)
	elif lv.world.way(lv.plan.start, at).is_empty() and Vector2(at.x - lv.plan.start.x, at.z - lv.plan.start.z).length() > 2.0:
		_tell(false, "There is no way on foot to %s; he would have to climb, and others cannot follow" % what[0].to_lower() + what.substr(1), p)


func _all() -> void:
	var plan := lv.plan
	var d := plan.d
	if plan.trouble != "":
		return _tell(true, plan.trouble)
	if d.trail.is_empty() and lv.plan.roads.is_empty():
		_tell(false, "There is no trail yet. Paths and clearings keep the jungle open where people walk and fight")
	_reach("The start", d.start)
	for l in d.lamps:
		_reach("The lamp \"%s\"" % l.name, l.wake)
	var seen := {}
	for l in d.lamps + d.camps + lv.missions.map(func(m): return m.d):
		if seen.has(l.id):
			_tell(true, "Two things are both called \"%s\". A save could not tell them apart" % l.id, l.get("at"))
		seen[l.id] = true
	for id in plan.camps:
		var c: Dictionary = plan.camps[id]
		if c.guards.is_empty():
			_tell(true, "The camp %s has no rakshasas, so it can never be beaten" % id, c.at)
		for g in c.guards:
			_guard("A guard of camp %s" % id, g)
		if Vector2(c.at[0] - plan.start.x, c.at[1] - plan.start.z).length() < 15.0:
			_tell(false, "The camp %s is so near the start that the fight begins at once" % id, c.at)
	for m in lv.missions:
		_task(m, seen)
	for t in d.traps:
		_trap(t)
	_sky(d.sky, seen)
	for l in d.loose:
		if not SliceLoose.book.has(l[0]):
			_tell(true, "Something to throw is a \"%s\", and there is no such thing" % l[0], [l[1], l[2]])
		else:
			_reach("A " + SliceLoose.book[l[0]].name, [l[1], l[2]], false)
	var here := {}
	for l in d.allies:
		var at: Variant = l.get("at")
		if not SliceAlly.KINDS.has(l.get("who", "")):
			_tell(true, "A companion is \"%s\", and there is nobody of that name" % l.get("who", ""), at)
			continue
		var name_: String = SliceAlly.KINDS[l.who].title
		if at == null:
			if not l.has("when"):
				_tell(false, "%s comes along from the first moment, for nothing says when or where they meet" % name_)
			continue
		if here.has(l.who):
			_tell(true, "%s stands in two places. Take one away" % name_, at)
		here[l.who] = true
		_reach(name_, at)
	_pieces(d)
	if plan.boss.is_empty() and not plan.d.playground and not lv.missions.any(func(m): return m.d.main):
		_tell(true, "Nothing ends this level: mark a step as \"must be done\", or give it a boss")
	if not plan.boss.is_empty():
		_reach("The boss", plan.boss.at)
	if d.lamps.is_empty() and lv.missions.size() + d.camps.size() > 2:
		_tell(false, "There is no lamp shrine. After a fall he goes back to the start or the last step")


## Pieces that open each other, and the powers they need.
func _pieces(d: Dictionary) -> void:
	const BY := {"sunstone": "surya", "veil": "surya", "spring": "surya", "mill": "vayu", "smoke": "vayu", "boat": "vayu", "pillar": "indra", "basin": "varuna", "bed": "varuna", "root": "varuna", "bay": "ocean", "beast": "ocean"}
	var opened := {}
	var names := {}
	for x in d.pieces + d.camps + d.tasks + d.extras:
		if x is Dictionary:
			names[x.get("id", "")] = true
			for to in x.opens if x.get("opens") is Array else []: # a single word is a flag of the level's own mechanic
				opened[to] = true
	for to in opened:
		if not names.has(to):
			_tell(true, "Something opens \"%s\", and there is no such thing" % to)
	for p in d.pieces:
		var says := SliceThings._piece_name(p)
		if p.kind != "beast" and not _on_land(p.at):
			_tell(true, "%s lies outside the land" % says, p.at)
		if p.kind in ["gate", "door"] and not opened.has(p.id):
			_tell(false, "Nothing opens this: %s. Choose a plate, a lever or a camp, press Opens, and click it" % says, p.at)
		if p.kind in ["plate", "lever", "sunstone", "pillar", "mill"] and p.get("opens", []).is_empty():
			_tell(false, "This opens nothing: %s" % says, p.at)
		if d.gift is String and d.gift != "" and BY.has(p.kind) and BY[p.kind] != d.gift:
			_tell(true, "%s needs %s, and this level gives him %s" % [says, SliceGifts.title(BY[p.kind]), SliceGifts.title(d.gift)], p.at)
		if p.kind == "fire" and not p.lit and not opened.has(p.id) and d.gift is String and d.gift != "" and d.gift != "agni" and not p.get("opens", []).is_empty():
			_tell(true, "%s must be lit with Agni's fire, and this level gives him %s" % [says, SliceGifts.title(d.gift)], p.at)
		if p.kind == "beast" and not d.pieces.any(func(q): return q.kind == "bay" and Vector2(p.at[0] - q.at[0], p.at[1] - q.at[1]).length() < maxf(q.far, q.wide)):
			_tell(true, "The chained beast lies in no bay, so the sea never leaves it. Place a bay on the shore before it", p.at)
		if p.kind == "boat":
			for q in [p.at, p.to]:
				if lv.height_at(q[0], q[1]) > SliceCountry.WATER - 0.3:
					_tell(true, "The boat does not lie in water at one of its ends", q)
	for x in d.extras: # a mechanic of its own can lead to a step too
		for o in x.opens if x.get("opens") is Array else [x.get("opens", "")]:
			opened[o] = true
		for q in x.get("stops", []): # each stop of the flying chariot (sky_deck.gd)
			if q is Dictionary and q.has("opens"):
				opened[q.opens] = true
	for s in d.tasks:
		if s is Dictionary and s.type == "solve" and not opened.has(s.id):
			_tell(true, "Nothing leads to the step \"%s\", so it can never be done. Choose a piece, press Opens, and click the step" % s.get("title", ""), s.get("entry", s.area))


func _sky(s: Dictionary, seen: Dictionary) -> void:
	SliceWeather.read()
	for c in [s] + s.changes:
		for pair in [["time", "times", "hour"], ["weather", "weathers", "weather"]]:
			var word: String = c.get(pair[0], "")
			if word != "" and not SliceWeather.book[pair[1]].has(word):
				_tell(true, "The sky asks for \"%s\", and there is no such %s" % [word, pair[2]])
	for c in s.changes:
		var id: String = c.get("after", "") if c.get("after", "") != "" else c.get("at", "")
		if id == "" or id != "boss" and not seen.has(id) and not lv.plan.d.extras.any(func(x): return x.get("id", "") == id):
			_tell(true, "A change of the sky waits for \"%s\", and there is no such thing" % id)


func _trap(t: Dictionary) -> void:
	var at: Array = t.wire[0] if t.get("wire", []) else t.get("at", t.get("from", [0, 0]))
	if not SliceTraps.KINDS.has(t.kind):
		return _tell(true, "A trap is a \"%s\", and there is no such trap" % t.kind, at)
	for key in {"log": ["from", "to"], "darts": ["at", "plate"], "fire": ["at", "to"]}.get(t.kind, ["at"]):
		if not t.has(key):
			return _tell(true, "A trap (%s) does not say where its \"%s\" is" % [t.kind, key], at)
	if t.kind != "log" or t.get("wire", []):
		_reach("A trap (%s)" % t.kind, t.plate if t.kind == "darts" else at)
	for l in lv.plan.d.lamps:
		if Vector2(l.wake[0] - at[0], l.wake[1] - at[1]).length() < 4.0:
			_tell(true, "A trap (%s) lies where he wakes at the lamp \"%s\"" % [t.kind, l.name], at)


func _kind(what: String, kind: String, at: Array) -> void:
	if not SlicePlan.rakshasa(kind) in SlicePlan.RAKSHASAS.values():
		_tell(true, "%s is a \"%s\", and there is no such rakshasa" % [what, kind], at)


func _guard(what: String, g: Dictionary) -> void:
	var beat: Array = g.get("beat", [])
	if beat.is_empty():
		beat = [g.at]
	_kind(what, g.kind, beat[0])
	for p in beat:
		_reach(what, p)


## Does he have this god's power in the level?
func _power(what: String, god: String, at: Array) -> void:
	var g: Variant = lv.plan.d.gift
	var lent := lv.missions.any(func(m): return m.d.type == "gift" and m.d.gives == god)
	if g is String and g != "" and g != god and not lent:
		_tell(true, "%s needs %s, and this level gives him %s" % [what, SliceGifts.title(god), SliceGifts.title(g)], at)


func _task(m: SliceTask, seen: Dictionary) -> void:
	var d := m.d
	var what := "The step \"%s\"" % (d.title if d.title != "" else m.id)
	if d.after != "" and not seen.has(d.after) and d.after != "boss":
		_tell(true, "%s waits for \"%s\", and there is no such thing" % [what, d.after], d.entry)
	if d.after == m.id:
		_tell(true, "%s waits for itself" % what, d.entry)
	_reach(what, d.entry)
	for g in d.guards:
		_guard("A guard of " + what.substr(0, 1).to_lower() + what.substr(1), g)
	match d.type:
		"carry":
			for p in d.items:
				_reach("Something to lift in " + what.to_lower(), p)
			for p in d.to:
				_reach("A place in " + what.to_lower(), p)
			if d.items.size() < d.to.size() and not d.more:
				_tell(true, "%s has fewer things than places" % what, d.entry)
		"alike":
			for r in d.rounds:
				for p in r.at:
					_reach("Somebody in " + what.to_lower(), p)
		"line":
			_reach("One end of " + what.to_lower(), d.from)
			_reach("The other end of " + what.to_lower(), d.to)
		"remedy":
			for p in d.hurt:
				_reach("A wounded one in " + what.to_lower(), p)
			for p in d.plants:
				_reach("A herb of " + what.to_lower(), [p[1], p[2]], p[0] != "k_lotus") # lotus grows in the pond, he wades to it
		"surge":
			if lv.sea == null:
				_tell(true, "%s needs the sea: choose a sea under Land, Sea" % what, d.at)
			_power(what, "ocean", d.at)
		"span":
			if d.gaps.any(func(g): return g > 7.0):
				_power(what, d.god, d.at)
		"flight":
			if d.rings.size() < 2:
				_tell(true, "%s needs at least two rings" % what, d.entry)
		"fight":
			if d.guards.is_empty():
				_tell(true, "%s has nobody to fight" % what, d.entry)
		"marks":
			if d.by != "" and d.by != "blow":
				_power(what, d.by, d.entry)
			if d.what in ["dolphin", "boat"] and lv.sea == null:
				_tell(true, "%s needs the sea: choose a sea under Land, Sea" % what, d.entry)
			if d.marks.is_empty():
				_tell(true, "%s has nothing to touch" % what, d.entry)
			for p in d.marks:
				if p.size() < 3 or p[2] < 1.0:
					_reach("A mark of " + what.to_lower(), p, true, d.what in ["cage", "pen"])
			if d.secs > 0.0:
				var far := 0.0
				var from: Array = d.entry
				for p in d.marks:
					far += Vector2(p[0] - from[0], p[1] - from[1]).length()
					from = p
				if far / 5.6 > d.secs * 0.92:
					_tell(true, "%s cannot be run in time: %d metres need about %d seconds" % [what, far, ceili(far / 5.0)], d.entry)
		"chase":
			_kind("The runner", d.kind, d.at)
			_reach("The runner", d.at)
			if d.path.size() < 3:
				_tell(true, "%s needs a longer way to run: at least three points" % what, d.at)
			for p in d.path:
				if p.size() < 3: # a roof is reached by a leap
					_reach("The runner's way", p)
		"escort":
			_reach(str(d.name), d.at)
			if d.path.is_empty():
				_tell(true, "%s leads nowhere: give it a path" % what, d.at)
			for p in d.path:
				_reach("The way of " + str(d.name), p)
			for w in d.waves:
				for q in w.guards:
					_kind("Somebody in a wave", q[0], [q[1], q[2]])
					_reach("Somebody in a wave", [q[1], q[2]])
		"defend":
			if d.waves.is_empty():
				_tell(true, "%s has no waves, so nothing would happen" % what, d.at)
			for w in d.waves:
				for q in w:
					_kind("Somebody in a wave", q[0], [q[1], q[2]])
					_reach("Somebody in a wave", [q[1], q[2]])
