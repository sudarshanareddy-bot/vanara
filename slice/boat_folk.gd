class_name SliceBoatFolk
extends RefCounted
## The people in the grandmother's boat: she steers, eight sit at the oars, the others look on. river_boat.gd asks them
## to row; when it comes to blows they crouch. Places are in the boat's own metres: +x left, +z towards the bow.

const BEAT := 2.3 ## seconds from one stroke to the next

var boat: SliceRiverBoat
var lady: SliceVanara ## the boatwoman
var rowers: Array[SliceVanara] = []
var others: Array[SliceVanara] = []
var child: SliceVanara
var drummer: SliceVanara
var _dt := 0.0
var _tuck := PackedFloat32Array([0, 0, 0, 0, 0, 0, 0, 0]) ## 1: this oar is drawn in, there is stone beside it
var _k := 0.0 ## 0 the oars are shipped, 1 in the water
var _t := 0.0
var _pot := 0.6
var _hit := 0.0
var _pan: Node3D


func _init(b: SliceRiverBoat) -> void:
	boat = b
	lady = _one("mother", "", Vector3(-0.35, 0, -6.95), 0.0, 0.94)
	lady.top_level = true # the story speaks with people by their places in the world
	var looks := ["hillman1", "maid1", "soldier", "scout", "maid2", "hillman2", "gandhamadana", "maid1"]
	for i in 8:
		var o: Node3D = boat.hull.oars[i]
		rowers.append(_one(looks[i], ["", "", "", "", "", "", "", "e0c8a0"][i], Vector3(1.98 * float(o.get_meta("side")), 0, SliceRiverHull.ROWS[i / 2]), PI, 0.95))
	var mother := _one("maid2", "", Vector3(1.35, 0, -4.7), 0.5, 0.96)
	var baby := SliceProps.make("child")
	baby.scale = Vector3.ONE * 0.62
	mother.add_child(baby)
	baby.position = Vector3(0.0, 0.42, 0.30)
	if baby is SliceKid and baby.who:
		baby.who.set_meta("hangs", true) # on his mother's lap, not on the deck (tools/check.sh floating)
	others.append(mother)
	others.append(_one("elder", "", Vector3(-1.45, 0, -4.6), -0.3, 0.93))
	others.append(_one("maid1", "", Vector3(0.55, 0, -5.7), 0.2, 0.95))
	child = _one("child", "", Vector3(-0.55, 0, -4.75), 0.0, 1.0)
	others.append(child)
	drummer = _one("child", "", Vector3(0.35, 0, -4.35), 0.0, 1.0)
	_pan = Node3D.new() # his cooking pot, upside down between his knees
	boat.add_child(_pan)
	_pan.position = Vector3(0.35, SliceRiverHull.DECK, -4.02)
	SliceCarved.put(_pan, SliceCarved.turned([[0.21, 0.0], [0.23, 0.02], [0.22, 0.12], [0.13, 0.20], [0.0, 0.22]], 18), SliceCarved.bronze())


## who: a body of the cast (slice/characters); tint: only for one who has none of his own.
func _one(who: String, tint: String, at: Vector3, yaw: float, size: float) -> SliceVanara:
	var v := SliceVanara.new()
	v.set_meta("who", who)
	boat.add_child(v)
	v.setup("chapala" if who in ["mother", "maid1", "maid2"] else "runner", Color(tint) if tint != "" else Color.WHITE)
	v.scale = Vector3.ONE * size
	v.position = at + Vector3(0, SliceRiverHull.DECK, 0)
	v.rotation.y = yaw
	v.facing = yaw
	return v


func all() -> Array[SliceVanara]:
	return ([lady, drummer] as Array[SliceVanara]) + rowers + others


func tick(dt: float, rowing: bool, fight: bool, pull := 1.0) -> void:
	_dt = dt
	_k = move_toward(_k, 1.0 if rowing else 0.0, dt * 0.9)
	_t += dt / BEAT * TAU * (1.0 if rowing else 0.0)
	for v in all():
		v.tick_common(dt)
	lady.play_clip("Idle", 0.3)
	_steer()
	for i in 8:
		_row(i, fight, pull)
	for v in others:
		v.play_clip("Crouch_Idle" if fight else "Sitting_Idle" if v != child else "Idle", 0.35)
	drummer.play_clip("Crouch_Idle" if fight else "Sitting_Idle", 0.35)
	var h := boat.lv.hero
	for v in others + [lady]:
		v.eyes.at = h.position + Vector3(0, 1.5, 0) if h.position.distance_to(v.global_position) < 9.0 and not rowing else Vector3.INF
	if rowing:
		_drum(dt)


