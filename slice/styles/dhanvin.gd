class_name SliceDhanvin
extends RefCounted
## Dhanvin, the archer: perfect release, three at once, make room, vine spear, easy prey, rain of arrows.

const PERFECT := 0.3 ## seconds after the shine in which letting go is perfect
const REST := 10.0 ## seconds between two rains
const SNARE := 25.0 ## seconds until a new snare is tied

var s: SliceStyles
var perfect := false
var rain := 0.0 ## until it may rain again
var pours := false ## the shot under way goes up into the sky
var _shine := -1.0 ## since the draw was full
var _held := false
var _quick := 0.0 ## since his dodge: the next shot is three
var _kick := 0.0
var _tie := 0.0
var _drops: Array[Dictionary] = []
var _vines: Array[Dictionary] = []


func _init(styles: SliceStyles) -> void:
	s = styles


func clear() -> void:
	for v in _vines:
		if is_instance_valid(v.node):
			v.node.queue_free()
	_vines.clear()
	_drops.clear()
	rain = 0.0


func tick(dt: float) -> void:
	var h := s.lv.hero
	rain = maxf(0.0, rain - dt)
	_kick = maxf(0.0, _kick - dt)
	_quick = 0.7 if h.dodge_t > 0.0 and s.has("d_three") else maxf(0.0, _quick - dt)
	var draws: bool = h.attacking() and h.mv.get("shape", "") == "shot" and h.mv.has("hold") and h.weapon in SliceMoves.SHOOTS
	if draws and not h.hit_done:
		if h.charge >= 1.0 and h.holding:
			_shine = maxf(_shine, 0.0) + dt
			if s.has("d_rain") and h.input_enabled and Input.is_action_just_pressed("s_attack"):
				if rain <= 0.0:
					pours = true
					h.queued = ""
				else:
					s.lv.hud.toast("The next rain is not ready yet", true)
		if _held and not h.holding: # he has just let go
			perfect = s.has("d_release") and not pours and h.charge > 0.9 and _shine <= PERFECT
		_held = h.holding
	elif not h.attacking():
		_shine = -1.0
		_held = false
		perfect = false
		pours = false
	if s.has("d_prey") and s.lv.bag.has("vine_snare") <= 0:
		_tie += dt
		if _tie > SNARE or s.lv.bag.calm() and _tie > 6.0:
			_tie = 0.0
			s.lv.bag.give_back("vine_snare")
	for q in _drops.duplicate():
		q.t -= dt
		if q.t <= 0.0:
			_drops.erase(q)
			s.lv.hero_shot(q.at + Vector3(randf_range(-1, 1), 13.0, randf_range(-1, 1)), q.at, q.c)
			var tail := SliceStreak.tail(5.0, 0.06, Color(1.8, 1.1, 0.35, 0.85)) # or the eye would miss them
			s.lv.shots[-1].node.add_child(tail)
			tail.create_tween().tween_callback(tail.queue_free).set_delay(0.36) # gone when the arrow stands in the ground
	_tick_vines(dt)


## Does the full draw stay in his hands?
func holds_on() -> bool:
	return s.has("d_release") and not pours and s.lv.hero.weapon in SliceMoves.SHOOTS


func swap(id: String) -> String:
	var h := s.lv.hero
	if not h.weapon in SliceMoves.SHOOTS or not h.finishing.is_empty() or not h.mover.grounded() or h.mover.perch:
		return id
	if id == SliceMoves.KIT[h.weapon].light[0] and s.has("d_room") and _kick <= 0.0:
		for e in s.near(h.position, 1.7):
			if not e.state in ["down", "launched", "rising"] and absf(e.position.y - h.position.y) < 1.5:
				_kick = 2.2
				h.aim = ((e.position - h.position) * Vector3(1, 0, 1)).normalized()
				return "d_kick"
	return id


