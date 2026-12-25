class_name SliceBag
extends RefCounted
## What Angada carries and what he has made from it. The things themselves,
## and what they need, are in craft.json; this only counts, makes and uses.
## The bag is his own and not one journey's: it stays when a new one begins.

const FILE := "res://slice/craft/craft.json"
const SHAPE := {"goods": {}, "cures": {}, "made": [], "met": [], "told": [], "cure": "salve", "traps": {}, "trap": "vine_snare"}
const TRAPS := ["vine_snare", "bamboo_spikes", "rockfall", "mango_bait"]
const START := ["gada", "spear", "sling"] ## what he owns from the first

static var book: Dictionary = {}

var lv: SliceLevel
var d: Dictionary
var fresh := "" ## a weapon just made: he takes it up when the page closes
var feed: Array = [] ## [good, how many, when]: shown at the side of the screen
var mend_left := 0.0 ## health the balm still has to give
var mend_rate := 0.0
var swift := 0.0 ## seconds of quick feet left
var ward := 0.0 ## seconds of toughened skin left


static func read() -> Dictionary:
	if book.is_empty():
		book = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	return book


func _init(level: SliceLevel) -> void:
	lv = level
	read()
	d = SliceSave.part("bag", SHAPE)
	arm()


# ------------------------------------------------------------------ what he has
static func name_of(id: String) -> String:
	for part in ["goods", "medicines", "food"]:
		if book[part].has(id):
			return book[part][id].name
	return id


func has(id: String) -> int:
	if id == "salve":
		return lv.hero.salves if lv.hero else 0
	if TRAPS.has(id):
		return int(d.traps.get(id, 0))
	return int((d.cures if book.medicines.has(id) else d.goods).get(id, 0))


func most(id: String) -> int:
	if id == "salve":
		return lv.hero.max_salves
	if TRAPS.has(id):
		return 3
	return int((book.medicines if book.medicines.has(id) else book.goods).get(id, {}).get("most", 9))


func full(id: String) -> bool:
	return not book.food.has(id) and has(id) >= most(id)


## Picks something up. A hungry, wounded hero eats fruit on the spot.
func take(id: String, n := 1) -> void:
	var h := lv.hero
	if book.food.has(id):
		_heal(book.food[id].heals)
		_note(id, n)
		return
	if id == "mango" and h.hp <= h.max_hp - 8.0 and h.mend_wish() > 0.0:
		_heal(book.medicines.mango.heals)
		_note(id, n, true)
		return
	var able := could()
	var to: Dictionary = d.cures if book.medicines.has(id) else d.goods
	to[id] = mini(has(id) + n, most(id))
	_note(id, n)
	lv.progress.want()
	for r in could():
		if not r in able and not r in d.told:
			d.told.append(r)
			lv.hud.toast("You can make: %s     [s_bag]" % recipe(r).name)
			break


func _note(id: String, n: int, eaten := false) -> void:
	for f in feed:
		if f[0] == id and f[3] == eaten and f[2] < 2.0:
			f[1] += n
			f[2] = 0.0
			return
	feed.append([id, n, 0.0, eaten])
	if feed.size() > 5:
		feed.pop_front()


## The healing hand: a blessing of Bhakti.
func _more() -> float:
	return 1.0 + lv.devotion.value("cure")


## How many of a thing a recipe takes from him: a blessing can spare one.
func cost(r: Dictionary, good: String) -> int:
	return maxi(int(r.needs[good]) - int(lv.devotion.value("thrift")), 1)


func _heal(n: float) -> void:
	lv.hero.heal_left += n * _more()
	lv.audio.play("bell", -20.0)


## The first time he meets a kind of tree it is written into his book.
func meet(tree: String) -> bool:
	if tree in d.met:
		return false
	d.met.append(tree)
	return true


# ------------------------------------------------------------------ making
static func recipe(id: String) -> Dictionary:
	for r in book.recipes:
		if r.id == id:
			return r
	return {}


## The recipes to show: what cannot be found in this land yet is left out.
func recipes() -> Array:
	return book.recipes.filter(func(r): return r.needs.keys().all(func(g): return lv.grove.grows(g) or has(g) > 0))


func made(id: String) -> bool:
	return id in d.made


## Why it cannot be made now, or "" if it can.
func bar(id: String) -> String:
	var r := recipe(id)
	if made(id):
		return "Made"
	if r.has("improves") and not r.improves in SliceMoves.ORDER:
		return "Make the %s first" % recipe(r.improves).name.to_lower()
	if r.kind in ["medicine", "trap"] and full(id):
		return "You carry as many as you can"
	for g in r.needs:
		if has(g) < cost(r, g):
			return "Something is missing"
	return ""


func could() -> Array:
	return book.recipes.map(func(r): return r.id).filter(func(id): return bar(id) == "")


