extends Node3D
## Pictures of one or more people: -- who=angada,hanuman clip=Idle t=0.4 yaw=25 pose=carry out=x.png close
func _ready():
	var a := {}
	for s in OS.get_cmdline_user_args():
		var kv = s.split("=")
		a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	get_window().size = Vector2i(1200, 800)
	var env := WorldEnvironment.new(); var e := Environment.new()
	e.background_mode = Environment.BG_COLOR; e.background_color = Color("33506b")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("8fa9c9"); e.ambient_light_energy = .7
	var sky := Sky.new(); sky.sky_material = ProceduralSkyMaterial.new(); e.sky = sky; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e; add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-28, 40, 0); sun.light_color = Color("ffc98a"); sun.light_energy = 2.2; sun.shadow_enabled = true; add_child(sun)
	var who: PackedStringArray = a.get("who", "angada").split(",")
	var i := 0
	for w in who:
		var f := Figure.new(); add_child(f); f.make(w, i + 1)
		f.position.x = (i - (who.size() - 1) * .5) * (0.75 if a.has('close') else 1.7)
		f.facing = deg_to_rad(float(a.get("yaw", "20"))); f.rotation.y = f.facing
		f.anim.play(a.get("clip", "Idle")); f.anim.seek(float(a.get("t", "0.4")), true); f.anim.pause()
		if a.has("pose"):
			for p in a.pose.split(","): f.pose.want(p)
			f.pose.snap()
		if w == "angada" or w == "hanuman": f.hold(Props.gada(), "R", Transform3D(Basis.from_euler(Vector3(0,0,0)), Vector3(0,.09,0)))
		if w == "rama": f.hold(Props.bow(), "L", Transform3D(Basis(), Vector3(0,.09,0)))
		i += 1
	var cam := Camera3D.new(); add_child(cam); cam.fov = 30
	var close := a.has("close")
	var wide := maxf(1.0, who.size() * .62)
	cam.position = Vector3(0, 1.75 if close else 1.35, 2.0 if close else 4.6 * wide); cam.look_at(Vector3(0, 1.72 if close else 1.05, 0))
	for k in 12: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(a.get("out", "/tmp/s.png"))
	get_tree().quit()
