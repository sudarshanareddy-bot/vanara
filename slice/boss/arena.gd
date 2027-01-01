class_name SliceArena
extends Node3D
## The ground a boss is fought on: a wall of smoke that holds the fight in,
## pillars to climb (and for him to run into), smoke that floods the floor, and
## the camera for his entrance. Numbers: "arena" in the boss's file.

var level: Node3D
var plan := {}
var centre := Vector3.ZERO
var ring_r := 14.6
var stakes: SliceStakes ## instead of the wall of smoke, where a man fights
var hold := 0.0 ## how far he may go when the walls of the place hold the fight; 0: the ring
var told := {} ## hints already given in this game
var pillars: Array = [] ## {node, boxes, at, hurt, top, down}
var falls := 0 ## how often Angada fell in this stage
var reached := 0 ## the stage he starts from after a fall
var lane := {} ## he fights on a stretch of road: "lane": {"yaw": degrees, "long", "wide"} in the level's "boss"; no wall of smoke
var free := false ## a sub boss (tasks/champion.gd): no wall, no film, no eye of its own. He fights where he stands
var home := Vector3.ZERO ## free: here he waits
var away := 0.0 ## free: seconds Angada has been out of his reach
var wall: MeshInstance3D
const FOLLOW := 10.0 ## free: metres beyond his ground that he comes after Angada
const LOSES := 45.0 ## free: farther from there than this, and the fight is over until Angada comes back
var low := false ## an open field: only a knee-high line of fire, and one sees far over it
var look := "embers" ## what the wall is made of: see WALLS
var layers: Array[MeshInstance3D] = []
var flood_k := 0.0 ## 0 no smoke on the floor, 1 full height
var _flood_to := 0.0
var _flood_rate := 1.0
var _show: Tween
var intro_t := -1.0
var _intro_for: SliceDemon
const INTRO := 3.4
var intro_len := INTRO
var entrance: SliceEntrance ## a film of his own, if he has one


func build(lv: Node3D, p: Dictionary, at: Vector3, r: float) -> void:
	level = lv
	plan = p.arena
	var place: String = level.plan.boss.get("ground", "")
	var own := SliceGrounds.of(place if place != "" else level.plan.boss.file)
	look = own.get("wall", p.get("wall", "embers"))
	low = own.get("low", false)
	centre = Vector3(at.x, lv.height_at(at.x, at.z), at.z)
	home = centre
	ring_r = r
	hold = float(p.get("hold", 0.0))
	if level.plan.boss.has("lane"):
		var l: Dictionary = level.plan.boss.lane
		var a := deg_to_rad(l.yaw)
		lane = {"c": Vector2(at.x, at.z), "t": Vector2(sin(a), cos(a)), "long": float(l.long), "wide": float(l.wide)}
		return
	if look == "stakes":
		stakes = SliceStakes.new()
		add_child(stakes)
		stakes.build(lv, centre, ring_r, p.get("bars", []))
	for q in own.get("at", plan.pillars).slice(0, int(level.plan.boss.get("pillars", 99))):
		_raise_pillar([q[0] + at.x, q[1] + at.z] + q.slice(2), own.get("pillar", "drum")) # the file counts from the middle of his ground
	SliceGrounds.dress(self, own, level, centre, ring_r)


