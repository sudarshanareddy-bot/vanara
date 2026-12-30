extends SliceExtra
## Jatayu hunts Ravana's flying chariot: the player is the old vulture (level "player": "jatayu"). The chariot flies a
## closed round over the forest, he is carried along behind it and steers across, up and down, nearer and farther.
##   "way": [[x, z], ...] the round, "high": metres above the plain it flies at, "when": facts before it can begin
##   "bow": blows that break the bow (first act), "wheels": blows that break the chariot (second act), "last": secs of the third
## First act: arrows in threes, a red glint before each; it flies where he was at the glint. Second: the axle, from behind and
## below, but not while the sword is up. Third: Ravana flies on with Sita, and the wings no longer carry him.
## Nothing here kills him and nothing tells him he failed: a hit throws him back. His wings grow weaker with every act
## (POWER), and nobody says so.

enum { WAITS, NEARS, BOW, WHEELS, FALLS, LAST, OVER }
const POWER := {NEARS: 1.0, BOW: 0.86, WHEELS: 0.64, FALLS: 0.5, LAST: 0.34}
const PACE := 12.0 ## metres a second along the round
const REACH := 5.4 ## from here he can strike

var act := WAITS
var s := 0.0 ## where the chariot is on its round
var off := Vector2.ZERO ## he: across and above, as seen from behind the chariot
var gap := 40.0 ## he: metres behind it
var blows := 0
var t := 0.0 ## seconds in this act
var arrows: Array = [] ## {to: Vector2, t, node}
var sword := 0.0 ## seconds until the sword comes down; above 0 it is raised
var _course := Curve3D.new()
var _v := Vector2.ZERO
var _vg := 0.0
var _next := 3.0
var _three := 0
var _glint := 0.0
var _aim := Vector2.ZERO
var _sway := Vector2.ZERO
var _lunge := 0.0
var _thrown := 0.0
var _car: SliceChariot
var _king: SliceVanara
var _sita: SliceVanara
var _bow: Node3D
var _sword: Node3D
var _view := {}
var _beat := 0.0
var _fall := 0.0
var _said := 0
var _team: Array[Node3D] = []
var _drop := Vector3.ZERO


func first() -> Dictionary:
	return {"way": [], "high": 24.0, "when": [], "bow": 2, "wheels": 2, "last": 11.0, "says": {}}


func begin() -> void:
	var n: int = d.way.size()
	for i in n + 1:
		var p := _spot(d.way[i % n])
		var arm := (_spot(d.way[(i + 1) % n]) - _spot(d.way[(i + n - 1) % n])) / 6.0
		_course.add_point(p, -arm, arm)
	_view = {"look": "behind", "at": [lv.plan.middle.x, lv.plan.middle.y], "half": [600.0, 600.0], "yaw": 0.0, "shows": 23.0, "tilt": 9.0, "high": 1.2, "line": false, "cut": false, "follow": true, "secs": 1.6, "climb": true, "when": []}


func _spot(p: Array) -> Vector3:
	return Vector3(p[0], float(d.high) + (float(p[2]) if p.size() > 2 else 0.0), p[1])


func _build() -> void:
	_car = SliceChariot.new("ravana")
	add_child(_car)
	_king = _figure("ravana", Vector3(-0.42, 0, 0.1))
	_sita = _figure("lady", Vector3(0.52, 0, -0.15), "sita")
	if not _king.anim.has_animation("Bow_Draw"):
		SliceRakshasa._bow_clips(_king.anim.get_animation_library(""), _king.skel)
	_king.skel.set_meta("player", _king.anim)
	_bow = SliceRakshasa.give(_king.skel, "bow", "L", 1.0)
	_sword = SliceRakshasa.give(_king.skel, "khadga", "R", 1.0)
	_sword.visible = false
	_king.rotation.y = PI # he looks back at who follows him


func _figure(look: String, at: Vector3, who := "") -> SliceVanara:
	var f := SliceVanara.new()
	f.set_meta("who", who if who != "" else look)
	_car.deck.add_child(f)
	f.setup(look, Color.WHITE)
	f.near(true)
	f.position = at
	f.play_clip("Idle", 0.0)
	return f


## The frame that flies along: where, and its own right, up, ahead.
func frame(at: float) -> Transform3D:
	var long := _course.get_baked_length()
	var p := _course.sample_baked(fposmod(at, long), true)
	var q := _course.sample_baked(fposmod(at + 4.0, long), true)
	var z := (q - p) * Vector3(1, 0, 1)
	z = z.normalized()
	return Transform3D(Basis(Vector3.UP.cross(z), Vector3.UP, z), p)


