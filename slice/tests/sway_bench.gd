extends SceneTree
## What the cheap cloth costs: godot --headless -s res://slice/tests/sway_bench.gd
func _initialize() -> void:
	var f := PolyAngada.figure("rama_empty", "Jog_Fwd", ["grip", "grip"])
	root.add_child(f)
	var sk: Skeleton3D = SliceActor._find(f, "Skeleton3D")
	await process_frame
	var m := PolySway.give(sk)
	await process_frame
	m._was = Vector3.INF
	var t := Time.get_ticks_usec()
	for i in 2000:
		f.position.z += 0.05
		m._process_modification_with_delta(0.0167)
	print("cloth on springs: %.3f ms a figure, front %.2f back %.2f" % [(Time.get_ticks_usec() - t) / 2000000.0, m._front.x, m._back.x])
	quit()
