class_name SliceClear
extends SliceLimbs
## Keeps arms and weapons out of the body while somebody strikes. The blows were made for Angada's
## first body; on a broad chest or a great belly the same movement goes through it. This measures
## the body once (an oval for each part of trunk and legs, the thickness of the forearms, the length
## of the weapon) and, at every picture, moves elbow, hand and shaft just as far out as they lie inside.
## Every model gets it in SliceCharacters.put; it needs nothing by hand.

const TRUNK := ["DEF-hips", "DEF-spine.001", "DEF-spine.002", "DEF-spine.003", "DEF-head"]
const LEGS := ["DEF-thigh.L", "DEF-thigh.R", "DEF-shin.L", "DEF-shin.R"]
const REST := ["Idle", "Bound_Run", "Perch", "Wade", "Arms_", "Hear_", "Talk_", "Walk", "Jog", "Run", "Sprint", "Crouch", "Bow_Draw", "Climb", "Swim", "Sit", "Leap_", "Freefall", "Polearm_Run", "Polearm_Idle", "Rope", "Tail", "Side_", "Back_Off", "Notice"] ## clips that never need it begin so

const SEEN := 38.0 ## metres: from farther away nobody sees it

static var spent := [0, 0] ## for checks: microseconds and pictures
static var off := false ## for comparing in a test
static var _sizes := {}

var who := ""
var worst := {"arm": 0.0, "shaft": 0.0} ## for checks: metres that still lay inside at the last picture
var _m := {}
var _player: AnimationPlayer
var _ease := {} ## what is smoothed from picture to picture
var _much := 0.0
var _own := false ## his clips have limits for his joints (SliceForge.JOINTS)
var _quick := 40.0 ## how fast it follows what it finds
var _clip := ""
var _rings: Array[Ring] = []
var _search := true ## foes look for the way out in every other picture, and by turns; what they found is followed in each
var _wall := Transform3D() ## the row of heads, if he has one, and the way back
var _wall_inv := Transform3D()


## One oval of trunk or leg, and where it is now.
class Ring:
	var bone := -1
	var leg := false
	var low := 0.0
	var high := 0.0
	var mid := Vector3()
	var a := 0.0
	var b := 0.0
	var rest := Transform3D()
	var now := Transform3D()
	var inv := Transform3D()


static func ring(q: Dictionary, sk: Skeleton3D, now := Transform3D()) -> Ring:
	var o := Ring.new()
	o.bone = sk.find_bone(q.bone)
	for k in ["leg", "low", "high", "mid", "a", "b", "rest"]:
		o.set(k, q[k])
	o.now = now
	o.inv = now.affine_inverse()
	return o


static func give(sk: Skeleton3D, who_: String) -> SliceClear:
	var m := SliceClear.new()
	m.name = "Clear"
	m.who = who_
	if SliceManners.life(who_).get("joints", false): # his clips are made clear of his body already: what is left must not make his hands tremble
		m._quick = 11.0
		m._own = true
	sk.add_child(m)
	return m


