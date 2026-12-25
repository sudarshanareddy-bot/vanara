extends Node
## The polygonal skin beside the game as it is: the same places, the same moment.
##   godot --rendering-driver vulkan -- --slice-poly [only=hall,camp] [size=1280x720]
## Pictures go to shots/poly/<place>_before.jpg and _after.jpg.

## where he stands, which way he looks, the camera's eye and aim beside him, and who
## is with him: [kind, x, z, turn] from him
const PLACES := {
	"hall": {"at": [6.5, 25.5], "face": 0.5, "eye": [-2.2, 2.6, 8.6], "aim": [1.6, 1.5, 0.0],
		"with": [["grunt", 3.4, -1.6, -1.6], ["chital", -3.4, -2.6, 1.1], ["peacock", 5.4, 1.6, -0.6]]},
	"hall2": {"at": [8.5, 27.5], "face": -1.9, "eye": [-4.6, 2.6, -3.9], "aim": [2.0, 1.5, 0.5],
		"with": [["grunt", 2.6, 1.0, -2.0], ["chital", -2.6, 1.6, 1.1], ["peacock", 4.4, -1.0, -0.6]]},
	"group": {"at": [7.6, 27.6], "face": -1.7, "eye": [-5.0, 2.3, -4.2], "aim": [1.6, 1.3, 0.9],
		"with": [["grunt", 1.0, 2.7, -2.7], ["brute", 1.4, 5.2, -2.7], ["chital", 3.6, -2.7, -2.4], ["peacock", -1.4, 3.7, -2.0], ["elephant", 9.0, 7.0, -1.9]]},
	"tree": {"at": [2.0, 44.0], "face": -1.2, "eye": [5.5, 2.3, 4.6], "aim": [-3.5, 2.6, -3.0], "with": [["grunt", -1.6, -2.6, 0.8]]},
	"far": {"at": [6.5, 25.5], "face": 0.7, "eye": [-14, 30, -34], "aim": [20, 0, 40], "with": []},
	"shrine": {"at": [3.0, 44.0], "face": 2.6, "eye": [1.0, 2.8, -7.0], "aim": [1.0, 1.5, 0.0],
		"with": [["grunt", 2.2, 3.4, -2.6], ["chital", -4.6, 2.6, 1.6], ["elephant", 5.5, 6.0, -2.2]]},
	"near": {"at": [8.5, 27.5], "face": -1.9, "eye": [-2.3, 1.9, -1.75], "aim": [0.35, 1.30, -0.1],
		"with": [["grunt", 2.6, 1.6, -2.0], ["peacock", 4.4, -1.0, -0.6]]},
	"gate": {"at": [-2.0, 91.0], "face": 2.7, "eye": [1.5, 2.8, -7.5], "aim": [0.4, 1.7, 0.0],
		"with": [["grunt", 2.6, 0.2, -1.8], ["archer", -2.8, 1.6, 2.2], ["chital", 5.0, 2.0, -2.0]]},
	"meadow": {"at": [-10.0, 45.0], "face": 2.7, "eye": [2.0, 2.6, -7.5], "aim": [0.4, 1.6, 0.0],
		"with": [["grunt", 2.6, 0.2, -1.8], ["chital", -2.8, 1.6, 2.2], ["elephant", 5.0, 6.0, -2.0]]},
	"play": {"at": [6.5, 25.5], "face": 0.7, "eye": [], "aim": [], "with": [["grunt", 2.6, -0.8, -1.8], ["archer", 4.2, 1.6, -2.0], ["chital", -4.0, -2.0, 1.0]]},
}

var lv: SliceLevel


