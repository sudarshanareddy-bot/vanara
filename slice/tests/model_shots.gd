extends "res://slice/tests/fight_shots.gd"
## A new body for Angada seen from close by in the real game, through the real buttons: a sheet of pictures per
## movement, in turn from half in front and half behind.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --blocky old-world --slice-model scene=running,air,roll,mace [out=/tmp] [cell=320] [every=4] [film]
## "film": single pictures instead of sheets, for a clip. "game": seen by the camera of the game. "far=6": how far the camera stands.

var cells: Array[Image] = []
var cell := 320
var every := 4
var to := "/tmp"
var dist := 3.3
var pitch := 0.22
var angles := [35.0, 215.0]
var film := false
var other: Node3D ## whom the camera looks at, if not the hero
var _one := ""
var at_bone := "" ## what the camera looks at; "": his hips


func _ready() -> void:
	var o := {}
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	cell = int(o.get("cell", 320))
	every = int(o.get("every", 4))
	to = o.get("out", "/tmp")
	film = "film" in OS.get_cmdline_user_args()
	var main := get_parent()
	await main._begin()
	main.hud.hide()
	main.hud.fade.color.a = 0.0
	get_window().mode = Window.MODE_WINDOWED
	get_window().size = Vector2i(cell * 16 / 9, cell) if film else Vector2i(cell, cell)
	lv = main.level
	h = lv.hero
	lv.using_pad = true
	for one in String(o.get("scene", "running")).split(","):
		_one = one
		n = 0
		cells.clear()
		angles = [35.0, 215.0]
		at_bone = ""
		dist = float(o.get("far", 3.3))
		h.equip("gada")
		_alone()
		print("filming ", one, " after ", Time.get_ticks_msec() / 1000, " s")
		await call("_" + one)
		if not film:
			_sheet()
		print("moves done: ", one, " ", n)
	get_tree().quit()


func _alone() -> void: # nobody else in the picture
	if _one in ["words", "helped", "goes"]:
		return
	for v in lv.find_children("*", "Node3D", true, false):
		if v is SliceVanara:
			v.visible = false


func _process(_dt: float) -> void:
	if not lv or "game" in OS.get_cmdline_user_args(): # the game's own camera
		return
	var a: float = h.facing + deg_to_rad(angles[(n / every) % angles.size()])
	var mid := h.skel.global_transform * h.skel.get_bone_global_pose(h.skel.find_bone("DEF-hips")).origin
	if at_bone != "":
		mid = h.skel.global_transform * h.skel.get_bone_global_pose(h.skel.find_bone(at_bone)).origin
	if is_instance_valid(other): # somebody else is looked at
		a = other.global_rotation.y + deg_to_rad(angles[(n / every) % angles.size()])
		mid = other.global_position + Vector3(0, 1.1, 0)
	lv.cam.look_at_from_position(mid + Vector3(sin(a), pitch, cos(a)) * dist, mid)
	lv.cam.fov = 45.0


func _frame(d: Vector3) -> void:
	if n % 12 == 0:
		_alone()
	lv.using_pad = true
	var r := d.dot(Vector3(-1, 0, 1).normalized())
	var f := d.dot(Vector3(1, 0, 1).normalized())
	for p in [["s_right", r], ["s_left", -r], ["s_up", f], ["s_down", -f]]:
		if p[1] > 0.05:
			Input.action_press(p[0], p[1])
		else:
			Input.action_release(p[0])
	var shown := film or n % every == 0 or "drawn" in OS.get_cmdline_user_args() # "drawn": every frame, for particles
	RenderingServer.render_loop_enabled = shown
	await get_tree().process_frame
	if film or n % every == 0:
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image()
		if film:
			DirAccess.make_dir_recursive_absolute(to + "/" + _one)
			im.save_jpg("%s/%s/%04d.jpg" % [to, _one, n], 0.93)
		else:
			im.convert(Image.FORMAT_RGB8)
			cells.append(im)
	if Input.is_action_pressed("s_jump") and h.mover.vel.y < 4.0 and n % 2 == 0:
		Input.action_release("s_jump")
	n += 1
	if n % 20 == 0:
		print("  ", n, " ", Time.get_ticks_msec() / 1000, " s, ", h.mover.state, " ", h.anim.current_animation)