# ------------------------------------------------------------------ pillars
## Drums of hewn stone, set a little askew, wide enough to climb and stand on.
func _raise_pillar(q: Array, kind := "drum") -> void:
	var base: float = level.height_at(q[0], q[1])
	var node := Node3D.new()
	node.position = Vector3(q[0], base, q[1])
	node.rotation.y = q[2]
	add_child(node)
	# to the hands the shaft is one stone: a ledge at every drum would throw him off
	var mine := [
		level.world.add_box(Vector2(q[0], q[1]), Vector2(0.95, 0.95), q[2], base - 1.0, base + 0.42 * q[3]),
		level.world.add_box(Vector2(q[0], q[1]), Vector2(0.64, 0.64), q[2], base - 1.0, base + 4.1 * q[3])]
	if kind != "drum":
		node.add_child(SliceGrounds.pillar(kind, q[3], pillars.size() + 3))
	# half width, bottom, top, turn
	for d in [] if kind != "drum" else [[0.95, -1.0, 0.42, 0.0], [0.62, 0.42, 1.62, 0.05], [0.6, 1.62, 2.75, -0.06], [0.6, 2.75, 3.75, 0.04], [0.68, 3.75, 4.1, 0.0]]:
		var y0: float = d[1] * q[3] - 0.05 # each drum sits a little into the one below: stones that only meet face to face count as hanging
		var y1: float = d[2] * q[3]
		var m := MeshInstance3D.new()
		m.mesh = level._stone_mesh(Vector3(d[0] * 2.0, y1 - y0, d[0] * 2.0))
		m.material_override = _stone()
		m.position.y = (y0 + y1) * 0.5
		m.rotation.y = d[3]
		if d[0] > 0.65 and d[1] > 1.0:
			m.set_meta("hangs", true) # the capital juts out over the drum it lies on; the floating check reads that as hanging
		node.add_child(m)
	if kind in ["trunk", "banyan"]: # a tree is not climbed: he leaps on top of it
		var seat := SliceWorld.Perch.new()
		seat.top = Vector3(q[0], mine[1].y1, q[1])
		seat.foot = node.position
		seat.wide = 0.6
		seat.kind = "stump"
		level.world.add_perch(seat)
		for b in mine:
			b.seat = seat
	pillars.append({"node": node, "boxes": mine, "at": node.position, "turn": node.rotation, "hurt": 0, "top": mine[-1].y1, "down": false})


var _stone_mat: ShaderMaterial


func _stone() -> ShaderMaterial:
	if _stone_mat == null:
		_stone_mat = ShaderMaterial.new()
		_stone_mat.shader = load("res://slice/ruin.gdshader")
		_stone_mat.set_shader_parameter("wall", level._tex("rabdentse_ruins_wall/rabdentse_ruins_wall_diff_1k.jpg"))
		_stone_mat.set_shader_parameter("wall_n", level._tex("rabdentse_ruins_wall/rabdentse_ruins_wall_nor_gl_1k.jpg"))
		_stone_mat.set_shader_parameter("moss", level._tex("mossy_rock/mossy_rock_diff_1k.jpg"))
		_stone_mat.set_shader_parameter("patches", _smoke())
	return _stone_mat


## He ran into something. The second time a pillar falls.
func struck(box) -> void:
	if box == null:
		return
	for p in pillars:
		if not box in p.boxes:
			continue
		p.hurt += 1
		var n: Node3D = p.node
		SliceFx.burst(level, p.at + Vector3(0, 1.4, 0), "dust", Vector3.UP, 1.6)
		var away: Vector3 = ((p.at as Vector3) - _intro_for.position) * Vector3(1, 0, 1) if is_instance_valid(_intro_for) else Vector3.BACK
		var axis := Vector3.UP.cross(away.normalized())
		if p.hurt < 2:
			var tw := create_tween()
			tw.tween_property(n, "quaternion", Quaternion(axis, 0.07) * Quaternion(n.basis.get_rotation_quaternion()), 0.12)
			return
		p.down = true
		if p.boxes[0].seat:
			p.boxes[0].seat.closed = true
			if level.hero.mover.perch == p.boxes[0].seat:
				level.hero.mover.leave_perch()
		for b in p.boxes:
			level.world.boxes.erase(b)
		var h: SliceHero = level.hero
		if Vector2(h.position.x - p.at.x, h.position.z - p.at.z).length() < 2.4 and h.position.y > p.at.y + 0.8:
			h.mover.let_go(2.0, 4.0)
		var fall := create_tween()
		fall.tween_property(n, "quaternion", Quaternion(axis, 1.5) * n.basis.get_rotation_quaternion(), 0.75).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		fall.tween_callback(func():
			level.ground_impact(p.at + away.normalized() * 2.4, 1.6)
			SliceFx.burst(level, p.at + away.normalized() * 3.0, "dust", Vector3.UP, 2.0))
		fall.tween_property(n, "position:y", p.at.y - 2.6, 1.6).set_delay(1.2)
		fall.tween_callback(n.hide)
		return


