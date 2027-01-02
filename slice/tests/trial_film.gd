extends "res://slice/tests/model_shots.gd"
## TEST COPY ONLY: films the new Angada through the real buttons, by the game's camera and close by at once.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --blocky old-world --slice-trial scene=run,walk,idle,blows,slam [out=/tmp/trial] [size=640x360] [every=1] [views=game,close,twin]
## twin: beside him the same clip at the same moment played straight from the model file, without our code.
## Prints which of our modifiers change his clips, in degrees.

const TWIN := 1 << 17 ## only the third camera sees him
var views := ["game", "close", "twin"]
var box := {} ## view: SubViewport
var eye := {} ## view: Camera3D
var twin: Node3D
var twin_anim: AnimationPlayer
var twin_skel: Skeleton3D
var side := 1.5 ## metres between the two
var look := {"at": "", "far": 3.3, "turn": 60.0, "up": 0.15}
var sums := {}
var counts := {}
var feet := {}


func _ready() -> void:
	var o := {}
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	to = o.get("out", "/tmp/trial")
	every = int(o.get("every", 1))
	views = Array(String(o.get("views", "game,close,twin")).split(","))
	var size: PackedStringArray = String(o.get("size", "640x360")).split("x")
	var main := get_parent()
	await main._begin()
	main.hud.hide()
	main.hud.fade.color.a = 0.0
	get_window().mode = Window.MODE_WINDOWED
	get_window().size = Vector2i(int(size[0]), int(size[1]))
	lv = main.level
	h = lv.hero
	lv.using_pad = true
	if "light" in OS.get_cmdline_user_args(): # quicker to draw
		lv.apply_quality(1)
		lv.cam.far = 50.0
		(lv.get_node("Sun") as DirectionalLight3D).directional_shadow_max_distance = 30.0
	h.skel.set_meta("level", lv)
	SliceTrialAngada.probes(h.skel)
	_make_twin()
	for v in ["close", "twin"]:
		if v in views:
			var b := SubViewport.new()
			b.size = Vector2i(int(size[0]), int(size[1]))
			b.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			b.msaa_3d = get_viewport().msaa_3d
			b.screen_space_aa = get_viewport().screen_space_aa
			b.positional_shadow_atlas_size = 0
			b.use_debanding = get_viewport().use_debanding
			add_child(b)
			var c := Camera3D.new()
			c.fov = 35.0
			c.near = 0.05
			c.far = 60.0
			c.cull_mask = 0xFFFFF & ~TWIN if v == "close" else 0xFFFFF
			c.attributes = lv.cam.attributes
			b.add_child(c)
			c.make_current()
			box[v] = b
			eye[v] = c
	lv.cam.cull_mask &= ~TWIN
	for one in String(o.get("scene", "run")).split(","):
		_one = one
		n = 0
		sums.clear()
		counts.clear()
		feet = {"L": [], "R": []}
		h.equip("gada")
		_alone()
		print("FILM ", one, " after ", Time.get_ticks_msec() / 1000, " s")
		await call("_t_" + one)
		_tell()
	get_tree().quit()


func _alone() -> void: # nobody else in the picture
	for v in lv.find_children("*", "Node3D", true, false):
		if v is SliceActor and v != h and v != foe:
			v.visible = false


func _make_twin() -> void:
	twin = (load(SliceTrialAngada.FILE) as PackedScene).instantiate()
	lv.add_child(twin)
	twin_anim = SliceActor._find(twin, "AnimationPlayer")
	twin_skel = SliceActor._find(twin, "Skeleton3D")
	for m: MeshInstance3D in SliceActor._all(twin, "MeshInstance3D"):
		m.layers = TWIN
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var hand := BoneAttachment3D.new()
	twin_skel.add_child(hand)
	hand.bone_name = "DEF-hand.R"
	if hand.bone_idx < 0:
		hand.bone_name = "DEF-hand_R"
	var f: Array = SliceCharacters.card("angada").fist.R
	var up := Vector3(f[1][0], f[1][1], f[1][2]).normalized()
	var rest := twin_skel.get_bone_global_rest(hand.bone_idx)
	var mace: Node3D = PolyArms.make("mace")
	hand.add_child(mace)
	mace.transform = rest.affine_inverse() * Transform3D(Basis(Quaternion(Vector3.UP, up)), rest.origin + Vector3(f[0][0], f[0][1], f[0][2]))
	for m: MeshInstance3D in SliceActor._all(mace, "MeshInstance3D"):
		m.layers = TWIN