## The chariot's own place in the frame.
func car() -> Vector2:
	return _sway


func _power() -> float:
	return float(POWER.get(act, 1.0))


func tick(dt: float) -> void:
	if on:
		return
	var h := lv.hero
	if act == WAITS:
		if lv.story.holds(d.when) and h.input_enabled and lv.played == null:
			lv.tip = "[s_jump]  Spread your wings"
			if Input.is_action_just_pressed("s_jump"):
				start()
		return
	t += dt
	s += PACE * dt
	_steer(dt)
	match act:
		NEARS:
			_speak("nears")
			if gap < 17.0:
				_go(BOW)
		BOW:
			_speak("bow")
			_shoot(dt)
		WHEELS:
			_speak("wheels")
			_guard(dt)
		FALLS:
			_falls(dt)
		LAST:
			_speak("last")
			if t > float(d.last) or off.y < -11.0:
				_end()
				return
	_fly_arrows(dt)
	_strikes(dt)
	_place(dt)
	lv.hud.objective(d.get("goals", {}).get(["", "nears", "bow", "wheels", "falls", "last", ""][act], "Bring Sita back"))


func start() -> void:
	var h := lv.hero
	_build()
	act = NEARS
	t = 0.0
	s = _course.get_closest_offset(h.position) + 40.0
	var f := frame(s - gap)
	var o := h.position - f.origin
	off = Vector2(clampf(o.dot(f.basis.x), -12, 12), clampf(o.y, -float(d.high) + 2.0, 8.0))
	gap = 40.0
	h.mounted = true
	h.flying = true
	h.crouching = false
	h._end_attack()
	h.mover._go("fly")
	_drop = h.position - _at_()
	if not lv.views.list.has(_view):
		lv.views.list.push_front(_view)
	SliceWonder.wing_beat(lv, h.position, 1.4)
	_place(0.016)


func _go(to: int) -> void:
	act = to
	t = 0.0
	_said = 0
	blows = 0
	_next = 2.2
	_three = 0
	_glint = 0.0


## Lines in the file: "says": {act: [[seconds, who, words], ...]}.
func _speak(name_: String) -> void:
	var all: Array = d.says.get(name_, [])
	if _said < all.size() and t > float(all[_said][0]):
		var l: Array = all[_said]
		_said += 1
		lv.hud.say(l[1], l[2], 4.6, {"Ravana": _king, "Sita": _sita}.get(l[1], lv.hero))


func _steer(dt: float) -> void:
	var stick := Vector2(Input.get_axis("s_left", "s_right"), Input.get_axis("s_down", "s_up")) if lv.hero.input_enabled else Vector2.ZERO
	var rise := 1.0 if Input.is_action_pressed("s_jump") else -1.0 if Input.is_action_pressed("s_crouch") or Input.is_action_pressed("s_dodge") else 0.0
	var w := _power()
	_thrown = maxf(_thrown - dt, 0.0)
	if _thrown > 0.0 or _lunge > 0.0:
		stick = Vector2.ZERO
		rise = 0.0
	# a frame seen from behind has its right hand where -x is
	var to := Vector2(-stick.x * 9.0 * lerpf(1.0, w, 0.6), rise * (8.0 * w if rise > 0.0 else 8.0) - (1.0 - w) * 1.9)
	_v = _v.lerp(to, clampf(dt * 3.6, 0, 1))
	off += _v * dt
	var floor_ := -float(d.high) + 3.0
	if act != LAST:
		off = Vector2(clampf(off.x, -13, 13), clampf(off.y, -8.0 if act != NEARS or off.y > -8.0 else floor_, 8.0))
		if act == NEARS and off.y < -7.5: # the first beats carry him up by themselves
			_v.y = maxf(_v.y, 6.5)
	var near := stick.y * (4.0 if stick.y > 0.0 else 7.0) * lerpf(1.0, w, 0.5)
	if act == NEARS:
		near += 2.6
	elif act == LAST:
		near = near * 0.5 - 1.6 - t * 0.22 # however he beats his wings
	_vg = lerpf(_vg, near, clampf(dt * 3.0, 0, 1))
	gap = clampf(gap - _vg * dt, 2.4, 60.0)