func _sheet() -> void:
	var s := cells[0].get_size()
	var cols := 6
	var out := Image.create(cols * s.x, ceili(cells.size() / float(cols)) * s.y, false, Image.FORMAT_RGB8)
	for i in cells.size():
		out.blit_rect(cells[i], Rect2i(Vector2i.ZERO, s), Vector2i(i % cols * s.x, i / cols * s.y))
	out.save_jpg("%s/%s.jpg" % [to, _one], 0.88)


func _running() -> void:
	await _spot()
	await _wait(0.5)
	await _hold(Vector3(0.6, 0, 1), 1.5)


func _air() -> void:
	await _spot()
	await _hold(Vector3(0, 0, 1), 0.3)
	await _leap(Vector3(0, 0, 1))
	await _hold(Vector3(0, 0, 1), 0.4)
	await _leap(Vector3(0, 0, 1))
	await _hold(Vector3(0, 0, 1), 1.3)


func _roll() -> void:
	await _spot()
	await _hold(Vector3(0, 0, 1), 0.2)
	await _press("s_dodge", 2, Vector3(0, 0, 1))
	await _wait(1.0)


func _climb() -> void:
	angles = [140.0, 215.0]
	var l := _tree_near(Vector3(3.6, 0, 8.0))
	await _at(l.a + Vector3(-1.5, 0.2, -1.5))
	await _run_to(l.a, 0.8)
	await _hold(l.a - h.position, 1.2)


func _swim() -> void:
	angles = [50.0, 230.0]
	var best := Vector3.INF # the nearest deep water
	for x in range(-140, 141, 4):
		for z in range(-60, 161, 4):
			var p := Vector3(x, 0, z)
			if lv.world.height(x, z) < SliceWorld.WATER - 1.8 and p.length() < best.length():
				best = p
	print("water at ", best)
	h.mover.pos = Vector3(best.x, SliceWorld.WATER, best.z)
	h.mover._go("swim")
	await _at(h.mover.pos)
	await _wait(0.8)
	await _hold(Vector3(-1, 0, 0), 1.6)


func _hanging() -> void:
	_clear()
	_on_bough(Vector3(18, 0, 50))
	await _wait(0.3)
	await _press("s_hang", 2)
	await _wait(1.4)


func _mace() -> void:
	angles = [35.0]
	await _gada()


func _sitting() -> void:
	await _spot()
	h._hands_free(true)
	for i in 40:
		PolyStance.sit(h.skel, 0.3)
		await _frame(Vector3.ZERO)


## His face, his fist round the weapon and his feet, standing.
func _close() -> void:
	await _spot()
	await _wait(0.6)
	for b in [["DEF-head", 0.9], ["DEF-hand.R", 0.8], ["DEF-hand.L", 0.8], ["DEF-toe.L", 1.0]]:
		at_bone = b[0]
		dist = b[1]
		angles = [20.0, 290.0 if b[0] == "DEF-hand.R" else 80.0]
		await _wait(every * 2.0 / 24.0)


