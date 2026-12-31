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
	for i in PICTURES:
		await level.get_tree().process_frame
	hold(w) # only now: things take on their flat planes a picture after they appear (poly_game.gd)
	await w._walk_through()
	if is_instance_valid(w):
		w.queue_free()


func _make() -> void:
	SliceDrawn.of(lv).prepare()
	_people()
	_effects()
	_gods()
	_things()
	_skins()
	_hidden()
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


## What is laid over a whole body later: the shade when he hides, stone on his legs, the outline of
## a guard under a tree. The same paint on anything but a body is another look, so a body wears them all.
func _skins() -> void:
	if not PolyGame.on:
		return
	var coats: Array[ShaderMaterial] = [SliceHero.shade_paint(), SliceCanopy.shape()]
	var stone: Script = load("res://slice/extras/stone_feet.gd")
	for e in lv.plan.d.get("extras", []):
		if e.get("do", "") == "stone_feet":
			coats.append(stone.paint())
	if JSON.stringify(lv.plan.d).contains("ashvins"):
		coats.append((lv.gifts as SliceGifts)._gilt())
	var under: Material = null
	for c in coats: # copies, one over the other: what is painted in play stays free of them
		var own := c.duplicate() as ShaderMaterial
		own.next_pass = under
		under = own
	var he := PolyAngada.figure("angada", "Idle")
	add_child(he)
	for m in SliceActor._all(he, "MeshInstance3D"):
		m.material_overlay = under


## What stands in the level already but shows itself only later (water that begins to run, signs,
## marks, lids): one of each kind of look, as a speck.
func _hidden() -> void:
	var had := {}
	for n: MeshInstance3D in lv.find_children("*", "MeshInstance3D", true, false):
		if n.is_visible_in_tree() or n.mesh == null or n.mesh.get_surface_count() == 0 or n.skin or is_ancestor_of(n):
			continue
		var m := n.mesh
		var paint: Material = n.material_override if n.material_override else n.get_active_material(0)
		var key := [paint.shader if paint is ShaderMaterial else paint, m.surface_get_format(0) if m is ArrayMesh else 0, n.cast_shadow]
		if had.has(key):
			continue
		had[key] = true
		var o := MeshInstance3D.new()
		o.mesh = m
		o.material_override = n.material_override
		for i in n.get_surface_override_material_count():
			o.set_surface_override_material(i, n.get_surface_override_material(i))
		o.material_overlay = n.material_overlay
		o.cast_shadow = n.cast_shadow
		if n.has_meta("dressed"):
			o.set_meta("dressed", true)
		var big := m.get_aabb()
		o.scale = Vector3.ONE / maxf(big.size.length(), 0.1)
		add_child(o)
		o.position = -big.get_center() * o.scale.x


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
		var book := lv.plan.boss_book()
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
	if not looks.is_empty() and PolyGame.on and PolyDemon.can(looks[0]): # one with a torch: only what somebody holds is painted as in play
		var bearer := SliceActor.new()
		add_child(bearer)
		PolyDemon.build(bearer, looks[0].duplicate())
		SliceRakshasa.hold(bearer.skel, SliceTreeWatch.torch(), "L", 1.0, false)
		var shield := PolyDemon.give(bearer.skel, "shield", "L") as MeshInstance3D # any camp may be mixed with shields
		var lit := ShaderMaterial.new()
		lit.shader = preload("res://slice/flash.gdshader")
		shield.material_overlay = lit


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
	add_child(SliceShadowHand.new())
	SliceGoldenSign.warm(self)
	if not lv.plan.boss.is_empty():
		add_child(SliceVikata.smoke_trail())
	var flame := SliceFx.fire(1.0) # with its shadows: at night any flame may throw them (flicker_light.gd)
	add_child(flame)
	add_child(SliceFx.sparks(1.0))
	add_child(SliceTreeWatch.beam())
	add_child(SliceFx.daze(1.8))
	for i in 6:
		SliceFx.blood_tex(i)
	var quad := QuadMesh.new()
	_show(quad, SliceFx.ring_mat(Color.BLACK))
	_show(quad, SliceCanopy.shape())
	_show(SliceStreak.speck(), SliceStreak.paint())
	_show(SliceStreak.speck(), SliceGoldArc.paint())
	_show(SliceBlaze.shape(), SliceBlaze.paint())
	_show(SliceStealthView.shape(), SliceStealthView.fan_mat())
	_show(quad, SliceNameShield.dome_mat())
	for shape in ["ring", "fan", "lane"]:
		var m := SliceMark.new()
		add_child(m)
		m.lay(lv, shape, lv.hero.position, 0.0, {"far": 1.0})
	var count := Label3D.new() # a blow's number
	count.text = "1"
	count.font = load("res://slice/assets/fonts/Eczar.ttf")
	count.font_size = 52
	count.outline_size = 12
	count.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	count.no_depth_test = true
	add_child(count)
	for d in [SliceFx.stain(self, at, 0.01), SliceFx.stain(self, at, 0.01, true)]:
		d.modulate.a = 0.0


