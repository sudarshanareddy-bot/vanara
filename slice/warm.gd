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

static var _held := {} ## what they are painted with: a paint that nobody holds is forgotten, and prepared again in play

var lv: SliceLevel


static func run(level: SliceLevel) -> void:
	var w := SliceWarm.new()
	w.lv = level
	level.cam.add_child(w)
	w.position = Vector3(0, 0, -3.0)
	w.scale = Vector3.ONE * 0.004
	w._make()
	hold(w)
	for i in PICTURES:
		await level.get_tree().process_frame
	await w._walk_through()
	if is_instance_valid(w):
		w.queue_free()


func _make() -> void:
	_people()
	_effects()
	_gods()
	lv.audio.fetch()
	if not lv.plan.boss.is_empty():
		lv.arena.warm(self)


## Once along the whole way, a picture at each place, as the player will see it: so the
## houses, plants and people that stand there are prepared too, and not when he arrives.
const STOPS := 16
func _walk_through() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var way: Array[Vector2] = []
	for q in lv.plan.d.get("trail", []):
		way.append(Vector2(q[0], q[1]))
	for m in lv.missions:
		if m.d.get("area") is Array:
			way.append(Vector2(m.d.area[0], m.d.area[1]))
	if not lv.plan.boss.is_empty():
		way.append(Vector2(lv.plan.boss_at.x, lv.plan.boss_at.z))
	var stops: Array[Vector2] = []
	for p in way:
		if stops.all(func(q: Vector2) -> bool: return q.distance_to(p) > 9.0):
			stops.append(p)
	var eye := Camera3D.new()
	eye.fov = lv.cam.fov
	eye.near = lv.cam.near
	eye.far = lv.cam.far
	eye.attributes = lv.cam.attributes
	lv.add_child(eye)
	eye.make_current()
	for i in mini(STOPS, stops.size()):
		var p: Vector2 = stops[i * stops.size() / mini(STOPS, stops.size())]
		var at := Vector3(p.x, lv.height_at(p.x, p.y) + 1.0, p.y)
		eye.look_at_from_position(at + Vector3(-7.5, 11.0, -7.5), at)
		await lv.get_tree().process_frame
	await lv.get_tree().process_frame
	lv.cam.make_current()
	eye.queue_free()


static func hold(top: Node) -> void:
	for n: GeometryInstance3D in top.find_children("*", "GeometryInstance3D", true, false):
		var paints := [n.material_override, n.material_overlay]
		var meshes := []
		if n is MeshInstance3D and n.mesh:
			meshes.append(n.mesh)
			for i in n.get_surface_override_material_count():
				paints.append(n.get_surface_override_material(i))
		elif n is MultiMeshInstance3D and n.multimesh:
			meshes.append(n.multimesh.mesh)
		elif n is GPUParticles3D:
			paints.append(n.process_material)
			meshes.append(n.draw_pass_1)
		for m in meshes:
			if m:
				for i in m.get_surface_count():
					paints.append(m.surface_get_material(i))
		for p in paints:
			if p:
				_held[p] = true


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
	var breath := lv.mood.breath() # what flies up when a camp is freed
	add_child(breath)
	breath.emitting = true
	add_child(SliceLevel.life_flame())
	add_child(SliceLevel.bolt_look(Vector3.FORWARD))
	if not lv.plan.boss.is_empty():
		add_child(SliceVikata.smoke_trail())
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
