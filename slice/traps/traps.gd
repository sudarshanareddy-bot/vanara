class_name SliceTraps
extends Node3D
## Every trap in the land: those the level's file places, and those Angada
## sets himself. This is what the rest of the game talks to; what each kind
## does is in its own file. A new kind = a new file and a line in KINDS.

const KINDS := {
	"pit": preload("res://slice/traps/pit.gd"),
	"snare": preload("res://slice/traps/snare.gd"),
	"log": preload("res://slice/traps/log.gd"),
	"darts": preload("res://slice/traps/darts.gd"),
	"fire": preload("res://slice/traps/fire_line.gd"),
	"rocks": preload("res://slice/traps/rocks.gd"),
	"spikes": preload("res://slice/traps/spikes.gd"),
	"bait": preload("res://slice/traps/bait.gd"),
}
const MOST := 4 ## of his own standing at one time

var lv: SliceLevel
var all: Array[SliceTrap] = []
var _at_hand: SliceTrap ## the one whose rope he can reach
var _setting := {} ## {id, t}: he is laying one
var _n := 0
var undone := 0 ## how many he has made safe by hand


func setup(level: SliceLevel) -> void:
	lv = level
	var i := 0
	for line in lv.plan.d.traps:
		i += 1
		if KINDS.has(line.get("kind", "")):
			add(line, "%s%d" % [line.kind, i])


## Once the ways are measured: rakshasas may run over what is covered.
func settle() -> void:
	for tr: SliceTrap in all:
		if tr.d.kind == "pit":
			lv.world.open_hole(tr.at, tr.cover == null)


func add(line: Dictionary, name_: String, mine := false) -> SliceTrap:
	var tr: SliceTrap = KINDS[line.kind].new()
	tr.mine = mine
	add_child(tr)
	tr.set_up(lv, self, line, name_)
	all.append(tr)
	return tr


func by_id(name_: String) -> SliceTrap:
	for tr: SliceTrap in all:
		if tr.id == name_:
			return tr
	return null


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	var h := lv.hero
	all = all.filter(func(q): return is_instance_valid(q) and not q.is_queued_for_deletion())
	for tr: SliceTrap in all.duplicate():
		tr.t += dt
		tr.tick(dt)
		if tr.is_queued_for_deletion():
			all.erase(tr)
			continue
		var far := tr.hand().distance_to(h.position)
		var k := clampf((11.0 - far) / 2.0, 0, 1) if h.crouching and tr.state == "set" else 0.0
		tr.show_mark(k)
	_tick_setting(dt)
	_hands(dt)


## Holding E beside one makes it harmless.
func _hands(dt: float) -> void:
	var h := lv.hero
	_at_hand = null
	if h.dead or h.caught != null or not h.input_enabled or lv.loose.held or not h.mover.grounded() or h.attacking() or h.dodge_t > 0.0 or not _setting.is_empty() or lv.busy_hands(h.position):
		return
	var least := INF
	for tr: SliceTrap in all:
		var far := tr.hand().distance_to(h.position)
		if tr.say() != "" and far < tr.reach() and far < least:
			least = far
			_at_hand = tr
	if _at_hand == null:
		return
	if h._stunned() or not h._silent_prey().is_empty():
		_at_hand = null
		return
	lv.tip = "Hold [s_interact]  " + _at_hand.say()
	lv.trap_tip = lv.tip
	if Input.is_action_pressed("s_interact") and h._stick().length() < 0.3:
		if _at_hand.work == 0.0:
			h.play_action("Interact", 1.0, 0.15)
			h.action_left = _at_hand.disarm_time() + 0.2
		h.turn_towards((_at_hand.hand() - h.position) * Vector3(1, 0, 1), dt, 9.0)
		_at_hand.work += dt / _at_hand.disarm_time()
		lv.hud.hold(_at_hand.work)
		if _at_hand.work >= 1.0:
			_at_hand.work = 0.0
			h.stop_action()
			lv.audio.play_at("swing1", h.position, -6.0, 1.8)
			_at_hand.disarmed()
			undone += 1
			lv.progress.want()
	elif _at_hand.work > 0.0:
		_at_hand.work = 0.0
		h.stop_action()


## Is E spoken for by a trap here?
func near() -> bool:
	return _at_hand != null