## The body's measures in metres of the game's skeleton, as it stands with its arms out.
static func measure(sk: Skeleton3D, name_: String) -> Dictionary:
	if _sizes.has(name_):
		return _sizes[name_]
	var body := sk.get_node_or_null("PolyBody") as MeshInstance3D
	var out := {"rings": [], "arm": {}}
	_sizes[name_] = out
	if body == null or body.skin == null:
		return out
	var carry: Array[Transform3D] = []
	var bone: Array[String] = []
	for b in body.skin.get_bind_count():
		var n := String(body.skin.get_bind_name(b))
		bone.append(n)
		var i := sk.find_bone(n)
		carry.append((sk.get_bone_global_rest(i) if i >= 0 else Transform3D()) * body.skin.get_bind_pose(b))
	var points := {}
	for s in body.mesh.get_surface_count():
		var a := body.mesh.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var ix: PackedInt32Array = a[Mesh.ARRAY_BONES]
		var w: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
		var per := ix.size() / maxi(v.size(), 1)
		for i in range(0, v.size(), maxi(1, v.size() / 5000)):
			var best := 0
			for k in range(1, per):
				if w[i * per + k] > w[i * per + best]:
					best = k
			var b := ix[i * per + best]
			(points.get_or_add(bone[b], []) as Array).append(carry[b] * v[i])
	for n in TRUNK + LEGS:
		var p: Array = points.get(n, [])
		if p.size() < 12:
			continue
		var i := sk.find_bone(n)
		var at := sk.get_bone_global_rest(i).origin
		var leg: bool = n in LEGS
		var xs: Array[float] = []
		var ys: Array[float] = []
		var zs: Array[float] = []
		for q: Vector3 in p:
			if n == "DEF-head" and absf(q.x) > 0.17: # ten heads, or a wide crown, are no wall
				continue
			xs.append(q.x)
			ys.append(q.y)
			zs.append(q.z)
		xs.sort()
		ys.sort()
		zs.sort()
		if n == "DEF-head":
			_row(p, sk, out)
		var last := xs.size() - 1
		var lo := int(last * 0.05)
		var hi := int(last * 0.95)
		var a_ := (xs[hi] - xs[lo]) * 0.5
		var b_ := (zs[hi] - zs[lo]) * 0.5
		out.rings.append({"bone": n, "mid": Vector3((xs[hi] + xs[lo]) * 0.5, 0, (zs[hi] + zs[lo]) * 0.5), "a": maxf(a_, 0.04), "b": maxf(b_, 0.04), "low": ys[lo], "high": ys[hi], "leg": leg, "rest": Transform3D(sk.get_bone_global_rest(i)).affine_inverse(), "at": at})
	for s in ["L", "R"]: # how thick a forearm is, bracers and all
		var p: Array = points.get("DEF-forearm." + s, [])
		var e := sk.get_bone_global_rest(sk.find_bone("DEF-forearm." + s)).origin
		var h := sk.get_bone_global_rest(sk.find_bone("DEF-hand." + s)).origin
		var line := (h - e).normalized()
		var r: Array[float] = []
		for q: Vector3 in p:
			r.append((q - e - line * (q - e).dot(line)).length())
		r.sort()
		out.arm[s] = clampf(r[int(r.size() * 0.7)], 0.03, 0.16) if r.size() > 4 else 0.05
	return out


## Ravana's heads stand in a row wider than his shoulders: raised arms and weapons stay in front of it.
static func _row(points: Array, sk: Skeleton3D, out: Dictionary) -> void:
	var side: Array = points.filter(func(q: Vector3) -> bool: return absf(q.x) > 0.25)
	if side.size() < 40:
		return
	var box := AABB(side[0], Vector3.ZERO)
	for q: Vector3 in side:
		box = box.expand(q)
	if box.size.x > 0.9:
		out.row = {"box": box, "rest": sk.get_bone_global_rest(sk.find_bone("DEF-head")).affine_inverse()}


## The way out of that row: forward, or down below the chins, whichever is shorter. Behind it is no place for a hand
## either, or it would have to come through on its way to the blow.
func _off_row(p: Vector3, r: float) -> Vector3:
	var l: Vector3 = _wall_inv * p
	var b: AABB = _m.row.box
	if absf(l.x) > b.end.x + r or l.y < b.position.y - r or l.y > b.end.y + r or l.z > b.end.z + r or l.z < b.position.z - 0.5:
		return Vector3.ZERO
	var fwd := b.end.z + r - l.z
	var down := l.y - b.position.y + r
	return _wall.basis * (Vector3(0, 0, fwd) if fwd < down else Vector3(0, -down, 0))


## Where the heads are now; before anything is asked of _out().
func _see_row(sk: Skeleton3D) -> void:
	if _m.has("row"):
		_wall = sk.get_bone_global_pose(sk.find_bone("DEF-head")) * (_m.row.rest as Transform3D)
		_wall_inv = _wall.affine_inverse()