func _mend() -> void:
	for p in pillars:
		p.hurt = 0
		p.node.show()
		p.node.position = p.at
		p.node.rotation = p.turn
		if p.down:
			p.down = false
			if p.boxes[0].seat:
				p.boxes[0].seat.closed = false
			level.world.boxes.append_array(p.boxes)


# ------------------------------------------------------------------ the wall of smoke
func raise(b: SliceDemon, with_intro: bool) -> void:
	_mend()
	_intro_for = b
	intro_t = 0.0 if with_intro else -1.0
	intro_len = INTRO
	entrance = null
	var own := SliceEntrance.of(level.plan.boss.file) if with_intro else {}
	if not own.is_empty():
		intro_len = own.secs
		entrance = SliceEntrance.new()
		entrance.begin(self, b, own)
	if free:
		centre = home
		away = 0.0
		return
	level.world.ring_c = Vector2(centre.x, centre.z)
	var yard := _yard()
	level.world.ring_half = yard
	level.world.ring_r = hold if hold > 0.0 else ring_r
	RenderingServer.global_shader_parameter_set("fight_ring", Vector4(centre.x, centre.y, centre.z, ring_r))
	level.world.ring_lane = lane
	if wall:
		wall.queue_free()
		wall = null
	if stakes:
		stakes.raise()
		return
	if not lane.is_empty(): # the road itself holds them: a parapet, the rock, those who lie behind him
		RenderingServer.global_shader_parameter_set("fight_ring", Vector4())
		return
	var m := ShaderMaterial.new()
	m.shader = _made(WALL)
	m.set_shader_parameter("smoke", _smoke())
	var paint: Array = WALLS.get(look, [])
	for i in paint.size():
		m.set_shader_parameter(["dark", "pale", "edge"][i], paint[i])
	wall = MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = ring_r + 1.0
	c.bottom_radius = ring_r + 0.2
	c.height = 1.3 if low else 5.0
	c.cap_top = false
	c.cap_bottom = false
	c.radial_segments = 64
	wall.mesh = c if yard == Vector2.ZERO else _band(yard)
	wall.material_override = m
	wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wall.position = centre + Vector3(0, 0.35 if low else 2.0, 0)
	wall.visible = look != "open"
	add_child(wall)
	_fade_wall(0.0, 1.0, 0.8)


## A ground that is not round: "yard": [half along x, half along z] in the level's boss.
## Its +x side is a real wall, so the smoke stands only on the other three.
func _yard() -> Vector2:
	var y: Array = level.plan.boss.get("yard", [])
	return Vector2(y[0], y[1]) if y.size() > 1 else Vector2.ZERO


func _band(half: Vector2) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var o := half + Vector2(0.4, 0.4)
	var way := [Vector2(half.x, o.y), Vector2(-o.x, o.y), Vector2(-o.x, -o.y), Vector2(half.x, -o.y)]
	var far := 0.0
	for i in 3:
		var a: Vector2 = way[i]
		var b: Vector2 = way[i + 1]
		var n := int(a.distance_to(b))
		for k in n:
			var p := a.lerp(b, float(k) / n)
			var q := a.lerp(b, float(k + 1) / n)
			var u0 := (far + k) / 92.0 # as dense as round a ring
			var u1 := (far + k + 1) / 92.0
			for c in [[p, 2.5, u0, 0.0], [q, 2.5, u1, 0.0], [p, -2.5, u0, 0.5], [q, 2.5, u1, 0.0], [q, -2.5, u1, 0.5], [p, -2.5, u0, 0.5]]:
				st.set_uv(Vector2(c[2], c[3]))
				st.add_vertex(Vector3(c[0].x, c[1], c[0].y))
		far += n
	return st.commit()


func drop() -> void:
	level.world.ring_r = 0.0
	level.world.ring_half = Vector2.ZERO
	level.world.ring_lane = {}
	RenderingServer.global_shader_parameter_set("fight_ring", Vector4())
	intro_t = -1.0
	flood(false, 0.6)
	if stakes:
		stakes.drop()
	if wall:
		_fade_wall(1.0, 0.0, 1.0)


func up() -> bool:
	return level != null and level.world.ring_r > 0.0


