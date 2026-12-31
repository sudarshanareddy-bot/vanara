extends SliceExtra
## A fire that climbs behind him. "way": [[x, z], ...] from below to the top, "wide" half its width. It starts once he is
## "start" metres up, runs at "pace" metres a second and never lets him get more than "lead" metres ahead. "grove": id of the
## grove whose trees burn as it passes. Sorcerers of the camps in "lighters" set the tree ahead of him alight.
## "spouts": [[x, z], ...] stone lions of the old water pipe: open one and the fire falls back for a while.

const HOLDS := 9.0
var at_ := -6.0 ## how far up the fire stands
var going := false
var held := 0.0
var _way: PackedVector2Array
var _long := 0.0
var _fires: Array = [] ## {node, s}
var _hot: Dictionary = {} ## tree -> seconds until it burns down
var _next := 4.0
var _spouts: Array = [] ## {at, s, used, jet}
var _hurt := 0.0
var _grove: SliceExtra


func first() -> Dictionary:
	return {"way": [], "wide": 6.0, "start": 9.0, "pace": 2.3, "lead": 20.0, "grove": "", "lighters": [], "spouts": [], "says": ""}


func begin() -> void:
	for q in d.way:
		_way.append(Vector2(q[0], q[1]))
	for i in range(1, _way.size()):
		_long += _way[i].distance_to(_way[i - 1])
	var c := SliceCarver.new()
	c.ring(SliceOrnate._foot(0.5, 0.25), 0.7, 0.5)
	c.ring([[0.0, 0.5], [0.0, 1.9, "figures"], [0.12, 1.95], [0.12, 2.1, "beads"], [0.0, 2.2]], 0.55, 0.4)
	c.slab(Vector3(0, 2.2, 0), 0.55, 0.4)
	SliceOrnate.kalasha(c, Vector3(0, 2.2, 0), 0.9, 0.0)
	c.turned([[0.12, 0.0], [0.34, 0.08, "petals"], [0.36, 0.3], [0.16, 0.42]], 12, Vector3(0, 1.25, -0.55))
	for q in d.spouts:
		var n := Node3D.new()
		add_child(n)
		n.position = lv.ground(q)
		var s := along(Vector2(q[0], q[1]))
		var to := point(s) - Vector2(q[0], q[1])
		n.rotation.y = atan2(-to.x, -to.y)
		var m := MeshInstance3D.new()
		m.mesh = c.mesh()
		m.material_override = SliceOrnate.stone("granite", lv)
		n.add_child(m)
		lv.world.add_box(Vector2(q[0], q[1]), Vector2(0.95, 0.75), n.rotation.y, n.position.y - 0.9, n.position.y + 0.5)
		lv.world.add_box(Vector2(q[0], q[1]), Vector2(0.55, 0.42), n.rotation.y, n.position.y, n.position.y + 2.2)
		_spouts.append({"node": n, "at": n.position, "s": s, "used": false, "t": 0.0})


func keeps_clear(x: float, z: float) -> bool:
	return d.spouts.any(func(q): return Vector2(x - q[0], z - q[1]).length() < 2.5)


## How far up the way is this place?
func along(p: Vector2) -> float:
	var best := 1e9
	var out := 0.0
	var run := 0.0
	for i in range(1, _way.size()):
		var a := _way[i - 1]
		var b := _way[i]
		var c := Geometry2D.get_closest_point_to_segment(p, a, b)
		if p.distance_to(c) < best:
			best = p.distance_to(c)
			out = run + a.distance_to(c)
			if i == 1 and c == a:
				out = -best
		run += a.distance_to(b)
	return out


func point(s: float) -> Vector2:
	for i in range(1, _way.size()):
		var l := _way[i].distance_to(_way[i - 1])
		if s <= l or i == _way.size() - 1:
			return _way[i - 1].lerp(_way[i], s / l)
		s -= l
	return _way[-1]


func his() -> float:
	return along(Vector2(lv.hero.position.x, lv.hero.position.z))


func tick(dt: float) -> void:
	if on:
		return
	if _grove == null:
		_grove = lv.extras.filter(func(x): return x.id == d.grove)[0] if d.grove != "" else null
	var h := lv.hero
	var s := his()
	var off := Vector2(h.position.x, h.position.z).distance_to(point(clampf(s, 0.0, _long)))
	if not going:
		if s > float(d.start) and off < float(d.wide) + 6.0:
			going = true
			if d.says != "":
				lv.hud.toast(d.says)
			lv.audio.play_at("fire", h.position, 2.0, 0.8)
		return
	held = maxf(0.0, held - dt)
	if held > 0.0:
		at_ = maxf(at_ - dt * 1.0, -6.0)
	else:
		at_ += dt * lerpf(float(d.pace), 6.5, clampf((s - at_ - float(d.lead)) / 10.0, 0.0, 1.0))
	at_ = minf(at_, _long)
	_burn(dt)
	_spit(dt, s)
	_open(h, dt)
	_hurt -= dt
	if s < at_ - 1.0 and s > at_ - 14.0 and off < float(d.wide) + 3.0 and h.position.y < lv.height_at(h.position.x, h.position.z) + 9.0 and _hurt <= 0.0 and held <= 0.0:
		_hurt = 0.7
		h.take_hit(9.0, Vector3(point(at_ - 4.0).x, h.position.y, point(at_ - 4.0).y), true)
	if s >= _long - 2.0 and off < float(d.wide) + 3.0:
		_out()


