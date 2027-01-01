extends SliceExtra
## A trail of spilled oil to read (The First Lamp of Harvest). Puddles lie along each of the "ways":
##   {"way": [[x, z], ...], "fresh": golden and wet, or dull with dust, "back": true two rows, there and back,
##    "end": press | jar | wall (what stands where they stop), "says": his words when he looks, "right": true this is the one}
## He looks at an end with E. The right one finishes the extra ("opens"); the others only tell him why they are wrong.
## Nobody gets lost here: no grass grows over the oil, a light runs along the right way as the thief went, and the golden
## sign goes before him from bend to bend of it ("lead": the points before the right way begins). `went`: bends he has reached.
## "when": facts from which it can be read; "hint": a line for somebody who gets no further, every 30 seconds.

const WIDE := 1.3 ## metres beside the oil where no grass grows
const LATE := 30.0

var went := 0
var _path: Array[Vector2] = [] ## the bends of the right way, from the first drop to the last
var _ends: Array = [] ## {at, says, right, read}
var _t := 0.0


func first() -> Dictionary:
	return {"ways": [], "lead": [], "when": [], "tip": "Look at the oil", "hint": "", "step": 1.5}


func no_grass(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	for w: Dictionary in d.ways:
		for i in w.way.size() - 1:
			var a := Vector2(w.way[i][0], w.way[i][1])
			var b := Vector2(w.way[i + 1][0], w.way[i + 1][1])
			if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < WIDE:
				return true
	return false


func _oil(fresh: bool, runs := false) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://slice/extras/oil_drops.gdshader")
	m.set_shader_parameter("fresh", 1.0 if fresh else 0.0)
	m.set_shader_parameter("runs", 1.0 if runs else 0.0)
	return m


## Where a puddle lies: on the floor there (a step, a slab), leaning as the ground does.
func _lies(p: Vector2, r: float, turn: float) -> Transform3D:
	var y := func(x: float, z: float) -> float: return lv.world.floor_at(Vector3(x, lv.height_at(x, z) + 0.6, z), 0.0, false).y
	var n := Vector3(y.call(p.x - 0.3, p.y) - y.call(p.x + 0.3, p.y), 0.6, y.call(p.x, p.y - 0.3) - y.call(p.x, p.y + 0.3)).normalized()
	var side := n.cross(Vector3.BACK.rotated(Vector3.UP, turn)).normalized()
	return Transform3D(Basis(side * r, n, side.cross(n).normalized() * r * 0.8), Vector3(p.x, y.call(p.x, p.y), p.y) + n * 0.035)


func begin() -> void:
	var disc := PlaneMesh.new()
	disc.size = Vector2(2, 2)
	for q in d.lead:
		_path.append(Vector2(q[0], q[1]))
	for w: Dictionary in d.ways:
		var fresh: bool = w.get("fresh", true)
		var right: bool = w.get("right", false)
		if right:
			for q in w.way:
				_path.append(Vector2(q[0], q[1]))
		var spots: Array = []
		var left := 0.0
		for i in w.way.size() - 1:
			var a := Vector2(w.way[i][0], w.way[i][1])
			var b := Vector2(w.way[i + 1][0], w.way[i + 1][1])
			var n := a.distance_to(b)
			var side := (b - a).normalized().orthogonal()
			while left < n:
				var k := spots.size()
				var p := a.lerp(b, left / n) + side * 0.22 * sin(k * 2.7)
				spots.append(p + side * (0.3 if w.get("back", false) else 0.0))
				if w.get("back", false):
					spots.append(p - side * 0.35 + (b - a).normalized() * 0.5)
				left += float(d.step) * (0.8 + 0.4 * absf(sin(k * 1.9))) * (1.0 if fresh else 1.35)
			left -= n
		var last := Vector2(w.way[-1][0], w.way[-1][1])
		var before := Vector2(w.way[-2][0], w.way[-2][1])
		match w.get("end", ""):
			"press":
				for i in 14: # the ring the ox has walked round it
					spots.append(last + Vector2(cos(i * TAU / 14.0), sin(i * TAU / 14.0)) * 1.7)
				_press(lv.ground([last.x, last.y]))
			"jar":
				_jar(lv.ground([last.x, last.y]), fresh)
			"wall": # a few drops close together where he stood and leapt
				for i in 5:
					spots.append(last + Vector2(cos(i * 2.4), sin(i * 2.4)) * 0.28)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = disc
		mm.instance_count = spots.size()
		var along := 0.0
		for k in spots.size():
			if k > 0:
				along += spots[k].distance_to(spots[k - 1])
			var r := (0.34 + 0.16 * absf(sin(k * 3.3))) * (1.0 if fresh else 0.8)
			mm.set_instance_transform(k, _lies(spots[k], r, k * 1.3))
			mm.set_instance_custom_data(k, Color(along, fposmod(k * 0.618, 1.0), 0, 0))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = _oil(fresh, right)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.top_level = true # the puddles are measured from the middle of the land
		add_child(mi)
		if w.has("end"):
			var stand := last + (before - last).normalized() * 0.6
			_ends.append({"at": lv.ground([stand.x, stand.y]), "says": w.get("says", ""), "right": w.get("right", false), "read": false})


## The oil press: a stone bowl, a pestle of dark wood leaning in it and the beam the ox is yoked to.
func _press(at: Vector3) -> void:
	var n := SliceProps.make("mortar")
	add_child(n)
	n.global_position = at
	n.scale = Vector3.ONE * 2.1
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.30, 0.19, 0.11)
	wood.roughness = 0.9
	for q in [[Vector3(0, 0.95, 0), Vector3(0.16, 1.5, 0.16), Vector3(0, 0, 0.16)], [Vector3(0.75, 1.42, 0), Vector3(1.9, 0.11, 0.13), Vector3(0, 0, -0.12)]]:
		var m := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = q[1]
		m.mesh = box
		m.material_override = wood
		add_child(m)
		m.global_position = at + q[0]
		m.rotation = q[2]
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.55, 0.55), 0.0, at.y - 0.3, at.y + 0.8)


