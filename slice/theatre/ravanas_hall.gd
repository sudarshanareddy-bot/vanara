class_name SliceRavanasHall
extends SlicePalace
## The hall of Ravana in Lanka, the one for the whole game: white marble and gold, very high, a closed room. The throne
## stands at +z on seven steps, the doors at -z. In a scene: "set": "ravanas_hall:<hour>", hour night (usual: torches and
## the moon) or day (the sun through the high windows); "ravanas_hall:night:empty" leaves out the court. In a level he walks
## through: the extra "throne_hall" (slice/extras/throne_hall.gd). Places: PLACES, metres from the middle of the floor.

const WIDE := 13.0
const DOOR := -22.0
const BACK := 21.0
const TOP := 17.0
const STEPS := 7
const RISE := 0.25
const FRONT := 9.4 ## where the lowest step begins
const PLACES := {
	"guest": [0, 0, 3.0], ## who is heard before the king
	"king_below": [0, 0, 7.4], ## the king, come down to the floor
	"throne": [0, 2.71, 17.4], ## his feet, when he sits
	"right_hand": [3.4, 0, 8.0], "left_hand": [-3.4, 0, 8.0], ## his son, his general
	"doors": [0, 0, -20.0],
}

var env: Environment
var lv: SliceLevel
var front: Node3D
var hour := "night"
var doors := 0.0 ## 0 shut .. 1 open
var slow := 3.0
var _open := 0.0
var _leaves: Array = []


func set_doors(k: float) -> void:
	doors = k
	_open = k


## For a scene: a room without the land under it.
func build_set(l: SliceLevel, how: String) -> void:
	level = SliceKingsHall.Bare.new()
	hour = "day" if how.begins_with("day") else "night"
	lv = l
	build()
	if not how.ends_with("empty"):
		court()


func _process(dt: float) -> void:
	_open = move_toward(_open, doors, dt / maxf(slow, 0.01))
	for q in _leaves:
		(q[0] as Node3D).rotation.y = -q[1] * smoothstep(0.0, 1.0, _open) * 1.6
	if lv and lv.cam: # the wall with the doors is not drawn while the camera stands behind it
		front.visible = to_local(lv.cam.global_position).z > DOOR + 0.6


## Two rows of courtiers and guards along the pillars, all turned to the middle.
func court() -> void:
	for i in 10:
		if [-14.0, -3.6, 6.8].any(func(q): return absf(q - (-11.5 + i * 2.35)) < 1.15): # there stands a fire
			continue
		for s in [-1.0, 1.0]:
			var v := SliceVanara.new()
			add_child(v)
			v.set_meta("who", "")
			v.setup("general" if (i * 2 + int(s > 0)) % 5 == 0 else "rakshasa")
			var z := -11.5 + i * 2.35
			v.position = Vector3(s * (6.6 + 0.5 * sin(i * 2.3 + s)), 0.02, z)
			v.rotation.y = atan2(-s * 6.0, 1.2 - z * 0.12)
			v.play_clip("Idle", 0.0)
			v.set_meta("court", true)


## The floor of the hall as the kit of SlicePalace asks for it: level, or `up` higher for what stands on the steps.
class Ground extends Node3D:
	var world: Object
	var mid: Vector2
	var y0 := 0.0
	var up := 0.0
	var real: SliceWorld
	func _init(w: SliceWorld, m: Vector2, y: float) -> void:
		real = w
		world = self
		mid = m
		y0 = y
	func height_at(_x: float, _z: float) -> float:
		return up
	func add_box(p: Vector2, half: Vector2, yaw: float, a: float, b: float) -> void:
		real.add_box(p + mid, half, yaw, y0 + a, y0 + b)

## What is built next stands so much higher.
func _raised(up: float) -> void:
	_lift = up


var _lift := 0.0


func _ground(p: Vector2) -> Vector3:
	return Vector3(p.x, _lift, p.y)


