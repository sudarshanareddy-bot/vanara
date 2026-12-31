class_name SliceBhakta
extends RefCounted
## Bhakta, the devoted one: lights of devotion, gathering wave, the shield answers, circle of light, tree of light, the great wave.
## His devotion is the strength: everything here takes from the lotus (hero.bhakti).

const LIGHT := 5.0 ## of the lotus for one light
const EVERY := 0.26 ## seconds between two lights
const HARM := 14.0
const FILLS := 3.0 ## of the lotus a second, by itself
const TAP := 0.2 ## a shorter press is the Wave
const WIDE := 4.0
const STAYS := 12.0
const TREE := 25.0
const PULL := 0.36

var s: SliceStyles
var tree_t := 0.0 ## a tree of light has just been sent
var circle := {} ## {at, left, node}
var lights: Array[Dictionary] = []
var _press := -1.0 ## how long the button is held
var _next := 0.0
var _pull := {} ## the wave that draws them in: {at, t, great}
var _answered := 0.0


func _init(styles: SliceStyles) -> void:
	s = styles


func clear() -> void:
	for l in lights:
		if is_instance_valid(l.node):
			l.node.queue_free()
	lights.clear()
	_end_circle()
	_pull = {}
	_press = -1.0


func tick(dt: float) -> void:
	var h := s.lv.hero
	tree_t = maxf(0.0, tree_t - dt)
	_answered = maxf(0.0, _answered - dt)
	if s.has("b_lights") and not h.dead and _press < TAP:
		h.bhakti = minf(h.max_bhakti, h.bhakti + FILLS * dt)
	if not circle.is_empty():
		_tick_circle(dt)
	if not _pull.is_empty():
		_tick_pull(dt)
	_tick_lights(dt)
	if h.dead or not h.input_enabled:
		_press = -1.0


# ------------------------------------------------------------------ the lights
## The Wave's button. True: it was dealt with here.
func button(dt: float) -> bool:
	if not s.has("b_lights"):
		return false
	var h := s.lv.hero
	if Input.is_action_just_pressed("s_power"):
		_press = 0.0
		_next = 0.0
	if _press < 0.0:
		return true
	if not Input.is_action_pressed("s_power"):
		if _press < TAP:
			h.bhakti_wave()
		elif h.action == "Spell_Simple_Shoot":
			h.stop_action()
		_press = -1.0
		return true
	_press += dt / maxf(Engine.time_scale, 0.01)
	if _press < TAP or h.attacking() or h.dodge_t > 0.0 or h.mover.plunging or not h.finishing.is_empty():
		return true
	_next -= dt
	if _next <= 0.0:
		_next = EVERY
		_send(h)
	return true


func _price() -> float:
	return LIGHT * (0.5 if in_circle() else 1.0)


func _send(h: SliceHero) -> void:
	if h.bhakti < _price():
		s.lv.hud.toast("The lotus is empty for now", true)
		_next = 1.0
		return
	var e := _mark(h)
	h.bhakti -= _price()
	var way := h.forward()
	if e:
		way = ((e.position - h.position) * Vector3(1, 0, 1)).normalized()
	elif not s.lv.using_pad:
		way = ((s.lv.aim_point() - h.position) * Vector3(1, 0, 1)).normalized()
	if way.length() > 0.5 and h.mover.grounded():
		h.facing = atan2(way.x, way.z)
		h.aim = way
	if h.mover.grounded() and h.action != "Spell_Simple_Shoot":
		h.play_action("Spell_Simple_Shoot", 1.5, 0.08)
	var side := h.global_basis.x * (0.7 if lights.size() % 2 else -0.7)
	light(h.global_position + Vector3(0, 1.45, 0) + way * 0.5, way * 9.0 + side * 5.0 + Vector3.UP * 3.0, e, HARM)


## Whom he means: the one he has marked, or the nearest to where he aims.
func _mark(h: SliceHero) -> SliceDemon:
	if s.lv.mark.on():
		return s.lv.mark.foe
	var way: Vector3 = (s.lv.aim_point() - h.position) * Vector3(1, 0, 1)
	if s.lv.using_pad or way.length() < 0.3:
		way = h.forward()
	var best: SliceDemon = null
	var least := INF
	for e in s.near(h.position, 17.0):
		var to := (e.position - h.position) * Vector3(1, 0, 1)
		var cost := to.length() + rad_to_deg(way.angle_to(to)) * 0.08
		if cost < least and s.lv.world.sees(h.global_position + Vector3(0, 1.5, 0), e.global_position + Vector3(0, e.tall() * 0.6, 0)):
			least = cost
			best = e
	return best