func _process(_dt: float) -> void:
	if not lv or box.is_empty():
		return
	var s: String = h.anim.current_animation
	var his: String = SliceTrialAngada.ours.get(s, "none")
	twin.visible = twin_anim.has_animation(his)
	var b := Basis(Vector3.UP, h.facing)
	twin.global_transform = Transform3D(b, h.global_position + b.x * -side)
	if twin.visible:
		if twin_anim.current_animation != his:
			twin_anim.play(his)
			twin_anim.speed_scale = 0.0
		twin_anim.seek(h.anim.current_animation_position, true)
	for v in eye:
		var mid := h.global_position + Vector3(0, look.get("mid", 1.05), 0)
		if look.at != "":
			mid = h.skel.global_transform * h.skel.get_bone_global_pose(h.skel.find_bone(look.at)).origin
		var a: float = h.facing + deg_to_rad(look.turn)
		var far: float = look.far
		if v == "twin":
			a = h.facing + deg_to_rad(20.0)
			mid = h.global_position + Vector3(0, 1.1, 0) - b.x * side * 0.5
			far = 4.6
		(eye[v] as Camera3D).look_at_from_position(mid + Vector3(sin(a), look.up, cos(a)) * far, mid)


func _frame(d: Vector3) -> void:
	if n % 12 == 0:
		_alone()
	lv.using_pad = true
	var much := minf(d.length(), 1.0)
	var r := d.dot(Vector3(-1, 0, 1).normalized())
	var f := d.dot(Vector3(1, 0, 1).normalized())
	for p in [["s_right", r], ["s_left", -r], ["s_up", f], ["s_down", -f]]:
		if p[1] > 0.02:
			Input.action_press(p[0], p[1])
		else:
			Input.action_release(p[0])
	if "nosoles" in OS.get_cmdline_user_args():
		(h.skel.get_node("Soles") as SkeletonModifier3D).active = false
	var shown := n % every == 0 and DisplayServer.get_name() != "headless"
	if n == 20 and "why" in OS.get_cmdline_user_args():
		var a := h.anim.get_animation(h.anim.current_animation)
		print("WHY ", h.anim.current_animation, " at ", h.anim.current_animation_position, " speed ", h.anim.speed_scale, " active ", h.anim.active, " mode ", h.anim.callback_mode_process, " root ", h.anim.root_node, " tracks ", a.get_track_count(), " ", a.track_get_path(0), " ", a.track_get_path(20), " found ", h.anim.get_node(h.anim.root_node).get_node_or_null(str(a.track_get_path(0)).get_slice(":", 0)), " ", h.skel, " thigh ", h.skel.get_bone_pose_rotation(h.skel.find_bone("DEF-thigh.L")), " key ", a.rotation_track_interpolate(a.find_track("Rig/Skeleton3D:DEF-thigh.L", 1), h.anim.current_animation_position))
	RenderingServer.render_loop_enabled = shown
	await get_tree().process_frame
	if shown:
		await RenderingServer.frame_post_draw
		for v in views:
			DirAccess.make_dir_recursive_absolute("%s/%s_%s" % [to, _one, v])
			var port: Viewport = get_viewport() if v == "game" else box[v]
			port.get_texture().get_image().save_jpg("%s/%s_%s/%04d.jpg" % [to, _one, v, n / every], 0.93)
		if n % 24 == 0:
			print("  picture ", n, " at ", Time.get_ticks_msec() / 1000, " s")
	_note(much)
	n += 1


var _last := {}