# ------------------------------------------------------------------ what touches them
## A blow of his: center, how far it reaches.
func struck(h: SliceHero, c: Dictionary) -> void:
	var p := h.position + h.forward() * minf(c.get("range", 2.0) * 0.6, 1.8) + Vector3(0, 0.5, 0)
	for tr: SliceTrap in all.duplicate():
		tr.hit(p, 1.1 if c.shape != "slam" else 1.6, "blow")


## A shot, a stone, a log, a body flies here.
func hit_by(p: Vector3, r: float, what: String) -> bool:
	for tr: SliceTrap in all:
		if p.distance_squared_to(tr.at) < 400.0 and tr.hit(p, r, what):
			return true
	return false


# ------------------------------------------------------------------ those he sets himself
## The chosen one is laid at his feet.
func lay(h: SliceHero) -> void:
	var bag := lv.bag
	if not _setting.is_empty() or lv.loose.held or h.attacking() or not h.takedown.is_empty():
		return
	var id_: String = bag.d.trap
	if bag.traps().is_empty():
		var can := bag.recipes().filter(func(r): return r.kind == "trap" and bag.bar(r.id) == "")
		lv.hud.toast("You have no trap ready. Make one in your satchel  [s_bag]" if can else "You have no trap ready. Traps are made from vines, bamboo and stones  [s_bag]", true)
		return
	if bag.has(id_) <= 0:
		id_ = bag.traps()[0]
		bag.d.trap = id_
	if not h.mover.grounded() or h.mover.floor_kind != "land":
		return lv.hud.toast("Traps are set on open ground", true)
	var p := h.position + h.forward() * 1.2
	p.y = lv.world.floor_at(p + Vector3(0, 0.5, 0), 0.5, false).y
	if lv.world.grad(p.x, p.z).length() > 0.7 or p.y < SliceWorld.WATER + 0.2 or lv.world.collide(p, 0.6).n != Vector3.ZERO:
		return lv.hud.toast("No room for a trap here", true)
	if all.any(func(tr): return tr.state == "set" and tr.at.distance_to(p) < 1.9):
		return lv.hud.toast("Too close to another trap", true)
	h._end_attack()
	h.crouch(true)
	_setting = {"id": id_, "t": 0.0, "at": p}
	h.play_action("Farm_PlantSeed", 2.2, 0.12)
	h.action_left = 9.0


func setting() -> bool:
	return not _setting.is_empty()


func stop() -> void:
	if not _setting.is_empty():
		_setting = {}
		lv.hero.stop_action()


func _tick_setting(dt: float) -> void:
	if _setting.is_empty():
		return
	var h := lv.hero
	_setting.t += dt
	lv.hud.hold(_setting.t / 0.8)
	if h.dead or not h.mover.grounded() or h.dodge_t > 0.0:
		return stop()
	if _setting.t < 0.8:
		return
	var id_: String = _setting.id
	var p: Vector3 = _setting.at
	stop()
	lv.bag.spend(id_)
	var own := all.filter(func(tr): return tr.mine and tr.state == "set")
	if own.size() >= MOST: # the oldest gives way
		own[0].take_back(true)
	_n += 1
	var line: Dictionary = SliceBag.recipe(id_).trap.duplicate()
	line.at = [p.x, p.z]
	line.turn = rad_to_deg(h.facing)
	line.made = id_
	add(line, "mine%d" % _n, true)
	SliceFx.burst(lv, p + Vector3(0, 0.1, 0), "leaves", Vector3.UP, 0.6)
	lv.audio.play_at("step", p, -4.0, 1.3)


# ------------------------------------------------------------------ after a fall, and in the save
func clear() -> void:
	stop()
	lv.hero.caught = null
	for tr: SliceTrap in all.duplicate():
		tr.work = 0.0
		tr.hits = 0
		if tr.state == "sprung":
			if tr.mine:
				all.erase(tr)
				tr.queue_free()
			else:
				tr.reset()
				tr.go("set")


func memory() -> Array:
	return all.filter(func(tr): return not tr.mine and tr.state == "safe").map(func(tr): return tr.id)


func recall(ids: Array) -> void:
	for tr: SliceTrap in all:
		if tr.id in ids and tr.state == "set":
			tr.disarmed()
