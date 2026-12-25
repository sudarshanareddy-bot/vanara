class_name SliceFlight
extends SliceTask
## The step "flight": wings carry him (Garuda) through rings in the air. The
## stick steers, jump climbs, crouch sinks.
##   rings: [[x, z, metres above the ground or the water], ...]
##   foe:   {"name", "body", "blows", "says"}: somebody flies ahead along the
##          rings; he must be caught and struck (attack) that many times.
##          body "serpent" is the great serpent of the sky (serpent.gd).
##   guide: "garuda": he waits at the entry and flies ahead along the rings.
##   bolts: seconds between bolts shot at him from below; 0 none.

var at := 0
var _on := false
var _rings: Array[Node3D] = []
var _wings: Node3D
var _foe: Node3D
var _foe_k := 0.0
var _blows := 0
var _cd := 0.0
var _bolt_t := 3.0
var _bolts: Array = []
var _guide: SliceVanara
var _way: Curve3D ## his way through the rings
var _ahead := 0.0
var _shy := 0.0
var _gone := 0.0 ## seconds since the flight was over


func first() -> Dictionary:
	return {"goal": "Fly through the rings", "rings": [], "foe": {}, "bolts": 0.0, "guide": "", "begin": "Spread your wings", "tint": "e8b44c"}


func build() -> void:
	super()
	for r in d.rings:
		var n := SliceProps.slot(2.3, Color(1.0, 0.8, 0.35))
		n.rotation.x = PI / 2
		var hold := Node3D.new()
		hold.add_child(n)
		add_child(hold)
		hold.position = _spot(r)
		_rings.append(hold)
	for i in _rings.size() - 1:
		_rings[i].look_at_from_position(_rings[i].position, _rings[i + 1].position)
	if d.guide != "":
		_way = Curve3D.new()
		var stops: Array[Vector3] = [_at(d.entry) + Vector3(0, 2.0, 0)]
		for n in _rings:
			stops.append(n.position + Vector3(0, 1.4, 0))
		stops.append(stops[-1] + (stops[-1] - stops[-2]).normalized() * 24.0 + Vector3(0, 10, 0))
		for i in stops.size():
			var arm := (stops[mini(i + 1, stops.size() - 1)] - stops[maxi(i - 1, 0)]) / 6.0
			_way.add_point(stops[i], -arm, arm)
	_show()


## Where he stands before the flight: beside the entry, on the way to the first ring.
func _perch() -> Vector3:
	var a := _at(d.entry)
	var to := (_rings[0].position - a) * Vector3(1, 0, 1)
	return lv.world.collide(lv.ground([a.x + to.normalized().x * 5.0, a.z + to.normalized().z * 5.0]), 1.2).p


func _guides(dt: float) -> void:
	if d.guide == "":
		return
	var h := lv.hero
	var there := not waits() and not (h.mounted and not _on and _gone <= 0.0) and (not done or _gone > 0.0) and (_on or _gone > 0.0 or h.position.distance_to(_at(d.entry)) < 60.0)
	if not there:
		if is_instance_valid(_guide):
			_guide.queue_free()
			_guide = null
		return
	if not is_instance_valid(_guide):
		_guide = SliceVanara.new()
		_guide.set_meta("who", d.guide)
		add_child(_guide)
		_guide.setup(d.guide)
		_guide.position = _perch()
	var to := _guide.position
	if _gone > 0.0: # up into the sun
		_gone -= dt
		to += (Vector3(0, 11, 0) + _guide.global_basis.z * 12.0) * dt
		_guide.play_clip("flap", 0.4, 1.2)
		_guide.position = to
		return
	if not _on:
		_guide.position = _perch()
		var see := h.position - _guide.position
		_guide.rotation.y = lerp_angle(_guide.rotation.y, atan2(see.x, see.z), clampf(dt * 2.0, 0, 1))
		_guide.play_clip("Idle", 0.3)
		return
	if d.foe.is_empty():
		var mine := _way.get_closest_offset(h.position + Vector3(0, 1, 0))
		var open_ := _way.get_closest_offset(_rings[mini(at, _rings.size() - 1)].position)
		_ahead = move_toward(_ahead, clampf(maxf(mine, minf(_ahead - 13.0, open_)) + 13.0, 0.0, open_ + 9.0), dt * 17.0)
		to = _way.sample_baked(_ahead, true)
	elif is_instance_valid(_foe): # above the hunt, on the serpent's other side
		var side := (_foe.position - h.position) * Vector3(1, 0, 1)
		to = _foe.position + side.normalized() * 7.0 + Vector3(0, 4.5, 0)
	var v := to - _guide.position
	_guide.position = _guide.position.lerp(to, clampf(dt * 2.5, 0, 1))
	if v.length() > 0.4:
		_guide.rotation.y = lerp_angle(_guide.rotation.y, atan2(v.x, v.z), clampf(dt * 3.0, 0, 1))
	_guide.play_clip("flap" if v.y > -0.6 or v.length() > 3.0 else "fly", 0.5)