func _burn(_dt: float) -> void:
	while _fires.size() < 60 and float(_fires.size() / 3) * 3.0 - 6.0 < at_:
		var s := float(_fires.size() / 3) * 3.0 - 6.0
		var side := (_fires.size() % 3 - 1) * float(d.wide) * 0.62
		var p := point(maxf(s, 0.0))
		var ahead := (point(maxf(s, 0.0) + 1.0) - p).normalized()
		p += ahead.orthogonal() * (side + sin(s * 7.0) * 0.8) + ahead * minf(s, 0.0)
		var f := SliceFx.fire(1.25 + 0.4 * sin(s * 3.1 + side), side == 0.0)
		add_child(f)
		f.position = lv.ground([p.x, p.y])
		_fires.append({"node": f, "s": s})
	for f in _fires: # behind the front it has burnt out; before it, where it was driven back, it is dead
		f.node.visible = f.s < at_ + 0.5 and f.s > at_ - 20.0
	if _grove:
		for t in _grove.trees:
			var ts := along(Vector2(t.at.x, t.at.z))
			if t.down < 0.0 and not _hot.has(t.at) and ts < at_ + 1.0:
				_light(t, 2.2)


## This tree has caught fire and will not carry him for long.
func _light(t: Dictionary, secs: float) -> void:
	_hot[t.at] = secs
	var f := SliceFx.fire(1.6, false)
	t.node.add_child(f)
	f.position.y = t.tall * 0.62


func _spit(dt: float, s: float) -> void:
	for k in _hot.keys():
		_hot[k] -= dt
		if _hot[k] <= 0.0 and _hot[k] > -90.0:
			_hot[k] = -99.0
			for t in _grove.trees:
				if t.at == k:
					_grove.fell(t, Vector3(sin(k.x), 0, cos(k.z)))
	_next -= dt
	if _next > 0.0 or _grove == null:
		return
	for e in lv.demons:
		if is_instance_valid(e) and not e.dead and e.group in d.lighters and (e.kind in ["spy", "sorcerer"] or e.outlaw and e.kind == "archer") and not e.state in ["dormant", "guard", "sleep"] and e.position.distance_to(lv.hero.position) < 30.0:
			var best := {}
			var near := 99.0
			for t in _grove.trees:
				var a := along(Vector2(t.at.x, t.at.z)) - s
				if t.down < 0.0 and not _hot.has(t.at) and a > 3.0 and a < near:
					near = a
					best = t
			if not best.is_empty() and near < 18.0:
				_next = 6.0
				_light(best, 4.5)
				SliceBits.of(lv).star(e.position + Vector3(0, 1.8, 0), 1.2, Color(3.0, 1.0, 0.2), 0.3)
				lv.audio.play_at("fire", best.at, 0.0, 1.2)
				return
	_next = 1.0


func _open(h: SliceHero, dt: float) -> void:
	for q in _spouts:
		q.t = maxf(q.t - dt, 0.0)
		if q.has("jet"):
			q.jet.emitting = q.t > 0.0
		if not q.used and q.s > at_ and h.position.distance_to(q.at) < 2.6:
			lv.tip = "[s_interact]  Open the lion's mouth"
			if Input.is_action_just_pressed("s_interact"):
				open(q)


func open(q: Dictionary) -> void:
	q.used = true
	q.t = HOLDS
	held = HOLDS
	at_ = maxf(at_ - 7.0, -6.0)
	lv.audio.play_at("wind", q.at, 3.0, 0.8)
	var p := CPUParticles3D.new()
	var m := SphereMesh.new()
	m.radius = 0.1
	m.height = 0.2
	var wet := StandardMaterial3D.new()
	wet.albedo_color = Color(0.78, 0.94, 0.96, 0.85)
	wet.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material = wet
	p.mesh = m
	p.amount = 130
	p.lifetime = 0.9
	p.direction = Vector3(0, 0.25, -1)
	p.spread = 9.0
	p.initial_velocity_min = 5.0
	p.initial_velocity_max = 6.5
	p.gravity = Vector3(0, -9, 0)
	q.node.add_child(p)
	p.position = Vector3(0, 1.45, -0.7)
	q.jet = p
	for i in 6: # steam where water meets fire
		var a := point(maxf(at_ + i * 1.2, 0.0))
		SliceFx.burst(lv, lv.ground([a.x, a.y]) + Vector3(0, 0.6, 0), "ash", Vector3.UP, 1.4)
	lv.hud.toast("The water drives the fire back")


func _out() -> void:
	going = false
	for f in _fires:
		f.node.queue_free()
	_fires.clear()
	finish()


func again() -> void:
	if on:
		return
	going = false
	at_ = -6.0
	held = 0.0
	_hot.clear()
	for f in _fires:
		f.node.queue_free()
	_fires.clear()
	for q in _spouts:
		q.used = false
		q.t = 0.0


func offers() -> String:
	return "race with the fire" if going and not on else ""