# ------------------------------------------------------------------ the gifts of the gods
func _gods() -> void:
	if lv.gifts is SlicePowers:
		_new_gods()
	var quad := QuadMesh.new()
	for code in [SliceDownpour.FALL, SliceDownpour.MUD]:
		var m := SliceDownpour.mat(code)
		m.set_shader_parameter("gone", 1.0)
		_show(quad, m)
	_show(SliceDownpour.tuft(), SliceDownpour.mat(SliceDownpour.SPROUT))
	for k in ["beam", "shaft", "dawn", "glow"]:
		_show(quad, SliceGodFx._mat(k, Color(0, 0, 0, 0), "blend_add"))
	_show(_bare(), SliceGodFx._mat("dawn", Color(0, 0, 0, 0), "blend_add"))
	SliceFlow.new().coil(0.3, 0.0, 0.3, 1.0, 1.0, 0.0, 0.1).lay(self, global_position, Color.BLACK, 0.0, {"much": 0.01}) # they lie on shapes of their own
	SliceBolt.strike(self, global_position, global_position + Vector3(0.002, 0.002, 0), 0.0001, 2.0)
	var block := SliceWonder.stone_block(lv, 1.2)
	add_child(block)
	_show(_bare(), SliceGround.paint())
	_show(quad, SliceDownpour.mat(SliceRainCloud.CLOUD))
	_show(quad, SliceDownpour.mat(SliceWaterPillar.CODE))
	_show(_bare(), SliceStealthView.fan_mat())
	var sea := SliceGodFx.sea(lv, Vector3.ZERO, 0.01, Vector3.ONE)
	sea.reparent(self, false)


func _new_gods() -> void:
	var quad := QuadMesh.new()
	var lines := SliceMaceLines.of(lv.hero)
	if lines:
		_show(lines.mesh, lines.material_override)
	if JSON.stringify(lv.plan.d).contains("ashvins"):
		add_child(SliceTwinStar.new())
		var mace := PolyArms.make("mace")
		mace.material_overlay = (lv.gifts as SliceGifts)._gilt()
		add_child(mace)
	for k in ["sun", "ray", "pool"]:
		_show(quad, SliceGlory.mat(k, Color(0, 0, 0, 0)))
	var aim := (lv.gifts as SlicePowers).aim
	for n in [aim._area, aim._reach]:
		_show(_bare(), n.material_override)
	var tail := SliceGlory.tail(0.1, 4)
	add_child(tail)
	var wave := SliceGlory.roller(lv, 1.0)
	wave.reparent(self, false)
	var lies := SliceGlory.wash(lv, lv.hero.position, Vector3.FORWARD, 2.0, 2.0) # draws nothing yet: no water has come
	get_tree().create_timer(2.0).timeout.connect(lies.queue_free)


## One triangle that knows no more than where it lies in the picture.
func _bare(sided := false) -> ArrayMesh:
	var t := SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1)]:
		t.set_uv(p)
		if sided:
			t.set_normal(Vector3.BACK)
		t.add_vertex(Vector3(p.x, p.y, 0.0))
	t.index()
	return t.commit()


# ------------------------------------------------------------------ what lies about, is lit, thrown or worn
func _things() -> void:
	for id: String in SliceBag.read().goods:
		add_child(SliceGoods.make(id))
	_show(QuadMesh.new(), SliceLamp.burning())
	var fire := SliceFlames.over([Vector3.ZERO], 0.01)
	fire.top_level = false
	add_child(fire)
	add_child(SliceDemon.smoke_ring(Color(0.25, 0.08, 0.35, 0.6), 0.6))
	var said := JSON.stringify(lv.plan.d)
	if said.contains("\"alike\""):
		add_child(SliceAlike.smoke())
	if lv.plan.boss.is_empty():
		return
	var book := lv.plan.boss_book()
	if book.has("route"): # where he can be held and struck
		for code: String in [SliceGiant.WOUND, SliceGiant.HOLD]:
			for mesh: Mesh in [SphereMesh.new(), _bare(true)]:
				var m := ShaderMaterial.new()
				m.shader = SliceArena._made(code)
				_show(mesh, m)
	var thrown := {}
	for m: Dictionary in book.get("moves", {}).values():
		if m.get("what", "stone") != "arrow":
			thrown[m.get("what", "stone")] = true
	for what: String in thrown:
		if what == "timber":
			add_child(lv.young_palm(4.4))
		else:
			add_child(SliceProps.make(what))
