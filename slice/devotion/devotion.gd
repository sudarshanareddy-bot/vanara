class_name SliceDevotion
extends Node3D
## Bhakti. What Angada does well makes his devotion grow; at seven steps it
## blesses him, and some steps and deeds give him a power out of the epic.
## All numbers, names and words are in path.json; this only counts, gives and
## shows. It is his own and not one journey's: it stays when a new one begins.
##
## Any part of the game tells of a good deed with one line:
##     lv.devotion.deed("free", "scout2")
## The same deed counts once in his life. A blow at someone who has laid down
## his weapon breaks the warrior's code: the lotus empties and devotion falls,
## but never below the last step he reached.

const FILE := "res://slice/devotion/path.json"
const KNOWN := 8 ## the chapter (The Bridge to Lanka) from which Rama is his god. Before it his devotion is silent: no name, no chant
## What the screen says instead before that chapter. Every text with Rama's name in it goes through plain().
const SILENT := {
	"Raise the Rama Nama shield": "Raise the shield of stillness",
	"Rama Nama shield": "Shield of stillness",
	"Chant Rama's name": "Sit in silence",
	"Rama's name, chanted": "A silent hour at an old stone",
	"Chanting Rama's name at a name stone": "Sitting in silence at an old standing stone",
	"Name stone": "Old standing stone",
	"Rama's name is cut into it. Chant it here, and Bhakti grows.": "An old bare stone with a garland. Sit here in silence, and Bhakti grows.",
	"Rama's name circles you for six seconds.": "A still light circles you for six seconds.",
	"Rama's name carries you back to the last light": "You wake at the last light",
}

static var rama_known := false ## set when a level is built
static var chapter := 0
## A note of lore with one of these words opens in the chapter that has told of it.
const TOLD := {"Rama": 2, "Hanuman": 4, "yojanas": 7, "Lanka": 7, "bridge": 8, "Garuda": 9, "Ravana's court": 9, "In the war": 10, "healing herbs": 10, "Kumbhakarna": 10}


## A text for the screen: before chapter 8 without Rama's name.
static func plain(text: String) -> String:
	if rama_known:
		return text
	if text == "The Name": # the second step of Bhakti
		return "Stillness"
	for k in SILENT:
		text = text.replace(k, SILENT[k])
	return text


## A line of lore: the ones about praying Rama's name wait until he knows him.
static func lore_of(text: String) -> String:
	if not rama_known and ("Rama's name" in text or "name of Rama" in text):
		return ""
	for word in TOLD: # what the story has not told yet stays shut
		if chapter < TOLD[word] and word in text:
			return ""
	return text

const SHAPE := {"points": 0, "level": 0, "deeds": [], "powers": [], "broken": 0, "found": {}}
const FAR := 2.7 ## how near he must stand to let somebody go
const WEAK := 0.5 ## a guard with less health than this may give up
const KNEELS := 14.0 ## seconds; then he slips away by himself

static var book: Dictionary = {}

var lv: SliceLevel
var d: Dictionary
var stones: Array[SliceNameStone] = []
var shield: SliceNameShield
var calm: SliceMeditation ## sitting still, and the Om over his head
var spared: Array[Dictionary] = [] ## rakshasas who have given up: {e, t, at, warned, gone}
var said := {} ## the last deed, for the screen: {says, good, t}
var shown := 0.0 ## the ring round the lotus, 0 to 1
var glow := 0.0
var _gives := {} ## the blessings he has, summed up
var _news: Array[Dictionary] = [] ## told when all is quiet
var _look := 0.0
var _calm := false
var _gave := {} ## camp -> how many of it have given up
var _flying: Array[Dictionary] = [] ## great trees he has hurled
var _still := 0.0 ## seconds of quiet
var _rng := RandomNumberGenerator.new()


static func read() -> Dictionary:
	if book.is_empty():
		book = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	return book


func setup(level: SliceLevel) -> void:
	lv = level
	name = "Devotion"
	read()
	_rng.seed = 5
	d = SliceSave.part("devotion", SHAPE)
	shield = SliceNameShield.new()
	add_child(shield)
	shield.setup(lv)
	calm = SliceMeditation.new()
	add_child(calm)
	calm.setup(lv)
	chapter = SliceChapters.of(lv.plan.id)
	rama_known = chapter >= KNOWN
	_sum_up()


