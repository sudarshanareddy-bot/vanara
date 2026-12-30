class_name SliceRavanasHall
extends SliceExtra
## The throne hall of Ravana: a closed room of white marble and gold, far off in a corner of the land, seen only from inside.
## The throne stands at +z on seven steps, the doors at -z. It brings its own light; "rooms" of the level lie outside it.
##   "at"      the middle of its floor
##   "moves"   [{"when": facts, "from": "hall" | "city", "at": [x, z] (only from near there), "to": [x, z], "face": degrees, "secs"}]: a short fade, and he is there
##   "garland" the fact from which on he holds Vali's garland; he lays it on the lowest step, and then this extra is done

const WIDE := 13.0
const DOOR := -22.0
const BACK := 21.0
const TOP := 17.0
const STEPS := 7
const RISE := 0.25
const FRONT := 9.4 ## where the lowest step begins

var room: Room
var env: Environment
var inside := false
var _far := 0.0
var _env0: Environment
var _held: Node3D
var _laid := 0.0
var _going := {}
var _t := 0.0


func first() -> Dictionary:
	return {"moves": [], "garland": "", "at": [0, 0]}


func shape(w: SliceWorld) -> void: # its floor is as flat as a table
	var c := Vector2(d.at[0], d.at[1])
	for z in range(int(c.y + DOOR) - 4, int(c.y + BACK) + 5):
		for x in range(int(c.x - WIDE) - 4, int(c.x + WIDE) + 5):
			var i := (z - w.z0) * (w.wide + 1) + x - w.x0
			if i >= 0 and i < w.heights.size():
				w.heights[i] = 0.0


func keeps_clear(x: float, z: float) -> bool:
	return absf(x - d.at[0]) < WIDE + 5 and z > d.at[1] + DOOR - 5 and z < d.at[1] + BACK + 5


func within(p: Vector3) -> bool:
	return absf(p.x - d.at[0]) < WIDE + 2 and p.z > d.at[1] + DOOR - 2 and p.z < d.at[1] + BACK + 2


func begin() -> void:
	position = Vector3(d.at[0], lv.height_at(d.at[0], d.at[1]), d.at[1])
	room = Room.new()
	room.lv = lv
	room.level = Room.Ground.new(lv.world, Vector2(d.at[0], d.at[1]), position.y)
	add_child(room)
	room.build()
	env = room.air()
	_shown(false)


func _shown(yes: bool) -> void:
	inside = yes
	room.visible = yes
	var sun := lv.get_node_or_null("Sun")
	if yes:
		_far = lv.cam.far
		_env0 = lv.cam.environment
		lv.cam.far = 90.0
		lv.cam.environment = env
	elif _far > 0.0:
		lv.cam.far = _far
		lv.cam.environment = _env0
	if sun:
		sun.visible = not yes


func _process(_dt: float) -> void: # in the scenes too, when nothing else is asked
	if lv == null or room == null or lv.cam == null:
		return
	if within(lv.hero.position) != inside:
		_shown(not inside)
	if inside:
		room.front.visible = lv.cam.global_position.z > position.z + DOOR + 0.6


func tick(dt: float) -> void:
	_travel(dt)
	if d.garland != "" and not on and inside and lv.story.holds([d.garland]):
		_carry(dt)


## He holds it in both hands for as long as he likes. Then there are a few steps to the throne.
func _carry(dt: float) -> void:
	var h := lv.hero
	if _held == null:
		_held = SliceStageThings.make("garland_held")
		add_child(_held)
		h._hands_free(true)
	var low := position + Vector3(0, RISE, FRONT + 0.25)
	if _laid > 0.0:
		_laid += dt
		_held.global_position = _held.global_position.lerp(low + Vector3(0, 0.04, 0), clampf(dt * 5.0, 0, 1))
		SliceLimbs.on(h.skel).bend = 0.7 * sin(minf(_laid / 1.6, 1.0) * PI)
		h.vel = Vector3.ZERO
		if _laid > 1.8:
			SliceLimbs.on(h.skel).rest()
			h.input_enabled = true
			h._hands_free(false)
			finish()
		return
	var f := h.forward()
	var l := SliceLimbs.on(h.skel)
	var at := h.position + f * 0.42 + Vector3(0, 1.12, 0)
	var side := f.cross(Vector3.UP)
	l.aim("hand.L", at - side * 0.2, 1.0)
	l.aim("hand.R", at + side * 0.2, 1.0)
	_held.global_transform = Transform3D(Basis(Vector3.UP, h.facing), at + Vector3(0, 0.05, 0))
	if h.position.distance_to(low) < 2.3:
		lv.tip = "[s_interact]  Lay the garland down"
		if Input.is_action_just_pressed("s_interact") and h.input_enabled:
			_laid = 0.01
			h.input_enabled = false
			h.facing = atan2(low.x - h.position.x, low.z - h.position.z)
			lv.audio.tone("bell", -14.0, 0.6)