func make(id: String) -> bool:
	if bar(id) != "" or not calm():
		return false
	var r := recipe(id)
	for g in r.needs:
		if book.medicines.has(g):
			d.cures[g] = has(g) - cost(r, g)
		else:
			d.goods[g] = has(g) - cost(r, g)
	if r.kind == "trap":
		d.traps[id] = has(id) + int(r.get("makes", 1))
		if has(d.trap) <= 0:
			d.trap = id
	elif r.kind == "medicine":
		if id == "salve":
			lv.hero.salves += 1
		else:
			d.cures[id] = has(id) + int(r.makes)
	else:
		d.made.append(id)
		arm()
		fresh = id if r.has("weapon") else str(r.improves)
	lv.progress.want()
	return true


## No making with rakshasas at his heels.
func calm() -> bool:
	for e in lv.demons:
		if is_instance_valid(e) and not e.dead and e.state != "dormant" and not e.unaware() and e.position.distance_to(lv.hero.position) < 18.0:
			return false
	return true


## Puts what he has made on the weapon wheel.
func arm() -> void:
	SliceMoves.ORDER = START.duplicate()
	for id in d.made:
		if recipe(id).has("weapon") and SliceMoves.KIT.has(id):
			SliceMoves.ORDER.append(id)
	if lv.hero and lv.hero.arsenal and made("spikes"):
		lv.hero.arsenal.spike_the_club()


## How much his improvements add to a blow of this weapon.
func better(c: Dictionary, weapon: String) -> void:
	for id in d.made:
		var r := recipe(id)
		if r.get("improves", "") == weapon:
			c.dmg *= r.get("force", 1.0)
			if r.has("bleed"):
				c.bleed = r.bleed
			if r.has("far"):
				c.far = r.far


func spears() -> int:
	return int(recipe("javelins").spears) if made("javelins") else SliceMoves.SPEARS


# ------------------------------------------------------------------ traps
func traps() -> Array:
	return TRAPS.filter(func(id): return has(id) > 0)


func spend(id: String) -> void:
	d.traps[id] = maxi(0, has(id) - 1)
	lv.progress.want()


func give_back(id: String) -> void:
	d.traps[id] = mini(has(id) + 1, 3)
	lv.progress.want()


# ------------------------------------------------------------------ medicine
## Every medicine he has, the salve always first.
func cures() -> Array:
	return book.medicines.keys().filter(func(id): return id == "salve" or has(id) > 0)


func use(id := "") -> bool:
	var h := lv.hero
	if h.dead:
		return false
	if id == "":
		id = d.cure
		if has(id) <= 0: # what he chose is used up: whatever else heals
			for other in ["salve", "balm", "mango"]:
				if has(other) > 0:
					id = other
					break
	if id == "salve":
		return h.use_salve()
	if has(id) <= 0:
		lv.hud.toast("No medicine left", true)
		return false
	var m: Dictionary = book.medicines[id]
	if m.has("heals") and h.mend_wish() <= 0.0 or m.has("mends") and (mend_left > 0.0 or h.hp >= h.max_hp) or m.has("swift") and swift > 1.0 or m.has("ward") and ward > 1.0 or m.has("bhakti") and h.poison <= 0.0 and h.bhakti >= h.max_bhakti:
		return false
	d.cures[id] = has(id) - 1
	if m.has("heals"):
		h.heal_left += m.heals * _more()
	if m.has("mends"):
		mend_left = m.mends * _more()
		h.poison = 0.0
		mend_rate = mend_left / m.over * (1.0 + lv.devotion.value("mend"))
	if m.has("swift"):
		swift = m.swift
		h.dodge_cd = 0.0
	if m.has("ward"):
		ward = m.ward
	if m.has("bhakti"):
		h.poison = 0.0
		h.bhakti = minf(h.max_bhakti, h.bhakti + m.bhakti)
	SliceFx.burst(lv, h.global_position + Vector3(0, 1, 0), "gold", Vector3.UP, 0.4)
	lv.audio.play("bell", -14.0)
	return true


func choose(id: String) -> void:
	d.cure = id


func tick(dt: float) -> void:
	var h := lv.hero
	for f in feed.duplicate():
		f[2] += dt / maxf(Engine.time_scale, 0.01)
		if f[2] > 3.2:
			feed.erase(f)
	if h.dead:
		mend_left = 0.0
		swift = 0.0
		ward = 0.0
		return
	swift = maxf(0.0, swift - dt)
	ward = maxf(0.0, ward - dt)
	if mend_left > 0.0:
		var k := minf(mend_left, mend_rate * dt)
		mend_left -= k
		h.hp = minf(h.max_hp, h.hp + k)
	if fresh != "" and h.input_enabled and h.mover.grounded() and h.takedown.is_empty():
		h.show_off(fresh)
		fresh = ""
