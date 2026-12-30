extends Node
## Films what the plants do when they are touched, through the real buttons and the play camera:
## walk (walking, stopping, turning in the grass: the check for the "fisheye lens"), blow (three strokes and a heavy
## blow), stone (a stone lifted and thrown, another that rolls), gust (a god's wind), fire, rain, fall (a rakshasa dies).
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-plants level=<id> at=x,z [scene=walk,blow,stone,gust] [size=960x540] [every=6] [low]
## Saved as shots/plants/<scene>/f0001.jpg

var lv: SliceLevel
var h: SliceHero
var fps := 24
var step := 1
var n := 0
var folder := ""
var home := Vector3.ZERO
var _own: Camera3D


func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	get_viewport().disable_3d = true
	var o := {"at": "0,0", "scene": "walk", "size": "960x540", "every": "1"}
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	step = int(o.every)
	get_window().size = Vector2i(int(o.size.get_slice("x", 0)), int(o.size.get_slice("x", 1)))
	var main := get_parent()
	main.level.apply_quality(0 if "low" in OS.get_cmdline_user_args() else 1)
	await main._begin()
	main.hud.fade.color.a = 0.0
	main.hud.story_box.visible = false
	main.hud.visible = false
	lv = main.level
	h = lv.hero
	lv.using_pad = true
	if not "foes" in OS.get_cmdline_user_args(): # nobody disturbs the picture
		for d in lv.demons:
			d.queue_free()
		lv.demons.clear()
	home = lv.ground([float(o.at.get_slice(",", 0)), float(o.at.get_slice(",", 1))])
	for one in o.scene.split(","):
		n = 0
		folder = one
		DirAccess.make_dir_recursive_absolute("res://shots/plants/" + folder)
		h.position = home
		h.hp = h.max_hp
		await get_tree().process_frame
		lv.snap_camera()
		await _wait(0.5)
		await call("_" + one)
		var marks := [0, 0, 0]
		for i in range(0, SliceBrush._held.size(), 4):
			marks[0] += int(SliceBrush._held[i + 1] > 0.0)
			marks[1] += int(SliceBrush._held[i + 2] > 0.0)
		for i in range(0, SliceBrush._map.size(), 4):
			marks[2] += int(SliceBrush._map[i + 3] > 0.0)
		print("plants done: ", one, " ", n, " frames; squares pressed ", marks[0], ", scorched ", marks[1], ", touched ", marks[2])
	get_tree().quit()


const RIGHT := Vector3(-0.707, 0, 0.707) ## on the screen
const DOWN := Vector3(-0.707, 0, -0.707)


func _walk() -> void:
	await _hold(RIGHT, 0.6)
	await _wait(1.6)
	await _hold(DOWN, 0.5)
	await _hold(-RIGHT, 0.6)
	await _wait(1.2)
	for i in 36: # a tight circle: turning on the spot, more or less
		await _hold(RIGHT * cos(i * 0.35) + DOWN * sin(i * 0.35), 0.09)
	await _wait(2.0)


func _blow() -> void:
	await _hold(RIGHT, 0.4)
	for i in 3:
		await _tap("s_attack")
		await _wait(0.42)
	await _wait(0.5)
	await _tap("s_heavy")
	await _wait(2.6)


func _stone() -> void:
	lv.loose.lay("stone", lv.ground([h.position.x + sin(h.facing) * 0.9, h.position.z + cos(h.facing) * 0.9]))
	var rolls: Variant = lv.loose.lay("boulder", lv.ground([h.position.x + RIGHT.x * 3.6 - DOWN.x * 2.2, h.position.z + RIGHT.z * 3.6 - DOWN.z * 2.2]))
	await _wait(0.4)
	await _tap("s_interact")
	await _wait(1.5)
	await _hold(RIGHT, 0.3)
	await _tap("s_attack")
	await _wait(2.2)
	lv.loose.knock(rolls, (DOWN - RIGHT).normalized() * 5.0, 0.5)
	await _wait(3.5)


func _gust() -> void:
	await _wait(1.0)
	for i in 5 * fps:
		lv.weather.gust = 1.8 * smoothstep(0.0, 1.0, i / float(fps)) * (1.0 - smoothstep(3.0, 5.0, i / float(fps)))
		await _frame(Vector3.ZERO)
	lv.weather.gust = 0.0
	await _wait(1.0)


func _fire() -> void:
	lv.loose.burn(h.position + RIGHT * 2.2, 1.6, 2.5)
	await _wait(6.0)


func _fall() -> void:
	var d: Variant = lv.spawn_demon("grunt", h.position + Vector3(1.6, 0, 0.2)) if lv.has_method("spawn_demon") else null
	await _wait(0.6)
	for i in 8:
		await _tap("s_heavy")
		await _wait(0.9)
		if d == null or not is_instance_valid(d) or d.dead:
			break
	await _wait(3.0)


func _hold(d: Vector3, secs: float) -> void:
	d.y = 0
	d = d.normalized()
	for i in int(secs * fps):
		await _frame(d)


func _wait(secs: float) -> void:
	await _hold(Vector3.ZERO, secs)


func _tap(a: String) -> void:
	await get_tree().process_frame
	Input.action_press(a)
	await _frame(Vector3.ZERO)
	Input.action_release(a)


func _frame(d: Vector3) -> void:
	lv.using_pad = true
	var r := d.dot(Vector3(-1, 0, 1).normalized())
	var f := d.dot(Vector3(1, 0, 1).normalized())
	for p in [["s_right", r], ["s_left", -r], ["s_up", f], ["s_down", -f]]:
		if p[1] > 0.05:
			Input.action_press(p[0], p[1])
		else:
			Input.action_release(p[0])
	var draw := n % step == 0
	RenderingServer.render_loop_enabled = draw
	get_viewport().disable_3d = not draw
	await get_tree().process_frame
	if draw:
		if "close" in OS.get_cmdline_user_args(): # from the same side but near, to judge single plants
			if _own == null:
				_own = Camera3D.new()
				_own.fov = 20.0 # far enough that the grass is not sunk away before the lens
				add_child(_own)
			_own.look_at_from_position(h.position + Vector3(-5.6, 7.8, -5.6), h.position + Vector3(0, 0.3, 0))
			_own.make_current()
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/plants/%s/f%04d.jpg" % [folder, n / step], 0.9)
	n += 1
