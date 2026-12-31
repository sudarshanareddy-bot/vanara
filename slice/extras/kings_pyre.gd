extends SliceExtra
## A king's pyre on the sand, and his son who lights it. It is built when `built` holds, he lies on it when `laid` holds.
## Then: take a flame from the bowl, walk round him once against the sun (seen from above against the clock; a lamp on the
## sand lights up at each step of the way), and light the wood. Everybody stands back with bowed heads.
##   {"do": "kings_pyre", "id", "at", "yaw", "bowl": [x, z], "built": facts, "laid": facts, "people": [[who, look, tint, x, z], ...], "gone": facts}
## Valmiki's Ramayana, Kishkindha 25: the pyre stands on sand between waters, Angada lights it and walks round it.

const LAMPS := 9
const ROUND := 3.4

var stage := 0 ## 0 the flame is in the bowl, 1 he has it, 2 he has gone round, 3 it burns
var _bier: SliceBier
var _people: Array[SliceVanara] = []
var _lit := 0.0 ## how far round, in radians
var _last := INF
var _flame: Node3D
var _torch: Node3D
var _bowl := Vector3.ZERO
var _small: Array[Node3D] = []
var _fires: Array[Node3D] = []
var _t := 0.0
var _laid := false
var _box: SliceWorld.Box
var _away := false ## the people have gone home


func first() -> Dictionary:
	return {"yaw": 0.0, "bowl": [0, 0], "built": [], "laid": [], "people": [], "gone": []}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 10.0


func begin() -> void:
	_bier = SliceBier.new()
	add_child(_bier)
	_bier.rotation.y = deg_to_rad(d.yaw)
	_bier.build_up(1.0)
	_box = lv.world.add_box(Vector2(position.x, position.z), Vector2(1.5, 0.95), deg_to_rad(d.yaw), position.y - 0.4, position.y + 1.5)
	_bowl = lv.ground(d.bowl)
	var m := SliceMason.new()
	var b := Node3D.new()
	add_child(b)
	b.global_position = _bowl
	m.turned("bronze", Vector3.ZERO, [[0.0, 0.0], [0.24, 0.0], [0.24, 0.05], [0.07, 0.10], [0.06, 0.62], [0.12, 0.68], [0.34, 0.86], [0.36, 0.90], [0.30, 0.90], [0.0, 0.80]], 20)
	m.put(b)
	var f := SliceFx.fire(0.42)
	b.add_child(f)
	f.position.y = 0.86
	for i in LAMPS:
		var a := -TAU * i / LAMPS
		var at := lv.ground([position.x + cos(a) * ROUND, position.z + sin(a) * ROUND])
		var n := SliceProps.make("diya")
		add_child(n)
		n.global_position = at
		n.scale = Vector3.ONE * 0.8
		for c in n.find_children("*", "", true, false):
			if c is GPUParticles3D or c is Light3D or c.name.begins_with("Fire"):
				c.visible = false
		_small.append(n)
	for q in d.people:
		var v := SliceVanara.new()
		add_child(v)
		v.set_meta("who", q[0])
		v.setup(q[1], Color(q[2]))
		v.near(true)
		v.global_position = lv.ground([q[3], q[4]])
		var to := position - v.global_position
		v.facing = atan2(to.x, to.z)
		v.rotation.y = v.facing
		_people.append(v)
	_show()


func _show() -> void:
	var there := lv.story.holds(d.built)
	var gone: bool = not d.gone.is_empty() and lv.story.holds(d.gone)
	_bier.visible = there and not gone
	_box.y1 = position.y + 1.5 if there and not gone else _box.y0
	if there and not _laid and lv.story.holds(d.laid):
		_laid = true
		_bier.lay_king(true)
	for v in _people:
		if not _laid or gone or on and v.global_position.distance_to(lv.hero.position) > 16.0:
			_away = _away or _laid
			v.visible = false
		else:
			v.visible = not _away
		if v.visible:
			v.play_clip("Grief_Stay" if v.anim.has_animation("Grief_Stay") else "Bow_Head_Stay", 0.6)
	for n in _small:
		n.visible = _laid and not gone


func _process(_dt: float) -> void: # also while a scene plays here
	if lv:
		_show()


