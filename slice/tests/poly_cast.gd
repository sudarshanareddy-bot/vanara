extends Node3D
## The people of the story in flat planes, side by side in evening light.
##   godot --rendering-driver vulkan res://slice/tests/poly_cast.tscn -- who=rama,sita [eye=x,y,z] [aim=x,y,z] [turn=20] out=/tmp/x.png

## Who stands where: x, z, turn, size, clip
const ROW := {
	"ravana": [0.15, -3.6, 0.0, 2.15], "hanuman": [-1.45, 0.1, 0.18, 1.08], "angada": [0.0, 0.7, 0.0, 1.0], "sugriva": [1.4, 0.1, -0.18, 1.02],
	"rama": [-3.35, 0.1, 0.30, 0.98], "sita": [-4.35, 0.45, 0.42, 0.90], "lakshmana": [-2.5, -0.9, 0.25, 0.97],
	"kumbhakarna": [0.0, -8.0, 0.0, 1.0], "jambavan": [2.55, -0.5, -0.28, 1.12], "chapala": [3.6, 0.2, -0.40, 0.90]}


## How each one stands: clip, and the moment of it
const STANCE := {"kumbhakarna": ["Idle", 0.4], "ravana": ["Sword_Idle", 0.4], "hanuman": ["Walk_Formal", 0.25], "angada": ["Idle", 0.6], "sugriva": ["Polearm_Idle", 0.9], "rama": ["Idle", 1.1],
	"sita": ["Idle_Talking", 0.2], "lakshmana": ["Walk_Formal", 0.3], "jambavan": ["Idle", 0.2], "chapala": ["Polearm_Idle", 0.5]}


func _ready() -> void:
	var o := {"who": ",".join(ROW.keys()).replace("kumbhakarna,", ""), "out": "/tmp/cast.png", "eye": "-0.35,1.7,9.4", "aim": "-0.35,1.75,-0.6", "fov": "31", "clip": "", "turn": "0"}
	for a in OS.get_cmdline_user_args():
		o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	var v := func(t: String) -> Vector3: return Vector3(float(t.get_slice(",", 0)), float(t.get_slice(",", 1)), float(t.get_slice(",", 2)))
	if o.has("clips"):
		var m := (load(AngadaLook.MODEL) as PackedScene).instantiate()
		print("CLIPS ", AngadaLook.clips(SliceActor._find(m, "Skeleton3D")).get_animation_list())
		get_tree().quit()
		return
	var i := 0
	var list: PackedStringArray = o.who.split(",")
	for w in list if not o.has("friends") else PackedStringArray():
		var f := PolyAngada.figure(w, o.clip if o.clip != "" else STANCE[w][0])
		add_child(f)
		var p: Array = ROW[w]
		f.position = Vector3(p[0], 0, p[1]) if list.size() > 4 else Vector3((i - (list.size() - 1) * 0.5) * 1.5, 0, 0)
		f.rotation.y = (p[2] if list.size() > 4 else 0.0) + deg_to_rad(float(o.turn))
		f.scale = Vector3.ONE * p[3]
		(f.get_meta("anim") as AnimationPlayer).seek(STANCE[w][1] if o.clip == "" else 0.3 + 0.37 * i, true)
		i += 1
	if o.has("friends"): # the game's own companions wearing them
		var x := -1.6
		for k in ["hanuman", "jambavan", "chapala"]:
			var f := SliceVanara.new()
			add_child(f)
			f.setup(k)
			PolySkin.person(f)
			f.play_clip(o.clip if o.clip != "" else "Idle")
			f.position.x = x
			x += 1.6
	var ground := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 60.0
	disc.bottom_radius = 60.0
	disc.height = 0.1
	ground.mesh = disc
	ground.position.y = -0.05
	ground.material_override = SliceArsenal._mat(Color(0.66, 0.50, 0.33), 0.95, 0.0)
	add_child(ground)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.62, 0.75, 0)
	sun.light_color = Color(1.0, 0.89, 0.72)
	sun.light_energy = 1.05
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 30.0
	add_child(sun)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.50, 0.62, 0.70)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.72, 0.78, 0.92)
	e.ambient_light_energy = 0.42
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.fog_enabled = true
	e.fog_light_color = Color(0.72, 0.76, 0.76)
	e.fog_density = 0.004
	e.ssao_enabled = true
	we.environment = e
	add_child(we)
	var cam := Camera3D.new()
	cam.fov = float(o.fov)
	add_child(cam)
	cam.look_at_from_position(v.call(o.eye), v.call(o.aim))
	for k in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(o.out)
	print("saved")
	get_tree().quit()