## The name stones of this level.
func build() -> void:
	for line in lv.plan.d.stones:
		var s := SliceNameStone.new()
		add_child(s)
		s.setup(lv, line)
		stones.append(s)


# ------------------------------------------------------------------ deeds
## Something good was done. what: its own name in this level. Returns true if it
## counted, which it does only once.
func deed(kind: String, what: String, quiet := false) -> bool:
	var line: Dictionary = book.deeds[kind]
	if not quiet and kind != "chant": # a stone gives less the second time, see chant()
		_fill(line.fills)
	if not lv.hero.me.get("gifts", true): # Jatayu's deeds are not Angada's
		return false
	if lv.plan.mine or not lv.progress.keeps: # levels of his own making do not make him a saint
		return false
	var id := "%s:%s" % [kind, what if kind == "lore" else lv.plan.id + "/" + what]
	if id in d.deeds:
		return false
	d.deeds.append(id)
	if not quiet and not lv.plan.d.ending.get("quiet", false) and (kind != "lore" or said.is_empty()): # a leaf often comes with the deed itself
		said = {"says": plain(line.says), "good": true, "t": 0.0}
	if not quiet:
		glow = 1.0
	_grow(int(line.grows))
	lv.progress.want()
	return true


## Has he ever done this kind of thing? With a name: that very deed.
func did(kind: String, what := "") -> bool:
	return d.deeds.any(func(id): return id.begins_with(kind + ":") and (what == "" or id.ends_with("/" + what)))


func count(kind: String) -> int:
	return d.deeds.filter(func(id): return id.begins_with(kind + ":")).size()


func _fill(n: float) -> void:
	var h := lv.hero
	h.bhakti = minf(h.max_bhakti, h.bhakti + n)


func _grow(n: int) -> void:
	d.points += n
	while d.level < book.levels.size() and d.points >= int(book.levels[d.level].need):
		d.level += 1
		shown = 0.0
		var l: Dictionary = book.levels[d.level - 1]
		_news.append({"kicker": "Bhakti %d of %d" % [d.level, book.levels.size()], "title": l.name, "says": l.tell})
	_sum_up()
	bless()
	_give_powers()


## He struck down one who had laid down his weapon.
func _break_code() -> void:
	d.broken += 1
	d.points = maxi(d.points - int(book.broken.costs), int(book.levels[d.level - 1].need) if d.level > 0 else 0)
	lv.hero.bhakti = 0.0
	said = {"says": book.broken.says, "good": false, "t": 0.0}
	lv.hud.toast("The lotus closes. A warrior does not strike one who has yielded")
	lv.audio.play("heartbeat", 0.0, 0.0)
	lv.progress.want()


# ------------------------------------------------------------------ blessings
func _sum_up() -> void:
	_gives = {}
	for i in d.level:
		for k in book.levels[i].gives:
			_gives[k] = _gives.get(k, 0.0) + float(book.levels[i].gives[k])


## How much of this blessing he has: 0 when none.
func value(what: String) -> float:
	return _gives.get(what, 0.0) + float(d.get("found", {}).get(what, 0.0))


## Something found off the road stays with him: {"petals": 1} (extras/find.gd).
func keep(gives: Dictionary) -> void:
	if lv.plan.mine or not lv.progress.keeps:
		return
	for k in gives:
		d.found[k] = float(d.found.get(k, 0.0)) + float(gives[k])
	bless()
	lv.progress.want()


func bless() -> void:
	var h := lv.hero
	var most := 100.0 + 10.0 * value("petals")
	h.hp += maxf(most - h.max_hp, 0.0)
	h.max_hp = most
	h.mover.leap = 1.0 + value("leap")
	h.mover.swing = 1.0 + value("swing")


## 0 to 1: how far to the next step.
func share() -> float:
	if d.level >= book.levels.size():
		return 1.0
	var from: int = int(book.levels[d.level - 1].need) if d.level > 0 else 0
	return clampf(float(d.points - from) / (int(book.levels[d.level].need) - from), 0.0, 1.0)


# ------------------------------------------------------------------ powers
static func power(id: String) -> Dictionary:
	for p in read().powers:
		if p.id == id:
			return p
	return {}