## How to come out of the body from here: the shortest way for a ball of this size; ZERO if it is not inside.
func _out(p: Vector3, r: float, legs: bool) -> Vector3:
	var best := _off_row(p, r) if _m.has("row") else Vector3.ZERO
	for q in _rings:
		if q.leg and not legs:
			continue
		var l := q.inv * p
		if l.y < q.low - r * 0.4 or l.y > q.high + r * 0.4:
			continue
		var d := Vector2(l.x - q.mid.x, l.z - q.mid.z)
		var a := q.a + r
		var b := q.b + r
		if absf(d.x) >= a or absf(d.y) >= b:
			continue
		var e := sqrt(d.x * d.x / (a * a) + d.y * d.y / (b * b))
		if e >= 1.0:
			continue
		var way := d / maxf(e, 0.001) - d if e > 0.12 else Vector2(0, b)
		var x: Vector3 = q.now.basis * Vector3(way.x, 0, way.y)
		if x.length() > best.length():
			best = x
	return best


func _playing() -> String:
	var sk := get_skeleton()
	if _player == null or not is_instance_valid(_player) or not _player.is_playing():
		if sk.has_meta("player"):
			_player = sk.get_meta("player")
		else:
			for a in sk.get_parent().find_children("*", "AnimationPlayer", true, false) + sk.get_parent().get_parent().find_children("*", "AnimationPlayer", true, false):
				if a.is_playing():
					_player = a
					break
	return _player.current_animation if _player else ""


func _smooth(key: String, to: Vector3, dt: float) -> Vector3:
	var v: Vector3 = (_ease.get(key, Vector3.ZERO) as Vector3).lerp(to, clampf(dt * _quick, 0.0, 1.0))
	_ease[key] = v
	return v


func _process_modification_with_delta(dt: float) -> void:
	worst.arm = 0.0
	worst.shaft = 0.0
	var sk := get_skeleton()
	var eye := get_viewport().get_camera_3d()
	if eye and eye.global_position.distance_squared_to(sk.global_position) > SEEN * SEEN and not has_meta("check"):
		return
	var clip := _playing()
	if clip.ends_with("_Ready") and SliceManners.library(who, null) != null: # made on his own body, and the search below trembles where he only waits
		clip = ""
	var on := clip != "" and not REST.any(func(r: String) -> bool: return clip.begins_with(r))
	if SliceTrialAngada.clean and SliceTrialAngada.LIES.any(func(x: String) -> bool: return clip.begins_with(x)):
		on = false # his hand is meant to lie on the ground or on his knee
	var second := sk.get_node_or_null("SecondHand") as PolySecondHand
	if on and second and second.both(): # made so by hand; pushing one arm out would tear his fist off the shaft
		on = false
	_much = move_toward(_much, 1.0 if on else 0.0, dt * 8.0)
	if _much <= 0.0:
		if not _ease.is_empty():
			for s in ["R", "L"]: # the staff is held in its middle again
				var h := _held(sk, s)
				if not h.is_empty() and h[0].has_meta("base"):
					h[0].transform = h[0].get_meta("base")
		_ease.clear()
		return
	if _m.is_empty():
		_m = measure(sk, who)
	var began := Time.get_ticks_usec()
	if _rings.is_empty():
		for q: Dictionary in _m.rings:
			_rings.append(ring(q, sk))
	for q in _rings: # where each part of him is now
		q.now = sk.get_bone_global_pose(q.bone) * q.rest
		q.inv = q.now.affine_inverse()
	_search = who == "angada" or has_meta("check") or (Engine.get_process_frames() + (get_instance_id() >> 4)) % 2 == 0
	_see_row(sk)
	_clip = clip if on else _clip
	var right := _held(sk, "R")
	var left := _held(sk, "L")
	var at := 0.0
	var near := INF
	if not off:
		if not right.is_empty(): # where his left hand is on the shaft, as the blow was made
			var x: Transform3D = sk.get_bone_global_pose(sk.find_bone("DEF-hand.R")) * ((right[0] as Node3D).get_meta("base", (right[0] as Node3D).transform) as Transform3D)
			var f := _fist(sk, sk.get_bone_global_pose(sk.find_bone("DEF-hand.L")))
			var y := x.basis.y.normalized()
			at = clampf((f - x.origin).dot(y), -0.4, 0.5)
			near = f.distance_to(x.origin + y * at)
			if absf(at) < 0.1:
				at = -0.12 if at <= 0.0 else 0.12
		_arm(sk, "R", _m.arm.get("R", 0.05), dt)
		if not right.is_empty():
			_shaft(sk, "R", right, dt)
			_arm(sk, "R", _m.arm.get("R", 0.05), dt, false)
		_arm(sk, "L", _m.arm.get("L", 0.05), dt, right.is_empty() or not _second(sk, right, at, near, dt))
		if not left.is_empty():
			_shaft(sk, "L", left, dt)
	if not off:
		spent[0] += Time.get_ticks_usec() - began
		spent[1] += 1
	for s in ["R", "L"]:
		_look(sk, s, _m.arm.get(s, 0.05))