func light(from: Vector3, vel: Vector3, e: SliceDemon, harm: float) -> void:
	var n := Node3D.new()
	var m := MeshInstance3D.new()
	var b := SphereMesh.new()
	b.radius = 0.12
	b.height = 0.24
	b.radial_segments = 10
	b.rings = 5
	m.mesh = b
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(2.8, 2.0, 0.8)
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(m)
	n.add_child(SliceStreak.tail(1.5, 0.13, Color(2.0, 1.2, 0.4, 0.7)))
	s.lv.add_child(n)
	n.global_position = from
	lights.append({"node": n, "vel": vel, "e": e, "harm": harm, "t": 0.0})
	s.lv.audio.play_at("bell", from, -15.0, 1.9 + randf() * 0.3)


func _tick_lights(dt: float) -> void:
	for l in lights.duplicate():
		var n: Node3D = l.node
		l.t += dt
		var p := n.global_position
		var e = l.e
		if not is_instance_valid(e) or e.dead or not e in s.lv.demons:
			l.e = null
			e = null
			if l.t < 1.5:
				for o in s.near(p, 7.0): # the one it was meant for is gone: the next
					l.e = o
					break
		if l.e:
			var to: Vector3 = l.e.global_position + Vector3(0, l.e.tall() * 0.6, 0) - p
			if to.length() < 0.45 + l.e.radius:
				_strikes(l, l.e, p)
				continue
			l.vel = (l.vel as Vector3).lerp(to.normalized() * 19.0, 1.0 - exp(-(3.0 + 14.0 * l.t) * dt))
		n.global_position = p + l.vel * dt
		var way: Vector3 = (l.vel as Vector3).normalized()
		n.look_at(n.global_position + way, Vector3.UP if absf(way.y) < 0.95 else Vector3.RIGHT) # the tail streams behind
		if l.t > 2.2 or l.t > 0.25 and s.lv.world.solid(n.global_position):
			SliceFx.burst(s.lv, p, "gold", Vector3.UP, 0.3)
			n.queue_free()
			lights.erase(l)


func _strikes(l: Dictionary, e: SliceDemon, p: Vector3) -> void:
	lights.erase(l)
	l.node.queue_free()
	var was := e.hp
	e.take_hit(l.harm * randf_range(0.9, 1.1) / SliceDifficulty.of("endure"), s.lv.hero.global_position, 0.7, "", 4.0)
	s.lv.damage_number(e.global_position + Vector3(0, e.tall() * 0.86, 0), maxf(was - e.hp, 1.0), false)
	s.lv.spark(p, 0.8)
	SliceFx.burst(s.lv, p, "gold", Vector3.UP, 0.4)
	s.lv.audio.play_at("hit%d" % (randi() % 3), p, -8.0, 1.5)


# ------------------------------------------------------------------ the wave
## The lotus gives the Wave its strength. Returns what it takes of it.
func wave_cost() -> float:
	var h := s.lv.hero
	return h.max_bhakti if s.has("b_great") and h.bhakti >= h.max_bhakti - 0.5 else 40.0


## The Wave goes out from here. True: it is done here, in its own time.
func wave(at: Vector3, great: bool) -> bool:
	if s.has("b_gather"):
		_pull = {"at": at, "t": 0.0, "great": great}
		SliceGround.spread(s.lv, at, 11.0 if not great else 14.0, Color(1.5, 1.0, 0.38), 0.12, PULL, 0.1, true)
		s.lv.audio.play("bell", -6.0, 0.0)
		return true
	if great:
		_great(at)
		return true
	return false


func _tick_pull(dt: float) -> void:
	_pull.t += dt
	var at: Vector3 = _pull.at
	for e in s.near(at, 14.0 if _pull.great else 11.0):
		if e.heavy() or e.kind == "brute" or e.group == "boss" or e.state == "launched":
			continue
		var to := (at - e.position) * Vector3(1, 0, 1)
		if to.length() > 2.2:
			var q: Vector3 = s.lv.world.walk(e.position, e.position + to.normalized() * minf(26.0 * dt, to.length() - 2.2), e.radius).p
			q.y = s.lv.world.floor_at(q + Vector3(0, 0.8, 0), 0.0, false).y
			if absf(q.y - e.position.y) < 1.2: # not off a ledge
				e.position = q
	if _pull.t >= PULL:
		var great: bool = _pull.great
		_pull = {}
		if great:
			_great(at)
		else:
			s.lv.wave_out(at)


