extends SliceTrap
## A carved stone face that spits poisoned darts when someone steps on the
## stone before it. Its eyes glow first: roll, or be gone. It can be smashed,
## or its mouth stopped with earth. It fires at rakshasas just the same.

var face: Node3D
var plate: MeshInstance3D
var glow: StandardMaterial3D
var mouth := Vector3.ZERO
var way := Vector3.FORWARD
var pad := Vector3.ZERO
var box: SliceWorld.Box
var _shots: Array = [] ## {node, v, left, hit}
var _due := 0
var _rest := 0.0


func first() -> Dictionary:
	return {"plate": [0, 0], "wide": 1.1, "dmg": 7.0, "poison": 14.0, "hurts": 14.0, "count": 3, "rest": 3.0, "tough": 2}


func title() -> String:
	return "dart face"


func build() -> void:
	pad = lv.ground(d.plate)
	way = ((pad - at) * Vector3(1, 0, 1)).normalized()
	mouth = at + Vector3(0, 1.05, 0) + way * 0.42
	face = Node3D.new()
	add_child(face)
	face.rotation.y = atan2(way.x, way.z)
	var g := SliceGoods
	var stone := SliceLooseModels._stone()
	var dark := g.mat("dartdark", Color(0.03, 0.025, 0.02), 1.0)
	glow = StandardMaterial3D.new()
	glow.albedo_color = Color(0.1, 0.12, 0.04)
	glow.emission_enabled = true
	glow.emission = Color(0.65, 1.0, 0.15)
	glow.emission_energy_multiplier = 0.15
	var part := func(size: Vector3, p: Vector3, m: Material, turn := Vector3.ZERO) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.mesh = lv._stone_mesh(size) if m == stone else BoxMesh.new()
		if m != stone:
			mi.mesh.size = size
		mi.material_override = m
		mi.position = p
		mi.rotation = turn
		face.add_child(mi)
		return mi
	part.call(Vector3(0.85, 2.0, 0.6), Vector3(0, 0.8, 0), stone)
	part.call(Vector3(1.05, 0.3, 0.75), Vector3(0, 1.85, 0), stone)
	part.call(Vector3(0.75, 0.16, 0.2), Vector3(0, 1.56, 0.32), stone, Vector3(0.25, 0, 0)) # brow
	part.call(Vector3(0.18, 0.3, 0.24), Vector3(0, 1.36, 0.36), stone) # nose
	part.call(Vector3(0.46, 0.24, 0.1), Vector3(0, 1.05, 0.28), dark) # mouth
	part.call(Vector3(0.6, 0.12, 0.2), Vector3(0, 0.86, 0.33), stone)
	for s in [-1.0, 1.0]:
		var e := MeshInstance3D.new()
		var q := SphereMesh.new()
		q.radius = 0.075
		q.height = 0.15
		e.mesh = q
		e.material_override = glow
		e.position = Vector3(0.2 * s, 1.42, 0.31)
		face.add_child(e)
		var fang := g._turn(face, [[0.04, 0.0], [0.0, -0.2]], g.mat("fang", Color(0.85, 0.8, 0.68), 0.5), 6)
		fang.position = Vector3(0.16 * s, 1.17, 0.37)
	box = lv.world.add_box(Vector2(at.x, at.z), Vector2(0.45, 0.32), atan2(way.x, way.z), at.y - 0.3, at.y + 2.0)
	plate = MeshInstance3D.new()
	plate.mesh = lv._stone_mesh(Vector3(d.wide * 1.7, 0.14, d.wide * 1.7))
	plate.material_override = stone
	add_child(plate)
	plate.global_position = pad + Vector3(0, 0.02, 0)
	plate.rotation.y = face.rotation.y


func reset() -> void:
	_due = 0
	_rest = 0.0