func build() -> void:
	add_child(level)
	env = air()
	_face = false
	_gold = SliceArsenal._mat(Color(0.93, 0.62, 0.2), 0.3, 0.9)
	_stone = SliceArsenal._mat(Color("b9aea2"), 0.4)
	_cloth = ShaderMaterial.new()
	_cloth.shader = load("res://slice/palace_cloth.gdshader")
	_cloth.set_shader_parameter("dye", Color("6c0b10"))
	_floor()
	_walls()
	var g: Node3D = level
	_carpet(Vector2(0, DOOR + 1.0), Vector2(0, FRONT - 0.1), 1.9)
	for i in STEPS: # seven steps up to the king
		var half := 7.4 - i * 0.42
		var z := FRONT + i * 0.55
		_box(Vector3(half * 2.0, RISE, BACK - 0.5 - z), Vector3(0, RISE * (i + 0.5), (z + BACK - 0.5) * 0.5), _stone)
		_box(Vector3(half * 2.0 + 0.05, 0.05, 0.08), Vector3(0, RISE * (i + 1) - 0.03, z), _gold)
		_box(Vector3(3.4, 0.02, 0.56), Vector3(0, RISE * (i + 1) + 0.012, z + 0.275), _cloth_flat())
		g.add_box(Vector2(0, (z + BACK) * 0.5), Vector2(half, (BACK - z) * 0.5), 0.0, -0.5, RISE * (i + 1))
	_raised(RISE * STEPS)
	# behind his ten faces all is dark: old gold, a wide cloth nearly black, and the light falls on him from the front
	var bright := _gold
	_gold = SliceArsenal._mat(Color(0.20, 0.105, 0.035), 0.52, 0.75)
	_throne(Vector2(0, 16.6))
	_gold = bright
	var back := MeshInstance3D.new() # a great cloth behind the king
	var q := PlaneMesh.new()
	q.size = Vector2(15.0, 12.6)
	q.subdivide_width = 48
	q.subdivide_depth = 20
	q.orientation = PlaneMesh.FACE_Z
	back.mesh = q
	var deep := _cloth.duplicate() as ShaderMaterial
	deep.set_shader_parameter("dye", Color("1c0407"))
	deep.set_shader_parameter("whole", 1.0)
	back.material_override = deep
	back.position = Vector3(0, 7.2, BACK - 0.75)
	back.rotation.y = PI
	add_child(back)
	_box(Vector3(15.6, 0.2, 0.2), Vector3(0, 13.5, BACK - 0.75), _gold)
	_brazier(Vector2(-4.4, 15.0), true)
	_brazier(Vector2(4.4, 15.0), true)
	for n in get_children(): # the two fires beside him burn low, or they drown him
		if n.get_child_count() and n.get_child(-1) is FlickerLight:
			(n.get_child(-1) as FlickerLight).base_energy = 1.7
	_king_light()
	_raised(0.0)
	for z in [-14.0, -3.6, 6.8]:
		for s in [-1.0, 1.0]:
			_brazier(Vector2(s * 6.3, z), (z < 0.0) == (s < 0.0) or z > 0.0)
	_moon()

## A quiet light from the front and above on the man who sits there, and on nothing behind him.
func _king_light() -> void:
	var l := SpotLight3D.new()
	l.light_color = Color(1.0, 0.90, 0.78)
	l.light_energy = 7.0
	l.spot_range = 10.5
	l.spot_attenuation = 0.8
	l.spot_angle = 17.0
	l.spot_angle_attenuation = 1.6
	l.light_specular = 0.4
	add_child(l)
	l.look_at_from_position(Vector3(-2.6, 8.6, 9.6), Vector3(0, 4.1, 17.2), Vector3.UP)


func _cloth_flat() -> Material:
	return SliceArsenal._mat(Color(0.34, 0.03, 0.05), 0.95)

func _put(c: SliceCarver, on_: Node3D, what := "lanka") -> void:
	var m := MeshInstance3D.new()
	m.mesh = c.mesh()
	m.material_override = SliceOrnate.stone(what, lv)
	on_.add_child(m)

