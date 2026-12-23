extends "res://slice/tests/fight_shots.gd"
## Pictures of every screen, sign and hint, as the player sees them.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-ui scene=title,settings,moves,play,fight,sneak,shrine [quick] [size=1600x900]
## Saved in shots/moves/<scene>/. "quick" thins the jungle far away.


## "clean": the land alone, saved in shots/bg/. "over": draw no land at all, but
## lay that picture behind the signs, which takes seconds instead of minutes.
var over: TextureRect


func _ready() -> void:
	step = 1000
	DirAccess.make_dir_recursive_absolute("res://shots/bg")
	if "over" in OS.get_cmdline_user_args():
		get_viewport().disable_3d = true
		var back := CanvasLayer.new()
		back.layer = -10
		over = TextureRect.new()
		over.set_anchors_preset(Control.PRESET_FULL_RECT)
		back.add_child(over)
		add_child(back)
	super()


func _snap(what: String) -> void:
	var clean := "clean" in OS.get_cmdline_user_args()
	var file := "res://shots/bg/%s_%s.png" % [folder, what]
	if clean:
		for c in get_parent().get_children():
			if c is CanvasLayer:
				c.hide()
	if over and FileAccess.file_exists(file):
		over.texture = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(file)))
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if clean:
		get_viewport().get_texture().get_image().save_png(file)
		print("clean ", file)
		return
	var im := get_viewport().get_texture().get_image()
	im.save_png("res://shots/moves/%s/%s.png" % [folder, what])
	print("snap ", folder, "/", what)


func _still(secs: float) -> void:
	for i in int(secs * 24.0):
		await get_tree().process_frame


func _title() -> void:
	get_parent().show_title()
	await _still(1.5)
	await _snap("title")


func _settings() -> void:
	get_parent().show_options(get_parent().show_title)
	await _still(0.5)
	await _snap("settings")


func _moves() -> void:
	get_parent().show_controls()
	await _still(0.5)
	await _snap("moves")


func _play() -> void:
	await _spot()
	await _wait(1.0)
	await _snap("play")


func _fight() -> void:
	await _spot()
	h.hp = 62.0
	_foe(Vector3(2.2, 0, 5.2))
	_foe(Vector3(0.6, 0, 5.8))
	await _press("s_attack", 2)
	await _wait(0.3)
	await _snap("fight")


func _shrine() -> void:
	await _spot(SliceLevel.SHRINE + Vector3(-2, 0, -2))
	await _wait(0.6)
	await _snap("shrine")


func _sneak() -> void:
	_clear()
	lv.trail.clear()
	h.mover._go("ground")
	h.mover.floor_kind = "land"
	await _at(Vector3(-3.0, 0, 2.4))
	h.crouching = true
	var d := lv._spawn("grunt", Vector3(1.5, 0, 7.5), "film", false)
	d.looks = [PI + 0.8]
	d.stand_guard()
	await _wait(0.8)
	await _snap("sneak")