func _shoot(dt: float) -> void:
	if _glint > 0.0:
		_glint -= dt
		if _glint <= 0.0:
			_loose()
		return
	_next -= dt
	if _next > 0.0 or gap < 4.4:
		return
	_three += 1
	_glint = 0.62
	_aim = off + _v * 0.25
	_king.play_action("Bow_Draw", 1.9, 0.08)
	_king.skel.set_meta("aim_at", lv.hero.global_position + Vector3(0, 0.6, 0))
	SliceBits.of(lv).star(_king.global_position + _king.global_basis * Vector3(0, 1.75, 0.8), 1.7, Color(3.2, 0.45, 0.2), 0.55)
	lv.audio.play_at("click", lv.hero.position, 0.0, 1.7)
	_next = 0.32 if _three % 3 != 0 else 3.4


func _loose() -> void:
	var a := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.02
	c.bottom_radius = 0.05
	c.height = 1.7
	c.radial_segments = 5
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.9, 0.3, 0.15)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.22, 0.08)
	m.emission_energy_multiplier = 2.4
	c.material = m
	a.mesh = c
	add_child(a)
	arrows.append({"to": _aim, "t": 0.0, "from": _sway + Vector2(0.4, 2.6), "node": a, "far": gap})
	lv.audio.play_at("wind", _car.global_position, -4.0, 1.9)


func _fly_arrows(dt: float) -> void:
	for a in arrows.duplicate():
		a.t += dt / clampf(a.far / 26.0, 0.34, 0.8)
		var f := frame(s - a.far * a.t)
		var p: Vector2 = a.from.lerp(a.to, a.t)
		var was: Vector3 = a.node.global_position
		a.node.global_position = f.origin + f.basis * Vector3(p.x, p.y, 0)
		var go: Vector3 = f.basis * Vector3(a.to.x - a.from.x, a.to.y - a.from.y, -a.far)
		if go.length() > 0.1:
			a.node.global_basis = Basis(Quaternion(Vector3.UP, go.normalized()))
		if was != Vector3.ZERO and a.t < 1.3 and a.t > 0.05:
			SliceGifts.streak(self, was, a.node.global_position, 0.09, Color(1.0, 0.3, 0.12, 0.7), 0.22)
		if a.t >= 1.0 and not a.has("past"):
			a.past = true
			if off.distance_to(a.to) < 1.55 and _thrown <= 0.0:
				_throw(9.0, Vector2(signf(off.x - _sway.x + 0.01) * 3.0, -3.0))
		if a.t > 1.8:
			a.node.queue_free()
			arrows.erase(a)


## Struck, he tumbles back. It costs way, never the journey.
func _throw(back: float, aside: Vector2) -> void:
	_thrown = 0.55
	_v = aside * 2.0
	_vg = -back * 2.2
	_lunge = 0.0
	var at := lv.hero.global_position + Vector3(0, 0.6, 0)
	_feathers(at, 9)
	lv.spark(at, 1.0)
	lv.kick(0.3)
	lv.audio.tone("hit1", -2.0, 0.7)


## His own feathers, grey and brown.
func _feathers(at: Vector3, many: int) -> void:
	SliceBits.of(lv).throw("leaf", many, at, {"spread": 100.0, "speed": [0.8, 3.0], "round": 0.8, "fall": 1.1, "drag": 1.6, "life": [1.4, 2.6], "size": [0.2, 0.36], "spin": 0.5, "colours": [Color(0.30, 0.24, 0.20), Color(0.46, 0.38, 0.31), Color(0.75, 0.70, 0.62)]})


## Second act: the bow is gone. Every few seconds the sword goes up (a glint) and sweeps the air behind the chariot.
func _guard(dt: float) -> void:
	if sword > 0.0:
		sword -= dt
		if sword <= 0.0:
			_king.play_action("Sword_Attack", 1.3, 0.05)
			SliceBits.of(lv).star(_king.global_position + _king.global_basis * Vector3(0, 1.2, 1.2), 1.3, Color(3.0, 0.7, 0.3), 0.16)
			lv.audio.play_at("wind", _car.global_position, 0.0, 1.5)
			if gap < REACH + 1.6 and absf(off.x - _sway.x) < 3.8:
				_throw(10.0, Vector2(signf(off.x - _sway.x + 0.01) * 3.0, -1.5))
			_next = 3.0
		return
	_next -= dt
	if _next <= 0.0:
		sword = 0.85
		_king.play_action("Sword_Attack", 0.45, 0.15)
		SliceBits.of(lv).star(_king.global_position + _king.global_basis * Vector3(0.3, 2.3, 0.3), 1.9, Color(3.2, 0.45, 0.2), 0.7)
		lv.audio.play_at("click", lv.hero.position, 0.0, 1.3)