## The least change that brings an arm out: the elbow swung round the line from shoulder to wrist, and,
## if `free`, the hand moved. The hand keeps the turn it has.
func _arm(sk: Skeleton3D, s: String, thick: float, dt: float, free := true) -> void:
	var chain: Array = CHAINS["hand." + s]
	var ic := sk.find_bone(chain[2])
	var a := sk.get_bone_global_pose(sk.find_bone(chain[0])).origin
	var e := sk.get_bone_global_pose(sk.find_bone(chain[1])).origin
	var hand := sk.get_bone_global_pose(ic)
	var c := hand.origin
	var knuckle := sk.get_bone_global_pose(sk.find_bone("DEF-f_middle.01." + s)).origin - c
	var l1 := a.distance_to(e)
	var l2 := e.distance_to(c)
	var bent := e - (a + c) * 0.5
	var key := ("arm" if free else "elbow") + s
	var spot := func(v: Array) -> Array: # [elbow, wrist] for [swing, hand moved]
		var to: Vector3 = c + v[1]
		var way := to - a
		var d := clampf(way.length(), absf(l1 - l2) + 0.01, (l1 + l2) * 0.995)
		var dir := way.normalized()
		var out := bent - dir * bent.dot(dir)
		if out.length() < 0.001:
			out = dir.cross(Vector3.UP)
		out = Quaternion(dir, v[0]) * out.normalized()
		var k := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
		return [a + dir * k + out * sqrt(maxf(0.0, l1 * l1 - k * k)), a + dir * d, out]
	var worth := func(v: Array) -> float:
		var p: Array = spot.call(v)
		var x := _out(p[0], thick, false).length() + _out((p[0] as Vector3).lerp(p[1], 0.5), thick, false).length() + _out(p[1], thick * 0.9, false).length() + _out((p[1] as Vector3) + knuckle, thick * 0.8, false).length() * 0.7
		x += _out(a.lerp(p[0], 0.75), thick * 0.6, false).length() * 0.5
		return x + 0.02 * absf(v[0]) + 0.10 * (v[1] as Vector3).length()
	var now: Array = _ease.get("find" + key, [0.0, Vector3.ZERO])
	var none := [0.0, Vector3.ZERO]
	var best := 0.0
	if _search:
		best = worth.call(now)
		var zero: float = worth.call(none)
		if zero <= best:
			best = zero
			now = none
	if best > 0.003:
		for step: float in [0.6, 0.3, 0.12]:
			for r in 2:
				var was := best
				var ways: Array = [[step, Vector3.ZERO], [-step, Vector3.ZERO]]
				if free:
					var push := _out(c, thick, false) + _out(e.lerp(c, 0.5), thick, false)
					var fwd := push.normalized() if push.length() > 0.01 else Vector3.BACK
					for w: Vector3 in [fwd, Vector3.UP, Vector3.DOWN, Vector3.LEFT, Vector3.RIGHT, -fwd]:
						ways.append([0.0, w * step * 0.45])
				for w in ways:
					var v := [now[0] + w[0], now[1] + w[1]]
					if absf(v[0]) > (0.8 if _own else 2.2) or (v[1] as Vector3).length() > 0.42:
						continue
					var x: float = worth.call(v)
					if x < best:
						best = x
						now = v
				if was == best:
					break
	_ease["find" + key] = now
	var both := _smooth(key + "s", Vector3(now[0], 0, 0), dt)
	var moved := _smooth(key + "m", now[1], dt)
	if absf(both.x) < 0.01 and moved.length() < 0.003:
		return
	var p: Array = spot.call([both.x * _much, moved * _much])
	_reach(sk, chain, p[1], 1.0, p[2], false, Vector3.UP)
	sk.set_bone_global_pose(ic, Transform3D(hand.basis, sk.get_bone_global_pose(ic).origin))


