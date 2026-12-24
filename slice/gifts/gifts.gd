class_name SliceGifts
extends Node3D
## The gifts of the gods. A god lends Angada one power for a few levels; one
## button uses it. A level either begins with a gift ("gift" in its file, a
## name or a list of names) or lets him earn it (the step "gift").
##
## The powers also meet each other and his blows: water makes lightning leap,
## fire spreads in the wind, ice breaks under a heavy blow. Those states are
## kept here too (ail).
##
## A step or a boss that cares for a power listens to `used`, or has a function
## on_gift(name, from, dir, reach).

signal used(what: String, from: Vector3, dir: Vector3, reach: float)

const FILE := "res://slice/gifts/gifts.json"

static var _book := {}

var lv: SliceLevel
var have: Array = [] ## names, in the order they were given
var at := 0 ## which of them the button uses
var wait := {} ## name -> seconds until it may be used again
var burns := 0.0 ## seconds his weapon still burns (Agni)
var wings := 0.0 ## seconds he still has wings (Garuda)
var twin: Node3D
var _twin_t := 0.0
var _ails: Array = [] ## {who, what, t, tick, fx}
var _made: Array = [] ## {box, node, t}: ice and raised stone
var _held: Array = [] ## {who, t, y, fx}: hanging in the sea
var _wing_fx: Node3D
var _fire_fx: Node3D
var _hold_t := -1.0
var silent := false ## the gods do not answer


static func book() -> Dictionary:
	if _book.is_empty():
		_book = (load(FILE) as JSON).data
	return _book


static func title(id: String) -> String:
	return book()[id].name


func setup(level: SliceLevel) -> void:
	lv = level


## A journey begins or goes on: what does he hold?
func begin() -> void:
	clear()
	have = []
	var first: Variant = lv.plan.d.gift
	for g in first if first is Array else [first]:
		if book().has(g):
			have.append(g)
	for m in lv.missions:
		if m.done and m.d.type == "gift":
			grant(m.d.gives, false)
	at = 0


func grant(id: String, tell := true) -> void:
	if not id in have:
		have.append(id)
	at = have.find(id)
	wait[id] = 0.0
	if tell:
		lv.hud.toast("[s_gift]  " + book()[id].does)


## This gift and no other: when the gods stand by and hand him one after another.
func lend(id: String) -> void:
	clear()
	have = [id]
	at = 0
	wait[id] = 0.0
	lv.audio.play("bell", -6.0)
	lv.hud.toast("%s lends you a hand.   [s_gift]  %s" % [book()[id].god, book()[id].does])


func now() -> String:
	return have[at] if at < have.size() else ""


func col(id := now()) -> Color:
	return SliceRealm.col(book()[id].col) if id != "" else Color.WHITE


## 0 just used, 1 ready.
func ready_share() -> float:
	var id := now()
	return 1.0 - clampf(wait.get(id, 0.0) / float(book()[id].again), 0.0, 1.0) if id != "" else 0.0


func clear() -> void:
	silent = false
	burns = 0.0
	wings = 0.0
	_drop_twin()
	for m in _made.duplicate():
		_unmake(m)
	for h in _held:
		if is_instance_valid(h.fx):
			h.fx.queue_free()
	_held.clear()
	for a in _ails:
		if is_instance_valid(a.fx):
			a.fx.queue_free()
	_ails.clear()
	for n in [_wing_fx, _fire_fx]:
		if is_instance_valid(n):
			n.queue_free()
	_wing_fx = null
	_fire_fx = null


# ------------------------------------------------------------------ the button
func buttons(h: SliceHero, dt: float) -> void:
	if have.is_empty():
		return
	if Input.is_action_just_pressed("s_gift"):
		_hold_t = 0.0
	if _hold_t < 0.0:
		return
	if have.size() == 1 or not Input.is_action_pressed("s_gift"):
		_hold_t = -1.0
		use(h)
		return
	_hold_t += dt / maxf(Engine.time_scale, 0.01)
	if _hold_t > 0.3: # held: the next gift
		_hold_t = -1.0
		at = (at + 1) % have.size()
		lv.audio.play("click", -6.0)
		lv.hud.toast(title(now()) + ".  " + book()[now()].does)