func has(id: String) -> bool:
	return id in d.powers


func _earned(by: Dictionary) -> bool:
	if by.has("start"):
		return true
	if by.has("level"):
		return d.level >= int(by.level)
	if str(by.done).begins_with("level:"): # a whole level, in any journey. "once": the level that gave it in the old game
		return [by.done, by.get("once", "")].any(func(id): return int(SliceSave.data.get("levels", {}).get(str(id).substr(6), {}).get("done", 0)) > 0)
	return did("help", by.done) or lv.is_done(by.done)


func _give_powers() -> void:
	for p in book.powers:
		if not p.get("built", true) or has(p.id) or not _earned(p.by):
			continue
		d.powers.append(p.id)
		if not p.by.has("start"):
			var how: String = p.tell
			if p.id == "shield":
				how += "\nPress " + SliceUi.plain(shield_button()) if not shield_button().begins_with("Hold") else "\n" + SliceUi.plain(shield_button())
			_news.append({"kicker": "A new power", "title": p.name, "says": how})
		lv.progress.want()


## What he must do for a power, in one line.
func how(id: String) -> String:
	var by: Dictionary = power(id).by
	if by.has("level"):
		return "This needs Bhakti %d" % by.level
	if id == "tree":
		return "Its roots hold fast. Free the captive scouts to gain this strength"
	if str(by.get("done", "")).begins_with("level:"):
		return "You will learn this later in the story"
	return "You cannot do this yet"


## The button of the shield: a gamepad has none to spare, there it is the Wave's, held.
func shield_button() -> String:
	return "Hold [s_power]" if SliceKeys.pad and SliceKeys.bound("s_shield", true) == "" else "[s_shield]"


func raise_shield() -> void:
	var h := lv.hero
	if h.dead or not h.takedown.is_empty() or not h.finishing.is_empty():
		return
	if not has("shield"):
		lv.hud.toast(plain("Good deeds, like lighting lamps and keeping promises, will give you the Rama Nama shield").replace("the Shield of", "the shield of"))
		return
	var p := power("shield")
	if shield.left > 0.0:
		return
	if h.bhakti < p.cost:
		lv.hud.toast("The lotus is not full enough", true)
		return
	h.bhakti -= p.cost
	shield.raise(p.lasts)
	lv.styles.bhakta.raised()


func shield_left() -> float:
	return shield.left / float(power("shield").lasts)


## Something flies at him. True if the shield turned it into petals.
func catches(p: Vector3) -> bool:
	return shield.left > 0.0 and not lv.hero.dead and shield.catch_(p)


## What is left of a blow, after blessings and shield.
func soften(dmg: float, from: Vector3, magic: bool) -> float:
	if magic:
		dmg *= 1.0 - value("aura")
	if shield.left > 0.0:
		shield.struck(from)
		return 0.0 if magic else dmg * 0.5
	return dmg


# ------------------------------------------------------------------ the great tree
## The ground shakes as its roots tear.
func shake_them(at: Vector3) -> void:
	for e in lv.demons.duplicate():
		if is_instance_valid(e) and not e.dead and e.visible and e.state != "dormant" and e.position.distance_to(at) < 6.0:
			e.take_hit(8.0, at, 1.8, "" if e.kind == "brute" else "down", 10.0)


## It rolls away from him, broadside, and takes along whoever stands in its way.
func hurl(h: SliceHero, c: Dictionary) -> void:
	h.drop_palm()
	var way := h.forward()
	var n := lv.young_palm(SliceLevel.GREAT)
	lv.add_child(n)
	_flying.append({"node": n, "at": h.global_position + way * 1.6 + Vector3(0, 1.5, 0), "way": way, "went": 0.0, "turn": 0.0, "hit": [], "dmg": c.dmg, "puff": 0.0})
	lv.audio.play_at("swing2", h.global_position, 2.0, 0.55)
	lv.audio.play_at("growl0", h.global_position, -4.0, 0.7)
	lv.kick(0.25)
	lv.noise(h.global_position, SliceSenses.SLAM)
	_tick_trees(0.0)