## Where both soles are, picture by picture ("soles"): cm over the ground (as against standing still) and cm a second sideways.
func _soles_now() -> void:
	var line := "S %3d %-12s %.2f go %.2f |" % [n, h.anim.current_animation, h.anim.current_animation_position, h.vel.length()]
	for s in ["L", "R"]:
		for b in ["foot", "toe"]:
			var p := h.skel.global_transform * h.skel.get_bone_global_pose(h.skel.find_bone("DEF-%s.%s" % [b, s])).origin
			var rest := h.skel.get_bone_global_rest(h.skel.find_bone("DEF-%s.%s" % [b, s])).origin.y
			var high := (p.y - lv.height_at(p.x, p.z) - rest) * 100.0
			var key: String = b + s
			line += " %s%s %.1f" % [b[0], s, high]
			if b == "toe":
				line += " slip %.0f |" % ((Vector2(p.x, p.z) - (_last.get(key, Vector2(p.x, p.z)) as Vector2)).length() * 2400.0)
			_last[key] = Vector2(p.x, p.z)
	print(line, " body ", "%.1f" % ((h.position.y - lv.height_at(h.position.x, h.position.z)) * 100.0))


func _note(_much: float) -> void:
	if "soles" in OS.get_cmdline_user_args():
		_soles_now()
	var clip: String = h.anim.current_animation
	counts[clip] = counts.get(clip, 0) + 1
	var ch := SliceTrialAngada.changes(h.skel)
	for m in ch:
		for b in ch[m]:
			var k := "%s|%s|%s" % [clip, m, b]
			var e: Array = sums.get(k, [0.0, 0.0])
			sums[k] = [e[0] + ch[m][b], maxf(e[1], ch[m][b])]
	for w in [[0, "(limits) his clip"], [-1, "(limits) at the end"]]:
		var o := SliceTrialAngada.over(h.skel, SliceTrialAngada.chain[w[0]].seen)
		for b in o:
			var k := "%s|%s|%s" % [clip, w[1], b]
			var e: Array = sums.get(k, [0.0, 0.0])
			sums[k] = [e[0] + o[b], maxf(e[1], o[b])]
	if twin.visible:
		for s in ["L", "R"]:
			var b := twin_skel.find_bone("DEF-toe." + s)
			feet[s + "twin"] = feet.get(s + "twin", []) + [[clip, twin_skel.global_transform * twin_skel.get_bone_global_pose(b).origin, h.vel.length()]]
	for s in ["L", "R"]:
		feet[s].append([clip, h.skel.global_transform * h.skel.get_bone_global_pose(h.skel.find_bone("DEF-toe." + s)).origin, h.vel.length()])


func _tell() -> void:
	for c in counts:
		print("CLIP %s: %d pictures" % [c, counts[c]])
		var by := {}
		for k: String in sums:
			if k.get_slice("|", 0) == c:
				var m := k.get_slice("|", 1)
				if not by.has(m):
					by[m] = []
				by[m].append([sums[k][1], "%s %.0f/%.0f" % [k.get_slice("|", 2), sums[k][0] / counts[c], sums[k][1]]])
		for m in by:
			by[m].sort_custom(func(a, b): return a[0] > b[0])
			print("  %s (mean/most): %s" % [m, ", ".join(by[m].slice(0, 9).map(func(x): return x[1]))])
		for s in feet: # a planted toe: the lowest fifth of the clip's pictures
			var ys := []
			for f in feet[s]:
				if f[0] == c:
					ys.append(f[1].y)
			ys.sort()
			var low: float = ys[ys.size() / 5] if ys.size() else 0.0
			var slid := 0.0
			var k := 0
			for i in range(1, feet[s].size()):
				var p: Array = feet[s][i - 1]
				var q: Array = feet[s][i]
				if p[0] == c and q[0] == c and p[1].y <= low + 0.01 and q[1].y <= low + 0.01:
					slid += Vector2(p[1].x - q[1].x, p[1].z - q[1].z).length() * 24.0
					k += 1
			if k:
				print("  foot %s down in %d pictures: slides %.0f cm a second; he goes %.2f m/s" % [s, k, slid / k * 100.0, feet[s][feet[s].size() / 2][2]])