func use(h: SliceHero) -> bool:
	var id := now()
	if id == "" or h.dead:
		return false
	if silent:
		lv.hud.toast("The gods are silent")
		return false
	if wait.get(id, 0.0) > 0.0 and not (id == "ashvins" and twin):
		lv.audio.play("click", -16.0)
		return false
	wait[id] = float(book()[id].again)
	h.crouch(false)
	var dir := (lv.aim_point() - h.position) * Vector3(1, 0, 1)
	dir = dir.normalized() if dir.length() > 0.2 else h.forward()
	if h.mover.grounded() and not h.attacking():
		h.facing = atan2(dir.x, dir.z)
		h.play_action("Spell_Simple_Shoot", 1.7, 0.08)
	var reach: float = call("_use_" + id, h, dir)
	used.emit(id, h.position, dir, reach)
	for d in lv.demons.duplicate():
		if is_instance_valid(d) and not d.dead and d.has_method("on_gift"):
			d.on_gift(id, h.position, dir, reach)
	lv.noise(h.position, SliceSenses.FIGHT)
	return true


## Foes in front of him: nearest first.
func _before(h: SliceHero, dir: Vector3, reach: float, arc: float) -> Array:
	var out := []
	for d in lv.demons:
		if not is_instance_valid(d) or d.dead or d.state in ["dormant", "emerge", "blink"]:
			continue
		var to: Vector3 = d.position - h.position
		if absf(to.y) > 5.0:
			continue
		to.y = 0.0
		if to.length() - d.radius < reach and (to.length() < 1.2 or rad_to_deg(dir.angle_to(to)) < arc * 0.5):
			out.append(d)
	out.sort_custom(func(a, b): return a.position.distance_squared_to(h.position) < b.position.distance_squared_to(h.position))
	return out


func _blow(d: SliceDemon, dmg: float, from: Vector3, power := 1.0, effect := "", poise := 12.0) -> void:
	lv._hurt(d, {"dmg": dmg, "power": power, "effect": effect, "poise": poise, "gift": true}, 1.0, from, d.position + Vector3(0, minf(d.tall() * 0.6, 1.6), 0))


# ------------------------------------------------------------------ the ten
func _use_surya(h: SliceHero, dir: Vector3) -> float:
	const LONG := 17.0
	_streak(h.position + Vector3(0, 1.3, 0), h.position + Vector3(0, 1.0, 0) + dir * LONG, 1.1, col("surya"), 0.7)
	lv.audio.play_at("ward", h.position, 0.0, 1.5)
	for d in _before(h, dir, LONG, 26.0):
		if has(d, "wet"): # steam
			SliceFx.burst(lv, d.position + Vector3(0, 1, 0), "dust", Vector3.UP, 1.4)
			_cure(d, "wet")
			_blow(d, 20.0, h.position, 1.0, "daze", 20.0)
		_blow(d, 20.0, h.position, 0.8, "daze", 24.0)
	return LONG


func _use_indra(h: SliceHero, dir: Vector3) -> float:
	var to := lv.aim_point() - h.position
	to.y = 0.0
	var spot := h.position + (dir * clampf(to.length(), 2.0, 14.0))
	var near := _before(h, dir, 15.0, 50.0)
	if lv.using_pad and not near.is_empty():
		spot = near[0].position
	bolt(spot)
	var first: Array = lv.demons.filter(func(d): return is_instance_valid(d) and not d.dead and d.position.distance_to(spot) < 3.0 + d.radius)
	var done := []
	for d in first:
		_shock(d, done, 3)
	return h.position.distance_to(spot)


## Indra answers his grandson's slam (the lasting power, not the gift).
func thunder(at: Vector3) -> void:
	bolt(at)
	var done := []
	for d in lv.demons.duplicate():
		if is_instance_valid(d) and not d.dead and d.position.distance_to(at) < 4.5 + d.radius:
			_shock(d, done, 2)