## A shot leaves his hand. True: it goes another way than usual.
func looses(c: Dictionary, from: Vector3) -> bool:
	var h := s.lv.hero
	if pours:
		pours = false
		_pour(c)
		return true
	if perfect:
		perfect = false
		c.dmg *= 1.6
		c.sure = true
		c.pierce = true
		c.perfect = true
		if c.shot == "arrow": # it costs him none
			h.arrows = mini(h.arrows + 1, SliceMoves.QUIVER)
		SliceBits.of(s.lv).star(from, 0.6, Color(2.8, 1.8, 0.45), 0.09)
		s.lv.audio.play_at("bell", from, -4.0, 1.9)
		s.lv.hitstop(0.04)
		SliceKeys.feel("parry")
		return false
	if _quick > 0.0 and h.weapon in SliceMoves.SHOOTS:
		_quick = 0.0
		var to: Array[Vector3] = []
		var aims := h.aim
		var foes := s.near(h.position, float(c.range)).filter(func(e): return e != h.target and absf(aims.angle_to((e.position - h.position) * Vector3(1, 0, 1))) < deg_to_rad(70.0))
		foes.sort_custom(func(a, b): return a.position.distance_to(h.position) < b.position.distance_to(h.position))
		for e in foes.slice(0, 2):
			to.append(e.global_position + Vector3(0, e.tall() * 0.62, 0))
		for turn in [0.24, -0.24]: # nobody else there: to both sides
			if to.size() < 2:
				to.append(from + (h._shot_at() - from).rotated(Vector3.UP, turn))
		for p in to:
			s.lv.hero_shot(from, p, c.duplicate())
	return false


## They come down round the place he means, one after another.
func _pour(c: Dictionary) -> void:
	var h := s.lv.hero
	rain = REST
	var at: Vector3 = h._shot_at()
	at.y = s.lv.world.floor_at(at + Vector3(0, 1.0, 0), 0.5, false).y
	for i in 14:
		var one := c.duplicate()
		one.charge = 0.0
		one.dmg = 16.0 if c.shot == "arrow" else 14.0
		one.power = 0.8
		one.effect = "down" if i % 5 == 4 else ""
		one.pierce = false
		var off := Vector2.from_angle(i * 2.4) * 3.2 * sqrt(i / 14.0)
		_drops.append({"t": 0.45 + i * 0.07, "at": at + Vector3(off.x, 0.2, off.y), "c": one})
	SliceGround.spread(s.lv, at, 3.6, Color(1.5, 1.0, 0.38), 0.4, 1.2, 0.12, true)
	SliceBits.of(s.lv).star(h.position + Vector3(0, 2.4, 0), 0.7, Color(2.8, 1.8, 0.45), 0.09)


func share_of(e: SliceDemon, c: Dictionary) -> float:
	if s.has("d_prey") and c.get("shape", "") == "shot" and (e.seized or e.state in ["pinned", "launched", "down", "rising", "held", "dazed", "stunned", "eat"]):
		return 2.0
	return 1.0


# ------------------------------------------------------------------ the vine
## His spear has struck this one.
func speared(e: SliceDemon) -> void:
	if not s.has("d_vine"):
		return
	var h := s.lv.hero
	_vine(e)
	if is_instance_valid(e.spear):
		e.spear.queue_free()
	e.spear = null
	h._get_spear()
	if e.dead or e.heavy() or e.group == "boss" or e.kind == "brute":
		return
	var to := (h.position - e.position) * Vector3(1, 0, 1)
	var far := to.length() - 1.7
	if far < 0.5:
		return
	e._leave_ground_marks()
	e.stop_action()
	e.mercy = 1.0
	e._set_state("launched")
	e.fly = to.normalized() * far / 0.6 + Vector3.UP * 7.2 # 0.6 s in the air
	e.play_action("Hit_Knockback", 1.1, 0.05)
	e.action_left = 9.0


func _vine(e: SliceDemon) -> void:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.03
	c.bottom_radius = 0.03
	c.height = 1.0
	c.radial_segments = 5
	c.rings = 0
	m.mesh = c
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.30, 0.42, 0.14)
	mat.roughness = 1.0
	m.material_override = mat
	s.lv.add_child(m)
	_vines.append({"node": m, "e": e, "t": 0.0})
	_tick_vines(0.0)


func _tick_vines(dt: float) -> void:
	for v in _vines.duplicate():
		v.t += dt
		if v.t > 0.6 or not is_instance_valid(v.e) or v.e.dead:
			v.node.queue_free()
			_vines.erase(v)
			continue
		var a: Vector3 = s.lv.hero.arsenal.fist()
		var b: Vector3 = v.e.global_position + Vector3(0, 1.0, 0)
		var y := b - a
		if y.length() < 0.2:
			continue
		var x := y.cross(Vector3.UP if absf(y.normalized().y) < 0.95 else Vector3.RIGHT).normalized()
		v.node.global_transform = Transform3D(Basis(x, y, x.cross(y).normalized()), (a + b) * 0.5)
	if s.has("d_vine"): # one that struck nobody comes back as well
		for l in s.lv.laid.duplicate():
			if l.t > 0.5 and s.lv.hero.spears < s.lv.bag.spears():
				s.lv.laid.erase(l)
				l.node.queue_free()
				s.lv.hero._get_spear()
