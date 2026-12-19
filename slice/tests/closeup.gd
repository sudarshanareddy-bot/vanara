extends Node
## Close-up review shots of the hero swing and a rakshasa (shots/slice/cu_*.png).
var main: Node
var out := ""
func _ready() -> void:
	main = get_parent()
	out = ProjectSettings.globalize_path("res://").path_join("shots/slice")
	DirAccess.make_dir_recursive_absolute(out)
	get_window().size = Vector2i(1600, 900)
	main._begin()
	var lv: SliceLevel = main.level
	main.hud.visible = false
	lv.cam_dist = 5.5
	var h := lv.hero
	h.position = Vector3(0, 0, 5)
	h.facing = 0.0
	await _wait(1.0)
	await _shot("cu_idle")
	var sp := lv._spawn("grunt", Vector3(0, 0, 7.5), "x")
	var spy := lv._spawn("spy", Vector3(2.0, 0, 6.5), "x")
	sp.set_process(false)
	await _wait(1.5)
	sp.state = "recover"
	spy.state = "recover"
	await _shot("cu_enemies")
	for ph in [0.2, 0.45, 0.7]:
		h.input_enabled = false
		h.combo_i = 0
		h.mod.attack("sweep_r", 0.3, 0.55)
		h.atk_t = ph * 0.46
		h.mod.phase = ph
		await _wait(0.05)
		await _shot("cu_swing_%d" % int(ph * 100))
	get_tree().quit()
func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout
func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(n + ".png"))
	print("shot ", n)