func _t_run() -> void:
	look = {"at": "", "far": 3.6, "turn": 50.0, "up": 0.12}
	await _spot(Vector3(0, 0, 9))
	await _hold(Vector3(0, 0, -1), 1.9)


func _t_walk() -> void:
	look = {"at": "", "far": 3.3, "turn": 50.0, "up": 0.1}
	await _spot(Vector3(0, 0, 6))
	var was: float = h.me.speed
	h.me.speed = 0.81 / SliceMover.SPEED # the game has no walk with the mace: slowed down to what the clip was made for
	await _hold(Vector3(0, 0, -1), 1.9)
	h.me.speed = was


func _t_idle() -> void:
	look = {"at": "", "far": 3.3, "turn": 30.0, "up": 0.1}
	await _spot()
	for v in [["", 3.3, 30.0], ["DEF-hand.R", 0.8, -50.0], ["DEF-hand.L", 0.8, 50.0], ["DEF-upper_arm.R", 1.1, -25.0], ["DEF-foot.L", 0.9, 40.0], ["DEF-head", 0.9, 20.0]]:
		look = {"at": v[0], "far": v[1], "turn": v[2], "up": 0.15}
		for i in 16:
			await _frame(Vector3.ZERO)


func _t_blows() -> void: # two single blows, the sweep, the slam, as the button gives them
	look = {"at": "", "far": 4.6, "turn": -80.0, "up": -0.06, "mid": 0.85} # low from the side, both feet in the picture
	await _spot()
	foe = _foe(h.position + h.forward() * 2.2, 4000.0)
	await _wait(0.3)
	for i in 110:
		if i % 6 == 0 and i < 78:
			await _press("s_attack", 1)
		else:
			await _frame(Vector3.ZERO)


func _t_hands() -> void: # the same again, close on the fist that holds the mace
	look = {"at": "DEF-hand.R", "far": 1.1, "turn": -35.0, "up": 0.1}
	await _spot()
	await _wait(0.2)
	for i in 110:
		if i % 6 == 0 and i < 78:
			await _press("s_attack", 1)
		else:
			await _frame(Vector3.ZERO)


## Rope, pot, lever and push: no game button plays them, so they are simply played, with stand-ins for the things.
func _t_objects() -> void:
	look = {"at": "", "far": 3.7, "turn": 62.0, "up": 0.15}
	await _spot()
	var how: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://slice/tests/trial_moves.json"))
	for c in ["Rope", "Pot_Lift", "Pot_Carry", "Lever", "Block_Push"]:
		var d: Dictionary = how[c]
		var at := Node3D.new()
		h.add_child(at)
		at.rotation.y = h.facing - h.rotation.y
		var it: Node3D
		match c:
			"Rope":
				var a := _v(d.rope_from_to[0])
				var b := _v(d.rope_from_to[1])
				it = _rod(at, a, b, 0.019, Color(0.62, 0.48, 0.28))
			"Lever":
				it = Node3D.new()
				at.add_child(it)
				_rod(it, Vector3.ZERO, Vector3(0, 0, -0.42), 0.03, Color(0.35, 0.22, 0.12))
				_rod(it, Vector3(-0.085, 0, -0.42), Vector3(0.085, 0, -0.42), 0.02, Color(0.35, 0.22, 0.12))
				_rod(at, Vector3(0.1054, 0, 1.0993), Vector3(0.1054, 1.2589, 1.0993), 0.06, Color(0.4, 0.38, 0.35))
			"Block_Push":
				var box := BoxMesh.new()
				box.size = Vector3(1.3, 1.8, 1.0)
				it = _thing(at, box, Color(0.45, 0.42, 0.38))
				it.position = Vector3(0, 0.9, d.block_face_z + 0.5)
			_:
				var jar := SphereMesh.new()
				jar.radius = 0.215
				jar.height = 0.47
				it = Node3D.new()
				at.add_child(it)
				_thing(it, jar, Color(0.62, 0.30, 0.16)).position.y = 0.235
		h.play_action(c, 1.0, 0.05)
		var long := h.anim.get_animation(c).length
		for i in int(long * 24.0) - 1:
			h.action_left = 99.0
			h.arsenal.hand.visible = false
			if d.has("object_time_place_pitch"):
				var keys: Array = d.object_time_place_pitch
				var k: Array = keys[clampi(roundi(h.anim.current_animation_position * 24.0), 0, keys.size() - 1)]
				it.position = _v(k[1])
				it.rotation.x = deg_to_rad(k[2]) if c == "Lever" else 0.0
			await _frame(Vector3.ZERO)
		at.queue_free()
	h.stop_action()
	h.arsenal.hand.visible = true