func _tick_trees(dt: float) -> void:
	const HALF := 2.8
	for f in _flying.duplicate():
		var step := 16.0 * dt
		f.at += f.way * step
		f.went += step
		f.turn += dt * 9.0
		var floor_: float = lv.world.floor_at(f.at + Vector3(0, 0.6, 0), 0.6, false).y
		f.at.y = lerpf(f.at.y, floor_ + 0.85, clampf(dt * 5.0, 0, 1))
		var side: Vector3 = Vector3.UP.cross(f.way)
		var n: Node3D = f.node
		n.global_transform = Transform3D(Basis(f.way, side, f.way.cross(side)) * Basis(Vector3.UP, f.turn), f.at - side * HALF)
		f.puff -= dt
		if f.puff <= 0.0:
			f.puff = 0.07
			SliceFx.burst(lv, f.at + side * _rng.randf_range(-HALF, HALF) - Vector3(0, 0.6, 0), "dust", Vector3.UP, 0.8)
			lv.rustle(f.at + side * HALF * 0.7, 0.5)
		for e in lv.demons.duplicate():
			if not is_instance_valid(e) or e.dead or e in f.hit or not e.visible or e.state in ["dormant", "emerge", "blink"]:
				continue
			var to: Vector3 = e.global_position - f.at
			if absf(to.y) < 2.6 and absf(to.dot(f.way)) < 0.9 + e.radius and absf(to.dot(side)) < HALF + e.radius:
				f.hit.append(e)
				lv._hurt(e, {"dmg": f.dmg, "power": 3.4, "effect": "down", "poise": 60.0, "bhakti": 2.0}, 1.0, f.at - f.way * 1.5, e.global_position + Vector3(0, minf(e.tall() * 0.6, 1.5), 0))
				lv.hitstop(0.09)
				lv.kick(0.25)
		if f.went > 15.0 or f.went > 1.5 and lv.world.solid(f.at):
			_flying.erase(f)
			lv.ground_impact(f.at - Vector3(0, 0.7, 0), 1.5)
			for i in 3:
				lv.rustle(f.at + side * (i - 1) * 1.8 + Vector3(0, 0.6, 0), 1.6)
			SliceFx.burst(lv, f.at, "chips", Vector3.UP, 2.0)
			n.create_tween().tween_property(n, "position:y", n.position.y - 1.6, 1.6).set_delay(1.4)
			get_tree().create_timer(3.2).timeout.connect(func():
				if is_instance_valid(n):
					n.queue_free())


# ------------------------------------------------------------------ those who give up
## The last of a camp, badly hurt, may lay down his weapon. From then on he is
## no enemy: nothing that looks for enemies finds him.
func _watch_them() -> void:
	for e in lv.demons.duplicate():
		if is_instance_valid(e) and e.state in ["chase", "recover"] and e.hp <= e.max_hp * WEAK and _may_yield(e):
			_gave[e.group] = _gave.get(e.group, 0) + 1
			gives_up(e)


## The blow that would have killed one of the last of a camp brings him to his
## knees instead. A silent takedown, or a man flung off his feet, is past that.
func begs(e: SliceDemon) -> bool:
	if e.hits_taken < 2 or lv.stage != "roam" or e.state in ["pinned", "launched", "down"] or not e in lv.demons or not _may_yield(e):
		return false
	_gave[e.group] = _gave.get(e.group, 0) + 1
	e.hp = 1.0
	gives_up(e)
	return true


## Is he one of the last of a camp who has nobody left to call?
func _may_yield(e: SliceDemon) -> bool:
	if e.dead or not lv.plan.camps.has(e.group) or e.heavy() or e.kind in ["spy", "brute"] or e.look.is_empty() or e.seized:
		return false
	var camp: Dictionary = lv.plan.camps[e.group]
	if camp.has("more") and not e.group in lv._reinforced:
		return false
	return lv._group_left(e.group) <= int(camp.yields) + int(e.outlaw) and _gave.get(e.group, 0) < int(camp.yields) + int(e.outlaw)


