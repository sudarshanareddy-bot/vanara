extends SliceExtra
## A trail of spilled oil to read (The First Lamp of Harvest). Drops lie along each of the "ways":
##   {"way": [[x, z], ...], "fresh": shining or dull with dust, "back": true two rows, there and back,
##    "end": press | jar | wall (what stands where the drops stop), "says": his words when he looks, "right": true this is the one}
## He looks at an end with E. The right one finishes the extra ("opens"); the others only tell him why they are wrong.
## "when": facts from which it can be read; "hint": one quiet line after a while without the answer.

var _ends: Array = [] ## {at, says, right, read}
var _t := 0.0
var _hinted := false


func first() -> Dictionary:
	return {"ways": [], "when": [], "tip": "Look at the oil", "hint": "", "step": 1.25}


func _oil(fresh: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.07, 0.045, 0.02) if fresh else Color(0.19, 0.16, 0.13)
	m.roughness = 0.06 if fresh else 1.0
	m.metallic = 0.55 if fresh else 0.0
	m.metallic_specular = 0.9 if fresh else 0.1
	return m


func begin() -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = 1.0
	disc.bottom_radius = 1.0
	disc.height = 0.012
	disc.radial_segments = 10
	disc.rings = 1
	for w: Dictionary in d.ways:
		var fresh: bool = w.get("fresh", true)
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
		mm.mesh = disc
		mm.instance_count = spots.size()
		for i in spots.size():
			var r := (0.075 + 0.045 * absf(sin(i * 3.3))) * (1.0 if fresh else 0.8)
			var at := lv.ground([spots[i].x, spots[i].y]) + Vector3(0, 0.022, 0)
			mm.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(0, i * 1.3, 0)).scaled(Vector3(r, 1.0, r * 0.78)), at))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = _oil(fresh)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	var disc := CylinderMesh.new()
	disc.top_radius = 0.62
	disc.bottom_radius = 0.62
	disc.height = 0.012
	pool.mesh = disc
	pool.material_override = _oil(fresh)
	add_child(pool)
	pool.global_position = at + Vector3(0.3, 0.024, 0.1)
	pool.scale = Vector3(1.0, 1.0, 0.7)


func _open() -> bool:
	return not on and (d.when.is_empty() or lv.story == null or lv.story.holds(d.when))


func offers() -> String:
	return "read the oil" if _open() and lv.hero.position.distance_to(lv.ground(d.at)) < 60.0 else ""


func stands_open() -> void:
	on = true


func tick(dt: float) -> void:
	if not _open():
		return
	_t += dt
	var h := lv.hero
	if not _hinted and d.hint != "" and _t > 40.0:
		_hinted = true
		lv.hud.toast(d.hint)
	for e: Dictionary in _ends:
		if e.read or h.position.distance_to(e.at) > 2.4 or not h.mover.grounded():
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


## Where the sign hovers: over the street where the three trails part, never over the answer.
func sign_at() -> Vector3:
	return lv.ground(d.at) + Vector3(0, 1.6, 0)