func _process(dt: float) -> void:
	if done and _gone > 0.0:
		_guides(dt)


func _spot(r: Array) -> Vector3:
	return Vector3(r[0], maxf(lv.height_at(r[0], r[1]), SliceCountry.WATER) + (r[2] if r.size() > 2 else 5.0), r[1])


func start() -> void:
	super()
	_stop()
	_show()


func _show() -> void:
	for i in _rings.size():
		_rings[i].visible = _on and d.foe.is_empty() and i >= at and i < at + 3
		_rings[i].scale = Vector3.ONE * (1.0 if i == at else 0.7)


func goals() -> Array:
	if done or waits():
		return []
	if not _on:
		return [_at(d.entry)]
	return [_foe.position] if is_instance_valid(_foe) else [_rings[mini(at, _rings.size() - 1)].position]


func tick(dt: float) -> bool:
	if done:
		return false
	_guides(dt)
	var h := lv.hero
	if not entered and h.position.distance_to(_at(d.entry)) < 7.0:
		_enter()
	if not _on:
		if h.position.distance_to(_at(d.entry)) < 2.8 and h.mover.grounded():
			lv.tip = "[s_interact]  " + d.begin
			if Input.is_action_just_pressed("s_interact") and h.input_enabled:
				begin()
		lv.hud.objective(d.goal)
		return true
	if h.mover.state != "fly":
		h.mover._go("fly")
	_wings.global_position = h.position + Vector3(0, 1.25, 0)
	_wings.rotation.y = h.rotation.y
	SliceGifts.flap(_wings, lv.elapsed, 0.6)
	lv.tip = "[s_jump]  Climb      [s_crouch]  Sink" + ("      [s_attack]  Strike" if not d.foe.is_empty() else "")
	_shoot(dt)
	if d.foe.is_empty():
		if h.position.distance_to(_rings[at].position + Vector3(0, -1.0, 0)) < 3.2:
			SliceFx.burst(lv, _rings[at].position, "gold", Vector3.UP, 1.2)
			lv.audio.tone("bell", -8.0, 0.9 + at * 0.05)
			at += 1
			_show()
			if at >= _rings.size():
				_land()
				_gone = 7.0 if d.guide != "" else 0.0
				_finish()
				return false
		lv.hud.objective("%s    %d / %d" % [d.goal, at, _rings.size()])
		return true
	return _hunt(dt)