func _fade_wall(a: float, b: float, secs: float) -> void:
	var w := wall
	if _show:
		_show.kill()
	_show = create_tween()
	_show.tween_method(func(v): (w.material_override as ShaderMaterial).set_shader_parameter("fade", v), a, b, secs)
	if b == 0.0:
		_show.tween_callback(func():
			w.queue_free()
			if wall == w:
				wall = null)


static var _noise_tex: NoiseTexture2D


static var _shaders := {}

## Each of these is made once for the whole game, not at the moment a boss appears.
static func _made(code: String) -> Shader:
	if not _shaders.has(code):
		var sh := Shader.new()
		sh.code = code
		_shaders[code] = sh
	return _shaders[code]


## Shows a speck of the wall and of the smoke on the floor (see SliceWarm).
func warm(on: Node3D) -> void:
	for code: String in [WALL, FLOOR]:
		var m := MeshInstance3D.new()
		m.mesh = QuadMesh.new()
		var mat := ShaderMaterial.new()
		mat.shader = _made(code)
		mat.set_shader_parameter("smoke", _smoke())
		m.material_override = mat
		on.add_child(m)
		var sheet := MeshInstance3D.new() # the sheets in play are meshes of our own: places and picture only, no list of corners
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for p: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1)]:
			st.set_uv(p)
			st.add_vertex(Vector3(p.x, p.y, 0.0))
		sheet.mesh = st.commit()
		sheet.material_override = mat
		sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		on.add_child(sheet)


static func _smoke() -> Texture2D:
	if _noise_tex == null:
		_noise_tex = NoiseTexture2D.new()
		_noise_tex.noise = FastNoiseLite.new()
		_noise_tex.noise.frequency = 0.012
		_noise_tex.noise.fractal_octaves = 5
		_noise_tex.seamless = true
	return _noise_tex


## What the ring is made of, "wall" in the boss file: dark, pale and the edge on top.
const WALLS := {
	"open": [], # none to be seen: the land itself closes the place
	"embers": [], # a rakshasa's, or a burning wood: smoke and sparks; "stakes" for a man: boss/stakes.gd
	"spray": [Vector3(0.05, 0.17, 0.2), Vector3(0.42, 0.6, 0.64), Vector3(0.95, 1.05, 1.08)],
	"rot": [Vector3(0.018, 0.026, 0.014), Vector3(0.15, 0.18, 0.11), Vector3(0.5, 0.85, 0.16)], # a cursed forest
	"gold": [Vector3(0.13, 0.075, 0.015), Vector3(0.5, 0.35, 0.12), Vector3(1.5, 1.1, 0.42)],
	"storm": [Vector3(0.012, 0.016, 0.045), Vector3(0.13, 0.17, 0.3), Vector3(0.55, 0.85, 1.9)],
	"diamond": [Vector3(0.1, 0.09, 0.085), Vector3(0.42, 0.4, 0.4), Vector3(1.1, 1.15, 1.3)],
	"rite": [Vector3(0.012, 0.008, 0.01), Vector3(0.13, 0.085, 0.08), Vector3(1.7, 0.16, 0.03)],
	"gate": [Vector3(0.05, 0.018, 0.01), Vector3(0.3, 0.15, 0.08), Vector3(1.9, 0.75, 0.14)],
	"war": [Vector3(0.05, 0.008, 0.008), Vector3(0.32, 0.06, 0.045), Vector3(2.0, 0.95, 0.25)],
	"curse": [Vector3(0.028, 0.014, 0.04), Vector3(0.19, 0.13, 0.24), Vector3(0.75, 0.42, 1.2)],
	"dust": [Vector3(0.16, 0.11, 0.05), Vector3(0.5, 0.38, 0.2), Vector3(1.15, 0.85, 0.4)],
}