func gives_up(e: SliceDemon) -> void:
	lv.demons.erase(e)
	e._leave_ground_marks()
	e._drop_spear()
	e._set_state("yields")
	e.vel = Vector3.ZERO
	e.position.y = lv.world.floor_at(e.position + Vector3(0, 0.6, 0), 0.0, false).y
	e._flare(0.0)
	if e.arrow:
		e.arrow.visible = false
	for side in e.arms:
		var w: Node3D = e.arms[side]
		w.reparent(lv)
		var at := e.position + e.forward() * 0.9 + e.forward().cross(Vector3.UP) * (0.5 if side == "R" else -0.5)
		at.y = lv.world.floor_at(at + Vector3(0, 0.6, 0), 0.0, false).y + 0.07
		var tw := w.create_tween()
		tw.tween_property(w, "global_transform", Transform3D(Basis.from_euler(Vector3(PI * 0.5, _rng.randf() * TAU, 0)).scaled(w.global_basis.get_scale()), at), 0.35).set_ease(Tween.EASE_IN)
		tw.tween_interval(24.0)
		tw.tween_callback(w.queue_free)
	e.arms.clear()
	e.play_action("Land_Hero", 0.9, 0.2)
	e.anim.seek(0.3, true)
	e.action_left = 999.0
	lv.audio.play_at("step", e.position, 0.0, 1.5)
	lv.hud.say(SliceOutlaws.name_of(e), ["Stop! I lay down my weapon.", "Enough! I yield, son of Vali."][spared.size() % 2], 4.0)
	spared.append({"e": e, "t": 0.0, "to": _room_to_kneel(e), "at": e.position, "warned": -1.0, "gone": false, "way": Vector3.ZERO})


## He staggers back and to one side first, or Angada would stand in front of him.
func _room_to_kneel(e: SliceDemon) -> Vector3:
	var h := lv.hero
	var away := (e.position - h.position) * Vector3(1, 0, 1)
	if away.length() > 2.4:
		return e.position
	var side := lv.cam.global_basis.x * Vector3(1, 0, 1)
	side = side.normalized() * (1.0 if away.dot(side) >= 0.0 else -1.0)
	var best := e.position
	for way: Vector3 in [side, -side, away.normalized()]: # the first side with room for him
		var to: Vector3 = lv.world.collide(h.position + way * 1.9 + away.limit_length(0.7), 0.5).p
		to.y = lv.world.floor_at(to + Vector3(0, 0.6, 0), 0.0, false).y
		var gap := (to - h.position) * Vector3(1, 0, 1)
		if absf(to.y - e.position.y) < 0.5 and gap.length() > 1.3:
			best = to
			break
	return best


func _tick_spared(dt: float) -> void:
	var h := lv.hero
	for s in spared.duplicate():
		var e: SliceDemon = s.e
		if not is_instance_valid(e):
			spared.erase(s)
			continue
		s.t += dt
		e.tick_common(dt)
		if s.gone:
			_runs(s, dt)
			continue
		if s.t < 0.5:
			e.position = e.position.lerp(s.to, 1.0 - exp(-9.0 * dt))
		if e.anim.current_animation_position > 0.55: # on one knee before him
			e.anim.seek(0.55, true)
			e.anim.speed_scale = 0.0
		e.turn_towards((h.position - e.position) * Vector3(1, 0, 1), dt, 5.0)
		var gap := (h.position - e.position) * Vector3(1, 0, 1)
		if gap.length() < 0.85 and gap.length() > 0.01 and absf(h.position.y - e.position.y) < 1.2 and h.mover.grounded():
			h.mover.shove(gap.normalized() * (0.85 - gap.length()))
		if s.t > KNEELS:
			_let_go(s, false)


## Nearest one kneeling before him.
func _kneeling(h: SliceHero) -> Dictionary:
	var best := {}
	for s in spared:
		if not s.gone and s.t > 0.4 and is_instance_valid(s.e) and s.e.position.distance_to(h.position) < FAR and (best.is_empty() or s.e.position.distance_to(h.position) < best.e.position.distance_to(h.position)):
			best = s
	return best


