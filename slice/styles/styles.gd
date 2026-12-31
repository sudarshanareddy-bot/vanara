class_name SliceStyles
extends Node3D
## The ways to play (Veera, Dhanvin, Bhakta): what he has learned, what he may learn, and how he earns it.
## Names, words and prices are in tree.json. The moves themselves: veera.gd, dhanvin.gd, bhakta.gd.
## Lessons come from fights and finds (feat), flowers only from devotion. The gods' gifts have nothing to do with this.

const FILE := "res://slice/styles/tree.json"
const SHAPE := {"feats": [], "points": 0, "known": [], "flowers": 0, "told": 0, "fed": false}

static var book: Dictionary = {}

var lv: SliceLevel
var d: Dictionary
var veera: SliceVeera
var dhanvin: SliceDhanvin
var bhakta: SliceBhakta
var _broken := 0 ## camps already counted


static func read() -> Dictionary:
	if book.is_empty():
		book = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	return book


static func move(id: String) -> Dictionary:
	for m in read().moves:
		if m.id == id:
			return m
	return {}


static func way(id: String) -> Dictionary:
	for w in read().ways:
		if w.id == id:
			return w
	return {}


func setup(level: SliceLevel) -> void:
	lv = level
	name = "Styles"
	read()
	d = SliceSave.part("styles", SHAPE)
	veera = SliceVeera.new(self)
	dhanvin = SliceDhanvin.new(self)
	bhakta = SliceBhakta.new(self)


## A journey begins, or goes on.
func begin() -> void:
	d = SliceSave.part("styles", SHAPE)
	if lv.playground: # everything may be tried there, and nothing of it is kept
		d = d.duplicate(true)
	if not d.fed: # what he did before there were lessons counts too
		d.fed = true
		for id in SliceSave.data.get("levels", {}):
			if int(SliceSave.data.levels[id].get("done", 0)) > 0:
				_count("level:" + str(id), int(book.feats.level) + int(book.feats.big_camp))
	_broken = lv.camps_broken.size()
	d.flowers = maxi(d.flowers, _flowers_open())
	d.told = lessons() + int(d.flowers) # a new game is not greeted with old news


func clear() -> void:
	veera.clear()
	dhanvin.clear()
	bhakta.clear()
	_broken = 0


# ------------------------------------------------------------------ earning
## Something worth a lesson. It counts once in his life.
func feat(kind: String, what: String) -> void:
	if not lv.progress.keeps or lv.plan.mine or not lv.hero.me.get("gifts", true):
		return
	if _count("%s:%s/%s" % [kind, lv.plan.id, what], int(book.feats[kind])):
		lv.progress.want()


## A step of the level is done: was it a fight? (slice/mission.gd, slice/tasks/task.gd)
func step_over(m: Dictionary) -> void:
	var kind := fight(m)
	if kind != "":
		feat(kind, "step_" + str(m.id))


static func fight(m: Dictionary) -> String:
	if not m.get("type", "") in ["fight", "sneak", "defend"]:
		return ""
	return "big_camp" if (m.get("guards", []) as Array).size() >= 4 else "camp"


func _count(id: String, worth: int) -> bool:
	if id in d.feats:
		return false
	d.feats.append(id)
	d.points += worth
	return true


## So many feats the lesson number n (from 1) asks for, all before it included.
static func asks(n: int) -> int:
	var q: Array = read().need
	var all := 0
	for i in n:
		all += int(q[0]) if i == 0 else int(q[1]) + int(q[2]) * (i - 1)
	return all


func lessons() -> int:
	var n := 0
	while int(d.points) >= asks(n + 1):
		n += 1
	return n


## 0 to 1: how far to the next lesson.
func share() -> float:
	var n := lessons()
	return clampf(float(int(d.points) - asks(n)) / (asks(n + 1) - asks(n)), 0.0, 1.0)


func _flowers_open() -> int:
	return (book.flowers as Array).filter(func(n): return int(lv.devotion.d.points) >= int(n)).size()


## Lessons or flowers he has not used yet.
func unused(coin: String) -> int:
	if lv.playground:
		return 9
	var n: int = d.flowers if coin == "flower" else lessons()
	for id in d.known:
		var m := move(id)
		if not m.is_empty() and way(m.way).coin == coin:
			n -= int(m.cost)
	return n


# ------------------------------------------------------------------ learning
func knows(id: String) -> bool:
	return id in d.known


## Has he learned it, and is it Angada who is played? This is what the moves ask.
func has(id: String) -> bool:
	return id in d.known and lv.hero.me.get("gifts", true)