func _great(at: Vector3) -> void:
	var lv := s.lv
	var h := lv.hero
	for e in s.near(at, 14.0): # before the Wave throws them: who is badly hurt kneels
		if e.heavy() or e.kind in ["spy", "brute"] or e.group == "boss" or e.look.is_empty() or e.seized:
			e.take_hit(110.0 / SliceDifficulty.of("endure"), at, 4.0, "down", 45.0)
			continue
		e.hp -= 60.0 / SliceDifficulty.of("endure")
		if e.hp <= e.max_hp * 0.5 and lv.stage == "roam":
			e.hp = maxf(e.hp, 1.0)
			lv.devotion.gives_up(e)
		else:
			e.hp = maxf(e.hp, 1.0)
	lv.wave_out(at)
	SliceGround.spread(lv, at, 14.0, Color(1.7, 1.2, 0.5), 0.7, 0.9, 0.2, true)
	SliceFx.burst(lv, h.position + Vector3(0, 3.0, 0), "blessing", Vector3.DOWN, 2.0)


# ------------------------------------------------------------------ the shield
## Something struck the shield from there.
func answer(from: Vector3) -> void:
	if not s.has("b_answer") or _answered > 0.0:
		return
	_answered = 0.12
	var h := s.lv.hero
	var way := ((from - h.global_position) * Vector3(1, 0, 1)).normalized()
	var best: SliceDemon = null
	var least := INF
	for e in s.near(h.position, 26.0): # the one it came from: along that line
		var to := (e.position - h.position) * Vector3(1, 0, 1)
		var cost := to.length() * 0.15 + rad_to_deg(way.angle_to(to)) * 0.2
		if cost < least:
			least = cost
			best = e
	if best:
		light(h.global_position + Vector3(0, 1.0, 0) + way * 1.3, way * 14.0 + Vector3.UP * 2.0, best, HARM * 1.6)


func raised() -> void:
	if not s.has("b_circle"):
		return
	_end_circle()
	var h := s.lv.hero
	var n := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2.ONE * WIDE * 2.0
	n.mesh = q
	var m := SliceFx.ring_mat(Color(1.0, 0.72, 0.28), 0.1)
	m.set_shader_parameter("thick", 0.05)
	m.set_shader_parameter("fill", 0.12)
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.lv.add_child(n)
	n.global_position = h.position + Vector3(0, 0.1, 0)
	var g: Vector2 = s.lv.world.grad(h.position.x, h.position.z)
	var up := Vector3(-g.x, 1.0, -g.y).normalized()
	n.global_basis = Basis(Quaternion(Vector3.UP, up)) # it lies on the slope
	circle = {"at": h.position, "left": STAYS, "node": n, "mat": m}


func in_circle() -> bool:
	return not circle.is_empty() and s.lv.hero.position.distance_to(circle.at) < WIDE


func _tick_circle(dt: float) -> void:
	circle.left -= dt
	if circle.left <= 0.0:
		return _end_circle()
	circle.mat.set_shader_parameter("alpha", clampf(circle.left, 0.0, 1.0) * (0.85 + 0.15 * sin(circle.left * 3.0)))
	var h := s.lv.hero
	if in_circle() and not h.dead:
		h.hp = minf(h.max_hp, h.hp + 3.5 * dt)
		if randf() < dt * 5.0:
			SliceFx.burst(s.lv, h.position + Vector3(randf_range(-1, 1), 0.2, randf_range(-1, 1)), "gold", Vector3.UP, 0.2)


func _end_circle() -> void:
	if not circle.is_empty() and is_instance_valid(circle.node):
		circle.node.queue_free()
	circle = {}


# ------------------------------------------------------------------ the tree of light
func landed(c: Dictionary) -> void:
	var h := s.lv.hero
	var dv := s.lv.devotion
	if not s.has("b_tree") or dv.shield.left <= 0.0 or float(c.get("charge", 0.0)) < 0.95 or not h.weapon in h.MACES or h.bhakti < TREE:
		return
	h.bhakti -= TREE
	tree_t = 0.2
	dv.hurl(h, {"dmg": 55.0})
	var gold := StandardMaterial3D.new()
	gold.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gold.albedo_color = Color(2.0, 1.35, 0.45)
	for m in (dv._flying[-1].node as Node).find_children("*", "MeshInstance3D", true, false) + ([dv._flying[-1].node] if dv._flying[-1].node is MeshInstance3D else []):
		m.material_override = gold
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