func _let_go(s: Dictionary, by_him: bool) -> void:
	var e: SliceDemon = s.e
	var h := lv.hero
	s.gone = true
	s.t = 0.0
	s.warned = -1.0
	e.stop_action()
	e.anim.speed_scale = 1.0
	if by_him:
		h.facing = atan2(e.position.x - h.position.x, e.position.z - h.position.z)
		SliceFx.burst(lv, e.position + Vector3(0, 2.4, 0), "blessing", Vector3.DOWN, 1.0)
		lv.audio.play("bell", -7.0, 0.0)
		var words: Array = book.thanks.filter(func(t): return chapter >= int(t.get("from", 0)) and chapter <= int(t.get("to", 99)))
		lv.hud.say(SliceOutlaws.name_of(e), words[_rng.randi() % words.size()].says, 5.0)
	deed("spare", str(e.get_meta("post", "someone")))
	# away from him, along the longest open way
	var most := -INF
	for i in 16:
		var way := Vector3.BACK.rotated(Vector3.UP, TAU * i / 16.0)
		var p := e.position
		var went := 0.0
		while went < 20.0:
			var q: Vector3 = lv.world.walk(p, p + way, 0.45).p
			if (q - p).dot(way) < 0.7:
				break
			p = q
			went += 1.0
		var worth := went + 8.0 * way.dot(((e.position - h.position) * Vector3(1, 0, 1)).normalized())
		if worth > most:
			most = worth
			s.way = way


func _runs(s: Dictionary, dt: float) -> void:
	var e: SliceDemon = s.e
	if s.t < 0.45: # gets to his feet
		e.play_clip("idle", 0.3)
		return
	e.turn_towards(s.way, dt, 7.0)
	e.play_clip("run", 0.2, 1.25)
	var to: Vector3 = lv.world.walk(e.position, e.position + s.way * 6.2 * dt, 0.45).p
	to.y = lv.world.floor_at(to + Vector3(0, 0.8, 0), 0.0, false).y
	e.position = to
	if s.t > 3.0 and e.position.distance_to(lv.hero.position) > 17.0 or s.t > 7.0:
		SliceFx.burst(lv, e.position + Vector3(0, 1, 0), "leaves", Vector3.UP, 0.8)
		spared.erase(s)
		e.queue_free()


## A blow of his has just landed here. Whoever kneels in its way is warned of
## once; a second blow is murder.
func struck(h: SliceHero, c: Dictionary) -> void:
	for s in spared.duplicate():
		var e: SliceDemon = s.e
		if s.gone or not is_instance_valid(e) or s.t < 1.2:
			continue
		var to := (e.position - h.position) * Vector3(1, 0, 1)
		if to.length() > minf(c.range, 4.5) + e.radius or absf(e.position.y - h.position.y) > 2.0:
			continue
		if c.shape in ["arc", "line", "slam"] and to.length() > 0.4 and h.forward().angle_to(to) > deg_to_rad(50.0):
			continue
		if lv._live_demons() > 0: # in a fight nobody can be so careful
			continue
		if s.warned < 0.0:
			s.warned = s.t
			e.flash(0.6)
			lv.hud.toast("He has laid down his weapon. A warrior does not strike him")
		elif s.t - s.warned > 0.9:
			spared.erase(s)
			lv.demons.append(e)
			e.anim.speed_scale = 1.0
			e.hp = 0.0
			e.die(to, "hurl")
			_break_code()


# ------------------------------------------------------------------ what the use button does here
func _stone(h: SliceHero) -> SliceNameStone:
	if not h.mover.grounded() or h.mover.floor_kind in ["limb", "perch"]:
		return null
	for s in stones:
		if s.position.distance_to(h.position) < SliceNameStone.REACH and (not sung(s) or h.bhakti < h.max_bhakti) and _calm:
			return s
	return null


func sung(s: SliceNameStone) -> bool:
	return did("chant", s.id)


func offer(h: SliceHero) -> String:
	if not _kneeling(h).is_empty():
		return "[s_interact]  Let him go"
	var s := _stone(h)
	return "" if s == null else plain("[s_interact]  Chant Rama's name")


func act(h: SliceHero) -> bool:
	var k := _kneeling(h)
	if not k.is_empty():
		_let_go(k, true)
		return true
	var s := _stone(h)
	if s == null:
		return false
	h._end_attack()
	h.gather = {"stone": s, "ct": 0.0, "done": false, "said": 0}
	var to := (s.position - h.position) * Vector3(1, 0, 1)
	if to.length() > 0.1:
		h.facing = atan2(to.x, to.z)
	h.play_action("Land_Hero", 1.0, 0.25)
	h.anim.seek(0.42, true)
	h.action_left = 99.0
	return true


