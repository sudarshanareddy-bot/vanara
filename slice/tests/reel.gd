extends Node
## Every movement of Angada, through the real buttons, from where the game's camera stands,
## laid out frame by frame, so that nothing broken or goofy reaches a player.
##   xvfb-run godot --rendering-driver vulkan --fixed-fps 30 -- --blocky old-world --slice-reel level=c1_06_border weapon=gada,spear [do=run,dodge] [every=3]
## One strip for each movement: shots/reel/<weapon>_<movement>.jpg

const TILE := 250
const ACROSS := 8

var lv: SliceLevel
var h: SliceHero
var eye: Camera3D
var every := 3
var _at := Vector3.ZERO
var _take: Array[Image] = []
var _notes: Array[String] = []
var _n := 0
var _on := false


func _ready() -> void:
	var weapons := ["gada"]
	var only := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("weapon="):
			weapons = Array(a.substr(7).split(","))
		if a.begins_with("do="):
			only = Array(a.substr(3).split(","))
		if a.begins_with("every="):
			every = int(a.substr(6))
	DirAccess.make_dir_recursive_absolute("res://shots/reel")
	get_window().size = Vector2i(TILE, TILE)
	var main := get_parent()
	main._begin()
	main.hud.visible = false
	main.hud.fade.color.a = 0.0
	lv = main.level
	h = lv.hero
	get_viewport().disable_3d = true
	eye = Camera3D.new()
	eye.fov = 10.5
	add_child(eye)
	await _frames(40)
	_at = h.position
	for d in lv.demons: # nobody disturbs him
		d.position.y -= 60.0
		d.process_mode = Node.PROCESS_MODE_DISABLED
	for w in weapons:
		if w in ["club", "hammer"] or not w in h.arsenal.models:
			lv.bag.set("weapon", w)
		h.equip(w)
		h.weapon = w
		h.arsenal.draw(w)
		await _frames(20)
		for what in ["stand", "run", "stop", "turn", "jump", "runjump", "double", "dodge", "rundodge", "light", "runlight", "dodgelight", "heavy", "air", "hit", "crouch", "swap"]:
			if only.is_empty() or what in only:
				await _one(w, what)
	get_tree().quit()


func _frames(k: int) -> void:
	for i in k:
		await get_tree().process_frame
		if _on:
			_n += 1
			if _n % every == 0:
				await _picture()


func _picture() -> void:
	var c := lv.cam
	var mid := h.global_position + Vector3(0, 1.05, 0)
	eye.global_position = c.global_position
	eye.look_at(mid)
	eye.fov = rad_to_deg(2.0 * atan(1.75 / c.global_position.distance_to(mid)))
	eye.current = true
	get_viewport().disable_3d = false
	for i in (4 if _take.is_empty() else 2): # without letting time pass
		RenderingServer.force_draw(false)
	var im := get_viewport().get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	_take.append(im)
	_notes.append("%d:%s%s" % [_n, h.anim.current_animation, "*" if h.action != "" else ""])
	get_viewport().disable_3d = true
	c.current = true


func _dir(v: Vector2) -> void:
	for a in [["s_left", -v.x], ["s_right", v.x], ["s_up", v.y], ["s_down", -v.y]]:
		if a[1] > 0.0:
			Input.action_press(a[0], a[1])
		else:
			Input.action_release(a[0])


func _tap(a: String) -> void:
	Input.action_press(a)
	await _frames(2)
	Input.action_release(a)


func _one(w: String, what: String) -> void:
	_dir(Vector2.ZERO)
	h.hp = h.max_hp
	h.position = _at
	await _frames(30)
	lv.snap_camera()
	_take.clear()
	_notes.clear()
	_n = 0
	var ahead := Vector2(1, 0)
	if what in ["stop", "turn", "runjump", "double", "rundodge", "runlight"]:
		_dir(ahead)
		await _frames(24)
	_on = true
	match what:
		"stand":
			await _frames(48)
		"run":
			_dir(ahead)
			await _frames(48)
		"stop":
			_dir(Vector2.ZERO)
			await _frames(36)
		"turn":
			_dir(-ahead)
			await _frames(36)
		"jump", "runjump":
			await _tap("s_jump")
			await _frames(46)
		"double":
			await _tap("s_jump")
			await _frames(9)
			await _tap("s_jump")
			await _frames(50)
		"dodge", "rundodge":
			await _tap("s_dodge")
			await _frames(34)
		"light", "runlight":
			for i in 4:
				await _tap("s_attack")
				await _frames(12)
			await _frames(34)
		"dodgelight":
			_dir(ahead)
			await _tap("s_dodge")
			await _frames(7)
			await _tap("s_attack")
			await _frames(44)
		"heavy":
			await _tap("s_heavy")
			await _frames(58)
		"air":
			await _tap("s_jump")
			await _frames(9)
			await _tap("s_attack")
			await _frames(44)
		"hit":
			h.take_hit(4.0, h.position + Vector3(2, 0, 0))
			await _frames(36)
		"crouch":
			await _tap("s_crouch")
			await _frames(12)
			_dir(ahead)
			await _frames(30)
			await _tap("s_crouch")
			await _frames(12)
		"swap":
			_dir(ahead)
			await _tap("s_next")
			await _frames(30)
			h.equip(w)
	_on = false
	_dir(Vector2.ZERO)
	var rows := ceili(_take.size() / float(ACROSS))
	var sheet := Image.create(TILE * ACROSS, TILE * rows, false, Image.FORMAT_RGB8)
	for i in _take.size():
		sheet.blit_rect(_take[i], Rect2i(0, 0, TILE, TILE), Vector2i(i % ACROSS, i / ACROSS) * TILE)
	sheet.save_jpg("res://shots/reel/%s_%s.jpg" % [w, what], 0.88)
	print("reel ", w, " ", what, "  ", " ".join(_notes))
