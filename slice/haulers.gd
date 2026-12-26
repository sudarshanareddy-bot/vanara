class_name SliceHaulers
extends Node3D
## Companies who wait for a rope, and then hold a giant with it. In a level's file:
##   "haulers": {"n": 4, "step": the id of a "carry" step that makes "company",
##               "stands": [[x, z], ...] where each company waits (the step's `to`),
##               "goes": [facts], "holds": [[x, z], ...] where each stands after that, round the giant}
## With the rope in their hands they stretch it; while the giant lies on his hand or
## somebody climbs him, the three ropes run taut to his ankles.
## Seen only: they hit nothing and block nobody.

const GAP := 1.15 ## metres between two men on the rope
const NEAR := 42.0 ## farther from the hero they rest

var lv: SliceLevel
var _bands: Array = [] ## {men, rope, at, face, home, k}
var _pull := 0.0 ## 0 the rope is slack, 1 it holds him
var _step: SliceTask
var _to: Array = []


const INWARD := 5.0 ## m

func setup(level: SliceLevel) -> void:
	lv = level
	var d: Dictionary = lv.plan.d.haulers
	var hemp := StandardMaterial3D.new()
	hemp.albedo_color = Color(0.78, 0.63, 0.40)
	hemp.roughness = 1.0
	for i in d.stands.size():
		var men: Array = []
		for m in int(d.n):
			var v := SliceVanara.new()
			v.wakeful = true
			v.set_meta("who", PolyGame.of_crowd("runner", "", i * int(d.n) + m))
			add_child(v)
			v.setup("runner", [Color("ffffff"), Color("e0c8a8"), Color("c8c0b8")][(i + m) % 3])
			v.play_clip("Idle", 0.0)
			v.anim.seek(randf() * 2.0, true)
			men.append(v)
		var rope := MeshInstance3D.new()
		rope.mesh = ImmediateMesh.new()
		rope.material_override = hemp
		rope.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(rope)
		_bands.append({"men": men, "rope": rope, "goes": false})
	for b in _bands.size():
		_stand(b, d.stands[b])
	hush(false)


func hush(quiet: bool) -> void:
	visible = not quiet


## They stand in a row that points at the giant's ground.
func _stand(i: int, at: Array) -> void:
	for m in _bands[i].men.size():
		var v: SliceVanara = _bands[i].men[m]
		var s := _spot(i, m, at)
		v.position = s
		v.rotation.y = _yaw(s)


func _aim() -> Vector3:
	var b: Dictionary = lv.plan.d.boss if lv.plan.d.boss is Dictionary else {}
	return lv.ground(b.get("at", [0, 0]))


func _yaw(p: Vector3) -> float:
	var w := _aim() - p
	return atan2(w.x, w.z)


func _spot(_i: int, m: int, at: Array) -> Vector3:
	var p := lv.ground(at)
	var back := (p - _aim()) * Vector3(1, 0, 1)
	p += back.normalized() * GAP * m
	p.y = lv.height_at(p.x, p.z)
	return p


## When he sinks down they run in out of the dust, and out again before he rises.
func _hold(at: Array, foe: Node3D) -> Array:
	if foe == null:
		return at
	var in_ := Vector2(at[0], at[1]).move_toward(Vector2(_aim().x, _aim().z), INWARD)
	return at if in_.distance_to(Vector2(foe.global_position.x, foe.global_position.z)) < 6.0 else [in_.x, in_.y]


func _has_rope(i: int) -> bool:
	if _step == null:
		_step = lv._mission(lv.plan.d.haulers.step)
	if _step == null:
		return false
	return _step.done or lv.stage == "boss" or _step.get("_full").any(func(f): return is_instance_valid(f) and f.get_meta("slot") == i)


func tick(dt: float) -> void:
	visible = lv.stage != "won"
	if not visible:
		return
	var d: Dictionary = lv.plan.d.haulers
	var goes: bool = lv.stage == "boss" or lv.story.holds(d.goes)
	var foe := _giant()
	var held: bool = foe != null and (foe.rider != null or foe.state in ["rest", "ridden"])
	_pull = move_toward(_pull, 1.0 if held else 0.0, dt * 2.5)
	for i in _bands.size():
		var b: Dictionary = _bands[i]
		var near: bool = b.men[0].position.distance_to(lv.hero.position) < NEAR or held
		for v in b.men:
			v.process_mode = Node.PROCESS_MODE_INHERIT if near or goes else Node.PROCESS_MODE_DISABLED
		var roped := _has_rope(i)
		var still := true
		for m in b.men.size():
			if not _walk(b.men[m], _spot(i, m, _hold(d.holds[i], foe if held else null) if goes else d.stands[i]), dt):
				still = false
		b.rope.visible = roped and still
		if near:
			for v in b.men:
				if roped and still:
					_grip(v)
				else:
					SliceLimbs.on(v.skel).rest()
			if roped and still:
				_draw(i, foe if goes else null)


