extends SliceExtra
## Trees that can fall: each stands on its own, he sits in it, and an axe, a fire or a boss brings it down for good.
## "trees": [[kind, x, z, metres, turn], ...]. "axes": camps whose brutes cut the tree he sits in ("blows" strokes),
## "when": facts; before they are true nobody can leap into these trees (or a tree would lead past a gate).
## "drops": [[number of the tree, seconds after the level begins, x, z], ...] it falls by itself that way, for all to see,
## "bloom": true: flame-red blossom where he lands in each. "after": seconds he may sit in peace. A felled tree lies where it fell and can be run along.

const SECS := 1.5 ## a tree falls
var trees: Array = [] ## {kind, at, tall, node, perch, limbs, down (seconds since its fall began, -1 stands), way, cut, shake}
var _sat := 0.0
var _chop := 0.0
var _stub: ShaderMaterial


func first() -> Dictionary:
	return {"trees": [], "axes": [], "blows": 4, "after": 2.0, "every": 0.9, "drops": [], "when": []}


func keeps_clear(x: float, z: float) -> bool:
	return d.trees.any(func(q): return Vector2(q[1] - x, q[2] - z).length() < 4.5)


## Stepping-stone crowns stand alone: no other tree grows between them, or on the rim before them.
func no_trees(x: float, z: float) -> bool:
	return d.has("stones") and d.trees.any(func(q): return float(q[3]) > 12.0 and Vector2(q[1] - x, q[2] - z).length() < 13.0)


func begin() -> void:
	for q in d.trees:
		_stand(q)
	_bar(not d.when.is_empty())


var _barred := false

func _bar(yes: bool) -> void:
	_barred = yes
	for t in trees:
		if t.perch and t.down < 0.0:
			t.perch.closed = yes


func stands_open() -> void:
	_bar(false)


func _stand(q: Array) -> void:
	var kind: String = q[0]
	lv._mm_load(kind)
	var e: Dictionary = lv._mm[kind][0]
	var wood := SliceLevel._wood(kind)
	var sc: float = float(q[3]) / e.h
	var turn := deg_to_rad(q[4] if q.size() > 4 else fposmod(q[1] * 37.0 + q[2] * 91.0, 360.0))
	var foot: Vector3 = (e.off as Transform3D) * Vector3(wood[0][0], 0, wood[0][2])
	var at := lv.ground([q[1], q[2]])
	for a in 6: # on a slope its lowest root is in the earth too
		at.y = minf(at.y, lv.height_at(at.x + cos(a * TAU / 6) * 0.9, at.z + sin(a * TAU / 6) * 0.9))
	at.y -= 0.2
	var basis_ := Basis(Vector3.UP, turn).scaled(Vector3.ONE * sc)
	var low := 0.0 # some models begin a little over their own middle
	for part in e.parts:
		if part[0].get_aabb().size.y > 1.0:
			low = maxf(low, ((part[1] as Transform3D) * (part[0] as Mesh).get_aabb()).position.y) if part == e.parts[0] else minf(low, maxf(0.0, ((part[1] as Transform3D) * (part[0] as Mesh).get_aabb()).position.y))
	var stand := Transform3D(basis_, at - basis_ * Vector3(foot.x, low, foot.z))
	var n := Node3D.new() # turns about its foot
	n.position = at
	add_child(n)
	for part in e.parts:
		var m := MeshInstance3D.new()
		m.mesh = lv._see_through(part[0], kind, lv._limbs(e.parts))
		m.transform = Transform3D(Basis(), -at) * stand * (part[1] as Transform3D)
		n.add_child(m)
	var before := lv.world.perches.size()
	lv.world.add_tree(wood, stand * (e.off as Transform3D), sc, lv._wood_of(kind, e), lv._crown_of(kind, e))
	var perch: SliceWorld.Perch = lv.world.perches[-1] if lv.world.perches.size() > before else null
	if d.get("bloom", false) and perch:
		_bloom(perch.top)
	if d.has("stones") and perch:
		_stone(n, perch.top, float(d.stones))
	trees.append({"kind": kind, "at": at, "tall": float(q[3]), "node": n, "perch": perch, "down": -1.0, "way": Vector3.FORWARD, "cut": 0, "shake": 0.0, "r": clampf(wood[0][3] * sc, 0.2, 0.9)})


