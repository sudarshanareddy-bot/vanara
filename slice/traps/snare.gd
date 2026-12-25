extends SliceTrap
## A net under leaves, tied to a bent bamboo pole. Whoever steps in it is
## swung up and hangs there. Angada bites himself free (mash E or attack); a
## rakshasa hangs until the net gives way. Angada's own vine snare is the same
## with a loop of vine.

const HIGH := 1.4

var pole: Node3D
var net: Node3D
var pile: Node3D
var bagged: MeshInstance3D
var who = null ## the hero or a rakshasa
var bitten := 0.0
var _bend := 0.0
var _bend_v := 0.0
var _top := Vector3.ZERO
var _line: MeshInstance3D


func first() -> Dictionary:
	return {"turn": 0.0, "holds": 6.5, "heavy": 2.4, "dmg": 6.0, "bites": 6}


func title() -> String:
	return "snare"


func build() -> void:
	var g := SliceGoods
	var out := Vector3(sin(deg_to_rad(d.turn) + PI * 0.5), 0, cos(deg_to_rad(d.turn) + PI * 0.5))
	pole = Node3D.new()
	add_child(pole)
	pole.global_position = ground(at.x + out.x * 1.9, at.z + out.z * 1.9)
	pole.rotation.y = atan2(-out.x, -out.z)
	net = Node3D.new()
	add_child(net)
	bagged = MeshInstance3D.new()
	var e := SphereMesh.new()
	e.radius = 0.62
	e.height = 2.1
	e.radial_segments = 14
	e.rings = 10
	bagged.mesh = e
	bagged.material_override = _net_mat()
	bagged.visible = false
	add_child(bagged)
	var flat := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2(1.7, 1.7)
	flat.mesh = p
	flat.material_override = _net_mat()
	flat.position.y = 0.05
	net.add_child(flat)
	pile = leaves(net, 1.15, 74 if not mine else 34, int(at.x * 5 + at.z * 3), mine)
	reset()


static var _nets: StandardMaterial3D