## Charcoal rubbed upwards with a thumb: dark strokes, grey smudges, embers on top.
const WALL := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D smoke : repeat_enable;
uniform float fade = 0.0;
uniform vec3 dark = vec3(0.018, 0.017, 0.02);
uniform vec3 pale = vec3(0.2, 0.195, 0.19);
uniform vec3 edge = vec3(1.5, 0.36, 0.05);
varying float before; // 1: the camera stands outside, and this side of the ring would hide the fight
void vertex() {
	vec2 out_ = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz - MODEL_MATRIX[3].xz;
	vec2 eye = CAMERA_POSITION_WORLD.xz - MODEL_MATRIX[3].xz;
	float r = length(out_);
	before = smoothstep(-0.4, 0.8, dot(out_ / r, eye) - r);
}
void fragment() {
	vec2 uv = UV * vec2(6.0, 1.0);
	float a = texture(smoke, uv * vec2(1.0, 0.6) + vec2(TIME * 0.05, TIME * 0.16)).r;
	float b = texture(smoke, uv * vec2(1.7, 0.9) + vec2(-TIME * 0.07, TIME * 0.24)).r;
	float stroke = texture(smoke, uv * vec2(4.0, 0.5) + vec2(b * 0.12, TIME * 0.1)).r;
	float body = smoothstep(0.3, 0.62, a * 0.55 + b * 0.55);
	float h = clamp(UV.y * 2.0, 0.0, 1.0); // a cylinder's side uses half the UV height
	float low = smoothstep(0.0, 0.7, h);
	float hot = smoothstep(0.55, 0.8, b) * smoothstep(0.6, 1.0, h) + smoothstep(0.93, 1.0, h) * 0.8;
	vec3 grey = mix(dark, pale, smoothstep(0.35, 0.85, stroke) * 0.7);
	ALBEDO = mix(grey, edge, clamp(hot, 0.0, 1.0));
	ALPHA = clamp(mix(body, 1.0, low * 0.45) * low * 1.3, 0.0, 0.95) * fade * (1.0 - before);
}
"""

# ------------------------------------------------------------------ smoke on the floor
const FLOOR := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D smoke : repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, filter_linear;
uniform float shown = 0.0;
uniform float seed = 0.0;
uniform float radius = 14.0;
global uniform vec3 hero_chest;
void fragment() {
	vec2 p = UV;
	float r = length(p) / radius;
	// it wheels, the middle faster than the edge; started afresh by turns, or in a
	// minute the whole ground would be wound up into grooves
	float a = 0.0;
	float b = 0.0;
	for (int i = 0; i < 2; i++) {
		float ph = fract(TIME * 0.09 + float(i) * 0.5);
		float turn = (ph - 0.5) * 1.1 * (1.2 - r) + TIME * 0.05 + seed + float(i) * 1.7;
		vec2 q = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * p;
		float w = 1.0 - abs(ph * 2.0 - 1.0);
		a += w * texture(smoke, q * 0.05 + vec2(TIME * 0.012, seed)).r;
		b += w * texture(smoke, q * 0.13 - vec2(seed, TIME * 0.03)).r;
	}
	float body = smoothstep(0.3, 0.62, a * 0.6 + b * 0.45);
	// thin where something sticks out of it, so that there is no hard line
	float raw = texture(depth_tex, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw, 1.0);
	float deep = VERTEX.z - v.z / v.w;
	float soft = smoothstep(0.0, 0.9, deep);
	// it comes from the wall towards the middle
	float come = smoothstep(1.0 - shown * 1.25, 1.25 - shown * 1.25, r + (a - 0.5) * 0.3);
	ALBEDO = mix(vec3(0.05, 0.048, 0.052), vec3(0.3, 0.29, 0.285), smoothstep(0.3, 0.72, a * 0.4 + b * 0.6));
	ALPHA = clamp(0.5 + body * 0.6, 0.0, 1.0) * soft * come * smoothstep(1.0, 0.94, r) * 0.6;
	// round Angada it parts as he moves, so that he is never lost in it
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 to = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz - eye;
	vec3 dir = normalize(hero_chest - eye);
	float off = length(to - dir * dot(to, dir)) + (b - 0.5) * 0.9;
	ALPHA *= mix(0.1, 1.0, smoothstep(0.8, 2.1, off));
}
"""


func flood(on: bool, secs: float) -> void:
	_flood_to = 1.0 if on else 0.0
	_flood_rate = 1.0 / maxf(secs, 0.05)
	if on and layers.is_empty():
		for i in 3:
			var m := ShaderMaterial.new()
			m.shader = _made(FLOOR)
			m.set_shader_parameter("smoke", _smoke())
			m.set_shader_parameter("seed", i * 2.1)
			m.set_shader_parameter("radius", ring_r)
			m.render_priority = i
			var l := MeshInstance3D.new()
			l.mesh = _disc()
			l.material_override = m
			l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(l)
			l.position = centre
			layers.append(l)


