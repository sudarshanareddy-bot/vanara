extends Node
## Films how levels begin and end, several in a row, through the real way the menus take:
##   godot --rendering-driver vulkan --resolution 480x270 --fixed-fps 30 -- --slice-passage levels=a,b,c passage loading --blocky old-world
## Saves shots/passage/<n>_<level>_<in|out>_<frame>.png, three a second, and prints every half
## second where he stands, whether the buttons are his, and how dark the picture is.
## "ends=0" films only the beginnings. A level ends here by its last goal being called done.

static var at := -1 ## which of the levels is being played
static var ids: Array = []
var main: Node
var lv: SliceLevel
var _f := 0
var _phase := "wait"
var _t := 0.0
var _ends := true
var _saw_end := false


func _ready() -> void:
	main = get_parent()
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("levels=") and ids.is_empty():
			ids = Array(a.substr(7).split(","))
		if a == "ends=0":
			_ends = false
	DirAccess.make_dir_recursive_absolute("res://shots/passage")
	get_tree().root.disable_3d = true
	if at < 0:
		at = 0
		await get_tree().create_timer(0.5).timeout
		print("PASSAGE menu -> ", ids[0])
		main.begin_from("start", ids[0])


func _process(dt: float) -> void:
	lv = main.level
	if lv == null or at < 0:
		return
	_f += 1
	_t += dt
	var want := false
	match _phase:
		"wait": # loading; a few pictures of that too
			want = _f % 30 == 0
			if lv.mode == "play" and lv.plan.id == ids[at]:
				_phase = "in"
				_t = 0.0
				lv.finished.connect(func(_s): _saw_end = true)
		"in":
			want = _f % 10 == 0
			if _t > 6.0:
				if not _ends:
					_next()
				else:
					_phase = "out"
					_t = 0.0
					lv._level_done()
		"out":
			want = _f % (90 if lv.in_scene() else 10) == 0 # a closing scene is not what this film is about
			if _saw_end and _phase == "out":
				_phase = "page"
				_t = 0.0
			elif _t > 300.0:
				print("PASSAGE FAIL %s never ended" % ids[at])
				_next()
		"page":
			want = _f % 10 == 0
			if _t > 2.0:
				_next()
	if _f % 15 == 0 and _phase in ["in", "out", "page"]:
		var h := lv.hero
		print("PASSAGE %s %s t=%.1f at=(%.1f,%.1f,%.1f) free=%s led=%s dark=%.2f mode=%s menu=%s" % [ids[at], _phase, _t, h.position.x, h.position.y, h.position.z, h.input_enabled, h.led != Vector3.ZERO, main.hud.fade.color.a, lv.mode, main.menu.page])
	if want:
		_shoot("%d_%s_%s_%04d" % [at, ids[at], _phase, _f])


func _next() -> void:
	at += 1
	if at >= ids.size():
		print("PASSAGE DONE")
		get_tree().quit()
		return
	_phase = "gone"
	print("PASSAGE next -> ", ids[at])
	main.begin_from("start", ids[at])


func _shoot(name_: String) -> void:
	get_tree().root.disable_3d = false
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_tree().root.get_texture().get_image().save_png("res://shots/passage/%s.png" % name_)
	get_tree().root.disable_3d = true
