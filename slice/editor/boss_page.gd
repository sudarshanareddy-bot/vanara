class_name SliceBossPage
extends RefCounted
## The boss battle on the right of the level builder: who he is, how strong and how quick, what he does in each
## phase, who helps him and what the place round him looks like. The numbers are those of his own file
## (slice/boss/<name>.json); what is changed is kept with the level ("own" in its "boss"), never in that file.

## Those who can be fought anywhere. Kumbhakarna (climbed and tied with ropes) and Makara (a beast of the river) are
## beaten only by what stands in their own levels.
const WHO := [["vikata", "Vikata, the Smoke Captain"], ["vikata2", "Vikata come back, thicker smoke"], ["karkasha", "Karkasha, leader of the hunters"], ["karkasha2", "Karkasha in the dark yard"], ["vikarala", "Vikarala, Breaker of Gates"], ["asura", "The Asura of the Dead Forest"], ["guardian", "The Golden Guardian"],
	["seizer", "The Shadow Seizer"], ["indrajit", "Indrajit"], ["indrajit2", "Indrajit, Unseen"], ["vajradamshtra", "Vajradamshtra"], ["narantaka", "Narantaka"], ["mahaparshva", "Mahaparshva"], ["tenfaced", "The Ten-Faced Guard"],
	["shuka", "Shuka of the Borrowed Forms"]]
const PLACES := [["", "His own"], ["vikata", "Ruins"], ["asura", "Dead forest"], ["guardian", "Gold"], ["seizer", "Sea rocks"], ["indrajit", "Storm"], ["vajradamshtra", "Diamonds"], ["narantaka", "Dust"], ["indrajit2", "Black altar"], ["mahaparshva", "Gate of Lanka"], ["tenfaced", "Battlefield"], ["shuka", "The curse"]]
const HELPERS := [["warrior", "Warriors"], ["scout", "Scouts"], ["archer", "Archers"], ["brute", "Brutes"], ["ghoul", "Ghouls"]]
## what each kind of attack looks like, in a few words
const DOES := {"swing": "Swings his weapon", "slam": "Leaps and slams down", "quake": "Shakes the ground, rings run out", "rush": "Charges", "step": "Vanishes and strikes beside you", "flood": "Fills the ring with smoke",
	"coals": "Throws burning coals", "hurl": "Throws heavy things", "volley": "Shoots a volley", "lanes": "Fire runs in lines", "copies": "False copies of himself", "pull": "Drags you towards him", "summon": "Calls fighters",
	"palm": "Strikes with his hand", "stomp": "Stamps", "trample": "Walks over you"}

static var tab := "fight" ## which part of it is open


static func name_of(file: String) -> String:
	for w in WHO:
		if w[0] == file:
			return w[1]
	return file.capitalize()


## His own numbers in this level, ready to be changed: a copy of those in his file.
static func own(b: Dictionary) -> Dictionary:
	if not b.has("own"):
		var book := SliceBoss.read(b.file)
		b.own = {"hp": book.hp, "speed": book.speed, "stages": book.stages.duplicate(true), "moves": book.moves.duplicate(true)}
	return b.own


static func _now(b: Dictionary) -> Dictionary:
	return b.own if b.has("own") else SliceBoss.read(b.file)


## A slider over something that is not simply written down: `get_` reads it, `set_` writes it into his own numbers.
static func _slider(b: Dictionary, says: String, now: float, lo: float, hi: float, step: float, unit: String, set_: Callable) -> Dictionary:
	var v := {"v": now}
	var p := SliceThings.num(says, v, "v", lo, hi, step, unit)
	p.then = func(): set_.call(own(b), v.v)
	return p


static func fill(p: SliceEditorPanel, b: Dictionary) -> void:
	var ed := p.ed
	var book := _now(b)
	if tab.begins_with("phase") and int(tab.trim_prefix("phase")) >= book.stages.size():
		tab = "fight"
	var who := SliceThings.pick("Who", b, "file", WHO + ([] if WHO.any(func(w): return w[0] == b.file) else [[b.file, name_of(b.file)]]))
	who.then = func():
		b.erase("own")
		tab = "fight"
	p._prop(who)
	p._side.add_child(p._button("  Fight now  ", func(): ed.fight(), "F7: straight to him"))
	var tabs := HFlowContainer.new()
	p._side.add_child(tabs)
	var all := [["fight", "The fight"]]
	for k in book.stages.size():
		all.append(["phase%d" % k, "Phase %d" % (k + 1)])
	all += [["moves", "Attacks"], ["place", "The place"]]
	for t in all:
		var q := p._button(t[1], func():
			tab = t[0]
			p.show_thing())
		q.toggle_mode = true
		q.set_pressed_no_signal(tab == t[0])
		tabs.add_child(q)
	if tab.begins_with("phase"):
		_phase(p, b, int(tab.trim_prefix("phase")))
	elif tab == "moves":
		_moves(p, b)
	elif tab == "place":
		_place(p, b)
	else:
		_fight(p, b)
	if b.has("own"):
		p._side.add_child(p._button("Back to his normal numbers", func():
			b.erase("own")
			ed.done("boss", false)))