func _disc() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 28
	for j in N:
		for i in N:
			for c in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
				var x: float = lerpf(-ring_r, ring_r, float(i + c[0]) / N)
				var z: float = lerpf(-ring_r, ring_r, float(j + c[1]) / N)
				st.set_uv(Vector2(x, z))
				st.add_vertex(Vector3(x, level.height_at(centre.x + x, centre.z + z) - centre.y, z))
	return st.commit()


## Is this place under the smoke? (feet, in the world)
func in_smoke(p: Vector3) -> bool:
	return flood_k > 0.75 and p.y - level.height_at(p.x, p.z) < plan.smoke_height - 0.5


var _bank_t := 0.0


## Free: has Angada gone where he does not follow? Then he walks home and gets a little of his strength back.
func gone() -> bool:
	return free and away > 0.0


func _roam(dt: float) -> void:
	var b := _intro_for
	if not is_instance_valid(b) or b.dead:
		return
	var h: Vector3 = level.hero.position
	var off := Vector2(h.x - home.x, h.z - home.z).length()
	var wet: bool = level.hero.mover.state == "swim"
	if off > ring_r + FOLLOW + 1.0 or wet:
		away += dt
	elif off < ring_r + FOLLOW - 2.0:
		away = 0.0
	if b.state in ["chase", "recover"]: # what he does next he reckons from where the two are now
		var c := (b.position - home) * Vector3(1, 0, 1)
		centre = home + c.limit_length(FOLLOW)
		centre.y = level.height_at(centre.x, centre.z)
	if off > LOSES and not level.hero.dead:
		level.boss_left()


func tick(dt: float) -> void:
	if free:
		_roam(dt)
	_keep_both(dt)
	if flood_k != _flood_to:
		flood_k = move_toward(flood_k, _flood_to, dt * _flood_rate)
	for i in layers.size():
		layers[i].visible = flood_k > 0.0
		layers[i].position.y = centre.y + plan.smoke_height * (0.35 + 0.325 * i) * (0.3 + 0.7 * flood_k)
		(layers[i].material_override as ShaderMaterial).set_shader_parameter("shown", flood_k)
	if flood_k > 0.35: # and it rolls: banks of it heave up and sink back, most of all along the wall
		_bank_t -= dt
		if _bank_t <= 0.0:
			_bank_t = 0.12
			for i in 4:
				var far := ring_r * (sqrt(randf()) if i > 1 else randf_range(0.82, 0.98))
				var a := randf() * TAU
				var p := centre + Vector3(cos(a), 0, sin(a)) * far
				p.y = level.height_at(p.x, p.z) + plan.smoke_height * 0.55
				SliceBits.of(level).throw("puff", 1, p, {"dir": Vector3(-sin(a), 0.35, cos(a)), "spread": 25.0, "speed": [0.5, 1.3], "round": 0.5, "fall": 0.12, "drag": 0.4, "life": [1.8, 3.0], "size": [0.9, 1.7], "spin": 0.05,
					"colours": [Color(0.52, 0.5, 0.49), Color(0.4, 0.385, 0.38), Color(0.62, 0.6, 0.58)]})


# ------------------------------------------------------------------ embers
## A burning coal, thrown in an arc.
func coal(from: Vector3, to: Vector3, dmg: float) -> void:
	var b := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.2
	s.height = 0.34
	s.radial_segments = 7
	s.rings = 4
	b.mesh = s
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.1, 0.05, 0.03)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.3, 0.05)
	m.emission_energy_multiplier = 5.0
	b.material_override = m
	var pm := ParticleProcessMaterial.new()
	pm.spread = 180
	pm.initial_velocity_max = 0.5
	pm.gravity = Vector3(0, 0.6, 0)
	pm.color_ramp = SliceFx.ramp([Color(1, 0.5, 0.15, 0.9), Color(0.12, 0.1, 0.1, 0.5), Color(0.1, 0.1, 0.1, 0)], [0, 0.3, 1])
	var trail := SliceFx.particles(26, 0.6, 0.45, SliceFx.billboard_mat(SliceFx.smoke_tex(), false), pm)
	trail.local_coords = false
	b.add_child(trail)
	level.add_child(b)
	b.global_position = from
	const SPEED := 14.0
	const DROP := 0.55
	var dir := (to - from).normalized()
	dir.y += DROP * from.distance_to(to) / SPEED * 0.5
	level.bolts.append({"node": b, "dir": dir, "life": 3.0, "dmg": dmg, "speed": SPEED, "drop": DROP, "fx": "embers"})