## Lightning goes on to every wet foe within reach.
func _shock(d: SliceDemon, done: Array, more: int) -> void:
	if d in done or d.dead:
		return
	done.append(d)
	var wet := has(d, "wet")
	_blow(d, 52.0 if wet else 36.0, d.position + Vector3(0.1, 0, 0.1), 1.6, "daze", 34.0)
	if more <= 0:
		return
	for o in lv.demons.duplicate():
		if is_instance_valid(o) and not o.dead and not o in done and o.position.distance_to(d.position) < 6.5 and (wet or has(o, "wet")):
			_streak(d.position + Vector3(0, 1.2, 0), o.position + Vector3(0, 1.2, 0), 0.25, col("indra"), 0.3)
			_shock(o, done, more - 1)


## A stroke of lightning out of the sky.
func bolt(spot: Vector3) -> void:
	spot.y = lv.height_at(spot.x, spot.z)
	var p := spot + Vector3(randf_range(-3, 3), 22, randf_range(-3, 3))
	var c := col("indra")
	for i in range(1, 8):
		var q := p.lerp(spot, i / 7.0) + (Vector3(randf_range(-1.2, 1.2), 0, randf_range(-1.2, 1.2)) if i < 7 else Vector3.ZERO)
		_streak(p, q, 0.34, c, 0.34)
		p = q
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = 9.0
	l.omni_range = 16.0
	lv.add_child(l)
	l.position = spot + Vector3(0, 2.5, 0)
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, 0.4)
	tw.tween_callback(l.queue_free)
	lv.ground_impact(spot, 1.6)
	SliceFx.stain(lv, spot, 1.6, true)
	lv.audio.play_at("slam", spot, 3.0, 1.35)
	lv.audio.play_at("bolt", spot, 2.0, 0.6)


func _use_vayu(h: SliceHero, dir: Vector3) -> float:
	const LONG := 9.0
	lv.audio.play_at("swing2", h.position, 2.0, 0.5)
	if not h.mover.grounded() and h.mover.state == "air":
		h.mover.vel.y = maxf(h.mover.vel.y, 11.5)
		h.mover.lift = 0.45
		SliceFx.burst(lv, h.position, "leaves", Vector3.UP, 1.2)
	for i in 3:
		_streak(h.position + Vector3(0, 0.6 + i * 0.5, 0) + dir, h.position + Vector3(0, 0.8 + i * 0.6, 0) + dir.rotated(Vector3.UP, (i - 1) * 0.35) * LONG, 0.5, Color(0.85, 1.0, 0.95, 0.5), 0.45)
	SliceFx.burst(lv, h.position + dir * 2.0 + Vector3(0, 0.5, 0), "leaves", dir + Vector3.UP * 0.3, 1.6)
	SliceFx.burst(lv, h.position + dir * 3.0, "dust", dir, 1.4)
	var hit := _before(h, dir, LONG, 90.0)
	var fire: bool = hit.any(func(d): return has(d, "fire"))
	for d in hit:
		if fire: # the wind carries it from one to the next
			ail(d, "fire", 5.0)
		_blow(d, 12.0, h.position, 3.0, "down", 30.0)
	return LONG


func _use_agni(h: SliceHero, _dir: Vector3) -> float:
	burns = 9.0
	SliceFx.burst(lv, h.position + Vector3(0, 1, 0), "embers", Vector3.UP, 1.6)
	lv.audio.play_at("ward", h.position, 0.0, 0.7)
	if not is_instance_valid(_fire_fx):
		_fire_fx = SliceFx.fire(0.45)
		h.add_child(_fire_fx)
	for d in _before(h, h.forward(), 3.2, 360.0):
		ail(d, "fire", 4.0)
		_blow(d, 10.0, h.position, 1.6)
	lv.loose.burn(h.position + h.forward() * 1.6, 1.3, 3.0)
	return 3.2


func _use_ashvins(h: SliceHero, _dir: Vector3) -> float:
	if twin: # change places
		var there := twin.position
		twin.position = h.position
		h.position = lv.world.collide(there, 0.5).p
		h.mover.place(h.position)
		SliceFx.burst(lv, there + Vector3(0, 1, 0), "gold", Vector3.UP, 1.0)
		SliceFx.burst(lv, twin.position + Vector3(0, 1, 0), "gold", Vector3.UP, 1.0)
		wait.ashvins = 0.8
		return 0.0
	var v := SliceVanara.new()
	lv.add_child(v)
	v.setup("hanuman", Color(1.7, 1.25, 0.5))
	v.position = h.position
	v.facing = h.facing
	twin = v
	_twin_t = 24.0
	var l := OmniLight3D.new()
	l.light_color = col("ashvins")
	l.light_energy = 1.6
	l.omni_range = 5.0
	l.position.y = 1.4
	v.add_child(l)
	SliceFx.burst(lv, h.position + Vector3(0, 1, 0), "gold", Vector3.UP, 1.5)
	lv.audio.play_at("ward", h.position, 0.0, 1.2)
	return 0.0