static func _fight(p: SliceEditorPanel, b: Dictionary) -> void:
	var book := _now(b)
	var was := SliceBoss.read(b.file)
	p._prop(_slider(b, "Health", book.hp, 300, 12000, 50, "", func(o, v): o.hp = v), false)
	p._prop(_slider(b, "How hard he hits", _share(book.moves, was.moves, "dmg"), 10, 300, 5, " %", func(o, v): _scale(o.moves, was.moves, "dmg", v)), false)
	p._prop(_slider(b, "Warning before a blow", _share(book.moves, was.moves, "wind"), 40, 250, 5, " %", func(o, v): _scale(o.moves, was.moves, "wind", v)), false)
	p._prop(_slider(b, "How fast he walks", book.speed, 0, 9, 0.1, " m/s", func(o, v): o.speed = v), false)
	var begins := SliceThings.pick("The fight begins with", {"v": str(b.get("begins", 0))}, "v", range(book.stages.size()).map(func(k): return [str(k), "Phase %d" % (k + 1)]))
	begins.then = func(): b.begins = int(begins.of.v)
	p._prop(begins, false)
	var many := {"v": float(b.get("helpers", 3))}
	var helpers := SliceThings.num("How many come when he calls", many, "v", 0, 8, 1)
	helpers.then = func(): b.helpers = many.v
	p._prop(helpers, false)
	var kind := {"v": b.get("helper", "warrior")}
	var whom := SliceThings.pick("Who comes", kind, "v", HELPERS)
	whom.then = func(): b.helper = kind.v
	p._prop(whom, false)
	p._small("In which phase he calls them is set on the page of that phase.")
	p._prop(SliceThings.text("What the player reads", b, "goal"), false)


static func _phase(p: SliceEditorPanel, b: Dictionary, k: int) -> void:
	var ed := p.ed
	var book := _now(b)
	var s: Dictionary = book.stages[k]
	if k > 0:
		p._prop(_slider(b, "Begins when his health is down to", s.from * 100.0, 5, 95, 1, " %", func(o, v):
			var above: float = o.stages[k - 1].from
			var below: float = o.stages[k + 1].from if k + 1 < o.stages.size() else 0.0
			o.stages[k].from = clampf(v / 100.0, below + 0.02, above - 0.02)), false)
	p._prop(_slider(b, "Rest between attacks", (s.pause[0] + s.pause[1]) * 0.5, 0.1, 5, 0.05, " s", func(o, v): o.stages[k].pause = [snappedf(v * 0.75, 0.01), snappedf(v * 1.25, 0.01)]), false)
	p._prop(_slider(b, "How quick his blows are", s.get("quick", 1.0) * 100.0, 50, 200, 5, " %", func(o, v): o.stages[k].quick = v / 100.0), false)
	var names := labels(book.moves)
	p._head("How often he does it")
	p._small("0: never in this phase")
	for id: String in book.moves:
		p._prop(_slider(b, names[id], s.moves.get(id, 0), 0, 10, 1, "", func(o, v):
			var m: Dictionary = o.stages[k].moves
			if v > 0:
				m[id] = v
			elif m.size() > 1: # something he must be able to do
				m.erase(id)
				if o.stages[k].get("opener", "") == id:
					o.stages[k].erase("opener")
			else:
				p.say("He must be able to do something")), false)
	var first := {"v": s.get("opener", "")}
	var opener := SliceThings.pick("What he does first", first, "v", [["", "Whatever he likes"]] + s.moves.keys().map(func(id): return [id, names[id]]))
	opener.then = func(): own(b).stages[k].opener = first.v
	p._prop(opener, false)
	var calls := {"v": s.has("calls")}
	var tick := SliceThings.tick("He calls helpers when it begins", calls, "v")
	tick.then = func():
		if calls.v:
			own(b).stages[k].calls = 3
		else:
			own(b).stages[k].erase("calls")
	p._prop(tick, false)
	if k > 0:
		var told := {"v": s.get("says", "")}
		var says := SliceThings.text("Told when it begins", told, "v")
		says.then = func(): own(b).stages[k].says = told.v
		p._prop(says, false)
	var wish := {"v": b.get("wishes", {}).get(str(k), "")}
	var want := SliceThings.text("I want him to... (a new attack, for Claude to build)", wish, "v", true)
	want.then = func():
		if not b.has("wishes"):
			b.wishes = {}
		b.wishes[str(k)] = wish.v
	p._prop(want, false)
	p._side.add_child(p._button("Add a phase after this one", func():
		var o := own(b)
		var next: Dictionary = o.stages[k].duplicate(true)
		var below: float = o.stages[k + 1].from if k + 1 < o.stages.size() else 0.0
		next.from = snappedf((o.stages[k].from + below) * 0.5, 0.01)
		next.erase("calls")
		o.stages.insert(k + 1, next)
		_shift(b, k + 1, 1)
		tab = "phase%d" % (k + 1)
		ed.done("boss", false)))
	if book.stages.size() > 1:
		p._side.add_child(p._button("Take this phase away", func():
			var o := own(b)
			o.stages.remove_at(k)
			o.stages[0].from = 1.0
			_shift(b, k, -1)
			tab = "fight"
			ed.done("boss", false)))