## A jar on its side with its neck broken off, in what ran out of it.
func _jar(at: Vector3, fresh: bool) -> void:
	var n := Node3D.new()
	add_child(n)
	n.global_position = at + Vector3(0, 0.36, 0)
	n.rotation = Vector3(0, 0.7, 1.45)
	n.scale = Vector3.ONE * 1.5
	SliceLooseModels._pot(n, false)
	var pool := MeshInstance3D.new()
	var disc := PlaneMesh.new()
	disc.size = Vector2(1.9, 1.9)
	pool.mesh = disc
	pool.material_override = _oil(fresh)
	add_child(pool)
	pool.global_position = at + Vector3(0.3, 0.024, 0.1)
	pool.scale = Vector3(1.0, 1.0, 0.7)


func _open() -> bool:
	return not on and (d.when.is_empty() or lv.story == null or lv.story.holds(d.when))


func offers() -> String:
	return "read the oil" if _open() and lv.hero.position.distance_to(lv.ground(d.at)) < 60.0 else ""


## The next bend of the right way: the golden sign goes before him.
func sign_at() -> Vector3:
	if _path.is_empty():
		return super()
	var p := _path[mini(went, _path.size() - 1)]
	return lv.ground([p.x, p.y])


func stands_open() -> void:
	on = true


func tick(dt: float) -> void:
	if not _open():
		return
	_t += dt
	var h := lv.hero
	var at := Vector2(h.position.x, h.position.z)
	for i in range(_path.size() - 1, went - 1, -1): # a bend further on counts too: he may cut a corner
		if at.distance_to(_path[i]) < 4.0:
			went = i + 1
			_t = 0.0
			break
	if d.hint != "" and _t > LATE:
		_t = 0.0
		lv.hud.toast(d.hint)
	for e: Dictionary in _ends:
		if e.read or h.position.distance_to(e.at) > 3.0 or not h.mover.grounded():
			continue
		lv.tip = "[s_interact]  " + str(d.tip)
		if Input.is_action_just_pressed("s_interact"):
			e.read = true
			if e.says != "":
				lv.hud.say("Angada", e.says, 5.0, h)
			if e.right:
				lv.audio.play("bell", -8.0)
				finish()
		return