## A crown to cross on like a stepping stone ("stones": metres): its leaves reach only so far round the place
## where he lands and none stands higher than his feet, so each crown is apart from the next and he is seen whole.
func _stone(n: Node3D, top: Vector3, wide: float) -> void:
	for m in n.get_children():
		if m is MeshInstance3D:
			for i in m.mesh.get_surface_count():
				var own := m.mesh.surface_get_material(i).duplicate() as Material
				if own is ShaderMaterial:
					own.set_shader_parameter("stone", Vector4(top.x, top.y, top.z, wide))
					m.set_surface_override_material(i, own)


## Flame-red blossom on the bough he lands on: a crossing from crown to crown is read from afar ("bloom": true).
func _bloom(top: Vector3) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var ball := SphereMesh.new()
	ball.radius = 0.17
	ball.height = 0.26
	ball.radial_segments = 6
	ball.rings = 3
	mm.mesh = ball
	mm.instance_count = 80
	var rng := RandomNumberGenerator.new()
	rng.seed = int(top.x * 31.0 + top.z * 17.0)
	for i in mm.instance_count:
		var r := 0.7 + sqrt(rng.randf()) * 1.4 # a wreath round the place where he sits, not under his feet
		var a := rng.randf() * TAU
		var size := rng.randf_range(0.7, 1.5)
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * size), top + Vector3(cos(a) * r, 0.4 - (r - 0.7) * 0.3 + rng.randf() * 0.2, sin(a) * r)))
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.34, 0.08)
	m.roughness = 0.7
	m.emission_enabled = true
	m.emission = Color(1.0, 0.30, 0.06)
	m.emission_energy_multiplier = 0.35
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)


## The tree he sits in, if it is one of these.
func his() -> Dictionary:
	var p := lv.hero.mover.perch
	if p:
		for t in trees:
			if t.perch == p:
				return t
	return {}


func standing() -> Array:
	return trees.filter(func(t): return t.down < 0.0)


## An axe has bitten into it. True when that brings it down.
func bite(t: Dictionary, from: Vector3, enough: int) -> bool:
	t.cut += 1
	t.shake = 0.5
	SliceBits.of(lv).throw("shard", 14, t.at + Vector3(0, 1.3, 0) + (from - t.at).normalized() * t.r, {"spread": 60.0, "speed": [1.5, 4.0], "round": 0.6, "fall": 12.0, "life": [0.5, 0.9], "size": [0.05, 0.16], "colours": [Color(0.72, 0.52, 0.30), Color(0.55, 0.36, 0.2)]})
	lv.audio.play_at("click", t.at, 2.0, 0.6)
	lv.rustle(t.at + Vector3(0, t.tall * 0.6, 0), 2.0) # every stroke shakes leaves out of the crown
	if t.cut < enough:
		return false
	fell(t, t.at - from)
	return true


func fell(t: Dictionary, way: Vector3, quiet := false) -> void:
	if t.down >= 0.0:
		return
	way.y = 0.0
	t.way = way.normalized() if way.length() > 0.1 else Vector3.FORWARD
	t.down = SECS if quiet else 0.0
	if t.perch:
		t.perch.closed = true
		for l in t.perch.limbs:
			for k in lv.world.limbs:
				(lv.world.limbs[k] as Array).erase(l)
		if lv.hero.mover.perch == t.perch:
			lv.hero.mover.leave_perch()
	if quiet:
		_lies(t)


func _lies(t: Dictionary) -> void:
	var long: float = t.tall * 0.72
	var a: Vector3 = t.at + t.way * 0.8 + Vector3(0, t.r * 0.7, 0)
	var b: Vector3 = t.at + t.way * long
	b.y = maxf(lv.height_at(b.x, b.z), a.y - long) + t.r * 0.5
	var flat := Vector2(b.x - a.x, b.z - a.z).length()
	t.lean = PI * 0.5 - atan2(b.y - a.y, flat)
	t.log = lv.world.add_limb(a, b, t.r, t.r * 0.6)
	for i in int(long / 0.5) + 1: # what grew where it fell lies flat under it, the crown's place too
		lv.brush.press(a.lerp(b, i * 0.5 / long), t.r + 0.3 + 1.2 * smoothstep(0.55, 1.0, i * 0.5 / long), 1.0, 600.0)
	t.node.basis = Basis(Vector3.UP.cross(t.way).normalized(), t.lean)
	_shed(t, 1.0)