static func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


func _thing(to: Node3D, mesh: Mesh, c: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = c
	mat.roughness = 0.9
	m.material_override = mat
	to.add_child(m)
	return m


func _rod(to: Node3D, a: Vector3, b: Vector3, r: float, c: Color) -> MeshInstance3D:
	var rod := CylinderMesh.new()
	rod.top_radius = r
	rod.bottom_radius = r
	rod.height = a.distance_to(b)
	var m := _thing(to, rod, c)
	m.transform = Transform3D(Basis(Quaternion(Vector3.UP, (b - a).normalized())), (a + b) * 0.5)
	return m


func _t_hair() -> void: # he stands in the wind, then runs
	look = {"at": "DEF-head", "far": 1.5, "turn": 125.0, "up": 0.1}
	await _spot(Vector3(0, 0, 9))
	await _wait(2.4)
	look = {"at": "DEF-head", "far": 2.2, "turn": 110.0, "up": 0.1}
	await _hold(Vector3(0, 0, -1), 1.0)
	await _wait(0.6)
	print("HAIR most: ", SliceTrialSwing.most, " wind ", lv.weather.now.wind)


func _t_roll() -> void:
	look = {"at": "", "far": 3.8, "turn": 65.0, "up": 0.15}
	await _spot(Vector3(0, 0, 7))
	await _hold(Vector3(0, 0, -1), 0.5)
	var from := h.position
	await _press("s_dodge", 2, Vector3(0, 0, -1))
	await _wait(1.1)
	print("ROLL went %.2f m" % from.distance_to(h.position))


func _t_land() -> void: # down from four metres
	look = {"at": "", "far": 4.4, "turn": 60.0, "up": 0.08}
	await _spot(Vector3(0, 0, 3))
	h.facing = PI
	h.mover.place(Vector3(0, lv.height_at(0, 3) + 4.0, 3))
	h.mover.pos.y = lv.height_at(0, 3) + 4.0
	h.mover._leave(Vector3.ZERO, 0.0, "fall")
	for i in 48:
		await _frame(Vector3.ZERO)
		if i % 3 == 0 and DisplayServer.get_name() == "headless":
			print("LAND %.2f s: %s %s, %.2f m up, hips %.2f over the soles' ground" % [i / 24.0, h.mover.state, h.anim.current_animation, h.mover.pos.y - lv.height_at(0, 3), h.skel.get_bone_global_pose(h.skel.find_bone("DEF-hips")).origin.y])


func _t_leap() -> void: # a leap from the run, and on
	look = {"at": "", "far": 4.6, "turn": 65.0, "up": 0.1}
	await _spot(Vector3(0, 0, 9))
	await _hold(Vector3(0, 0, -1), 0.4)
	await _leap(Vector3(0, 0, -1))
	await _hold(Vector3(0, 0, -1), 1.1)


func _t_meditate() -> void: # before a dark diya; the flame comes by itself when he has sat down
	var l: SliceLamp = null
	for q in lv.lamps:
		if not q.great and not q.lit and (l == null or q.position.length() < l.position.length()):
			l = q
	print("DIYA ", l.id if l else "none", " at ", l.position if l else Vector3.ZERO)
	await _at(l.position)
	var way := Vector3(1, 0, 1).normalized() # he sits with his side to the camera
	for k in 8: # where the ground is level and free
		var w := way.rotated(Vector3.UP, TAU / 8 * k)
		var p := l.position + w * 1.15
		if absf(lv.height_at(p.x, p.z) - l.position.y) < 0.08:
			way = w
			break
	var p := l.position + way * 1.15
	h.mover.place(Vector3(p.x, lv.height_at(p.x, p.z) + 0.05, p.z))
	await _at(h.mover.pos)
	h.facing = atan2(-way.x, -way.z)
	look = {"at": "", "far": 3.6, "turn": 50.0, "up": 0.16}
	await _wait(0.4)
	lv.devotion.calm.sit(h)
	h.hp = h.max_hp * 0.5
	for i in 58:
		await _frame(Vector3.ZERO)
	l.kindle()
	h.hp = h.max_hp * 0.5
	h.bhakti = 0.0
	print("SITS ", h.gather, " ", h.anim.current_animation)
	await _wait(1.8)
	lv.devotion.calm.rise(h)
	await _wait(1.5)


func _t_perch() -> void:
	look = {"at": "", "far": 4.2, "turn": 40.0, "up": 0.05}
	await _perch_spot()


func _perch_spot() -> void:
	var b := _on_bough(Vector3(18, 0, 50))
	print("BOUGH ", b.p, " state ", h.mover.state, " ", h.mover.floor_kind)
	await _wait(0.2)
	h.play_clip("Perch", 0.1)
	for i in 30:
		h.action = "trial"
		h.action_left = 9.0
		if h.anim.current_animation != "Perch":
			h.anim.play("Perch", 0.1)
		await _frame(Vector3.ZERO)
		if i % 8 == 0 and DisplayServer.get_name() == "headless":
			print("PERCH ", h.mover.state, " ", h.anim.current_animation, ["DEF-hips", "DEF-head", "DEF-foot.L", "DEF-foot.R", "DEF-hand.L", "cloth_f.03", "cloth_b.03"].map(func(b): return "%s %.2v" % [b, h.skel.get_bone_global_pose(h.skel.find_bone(b)).origin]))
	h.stop_action()


func _t_climb() -> void:
	look = {"at": "", "far": 3.8, "turn": 130.0, "up": 0.1}
	await _spot()
	await _at(Vector3(-10.5, 0, 53.0))
	h.mover.place(Vector3(-10.5, lv.height_at(-10.5, 53.0) + 0.05, 53.0))
	await _at(h.mover.pos)
	every = 1000
	for i in 150:
		if h.mover.on_climb():
			break
		await _frame(Vector3(-1, 0, 0.25).normalized())
	print("CLIMB ", h.mover.state, " at ", h.position)
	every = int("".join(Array(OS.get_cmdline_user_args()).filter(func(x): return x.begins_with("every="))).substr(6))
	n = 0
	for i in 44:
		await _frame(Vector3(-1, 0, 0.25).normalized())
		if i % 20 == 0:
			print("  climbs ", h.mover.state, " ", h.position, " rate ", h.anim.speed_scale, " ", h.anim.current_animation)


func _t_still() -> void: # one sharp picture, standing in daylight
	look = {"at": "", "far": 3.9, "turn": 35.0, "up": 0.06, "mid": 1.08}
	await _spot(Vector3(0, 0, 7))
	h.facing = PI
	print("STILL quality ", SliceLevel.quality, " hour ", lv.weather.get("hour"), " now ", lv.weather.now, " level ", lv.plan.title, " tonemap ", lv.find_children("*", "WorldEnvironment", true, false).map(func(w): return [w.environment.tonemap_mode, w.environment.tonemap_exposure, w.environment.ambient_light_energy, w.environment.sdfgi_enabled, w.environment.ssao_enabled, w.environment.glow_enabled, w.environment.adjustment_enabled, w.environment.adjustment_contrast, w.environment.adjustment_saturation]), " sun ", [lv.get_node("Sun").light_color, lv.get_node("Sun").light_energy, lv.get_node("Sun").rotation_degrees])
	every = 1000
	n = 1
	await _wait(1.0)
	n = 0
	await _frame(Vector3.ZERO)