## Beside two others, half from the front.  who=rama,r_warrior
func _beside() -> void:
	await _spot()
	dist = 5.0
	angles = [0.0]
	var side := h.forward().cross(Vector3.UP).normalized()
	var who := ["rama", "r_warrior"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("who="):
			who = Array(a.substr(4).split(","))
	for i in who.size():
		var f := PolyAngada.figure(who[i])
		lv.add_child(f)
		f.position = h.position + side * (-1.3 + 2.6 * i) - h.forward() * 0.2
		f.rotation.y = h.facing
	await _wait(0.7)


## The bends from very near: the shoulder in a blow from above, the hip and knee crouching.
func _bends() -> void:
	await _spot()
	at_bone = "DEF-upper_arm.R"
	dist = 1.5
	angles = [-30.0, 215.0]
	await _press("s_heavy", 26)
	await _wait(0.5)
	at_bone = "DEF-shin.R"
	angles = [20.0, 250.0]
	Input.action_press("s_crouch")
	await _wait(0.6)
	Input.action_release("s_crouch")


## A little of everything in one go, to show to people (with "film").
func _reel() -> void:
	await _spot(Vector3(0, 0, -4))
	angles = [40.0]
	dist = 3.6
	await _wait(0.8)
	await _hold(Vector3(0.15, 0, 1), 0.9)
	await _leap(Vector3(0.15, 0, 1))
	await _hold(Vector3(0.15, 0, 1), 0.4)
	await _leap(Vector3(0.15, 0, 1))
	await _hold(Vector3(0.15, 0, 1), 1.0)
	await _press("s_dodge", 2, Vector3(0.15, 0, 1))
	await _wait(0.8)
	_foe(h.position + h.forward() * 2.0)
	for i in 4:
		await _press("s_attack", 2)
		await _wait(0.26)
	await _wait(0.4)
	await _press("s_heavy", 22)
	await _wait(1.3)


## His left fist in the two-handed blows.
func _grip() -> void:
	await _spot()
	at_bone = "DEF-hand.L"
	dist = 1.3
	angles = [40.0, 150.0, 215.0]
	await _press("s_heavy", 26)
	await _wait(0.6)
	h.equip("spear")
	await _wait(0.4)
	for i in 3:
		await _press("s_attack", 2)
		await _wait(0.26)


## Shoots while he walks: the feet must step and the arrow lie on the string. The foe stands ahead of him, then beside him.
func _slingwalk() -> void:
	await _walkshoot("sling")


func _spearwalk() -> void:
	await _walkshoot("spear", "s_heavy")


func _bowwalk() -> void:
	await _walkshoot("bow")


func _bowstill() -> void:
	await _spot()
	h.equip("bow")
	angles = [-60.0, 40.0]
	_foe(h.position + Vector3(5.5, 0, 6))
	await _wait(0.3)
	await _press("s_attack", 2)
	await _wait(0.8)
	await _press("s_heavy", 24)
	await _wait(0.5)


func _walkshoot(what: String, button := "s_attack") -> void:
	await _spot()
	h.equip(what)
	angles = [-70.0, -70.0]
	_foe(h.position + Vector3(0, 0, 11))
	await _wait(0.2)
	for way in [Vector3(0, 0, 1), Vector3(1, 0, 0.1), Vector3(0, 0, -1)]:
		var from := h.position
		var k := n
		await _press(button, 14, way)
		await _hold(way, 0.4)
		print("went %.2f m in %d pictures, legs %.2f" % [h.position.distance_to(from), n - k, h.stride.much])


## Every kind of thing he carries, from the side and from in front, standing and running.
func _carrying() -> void:
	angles = [90.0, 25.0]
	for w: String in ["jar", "child", "flame", "herb", "sandalwood", "stone", "thorns", "timber", "sack", "garland"]:
		await _spot()
		h.facing = 0.0
		var th := lv.loose.cargo(w, w, h.position + Vector3(0, 0, 0.9), 0.75)
		lv.loose.lift(h, th)
		for i in 14:
			lv.cam.fov = 45.0
			await get_tree().process_frame
		n = 0
		every = 5
		await _wait(0.3)
		await _hold(Vector3(0, 0, 1), 0.45)
		print("carries ", w, " box ", th.box)
		lv.loose.held = null
		lv.loose.all.erase(th)
		th.node.queue_free()


## The mace on his back while his hands are full: does it lie against him, standing, running, crouching?
func _back() -> void:
	angles = [150.0, 215.0, 90.0]
	dist = 2.4
	every = 6
	await _spot()
	lv.loose.lift(h, lv.loose.cargo("jar", "jar", h.position + Vector3(0, 0, 0.9), 0.75))
	await _hold(Vector3.ZERO, 0.9)
	await _hold(Vector3(0, 0, 1), 1.0)


## The child on his arms, near by.
func _kid() -> void:
	angles = [40.0, 90.0, 150.0]
	dist = 2.0
	await _spot()
	lv.loose.lift(h, lv.loose.cargo("child", "Child", h.position + Vector3(0, 0, 0.9), 0.85))
	await _hold(Vector3.ZERO, 0.8)
	await _hold(Vector3(0, 0, 1), 0.5)
	var k: SliceKid = lv.loose.held.node
	print("KID ", k.is_visible_in_tree(), k.global_position - h.position, k.who.global_position - h.position, k.who.scale, k.who.meshes.size(), k.who.anim.current_animation)
	for m in k.who.meshes + k.find_children("*", "MeshInstance3D", true, false): print("KM ", m.get_path(), " ", m.visible, " ", m.get_aabb(), " ", m.global_transform, " ", m.visibility_range_end, " ", m.transparency, " ", m.layers, " ", m.mesh, " ", m.skin, " ", m.get_active_material(0))


## spots=x_y_z/x_y_z: he stands there, first as the solid shapes have him, then
## with his soles set on what is drawn, then he walks on.
func _soles() -> void:
	angles = [100.0]
	pitch = 0.75
	every = 9
	await _spot()
	for q in "".join(Array(OS.get_cmdline_user_args()).filter(func(a): return a.begins_with("spots="))).substr(6).split("/"):
		var v := q.split_floats("_")
		h.position = Vector3(v[0], v[1] + 0.05, v[2])
		h.mover.pos = h.position
		var soles := h.skel.get_node("Soles") as SliceSoles
		for on in [false, true]:
			soles.active = on
			await _hold(Vector3.ZERO, 0.7)
		print("SOLES %s at %s: %s, tipped %s" % [q, h.position, soles._off, soles._tip])
		await _hold(Vector3(0, 0, 1), 0.5)


## Three foes come at him and at whoever stands there for the first talk: do they help? (with "game")
func _helped() -> void:
	every = 16
	lv.hud.show()
	await _hold(Vector3.ZERO, 4.0)
	for i in 3:
		var d := lv._spawn("grunt", lv.hero.position + Vector3(4.0 + i * 1.5, 0, 3.0 - i * 2.0), "film", false)
		d.visible = true
		d.state = "chase"
	for i in 8:
		await _hold(Vector3.ZERO, 1.0)
	for d in lv.demons:
		if is_instance_valid(d):
			print("HELPED foe life ", d.hp, " of ", d.max_hp)


## Somebody says a line while he plays on: do the words stand over his head? (with "game")
func _words() -> void:
	every = 14
	lv.hud.show()
	await _hold(Vector3.ZERO, 3.5)
	for who: String in lv.story._cast:
		var fig: Node3D = lv.story.fig_of(who)
		if not is_instance_valid(fig) or not fig.is_visible_in_tree():
			continue
		h.position = fig.position + Vector3(2.5, 0.2, -2.0)
		h.mover.pos = h.position
		await _hold(Vector3.ZERO, 1.2)
		lv.story._say(who, "Keep behind me, prince. I can hear them among the trees.", 4.0)
		every = 1
		n = 0
		await _hold(Vector3.ZERO, 0.25)
		every = 14
		print("WORDS ", who)
		await _hold(Vector3.ZERO, 1.2)
		await _hold(Vector3(1, 0, 0), 0.6) # he goes away: over the head as long as it is seen, then at the top
		return


## The first talk of the level: do they look each other in the face?
func _talking() -> void:
	angles = [80.0, 80.0]
	await _spot()
	var talk: Dictionary = lv.story.d.talks[0]
	lv.story._start(talk)
	every = 12
	await _wait(5.0)


## Whoever stands by for the first talk has said it and goes: does he walk off?
func _goes() -> void:
	angles = [80.0]
	await _spot()
	await _wait(3.0)
	for who in lv.story._cast:
		var c: Dictionary = lv.story._cast[who]
		if is_instance_valid(c.fig) and not c.fig is SliceAlly:
			print("GOES ", who, " from ", c.fig.position)
			lv.story.d.cast[who] = [{"when": ["said:nobody"], "at": [0, 0], "yaw": 0}]
			c.spot = 0
			break
	for i in 14:
		await _wait(0.6)
		if lv.story._going.is_empty():
			break
		var g: Dictionary = lv.story._going[0]
		print("GOES %.1f s at %s, plays %s, seen %s" % [g.t, g.fig.position, g.fig.anim.current_animation, lv.cam.is_position_in_frustum(g.fig.global_position + Vector3(0, 1, 0))])
	print("GOES left to go: ", lv.story._going.size())


## Esc, main menu, and on again: how long each takes. The second time round the level has been opened from the title.
static var _left := 0


func _leaving() -> void:
	var main := get_parent()
	if _left > 0:
		print("TIME level again after %d ms, paused %s, mode %s" % [Time.get_ticks_msec() - _left, get_tree().paused, lv.mode])
	var t0 := Time.get_ticks_msec()
	main.leave()
	await RenderingServer.frame_post_draw
	print("TIME menu on screen after %d ms, paused %s" % [Time.get_ticks_msec() - t0, get_tree().paused])
	get_viewport().get_texture().get_image().save_jpg("%s/leaving.jpg" % to, 0.85)
	await get_tree().create_timer(0.7, true).timeout
	if _left > 0:
		return get_tree().quit()
	_left = Time.get_ticks_msec()
	main.begin_from("continue")
	await get_tree().create_timer(60.0, true).timeout


## A real rakshasa with a bow shoots at him, by his own will, near and far.
func _archers() -> void:
	await _spot(Vector3(0, 0, 3.0))
	h.max_hp = 4000.0
	h.hp = 4000.0
	var d := lv._spawn("archer", Vector3(2.0, 0, 11.0), "film", false)
	d.visible = true
	d.state = "chase"
	d.cd = 0.1
	other = d
	dist = 4.2
	angles = [60.0, 60.0]
	every = 4
	var hp := h.hp
	await _wait(5.0)
	print("archer: hero lost %.0f in 5 s" % (hp - h.hp))
	other = null


## He grinds the medicine, lays it on, and stands up: where are his arms afterwards?
func _medicine() -> void:
	var m := lv._mission("healer") as SliceRemedy
	for k in lv.missions:
		if k == m:
			break
		k.done = true
		k.entered = true
	for g in ["neem", "leaf", "banana_leaf"] + m._recipe().needs.keys():
		lv.bag.d.goods[g] = 9
	var at := m._at(m.d.area)
	h.mover.place(at + Vector3(0, 0.1, -1.3))
	h.position = h.mover.pos
	h.facing = 0.0
	dist = 3.0
	angles = [60.0, 60.0]
	every = 9
	await _wait(0.6)
	Input.action_press("s_interact")
	await _wait(3.2)
	Input.action_release("s_interact")
	print("ground up: ", m._ground_up)
	await _wait(1.6)
	print("arms reach %.2f, action '%s'" % [h.look._reach_w, h.action])


## Angada carries the flame to his father's pyre.
func _funeral() -> void:
	var m := lv._mission("fire")
	for k in lv.missions:
		if k == m:
			break
		k.recall({"done": true, "entered": true})
	h.mover.place(lv.ground([0.6, 92.8]) + Vector3(0, 0.1, 0))
	h.position = h.mover.pos
	h.facing = 0.3
	dist = 5.5
	angles = [55.0, 55.0]
	every = 14
	await _wait(1.0)
	for i in 3: # the shrine beside it is lit first
		if lv.loose.held == null:
			await _press("s_interact")
			await _wait(1.0)
	for i in 90:
		var to := (lv.ground([-6, 99]) - h.position) * Vector3(1, 0, 1)
		if to.length() < 2.0:
			break
		await _frame(to.normalized())
	print("holds ", lv.loose.held.d.name if lv.loose.held else "nothing", ", ", (lv.ground([-6, 99]) - h.position).length(), " m left")
	await _press("s_interact")
	await _wait(4.0)
	print("fire done: ", m.done)