## What he holds in this hand: [node, lowest and highest point along the shaft, thickness].
func _held(sk: Skeleton3D, s: String) -> Array:
	for n in ["Weapon" + s, "GadaHand" if s == "R" else ""]:
		var att := sk.get_node_or_null(NodePath(n)) as Node3D if n != "" else null
		if att == null or not att.visible:
			continue
		for m in att.get_children():
			if m is MeshInstance3D and m.visible and m.mesh and not String(m.name) in ["bow", "unstrung", "kodanda", "bow_royal", "shield", "targe"]:
				if not m.has_meta("long"):
					var box: AABB = m.mesh.get_aabb()
					m.set_meta("long", [box.position.y, box.end.y])
				var long: Array = m.get_meta("long")
				return [m, long[0], long[1], 0.03]
	return []


## How deep a shaft lies in him (and in the ground), all its points together; `along` its way up from the fist.
func _cost(fist: Vector3, along: Vector3, low: float, high: float) -> float:
	var sum := 0.0
	var y := low
	while y < high + 0.01:
		if absf(y) > 0.13:
			var p := fist + along * y
			sum += _out(p, 0.035, true).length()
			sum += maxf(0.0, 0.03 - p.y) * 0.5
		y += (high - low) / 9.0
	return sum


func _shaft(sk: Skeleton3D, s: String, held: Array, dt: float) -> void:
	var node: Node3D = held[0]
	var c := sk.find_bone("DEF-hand." + s)
	var hand := sk.get_bone_global_pose(c)
	if not node.has_meta("base"):
		node.set_meta("base", node.transform)
	var base: Transform3D = node.get_meta("base")
	# a long staff is held in its middle; for a blow it slides through the fist until only a short end is behind
	var slide := maxf(0.0, -0.45 - float(held[1])) * smoothstep(0.0, 1.0, _much)
	if _clip.begins_with("Spear"):
		slide = 0.0
	node.transform = Transform3D(base.basis, base.origin + base.basis.y * slide)
	var low: float = held[1] + slide
	var high: float = held[2] + slide
	var fist := hand * base.origin
	var along := (hand.basis * base.basis.y).normalized()
	var side := along.cross(Vector3.UP if absf(along.y) < 0.9 else Vector3.BACK).normalized()
	var up := side.cross(along)
	var chest := sk.get_bone_global_pose(sk.find_bone("DEF-spine.002"))
	var away := ((fist - chest.origin) * Vector3(1, 0, 1)).normalized()
	# from where it was a moment ago to the least turn that brings it out: about his fist two ways, and the fist away from him
	var x: Vector3 = _ease.get("find" + s, Vector3.ZERO)
	var worth := func(v: Vector3) -> float:
		var a := (Quaternion(side, v.x) * Quaternion(up, v.y)) * along
		return _cost(fist + away * v.z, a, low, high) + 0.035 * (absf(v.x) + absf(v.y)) + 0.12 * absf(v.z)
	var best := 0.0
	if _search:
		best = worth.call(x)
		var none: float = worth.call(Vector3.ZERO)
		if none <= best:
			best = none
			x = Vector3.ZERO
	if best > 0.002:
		for step: float in [0.5, 0.25, 0.12, 0.05]:
			for i in 2:
				var was := best
				for d: Vector3 in [Vector3(step, 0, 0), Vector3(-step, 0, 0), Vector3(0, step, 0), Vector3(0, -step, 0), Vector3(0, 0, step * 0.4), Vector3(0, 0, -step * 0.4)]:
					var v := x + d
					if absf(v.x) > 1.5 or absf(v.y) > 1.5 or v.z < 0.0 or v.z > 0.3:
						continue
					var w: float = worth.call(v)
					if w < best:
						best = w
						x = v
				if was == best:
					break
	_ease["find" + s] = x
	var now := _smooth("shaft" + s, x, dt) * _much
	if now.length() < 0.003:
		return
	var q := Quaternion(side, now.x) * Quaternion(up, now.y)
	var wrist := fist + q * (hand.origin - fist) + away * now.z
	var e := sk.get_bone_global_pose(sk.find_bone("DEF-forearm." + s)).origin
	var a_ := sk.get_bone_global_pose(sk.find_bone("DEF-upper_arm." + s)).origin
	_reach(sk, CHAINS["hand." + s], wrist, 1.0, e - (a_ + hand.origin) * 0.5, false, Vector3.UP)
	sk.set_bone_global_pose(c, Transform3D(Basis(q) * hand.basis, sk.get_bone_global_pose(c).origin))


