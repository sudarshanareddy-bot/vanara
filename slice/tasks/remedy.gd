class_name SliceRemedy
extends SliceTask
## The step "remedy": the healer names a medicine, the land gives what is in it.
## The screen leads to the plants one after the other; at the healer's stone he
## grinds them; then he lays the medicine on the wounds of those who wait.
##   makes: the id of a medicine in craft/craft.json. healer: a look, at `area`.
##   hurt: [[x, z, turn], ...] the wounded. plants: planted for it, [kind, x, z, tall].
##   says: what the healer says when he comes, `learns` when it is ground.
## What he learns here he can make anywhere afterwards, out of the satchel.

const GRIND := 2.2

var _men: Array[SliceVanara] = []
var _healer: SliceVanara
var _stone: Node3D
var _pestle: Node3D
var _well: Array = []
var _ground_up := false
var _said := false


func first() -> Dictionary:
	return {"goal": "Make the salve", "makes": "salve", "healer": "elder", "name": "Sushena", "hurt": [], "plants": [], "says": "", "learns": "", "thanks": ""}


func plant(level: SliceLevel) -> void:
	d.trees = d.trees + d.plants.filter(func(p): return not p[0] in ["k_banana", "k_banana2"])
	super(level)
	for p in d.plants:
		if p[0] in ["k_banana", "k_banana2"]:
			lv._mm_add(p[0], _ground(p[1], p[2]), p[3], p[1] * 2.0)
	d.clear.append([d.area[0], d.area[1], 4.5])


func build() -> void:
	super()
	var at := _at(d.area)
	_stone = SliceProps.make("mortar", true)
	add_child(_stone)
	_stone.position = at
	_pestle = _stone.get_child(_stone.get_child_count() - 1)
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.42, 0.34), 0.0, at.y - 0.3, at.y + 0.5)


func start() -> void:
	super()
	_well.clear()
	_ground_up = done
	_said = done
	for m in _men:
		m.queue_free()
	_men.clear()
	if is_instance_valid(_healer):
		_healer.queue_free()
	_healer = _one(d.healer, "e8dcc8", _at(d.area) + Vector3(0.3, 0, 1.15), PI, "Fixing_Kneeling")
	for i in d.hurt.size():
		var q: Array = d.hurt[i]
		var m := _one(["runner", "worker2", "runner"][i % 3], ["d8b080", "c09868", "b8a088"][i % 3], _at(q), deg_to_rad(q[2]) if q.size() > 2 else 0.0, "Idle_Hurt" if done else "")
		_men.append(m)
		if not done:
			_lies(m)
		else:
			m.play_clip("Idle", 0.1)


func _one(look: String, tint: String, at: Vector3, yaw: float, clip: String) -> SliceVanara:
	var n := SliceVanara.new()
	n.set_meta("who", PolyGame.of_crowd("runner", "", hash(at.round())) if clip != "Fixing_Kneeling" else "healer" if look == "runner" else look)
	add_child(n)
	n.setup(look if SliceVanara.LOOKS.has(look) else "runner", Color(tint))
	n.position = Vector3(at.x, lv.height_at(at.x, at.z), at.z)
	n.rotation.y = yaw
	if clip != "":
		n.play_clip(clip, 0.1)
	return n


func _lies(m: SliceVanara) -> void:
	if m.anim.has_animation("Wounded"): # he sits on the ground, a hand on his side, and breathes
		m.play_clip("Wounded", 0.0)
		return
	m.play_action("Death_A", 1.0, 0.0)
	m.anim.seek(m.anim.current_animation_length - 0.02, true)
	m.anim.pause()
	m.action_left = 1e9
	m.eyes.active = false


func _recipe() -> Dictionary:
	return lv.bag.recipe(d.makes)


## What is still missing from the satchel: [[good, has, needs], ...]
func missing() -> Array:
	var out := []
	var r := _recipe()
	for g in r.needs:
		if lv.bag.has(g) < lv.bag.cost(r, g):
			out.append([g, lv.bag.has(g), lv.bag.cost(r, g)])
	return out


func goals() -> Array:
	if done or waits():
		return []
	if not entered:
		return [_at(d.area)] # to the healer himself, who then says what he needs
	if _ground_up:
		var left := range(_men.size()).filter(func(i): return not i in _well)
		left.sort_custom(func(a, b): return _men[a].position.distance_squared_to(lv.hero.position) < _men[b].position.distance_squared_to(lv.hero.position))
		return left.slice(0, 1).map(func(i): return _men[i].position)
	var need := missing()
	if need.is_empty():
		return [_at(d.area)]
	var n := _plant_with(need[0][0])
	return [n.at] if not n.is_empty() else [_at(d.area)]


## The plant he needs, up to its crown.
func top_of(goal: Vector3) -> float:
	for n in lv.grove.trees:
		if n.at.distance_to(goal) < 0.1:
			return n.at.y + n.tall
	return -INF