func _drop_twin() -> void:
	if is_instance_valid(twin):
		SliceFx.burst(lv, twin.position + Vector3(0, 1, 0), "gold", Vector3.UP, 1.0)
		twin.queue_free()
	twin = null


## The twin strikes with him.
func struck(h: SliceHero, c: Dictionary) -> void:
	if twin == null or c.get("gift", false):
		return
	var best: SliceDemon = null
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and not d.state in ["dormant", "emerge", "blink"] and d.position.distance_to(twin.position) < 3.2 + d.radius and (best == null or d.position.distance_to(twin.position) < best.position.distance_to(twin.position)):
			best = d
	(twin as SliceVanara).play_action("Sword_Regular_A", 1.6, 0.05)
	if best:
		var to := best.position - twin.position
		(twin as SliceVanara).facing = atan2(to.x, to.z)
		_blow(best, float(c.dmg) * 0.7, twin.position, float(c.power), "", float(c.get("poise", 5.0)))
		if absf(angle_difference(atan2(h.position.x - best.position.x, h.position.z - best.position.z), atan2(-to.x, -to.z))) > 2.0:
			_blow(best, float(c.dmg) * 0.5, twin.position, 1.0) # from both sides at once


func _use_varuna(h: SliceHero, dir: Vector3) -> float:
	const LONG := 7.5
	lv.audio.play_at("ward", h.position, 1.0, 1.8)
	for d in _before(h, dir, LONG, 80.0):
		if has(d, "fire"):
			_cure(d, "fire")
		ail(d, "ice", 3.2 if not d.heavy() else 1.8)
		_blow(d, 8.0, h.position, 0.2)
	for i in 5:
		_streak(h.position + Vector3(0, 0.7, 0) + dir, h.position + Vector3(0, 0.2, 0) + dir.rotated(Vector3.UP, (i - 2) * 0.3) * LONG, 0.35, Color(0.6, 0.92, 1.0, 0.8), 0.5)
	# water before him turns to ice he can walk on
	for i in range(1, 9):
		for side in [-0.6, 0.6]:
			var p: Vector3 = h.position + dir * (i * 1.5) + dir.cross(Vector3.UP) * side
			if lv.height_at(p.x, p.z) < SliceCountry.WATER - 0.2:
				_floe(p, atan2(dir.x, dir.z))
	return LONG


func _floe(p: Vector3, turn: float) -> void:
	var y := SliceCountry.WATER
	var n := _slab(Vector3(1.5, 0.35, 1.7), Color(0.72, 0.92, 1.0, 0.82), 0.12)
	lv.add_child(n)
	n.position = Vector3(p.x, y - 0.02, p.z)
	n.rotation.y = turn + randf_range(-0.12, 0.12)
	var b := lv.world.add_box(Vector2(p.x, p.z), Vector2(0.78, 0.88), turn, y - 0.6, y + 0.14)
	_made.append({"box": b, "node": n, "t": 14.0, "ice": true})


func _slab(size: Vector3, c: Color, rough := 0.9) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	var mat := StandardMaterial3D.new()
	mat.albedo_color = c
	mat.roughness = rough
	if c.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	else:
		mat.albedo_texture = lv._tex("mossy_rock/mossy_rock_diff_1k.jpg")
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3.ONE * 0.5
	m.material_override = mat
	return m


