class_name SliceWarm
extends Node3D
## Before a level begins, everything that will first be needed in the middle of a
## fight is made once: the boss and the enemies who come later, dust, sparks,
## the marks on the ground, the wall round a boss, the gods' gifts, the sounds.
## Otherwise the graphics card prepares each of them at the moment it appears,
## and the picture stands still for a tenth of a second or more.
## It hangs as a speck before the lens, behind the loading page, for a few pictures.
##   await SliceWarm.run(level)

const PICTURES := 4

static var _kept := {} ## models already fetched, held so that they stay in memory

var lv: SliceLevel


static func run(level: SliceLevel) -> void:
	var w := SliceWarm.new()
	w.lv = level
	level.cam.add_child(w)
	w.position = Vector3(0, 0, -3.0)
	w.scale = Vector3.ONE * 0.004
	w._make()
	for i in PICTURES:
		await level.get_tree().process_frame
	if is_instance_valid(w):
		w.queue_free()


func _make() -> void:
	_people()
	_effects()
	_gods()
	lv.audio.fetch()
	if not lv.plan.boss.is_empty():
		lv.arena.warm(self)


func _show(mesh: Mesh, mat: Material) -> void:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	add_child(m)


# ------------------------------------------------------------------ who may come
func _people() -> void:
	var looks := []
	var said := JSON.stringify(lv.plan.d)
	for k: String in SliceRakshasa.KINDS:
		if said.contains("\"%s\"" % k) or SliceRakshasa.BEFORE.values().has(k):
			looks.append(SliceRakshasa.KINDS[k])
	if not lv.plan.boss.is_empty():
		var book := SliceBoss.read(lv.plan.boss.file)
		var own: Dictionary = SliceRakshasa.KINDS["bruiser"].merged(book.get("look", {}), true)
		if book.get("route", "") == "beast":
			var b := SliceBeast.new()
			b.visible = false
			lv.add_child(b)
			b.process_mode = Node.PROCESS_MODE_DISABLED
			lv.set_meta("beast", b)
		elif book.has("route"):
			own.route = book.route
		looks.append(own)
		for s: Dictionary in book.stages:
			if s.has("wears"):
				looks.append(own.merged(s.wears, true))
		for what: String in book.get("adorn", []):
			match what:
				"horse":
					_keep("horse", SliceLord._horse())
				"masks":
					for i in SliceMasks.KINDS.size():
						SliceMasks.face(i)
					add_child(SliceMasks.new())
	for look: Dictionary in looks:
		var id := "%s %s %s" % [look.get("poly", look.body), look.right, look.left]
		if _kept.has(id) or not (PolyGame.on and PolyDemon.can(look)):
			continue
		var a := SliceActor.new()
		add_child(a)
		var tall := look.duplicate()
		tall.tall = float(look.tall)
		PolyDemon.build(a, tall)
		for side in [["R", look.right], ["L", look.left]]:
			if side[1] != "":
				a.meshes.append(PolyDemon.give(a.skel, side[1], side[0]))
		_kept[id] = a.meshes.map(func(m: MeshInstance3D) -> Mesh: return m.mesh)
		if look.has("route"): # his skin, as a ground to climb on
			SliceHide.of(a.skel)


func _keep(id: String, n: Node3D) -> void:
	add_child(n)
	if n is MeshInstance3D:
		_kept[id] = [n.mesh, n.get_meta("looks", [])]


# ------------------------------------------------------------------ what flies, shines and burns
func _effects() -> void:
	var at := global_position
	var bits := SliceBits.of(lv)
	for k: String in SliceBits.HOLDS:
		if k != "print":
			bits.throw(k, 1, at, {"speed": [0.0, 0.0], "fall": 0.0, "life": [0.1, 0.1], "size": [0.002, 0.002]})
	for shot in ["stone", "spear", "arrow"]:
		add_child(SliceLevel._flier(shot, SliceLevel._hero_flier.bind(shot)))
	add_child(SliceLevel._flier("their_stone", SliceLevel._stone_flier))
	add_child(SliceLevel._flier("their_arrow", SliceLevel._arrow_flier))
	SliceFx.crack(self, at, 0.01)
	add_child(SliceFx.fire(0.5))
	add_child(SliceFx.sparks(1.0))
	add_child(SliceFx.daze(1.8))
	for i in 6:
		SliceFx.blood_tex(i)
	var quad := QuadMesh.new()
	_show(quad, SliceFx.ring_mat(Color.BLACK))
	_show(quad, SliceStreak.paint())
	_show(quad, SliceStealthView.fan_mat())
	_show(quad, SliceNameShield.dome_mat())
	for shape in ["ring", "fan", "lane"]:
		var m := SliceMark.new()
		add_child(m)
		m.lay(lv, shape, lv.hero.position, 0.0, {"far": 1.0})
	for d in [SliceFx.stain(self, at, 0.01), SliceFx.stain(self, at, 0.01, true)]:
		d.modulate.a = 0.0


# ------------------------------------------------------------------ the gifts of the gods
func _gods() -> void:
	var quad := QuadMesh.new()
	for k in ["gust", "front", "frost"]:
		_show(quad, SliceGodFx._mat(k, Color(0, 0, 0, 0)))
	for k in ["beam", "sign", "stroke", "shaft", "dawn", "glow"]:
		_show(quad, SliceGodFx._mat(k, Color(0, 0, 0, 0), "blend_add"))
	var sea := SliceGodFx.sea(lv, Vector3.ZERO, 0.01, Vector3.ONE)
	sea.reparent(self, false)