func _ready() -> void:
	var only := PackedStringArray()
	var size := Vector2i(1280, 720)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			only = a.substr(5).split(",")
		if a.begins_with("size="):
			size = Vector2i(int(a.substr(5).get_slice("x", 0)), int(a.substr(5).get_slice("x", 1)))
	DirAccess.make_dir_recursive_absolute("res://shots/poly")
	get_window().size = size
	var main := get_parent()
	await main._begin()
	main.hud.visible = false
	main.hud.fade.color.a = 0.0
	lv = main.level
	lv.hero.input_enabled = false
	lv.set_process(false)
	lv.hero.set_process(false)
	lv.hero.set_physics_process(false)
	for d in lv.demons:
		d.set_process(false)
		d.set_physics_process(false)
	for w in lv.wildlife:
		w.set_process(false)
	print("demons ", lv.demons.map(func(d): return d.kind), " animals ", lv.wildlife.map(func(w): return w.kind))
	if "list" in OS.get_cmdline_user_args():
		_list()
		get_tree().quit()
		return
	var places := Array(only) if not only.is_empty() else PLACES.keys()
	# films, in the new look with "poly": the camera goes round him; he runs, dashes, leaps, fights
	var args := OS.get_cmdline_user_args()
	if "orbit" in args or "show" in args or "boss" in args:
		if "mixed" in args:
			PolySkin.mode = "mixed"
		if "boss" in args: # a cut from a great fight: level=c5_78_kumbha boss
			await _boss()
			get_tree().quit()
			return
		if "show" in args: # friends who follow him and fight
			lv.hero.position = Vector3(7, lv.height_at(7, 50), 50)
			for f in [["hanuman", 9.2, 51.6], ["chapala", 5.0, 52.0], ["jambavan", 9.4, 48.6]]:
				lv.allies._new(f[0], lv.ground([f[1], f[2]]))._set_state("with")
		if "poly" in args:
			PolySkin.dress(lv)
			PolyAngada.wear(lv.hero)
		if "show" in args:
			await _show("poly" in args)
		if "orbit" in args:
			await _orbit("poly" in args)
		get_tree().quit()
		return
	if "mixed" in args:
		PolySkin.mode = "mixed"
	if "cast" in args or "show" in args:
		_company()
	if "one" in args: # one picture of one look
		if not "now" in args:
			PolySkin.dress(lv)
			PolyAngada.wear(lv.hero)
		for k in places:
			_stand(PLACES[k])
			if "cast" in args:
				_cast(PLACES[k])
			await _shot("%s_%s" % [k, "now" if "now" in args else PolySkin.mode])
		get_tree().quit()
		return
	for k in places:
		_stand(PLACES[k])
		await _shot(k + "_before")
	if "before" in OS.get_cmdline_user_args():
		get_tree().quit()
		return
	var t0 := Time.get_ticks_msec()
	PolySkin.dress(lv)
	PolyAngada.wear(lv.hero)
	print("dressed in ", Time.get_ticks_msec() - t0, " ms")
	for k in PolySkin.report:
		print("  ", k, " ", PolySkin.report[k])
	for k in places:
		_stand(PLACES[k])
		await _shot(k + "_after")
	get_tree().quit()


func _stand(p: Dictionary) -> void:
	var h := lv.hero
	var at := Vector3(p.at[0], lv.height_at(p.at[0], p.at[1]), p.at[1])
	h.mover.place(at)
	h.position = at
	h.facing = p.face
	h.rotation.y = p.face
	h.anim.play("Idle")
	h.anim.seek(0.6, true)
	var used := []
	for n in lv.demons:
		n.visible = false
	for w in p.with:
		var list: Array = lv.demons + lv.wildlife
		for n in list:
			if n.kind == w[0] and not n in used:
				used.append(n)
				n.visible = true
				var q := Vector3(at.x + w[1], 0, at.z + w[2])
				q.y = lv.height_at(q.x, q.z)
				n.position = q
				n.facing = w[3]
				n.rotation.y = w[3]
				break
	if p.eye.is_empty():
		lv.snap_camera()
	else:
		lv.cam.look_at_from_position(at + Vector3(p.eye[0], p.eye[1], p.eye[2]), at + Vector3(p.aim[0], p.aim[1], p.aim[2]))
	if p.eye.size() and p.eye[1] > 9.0: # seen from high up: no leaves fold away
		at.y -= 1000.0
	RenderingServer.global_shader_parameter_set("hero_chest", at + Vector3(0, 1.1, 0))


