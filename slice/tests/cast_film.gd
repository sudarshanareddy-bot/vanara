extends Node3D
## Films people side by side on a plain floor: standing, listening, talking, walking, running, fighting.
##   godot --rendering-driver vulkan --fixed-fps 24 res://slice/tests/cast_film.tscn -- who=hanuman,jambavan do=stand,walk secs=4 out=/tmp/f [size=480x270] [every=6] [turn=25] [far=1] [old]
## do: stand, talk, loud, ask, hear, walk, run, ready, fight, hurt, call, or the name of any clip. "old": as everybody moved before slice/anim/manners.gd.
## Prints one line per part: which pictures belong to it.

const PACE := {"walk": 1.5, "run": 6.0}


func _ready() -> void:
	var o := {"who": "hanuman,jambavan", "do": "stand,talk,walk,run,ready,fight", "secs": "4", "out": "/tmp/f", "size": "480x270", "every": "6", "turn": "25", "far": "1", "gap": "1.9", "high": "1.0"}
	for a in OS.get_cmdline_user_args():
		o[a.get_slice("=", 0)] = a.get_slice("=", 1) if "=" in a else "1"
	PolyGame.on = true
	get_window().mode = Window.MODE_WINDOWED
	get_window().size = Vector2i(int(o.size.get_slice("x", 0)), int(o.size.get_slice("x", 1)))
	_place()
	var cam := Camera3D.new()
	cam.fov = 28.0
	add_child(cam)
	DirAccess.make_dir_recursive_absolute(o.out)
	if o.has("still"): # one picture of any bodies, all of one height: still high=1.62 far=0.3 for the faces
		var names: PackedStringArray = o.who.split(",")
		for i in names.size():
			var f := PolyAngada.figure(names[i], "Idle")
			add_child(f)
			f.position.x = (i - (names.size() - 1) * 0.5) * float(o.gap)
			f.rotation.y = deg_to_rad(float(o.turn))
			(f.get_meta("anim") as AnimationPlayer).seek(0.4, true)
		var mid := Vector3(0, float(o.high), 0)
		cam.look_at_from_position(mid + Vector3(0, 0.1, 1).normalized() * float(o.far) * 10.0, mid)
		for i in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(o.out + "/0000.png")
		return get_tree().quit()
	var them: Array[SliceVanara] = []
	var list: PackedStringArray = o.who.split(",")
	for w in list:
		var f := SliceVanara.new()
		f.set_meta("who", w)
		add_child(f)
		f.setup(w if SliceVanara.LOOKS.has(w) else "runner")
		f.near(true)
		them.append(f)
		if o.has("bow"): # "bow": the brothers with the royal bow in the left hand, for the clips that hold it (Arms_Idle, Guard, Bow_Touch)
			SliceRakshasa.hold(f.skel, PolyArms.make("bow_royal"), "L", 1.0, true)
		var arms: Dictionary = SliceAlly.KINDS.get(w, {})
		if arms.get("holds", "") != "" or w == "jambavan":
			f.set_meta("arm", {"hanuman": "gada", "jambavan": "sapling", "chapala": "spear", "laghu": "sling"}.get(w, ""))
	var n := 0
	var shot := 0
	seed(5)
	for piece in o.do.split(","): # "walk:3" lasts three seconds
		var part: String = piece.get_slice(":", 0)
		var secs := float(piece.get_slice(":", 1)) if ":" in piece else float(o.secs)
		var from := shot
		var pace: float = PACE.get(part, 0.0)
		for i in them.size():
			var f := them[i]
			f.stop_action()
			f.position = Vector3((i - (them.size() - 1) * 0.5) * float(o.gap), 0, 0)
			f.rotation.y = deg_to_rad(float(o.turn)) if pace == 0.0 else deg_to_rad(float(o.get("way", "75")))
			f.eyes.speaks = part == "talk"
			_hold(f, part in ["ready", "fight", "run"])
		var t := 0.0
		var next := {}
		while t < secs - 0.001:
			var dt := 1.0 / 24.0
			for f in them:
				_play(f, part, t, pace, next)
				if pace > 0.0:
					f.position += Vector3(sin(f.rotation.y), 0, cos(f.rotation.y)) * pace * dt
			var mid := Vector3.ZERO
			for f in them:
				mid += f.position / them.size()
			mid.y = float(o.high)
			var d: float = (4.0 + them.size() * 1.35) * float(o.far)
			cam.look_at_from_position(mid + Vector3(0.0, float(o.get("eye", "0.25")), 1.0).normalized() * d, mid)
			await get_tree().process_frame
			if n % int(o.every) == 0:
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/%04d.png" % [o.out, shot])
				shot += 1
			n += 1
			t += dt
		print("PART ", part, " pictures ", from, " to ", shot - 1)
	get_tree().quit()


