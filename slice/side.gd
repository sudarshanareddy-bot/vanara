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

const CLOTH := Color("a070e8")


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
	var c := CylinderMesh.new()
	c.top_radius = 0.215
	c.bottom_radius = 0.225
	c.height = 0.16
	c.radial_segments = 8
	c.cap_top = false
	c.cap_bottom = false
	cloth.mesh = c
	var mat := StandardMaterial3D.new()
	mat.albedo_color = CLOTH
	mat.roughness = 0.9
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.emission_enabled = true
	mat.emission = CLOTH
	mat.emission_energy_multiplier = 0.35
	cloth.material_override = mat
	cloth.position.y = 0.78
	cloth.name = "cloth"
	n.add_child(cloth)
	for k in 2: # its two ends hang down one side
		var end := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.09, 0.34 - k * 0.08, 0.012)
		end.mesh = b
		end.material_override = mat
		end.position = Vector3(-0.05 + k * 0.11, -0.2 + k * 0.04, 0.228)
		end.rotation.z = -0.08 + k * 0.2
		cloth.add_child(end)
	return n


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