func tick(dt: float) -> void:
	if on or not _laid:
		return
	var h := lv.hero
	_t += dt
	match stage:
		0:
			if h.position.distance_to(_bowl) < 1.7 and h.mover.grounded():
				lv.tip = "[s_interact]  Take the flame"
				if Input.is_action_just_pressed("s_interact") and h.input_enabled:
					stage = 1
					lv.loose.yoke = 0.30
					lv.audio.play_at("ignite", _bowl, -10.0, 0.7)
					_take()
			else:
				lv.tip = "Take a flame from the bowl"
		1:
			_holds(h)
			_round(h)
		2:
			_holds(h)
			lv.tip = "[s_interact]  Light the fire"
			if h.position.distance_to(position) < 3.0:
				if Input.is_action_just_pressed("s_interact"):
					stage = 3
					_t = 0.0
					var to := position - h.position
					h.facing = atan2(to.x, to.z)
					h.play_action("PickUp_Table", 0.55, 0.2)
					lv.loose.yoke = 0.05
			else:
				lv.tip = "Go to him, and light the fire"
		3:
			if _t < 1.1:
				_holds(h)
			elif is_instance_valid(_torch):
				_drop()
				_burn(false)
			if _t > 3.0 and lv.loose.yoke < 1.0:
				lv.loose.yoke = 1.0
			for f in _fires:
				f.scale = Vector3.ONE * smoothstep(0.0, 7.0, _t - 1.0 - 0.5 * _fires.find(f))
			if _t > 12.0:
				finish()


## Only the way against the sun counts; whoever turns back, takes back.
func _round(h: SliceHero) -> void:
	var off := h.position - position
	var far := Vector2(off.x, off.z).length()
	lv.tip = "Walk round him once, with your left hand towards him"
	if far > 6.5 or far < 0.5:
		_last = INF
		return
	var a := atan2(off.z, off.x)
	if _last != INF:
		var step := -wrapf(a - _last, -PI, PI)
		_lit = clampf(_lit + step, 0.0, TAU)
	_last = a
	for i in LAMPS:
		var n := _small[i]
		if n.has_meta("lit") or _lit < TAU * 0.06:
			continue
		var at := n.global_position
		if Vector2(at.x - h.position.x, at.z - h.position.z).length() < 2.6 and absf(wrapf(atan2(at.z - position.z, at.x - position.x) - a, -PI, PI)) < 0.35:
			_kindle(n)
	if _lit >= TAU * 0.97:
		stage = 2
		for n in _small:
			_kindle(n)


func _kindle(n: Node3D) -> void:
	if n.has_meta("lit"):
		return
	n.set_meta("lit", true)
	for c in n.find_children("*", "", true, false):
		if c is Node3D:
			(c as Node3D).visible = true


func _take() -> void:
	_torch = Node3D.new()
	_torch.top_level = true
	add_child(_torch)
	SliceMason.new().bar("wood", Vector3(0, -0.28, 0), Vector3(0, 0.34, 0), 0.022).bar("ash", Vector3(0, 0.30, 0), Vector3(0, 0.44, 0), 0.04).put(_torch)
	_torch.global_position = lv.hero.position + Vector3(0, 1.0, 0)
	SliceFx.carried_fire(_torch, Vector3(0, 0.44, 0), 0.22, true)


func _holds(h: SliceHero) -> void:
	if not is_instance_valid(_torch):
		return
	var at := h.position + h.forward() * 0.46 + Vector3(0, 1.02, 0)
	_torch.global_position = at
	h.look.reach_to(at + Vector3(0, 0.12, 0), 1.0, 0.03)


func _drop() -> void:
	_torch.queue_free()
	_torch = null
	lv.hero.look.reach_to(Vector3.ZERO, 0.0)


func _burn(at_once: bool) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(d.yaw))
	for q in [[0.0, 0.55, 1.7], [-0.8, 0.45, 1.2], [0.8, 0.45, 1.2]]:
		var f := SliceFx.fire(q[2], q[0] == 0.0)
		add_child(f)
		f.position = turn * Vector3(q[0], q[1], 0)
		f.scale = Vector3.ONE * (1.0 if at_once else 0.01)
		_fires.append(f)
	lv.audio.play_at("fire", position, -4.0, 0.8)


func sign_at() -> Vector3:
	return _bowl + Vector3(0, 1.6, 0) if stage == 0 else position + Vector3(0, 2.4, 0)


func again() -> void:
	if not on and stage in [1, 2]:
		stage = 0
		_lit = 0.0
		_last = INF
		lv.loose.yoke = 1.0
		if is_instance_valid(_torch):
			_drop()


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		stage = 3
		_show()
		_burn(true)
		for n in _small:
			_kindle(n)