static func _net_mat() -> StandardMaterial3D:
	if _nets:
		return _nets
	var im := Image.create(64, 64, true, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var a := mini(posmod(x + y, 32), 32 - posmod(x + y, 32))
			var b := mini(posmod(x - y, 32), 32 - posmod(x - y, 32))
			var on := mini(a, b) < 3
			var s := 0.75 + 0.25 * sin((x + y * 0.5) * 1.6)
			im.set_pixel(x, y, Color(0.5 * s, 0.38 * s, 0.22 * s, 1.0 if on else 0.0))
	im.generate_mipmaps()
	_nets = StandardMaterial3D.new()
	_nets.albedo_texture = ImageTexture.create_from_image(im)
	_nets.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	_nets.alpha_scissor_threshold = 0.35
	_nets.cull_mode = BaseMaterial3D.CULL_DISABLED
	_nets.uv1_scale = Vector3(5, 5, 1)
	_nets.roughness = 0.95
	return _nets


func reset() -> void:
	_let_go()
	net.visible = true
	bagged.visible = false
	_bend = 1.0
	_bend_v = 0.0
	_draw_pole()


## The pole as it stands now: bent right down (1) or sprung up (0).
func _draw_pole() -> void:
	for c in pole.get_children():
		pole.remove_child(c)
		c.queue_free()
	var g := SliceGoods
	var green := g.mat("snarepole", Color(0.42, 0.5, 0.2), 0.6)
	var knot := g.mat("snareknot", Color(0.6, 0.62, 0.34), 0.6)
	var p := Vector3.ZERO
	var way := Vector3(0, 1, -0.12).normalized()
	for i in 9:
		var s := g._turn(pole, [[0.05 - i * 0.004, 0.0], [0.046 - i * 0.004, 0.46]], green, 7)
		var side := Vector3.RIGHT
		s.transform = Transform3D(Basis(side, way, side.cross(way)), p)
		var k := g._turn(s, [[0.05 - i * 0.004, -0.015], [0.058 - i * 0.004, 0.0], [0.05 - i * 0.004, 0.015]], knot, 7)
		k.position = Vector3.ZERO
		p += way * 0.46
		way = way.rotated(Vector3.RIGHT, lerpf(0.13, 0.33, _bend)).normalized()
	_top = pole.global_transform * p
	if _line:
		_line.queue_free()
	_line = rope(self, to_local(_top), to_local(_holds_at()), 0.018)


func _holds_at() -> Vector3:
	if who != null and is_instance_valid(who):
		return who.position + Vector3(0, 2.0 if who == lv.hero else who.tall() + 0.15, 0)
	return at + Vector3(0, 0.06, 0) if state == "set" else _top - Vector3(0, 0.7, 0)


func tick(dt: float) -> void:
	if state == "set":
		if hero_in(at, 0.75 if not lv.hero.crouching else 0.42) and not mine and lv.hero.mover.state == "ground" and lv.hero.invuln <= 0.0:
			_spring(lv.hero)
			return
		for o in foes(at, 0.85):
			if blunders(o):
				return _spring(o)
		return
	if t < 1.6 or who != null:
		_bend_v += (0.12 + (0.25 if who != null and who != lv.hero and is_instance_valid(who) and who.heavy() else 0.0) - _bend) * 160.0 * dt
		_bend_v *= exp(-5.0 * dt)
		_bend += _bend_v * dt
		_draw_pole()
	if who == null:
		return
	if not is_instance_valid(who) or who.dead:
		return _tear()
	var k := smoothstep(0.0, 0.35, t)
	var swing := Vector3(sin(t * 2.6), 0, cos(t * 2.1)) * 0.22 * exp(-t * 0.35)
	var p := at + Vector3(0, HIGH * (k + 0.12 * sin(minf(t * 9.0, PI))), 0) + swing
	bagged.global_position = p + Vector3(0, 0.95 if who == lv.hero else who.tall() * 0.5, 0)
	bagged.rotation.y = t * 0.7 * exp(-t * 0.2)
	if who == lv.hero:
		_hold_hero(p, dt)
	else:
		_hold_foe(p, dt)


func _spring(victim) -> void:
	go("sprung")
	who = victim
	bitten = 0.0
	net.visible = false
	bagged.visible = true
	SliceFx.burst(lv, at + Vector3(0, 0.2, 0), "leaves", Vector3.UP, 1.4)
	lv.audio.play_at("swing2", at, 2.0, 0.7)
	if victim == lv.hero:
		bagged.scale = Vector3.ONE
		lv.loose.drop()
		victim.net_him(self)
		lv.noise(at, [16.0, 0.9])
		lv.kick(0.2)
	else:
		bagged.scale = Vector3.ONE * victim.tall() / 1.95 * Vector3(1.25 if victim.heavy() else 1.05, 1, 1.25 if victim.heavy() else 1.05)
		victim.net_him()
		if mine:
			lv.hud.toast("Snared! Strike while he hangs")
		lv.noise(at, [7.0, 0.4])


func _hold_hero(p: Vector3, dt: float) -> void:
	var h := lv.hero
	h.position = p
	h.facing += dt * 0.9 * exp(-t * 0.4)
	lv.tip = "[s_interact]  Press again and again to bite yourself free"
	lv.hud.hold(bitten)
	if h.input_enabled and (Input.is_action_just_pressed("s_interact") or Input.is_action_just_pressed("s_attack") or Input.is_action_just_pressed("s_jump")):
		bitten += 1.0 / float(d.bites)
		_bend_v += 1.5
		SliceFx.burst(lv, p + Vector3(0, 1.3, 0), "chips", Vector3.UP, 0.3)
		lv.audio.play_at("step", p, -6.0, 1.6)
	bitten += dt / (1.2 if lv.devotion.has("garuda") else 9.0) # it gives way in the end by itself
	if bitten >= 1.0:
		_tear()


func _hold_foe(p: Vector3, _dt: float) -> void:
	who.position = p
	who.facing += _dt * 0.8 * exp(-t * 0.4)
	who.play_clip("Dizzy", 0.2, 1.8)
	if t > (d.heavy if who.heavy() else d.holds):
		_tear()


func _tear() -> void:
	SliceFx.burst(lv, bagged.global_position, "chips", Vector3.UP, 1.0)
	lv.audio.play_at("swing1", at, 0.0, 1.4)
	_let_go()
	bagged.visible = false
	t = 0.0


func _let_go() -> void:
	if who != null and is_instance_valid(who):
		if who == lv.hero:
			who.out_of_net(at)
		elif not who.dead:
			who.out_of_net()
	who = null


func hit(p: Vector3, r: float, what: String) -> bool:
	if state == "set" and what in ["stone", "boulder", "log", "pot", "firepot", "body"] and Vector2(p.x - at.x, p.z - at.z).length() < 0.8 + r and p.y - at.y < 0.6:
		go("sprung")
		net.visible = false
		SliceFx.burst(lv, at, "leaves", Vector3.UP, 1.0)
		lv.audio.play_at("swing2", at, 0.0, 0.7)
	return false


func reach() -> float:
	return 1.9


func hand() -> Vector3:
	return at if state != "set" or lv.hero.position.distance_to(at) < 1.9 else pole.global_position


func say() -> String:
	return ("Take your snare up again" if mine else "Untie the snare") if state == "set" else ""


func disarmed() -> void:
	if mine:
		return take_back()
	if lv.mode == "play" and lv.progress.going:
		lv.bag.take("rope", 2)
	go("safe")
	net.visible = false
	_bend = 0.1
	_draw_pole()
