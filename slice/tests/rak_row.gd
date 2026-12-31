extends Node3D
## The rakshasas in flat planes, side by side in evening light, with the weapons they carry.
##   godot --rendering-driver vulkan res://slice/tests/rak_row.tscn -- who=r_warrior,r_scout [clip=Idle] [at=0.4] [turn=20] [dist=7] [high=1.0] [size=1.0] out=/tmp/x.png
## sway=1.2: cloth and tail swing, and the picture is taken after so many seconds.
## Names are files of slice/poly/cast; name:weapon,name:weapon+left gives them something to hold.


var _wide := 0


func _ready() -> void:
	var o := {"who": "", "out": "/tmp/row.png", "clip": "Idle", "at": "0.4", "turn": "0", "dist": "7", "high": "1.0", "gap": "1.6", "fov": "32"}
	for a in OS.get_cmdline_user_args():
		o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	_wide = int(o.get("wide", "0"))
	var list: PackedStringArray = o.who.split(",")
	for i in list.size():
		var who := list[i].get_slice("*", 0).get_slice(":", 0)
		var f := PolyAngada.figure(who, "Idle", {"hanuman": ["flat", "grip"], "sita": ["open", "grip"], "tara": ["open", "open"], "jambavan": ["open", "grip"], "bear": ["open", "grip"], "soldier": ["open", "grip"], "scout": ["open", "grip"], "sugriva": ["open", "grip"], "vali": ["open", "grip"], "sushena": ["open", "grip"], "chapala": ["open", "grip"], "rama": ["grip", "grip"]}.get(who.get_slice("_", 0), ["grip", "grip"]) if o.has("stand") else ["grip", "grip"])
		add_child(f)
		var sk: Skeleton3D = SliceActor._find(f, "Skeleton3D")
		var k := 0
		for w in (list[i].get_slice("*", 0).get_slice(":", 1).split("+") if ":" in list[i] else PackedStringArray()):
			if w != "":
				var arm: Node3D = PolyArms.make(w)
				SliceRakshasa.hold(sk, arm, "R" if k == 0 else "L", 1.0, w in ["bow", "kodanda", "shield", "targe"])
			k += 1
		var tall := float(list[i].get_slice("*", 1)) if "*" in list[i] else 0.0 # name:weapon*metres
		if tall > 0.0:
			f.scale = Vector3.ONE * tall / PolyDemon.MAN
		f.position.x = float(o.xs.split(",")[i]) if o.has("xs") else (i - (list.size() - 1) * 0.5) * float(o.gap)
		var turns: PackedStringArray = o.turn.split(",") # one for all, or one each
		f.rotation.y = deg_to_rad(float(turns[mini(i, turns.size() - 1)]))
		f.position.z = -absf(i - (list.size() - 1) * 0.5) * float(o.get("back", "0")) # an arc
		var ap := f.get_meta("anim") as AnimationPlayer
		var clips: PackedStringArray = o.clip.split(",") # one for all, or one each; name:time
		var c := clips[mini(i, clips.size() - 1)]
		ap.play(c.get_slice(":", 0))
		ap.seek(float(c.get_slice(":", 1)) if ":" in c else float(o.at), true)
		if o.has("sway"): # clothes and tail swing as they do in the game
			PolySway.give(sk)
		if o.has("stand"): # in his own bearing
			PolyStance.take(sk, o.stand if o.stand != "1" else who.trim_suffix("_empty").trim_suffix("_bare"))
	var ground := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 60.0
	disc.bottom_radius = 60.0
	disc.height = 0.1
	ground.mesh = disc
	ground.position.y = -0.05
	ground.material_override = SliceArsenal._mat(Color(0.42, 0.40, 0.30), 0.95, 0.0)
	add_child(ground)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.62, 0.75, 0)
	sun.light_color = Color(1.0, 0.89, 0.72)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 30.0
	add_child(sun)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.36, 0.44, 0.47)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.72, 0.78, 0.92)
	e.ambient_light_energy = 0.5
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 1.4
	e.ssao_enabled = true
	we.environment = e
	add_child(we)
	if o.has("dusk"): # red evening behind them, a warm key and a cold rim, as in the paintings
		var sky := ProceduralSkyMaterial.new()
		sky.sky_top_color = Color(0.05, 0.04, 0.13)
		sky.sky_horizon_color = Color(0.34, 0.12, 0.13)
		sky.sky_curve = 0.22
		sky.ground_horizon_color = Color(0.30, 0.10, 0.09)
		sky.ground_bottom_color = Color(0.06, 0.04, 0.06)
		sky.sun_angle_max = 0.0
		e.sky = Sky.new()
		e.sky.sky_material = sky
		e.background_mode = Environment.BG_SKY
		e.ambient_light_color = Color(0.55, 0.52, 0.85)
		e.ambient_light_energy = 0.45
		e.fog_enabled = true
		e.fog_light_color = Color(0.36, 0.13, 0.12)
		e.fog_density = 0.03
		e.fog_sky_affect = 0.0
		e.glow_enabled = true
		e.glow_intensity = 0.3
		(ground.material_override as StandardMaterial3D).albedo_color = Color(0.20, 0.13, 0.12)
		sun.light_color = Color(1.0, 0.80, 0.56)
		sun.light_energy = 1.9
		var rim := DirectionalLight3D.new()
		rim.rotation = Vector3(-0.35, PI - 0.7, 0)
		rim.light_color = Color(0.50, 0.42, 1.0)
		rim.light_energy = 1.5
		add_child(rim)
	if o.has("dawn"): # a clear morning over the hills, for the good ones
		var sky := ProceduralSkyMaterial.new()
		sky.sky_top_color = Color(0.16, 0.36, 0.58)
		sky.sky_horizon_color = Color(0.78, 0.62, 0.42)
		sky.sky_curve = 0.16
		sky.ground_horizon_color = Color(0.80, 0.66, 0.42)
		sky.ground_bottom_color = Color(0.20, 0.28, 0.16)
		sky.sun_angle_max = 0.0
		e.sky = Sky.new()
		e.sky.sky_material = sky
		e.background_mode = Environment.BG_SKY
		e.ambient_light_color = Color(0.78, 0.84, 1.0)
		e.ambient_light_energy = 0.62
		e.fog_enabled = true
		e.fog_light_color = Color(0.86, 0.72, 0.48)
		e.fog_density = 0.004
		e.fog_sky_affect = 0.0
		(ground.material_override as StandardMaterial3D).albedo_color = Color(0.25, 0.34, 0.15)
		sun.rotation = Vector3(-0.50, 0.62, 0)
		sun.light_energy = 1.6
		var back := DirectionalLight3D.new()
		back.rotation = Vector3(-0.30, PI - 0.7, 0)
		back.light_color = Color(1.0, 0.80, 0.50)
		back.light_energy = 0.9
		add_child(back)
	var cam := Camera3D.new()
	cam.fov = float(o.fov)
	add_child(cam)
	cam.look_at_from_position(Vector3(0, float(o.high) + float(o.get("rise", "0.35")), float(o.dist)), Vector3(0, float(o.high), 0))
	if o.has("near"): # close to one bone of the first: near=DEF-hand.R from=degrees
		await _near(cam, o.near, float(o.get("from", "0")), float(o.get("up", "0.25")), float(o.dist))
	if o.has("sway"):
		await get_tree().create_timer(float(o.sway)).timeout
	await _save(o.out)
	if o.has("faces"): # and the face from the front and from the side: faces=a.png,b.png
		cam.fov = 20.0
		for k in 2:
			for c in get_children():
				if c is Node3D and c.has_meta("anim"):
					c.visible = c == get_child(0)
			await _near(cam, "DEF-head", 90.0 * k, 0.03, 1.45)
			await _save(o.faces.get_slice(",", k))
	get_tree().quit()


func _save(to: String) -> void:
	for k in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image() # wide=1100: a small picture is enough to judge by
	if _wide > 0 and im.get_width() > _wide:
		im.resize(_wide, im.get_height() * _wide / im.get_width(), Image.INTERPOLATE_LANCZOS)
	im.save_png(to)


func _near(cam: Camera3D, bone: String, from: float, up: float, dist: float) -> void:
	var bones: Skeleton3D = SliceActor._find(get_child(0), "Skeleton3D")
	var at := BoneAttachment3D.new() # follows the bearing too
	at.bone_name = bone
	bones.add_child(at)
	for k in 3:
		await get_tree().process_frame
	var spot := at.global_position
	var turned := Basis()
	if bone == "DEF-head":
		turned = at.global_basis.orthonormalized() * bones.get_bone_global_rest(bones.find_bone(bone)).basis.orthonormalized().inverse()
		spot += turned.y * 0.11 + turned.z * 0.075
	from = deg_to_rad(from)
	cam.look_at_from_position(spot + turned * Vector3(sin(from), up, cos(from)) * dist, spot, turned.y)