func _plant_with(good: String) -> Dictionary:
	var best := {}
	var least := INF
	for n in lv.grove.trees:
		if n.ripe and lv.grove.info(n).gives.has(good):
			var far: float = n.at.distance_to(lv.hero.position)
			if far < least:
				least = far
				best = n
	return best


func tick(dt: float) -> bool:
	if done:
		return false
	var h := lv.hero
	var at := _at(d.area)
	if not entered:
		if h.position.distance_to(at) > 4.8 and h.position.distance_to(_at(d.entry)) > 2.2: # near enough to hear him: only then the signs lead on to the plants
			if d.main:
				lv.hud.objective(d.goal)
			return d.main
		_enter()
	if not _said and h.position.distance_to(at) < 5.0:
		_said = true
		if d.says != "":
			lv.hud.say(d.name, d.says, 5.0, _healer)
	if _ground_up:
		return _tend(dt)
	var need := missing()
	if not need.is_empty():
		var g: Array = need[0]
		var book: Dictionary = SliceBag.read()
		lv.hud.objective("Gather %s    %d / %d" % [str(book.goods[g[0]].name).to_lower(), g[1], g[2]])
		var n := _plant_with(g[0])
		if not n.is_empty() and n.at.distance_to(h.position) < 5.0 and lv.tip == "":
			lv.tip = "%s: step up to it" % lv.grove.info(n).name # the button works only within his reach
		return true
	lv.hud.objective("Grind it at the healer's stone")
	if h.position.distance_to(at) < 2.3 and h.mover.grounded():
		if _held("Grind the " + str(_recipe().name).to_lower(), at, dt, GRIND):
			_grind()
		elif _hold > 0.0:
			_kneel()
			_pestle.position = Vector3(sin(_hold * 9.0) * 0.07, 0.62 + absf(sin(_hold * 11.0)) * 0.07, cos(_hold * 9.0) * 0.07)
			h.look.reach_to(_pestle.global_position + Vector3(0, 0.12, 0), 1.0, 0.06)
			if fposmod(_hold, 0.3) < dt:
				lv.audio.play_at("step", at, -6.0, 1.7)
				SliceBits.of(lv).throw("leaf", 3, _pestle.global_position, {"spread": 50.0, "speed": [0.8, 1.8], "fall": 7.0, "life": [0.4, 0.7], "size": [0.03, 0.06], "colours": [Color(0.4, 0.62, 0.2), Color(0.25, 0.45, 0.14)]})
	return true


func _grind() -> void:
	var r := _recipe()
	for g in r.needs: # there is enough for everybody who lies here, and one for the road
		lv.bag.d.goods[g] = maxi(0, lv.bag.has(g) - lv.bag.cost(r, g))
	_ground_up = true
	lv.hero.salves = lv.hero.max_salves
	lv.progress.want()
	SliceFx.burst(lv, _at(d.area) + Vector3(0, 0.8, 0), "gold", Vector3.UP, 0.6)
	lv.audio.tone("bell", -8.0, 1.2)
	lv.hud.note("New medicine", str(r.name), str(r.lore) + " " + str(r.tell), 5.0)
	if d.learns != "":
		lv.hud.say(d.name, d.learns, 5.0, _healer)


func _tend(dt: float) -> bool:
	var h := lv.hero
	lv.hud.objective("Lay it on their wounds    %d / %d" % [_well.size(), _men.size()])
	for i in _men.size():
		var m := _men[i]
		if i in _well or h.position.distance_to(m.position) > 2.2:
			continue
		if _held("Lay the salve on the wound", m.position, dt, 1.2):
			_well.append(i)
			_rises(m)
		elif _hold > 0.0:
			_kneel()
			h.look.reach_to(m.position + Vector3(0, 0.45, 0) + (h.position - m.position).normalized() * 0.25, 1.0, 0.1)
		break
	if _well.size() == _men.size():
		if d.thanks != "":
			lv.hud.say(d.name, d.thanks, 4.5, _healer)
		_finish()
		return false
	return true


func _kneel() -> void:
	var h := lv.hero
	if h.action != "Fixing_Kneeling":
		h.play_action("Fixing_Kneeling", 1.0, 0.2)
		h.action_left = 99.0


## He gets up again when he lets go or is done.
func _let_go() -> void:
	super()
	if lv.hero.action == "Fixing_Kneeling":
		lv.hero.stop_action()


func _rises(m: SliceVanara) -> void:
	SliceFx.burst(lv, m.position + Vector3(0, 0.6, 0), "gold", Vector3.UP, 0.9)
	lv.audio.tone("bell", -6.0, 1.0 + 0.12 * _well.size())
	lv.hero.bhakti = minf(lv.hero.max_bhakti, lv.hero.bhakti + 8.0)
	m.action_left = 0.0
	m.action = ""
	m.anim.play()
	m.play_clip("Fixing_Kneeling", 0.5, 0.6)
	m.eyes.active = true
	m.eyes.at = lv.hero.position + Vector3(0, 1.5, 0)
	get_tree().create_timer(1.1).timeout.connect(func() -> void:
		if is_instance_valid(m):
			m.play_clip("Idle", 0.5))