func _play(f: SliceVanara, part: String, t: float, pace: float, next: Dictionary) -> void:
	var who: String = f.get_meta("who")
	var k: Dictionary = SliceAlly.KINDS.get(who, {})
	match part:
		"stand":
			f._now_and_then = minf(f._now_and_then, 1.0) # no waiting for it here
			f.play_clip("Idle", 0.3)
		"talk", "loud", "ask":
			if SliceFace.of(f.skel) and not SliceFace.of(f.skel).speaking():
				SliceFace.of(f.skel).say("My lord Rama has sent me over the sea. Be brave, mother. He is coming for you!")
			if f.manner == "":
				f.play_clip("Idle_Talking", 0.35)
			else:
				if f.action == "":
					f.gesture("Talk", {"loud": "Loud", "ask": "Ask"}.get(part, ""))
				f.play_clip("Idle", 0.35)
		"hear":
			if f.action == "":
				f.gesture("Hear")
			f.play_clip("Idle", 0.35)
		"walk": f.play_clip("Walk", 0.2, pace / 1.6)
		"run": f.play_clip(k.get("run", "Jog_Fwd"), 0.2, pace / 4.3)
		"ready": f.play_clip(k.get("ready", "Sword_Idle"), 0.2)
		"hurt":
			if t >= next.get(f, 0.0):
				next[f] = t + 1.6
				f.play_action("Hit_Chest", 1.4, 0.06)
			f.play_clip("Idle", 0.3)
		"fight":
			var blows: Array = k.get("blows", ["g1", "g2", "g4"])
			if t >= next.get(f, 0.0):
				var i: int = f.get_meta("blow", 0)
				f.set_meta("blow", i + 1)
				var b: Dictionary = SliceManners.blow(who, blows[i % blows.size()])
				if b.is_empty():
					b = SliceMoves.M[blows[i % blows.size()]]
				var sp: float = b.snap * 0.8
				f.play_action(b.clip, sp, 0.1)
				f.anim.seek(b.from, true)
				f.action_left = (b.to - b.from) / sp
				next[f] = t + f.action_left + 0.35
			f.play_clip(k.get("ready", "Sword_Idle"), 0.2)
		_:
			if t >= next.get(f, 0.0):
				next[f] = 99.0 if f.anim.has_animation(part) else t
				f.play_action(part, 1.0, 0.3)
			f.play_clip("Idle", 0.3)


func _hold(f: SliceVanara, yes: bool) -> void:
	var kind: String = f.get_meta("arm", "")
	if kind == "":
		return
	if f.manner == "jambavan": # has it always
		f.armed = yes
		return
	if not f.has_meta("weapon"):
		var w := PolyArms.make(kind)
		SliceRakshasa.hold(f.skel, w, "R", 1.0)
		f.set_meta("weapon", w)
	(f.get_meta("weapon") as Node3D).visible = yes or kind == "sapling"
	f.armed = yes


func _place() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(120, 120)
	ground.mesh = plane
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type spatial;\nvarying vec3 w;\nvoid vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}\nvoid fragment(){vec2 c=floor(w.xz*2.0);ALBEDO=mix(vec3(0.42,0.36,0.27),vec3(0.36,0.31,0.23),mod(c.x+c.y,2.0));ROUGHNESS=0.95;}"
	ground.material_override = m
	add_child(ground)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.75, 0.6, 0)
	sun.light_color = Color(1.0, 0.91, 0.76)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 25.0
	add_child(sun)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.42, 0.52, 0.50)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.74, 0.80, 0.90)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 1.3
	we.environment = e
	add_child(we)