func _travel(dt: float) -> void:
	if _going.is_empty():
		for q: Dictionary in d.moves:
			var near: bool = not q.has("at") or Vector2(q.at[0], q.at[1]).distance_to(Vector2(lv.hero.position.x, lv.hero.position.z)) < 6.0
			if (q.from == "hall") == inside and near and lv.story.holds(q.when) and lv.played == null or q == _going:
				_t += dt
				if _t > float(q.get("secs", 0.3)):
					_going = q
					_t = 0.0
					lv.hud.fade_to(1.0, 0.35)
				return
		_t = 0.0
		return
	_t += dt
	if _t > 0.45:
		var to: Array = _going.to
		var high: float = to[2] if to.size() > 2 else 0.0
		lv.stand_at(Vector3(to[0], 0, to[1]))
		if high > 0.0:
			lv.hero.position = Vector3(to[0], high, to[1])
			lv.hero.mover.place(lv.hero.position)
			lv.checkpoint = lv.hero.position
		lv.hero.facing = deg_to_rad(float(_going.get("face", 0.0)))
		_shown(within(lv.hero.position))
		lv.snap_camera()
		_going = {}
		_t = 0.0
		lv.hud.fade_to(0.0, 0.6)
		lv.progress.want()


## Tells the robot how its part is done.
func robot(w: Object, m: SliceTask) -> bool:
	if m.d.type != "solve" or not m.id in d.get("opens", []):
		return false
	await w._go(position + Vector3(0, 0, FRONT - 1.2), 0.6)
	for i in 30:
		if on:
			break
		await w._press("s_interact")
		await w.t._frames(12)
	return true


class Room extends SlicePalace:
	var lv: SliceLevel
	var front: Node3D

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

	func build() -> void:
		add_child(level)
		_face = false
		_gold = SliceArsenal._mat(Color(0.93, 0.62, 0.2), 0.3, 0.9)
		_stone = SliceArsenal._mat(Color("b9aea2"), 0.4)
		_cloth = ShaderMaterial.new()
		_cloth.shader = load("res://slice/palace_cloth.gdshader")
		_cloth.set_shader_parameter("dye", Color("6c0b10"))
		_floor()
		_walls()
		var g: Object = level
		_carpet(Vector2(0, DOOR + 1.0), Vector2(0, FRONT - 0.1), 1.9)
		for i in STEPS: # seven steps up to the king
			var half := 7.4 - i * 0.42
			var z := FRONT + i * 0.55
			_box(Vector3(half * 2.0, RISE, BACK - 0.5 - z), Vector3(0, RISE * (i + 0.5), (z + BACK - 0.5) * 0.5), _stone)
			_box(Vector3(half * 2.0 + 0.05, 0.05, 0.08), Vector3(0, RISE * (i + 1) - 0.03, z), _gold)
			_box(Vector3(3.4, 0.02, 0.56), Vector3(0, RISE * (i + 1) + 0.012, z + 0.275), _cloth_flat())
			g.add_box(Vector2(0, (z + BACK) * 0.5), Vector2(half, (BACK - z) * 0.5), 0.0, -0.5, RISE * (i + 1))
		g.up = RISE * STEPS
		_throne(Vector2(0, 16.6))
		_brazier(Vector2(-4.4, 15.0), true)
		_brazier(Vector2(4.4, 15.0), true)
		g.up = 0.0
		for z in [-14.0, -3.6, 6.8]:
			for s in [-1.0, 1.0]:
				_brazier(Vector2(s * 6.3, z), (z < 0.0) == (s < 0.0) or z > 0.0)
		_moon()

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
			var leaf := _box(Vector3(2.84, 8.5, 0.24), Vector3(s * 1.45, 4.25, DOOR + 0.2), SliceArsenal._mat(Color("4a2414"), 0.6))
			leaf.reparent(front, false)
			for y in 5:
				_box(Vector3(2.7, 0.2, 0.3), Vector3(s * 1.45, 0.7 + y * 1.8, DOOR + 0.24), _gold).reparent(front, false)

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

	## The moon through the high windows: cold bars across the warm hall.
	func _moon() -> void:
		var l := SpotLight3D.new()
		l.light_color = Color(0.55, 0.70, 1.0)
		l.light_energy = 9.0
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
		e.ambient_light_color = Color(0.62, 0.52, 0.60)
		e.ambient_light_energy = 0.42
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