## One wall that looks into the room: a row of figures below, a gallery of windows above.
func _wall(c: SliceCarver, l: float, out: float) -> void:
	SliceOrnate.bays(c, -l, l, 0.0, 5.4, out, true, 1.0)
	c.strip(SliceOrnate._brow(0.7, 0.55, 1.0), -l, l, Vector3(0, 5.4, out))
	SliceOrnate.bays(c, -l, l, 6.1, 4.6, out, false, 1.0)
	c.strip(SliceOrnate._brow(0.7, 0.55, 1.0), -l, l, Vector3(0, 10.7, out))
	SliceOrnate.bays(c, -l, l, 11.4, TOP - 11.4, out, false, 0.6)
	var n := int(l * 2.0 / 5.2)
	for i in n:
		var x := (float(i) + 0.5) / n * l * 2.0 - l
		SliceOrnateFronts._window(c, Vector3(x, 7.0, out), 1.7, 2.5, 1.0)

func _walls() -> void:
	var c := SliceCarver.new()
	var mid := (BACK + DOOR) * 0.5
	var long := (BACK - DOOR) * 0.5
	SliceOrnateTown._side(c, PI / 2, Vector3(0, 0, mid), _wall.bind(c, long, WIDE))
	SliceOrnateTown._side(c, -PI / 2, Vector3(0, 0, mid), _wall.bind(c, long, WIDE))
	_wall(c, WIDE, BACK)
	var n := 8
	for i in n:
		var z := DOOR + 2.6 + i * 5.2
		for s in [-1.0, 1.0]:
			SliceOrnate.pillar(c, Vector3(s * 8.4, 0, z), 12.4, 0.75, 1.0)
			level.add_box(Vector2(s * 8.4, z), Vector2(0.85, 0.85), 0.0, -0.3, 12.4)
			c.box(Vector3(s * 10.7, 12.4, z), Vector3(5.0, 0.9, 0.9), "vine", false, true, true) # beams to the wall
		c.box(Vector3(0, 15.4, z), Vector3(WIDE * 2.0, 1.2, 0.9), "diamonds", false, false, true) # and under the roof
	for s in [-1.0, 1.0]:
		c.box(Vector3(s * 8.4, 12.4, mid), Vector3(1.5, 1.3, long * 2.0), "figures", false, true, true)
		c.box(Vector3(s * 8.4, 13.7, mid), Vector3(1.0, TOP - 13.7, long * 2.0), "", true)
	_put(c, self)
	_box(Vector3(WIDE * 2.0, 0.4, long * 2.0), Vector3(0, TOP + 0.2, mid), SliceArsenal._mat(Color("43302c"), 0.8))
	for s in [-1.0, 1.0]:
		level.add_box(Vector2(s * (WIDE + 0.5), mid), Vector2(0.6, long + 1), 0.0, -0.5, TOP)
		for i in n - 1: # long banners between the pillars
			var sheet := MeshInstance3D.new()
			var q := PlaneMesh.new()
			q.size = Vector2(2.0, 6.4)
			q.subdivide_width = 12
			q.subdivide_depth = 14
			q.orientation = PlaneMesh.FACE_X
			sheet.mesh = q
			sheet.material_override = _cloth
			sheet.position = Vector3(s * 7.55, 9.0, DOOR + 5.2 + i * 5.2)
			add_child(sheet)
			_box(Vector3(0.12, 0.12, 2.3), sheet.position + Vector3(0, 3.22, 0), _gold)
			_box(Vector3(0.9, 0.08, 0.08), sheet.position + Vector3(s * 0.4, 3.32, 0), _gold)
	level.add_box(Vector2(0, BACK + 0.5), Vector2(WIDE, 0.6), 0.0, -0.5, TOP)
	level.add_box(Vector2(0, DOOR - 0.5), Vector2(WIDE, 0.6), 0.0, -0.5, TOP)
	# the front wall with the doors: not drawn while the camera stands behind it
	front = Node3D.new()
	add_child(front)
	var f := SliceCarver.new()
	SliceOrnateTown._side(f, PI, Vector3.ZERO, func() -> void:
		_wall(f, WIDE, -DOOR)
		SliceOrnate.pilaster(f, Vector3(-3.4, 0, -DOOR - 0.1), 8.6, 1.0, 1.0)
		SliceOrnate.pilaster(f, Vector3(3.4, 0, -DOOR - 0.1), 8.6, 1.0, 1.0)
		f.strip(SliceOrnate._brow(1.0, 0.8, 1.0), -4.4, 4.4, Vector3(0, 8.6, -DOOR - 0.1)))
	_put(f, front)
	for s in [-1.0, 1.0]:
		var hinge := Node3D.new()
		hinge.position = Vector3(s * 2.88, 0, DOOR + 0.3)
		front.add_child(hinge)
		_leaves.append([hinge, s])
		_box(Vector3(2.84, 8.5, 0.24), Vector3(-s * 1.43, 4.25, 0), SliceArsenal._mat(Color("4a2414"), 0.6)).reparent(hinge, false)
		for y in 5:
			_box(Vector3(2.7, 0.2, 0.3), Vector3(-s * 1.43, 0.7 + y * 1.8, 0.02), _gold).reparent(hinge, false)
	_box(Vector3(5.7, 8.5, 0.1), Vector3(0, 4.25, DOOR + 0.06), SliceArsenal._mat(Color(0.02, 0.025, 0.05) if hour == "night" else Color(0.75, 0.66, 0.5), 1.0)).reparent(front, false) # what lies outside


