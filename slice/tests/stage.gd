class_name SliceStage
extends RefCounted
## A plain chequered floor (half a metre a square) under an even sun, for looking at people.


static func floor_and_sun(n: Node3D) -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(120, 120)
	ground.mesh = plane
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type spatial;\nvarying vec3 w;\nvoid vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}\nvoid fragment(){vec2 c=floor(w.xz*2.0);ALBEDO=mix(vec3(0.42,0.36,0.27),vec3(0.36,0.31,0.23),mod(c.x+c.y,2.0));ROUGHNESS=0.95;}"
	ground.material_override = m
	n.add_child(ground)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.75, 0.6, 0)
	sun.light_color = Color(1.0, 0.91, 0.76)
	sun.light_energy = 1.4
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 25.0
	n.add_child(sun)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.42, 0.52, 0.50)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.74, 0.80, 0.90)
	e.ambient_light_energy = 0.8
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 1.4
	we.environment = e
	n.add_child(we)