func _use_vishvakarma(h: SliceHero, dir: Vector3) -> float:
	var p := h.position + dir * 1.9
	var floor_y: float = lv.world.floor_at(p + Vector3(0, 1.6, 0), 0.0, false).y
	var top := maxf(floor_y, h.position.y) + 1.25
	if top - lv.height_at(p.x, p.z) > 6.5 or top - floor_y < 0.4:
		wait.vishvakarma = 0.3
		return 0.0
	var tall := top - floor_y + 0.6
	var n := _slab(Vector3(1.7, tall, 1.7), Color(0.92, 0.86, 0.76))
	lv.add_child(n)
	n.position = Vector3(p.x, floor_y - tall * 0.5, p.z)
	n.rotation.y = atan2(dir.x, dir.z)
	n.create_tween().tween_property(n, "position:y", top - tall * 0.5, 0.16).set_trans(Tween.TRANS_BACK)
	var b := lv.world.add_box(Vector2(p.x, p.z), Vector2(0.85, 0.85), n.rotation.y, floor_y - 0.4, top)
	_made.append({"box": b, "node": n, "t": 26.0, "ice": false})
	var stones := _made.filter(func(m): return not m.ice)
	if stones.size() > 6:
		_unmake(stones[0])
	SliceFx.burst(lv, Vector3(p.x, floor_y, p.z), "dust", Vector3.UP, 1.5)
	lv.audio.play_at("slam", p, -2.0, 0.8)
	lv.kick(0.25)
	for d in lv.demons.duplicate():
		if is_instance_valid(d) and not d.dead and Vector2(d.position.x - p.x, d.position.z - p.z).length() < 1.5 + d.radius and absf(d.position.y - floor_y) < 1.5:
			_blow(d, 30.0, h.position, 3.0, "launch", 30.0)
	return 1.9


func _unmake(m: Dictionary) -> void:
	_made.erase(m)
	lv.world.boxes.erase(m.box)
	if is_instance_valid(m.node):
		SliceFx.burst(lv, m.node.position, "water" if m.ice else "dust", Vector3.UP, 0.6)
		m.node.queue_free()


func _use_ocean(h: SliceHero, dir: Vector3) -> float:
	var to := (lv.aim_point() - h.position) * Vector3(1, 0, 1)
	var spot := h.position + dir * clampf(to.length(), 1.0, 9.0)
	SliceFx.burst(lv, spot + Vector3(0, 1, 0), "water", Vector3.UP, 2.0)
	lv.audio.play_at("ward", spot, 1.0, 0.6)
	for b in lv.bolts: # arrows and fire stop in the air
		if b.node.position.distance_to(spot) < 6.0:
			b.life = 0.0
	for d in lv.demons.duplicate():
		if is_instance_valid(d) and not d.dead and d.position.distance_to(spot) < 4.6 + d.radius and not d.state in ["dormant", "emerge", "blink", "held"]:
			ail(d, "wet", 9.0)
			if d is SliceBoss:
				_blow(d, 14.0, h.position, 1.0, "", 30.0)
				continue
			if _held.any(func(q): return q.who == d):
				continue
			var ball := MeshInstance3D.new()
			var s := SphereMesh.new()
			s.radius = maxf(d.tall() * 0.62, 1.1)
			s.height = s.radius * 2.0
			ball.mesh = s
			var m := StandardMaterial3D.new()
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = Color(0.25, 0.7, 0.85, 0.32)
			m.roughness = 0.05
			m.rim_enabled = true
			ball.material_override = m
			lv.add_child(ball)
			_held.append({"who": d, "t": 3.6, "y": d.position.y, "fx": ball})
	return h.position.distance_to(spot)


func _use_garuda(h: SliceHero, _dir: Vector3) -> float:
	wings = 5.5
	if h.mover.grounded():
		h.mover.jump(Vector3.ZERO)
	h.mover.vel.y = 13.0
	h.mover.lift = 0.6
	h.poison = 0.0
	if not is_instance_valid(_wing_fx):
		_wing_fx = wing_pair(col("garuda"))
		h.add_child(_wing_fx)
	SliceFx.burst(lv, h.position + Vector3(0, 1, 0), "gold", Vector3.UP, 1.4)
	lv.audio.play_at("swing2", h.position, 2.0, 0.45)
	return 0.0


