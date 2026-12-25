extends Node
## Saves review screenshots of the dark slice to shots/slice/.

var main: Node
var out := ""


func _ready() -> void:
	main = get_parent()
	out = ProjectSettings.globalize_path("res://").path_join("shots/slice")
	DirAccess.make_dir_recursive_absolute(out)
	get_window().size = Vector2i(1600, 900)
	Engine.max_physics_steps_per_frame = 200 # llvmpipe is slow: let game time keep up with real time
	main.show_title()
	await _wait(1.5)
	await _shot("01_title")
	await main._begin()
	var lv: SliceLevel = main.level
	var h := lv.hero
	await _wait(2.5)
	await _shot("02_start")
	h.position = Vector3(0, 0, 18)
	await _wait(2.6)
	await _shot("03_arena_wakes")
	h.hp = 9999
	h.max_hp = 9999
	for i in 6:
		h.start_attack()
		await _wait(0.25)
	await _shot("04_combat")
	lv.hero.bhakti = 100
	h.bhakti_wave()
	await _wait(0.2)
	await _shot("05_bhakti_wave")
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead:
			d.take_hit(999, h.global_position)
	await _wait(0.5)
	h.position = lv.ground(lv.plan.lamp("shrine").at) + Vector3(0, 0, 3)
	await _wait(1.0)
	lv.stage = "shrine"
	lv.light_shrine()
	await _wait(1.5)
	await _shot("06_shrine")
	h.position = Vector3(1, 0, 94)
	await _wait(1.5)
	await _shot("07_ward")
	lv.break_ward()
	await _wait(1.5)
	h.position = Vector3(-3, 0, 113)
	await _wait(3.5)
	await _shot("08_boss")
	lv.boss.begin("slam")
	await _wait(0.8)
	await _shot("09_boss_slam")
	get_tree().quit()


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out.path_join(n + ".png"))
	print("shot ", n, " time_scale=", Engine.time_scale, " hero=", main.level.hero.global_position)