func tick(dt: float) -> void:
	_tick_darts(dt)
	if state != "set":
		glow.emission_energy_multiplier = lerpf(glow.emission_energy_multiplier, 0.0, dt * 6.0)
		return
	_rest -= dt
	if _due > 0:
		glow.emission_energy_multiplier = minf(9.0, glow.emission_energy_multiplier + dt * 20.0)
		if _rest <= 0.0:
			_spit()
			_due -= 1
			_rest = 0.13 if _due > 0 else float(d.rest)
		return
	glow.emission_energy_multiplier = lerpf(glow.emission_energy_multiplier, 0.15 if _rest > 0.0 else 0.7 + 0.3 * sin(lv.elapsed * 2.0), dt * 4.0)
	var pressed := hero_in(pad, d.wide) and lv.hero.mover.state == "ground" and not lv.hero.crouching or foes(pad, d.wide).any(blunders)
	plate.position.y = lerpf(plate.position.y, to_local(pad).y + (0.02 if not pressed else -0.04), minf(1.0, dt * 14.0))
	if pressed and _rest <= 0.0:
		_due = d.count
		_rest = 0.5
		lv.audio.play_at("step", pad, 3.0, 0.5)
		lv.audio.play_at("growl0", at, -9.0, 1.6)


func _spit() -> void:
	var n := Node3D.new()
	add_child(n)
	var g := SliceGoods
	var s := g._turn(n, [[0.0, -0.3], [0.016, -0.28], [0.016, 0.16], [0.03, 0.16], [0.0, 0.32]], g.mat("dart", Color(0.3, 0.22, 0.1), 0.7), 6)
	s.rotation.x = PI / 2
	var tuft := g._turn(n, [[0.0, -0.3], [0.05, -0.36], [0.0, -0.2]], glow, 6)
	tuft.rotation.x = PI / 2
	var side := way.cross(Vector3.UP)
	var aim := (pad + side * (_due - 2) * 0.35 + Vector3(0, 0.95, 0) - mouth).normalized()
	n.global_position = mouth
	n.look_at(mouth - aim, Vector3.UP)
	_shots.append({"node": n, "v": aim * 24.0, "left": 0.8, "hit": []})
	lv.audio.play_at("swing1", mouth, -2.0, 2.0)
	SliceFx.burst(lv, mouth, "dust", way, 0.4)


func _tick_darts(dt: float) -> void:
	for s in _shots.duplicate():
		s.left -= dt
		var n: Node3D = s.node
		var done: bool = s.left <= 0.0
		for i in 3:
			if done:
				break
			n.global_position += s.v * dt / 3.0
			var p := n.global_position
			if lv.world.solid(p) and p.distance_to(mouth) > 0.8:
				done = true
			var h := lv.hero
			var up := p.y - h.position.y
			if not h in s.hit and Vector2(p.x - h.position.x, p.z - h.position.z).length() < 0.45 and up > -0.1 and up < (1.05 if h.crouching else 1.75):
				s.hit.append(h)
				if h.take_hit(d.dmg, p - s.v):
					h.sting(d.poison)
					done = true
			for o in lv.demons:
				if is_instance_valid(o) and not o.dead and o.state != "dormant" and p.distance_to(o.position + Vector3(0, clampf(p.y - o.position.y, 0, o.tall()), 0)) < o.radius + 0.1:
					lv._hurt(o, {"dmg": d.hurts, "power": 1.0, "poise": 3.0}, 1.0, p - s.v, p)
					if not o.dead:
						lv.grove.bleed(o, 4)
					done = true
					break
		if done:
			n.queue_free()
			_shots.erase(s)


func hit(p: Vector3, r: float, what: String) -> bool:
	if state != "set" or Vector2(p.x - at.x, p.z - at.z).length() > 0.75 + r or p.y > at.y + 2.1 + r:
		return false
	if what in ["arrow", "sling"]:
		return true
	hits += 3 if what in ["boulder", "log"] else 1
	SliceFx.burst(lv, mouth, "stones", way, 1.0)
	lv.audio.play_at("hit1", at, 0.0, 0.7)
	lv.kick(0.1)
	if hits >= int(d.tough):
		_break()
	return true


func _break() -> void:
	go("safe")
	face.rotation.x = -0.32
	face.position.y = -0.35
	SliceFx.burst(lv, mouth, "stones", Vector3.UP, 2.0)
	SliceFx.burst(lv, mouth, "dust", Vector3.UP, 1.4)
	lv.audio.play_at("slam", at, -3.0, 1.3)
	if lv.progress.going:
		lv.hud.toast("The dart face is broken")
		lv.progress.want()


func hand() -> Vector3:
	return at


func reach() -> float:
	return 1.5


func say() -> String:
	return "Stop its mouth with earth" if state == "set" and _due == 0 else ""


func disarmed() -> void:
	go("safe")
