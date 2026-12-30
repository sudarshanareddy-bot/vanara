extends Node3D
## Films rakshasas on a plain floor, each with his weapon: one row of pictures per movement.
##   godot --rendering-driver vulkan --fixed-fps 24 res://slice/tests/brood_film.tscn -- who=r_warrior,r_scout do=Idle:3,Walk,Notice,Boss_Cleave out=/tmp/f [size=320x300] [fps=8] [turn=40] [far=1] [high=1.0] [eye=0.2] [old]
## do: names of clips, "Walk:2" lasts two seconds. "old": as they moved before slice/anim/manners.gd.
## clips=/tmp/x.res: with the movements of another version. raw: without slice/clear.gd. on=DEF-hand.R: the camera stays on that bone.
## Then: tools/sheet.sh /tmp/f 10      (one sheet, ten pictures across; every movement begins a new line)

const ARMS := {"r_warrior": ["khadga", ""], "r_scout": ["spear", ""], "r_brute": ["club", ""], "r_archer": ["", "bow"], "r_sorcerer": ["staff", ""], "r_vikata": ["parashu", ""],
	"r_vikarala": ["club", ""], "r_asura": ["club", ""], "r_guardian": ["khadga", ""], "r_indrajit": ["khadga", "bow"], "r_vajra": ["khadga", ""], "r_narantaka": ["spear", ""],
	"r_mahaparshva": ["parashu", ""], "r_shuka": ["staff", ""], "r_ten": ["khadga", ""], "r_general": ["parashu", ""], "r_shield": ["khadga", "shield"], "r_stalker": ["khadga", ""]}
const GOES := {"Side_L": Vector3(1, 0, 0), "Side_R": Vector3(-1, 0, 0), "Back_Off": Vector3(0, 0, -1)}


func _ready() -> void:
	var o := {"who": "r_warrior", "do": "Idle,Own_Ready,Walk,Jog_Fwd", "out": "/tmp/f", "size": "320x300", "fps": "8", "turn": "40", "far": "1", "gap": "2.2", "high": "1.0", "eye": "0.2", "across": "10"}
	for a in OS.get_cmdline_user_args():
		o[a.get_slice("=", 0)] = a.get_slice("=", 1) if "=" in a else "1"
	PolyGame.on = true
	get_window().mode = Window.MODE_WINDOWED
	get_window().size = Vector2i(int(o.size.get_slice("x", 0)), int(o.size.get_slice("x", 1)))
	SliceStage.floor_and_sun(self)
	var cam := Camera3D.new()
	cam.fov = 26.0
	add_child(cam)
	DirAccess.make_dir_recursive_absolute(o.out)
	for f in DirAccess.get_files_at(o.out):
		if f.ends_with(".png"):
			DirAccess.remove_absolute(o.out + "/" + f)
	var them: Array[SliceActor] = []
	for w in o.who.split(","):
		var a := SliceActor.new()
		add_child(a)
		PolyDemon.build(a, {"poly": SliceManners.body_of(w) if w != "kumbhakarna" and w != "ravana" else w + "_empty", "ways": w, "tall": PolyDemon.MAN})
		var arms: Array = ARMS.get(w, ["", ""])
		for i in 2:
			if arms[i] != "":
				PolyDemon.give(a.skel, arms[i], ["R", "L"][i])
		if o.has("torch"): # something in the left hand, as the lookout has
			PolyDemon.give(a.skel, "gada", "L")
		if o.has("old"):
			PolyStance.take(a.skel, "brute" if arms[0] == "club" else "lord", a.anim)
		if o.has("clips"):
			var other: AnimationLibrary = ResourceLoader.load(o.clips, "", ResourceLoader.CACHE_MODE_IGNORE)
			var lib := AnimationLibrary.new() # its own: the game's libraries are shared
			for n in a.anim.get_animation_library("").get_animation_list():
				lib.add_animation(n, other.get_animation(n) if other.has_animation(n) else a.anim.get_animation(n))
			a.anim.remove_animation_library("")
			a.anim.add_animation_library("", lib)
		them.append(a)
	SliceClear.off = o.has("raw")
	var shot := 0
	var step := maxi(1, roundi(24.0 / float(o.fps)))
	for piece in o.do.split(","):
		var clip: String = piece.get_slice(":", 0)
		if not them[0].anim.has_animation(clip):
			print("NO ", clip)
			continue
		var an := them[0].anim.get_animation(clip)
		var secs := float(piece.get_slice(":", 1)) if ":" in piece else (minf(an.length, 3.0) if an.loop_mode == Animation.LOOP_NONE else float(o.across) / 24.0 * step)
		for i in them.size():
			var a := them[i]
			a.position = Vector3((i - (them.size() - 1) * 0.5) * float(o.gap), 0, 0)
			a.facing = deg_to_rad(float(o.turn))
			a.rotation.y = a.facing
			a.anim.play(clip, 0.0)
			a.anim.seek(0.0, true)
		var from := shot
		for n in ceili(secs * 24.0):
			var mid := Vector3.ZERO
			for a in them:
				var b := a.anim.get_animation(clip) if a.anim.has_animation(clip) else null
				if b and b.has_meta("pace"):
					a.position += a.global_basis * (GOES.get(clip, Vector3(0, 0, 1)) as Vector3) * float(b.get_meta("pace")) / 24.0
				mid += a.position / them.size()
			mid.y = float(o.high)
			if o.has("on"):
				mid = them[0].skel.global_transform * them[0].skel.get_bone_global_pose(them[0].skel.find_bone(o.on)).origin
			var d: float = (4.4 + (them.size() - 1) * 2.2) * float(o.far)
			cam.look_at_from_position(mid + Vector3(0.0, float(o.eye), 1.0).normalized() * d, mid)
			RenderingServer.render_loop_enabled = n % step == 0 # only the pictures that are kept are drawn (needs --fixed-fps)
			await get_tree().process_frame
			if n % step == 0:
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/%04d.png" % [o.out, shot])
				shot += 1
		var blank := get_viewport().get_texture().get_image()
		blank.fill(Color(0.1, 0.1, 0.1))
		print(clip, ": ", from, " to ", shot - 1, "  hit ", an.get_meta("hit", "-"), " length ", snappedf(an.length, 0.01))
		while shot % int(o.across) != 0:
			blank.save_png("%s/%04d.png" % [o.out, shot])
			shot += 1
	get_tree().quit()
