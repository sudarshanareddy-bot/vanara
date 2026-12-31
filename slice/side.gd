class_name SliceSide
extends RefCounted
## A side goal: any step of a level's "tasks" that is not `main` and has "side": {...}. It is offered at a place
## (a waystone with a violet cloth stands there), shown small under the main goal from then on, may be left
## undone, and gives something useful when done. Nothing is looted: the reward is a blessing, a thing made, or thanks.
##   "side": {"offer": [x, z] (left out: the step's entry), "near": metres at which it is offered (9),
##            "asks": one plain sentence when it is offered, "reward": the words for what it gives,
##            "gives": what stays with him for good, as extra `find` has it ({"petals": 1}, {"leap": 0.05} ...),
##            "bag": things put into his satchel ({"balm": 2}), "heals": share of his health given back (0 to 1),
##            "mark": false when somebody or something at the place already shows it,
##            "when": facts from which it is offered at all (["done:altar"])}
## Shown by objectives.gd and hud.gd.

const CLOTH := Color("5a2aa0")


static func place(t: SliceTask) -> Vector3:
	return t._at(t.d.side.get("offer", t.d.entry))


## The stone at the place where it is offered.
static func mark(t: SliceTask) -> Node3D:
	var n := Node3D.new()
	var m := SliceMason.new()
	m.box("stone", Vector3(0, -0.3, 0), Vector3(0.62, 0.42, 0.62), 0.06)
	m.box("stone", Vector3(0, 0.12, 0), Vector3(0.34, 0.92, 0.34), 0.10)
	m.turned("stone", Vector3(0, 1.04, 0), [[0.0, 0.0], [0.21, 0.0], [0.23, 0.05], [0.15, 0.10], [0.17, 0.20], [0.10, 0.30], [0.0, 0.36]], 10)
	m.put(n)
	var cloth := MeshInstance3D.new()
	cloth.mesh = _cloth()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = CLOTH
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.95
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.emission_enabled = true
	mat.emission = CLOTH
	mat.emission_energy_multiplier = 0.06
	cloth.material_override = mat
	cloth.position.y = 0.70
	cloth.rotation.y = PI * 1.75 # knot and ends on the side the usual camera sees
	cloth.name = "cloth"
	n.add_child(cloth)
	return n


## A strip of cloth wound twice round the stone and knotted: folds, a knot, two loose ends. The folds are darker.
static func _cloth() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid := func(pts: Array, cols: Array, w: int, h: int) -> void: # w x h points, row by row
		for j in h - 1:
			for i in w - 1:
				for q in [0, 1, w, 1, w + 1, w]:
					var k: int = j * w + i + q
					st.set_color(cols[k])
					st.add_vertex(pts[k])
	var pts := []
	var cols := []
	for j in 7: # the band: its edges wander, pleats run across it at a slant
		for i in 33:
			var a := TAU * i / 32.0
			var v := j / 6.0
			var fold := sin(a * 9.0 + v * 5.0) * 0.5 + sin(a * 4.0 - v * 3.0 + 1.3) * 0.5
			var r := 0.238 + 0.022 * fold + 0.012 * sin(v * PI)
			var y := (v - 0.5) * 0.19 + 0.014 * sin(a * 3.0 + 0.7) + 0.008 * sin(a * 7.0)
			pts.append(Vector3(sin(a) * r, y, cos(a) * r))
			cols.append(Color.WHITE.darkened(0.42 - 0.42 * fold))
	grid.call(pts, cols, 33, 7)
	for j in 6: # the knot, a flattened lump on the front
		for i in 9:
			var a := TAU * i / 8.0
			var p := j / 5.0 * PI
			pts.append(Vector3(sin(a) * sin(p) * 0.055, cos(p) * 0.045, 0.262 + cos(a) * sin(p) * 0.03))
			cols.append(Color.WHITE.darkened(0.10 + 0.25 * absf(sin(a * 2.0))))
	grid.call(pts.slice(231), cols.slice(231), 9, 6)
	for e in 2: # two ends hang from the knot, one longer, each with a fold along it and a slanted hem
		var long := 0.42 - e * 0.13
		var lean := -0.16 + e * 0.38
		var s := []
		var c := []
		for j in 8:
			var v := j / 7.0
			for i in 4:
				var u := i / 3.0 - 0.5
				var wide := 0.07 + 0.05 * v
				var out := 0.275 + 0.03 * sin(v * 2.6) + 0.014 * absf(u) * 4.0 * (0.4 + v) * (1.0 if i % 2 == 0 else -1.0)
				var hem := 0.03 * u * (1.0 if e == 0 else -1.0) * v
				s.append(Vector3(lean * v + u * wide + 0.02 * sin(v * 4.0 + e), -v * long + hem - 0.02, out))
				c.append(Color.WHITE.darkened(0.08 + (0.22 if i % 2 == 1 else 0.0) + 0.06 * e))
		grid.call(s, c, 4, 8)
	st.generate_normals()
	return st.commit()


## He has come to the place: from now on it stands under the main goal.
static func offer(t: SliceTask) -> void:
	t.offered = true
	if t.done or t.entered:
		return
	var s: Dictionary = t.d.side
	var body: String = s.get("asks", "")
	if s.get("reward", "") != "":
		body += ("\n" if body != "" else "") + "It gives: " + s.reward
	t.lv.hud.note("Side goal, if you like", t.d.title, body, 4.0, t.id)
	t.lv.audio.tone("bell", -9.0, 1.4)


## It is done: what it gives.
static func reward(t: SliceTask) -> void:
	var s: Dictionary = t.d.side
	var lv := t.lv
	lv.styles.feat("find", "side_" + t.id)
	if not s.get("gives", {}).is_empty():
		lv.devotion.keep(s.gives)
	for id in s.get("bag", {}):
		if id == "salve":
			lv.hero.salves = mini(lv.hero.salves + int(s.bag[id]), lv.hero.max_salves)
		else:
			lv.bag.take(id, int(s.bag[id]))
	if s.get("heals", 0.0) > 0.0:
		lv.hero.hp = minf(lv.hero.max_hp, lv.hero.hp + lv.hero.max_hp * float(s.heals))
	if t.d.done.get("title", "") == "":
		lv.get_tree().create_timer(0.5).timeout.connect(func(): lv.hud.note("Side goal done", t.d.title, s.get("reward", ""), 4.5, t.id))