func can_strike() -> bool:
	if not act in [BOW, WHEELS] or _lunge > 0.0 or _thrown > 0.0 or gap > REACH or absf(off.x - _sway.x) > 3.4:
		return false
	return absf(off.y - _sway.y) < 3.6 if act == BOW else off.y - _sway.y < 1.4


func _strikes(dt: float) -> void:
	if _lunge > 0.0:
		_lunge -= dt
		gap = lerpf(gap, 1.5, clampf(dt * 11.0, 0, 1))
		off = off.lerp(_sway + (Vector2(0.4, 1.5) if act == BOW else Vector2(signf(off.x - _sway.x + 0.01) * 0.7, -0.5)), clampf(dt * 9.0, 0, 1))
		if _lunge <= 0.0:
			_hits()
		return
	if can_strike():
		lv.tip = "[s_attack]  Strike the bow" if act == BOW else "[s_attack]  Strike the wheel"
		if Input.is_action_just_pressed("s_attack"):
			_lunge = 0.3
	elif act == WHEELS and gap < REACH + 2.0 and off.y - _sway.y >= 1.4:
		lv.tip = "%s  Lower, at the wheels" % ("[s_dodge]" if SliceKeys.pad else "[s_crouch]")
	else:
		lv.tip = "[s_jump]  Climb      %s  Sink" % ("[s_dodge]" if SliceKeys.pad else "[s_crouch]")


func _hits() -> void:
	blows += 1
	var at := _king.global_position + Vector3(0, 1.4, 0) if act == BOW else _car.global_position + Vector3(0, 0.8, 0)
	lv.spark(at, 1.8)
	lv.hitstop(0.12)
	lv.kick(0.4)
	lv.audio.tone("hit1", 0.0, 0.75)
	SliceBits.of(lv).throw("shard", 22, at, {"spread": 70.0, "speed": [2.0, 7.0], "round": 0.6, "fall": 9.0, "life": [0.7, 1.3], "size": [0.07, 0.24], "colours": [Color(0.12, 0.08, 0.07), Color(0.62, 0.32, 0.12), Color(0.35, 0.05, 0.05)]})
	_vg = -26.0
	_thrown = 1.1
	_v = Vector2(signf(off.x - _sway.x + 0.01) * 6.0, 3.0)
	sword = 0.0
	_next = 2.4
	_glint = 0.0
	if act == BOW:
		_king.play_action("Hit_Chest", 1.0, 0.05)
		if blows >= int(d.bow):
			_bow.visible = false
			_sword.visible = true
			_go(WHEELS)
	else:
		_wheel_off(blows - 1)
		if blows >= int(d.wheels):
			_go(FALLS)