func _hunt(dt: float) -> bool:
	var h := lv.hero
	_cd -= dt
	var great: bool = d.foe.get("body", "") == "serpent"
	var n := _rings.size()
	var i := int(_foe_k) % n
	var a := _rings[i].position
	var b := _rings[(i + 1) % n].position
	var far := _foe.position.distance_to(h.position)
	_foe_k += dt * (lerpf(12.5, 6.5, clampf((far - 4.0) / 16.0, 0, 1)) + (4.0 if _cd > 0.6 else 0.0)) / maxf(a.distance_to(b), 1.0)
	var to := a.lerp(b, _foe_k - floorf(_foe_k))
	var v := to - _foe.position
	_foe.position = _foe.position.lerp(to, clampf(dt * 5.0, 0, 1))
	if v.length() > 0.05:
		_foe.rotation.y = lerp_angle(_foe.rotation.y, atan2(v.x, v.z), clampf(dt * 6.0, 0, 1))
	if not great:
		_foe.play_clip("Swim_Fwd", 0.2, 0.8)
	var w := _foe.get_node_or_null("Wings") as Node3D
	if w:
		SliceGifts.flap(w, lv.elapsed * 1.2, 0.6)
	if great: # struck, it writhes: it rolls over and sinks a little
		_shy = move_toward(_shy, 0.0, dt * 0.9)
		_foe.rotation.z = sin(_shy * TAU) * 0.9
		_foe.rotation.x = clampf(-v.y * 0.5, -0.6, 0.6)
	if far < 4.2 and _cd <= 0.0:
		lv.tip = "[s_attack]  Strike!"
		if Input.is_action_just_pressed("s_attack"):
			_blows += 1
			_cd = 1.6
			h.play_action("Sword_Attack", 1.6, 0.05)
			lv.spark(_foe.position + Vector3(0, 1, 0), 1.8)
			lv.audio.tone("hit1", 0.0, 0.8)
			lv.hitstop(0.12)
			lv.kick(0.35)
			if great:
				SliceFx.burst(lv, _foe.position, "dust", Vector3.UP, 1.4)
				_shy = 1.0
			else:
				_foe.play_action("Hit_Chest", 1.0, 0.05)
			var says: Array = d.foe.get("says", [])
			if _blows - 1 < says.size():
				lv.hud.say(d.foe.name, says[_blows - 1], 3.0, _foe)
			if _blows >= int(d.foe.blows):
				SliceFx.burst(lv, _foe.position, "ash", Vector3.UP, 2.0)
				_foe.queue_free()
				_foe = null
				_land()
				_gone = 7.0 if d.guide != "" else 0.0
				_finish()
				return false
	lv.hud.objective("%s    %d / %d" % [d.goal, _blows, int(d.foe.blows)])
	return true


## Slow burning bolts from below, one ahead of him.
func _shoot(dt: float) -> void:
	var h := lv.hero
	if d.bolts > 0.0:
		_bolt_t -= dt
		if _bolt_t <= 0.0:
			_bolt_t = d.bolts
			var b := SliceFx.fire(0.4)
			lv.add_child(b)
			var aim := h.position + h.mover.vel * 1.5
			b.position = Vector3(aim.x + randf_range(-9, 9), maxf(lv.height_at(aim.x, aim.z), SliceCountry.WATER), aim.z + randf_range(-9, 9))
			_bolts.append([b, (aim + Vector3(0, 1, 0) - b.position) / 1.5, 3.0])
	for b in _bolts.duplicate():
		b[2] -= dt
		b[0].position += b[1] * dt
		if b[0].position.distance_to(h.position + Vector3(0, 1, 0)) < 1.1:
			h.take_hit(9.0, b[0].position, true)
			b[2] = 0.0
			SliceFx.burst(lv, b[0].position, "embers", Vector3.UP, 1.0)
		if b[2] <= 0.0:
			b[0].queue_free()
			_bolts.erase(b)


func begin() -> void:
	var h := lv.hero
	_on = true
	_ahead = 0.0
	at = 0
	_blows = 0
	h.crouching = false
	h._end_attack()
	h.flying = true
	h.mover._go("fly")
	h.mover.vel = Vector3(0, 9, 0)
	_wings = SliceGifts.wing_pair(Color(d.tint))
	lv.add_child(_wings)
	lv.audio.tone("roar", -14.0, 2.0)
	if not d.foe.is_empty():
		var great: bool = d.foe.get("body", "") == "serpent"
		_foe = SliceSerpent.flying() if great else SliceVanguard.make(d.foe.get("body", "sorcerer"))
		add_child(_foe)
		var w := SliceGifts.wing_pair(Color(0.12, 0.08, 0.14))
		w.name = "Wings"
		w.position = Vector3(0, 0.1, -1.6) if great else Vector3(0, 1.25, 0)
		w.scale = Vector3.ONE * (1.9 if great else 1.0)
		_foe.add_child(w)
		_foe_k = 1.0
		_foe.position = _rings[1].position
	_show()


func _land() -> void:
	_on = false
	var h := lv.hero
	h.flying = false
	if h.mover.state == "fly":
		h.mover._go("air")
		h.mover.lift = 3.0
	if is_instance_valid(_wings):
		_wings.queue_free()
	for b in _bolts:
		b[0].queue_free()
	_bolts.clear()
	_show()


func _stop() -> void:
	if _on:
		_land()
	if is_instance_valid(_foe):
		_foe.queue_free()
	_foe = null
	at = 0


func reset() -> void:
	super()
	_stop()
	_show()