## She stands at the stern, wherever the boat is.
func stand() -> void:
	var p := boat.hull.to_global(Vector3(-0.35, SliceRiverHull.DECK, -6.95))
	lady.facing = boat.rotation.y
	lady.global_transform = Transform3D(Basis(Vector3.UP, lady.facing).scaled(Vector3.ONE * 0.94), p)


## Both her hands on the steering oar, which follows the river.
func _steer() -> void:
	var r := boat.hull.rudder
	r.rotation.y = lerpf(r.rotation.y, clampf(-boat.turning * 2.2, -0.35, 0.35), 0.05)
	var l := SliceLimbs.on(lady.skel)
	var b := boat.global_transform.basis.orthonormalized()
	var a := r.to_global(Vector3(0, 0.62, 1.05))
	var c := r.to_global(Vector3(0, 0.46, 0.80))
	l.aim("hand.R", a, 1.0, b * Vector3(-1, -0.6, -0.4))
	l.aim("hand.L", c, 1.0, b * Vector3(1, -0.6, -0.4))


func _row(i: int, fight: bool, pull: float) -> void:
	var v := rowers[i]
	var o: Node3D = boat.hull.oars[i]
	var side: float = o.get_meta("side")
	var l := SliceLimbs.on(v.skel)
	var a := _t + 0.12 * sin(i * 5.1) # they are no soldiers: not quite together
	var sweep := cos(a) # +1: the blade is far aft, at the end of the pull
	var dip := maxf(0.0, -sin(a)) # the blade is in the water while they pull
	# shipped: laid along the rail, blades up and aft
	var turn := lerpf(side * 1.18, side * 0.42 * sweep, _k)
	var low := lerpf(0.10, lerpf(0.12, -0.50, clampf(dip * 1.8, 0.0, 1.0)), _k)
	# beside a quay, a weir or a rock each oar is laid close along the rail
	var out := boat.global_transform.basis.x.normalized() * side
	var ahead := boat.global_transform.basis.z.normalized()
	var foot := Vector3(o.global_position.x, SliceWorld.WATER + 0.7, o.global_position.z)
	var stone := false
	for q in [[1.4, -1.0], [2.6, 1.0], [2.6, -1.6], [4.1, 0.0]]:
		stone = stone or boat.lv.world.solid(foot + out * float(q[0]) + ahead * float(q[1]))
	_tuck[i] = move_toward(_tuck[i], 1.0 if stone else 0.0, _dt * (2.6 if stone else 0.8))
	var tuck := smoothstep(0.0, 1.0, _tuck[i])
	turn = lerpf(turn, side * 1.52, tuck)
	low = lerpf(low, 0.13, tuck)
	o.rotation = Vector3(0, turn, side * low)
	v.play_clip("Crouch_Idle" if fight else "Sitting_Idle", 0.3)
	if _k < 0.05 or fight or tuck > 0.6:
		l.bend = 0.0
		return
	var b := boat.global_transform.basis.orthonormalized()
	l.bend = (0.12 - 0.24 * sweep) * _k * pull
	for q in [["hand.R", -0.86], ["hand.L", -0.62]]:
		l.aim(q[0], o.to_global(Vector3(side * float(q[1]), 0.03, 0)), smoothstep(0.1, 0.8, _k), b * Vector3(-0.5 if q[0] == "hand.L" else 0.5, -1.0, 0.0))
	if dip > 0.2 and randf() < 0.18:
		var p := o.to_global(Vector3(side * 3.6, 0, 0))
		SliceBits.of(boat.lv).throw("drop", 2, Vector3(p.x, SliceWorld.WATER + 0.04, p.z), {"spread": 40.0, "speed": [0.8, 2.0], "round": 0.2, "fall": 9.0, "life": [0.25, 0.5], "size": [0.03, 0.08], "colours": [Color(0.86, 0.95, 0.96)]})


## He beats time on a cooking pot, and he beats it wrong.
func _drum(dt: float) -> void:
	_pot -= dt
	_hit = maxf(0.0, _hit - dt * 5.0)
	if _pot <= 0.0:
		_pot = [0.55, 1.15, 0.5, 1.7, 0.85, 0.32, 1.4].pick_random()
		_hit = 1.0
		boat.lv.audio.play_at("bell", _pan.global_position, -11.0, 2.1)
	var l := SliceLimbs.on(drummer.skel)
	var top := _pan.global_position + Vector3(0, 0.26 + 0.34 * (1.0 - _hit), 0)
	l.aim("hand.R", top + boat.global_transform.basis.x * -0.05, 1.0)
	l.aim("hand.L", _pan.global_position + Vector3(0, 0.18, 0) + boat.global_transform.basis.x * 0.2, 0.9)


## Something hits the boat: they hold on to each other.
func startle() -> void:
	for v in others + rowers:
		if v.anim.has_animation("Hit_Chest") and randf() < 0.5:
			v.play_action("Hit_Chest", 0.8)