## The left hand goes with the shaft if the blow had it there.
func _second(sk: Skeleton3D, held: Array, at: float, near: float, dt: float) -> bool:
	var far := 0.12 if _own else 0.24 # a free hand that only passes the shaft does not snatch at it
	if near > far:
		return false
	var x: Transform3D = sk.get_bone_global_pose(sk.find_bone("DEF-hand.R")) * ((held[0] as Node3D).get_meta("base", (held[0] as Node3D).transform) as Transform3D)
	var hand := sk.get_bone_global_pose(sk.find_bone("DEF-hand.L"))
	var fist := _fist(sk, hand)
	var to := hand.origin + (x.origin + x.basis.y.normalized() * at - fist) * (1.0 - smoothstep(far - 0.08, far, near)) * _much
	_reach(sk, CHAINS["hand.L"], hand.origin + _smooth("second", to - hand.origin, dt), 1.0, Vector3.ZERO, false, Vector3.UP)
	sk.set_bone_global_pose(sk.find_bone("DEF-hand.L"), Transform3D(hand.basis, sk.get_bone_global_pose(sk.find_bone("DEF-hand.L")).origin))
	return true


func _fist(sk: Skeleton3D, hand: Transform3D) -> Vector3:
	var h: Array = (sk.get_meta("held") as Dictionary).L if sk.has_meta("held") else [0.1, -0.03, 0.0]
	var rest := sk.get_bone_global_rest(sk.find_bone("DEF-hand.L"))
	return hand * (rest.basis.inverse() * Vector3(h[0], h[1], h[2]))


## How much is still inside, for the checks.
func _look(sk: Skeleton3D, s: String, thick: float) -> void:
	if not has_meta("check"):
		return
	var e := sk.get_bone_global_pose(sk.find_bone("DEF-forearm." + s)).origin
	var hand := sk.get_bone_global_pose(sk.find_bone("DEF-hand." + s))
	for k in [0.0, 0.5, 1.0]:
		worst.arm = maxf(worst.arm, _out(e.lerp(hand.origin, k), thick * 0.7, false).length())
	var held := _held(sk, s)
	if held.is_empty():
		return
	var x: Transform3D = hand * (held[0] as Node3D).transform
	var y: float = held[1]
	while y <= held[2]:
		if absf(y) > 0.12:
			worst.shaft = maxf(worst.shaft, _out(x.origin + x.basis.y * y, 0.02, true).length())
		y += 0.08