## A wheel flies off and turns away into the forest.
func _wheel_off(i: int) -> void:
	if _car._wheels.is_empty():
		return
	var w: Node3D = _car._wheels.pop_front()
	var at := w.global_transform
	w.get_parent().remove_child(w)
	lv.add_child(w)
	w.global_transform = at
	var go := frame(s).basis * Vector3(4.0 * (1 if i else -1), 0, PACE * 0.6)
	var tw := w.create_tween().set_parallel()
	tw.tween_property(w, "global_position", at.origin + go * 2.4 + Vector3(0, -float(d.high) - 4.0, 0), 2.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(w, "rotation:x", 26.0, 2.4)
	tw.chain().tween_callback(func() -> void: w.visible = false)


## The team tears free, the chariot goes down into the trees; Ravana leaps out with Sita on his arm.
func _falls(dt: float) -> void:
	if _fall <= 0.0:
		_king.reparent(self)
		_sita.reparent(self)
		_sword.visible = false
		_team.assign(_car._horses)
		_car._horses.clear()
		for h_ in _team:
			h_.reparent(self)
	_fall += dt
	var f := frame(s)
	for i in _team.size(): # down and away through the air
		var h_ := _team[i]
		h_.global_position += (f.basis * Vector3(3.0 * (1 if i else -1), -2.5, PACE + 4.0)) * dt
	if _fall > 1.9:
		SliceFx.burst(lv, _car.global_position, "ash", Vector3.UP, 3.0)
		lv.audio.play_at("slam", _car.global_position, 4.0, 0.6)
		lv.kick(0.5)
		_car.visible = false
		for h_ in _team:
			h_.visible = false
		_go(LAST)


## Everybody goes to his place in the picture.
func _place(dt: float) -> void:
	var h := lv.hero
	var f := frame(s)
	var k := lv.elapsed
	var wide := {BOW: 2.6, WHEELS: 4.6}.get(act, 1.2) as float
	var want := Vector2(sin(k * 0.8) * wide, sin(k * 0.53 + 1.0) * wide * 0.4)
	_sway = _sway.lerp(want, clampf(dt * 1.6, 0, 1))
	if act == FALLS and _fall > 0.0:
		_car.global_position += (f.basis * Vector3(0, -2.0 - 13.0 * _fall, PACE * 0.7)) * dt
		_car.rotate_object_local(Vector3(0.5, 0.1, 1.0).normalized(), dt * 1.3)
	elif _car.visible:
		_car.global_transform = Transform3D(f.basis * Basis(Vector3.BACK, clampf((want.x - _sway.x) * -0.22, -0.4, 0.4)), f.origin + f.basis * Vector3(_sway.x, _sway.y, 0))
		if act == WHEELS and blows > 0:
			_car.rotate_object_local(Vector3.BACK, 0.16 + 0.05 * sin(k * 9.0))
	if act in [FALLS, LAST]: # he flies on, she fights him the whole time
		_king.global_transform = _king.global_transform.interpolate_with(Transform3D(f.basis, f.origin + f.basis * Vector3(_sway.x, _sway.y + 0.6, 0)), clampf(dt * 3.0, 0, 1))
		_king.play_clip("Leap_Fly", 0.3)
		var hips := _king.skel.global_transform * _king.skel.get_bone_global_pose(_king.skel.find_bone("DEF-hips"))
		_sita.global_transform = Transform3D(_king.global_basis.orthonormalized() * Basis.from_euler(Vector3(0, deg_to_rad(72), 0)), hips.origin + _king.global_basis.orthonormalized() * Vector3(0.42, -0.15, -0.72))
		_sita.play_clip("Carried", 0.2)
	# he himself
	var hf := frame(s - gap)
	var at := hf.origin + hf.basis * Vector3(off.x, off.y, 0)
	at.y = maxf(at.y, lv.height_at(at.x, at.z) + 2.0)
	_drop = _drop.lerp(Vector3.ZERO, clampf(dt * 1.6, 0, 1))
	h.position = at + _drop
	h.mover.pos = h.position
	h.mover.vel = hf.basis * Vector3(_v.x, _v.y, PACE + _vg)
	h.mover.state = "fly"
	h.mover.perch = null # no treetop catches him
	h.mover.bound_for = null
	h.facing = lerp_angle(h.facing, atan2(hf.basis.z.x, hf.basis.z.z), clampf(dt * 5.0, 0, 1))
	if h.bird:
		h.bird.weary = lerpf(1.25, 0.5, 1.0 - _power())
		h.bird.rotation = Vector3(clampf(-_v.y * 0.05, -0.4, 0.4) + (0.5 if _lunge > 0.0 else 0.0), 0, clampf(-_v.x * 0.06, -0.55, 0.55) + (sin(_thrown * 22.0) * 0.8 if _thrown > 0.0 else 0.0))
	_view.yaw = rad_to_deg(lerp_angle(deg_to_rad(_view.yaw), atan2(hf.basis.z.x, hf.basis.z.z), 1.0 if t < 0.05 and act == NEARS else clampf(dt * 2.2, 0, 1)))
	_beat -= dt * lerpf(0.55, 1.0, _power())
	if _beat <= 0.0: # each beat is heard, later and duller each time
		_beat = 1.0
		lv.audio.play_at("wind", h.position, -9.0, lerpf(0.5, 0.95, _power()))


func _at_() -> Vector3:
	var hf := frame(s - gap)
	return hf.origin + hf.basis * Vector3(off.x, off.y, 0)


func _end() -> void:
	_clean()
	act = OVER
	var h := lv.hero
	h.mounted = false
	h.flying = false
	var g := lv.ground([d.at[0], d.at[1]])
	h.position = g
	h.mover.pos = g
	h.mover.vel = Vector3.ZERO
	h.mover._go("air")
	finish()


## The sign on the screen goes with the chariot, and later with Ravana.
func sign_at() -> Vector3:
	return _king.global_position + Vector3(0, 2.6, 0) if is_instance_valid(_king) and _king.is_inside_tree() else lv.hero.position + Vector3(0, 3, 0)


func _clean() -> void:
	lv.views.list.erase(_view)
	for a in arrows:
		a.node.queue_free()
	arrows.clear()
	for n in get_children():
		n.queue_free()
	if lv.hero.bird:
		lv.hero.bird.rotation = Vector3.ZERO
		lv.hero.bird.weary = 1.0


func again() -> void:
	if on or act == WAITS:
		return
	_clean()
	lv.hero.mounted = false
	lv.hero.flying = false
	act = WAITS
	blows = 0
	gap = 40.0
	_fall = 0.0