func _floor() -> void:
	var m := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2(WIDE * 2 + 1, BACK - DOOR + 1)
	m.mesh = p
	m.position = Vector3(0, 0.02, (BACK + DOOR) * 0.5)
	var s := ShaderMaterial.new()
	s.shader = Shader.new()
	s.shader.code = "shader_type spatial;
varying vec3 w;
float h(vec2 p){return fract(sin(dot(p,vec2(41.3,289.1)))*43758.5);}
float n(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
void vertex(){w=VERTEX;}
void fragment(){vec2 q=w.xz/2.6;vec2 c=floor(q);vec2 f=fract(q)-0.5;
float v=n(w.xz*0.9+3.0*n(w.xz*1.7)+h(c)*9.0);
vec3 a=mix(vec3(0.62,0.57,0.52),vec3(0.42,0.36,0.33),smoothstep(0.45,0.9,v));
float d=abs(f.x)+abs(f.y);
a=mix(a,vec3(0.10,0.035,0.04)*(0.8+0.6*v),smoothstep(0.205,0.2,d));
float gold=smoothstep(0.235,0.23,d)*smoothstep(0.2,0.205,d);
a=mix(a,vec3(0.75,0.48,0.16),gold);
float j=smoothstep(0.492,0.497,max(abs(f.x),abs(f.y)));
ALBEDO=mix(a,vec3(0.2,0.15,0.12),j);METALLIC=gold*0.8;ROUGHNESS=mix(0.13+0.12*v,0.8,j);SPECULAR=0.55;}"
	m.material_override = s
	m.set_meta("dressed", true)
	add_child(m)

## The moon or the sun through the high windows: one broad shaft across the hall.
func _moon() -> void:
	var day := hour == "day"
	var l := SpotLight3D.new()
	l.light_color = Color(1.0, 0.86, 0.62) if day else Color(0.55, 0.70, 1.0)
	l.light_energy = 26.0 if day else 9.0
	l.spot_range = 46.0
	l.spot_attenuation = 0.3
	l.spot_angle = 13.0
	l.shadow_enabled = true
	l.light_volumetric_fog_energy = 3.0
	add_child(l)
	l.position = Vector3(-6.0, 15.0, -10.0)
	l.look_at_from_position(l.position, Vector3(0.6, 0.0, 3.2), Vector3.UP)

func air() -> Environment:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.03, 0.025, 0.04)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.80, 0.76, 0.72) if hour == "day" else Color(0.62, 0.52, 0.60)
	e.ambient_light_energy = 0.95 if hour == "day" else 0.5
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 1.15
	e.glow_enabled = true
	e.glow_intensity = 0.35
	e.glow_bloom = 0.03
	e.ssao_enabled = true
	e.ssr_enabled = true
	e.ssr_max_steps = 48
	e.adjustment_enabled = true
	e.adjustment_saturation = 1.1
	e.adjustment_contrast = 1.06
	e.volumetric_fog_enabled = true
	e.volumetric_fog_density = 0.004
	e.volumetric_fog_albedo = Color(1.0, 0.86, 0.72)
	e.volumetric_fog_ambient_inject = 0.05
	e.volumetric_fog_length = 50.0
	return e
