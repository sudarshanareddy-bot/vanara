class_name SliceTrap
extends Node3D
## What every trap has in common. One file per kind stands beside this one and
## says how it looks, what springs it and what it does. A level places them:
## "traps": [{"kind": "pit", "at": [x, z], ...}]; whatever is left out comes
## from first() of that kind.

const FAR := 26.0 ## nothing further away than this is looked at each frame

var lv: SliceLevel
var man: SliceTraps
var d := {}
var id := ""
var at := Vector3.ZERO
var mine := false ## Angada set it
var state := "set" ## set, sprung (it has done its work, and comes back after a fall), safe (made harmless for good)
var t := 0.0
var work := 0.0 ## 0..1 of the way to making it safe
var hits := 0
var _mark: MeshInstance3D


# ---- what each kind answers for itself
func first() -> Dictionary:
	return {}


func build() -> void:
	pass


func tick(_dt: float) -> void:
	pass


## Back as it was, after a fall.
func reset() -> void:
	pass


## Something heavy, fast or sharp touches this place. True when it stops there.
func hit(_p: Vector3, _r: float, _what: String) -> bool:
	return false


## What holding E does here, or "" when nothing can be done.
func say() -> String:
	return ""


func disarmed() -> void:
	pass


## Where his hands must be to make it safe.
func hand() -> Vector3:
	return at


func reach() -> float:
	return 1.7


func disarm_time() -> float:
	return 0.9


## The name a hint gives it.
func title() -> String:
	return "trap"


# ---- shared
func set_up(level: SliceLevel, m: SliceTraps, line: Dictionary, name_: String) -> void:
	lv = level
	man = m
	id = name_
	d = first()
	d.merge(line, true)
	if not d.has("at"): # a trip line stands for itself
		d.at = [(d.wire[0][0] + d.wire[1][0]) * 0.5, (d.wire[0][1] + d.wire[1][1]) * 0.5]
	at = lv.ground(d.at)
	position = at
	build()


func go(s: String) -> void:
	state = s
	t = 0.0


func ground(x: float, z: float) -> Vector3:
	return Vector3(x, lv.world.floor_at(Vector3(x, at.y + 1.2, z), 0.5, false).y, z)


## Rakshasas on their feet (or not) within r of p.
func foes(p: Vector3, r: float, high := 1.2) -> Array:
	return lv.demons.filter(func(o):
		return is_instance_valid(o) and not o.dead and o.visible and not o.state in ["dormant", "emerge", "blink", "leap"] and absf(o.position.y - p.y) < high and Vector2(o.position.x - p.x, o.position.z - p.z).length() < r)


## Do rakshasas mind this one? They know their own, unless they are running.
func blunders(o: SliceDemon) -> bool:
	return o.group != "boss" and not o.seized and (mine or not o.calm() or o.called)


func hero_in(p: Vector3, r: float, high := 0.5) -> bool:
	var h := lv.hero
	return not h.dead and h.caught == null and absf(h.position.y - p.y) < high and Vector2(h.position.x - p.x, h.position.z - p.z).length() < r


## Has anyone's shin crossed the line a-b this moment? [who] or [].
func tripped(a: Vector3, b: Vector3) -> Array:
	var h := lv.hero
	var near := func(p: Vector3) -> bool:
		var c := Geometry3D.get_closest_point_to_segment(p, a, b)
		return Vector2(p.x - c.x, p.z - c.z).length() < 0.3 and p.y - c.y < 0.32 and p.y - c.y > -0.9
	if not h.dead and h.caught == null and not h.crouching and h.mover.state == "ground" and h.dodge_t <= 0.0 and near.call(h.position):
		return [h]
	for o in foes((a + b) * 0.5, a.distance_to(b) * 0.5 + 1.0):
		if blunders(o) and near.call(o.position):
			return [o]
	return []


func wire(a: Vector3, b: Vector3) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.global_position = Vector3.ZERO
	var g := SliceGoods
	for p in [a, b]:
		var peg := g._turn(root, [[0.0, 0.42], [0.03, 0.4], [0.035, -0.1], [0.0, -0.12]], g.mat("peg", Color(0.36, 0.25, 0.15), 0.9), 7)
		peg.position = p
		peg.rotation = Vector3(0.12, 0, 0.1)
	rope(root, a + Vector3(0, 0.24, 0), b + Vector3(0, 0.24, 0), 0.014)
	return root


static func rope(root: Node3D, a: Vector3, b: Vector3, r := 0.02) -> MeshInstance3D:
	var g := SliceGoods
	var long := a.distance_to(b)
	var o := g._turn(root, [[r, 0.0], [r, long]], g.mat("traprope", Color(0.72, 0.58, 0.36), 0.9), 5)
	var up := (b - a).normalized()
	var side := up.cross(Vector3.RIGHT if absf(up.x) < 0.9 else Vector3.FORWARD).normalized()
	o.transform = Transform3D(Basis(side, up, side.cross(up)), a)
	return o


## Dead leaves lying in a heap: the sign that something is under them.
static func leaves(root: Node3D, r: float, n: int, seed_: int, fresh := false) -> MultiMeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var q := QuadMesh.new()
	q.size = Vector2(0.32, 0.42)
	q.orientation = PlaneMesh.FACE_Y
	var m := StandardMaterial3D.new()
	m.albedo_texture = SliceFx.leaf_tex()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.4
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 0.9
	q.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = q
	mm.instance_count = n
	var tones := [Color(0.46, 0.3, 0.13), Color(0.56, 0.4, 0.16), Color(0.34, 0.21, 0.1), Color(0.48, 0.42, 0.17)]
	if fresh:
		tones = [Color(0.3, 0.42, 0.14), Color(0.4, 0.5, 0.17), Color(0.55, 0.5, 0.2)]
	for i in n:
		var a := rng.randf() * TAU
		var far := r * sqrt(rng.randf()) * (1.0 + 0.12 * sin(a * 3.0))
		var b := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.35, 0.35)) * Basis(Vector3.FORWARD, rng.randf_range(-0.3, 0.3))
		mm.set_instance_transform(i, Transform3D(b.scaled(Vector3.ONE * rng.randf_range(0.8, 1.5)), Vector3(cos(a) * far, rng.randf_range(0.03, 0.1), sin(a) * far)))
		mm.set_instance_color(i, tones[rng.randi() % tones.size()])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	root.add_child(mi)
	return mi


## Crouching, he takes in every small thing: a ring shows what is amiss here.
func show_mark(k: float) -> void:
	if _mark == null:
		if k <= 0.0:
			return
		_mark = MeshInstance3D.new()
		var p := PlaneMesh.new()
		p.size = Vector2(2.4, 2.4)
		_mark.mesh = p
		_mark.material_override = SliceFx.ring_mat(Color(1.0, 0.62, 0.2) if not mine else Color(0.6, 1.0, 0.45))
		_mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_mark)
		_mark.global_position = at + Vector3(0, 0.14, 0)
	_mark.visible = k > 0.02
	_mark.scale = Vector3.ONE * (1.0 + 0.08 * sin(lv.elapsed * 3.0)) * clampf(k, 0.3, 1.0)


## Angada takes his own trap up again.
func take_back(quiet := false) -> void:
	if d.has("made"):
		lv.bag.give_back(d.made)
		if not quiet:
			lv.hud.toast("You take the %s up again" % title())
	state = "safe"
	queue_free()