## Notes and the phase to begin with keep to their own phases when one comes or goes.
static func _shift(b: Dictionary, at: int, by: int) -> void:
	var out := {}
	for key: String in b.get("wishes", {}):
		var k := int(key)
		if by < 0 and k == at:
			continue
		out[str(k + by if k >= at else k)] = b.wishes[key]
	if b.has("wishes"):
		b.wishes = out
	b.begins = clampi(int(b.get("begins", 0)), 0, b.own.stages.size() - 1)


static func _moves(p: SliceEditorPanel, b: Dictionary) -> void:
	var book := _now(b)
	var was: Dictionary = SliceBoss.read(b.file).moves
	var names := labels(book.moves)
	for id: String in book.moves:
		var m: Dictionary = book.moves[id]
		p._head(names[id])
		if _first(m, "dmg") > 0.0:
			p._prop(_slider(b, "Damage", _first(m, "dmg"), 1, 100, 1, "", func(o, v): _scale({id: o.moves[id]}, was, "dmg", v / _first(was[id], "dmg") * 100.0)), false)
		if _first(m, "wind") > 0.0:
			p._prop(_slider(b, "Warning", _first(m, "wind"), 0.2, 5, 0.05, " s", func(o, v): _scale({id: o.moves[id]}, was, "wind", v / _first(was[id], "wind") * 100.0)), false)
		if m.has("open"):
			p._prop(_slider(b, "How long he is open afterwards", m.open, 0.5, 8, 0.1, " s", func(o, v): o.moves[id].open = v), false)
		p._prop(_slider(b, "Not again for", m.get("every", 0.0), 0, 60, 1, " s", func(o, v): o.moves[id].every = v), false)


static func _place(p: SliceEditorPanel, b: Dictionary) -> void:
	p._prop(SliceThings.num("Size of the ring", b, "ring", 10.0, 22.0, 0.5, " m"))
	var look := {"v": b.get("ground", "")}
	var ground := SliceThings.pick("What it looks like", look, "v", PLACES)
	ground.then = func(): b.ground = look.v
	p._prop(ground)
	var many := {"v": float(b.get("pillars", 4))}
	var pillars := SliceThings.num("Pillars to climb and hide behind", many, "v", 0, 4, 1)
	pillars.then = func(): b.pillars = many.v
	p._prop(pillars)
	p._prop(SliceThings.num("Scorched ground", b, "burnt", 0.0, 24.0, 0.5, " m"))
	p._prop(SliceThings.num("He notices you from", b, "wake", 4.0, 30.0, 0.5, " m"), false)


## Attacks in plain words; two of a kind are told apart by a number.
static func labels(moves: Dictionary) -> Dictionary:
	var out := {}
	var kinds := moves.values().map(func(m): return m.kind)
	var n := {}
	for id: String in moves:
		var kind: String = moves[id].kind
		n[kind] = n.get(kind, 0) + 1
		out[id] = DOES.get(kind, id.capitalize()) + (" %d" % n[kind] if kinds.count(kind) > 1 else "")
	return out


## The first number of that name anywhere in an attack.
static func _first(v: Variant, key: String) -> float:
	if v is Dictionary:
		if v.get(key) is float or v.get(key) is int:
			return float(v[key])
		for k in v:
			var x := _first(v[k], key)
			if x > 0.0:
				return x
	elif v is Array:
		for q in v:
			var x := _first(q, key)
			if x > 0.0:
				return x
	return 0.0


static func _share(now: Dictionary, was: Dictionary, key: String) -> float:
	var a := 0.0
	var b := 0.0
	for id in was:
		a += _first(now.get(id, {}), key)
		b += _first(was[id], key)
	return roundf(a / maxf(b, 0.01) * 20.0) * 5.0


## Sets every such number to so many per cent of what his own file says.
static func _scale(to: Variant, from: Variant, key: String, percent: float) -> void:
	if to is Dictionary and from is Dictionary:
		for k in to:
			if not from.has(k):
				continue
			if k == key and (from[k] is float or from[k] is int):
				to[k] = snappedf(from[k] * percent / 100.0, 0.01)
			else:
				_scale(to[k], from[k], key, percent)
	elif to is Array and from is Array:
		for i in mini(to.size(), from.size()):
			_scale(to[i], from[i], key, percent)