## The last stage: his axe burns.
func light_axe(d: SliceDemon) -> void:
	if not d.arms.has("R") or d.arms.R.has_node("Blaze"):
		return
	SliceFx.carried_fire(d.arms.R, Vector3(0, 0.75, 0), 0.32, true).name = "Blaze"


# ------------------------------------------------------------------ the camera
## Where the fight's camera looks besides Angada, and how far it steps back.
func lean() -> Vector3:
	if free: # the usual picture of a fight, drawn a little to him
		if level.boss != _intro_for or not is_instance_valid(_intro_for) or _intro_for.dead or gone():
			return Vector3.ZERO
		return ((_intro_for.position - level.hero.position) * Vector3(0.3, 0, 0.3)).limit_length(2.6)
	if not up() or not is_instance_valid(_intro_for) or _intro_for.dead or not _intro_for.visible:
		return Vector3.ZERO
	var to: Vector3 = (_intro_for.position - level.hero.position) * Vector3(1, 0, 1) * (1.0 - _lost) # hidden in his smoke he draws no eye
	# when he stands between Angada and the eye, the picture goes much farther with him:
	# the ground near the eye is the narrow end of what it sees
	var near := smoothstep(0.5, 5.0, -(to.x + to.z) * 0.7071)
	# far on the other side his head would be behind the bar: the picture looks up to him
	var beyond := smoothstep(4.0, 9.0, (to.x + to.z) * 0.7071)
	# he is tall and stands under his own bar of health: both sit a little lower
	return (to * lerpf(0.4, 0.62, near)).limit_length(lerpf(2.7, 5.5, near)) + Vector3(0.6, 0, 0.6) * (1.0 - near) + Vector3(0, giant() * 0.4 + 1.5 * beyond + _rise, 0)


## The camera steps back so far that both stay in the picture.
func back() -> float:
	if free:
		if level.boss != _intro_for or not is_instance_valid(_intro_for) or _intro_for.dead or gone():
			return 0.0
		return 1.0 + clampf((_intro_for.position.distance_to(level.hero.position) - 6.0) * 0.5, 0.0, 2.5)
	if not up() or not is_instance_valid(_intro_for):
		return 0.0
	return 2.0 + clampf((_intro_for.position.distance_to(level.hero.position) - 5.0) * 0.8, 0.0, 4.8) * (1.0 - _lost) + giant() * 1.6 + _step_back


var _lost := 0.0 ## 1 while nobody can see where he is
var _rise := 0.0 ## the picture looks up a little more
var _step_back := 0.0 ## and from a little farther


## His head stays below his bar of health and Angada's feet above the lower edge,
## wherever the two stand.
func _keep_both(dt: float) -> void:
	var on := up() and is_instance_valid(_intro_for) and not _intro_for.dead and _intro_for.visible and not intro_on() and giant() <= 0.0
	_lost = move_toward(_lost, 1.0 if on and _intro_for.unseen() else 0.0, dt * 1.2)
	var over := 0.0
	var under := 0.0
	if on and _lost < 0.5:
		var cam: Camera3D = level.cam
		var tall := cam.get_viewport().get_visible_rect().size.y
		var head: Vector3 = _intro_for.position + Vector3(0, _intro_for.tall() * 1.05, 0)
		if not cam.is_position_behind(head):
			over = 0.15 - cam.unproject_position(head).y / tall
		under = cam.unproject_position(level.hero.position).y / tall - 0.85
	if over > 0.0 and under < 0.0:
		_rise = minf(3.0, _rise + minf(over, 0.12) * 28.0 * dt)
	elif over > 0.0:
		_step_back = minf(4.0, _step_back + minf(over, 0.12) * 28.0 * dt)
	elif over < -0.07 or not on:
		_rise = move_toward(_rise, 0.0, dt * 0.8)
		_step_back = move_toward(_step_back, 0.0, dt * 0.8)