## Two broad wings of light, also used by the step "flight".
static func wing_pair(c: Color) -> Node3D:
	var n := Node3D.new()
	n.position = Vector3(0, 1.35, -0.22)
	for side in [-1.0, 1.0]:
		var wing := Node3D.new()
		wing.name = "L" if side < 0 else "R"
		n.add_child(wing)
		for i in 9:
			var f := MeshInstance3D.new()
			var q := BoxMesh.new()
			var long := 0.75 + 0.95 * sin((i + 1) / 9.0 * PI * 0.72)
			q.size = Vector3(0.15, 0.012, long)
			f.mesh = q
			var m := StandardMaterial3D.new()
			m.albedo_color = c.lerp(Color(1, 0.95, 0.8), i / 14.0)
			m.emission_enabled = true
			m.emission = c
			m.emission_energy_multiplier = 0.9
			f.material_override = m
			f.position = Vector3(side * (0.22 + i * 0.19), 0.24 * sin(i / 8.0 * PI), -long * 0.42)
			f.rotation.y = side * -0.11 * i
			wing.add_child(f)
	return n


static func flap(w: Node3D, t: float, much := 0.35) -> void:
	if is_instance_valid(w):
		for side in [["L", 1.0], ["R", -1.0]]:
			(w.get_node(side[0]) as Node3D).rotation.z = side[1] * (sin(t * 5.0) * much - 0.12)


func _use_kubera(h: SliceHero, dir: Vector3) -> float:
	h.dodge_t = 0.0
	h.dodge(dir)
	h.dodge_t = 0.7
	h.invuln = maxf(h.invuln, 0.8)
	lv.bag.swift = maxf(lv.bag.swift, 5.0)
	for i in 5:
		SliceFx.burst(lv, h.position + dir * i * 1.6 + Vector3(0, 1.0, 0), "gold", Vector3.UP, 1.2)
	for d in _before(h, dir, 9.0, 50.0):
		_blow(d, 24.0, h.position, 1.2, "daze", 26.0)
	lv.audio.play_at("bell", h.position, 0.0, 0.8)
	return 9.0


# ------------------------------------------------------------------ states of a foe
func has(d: SliceDemon, what: String) -> bool:
	return _ails.any(func(a): return a.who == d and a.what == what)


## fire: burns for so long; wet: lightning finds him; ice: he stands still.
func ail(d: SliceDemon, what: String, secs: float) -> void:
	if d.dead:
		return
	for a in _ails:
		if a.who == d and a.what == what:
			a.t = maxf(a.t, secs)
			return
	var fx: Node3D = null
	match what:
		"fire":
			if has(d, "wet"):
				_cure(d, "wet")
				return
			fx = SliceFx.fire(0.5, false)
			fx.position.y = d.tall() * 0.45
			d.add_child(fx)
		"ice":
			fx = _slab(Vector3(d.radius * 2.5, d.tall() * 0.96, d.radius * 2.5), Color(0.62, 0.88, 1.0, 0.42), 0.08)
			fx.position.y = d.tall() * 0.48
			fx.rotation.y = 0.5
			d.add_child(fx)
			if d is SliceBoss:
				d.strain += 30.0
			else:
				d.daze(secs)
	_ails.append({"who": d, "what": what, "t": secs, "tick": 0.4, "fx": fx})


func _cure(d: SliceDemon, what: String) -> void:
	for a in _ails.duplicate():
		if a.who == d and a.what == what:
			_ails.erase(a)
			if is_instance_valid(a.fx):
				a.fx.queue_free()


