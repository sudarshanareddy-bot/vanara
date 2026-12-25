extends Node
## Checks the note key and films its page: -- --slice-notes [shots] [level=<id>]
## Saves shots/slice/note.jpg

func _ready() -> void:
	var main := get_parent()
	var bad := 0
	await main._begin()
	for i in 20:
		await get_tree().process_frame
	var dir := SliceNotes.folder()
	for f in DirAccess.get_files_at(dir) if DirAccess.dir_exists_absolute(dir) else []:
		DirAccess.remove_absolute(dir.path_join(f))
	await main.notes.begin()
	main.notes._name.text = "Test Player"
	main.notes._verdict = "Broken"
	main.notes._area = "Animation"
	main.notes._words.text = "The bird's wing"
	if "shots" in OS.get_cmdline_user_args():
		for b in main.notes._root.find_children("*", "Button", true, false):
			if b.text in ["Broken", "Animation"]:
				b.button_pressed = true
		main.notes._keep.disabled = false
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/slice/note.jpg")
	bad += 0 if get_tree().paused else 1
	main.notes.keep()
	for i in 5:
		await get_tree().process_frame
	var files := Array(DirAccess.get_files_at(dir)).filter(func(f): return f.ends_with(".json"))
	var note: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(files[0]))) if files.size() == 1 else {}
	print(JSON.stringify(note, "  "))
	bad += 0 if note.get("player") == "Test Player" and note.get("verdict") == "Broken" and note.get("level") == main.level.plan.id else 1
	bad += 0 if not get_tree().paused and not main.notes.open and SliceNotes.player() == "Test Player" else 1
	var zip := ZIPReader.new()
	bad += 0 if zip.open(SliceNotes.pack()) == OK and files[0] in zip.get_files() else 1
	print("NOTES: %s" % ["PASS" if bad == 0 else "FAIL"])
	get_tree().quit(bad)