## How much taller he is than the usual lord: a giant wants more of the picture.
func giant() -> float:
	return 0.0 if not is_instance_valid(_intro_for) else clampf(_intro_for.tall() - 5.5, 0.0, 6.0)


func intro_on() -> bool:
	return intro_t >= 0.0 and intro_t < intro_len


func skip_intro() -> void:
	if intro_on():
		intro_t = maxf(intro_t, intro_len - 0.45)


var _film_for: Node3D
var _film_turn := 0.0


## How far round the lens goes so that no tree or stump stands before it or close beside it.
func _open_side(b: Vector3, from_h: Vector3) -> float:
	var wood: Array = level.world.perches.map(func(p): return p.foot)
	for x in level.extras:
		if x.get("trees") is Array and not x.trees.is_empty() and x.trees[0].has("at"):
			wood.append_array(x.trees.map(func(t): return t.at))
	var best := -INF
	var turn := 0.0
	for i in 16:
		var a := (i / 2 + i % 2) * (1.0 if i % 2 == 0 else -1.0) * TAU / 16.0
		var way := from_h.rotated(Vector3.UP, a)
		var eye := b + way * 8.2 + way.cross(Vector3.UP) * 2.2
		var room := 5.0
		for p: Vector3 in wood:
			var q := Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(b.x, b.z), Vector2(eye.x, eye.z))
			room = minf(room, q.distance_to(Vector2(p.x, p.z)))
		if not level.world.sees(b + Vector3(0, 2.0, 0), eye + Vector3(0, 1.0, 0)):
			room -= 4.0
		if room - absf(a) * 0.4 > best:
			best = room - absf(a) * 0.4
			turn = a
	return turn


## His entrance: low by the ground, up along him as the smoke becomes a body,
## and back behind Angada.
func film(cam: Camera3D, real: float) -> void:
	if not intro_on() or not is_instance_valid(_intro_for):
		return
	intro_t += real
	if level.champion != null: # a sub boss shows himself in the usual picture; a view of his own belongs to the boss of the level (Reddy, 1 Jan)
		return
	if entrance:
		return entrance.film(cam, intro_t)
	var b := _intro_for.position
	var home := cam.global_transform
	var from_h: Vector3 = ((level.hero.position - b) * Vector3(1, 0, 1)).normalized()
	if _film_for != _intro_for:
		_film_for = _intro_for
		_film_turn = _open_side(b, from_h)
	from_h = from_h.rotated(Vector3.UP, _film_turn)
	var side := from_h.cross(Vector3.UP)
	var k := smoothstep(0.0, 1.0, intro_t / (INTRO - 0.7))
	var near := 0.8 if level.plan.boss.leafy else 1.0
	var eye := b + from_h * lerpf(8.2, 6.8, k) * near + side * lerpf(2.2, 0.8, k)
	eye.y = maxf(level.height_at(eye.x, eye.z) + 0.5, b.y + lerpf(0.5, 1.5, k))
	var look := Transform3D(Basis(), eye).looking_at(b + Vector3(0, lerpf(1.9, 2.4, k), 0))
	var blend := smoothstep(INTRO - (1.6 if SliceViews.calm else 0.75), INTRO, intro_t)
	if SliceViews.calm and look.basis.z.angle_to(home.basis.z) > deg_to_rad(40.0): # too far to fly back: the picture closes, and opens on the fight
		blend = 0.0 if intro_t < INTRO else 1.0
		if intro_t >= INTRO:
			level.hud.fade_to(0.0, SliceViews.DIP * 1.6)
		elif intro_t >= INTRO - SliceViews.DIP and intro_t - real < INTRO - SliceViews.DIP:
			level.hud.fade_to(1.0, SliceViews.DIP)
	cam.global_transform = look.interpolate_with(home, blend)
	cam.fov = lerpf(46.0, 40.0, blend)
	if level.plan.boss.leafy and blend < 0.5: # the leaves open before him, as they do before Angada
		RenderingServer.global_shader_parameter_set("hero_chest", b + Vector3(0, 2.2, 0))
		RenderingServer.global_shader_parameter_set("hero_room", 2.6)