func _shot(name_: String) -> void:
	for i in 5:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var t := Time.get_ticks_usec()
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/poly/%s.jpg" % name_, 0.93)
	print("shot ", name_, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		" draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " ms a frame here ", (Time.get_ticks_usec() - t) / 3000)


## Six seconds round Angada, near to far, at the temple.
func _orbit(poly: bool) -> void:
	var dir := "res://shots/orbit_%s" % ("poly" if poly else "now")
	DirAccess.make_dir_recursive_absolute(dir)
	_stand(PLACES.near)
	var at := lv.hero.position
	for i in 144:
		var t := smoothstep(0.0, 1.0, i / 143.0)
		var a := lerpf(-2.75, -1.35, t)
		var far := lerpf(2.6, 6.0, t)
		var eye := at + Vector3(sin(a) * far, lerpf(1.7, 2.9, t), cos(a) * far)
		eye.y = maxf(eye.y, lv.height_at(eye.x, eye.z) + 0.6)
		lv.cam.look_at_from_position(eye, at + Vector3(0, lerpf(1.35, 1.2, t), 0))
		lv.hero.look.step(1.0 / 24.0)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/%03d.jpg" % [dir, i], 0.92)


var _eye := Vector3.ZERO
var _aim := Vector3.ZERO
var _follow := false
var _set := false ## the camera stands where _eye says
const EYE := Vector3(5.6, 2.9, 1.5)


func _process(dt: float) -> void: # after the game has placed its own camera
	if _set:
		lv.cam.look_at_from_position(_eye, _aim)
		return
	if not _follow:
		return
	var at := lv.hero.position
	_aim = _aim.lerp(at + Vector3(0, 1.0, 0), 1.0 - exp(-9.0 * dt))
	_eye = _eye.lerp(at + EYE, 1.0 - exp(-6.0 * dt))
	_eye.y = maxf(_eye.y, lv.height_at(_eye.x, _eye.z) + 0.8)
	lv.cam.look_at_from_position(_eye, _aim)


## Through the real buttons: a run with a dash, a leap and a double leap, a
## second dash, then the first camp of rakshasas.
func _show(poly: bool) -> void:
	var secs := 9.4
	var every := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("secs="):
			secs = float(a.substr(5))
		if a.begins_with("every="):
			every = int(a.substr(6))
	if "light" in OS.get_cmdline_user_args(): # shadows near him only: films in half the time
		(lv.get_node("Sun") as DirectionalLight3D).directional_shadow_max_distance = 26.0
	var dir := "res://shots/show_%s" % (PolySkin.mode if poly else "now")
	DirAccess.make_dir_recursive_absolute(dir)
	var h := lv.hero
	lv.set_process(true)
	h.set_process(true)
	h.set_physics_process(true)
	for d in lv.demons:
		d.set_process(true)
		d.set_physics_process(true)
	for w in lv.wildlife:
		w.set_process(true)
	h.input_enabled = true
	lv.using_pad = true
	h.position = Vector3(7, lv.height_at(7, 50), 50)
	h.mover.place(h.position)
	h.facing = PI
	process_priority = 1000
	_aim = h.position + Vector3(0, 1.0, 0)
	_eye = h.position + EYE
	_follow = true
	var press := {12: "s_dodge", 34: "s_jump", 45: "s_jump", 70: "s_dodge"} # frame -> button
	var last := 0
	for i in int(secs * 24.0):
		var goal := Vector3(0.5, 0, 27)
		var near := 1e9
		for d in lv.demons:
			if is_instance_valid(d) and not d.dead and d.state != "dormant" and d.position.distance_to(h.position) < near:
				near = d.position.distance_to(h.position)
				if near < 9.0:
					goal = d.position
		var to := goal - h.position
		to.y = 0
		_steer(to.normalized() if to.length() > 1.6 else to.normalized() * 0.3)
		if press.has(i):
			_tap(press[i], true)
		elif press.has(i - 3):
			_tap(press[i - 3], false)
		elif i > 100 and near < 6.0 and i - last > 62: # in the fight now and then a dash, or a leap into a blow
			last = i
			press[i] = "s_dodge" if (i / 62) % 2 else "s_jump"
			_tap(press[i], true)
		_tap("s_attack", near < 2.7 and i > 84 and i % 8 < 4)
		h.hp = maxf(h.hp, 60.0)
		if DisplayServer.get_name() == "headless":
			await get_tree().process_frame
			if i % 4 == 0:
				print("SHOW %d %s y %.1f at %.1f %.1f near %.1f kills %d" % [i, h.mover.state, h.position.y - lv.height_at(h.position.x, h.position.z), h.position.x, h.position.z, near, h.kills])
			continue
		RenderingServer.render_loop_enabled = i % every == 0 # frames nobody keeps need not be drawn
		if i % every:
			await get_tree().process_frame
			continue
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/%03d.jpg" % [dir, i / every], 0.92)
	print("show done, at ", h.position, " kills ", h.kills)
	_follow = false
	h.input_enabled = false
	for b in ["s_dodge", "s_jump", "s_attack", "s_up", "s_down", "s_left", "s_right"]:
		Input.action_release(b)
	lv.set_process(false)


func _tap(a: String, down: bool) -> void: # as an event, or a press between two frames is lost
	if Input.is_action_pressed(a) != down:
		var ev := InputEventAction.new()
		ev.action = a
		ev.pressed = down
		Input.parse_input_event(ev)


func _steer(d: Vector3) -> void:
	var r := d.dot(Vector3(-1, 0, 1).normalized())
	var f := d.dot(Vector3(1, 0, 1).normalized())
	for p in [["s_right", r], ["s_left", -r], ["s_up", f], ["s_down", -f]]:
		if p[1] > 0.05:
			Input.action_press(p[0], p[1])
		else:
			Input.action_release(p[0])


func _list() -> void:
	var seen := {}
	for n in PolySkin._all(lv):
		if not (n is MeshInstance3D and n.mesh or n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh):
			continue
		var m: Mesh = n.mesh if n is MeshInstance3D else n.multimesh.mesh
		var up := []
		var p: Node = n
		while p != lv and up.size() < 5:
			var sc: Script = p.get_script()
			up.append(sc.resource_path.get_file() if sc else str(p.name).rstrip("0123456789").left(22))
			p = p.get_parent()
		var mat: Material = n.get_active_material(0) if n is MeshInstance3D and m.get_surface_count() else m.surface_get_material(0) if m.get_surface_count() else null
		var key := "%s | %s | %s | %s" % ["/".join(up), m.resource_path.trim_prefix("res://slice/assets/").left(50), (mat.shader.resource_path.get_file() if mat is ShaderMaterial else mat.get_class()) if mat else "-", str(n.get_meta("plant", ""))]
		seen[key] = seen.get(key, 0) + 1
	for k in seen:
		print("L ", seen[k], " ", k)


## Friends beside him: who, look, tint, x and z from him, turn, size
const FRIENDS := [["hanuman", "hanuman", "ffffff", 1.6, -1.5, -1.9, 1.06], ["chapala", "chapala", "ffffff", 2.0, 1.7, -1.5, 0.9], ["jambavan", "jambavan", "ffffff", 3.4, 0.2, -1.7, 1.12]]
var _friends: Array[SliceVanara] = []


func _company() -> void:
	for f in FRIENDS:
		var v := SliceVanara.new()
		lv.add_child(v)
		v.setup(f[1], Color(f[2]))
		v.scale = Vector3.ONE * f[6]
		_friends.append(v)


func _cast(p: Dictionary) -> void:
	for i in FRIENDS.size():
		var x: float = p.at[0] + FRIENDS[i][3]
		var z: float = p.at[1] + FRIENDS[i][4]
		_friends[i].position = Vector3(x, lv.height_at(x, z), z)
		_friends[i].rotation.y = FRIENDS[i][5]


## A few seconds of a boss fight, he and the boss in their new shapes.
func _boss() -> void:
	var h := lv.hero
	var gate: Vector3 = lv.plan.boss_at + Vector3(0, 0, -8)
	gate.y = lv.height_at(gate.x, gate.z)
	for d in lv.demons:
		d.queue_free()
	lv.demons.clear()
	lv.set_process(true)
	for n in [h]:
		n.set_process(true)
		n.set_physics_process(true)
	h.mover.place(gate)
	h.position = gate
	h.input_enabled = true
	lv.using_pad = true
	lv.stage = "roam"
	lv.arena.told["intro"] = true
	lv._start_boss()
	RenderingServer.render_loop_enabled = false
	for i in 30:
		await get_tree().process_frame
	var b: SliceActor = lv.boss
	var who := "kumbhakarna" if lv.plan.d.boss.file == "kumbhakarna" else "ravana"
	PolyAngada.friend(b, who)
	for n in b.skel.get_children(): # the crown of his old shape
		if n is BoneAttachment3D and n.bone_name == "DEF-head":
			n.visible = false
	PolySkin.dress(lv)
	PolyAngada.wear(h)
	print("BOSS ", b.name, " ", b.model.scale, " bones ", b.skel.get_bone_count(), " scale ", b.scale)
	var big: float = maxf((b.skel.global_transform * b.skel.get_bone_global_rest(b.skel.find_bone("DEF-head"))).origin.y - b.position.y, 1.5) / 1.6
	print("size ", big)
	(lv.get_node("Sun") as DirectionalLight3D).directional_shadow_max_distance = 30.0
	var dir := "res://shots/boss_%s" % who
	DirAccess.make_dir_recursive_absolute(dir)
	process_priority = 1000
	var every := 1
	var secs := 5.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("every="):
			every = int(a.substr(6))
		if a.begins_with("secs="):
			secs = float(a.substr(5))
	for i in int(secs * 24.0):
		var to := b.position - h.position
		to.y = 0.0
		var far := 1.4 + big * 0.7
		_steer(to.normalized() if to.length() > far else Vector3.ZERO)
		for t in [["s_jump", 14], ["s_jump", 25], ["s_dodge", 66], ["s_jump", 100]]:
			if i == t[1] or i == t[1] + 3:
				_tap(t[0], i == t[1])
		_tap("s_attack", to.length() < far + 0.8 and i % 8 < 4)
		h.hp = maxf(h.hp, 60.0)
		var mid := h.position.lerp(b.position, 0.5) + Vector3(0, 0.62 * big + 0.35, 0)
		var side := to.normalized().cross(Vector3.UP)
		if i > 0 and side.dot(_eye - mid) < 0.0: # he springs about: the camera stays on its side of them
			side = -side
		_aim = mid if i == 0 else _aim.lerp(mid, 0.12)
		if who == "ravana": # from behind Angada, so that the ten heads are seen
			side = side * 0.42 - to.normalized() * 0.75
		var eye := mid + side * (2.6 + 1.5 * big + to.length() * 0.45) - to.normalized() * (1.0 + 0.5 * big) + Vector3(0, 0.5 - 0.35 * big, 0)
		_eye = eye if i == 0 else _eye.lerp(eye, 0.06)
		_eye.y = maxf(_eye.y, lv.height_at(_eye.x, _eye.z) + 0.9)
		_set = true
		if DisplayServer.get_name() == "headless":
			await get_tree().process_frame
			if i % 12 == 0:
				print("SHOW %d %s off %.1f boss %s hp %.0f" % [i, h.mover.state, to.length(), b.state, b.hp])
			continue
		RenderingServer.render_loop_enabled = i % every == 0
		if i % every:
			await get_tree().process_frame
			continue
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/%03d.jpg" % [dir, i / every], 0.92)
	print("boss done")
