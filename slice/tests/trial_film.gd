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
	var his: String = {"Jog_Fwd": "Run"}.get(s, s)
	twin.visible = twin_anim.has_animation(his)
	var b := Basis(Vector3.UP, h.facing)
	twin.global_transform = Transform3D(b, h.global_position + b.x * -side)
	if twin.visible:
		if twin_anim.current_animation != his:
			twin_anim.play(his)
			twin_anim.speed_scale = 0.0
		twin_anim.seek(h.anim.current_animation_position, true)
	for v in eye:
		var mid := h.global_position + Vector3(0, 1.05, 0)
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


func _note(_much: float) -> void:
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
	look = {"at": "", "far": 4.2, "turn": -35.0, "up": 0.15}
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


func _t_objects() -> void: # rope, pot, push, lever: no game button plays them, so they are simply played
	look = {"at": "", "far": 3.6, "turn": 50.0, "up": 0.12}
	await _spot()
	h.arsenal.hand.visible = false
	for c in ["Lever", "Rope", "Pot_Lift", "Pot_Carry", "Block_Push"]:
		h.play_action(c, 1.0, 0.05)
		h.action_left = 99.0
		for i in int(h.anim.get_animation(c).length * 24.0) - 1:
			h.arsenal.hand.visible = false
			await _frame(Vector3.ZERO)
	h.stop_action()
	h.arsenal.hand.visible = true