## How much harder a blow lands because of what a god has done to him.
func share(d: SliceDemon, c: Dictionary) -> float:
	if c.get("gift", false):
		return 1.0
	if has(d, "ice") and c.dmg >= 20.0:
		_cure(d, "ice")
		SliceFx.burst(lv, d.position + Vector3(0, 1, 0), "water", Vector3.UP, 2.0)
		lv.audio.play_at("hit1", d.position, 2.0, 1.7)
		lv.hud.toast("Shattered!")
		for o in lv.demons.duplicate():
			if is_instance_valid(o) and o != d and not o.dead and o.position.distance_to(d.position) < 3.2:
				_blow(o, 16.0, d.position, 1.6)
		return 1.9
	if burns > 0.0:
		ail(d, "fire", 4.0)
		return 1.2
	return 1.0


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	var real := dt / maxf(Engine.time_scale, 0.01)
	for k in wait:
		wait[k] = maxf(0.0, wait[k] - real)
	var raining: bool = lv.weather.now.get("rain", 0.0) > 0.4
	for a in _ails.duplicate():
		if not is_instance_valid(a.who) or a.who.dead:
			if is_instance_valid(a.fx):
				a.fx.queue_free()
			_ails.erase(a)
			continue
		a.t -= dt
		a.tick -= dt
		if a.what == "fire" and a.tick <= 0.0:
			a.tick = 0.5
			if a.who.hp > 4.0 or not a.who is SliceBoss:
				a.who.take_hit(3.5, a.who.position + Vector3(0.05, 0, 0), 0.0, "", 0.0)
		if a.t <= 0.0:
			if is_instance_valid(a.fx):
				a.fx.queue_free()
			_ails.erase(a)
	if raining and have.has("indra"): # everybody out here is wet
		for d in lv.demons:
			if is_instance_valid(d) and not d.dead and d.position.distance_to(lv.hero.position) < 25.0:
				ail(d, "wet", 1.0)
	for m in _made.duplicate():
		m.t -= dt
		if m.t <= 0.0 or m.ice and SliceCountry.WATER > m.box.y1 + 0.4:
			_unmake(m)
	for q in _held.duplicate():
		q.t -= dt
		if not is_instance_valid(q.who) or q.who.dead or q.t <= 0.0:
			if is_instance_valid(q.fx):
				q.fx.queue_free()
			_held.erase(q)
			if is_instance_valid(q.who) and not q.who.dead:
				_blow(q.who, 24.0, q.who.position + Vector3(0.1, 0, 0), 1.5, "down", 30.0)
				lv.ground_impact(q.who.position, 1.2)
			continue
		var up := minf(3.6 - q.t, 1.0) * 1.8
		q.who.position.y = q.y + up + sin(q.t * 4.0) * 0.12
		q.who.held_still()
		q.fx.position = q.who.position + Vector3(0, q.who.tall() * 0.5, 0)
	burns = maxf(0.0, burns - dt)
	if is_instance_valid(_fire_fx):
		_fire_fx.position = Vector3(0.45, 1.0, 0.35)
		if burns <= 0.0:
			_fire_fx.queue_free()
	_tick_wings(dt)
	if twin:
		_twin_t -= dt
		(twin as SliceVanara).tick_common(dt)
		if (twin as SliceVanara).action == "":
			(twin as SliceVanara).play_clip("Idle", 0.2)
		if _twin_t <= 0.0:
			_drop_twin()


func _tick_wings(dt: float) -> void:
	if wings <= 0.0:
		if is_instance_valid(_wing_fx):
			_wing_fx.queue_free()
			_wing_fx = null
		return
	wings -= dt
	var h := lv.hero
	flap(_wing_fx, lv.elapsed)
	if h.mover.state == "air": # held jump rises a little, else a long glide
		if Input.is_action_pressed("s_jump") and h.input_enabled and h.position.y - lv.height_at(h.position.x, h.position.z) < 9.0:
			h.mover.vel.y = move_toward(h.mover.vel.y, 4.5, dt * 30.0)
		else:
			h.mover.vel.y = maxf(h.mover.vel.y, -2.4)
	elif h.mover.grounded() and wings < 4.8:
		wings = 0.0


# ------------------------------------------------------------------ light in the air
func _streak(a: Vector3, b: Vector3, wide: float, c: Color, secs: float) -> void:
	streak(lv, a, b, wide, c, secs)


static func streak(on: Node3D, a: Vector3, b: Vector3, wide: float, c: Color, secs: float) -> void:
	if a.distance_to(b) < 0.05:
		return
	var m := MeshInstance3D.new()
	var s := CylinderMesh.new()
	s.top_radius = wide * 0.5
	s.bottom_radius = wide * 0.32
	s.height = a.distance_to(b)
	s.radial_segments = 8
	s.rings = 1
	s.cap_top = false
	s.cap_bottom = false
	m.mesh = s
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = c
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	on.add_child(m)
	m.position = (a + b) * 0.5
	var up := (b - a).normalized()
	m.basis = Basis(Quaternion(Vector3.UP, up)) if absf(up.y) < 0.999 else Basis()
	var tw := m.create_tween()
	tw.tween_property(mat, "albedo_color:a", 0.0, secs)
	tw.tween_callback(m.queue_free)
