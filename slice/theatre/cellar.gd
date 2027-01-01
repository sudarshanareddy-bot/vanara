class_name SliceCellar
extends Node3D
## The healer's cellar under the wall of Lanka, a closed room for a scene ("set": "cellar"): the steps and the door at -z,
## three low beds along +z, shelves with jars, two oil lamps. 7 m wide, 8 m long, 3 m high.
##   doors: 1 open, 0 shut (cue "doors")

var env: Environment
var doors := 1.0
var slow := 1.0
var _open := 1.0
var _leaf: Node3D


func build() -> void:
	var c := SliceCarver.new()
	for s in [-1.0, 1.0]:
		c.box(Vector3(s * 3.75, 0, 0), Vector3(0.5, 1.9, 8.6), "", false, false)
		c.box(Vector3(s * 3.72, 1.9, 0), Vector3(0.6, 0.35, 8.6), "vine", false, false)
		c.box(Vector3(s * 3.75, 2.25, 0), Vector3(0.5, 0.9, 8.6), "", false, false)
		c.box(Vector3(s * 2.45, 0, -4.2), Vector3(2.9, 3.1, 0.5), "", false, false)
		SliceOrnate.pillar(c, Vector3(s * 2.6, 0, 0.2), 3.0, 0.24, 1.0)
	c.box(Vector3(0, 2.3, -4.2), Vector3(2.0, 0.8, 0.5), "petals", false, false)
	c.box(Vector3(0, 0, 4.2), Vector3(7.8, 3.1, 0.5), "", false, false)
	c.box(Vector3(0, 1.5, 3.85), Vector3(4.6, 0.1, 0.4), "beads", false, true, true)
	for z in [-2.6, 0.2, 2.8]:
		c.box(Vector3(0, 2.75, z), Vector3(7.4, 0.35, 0.5), "vine", false, false, true)
	c.box(Vector3(0, 3.1, 0), Vector3(7.8, 0.3, 8.8), "", false, false, true)
	for i in 6:
		c.box(Vector3(0, 0.22 * i, -4.6 - 0.35 * i), Vector3(1.9, 0.22, 0.4), "", false, true)
	var stone := SliceOrnate.stone("pale", null)
	_put(c, stone)
	var ground := SliceCarver.new() # of plain stone: nothing grows indoors
	ground.box(Vector3(0, -0.3, 0), Vector3(7.8, 0.3, 8.8))
	_put(ground, SliceOrnate.stone("cave", null))
	var beds := SliceCarver.new()
	for x in [-1.9, 0.0, 1.9]:
		beds.box(Vector3(x, 0, 1.9), Vector3(1.0, 0.16, 2.1), "", false, true)
	_put(beds, SliceArsenal._mat(Color(0.62, 0.52, 0.38), 0.95))
	for i in 7:
		var j := SliceArsenal._lathe(self, [[0.06, 0.0], [0.11, 0.08], [0.10, 0.18], [0.05, 0.22], [0.07, 0.25], [0.0, 0.25]], SliceArsenal._mat([Color(0.5, 0.26, 0.15), Color(0.35, 0.4, 0.3), Color(0.66, 0.5, 0.3)][i % 3], 0.8), 12)
		j.position = Vector3(-1.9 + i * 0.62, 1.6, 3.85)
	_leaf = Node3D.new()
	add_child(_leaf)
	_leaf.position = Vector3(-0.98, 0, -3.95)
	var l := SliceCarver.new()
	l.box(Vector3(0.98, 0, 0), Vector3(1.94, 2.28, 0.1), "", false, true)
	l.box(Vector3(0.98, 1.0, 0.04), Vector3(1.9, 0.16, 0.1), "beads", false, true)
	var lm := MeshInstance3D.new()
	lm.mesh = l.mesh()
	lm.material_override = SliceOrnate.stone("wood", null)
	_leaf.add_child(lm)
	for p in [Vector3(-2.6, 1.7, 0.7), Vector3(2.6, 1.7, 0.7)]:
		var o := OmniLight3D.new()
		o.position = p
		o.light_color = Color(1.0, 0.68, 0.36)
		o.light_energy = 2.6
		o.omni_range = 7.0
		o.shadow_enabled = p.x < 0
		add_child(o)
		var f := SliceFx.fire(0.16, false)
		f.position = p + Vector3(0, -0.1, -0.05)
		add_child(f)
		SliceArsenal._lathe(self, [[0.03, -0.2], [0.12, -0.12], [0.14, -0.06], [0.0, -0.08]], SliceArsenal._mat(Color(0.6, 0.38, 0.12), 0.4, 0.8), 12).position = p
	var day := SpotLight3D.new() # the day falls in down the steps
	day.position = Vector3(0, 4.0, -8.0)
	day.light_color = Color(0.85, 0.88, 1.0)
	day.light_energy = 5.0
	day.spot_range = 14.0
	day.spot_angle = 26.0
	add_child(day)
	day.rotation = Vector3(-0.5, PI, 0)
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.30, 0.31, 0.34)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.58, 0.62)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.2
	env.ssao_enabled = true


## At once, without swinging.
func set_doors(k: float) -> void:
	doors = k
	_open = k


func _put(c: SliceCarver, mat: Material) -> void:
	var m := MeshInstance3D.new()
	m.mesh = c.mesh()
	m.material_override = mat
	add_child(m)


func _process(dt: float) -> void:
	_open = move_toward(_open, doors, dt / maxf(slow, 0.1))
	if _leaf:
		_leaf.rotation.y = _open * 1.75