func count(way_id: String) -> int:
	return d.known.filter(func(id): return move(id).get("way", "") == way_id).size()


## Why he cannot learn it now, in plain words; "" when he can.
func bar(id: String) -> String:
	var m := move(id)
	var w := way(m.way)
	if knows(id):
		return "You know this"
	if not book.mix and not d.known.is_empty() and count(m.way) == 0:
		return "You have chosen another way"
	if m.has("after") and not (m.after as Array).any(func(a): return knows(a)):
		return "First learn " + " or ".join((m.after as Array).map(func(a): return move(a).name))
	if m.has("many") and count(m.way) < int(m.many):
		return "First learn %d other moves of %s" % [m.many, w.name]
	if m.has("wants") and not lv.devotion.has(m.wants) and not lv.playground:
		return SliceDevotion.plain("Keep doing good deeds, like lighting lamps and keeping promises, until they give you the Rama Nama shield").replace("the Shield of", "the shield of")
	var lacks := int(m.cost) - unused(w.coin)
	if lacks > 0:
		if w.coin == "flower":
			return "%s more, from good deeds" % ("One flower" if lacks == 1 else "Two flowers")
		return "%s more, from fights and finds" % ("One lesson" if lacks == 1 else "Two lessons")
	return ""


func learn(id: String) -> bool:
	if bar(id) != "":
		return false
	d.known.append(id)
	if id == "d_release" and not lv.bag.made("bow"):
		lv.bag.d.made.append("bow")
		lv.bag.arm()
	if move(id).get("wants", "") != "" and lv.playground and not lv.devotion.has(move(id).wants):
		lv.devotion.d.powers.append(move(id).wants)
	lv.progress.want()
	return true


## He may forget everything and choose anew, but not in the middle of a fight.
func forget() -> bool:
	if d.known.is_empty() or not lv.bag.calm():
		return false
	d.known.clear()
	clear()
	_broken = lv.camps_broken.size()
	lv.progress.want()
	return true


## Can he do it at this moment? "" or what is missing.
func ready_(id: String) -> String:
	var m := move(id)
	var h := lv.hero
	if m.has("with") and not h.weapon in m["with"]:
		var names: Array = (m["with"] as Array).filter(func(w): return w in h.weapons()).map(func(w): return str(SliceMoves.KIT[w].name).to_lower())
		if names.is_empty():
			return "You do not have the weapon for it"
		return "Take the %s in your hand" % (names[0] if names.size() == 1 else ", ".join(names.slice(0, -1)) + " or " + names[-1])
	if m.get("lotus", 0) > 0 and h.bhakti < float(m.lotus):
		return "The lotus is not full enough yet"
	return ""


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	while _broken < lv.camps_broken.size():
		var g: String = str(lv.camps_broken[_broken])
		_broken += 1
		if g == "boss":
			feat("boss", "boss")
		else:
			feat("big_camp" if (lv.plan.camps.get(g, {}).get("guards", []) as Array).size() >= 4 else "camp", g)
	var open := _flowers_open()
	if open > int(d.flowers):
		d.flowers = open
	var n := lessons() + int(d.flowers)
	if n > int(d.told):
		var first := int(d.told) == 0
		d.told = n
		var says := "Open the pause menu and choose Your way." if first else "You can learn a new move under Your way."
		if unused("flower") > 0 or unused("lesson") > 0:
			lv.devotion._news.append({"kicker": "Your way", "title": "A new move to learn", "says": says})
		lv.progress.want()
	veera.tick(dt)
	dhanvin.tick(dt)
	bhakta.tick(dt)


# ------------------------------------------------------------------ what the hero asks (hero.gd)
## Another blow in place of this one.
func swap(id: String) -> String:
	return dhanvin.swap(veera.swap(id))


## How fast his blows are.
func haste() -> float:
	return veera.haste()


## A blow of his has landed. True: it was something else altogether.
func landed(c: Dictionary) -> void:
	veera.landed(c)
	bhakta.landed(c)


## How much harder this one is hit.
func share_of(e: SliceDemon, c: Dictionary) -> float:
	return dhanvin.share_of(e, c)


## Everybody he could strike, within r of a place.
func near(at: Vector3, r: float) -> Array[SliceDemon]:
	var out: Array[SliceDemon] = []
	for e in lv.demons:
		if is_instance_valid(e) and not e.dead and e.visible and not e.look.has("friend") and not e.state in ["dormant", "emerge", "blink", "turn"] and e.global_position.distance_to(at) < r + e.radius:
			out.append(e)
	return out