## He sits down with crossed legs, and says the name three times.
func chant(h: SliceHero, dt: float) -> void:
	var g := h.gather
	var s: SliceNameStone = g.stone
	g.ct += dt
	PolyStance.sit(h.skel) # legs crossed, hands open on his knees
	if h.anim.current_animation_position > 0.55:
		h.anim.seek(0.55, true)
		h.anim.speed_scale = 0.0
	if not g.done and h._stick().length() > 0.5 and g.ct > 0.5:
		return lv.grove.stop(h) # he gets up again
	if g.said < 3 and g.ct > 0.55 + 0.75 * g.said:
		g.said += 1
		s.say(h.position + Vector3(0, 1.5, 0), g.said)
		lv.audio.play("bell", -13.0 + 2.0 * g.said, 0.0)
	if not g.done and g.ct > 2.75:
		g.done = true
		_fill(book.deeds.chant.fills if deed("chant", s.id) else 50.0)
		s.shine()
		SliceFx.burst(lv, h.position + Vector3(0, 0.5, 0), "gold", Vector3.UP, 1.1)
		SliceFx.burst(lv, h.position + Vector3(0, 3.2, 0), "blessing", Vector3.DOWN, 1.3)
		lv.audio.play("bell", -4.0, 0.0)
	if g.ct > 3.5 or g.done and h._stick().length() > 0.3:
		lv.grove.stop(h)


# ------------------------------------------------------------------ a journey begins, or goes on
func begin() -> void:
	d = SliceSave.part("devotion", SHAPE)
	_news.clear()
	said = {}
	_sum_up()
	for card in SliceStory.found():
		deed("lore", card, true)
	for s in stones:
		s.lit(sung(s))
	bless()
	lv.hero.hp = lv.hero.max_hp
	_give_powers()
	shown = share()
	lv.styles.begin()


## A journey from before there was devotion: what it has done counts too.
func recall() -> void:
	for l in lv.lamps:
		if l.lit:
			deed("lamp", l.id, true)
	for m in lv.missions:
		if m.done:
			deed("help", m.id, true)
	shown = share()


## He wakes again, or begins anew: nobody kneels, nothing flies.
func clear() -> void:
	for s in spared:
		if is_instance_valid(s.e):
			s.e.queue_free()
	spared.clear()
	for f in _flying:
		if is_instance_valid(f.node):
			f.node.queue_free()
	_flying.clear()
	_gave.clear()
	shield.lower()


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	var real := dt / maxf(Engine.time_scale, 0.01)
	var h := lv.hero
	shield.tick(dt)
	calm.tick(dt)
	_tick_spared(dt)
	_tick_trees(dt)
	glow = maxf(0.0, glow - real * 0.7)
	shown = move_toward(shown, share(), real * 0.5)
	if not said.is_empty():
		said.t += real
		if said.t > 4.0:
			said = {}
	_look -= dt
	if _look <= 0.0:
		_look = 0.2
		_calm = lv.bag.calm()
		if lv.hud and lv.hud.wake_line:
			lv.hud.wake_line.text = plain("Rama's name carries you back to the last light")
		_give_powers()
	if lv.stage == "roam" and not h.dead: # at once, before the next blow of a combo
		_watch_them()
	_still = _still + real if _calm and lv.stage == "roam" and spared.is_empty() else 0.0
	if _calm and value("rest") > 0.0 and not h.dead and lv.stage == "roam":
		h.hp = minf(h.max_hp, h.hp + value("rest") * dt)
	if not _news.is_empty() and _still > 1.0 and not lv.solemn() and not h.dead and h.gather.is_empty() and lv.story.talk.is_empty() and lv.hud.story_box.modulate.a < 0.05:
		_tell(_news.pop_front())


func _tell(n: Dictionary) -> void:
	var h := lv.hero
	lv.hud.note(n.kicker, plain(n.title), plain(n.says), 4.0)
	lv.audio.play("conch" if n.kicker == "A new power" else "bell", -5.0, 0.0)
	SliceFx.burst(lv, h.position + Vector3(0, 0.6, 0), "gold", Vector3.UP, 1.5)
	SliceFx.burst(lv, h.position + Vector3(0, 3.4, 0), "blessing", Vector3.DOWN, 1.6)
	glow = 1.0
