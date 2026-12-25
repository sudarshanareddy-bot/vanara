extends Node
## Close-up review shots of the hero combo and the rakshasas (shots/slice/cu_*.png).
var main: Node
var out := ""
func _ready() -> void:
	main = get_parent()
	out = ProjectSettings.globalize_path("res://").path_join("shots/slice")
	DirAccess.make_dir_recursive_absolute(out)
	get_window().size = Vector2i(1600, 900)
	await main._begin()
	var lv: SliceLevel = main.level
	main.hud.visible = false
	lv.cam_dist = 6.0
	var h := lv.hero
	h.position = Vector3(0, 0, 27)
	h.facing = 0.0
	h.input_enabled = false
	lv.stage = "x"
	await _wait(1.0)
	print("hero anim: ", h.anim.current_animation, " action=", h.action)
	await _shot("cu_idle")
	for i in 3:
		h.combo_i = i
		h._begin_swing()
		h.facing = 0.0
		h.aim = Vector3.FORWARD
		await _wait(h.atk_hit * 0.5)
		await _shot("cu_swing%d_wind" % i)
		await _wait(h.atk_hit * 0.5)
		await _shot("cu_swing%d_hit" % i)
		h.combo_i = -1
		h.stop_action()
		await _wait(0.3)
	var g := lv._spawn("grunt", Vector3(1.5, 0, 29.5), "x")
	var sp := lv._spawn("spy", Vector3(-1.5, 0, 29.5), "x")
	await _wait(1.5)
	g.state = "recover"
	sp.state = "recover"
	await _shot("cu_enemies")
	g._attack_clip("Zombie_Scratch")
	sp._attack_clip("Spell_Simple_Shoot")
	await _wait(0.4)
	await _shot("cu_enemy_attack")
	g.take_hit(999, h.global_position)
	await _wait(0.9)
	await _shot("cu_enemy_death")
	var b := lv._spawn("brute", Vector3(0, 0, 31), "x")
	await _wait(1.6)
	b.set_process(false)
	lv.demons.erase(b)
	b.position = h.position + Vector3(2.0, 0, 3.0)
	b.state = "recover"
	b.play_clip("idle")
	var s2 := lv._spawn("grunt", Vector3(0, 0, 31), "x")
	await _wait(1.2)
	lv.demons.erase(s2)
	s2.position = h.position + Vector3(-1.5, 0, 2.0)
	print("boss vis=", b.visible, " y=", b.model.position, " anim=", b.anim.current_animation, " grunt anim=", s2.anim.current_animation)
	await _wait(0.3)
	await _shot("cu_boss")
	get_tree().quit()
func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout
func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(n + ".png"))
	print("shot ", n)