## A felled tree loses its leaves and twigs, or they would lie over the fight like a hedge.
func _shed(t: Dictionary, much: float) -> void:
	for m in t.node.get_children():
		if m is MeshInstance3D:
			for i in m.mesh.get_surface_count():
				if m.get_surface_override_material(i) == null: # from now on a paint of its own: the others keep their leaves
					m.set_surface_override_material(i, m.mesh.surface_get_material(i).duplicate())
				if m.get_surface_override_material(i) is ShaderMaterial:
					m.get_surface_override_material(i).set_shader_parameter("shed", much)


func tick(dt: float) -> void:
	for t in trees:
		if t.down >= 0.0 and t.down < SECS:
			var was: float = t.down
			t.down = minf(t.down + dt, SECS)
			var k: float = t.down / SECS
			t.node.basis = Basis(Vector3.UP.cross(t.way).normalized(), PI * 0.5 * k * k * k)
			_shed(t, smoothstep(0.35, 1.0, k))
			if int(was * 4.0) != int(t.down * 4.0): # and as it falls they fly off it
				lv.rustle(t.at + t.node.basis * Vector3(0, t.tall * 0.65, 0), 2.0)
			if t.down >= SECS and was < SECS:
				_lies(t)
				_lands(t)
		elif t.shake > 0.0:
			t.shake = maxf(0.0, t.shake - dt)
			t.node.rotation.z = sin(t.shake * 40.0) * 0.02 * t.shake
	_axes(dt)
	if _barred and lv.story.holds(d.when):
		_bar(false)
	for q in d.drops:
		var t: Dictionary = trees[int(q[0])]
		if lv.elapsed > float(q[1]) and lv.elapsed < float(q[1]) + 60.0 and t.down < 0.0:
			fell(t, Vector3(q[2], 0, q[3]))


## It strikes whoever stands where it falls.
func _lands(t: Dictionary) -> void:
	var a := Vector2(t.at.x, t.at.z)
	var b: Vector2 = a + Vector2(t.way.x, t.way.z) * t.tall * 0.85
	SliceFx.burst(lv, t.at + t.way * t.tall * 0.5, "ash", Vector3.UP, 2.0)
	lv.audio.play_at("slam", t.at + t.way * 4.0, 2.0, 0.6)
	for e in lv.demons.duplicate():
		if is_instance_valid(e) and not e.dead:
			var q := Vector2(e.position.x, e.position.z)
			if q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b)) < 1.9:
				e.take_hit(70.0, t.at, 2.0)
	var h := Vector2(lv.hero.position.x, lv.hero.position.z)
	if h.distance_to(Geometry2D.get_closest_point_to_segment(h, a, b)) < 1.2 and lv.hero.position.y < t.at.y + 2.0:
		lv.hero.take_hit(12.0, t.at)


## Brutes cut down the tree he hides in.
func _axes(dt: float) -> void:
	if d.axes.is_empty():
		return
	var t := his()
	_sat = _sat + dt if not t.is_empty() else 0.0
	_chop = maxf(0.0, _chop - dt)
	if _sat < d.after or _chop > 0.0:
		return
	for e in lv.demons:
		if is_instance_valid(e) and not e.dead and e.group in d.axes and e.heavy() and not e.state in ["dormant", "guard", "sleep"] and Vector2(e.position.x - t.at.x, e.position.z - t.at.z).length() < 3.6:
			_chop = d.every
			e.play_action("Sword_Attack", 1.0, 0.1)
			bite(t, e.position, d.blows)
			return


func offers() -> String:
	return "his tree is cut down" if his().get("cut", 0) > 0 else ""


func again() -> void: # he woke at a lamp: what fell has not fallen, so that nobody can be left without a way
	for i in trees.size():
		var t: Dictionary = trees[i]
		if t.down >= 0.0:
			for k in lv.world.limbs:
				(lv.world.limbs[k] as Array).erase(t.get("log"))
			t.node.queue_free()
			trees[i] = {}
	var gone := []
	for i in trees.size():
		if trees[i].is_empty():
			gone.append(i)
	var kept := trees
	for i in gone:
		trees = []
		_stand(d.trees[i])
		kept[i] = trees[0]
	trees = kept
	for t in trees:
		t.cut = 0


func memory() -> Dictionary:
	return {"on": on}


func recall(m: Dictionary) -> void:
	on = m.get("on", false)