## True once he stands where he belongs.
func _walk(v: SliceVanara, to: Vector3, dt: float) -> bool:
	var way := (to - v.position) * Vector3(1, 0, 1)
	if way.length() < 0.12:
		v.rotation.y = lerp_angle(v.rotation.y, _yaw(v.position) - 0.35, minf(dt * 6.0, 1.0))
		v.play_clip("Idle", 0.3)
		return true
	if way.length() > 14.0 and lv.stage == "boss": # he came back to this fight: they stand there already
		v.position = to
		return true
	v.position += way.normalized() * minf(5.2 * dt, way.length())
	v.position.y = lv.height_at(v.position.x, v.position.z)
	v.rotation.y = lerp_angle(v.rotation.y, atan2(way.x, way.z), minf(dt * 8.0, 1.0))
	v.play_clip("Jog_Fwd", 0.2, 5.2 / v.stride)
	return false


func _giant() -> Node:
	return lv.boss if is_instance_valid(lv.boss) and lv.boss is SliceGiant and not lv.boss.dead else null


## Where the rope runs past him: at his belt, a hand's breadth before him.
func _line(v: SliceVanara) -> Vector3:
	var b := Basis(Vector3.UP, _yaw(v.position))
	return v.position + b * Vector3(-0.24, 1.0 - 0.1 * _pull, 0.1)


## Feet wide, his weight against the pull, both hands round the rope.
func _grip(v: SliceVanara) -> void:
	var l := SliceLimbs.on(v.skel)
	l.brace(0.25 + 0.6 * _pull)
	var ahead := Basis(Vector3.UP, _yaw(v.position)) * Vector3.BACK
	var sway := sin(lv.elapsed * 2.6 + v.position.x) * 0.03 * _pull
	l.bend = lerpf(0.04, -0.3, _pull) + sway
	var p := _line(v)
	l.aim("hand.L", p + ahead * 0.36, 1.0, Vector3.DOWN + ahead * 0.2, Vector3.ZERO, Vector3.ZERO, 1.0)
	l.aim("hand.R", p - ahead * 0.02, 1.0, Vector3.DOWN - ahead * 0.4, Vector3.ZERO, Vector3.ZERO, 1.0)


func _draw(i: int, foe: Node) -> void:
	var b: Dictionary = _bands[i]
	var pts: PackedVector3Array = []
	var first: SliceVanara = b.men[0]
	var last: SliceVanara = b.men[-1]
	var front := _line(first)
	var ahead := Basis(Vector3.UP, _yaw(first.position)) * Vector3.BACK
	if foe:
		var foot: Vector3 = foe._joint("DEF-foot.L" if i % 2 == 0 else "DEF-foot.R") + Vector3(0, 0.45, 0)
		var a0 := atan2(front.x - foot.x, front.z - foot.z)
		for k in 25: # twice round his ankle
			var a := a0 + TAU * 2.0 * (24 - k) / 24.0
			pts.append(foot + Vector3(sin(a) * 0.62, 0.16 * (24 - k) / 24.0, cos(a) * 0.62))
		foot += Vector3(sin(a0), 0, cos(a0)) * 0.62
		for k in 12: # taut it is a line; slack it lies in the grass between them
			var t := 1.0 - k / 12.0
			var p := front.lerp(foot, t)
			var low := lv.height_at(p.x, p.z) + 0.06
			pts.append(p.lerp(Vector3(p.x, maxf(low, p.y - 6.0 * t * (1.0 - t)), p.z), 1.0 - _pull))
	else:
		for k in range(5, 0, -1):
			var p := front + ahead * k * 0.55
			p.y = maxf(lv.height_at(p.x, p.z) + 0.05, front.y - 0.14 * k * k)
			pts.append(p)
	for v in b.men:
		pts.append(_line(v) + ahead * 0.36)
		pts.append(_line(v))
	var end := _line(last)
	for k in range(1, 6):
		var p := end - ahead * k * 0.4
		p.y = maxf(lv.height_at(p.x, p.z) + 0.05, end.y - 0.16 * k * k)
		pts.append(p)
	_tube(b.rope.mesh, pts, 0.075 if foe else 0.045) # what holds a mountain is as thick as an arm


func _tube(im: ImmediateMesh, pts: PackedVector3Array, r: float) -> void:
	im.clear_surfaces()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array = []
	for i in pts.size():
		var way := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var side := way.cross(Vector3.UP).normalized()
		var up := side.cross(way)
		rings.append([side, up])
	for i in pts.size() - 1:
		for s in 5:
			var a := TAU * s / 5.0
			var c := TAU * (s + 1) / 5.0
			var n0: Vector3 = rings[i][0] * cos(a) + rings[i][1] * sin(a)
			var n1: Vector3 = rings[i][0] * cos(c) + rings[i][1] * sin(c)
			var m0: Vector3 = rings[i + 1][0] * cos(a) + rings[i + 1][1] * sin(a)
			var m1: Vector3 = rings[i + 1][0] * cos(c) + rings[i + 1][1] * sin(c)
			for q in [[n0, i], [m0, i + 1], [m1, i + 1], [n0, i], [m1, i + 1], [n1, i]]:
				im.surface_set_normal(q[0])
				im.surface_add_vertex(pts[q[1]] + q[0] * r)
	im.surface_end()
