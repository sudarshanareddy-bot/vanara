class_name SlicePieces
extends Node3D
## Puzzle pieces that stand anywhere in a level, as many as one likes ("pieces" in its file): stone plates, levers,
## mirrors and sun stones, false walls, black springs, smoke, windmills, gates, doors, blocks, boats, fires, bronze
## pillars, dry basins, dry river beds, roots that grow, chests, signs, dark places and caves. A piece, a camp or a story step can open others by their names
## ("opens"): a plate opens a gate, three sun stones open the lid over a spring, a beaten camp opens a chest.
##   {"kind", "id", "at": [x, z], "yaw": degrees, "opens": [names], "stay": seconds it holds on (-1: for good),
##    "needs": "all" or "one" of those that open it, and what else FIRST names for its kind}

const VEIL := """
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque;
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float gone = 0.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float n = texture(noise, wp.xy * 0.22 + wp.z * 0.13).r;
	float shimmer = smoothstep(0.80, 1.0, sin(wp.y * 2.2 + n * 9.0 - TIME * 1.1)) * 0.07; // whoever looks closely sees that it is not stone
	vec3 c = texture(rock, vec2(wp.x + wp.z, wp.y) * 0.32).rgb * 0.62;
	ALBEDO = c;
	ROUGHNESS = 0.95;
	float edge = smoothstep(0.10, 0.0, n - gone * 1.15 + 0.06) * step(0.001, gone);
	EMISSION = vec3(0.42, 0.22, 0.75) * shimmer + vec3(3.2, 1.7, 0.45) * edge;
	ALPHA = step(gone * 1.15 - 0.06, n) * (gone >= 1.0 ? 0.0 : 1.0);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
"""

const SPRING := """
shader_type spatial;
render_mode depth_draw_opaque;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float clean = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = texture(noise, p * 0.35 + vec2(TIME * 0.03, 0.0)).r;
	float b = texture(noise, p * 0.5 - vec2(0.0, TIME * 0.04)).r;
	float on = smoothstep(clean * 1.5 - 0.35, clean * 1.5, r + (a - 0.5) * 0.4); // it clears from its middle
	float net = 1.0 - smoothstep(0.02, 0.08, abs(a - b));
	vec3 foul = mix(vec3(0.02, 0.012, 0.03), vec3(0.16, 0.05, 0.22), net * 0.8);
	vec3 pure = mix(vec3(0.05, 0.30, 0.34), vec3(0.55, 0.85, 0.85), net * 0.5);
	ALBEDO = mix(pure, foul, on);
	EMISSION = mix(vec3(0.05, 0.22, 0.22), vec3(0.10, 0.02, 0.16) * net, on);
	ROUGHNESS = 0.12;
	ALPHA = smoothstep(1.0, 0.94, r);
}
"""


## What each kind has besides, and what it is when the file says nothing.
const FIRST := {
	"plate": {"stay": 0.0},
	"lever": {"stay": 0.0},
	"mirror": {"step": 45.0},
	"sunstone": {"stay": 25.0},
	"pillar": {"stay": 12.0},
	"mill": {"stay": 0.0},
	"fire": {"look": "campfire", "lit": false, "stay": -1.0},
	"veil": {"wide": 5.0, "stay": -1.0},
	"spring": {"stay": -1.0},
	"basin": {"stay": -1.0, "pours": 1, "secs": 2.6, "thirsty": false}, ## pours: clouds it takes, secs: how long each rains into it. thirsty: rain alone is lost, only running water fills it
	"bed": {"to": [], "wide": 3.0, "stay": -1.0, "pace": 6.0, "thirsty": false}, ## pace: metres a second the water runs
	"root": {"to": [], "high": 4.0, "stay": -1.0},
	"smoke": {"wide": 6.0, "deep": 3.0, "stay": 25.0},
	"gate": {"wide": 4.0, "stay": 0.0, "tall": 2.8, "when": []}, ## tall: from 6 on he cannot leap over it. when: facts that open it ("camp:bones")
	"door": {"wide": 3.0, "stay": 0.0, "tall": 2.8, "when": []},
	"lift": {"wide": 4.0, "deep": 4.0, "high": 8.0, "secs": 5.0, "stay": 0.0, "when": []}, ## a pillar that rises "high" metres with whoever stands on it. Nothing opens it: his weight does
	"block": {"wide": 4.0, "deep": 4.0, "high": 1.0, "up": 0.0, "roof": false},
	"boat": {"to": []},
	"chest": {"holds": {"hardwood": 2, "rope": 2, "iron": 1}},
	"sign": {"says": "The way"},
	"dark": {"wide": 10.0},
	"bay": {"far": 36.0, "wide": 40.0, "low": -5.5, "secs": 20.0},
	"beast": {"size": 1.0, "rings": 2, "blows": 2},
	"cave": {"wide": 13.5, "high": 9.5, "door": 6.0, "tall": 5.0, "walls": true},
}
const ALL := {"id": "", "kind": "", "at": [0, 0], "yaw": 180.0, "opens": [], "needs": "all"}
const SIGNS := ["plate", "lever", "sunstone", "pillar", "mill", "fire", "spring", "basin", "bed", "bay", "beast", "lift"] ## these can open others
const OPENED := ["gate", "door", "fire", "spring", "chest", "basin", "bed", "root", "lift"] ## these can be opened by others
const PILLAR_R := 2.8 ## so near lightning must strike a bronze pillar


var lv: SliceLevel
var list: Array = [] ## of dictionaries: d (as in the file), id, kind, at, yaw, on, and what its kind needs
var cave: SliceCaveMouth ## the first cave
var tide: SliceBay ## the Ocean moves the water of a whole bay (bay.gd)
var ghost := false ## only shapes to be looked at: nothing here is solid
var _named := {}
var _from := {} ## name -> names of those that open it
var _roused := {}


func setup(level: SliceLevel) -> void:
	lv = level
	tide = SliceBay.new(self)
	for q in lv.plan.d.pieces:
		_add(q)
	for x: Dictionary in lv.plan.d.pieces + lv.plan.d.camps + lv.plan.d.extras + lv.missions.map(func(m): return m.d):
		for to in x.get("opens", []):
			if not _from.has(to):
				_from[to] = []
			_from[to].append(x.id)


## One piece as a shape, for the level builder.
static func shape(level: SliceLevel, q: Dictionary) -> SlicePieces:
	var s := SlicePieces.new()
	s.lv = level
	s.ghost = true
	s._add(q)
	return s


static func filled(q: Dictionary) -> Dictionary:
	return SlicePlan.filled(SlicePlan.filled(q, FIRST.get(q.kind, {})), ALL)


func _add(q: Dictionary) -> void:
	var d := filled(q)
	if not FIRST.has(d.kind):
		return
	var at := lv.ground(d.at) if not ghost else Vector3.ZERO
	var p := {"d": d, "id": d.id, "kind": d.kind, "at": at, "yaw": deg_to_rad(d.yaw), "on": false, "held": 0.0, "asked": false}
	var hub := _hub(at)
	hub.rotation.y = p.yaw if not ghost else 0.0
	p.hub = hub
	call("_make_" + d.kind, p, hub, d)
	list.append(p)
	if d.id != "":
		_named[d.id] = p


func of(id: String) -> Dictionary:
	return _named.get(id, {})


func all(kind: String) -> Array:
	return list.filter(func(p): return p.kind == kind)


## Is this piece on, this camp beaten, this step done?
func is_on(id: String) -> bool:
	return _named[id].on if _named.has(id) else lv.is_done(id)


## Has all that opens it (or one of them, if one is enough) been done?
func asked(id: String, needs := "all") -> bool:
	var by: Array = _from.get(id, [])
	if by.is_empty():
		return false
	return by.any(is_on) if needs == "one" else by.all(is_on)


## Where the pieces stand that this still waits for.
func missing(id: String) -> Array:
	var out: Array = _from.get(id, []).filter(func(q): return _named.has(q) and not _named[q].on).map(func(q): return _named[q].at)
	for x in lv.extras: # and mechanics of this level alone
		if x.id in _from.get(id, []) and not x.on:
			out.append(x.sign_at())
	return out


## Does something open this? Then nobody else can.
func bound(p: Dictionary) -> bool:
	return _from.has(p.id) or not p.d.get("when", []).is_empty()


func _solid_box(p: Dictionary, half: Vector2, y0: float, y1: float, off := Vector3.ZERO) -> Object:
	if ghost:
		return null
	var c: Vector3 = p.at + off.rotated(Vector3.UP, p.yaw)
	return lv.world.add_box(Vector2(c.x, c.z), half, p.yaw, p.at.y + y0, p.at.y + y1)


func _paint(code: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = code
	m.set_shader_parameter("noise", SliceArena._smoke())
	return m


func _solid(c: Color, metal := 0.0, rough := 0.85, shine := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metal
	m.roughness = rough
	if shine > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = shine
	return m


func _part(on: Node3D, mesh: Mesh, m: Material, at := Vector3.ZERO, turn := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = m
	n.position = at
	n.rotation = turn
	on.add_child(n)
	return n


func _box(x: float, y: float, z: float) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(x, y, z)
	return b


func _rod(r: float, high: float, top := -1.0, sides := 12) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.bottom_radius = r
	c.top_radius = r if top < 0.0 else top
	c.height = high
	c.radial_segments = sides
	c.rings = 1
	return c


func _hub(at: Vector3) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.position = at
	return n


const WOOD := Color(0.30, 0.19, 0.11)
const ROCK := Color(0.50, 0.46, 0.40)
const BRONZE := Color(0.80, 0.52, 0.20)


# ------------------------------------------------------------------ how each is made
func _make_plate(p: Dictionary, n: Node3D, _d: Dictionary) -> void:
	_part(n, _rod(1.25, 0.12, 1.2, 8), _solid(ROCK.darkened(0.25)), Vector3(0, 0.03, 0))
	p.node = _part(n, _rod(0.95, 0.2, 0.9, 8), _solid(BRONZE, 0.6, 0.45, 0.05), Vector3(0, 0.12, 0))
	p.low = 0.0


func _make_lever(p: Dictionary, n: Node3D, _d: Dictionary) -> void:
	_part(n, _rod(0.55, 0.5, 0.42, 6), _solid(ROCK), Vector3(0, 0.22, 0))
	var arm := Node3D.new()
	arm.position.y = 0.45
	n.add_child(arm)
	_part(arm, _rod(0.07, 1.3), _solid(WOOD.lightened(0.12)), Vector3(0, 0.6, 0))
	var knob := SphereMesh.new()
	knob.radius = 0.15
	knob.height = 0.3
	_part(arm, knob, _solid(BRONZE, 0.8, 0.3, 0.1), Vector3(0, 1.28, 0))
	arm.rotation.x = -0.6
	p.arm = arm
	p.pulled = false
	_solid_box(p, Vector2(0.4, 0.4), -0.5, 0.45)


func _make_mirror(p: Dictionary, n: Node3D, _d: Dictionary) -> void:
	n.rotation.y = 0.0
	_part(n, _rod(0.42, 0.25, 0.34), _solid(ROCK), Vector3(0, 0.12, 0))
	_part(n, _rod(0.07, 1.1), _solid(BRONZE.darkened(0.3), 0.7, 0.4), Vector3(0, 0.6, 0))
	var head := Node3D.new()
	head.position.y = 1.45
	n.add_child(head)
	_part(head, _rod(0.78, 0.08, 0.78, 28), _solid(BRONZE.darkened(0.25), 0.8, 0.35), Vector3(0, 0, -0.03), Vector3(PI / 2, 0, 0))
	var face := _part(head, _rod(0.68, 0.05, 0.68, 28), _solid(Color(1.0, 0.86, 0.55), 1.0, 0.08, 0.12), Vector3(0, 0, 0.03), Vector3(PI / 2, 0, 0))
	for i in 12: # rays round its rim
		var a := TAU * i / 12.0
		_part(head, _rod(0.06, 0.24, 0.0, 4), _solid(BRONZE, 0.8, 0.35), Vector3(sin(a), cos(a), 0) * 0.88, Vector3(0, 0, -a))
	head.rotation.y = p.yaw
	p.node = head
	p.face = face.material_override
	p.glow = 0.0


func _make_veil(p: Dictionary, wall: Node3D, d: Dictionary) -> void:
	var mat := _paint(VEIL)
	mat.set_shader_parameter("rock", lv._tex("mossy_rock/mossy_rock_diff_1k.jpg"))
	for i in int(d.wide / 0.9) + 1: # it looks like fallen rock
		var x := -float(d.wide) * 0.5 + i * 0.9
		var r := _part(wall, SliceBoulders.models()[i % 5], mat, Vector3(x, 0.7 + 0.35 * sin(i * 2.1), 0.2 * cos(i * 1.7)), Vector3(i * 0.7, i * 1.9, i * 0.4))
		r.scale = Vector3(0.95, 1.65 + 0.3 * sin(i * 3.3), 0.9)
		r.set_meta("dressed", true)
	p.merge({"mat": mat, "box": null, "gone": 0.0, "back": 0.0, "goes": false})
	_wall_up(p)


func _make_spring(p: Dictionary, basin: Node3D, _d: Dictionary) -> void:
	var ring := TorusMesh.new()
	ring.inner_radius = 1.25
	ring.outer_radius = 1.75
	ring.rings = 14
	ring.ring_segments = 5
	_part(basin, ring, _solid(ROCK), Vector3(0, 0.22, 0))
	var pool := PlaneMesh.new()
	pool.size = Vector2(2.9, 2.9)
	var w := _paint(SPRING)
	_part(basin, pool, w, Vector3(0, 0.30, 0)).set_meta("dressed", true)
	p.merge({"mat": w, "clean": 0.0, "goes": false, "back": 0.0, "puff": 0.0, "lid": 0.0})
	if not ghost and _opened_by_somebody(p.id): # what waits for others lies under a stone
		p.cover = _part(basin, _rod(1.7, 0.32, 1.6, 10), _solid(ROCK.darkened(0.15)), Vector3(0, 0.48, 0))


func _opened_by_somebody(id: String) -> bool:
	return id != "" and (lv.plan.d.pieces + lv.plan.d.camps + lv.plan.d.tasks).any(func(x): return x is Dictionary and id in x.get("opens", []))


func _make_sunstone(p: Dictionary, pillar: Node3D, _d: Dictionary) -> void:
	_part(pillar, _rod(0.55, 0.9, 0.42, 6), _solid(ROCK), Vector3(0, 0.45, 0))
	var gem := SphereMesh.new()
	gem.radius = 0.42
	gem.height = 1.1
	gem.radial_segments = 6
	gem.rings = 2
	var glass := _solid(Color(0.24, 0.14, 0.08), 0.2, 0.15, 0.05)
	var g := _part(pillar, gem, glass, Vector3(0, 1.5, 0))
	var l := SliceGlory.shine(pillar, Vector3(0, 2.0, 0), Color(1.0, 0.75, 0.36), 0.0, 20.0, true)
	p.merge({"gem": g, "mat": glass, "light": l, "lit": 0.0})


func _make_pillar(p: Dictionary, n: Node3D, _d: Dictionary) -> void:
	_part(n, _rod(0.75, 0.4, 0.65, 8), _solid(ROCK), Vector3(0, 0.15, 0))
	p.mat = _solid(BRONZE.darkened(0.15), 0.8, 0.35, 0.02)
	_part(n, _rod(0.3, 3.0, 0.24, 10), p.mat, Vector3(0, 1.8, 0))
	for y in [0.7, 1.8, 2.9]:
		_part(n, _rod(0.4, 0.16, 0.4, 10), p.mat, Vector3(0, y, 0))
	_part(n, _rod(0.34, 0.6, 0.02, 6), p.mat, Vector3(0, 3.6, 0))
	p.charge = 0.0
	_solid_box(p, Vector2(0.4, 0.4), -1.0, 3.3)


func _make_fire(p: Dictionary, n: Node3D, d: Dictionary) -> void:
	var dark := _solid(Color(0.13, 0.08, 0.05))
	var up := 0.35
	match d.look:
		"torch":
			up = 1.75
			_part(n, _rod(0.07, 1.7), _solid(WOOD), Vector3(0, 0.85, 0))
			_part(n, _rod(0.1, 0.3, 0.19, 8), dark, Vector3(0, 1.65, 0))
		"basket":
			up = 1.15
			for i in 3:
				var a := TAU * i / 3.0
				_part(n, _rod(0.05, 1.1), _solid(BRONZE.darkened(0.5), 0.7, 0.5), Vector3(cos(a) * 0.3, 0.5, sin(a) * 0.3))
			_part(n, _rod(0.28, 0.35, 0.5, 8), _solid(BRONZE.darkened(0.5), 0.7, 0.5), Vector3(0, 1.05, 0))
		_:
			for i in 5:
				var a := TAU * i / 5.0
				_part(n, _rod(0.08, 0.8), dark, Vector3(cos(a) * 0.32, 0.2, sin(a) * 0.32), Vector3(sin(a) * 0.9, 0, -cos(a) * 0.9) * -1.0)
			for i in 7:
				var a := TAU * i / 7.0
				_part(n, SliceBoulders.models()[i % 5], _solid(ROCK.darkened(0.3)), Vector3(cos(a), 0.05, sin(a)) * 0.75).scale = Vector3.ONE * 0.2
	p.up = up
	p.burns = false
	if d.lit:
		_kindle(p, true)


func _kindle(p: Dictionary, quiet := false) -> void:
	p.burns = true
	if not is_instance_valid(p.get("flame")):
		p.flame = SliceFx.fire(0.32 if p.d.look == "torch" else 0.55)
		p.hub.add_child(p.flame)
		p.flame.position.y = p.up
	if not quiet:
		lv.audio.play_at("bolt", p.at, -6.0, 0.7)


func _make_smoke(p: Dictionary, n: Node3D, d: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var fog := SliceFx.billboard_mat(SliceFx.smoke_tex(), false)
	fog.albedo_color = Color(0.13, 0.11, 0.14, 0.86)
	fog.vertex_color_use_as_albedo = false
	p.puffs = []
	for i in clampi(int(d.wide * d.deep * 2.0), 8, 60):
		var at: Vector3 = p.at + Vector3(rng.randf_range(-1, 1) * d.wide, 0, rng.randf_range(-1, 1) * d.deep).rotated(Vector3.UP, p.yaw)
		at.y = (lv.height_at(at.x, at.z) if not ghost else 0.0) + rng.randf_range(0.7, 2.6)
		var q := MeshInstance3D.new()
		q.mesh = SliceGlory.quad(rng.randf_range(2.6, 4.2))
		q.material_override = fog
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q.set_meta("dressed", true)
		add_child(q)
		q.position = at
		p.puffs.append({"at": at, "node": q, "v": Vector3.ZERO, "back": 0.0, "k": 1.0, "luck": rng.randf() * TAU})


func _make_mill(p: Dictionary, tower: Node3D, _d: Dictionary) -> void:
	_part(tower, _rod(1.7, 5.2, 1.15, 8), _solid(Color(0.66, 0.56, 0.42)), Vector3(0, 2.6, 0))
	_part(tower, _rod(1.75, 0.35, 1.75, 8), _solid(ROCK), Vector3(0, 0.15, 0))
	_part(tower, _rod(1.55, 1.5, 0.05, 8), _solid(Color(0.42, 0.18, 0.10)), Vector3(0, 5.9, 0))
	_part(tower, _box(0.95, 1.7, 0.2), _solid(WOOD), Vector3(0, 0.95, 1.55))
	_part(tower, _rod(0.14, 1.4), _solid(WOOD), Vector3(0, 4.7, 1.5), Vector3(PI / 2, 0, 0))
	var wheel := Node3D.new()
	wheel.position = Vector3(0, 4.7, 2.15)
	tower.add_child(wheel)
	_part(wheel, _rod(0.3, 0.3), _solid(BRONZE, 0.6, 0.4), Vector3.ZERO, Vector3(PI / 2, 0, 0))
	for i in 4:
		var arm := Node3D.new()
		arm.rotation.z = TAU * i / 4.0
		wheel.add_child(arm)
		_part(arm, _box(0.13, 3.1, 0.1), _solid(WOOD), Vector3(0, 1.6, 0))
		_part(arm, _box(0.95, 2.3, 0.04), _solid([Color(0.86, 0.78, 0.62), Color(0.80, 0.42, 0.16)][i % 2]), Vector3(0.5, 1.9, 0.02), Vector3(0, 0.25, 0))
		for j in 4:
			_part(arm, _box(1.0, 0.05, 0.07), _solid(WOOD), Vector3(0.5, 0.95 + j * 0.62, 0.05), Vector3(0, 0.25, 0))
	_solid_box(p, Vector2(1.45, 1.45), -1.0, 5.4)
	p.wheel = wheel
	p.spin = 0.0


## A stone bowl that Varuna's rain fills. When it runs over it fills or opens what it leads to.
func _make_basin(p: Dictionary, n: Node3D, _d: Dictionary) -> void:
	_part(n, _rod(1.5, 0.75, 1.75, 12), _solid(ROCK), Vector3(0, 0.3, 0))
	_part(n, _rod(1.5, 0.05, 1.5, 12), _solid(Color(0.30, 0.22, 0.15)), Vector3(0, 0.67, 0))
	for i in 12:
		var a := TAU * i / 12.0
		_part(n, _box(0.95, 0.34, 0.3), _solid(ROCK.darkened(0.12 * (i % 2))), Vector3(cos(a) * 1.72, 0.76, sin(a) * 1.72), Vector3(0, PI / 2 - a, 0))
	p.mat = SliceDownpour.water()
	p.node = _part(n, _rod(1.55, 0.04, 1.55, 20), p.mat, Vector3(0, 0.68, 0))
	p.node.visible = false
	p.merge({"full": 0.0, "goes": false, "wet": 0.0, "cap": 0.0})
	if _d.stay >= 0.0: # cracked: the sooner it is empty, the more cracks, and each has a dark wet foot
		var n_cracks := clampi(roundi(24.0 / maxf(_d.stay, 1.0)), 1, 5)
		for i in n_cracks:
			var a := -PI / 2 + (i - (n_cracks - 1) * 0.5) * 0.5
			_part(n, _box(0.05, 0.62, 0.06), _solid(Color(0.10, 0.08, 0.06)), Vector3(cos(a) * 1.83, 0.55, sin(a) * 1.83), Vector3(0, PI / 2 - a, 0.18 - 0.36 * (i % 2)))
			_part(n, _rod(0.34, 0.02, 0.38, 14), _solid(Color(0.17, 0.12, 0.09), 0.0, 0.55), Vector3(cos(a) * 2.1, 0.03, sin(a) * 2.1))
	_solid_box(p, Vector2(1.6, 1.6), -0.5, 0.7)


## The bed of a dead stream from `at` to `to`: cracked mud, and water when it rains there or a basin runs over into it.
func _make_bed(p: Dictionary, n: Node3D, d: Dictionary) -> void:
	n.rotation.y = 0.0
	var to := _far_end(p)
	p.end = to
	_part(n, _strip(p, to, d.wide, 0.06), _paint(SliceDownpour.DRY)).set_meta("dressed", true)
	p.mat = SliceDownpour.water()
	p.node = _part(n, _strip(p, to, d.wide * 0.86, 0.13), p.mat)
	p.node.set_meta("dressed", true)
	p.mat.set_shader_parameter("long", maxf(to.length(), 1.0))
	p.merge({"full": 0.0, "goes": false, "wet": 0.0})


## Where its other end lies, seen from the piece.
func _far_end(p: Dictionary) -> Vector3:
	var to: Array = p.d.to
	if to.size() < 2:
		return Vector3(0, 0, 8)
	return lv.ground(to) - lv.ground(p.d.at)


## A band along the ground from the piece to `to`.
func _strip(p: Dictionary, to: Vector3, wide: float, over: float) -> ArrayMesh:
	var from := lv.ground(p.d.at)
	var flat := Vector3(to.x, 0, to.z)
	var side := flat.normalized().cross(Vector3.UP)
	var n := maxi(2, int(flat.length() / 0.4))
	var st := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	for i in n + 1:
		var k := float(i) / n
		for j in 7:
			var s := (j / 6.0 - 0.5) * wide * (1.0 + 0.16 * sin(k * flat.length() * 0.9))
			var q := flat * k + side * s
			var y := lv.height_at(from.x + q.x, from.z + q.z)
			var top := y
			for near in [flat.normalized() * 0.6, flat.normalized() * -0.6, flat.normalized() * 1.0, flat.normalized() * -1.0, side * 0.5, side * -0.5]: # down a cliff it falls before the rock, not through it
				top = maxf(top, lv.height_at(from.x + q.x + near.x, from.z + q.z + near.z))
			st.append(Vector3(q.x, (top if top - y > 0.35 else y) - from.y + over, q.z))
			uv.append(Vector2(j / 6.0, k * flat.length()))
			if i < n and j < 6:
				var v := i * 7 + j
				ix.append_array([v, v + 1, v + 7, v + 1, v + 8, v + 7])
	return SliceAim._mesh(st, uv, ix)


## A dry root. In the rain it grows from here to `to`, `high` metres up at that end: a way up, or across.
func _make_root(p: Dictionary, n: Node3D, d: Dictionary) -> void:
	n.rotation.y = 0.0
	var end := _far_end(p)
	end.y += d.high
	var from := Vector3(0, 0.1, 0)
	var steps := maxi(3, int(end.length() / 0.7))
	var bark := _solid(Color(0.26, 0.17, 0.10), 0.0, 0.95)
	var green := _solid(Color(0.20, 0.42, 0.12), 0.0, 0.8)
	var lie := func(k: float) -> Vector3: return from.lerp(end, k) + Vector3.UP * 0.35 * sin(k * PI) * minf(1.0, end.length() / 8.0)
	_part(n, _rod(0.5, 0.7, 0.12, 7), bark, Vector3(0, 0.25, 0)) # the stump that waits
	p.bits = []
	p.steps = []
	var yaw := atan2(end.x, end.z)
	var side := Vector3(cos(yaw), 0, -sin(yaw))
	for i in steps:
		var a: Vector3 = lie.call(float(i) / steps)
		var b: Vector3 = lie.call(float(i + 1) / steps)
		var bit := Node3D.new()
		n.add_child(bit)
		bit.position = (a + b) * 0.5
		bit.basis = Basis.looking_at((b - a).normalized(), Vector3.UP if absf((b - a).normalized().y) < 0.95 else side)
		for s in 3: # three strands wound round each other
			var turn := i * 0.8 + TAU * s / 3.0
			_part(bit, _rod(0.27 - 0.08 * float(i) / steps, a.distance_to(b) * 1.25, -1.0, 6), bark, Vector3(cos(turn) * 0.34, sin(turn) * 0.12 - 0.12, 0), Vector3(PI / 2, 0, 0))
		for s in [-1.0, 1.0]:
			var l := _part(bit, SliceDownpour.tuft(), green, Vector3(s * 0.5, 0.0, 0), Vector3(0, i * 1.3, -s * 0.8))
			l.scale = Vector3.ONE * (0.4 + 0.15 * sin(i * 2.3))
		bit.scale = Vector3.ONE * 0.02
		bit.visible = ghost
		if ghost:
			bit.scale = Vector3.ONE
		p.bits.append(bit)
		p.steps.append([(a + b) * 0.5, a.distance_to(b)])
	p.merge({"grown": 0.0, "goes": false, "boxes": [], "turn": yaw})


## A gate of beams between two posts, that sinks into the ground.
func _make_bay(_p: Dictionary, _n: Node3D, _d: Dictionary) -> void:
	pass


func _make_beast(p: Dictionary, n: Node3D, _d: Dictionary) -> void:
	SliceBay.make(self, p, n)


func _make_gate(p: Dictionary, frame: Node3D, d: Dictionary) -> void:
	var gate := _posts(p, frame, d)
	var wide: float = d.wide
	for i in int(wide / 0.42) + 1:
		_part(gate, _box(0.16, d.tall, 0.16), _solid(WOOD), Vector3(-wide * 0.5 + 0.1 + i * 0.42, d.tall * 0.5, 0))
	for y in [0.6, d.tall - 0.7] if d.tall < 4.0 else [0.6, d.tall * 0.5, d.tall - 0.7]:
		_part(gate, _box(wide, 0.18, 0.24), _solid(BRONZE.darkened(0.2), 0.7, 0.4), Vector3(0, y, 0))


## The same of one great stone.
func _make_door(p: Dictionary, frame: Node3D, d: Dictionary) -> void:
	var gate := _posts(p, frame, d)
	_part(gate, _box(d.wide, d.tall + 0.1, 0.42), _solid(ROCK.darkened(0.12)), Vector3(0, d.tall * 0.5 + 0.05, 0))
	for s in [-1.0, 1.0]:
		_part(gate, _rod(0.5, 0.06, 0.5, 20), _solid(BRONZE.darkened(0.15), 0.7, 0.4), Vector3(0, 1.6, s * 0.22), Vector3(PI / 2, 0, 0))


func _posts(p: Dictionary, frame: Node3D, d: Dictionary) -> Node3D:
	for s in [-1.0, 1.0]:
		var x: float = s * (d.wide * 0.5 + 0.35)
		_part(frame, _box(0.7, d.tall + 0.8, 0.8), _solid(ROCK), Vector3(x, d.tall * 0.5 + 0.2, 0))
		_part(frame, _box(0.9, 0.25, 1.0), _solid(BRONZE, 0.7, 0.4), Vector3(x, d.tall + 0.65, 0))
		_solid_box(p, Vector2(0.35, 0.4), -1.0, d.tall + 0.6, Vector3(x, 0, 0))
	var gate := Node3D.new()
	frame.add_child(gate)
	p.gate = gate
	p.up = 0.0
	p.box = _solid_box(p, Vector2(d.wide * 0.5, 0.25), -1.0, d.tall)
	return gate


## A tall gate that is shut gives no hold: who could climb it would never need to open it.
func smooth(at: Vector3) -> bool:
	for p in list:
		if p.kind in ["gate", "door"] and p.d.tall >= 4.0 and p.up < 0.6 and at.distance_to(Vector3(p.at.x, at.y, p.at.z)) < p.d.wide * 0.5 + 5.5:
			return true
	return false


## No tree so near a tall gate that he could leap over it from its crown.
static func no_trees(plan: SlicePlan, x: float, z: float) -> bool:
	return plan.d.pieces.any(func(q): return q.get("tall", 0.0) >= 4.0 and Vector2(x - q.at[0], z - q.at[1]).length() < q.get("wide", 4.0) * 0.5 + 12.0)


## A square pillar that comes out of the earth and carries whoever stands on it.
func _make_lift(p: Dictionary, n: Node3D, d: Dictionary) -> void:
	var up := Node3D.new()
	n.add_child(up)
	p.node = up
	p.up = 0.0
	p.top = p.at.y + 0.3
	_part(up, _box(d.wide, d.high + 1.0, d.deep), _solid(ROCK), Vector3(0, 0.3 - (d.high + 1.0) * 0.5, 0))
	_part(up, _box(d.wide + 0.3, 0.3, d.deep + 0.3), _solid(BRONZE, 0.7, 0.4), Vector3(0, 0.12, 0))
	p.box = _solid_box(p, Vector2(d.wide, d.deep) * 0.5, -1.0, 0.3)


func _tick_lift(p: Dictionary, dt: float) -> void:
	var on := [lv.hero] + lv.allies.bodies() + lv.demons
	on = on.filter(func(a): return is_instance_valid(a) and absf(a.position.y - p.top) < 0.35 and absf(p.box.local(a.position).x) < p.d.wide * 0.5 and absf(p.box.local(a.position).y) < p.d.deep * 0.5)
	_hold(p, p.asked if bound(p) else lv.hero in on and lv.hero.mover.state == "ground", dt)
	var want := 1.0 if p.on else 0.0
	if p.up != want and (p.up == 0.0 or p.up == 1.0):
		lv.audio.play_at("slam", p.at, -4.0, 0.6)
	p.up = move_toward(p.up, want, dt / maxf(p.d.secs, 0.5))
	var top: float = p.at.y + 0.3 + p.d.high * smoothstep(0.0, 1.0, p.up)
	for a in on: # they go up and down with it, and leap off it as from any ground
		if a == lv.hero:
			if a.mover.state != "ground":
				continue
			a.mover.pos.y = top
		a.position.y = top
	p.top = top
	p.box.y1 = top
	p.node.position.y = top - p.at.y - 0.3


## What a save keeps of every piece that has a name: a lever stays pulled, a mirror turned, a gate open.
const KEPT := ["held", "pulled", "yaw", "lid", "clean", "back", "goes", "full", "cap", "grown", "up", "lit", "charge", "empty"]


func memory() -> Dictionary:
	var out := {}
	for p in list:
		if p.id != "":
			var m := {"burns": p.get("burns", false)}
			for k in KEPT:
				if p.has(k) and (p[k] is bool or p[k] is float or p[k] is int):
					m[k] = clampf(p[k], -1e9, 1e9) if p[k] is float else p[k] # a file cannot hold "for ever"
			out[p.id] = m
	return out


func recall(m: Dictionary) -> void:
	for id in m:
		var p := of(id)
		if p.is_empty() or not m[id] is Dictionary:
			continue
		for k in KEPT:
			if m[id].has(k) and p.has(k):
				p[k] = m[id][k]
		if p.kind == "fire" and m[id].get("burns", false) != p.burns:
			if p.burns:
				p.burns = false
				p.flame.queue_free()
			else:
				_kindle(p, true)


## A block of cut stone to stand on, on the ground or hanging above it.
func _make_block(p: Dictionary, n: Node3D, d: Dictionary) -> void:
	var stone := StandardMaterial3D.new()
	stone.albedo_texture = lv._tex("mossy_rock/mossy_rock_diff_1k.jpg")
	stone.albedo_color = Color(0.92, 0.86, 0.76)
	stone.uv1_triplanar = true
	stone.uv1_world_triplanar = true
	stone.uv1_scale = Vector3.ONE * 0.4
	stone.roughness = 0.95
	var low: float = d.up - (0.6 if d.up <= 0.0 else 0.0) # one on the ground goes a little into it
	p.parts = [_part(n, _box(d.wide, d.up + d.high - low, d.deep), stone, Vector3(0, (d.up + d.high + low) * 0.5, 0)),
		_part(n, _box(d.wide + 0.14, 0.14, d.deep + 0.14), _solid(ROCK.darkened(0.22), 0.0, 1.0), Vector3(0, d.up + d.high - 0.06, 0))]
	p.box = _solid_box(p, Vector2(d.wide, d.deep) * 0.5, low, d.up + d.high)


func _make_boat(p: Dictionary, n: Node3D, d: Dictionary) -> void:
	var a := Vector2(d.at[0], d.at[1])
	var b := Vector2(d.to[0], d.to[1]) if d.to else a + Vector2(sin(p.yaw), cos(p.yaw)) * 20.0
	if not ghost:
		n.position.y = SliceCountry.WATER
	p.yaw = atan2(b.x - a.x, b.y - a.y)
	n.rotation.y = p.yaw
	var hull := _part(n, SliceProps._hull(5.6, 2.1, 0.75), _solid(WOOD.lightened(0.08)), Vector3(0, -0.12, 0), Vector3(0, PI / 2, 0))
	hull.name = "Hull"
	_part(n, _box(1.5, 0.08, 3.6), _solid(Color(0.48, 0.33, 0.20)), Vector3(0, 0.30, 0))
	_part(n, _rod(0.09, 4.4, 0.06), _solid(WOOD), Vector3(0, 2.4, 0.5))
	_part(n, _rod(0.06, 2.7), _solid(WOOD), Vector3(0, 4.0, 0.5), Vector3(0, 0, PI / 2))
	var sail := SurfaceTool.new() # it fills when the wind comes
	sail.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 8
	for j in N + 1:
		for i in N + 1:
			var u := float(i) / N
			var v := float(j) / N
			sail.set_uv(Vector2(u, v))
			sail.add_vertex(Vector3((u - 0.5) * lerpf(2.5, 2.1, v), 4.0 - v * 2.7, 0.0))
	for j in N:
		for i in N:
			var k := j * (N + 1) + i
			for x in [k, k + 1, k + N + 1, k + 1, k + N + 2, k + N + 1]:
				sail.add_index(x)
	sail.generate_normals()
	var cloth := _paint("shader_type spatial;\nrender_mode cull_disabled;\nuniform sampler2D noise;\nuniform float full = 0.0;\nvoid vertex() {\n\tfloat s = sin(UV.x * 3.1416) * sin(UV.y * 3.1416);\n\tVERTEX.z += s * (0.12 + 0.75 * full) + sin(TIME * (3.0 + full * 6.0) + UV.y * 5.0 + UV.x * 3.0) * 0.05 * (1.0 - UV.y * 0.3);\n}\nvoid fragment() {\n\tfloat stripe = step(0.5, fract(UV.x * 3.5));\n\tALBEDO = mix(vec3(0.72, 0.62, 0.42), vec3(0.66, 0.17, 0.05), stripe) * (0.85 + 0.15 * sin(UV.y * 40.0));\n\tROUGHNESS = 0.95;\n\tBACKLIGHT = ALBEDO * 0.4;\n}")
	var s := _part(n, sail.commit(), cloth, Vector3(0, 0, 0.56))
	s.set_meta("dressed", true)
	p.merge({"node": n, "a": a, "b": b, "k": 0.0, "v": 0.0, "idle": 0.0, "sail": cloth, "full": 0.0})
	if not ghost:
		p.box = lv.world.add_box(a, Vector2(0.8, 2.1), p.yaw, SliceCountry.WATER - 0.4, SliceCountry.WATER + 0.36)


func _make_chest(p: Dictionary, n: Node3D, _d: Dictionary) -> void:
	var wood := _solid(WOOD.lightened(0.1))
	var band := _solid(BRONZE, 0.75, 0.35, 0.04)
	_part(n, _box(1.3, 0.6, 0.8), wood, Vector3(0, 0.35, 0))
	var lid := Node3D.new()
	lid.position = Vector3(0, 0.65, -0.4)
	n.add_child(lid)
	_part(lid, _rod(0.4, 1.3, 0.4, 12), wood, Vector3(0, 0, 0.4), Vector3(0, 0, PI / 2))
	for x in [-0.45, 0.45]:
		_part(n, _box(0.12, 0.64, 0.86), band, Vector3(x, 0.35, 0))
		_part(lid, _rod(0.43, 0.12, 0.43, 12), band, Vector3(x, 0, 0.4), Vector3(0, 0, PI / 2))
	_part(lid, _box(0.24, 0.3, 0.1), band, Vector3(0, -0.02, 0.84))
	p.lid = lid
	p.empty = false
	_solid_box(p, Vector2(0.65, 0.4), -0.5, 0.95)


func _make_sign(p: Dictionary, n: Node3D, d: Dictionary) -> void:
	if ghost:
		_part(n, _rod(0.08, 2.4), _solid(WOOD), Vector3(0, 1.2, 0))
		return
	SliceCaveMouth.sign_to(self, lv, d.at, [d.at[0] + sin(p.yaw), d.at[1] + cos(p.yaw)], d.says)


func _make_dark(_p: Dictionary, _n: Node3D, _d: Dictionary) -> void:
	pass # it is felt, not seen


func _make_cave(p: Dictionary, _n: Node3D, d: Dictionary) -> void:
	if ghost:
		var hill := SphereMesh.new()
		hill.radius = d.wide
		hill.height = d.high * 2.0
		_part(_n, hill, _solid(ROCK))
		return
	var c := SliceCaveMouth.new()
	add_child(c)
	c.build(lv, {"at": d.at, "r": d.wide, "high": d.high, "yaw": d.yaw, "wide": d.door, "tall": d.tall})
	p.cave = c
	if cave == null:
		cave = c
	if d.walls: # where no steep land stands behind it, the rock itself holds him
		var many := int(TAU * d.wide / 1.8)
		var open_: float = asin(clampf((d.door * 0.5 + 0.6) / d.wide, 0.0, 1.0))
		for i in many:
			var a := TAU * i / many
			if absf(wrapf(a, -PI, PI)) > open_:
				var off: Vector3 = Vector3(sin(a), 0, cos(a)).rotated(Vector3.UP, p.yaw) * (d.wide + 0.5)
				lv.world.add_box(Vector2(p.at.x + off.x, p.at.z + off.z), Vector2(1.1, 0.8), p.yaw + a, p.at.y - 1.0, p.at.y + d.high * 0.6)


func _wall_up(p: Dictionary) -> void:
	p.box = _solid_box(p, Vector2(p.d.wide * 0.5 + 0.3, 0.55), -1.0, 3.0)
	p.gone = 0.0
	p.goes = false
	p.mat.set_shader_parameter("gone", 0.0)
	p.hub.visible = true


# ------------------------------------------------------------------ what the powers do to them
## Is there a mirror in the way of this light? {far, way, who}
func mirror_on(from: Vector3, way: Vector3, far: float, but: Object = null) -> Dictionary:
	var out := {}
	for m in all("mirror") + all("sunstone"):
		var stone: bool = m.kind == "sunstone"
		var who: Object = m.gem if stone else m.node
		var to: Vector3 = (m.at - from) * Vector3(1, 0, 1)
		var along := to.dot(way)
		if who == but or along < 0.6 or along > minf(far + 0.8, out.get("far", INF)) or absf(m.at.y + 1.35 - from.y) > 2.2:
			continue
		if (to - way * along).length() < (0.7 if stone else 0.85):
			out = {"far": along, "way": Vector3.ZERO if stone else Vector3(sin(m.yaw), 0, cos(m.yaw)), "who": who}
	return out


## Does a false wall stop the light here?
func veiled(p: Vector3) -> bool:
	return all("veil").any(func(v): return v.box != null and p.y < v.box.y1 and p.y > v.box.y0 and _near_veil(v, p, 0.6))


func _near_veil(v: Dictionary, p: Vector3, more: float) -> bool:
	var q := (Vector2(p.x - v.at.x, p.z - v.at.z)).rotated(v.yaw).abs()
	return q.x < v.d.wide * 0.5 + 0.3 + more and q.y < 0.55 + more


## Nothing solid between a light and this piece? The piece itself does not count.
func _shines_on(from: Vector3, p: Vector3, free: float) -> bool:
	var a := from + Vector3(0, 1.2, 0)
	var way := p + Vector3(0, 1.3, 0) - a
	var far := way.length() - free
	var s := 0.4
	while s < far:
		if lv.world.solid(a + way.normalized() * s):
			return false
		s += 0.35
	return true


## Surya's light went along `path` and shines at `at`, so far as `r`.
func lit(path: Array, at: Vector3, r: float) -> void:
	var along := func(p: Vector3, near: float) -> bool:
		for i in path.size() - 1:
			var c := Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(path[i].x, path[i].z), Vector2(path[i + 1].x, path[i + 1].z))
			if c.distance_to(Vector2(p.x, p.z)) < near and absf(path[i].y - p.y) < 4.0:
				return true
		return false
	var touches := func(p: Vector3, more: float) -> bool:
		return along.call(p, 0.9 + more) or absf(at.y - p.y) < 4.0 and Vector2(p.x - at.x, p.z - at.z).length() < r + more and _shines_on(at, p, 1.6 + more)
	for p in list:
		match p.kind:
			"mirror":
				if along.call(p.at, 1.0):
					p.glow = 1.0
			"veil":
				if p.box and not p.goes and touches.call(p.at, 1.4):
					p.goes = true
					lv.audio.play_at("bell", p.at, 0.0, 0.8)
					lv.hud.toast("The wall was never there")
			"spring":
				if p.clean < 0.1 and (not p.has("cover") or p.lid > 0.6) and touches.call(p.at, 0.6):
					p.goes = true
					lv.audio.play_at("ward", p.at, -2.0, 1.7)
					lv.hud.toast("The spring runs clear")
			"sunstone":
				if path.any(func(q): return Vector2(q.x - p.at.x, q.z - p.at.z).length() < 1.1 and absf(q.y - p.at.y) < 4.0) or Vector2(at.x - p.at.x, at.z - p.at.z).length() < 1.2 and absf(at.y - p.at.y) < 4.0:
					if p.lit <= 0.0:
						lv.audio.play_at("bell", p.at, 2.0, 1.0)
						lv.hud.toast("The sun stone wakes")
						SliceGlory.dawn_burst(lv, p.at + Vector3(0, 0.5, 0), 6.0)
					p.lit = maxf(p.d.stay, 1.0) if p.d.stay >= 0.0 else INF


## Varuna's rain fell here: basins fill, dead streams run, roots grow.
func rained(at: Vector3, r: float) -> void:
	var lost := false
	var kept := false
	for p in list: # only one cloud at a time: a new one ends the last, and what was half full stays so, or leaks
		if p.kind == "basin" and p.goes and not p.asked and (p.d.stay >= 0.0 or p.d.pours > 1) and Vector2(p.at.x - at.x, p.at.z - at.z).length() >= r + 0.6:
			p.goes = false
			p.cap = p.full
			p.held = INF if p.d.stay < 0.0 else 0.0
	for p in list:
		var here: Vector3 = p.at
		if p.kind == "bed":
			here = Geometry3D.get_closest_point_to_segment(Vector3(at.x, p.at.y, at.z), p.at, p.at + Vector3(p.end.x, 0, p.end.z))
		if p.kind in ["basin", "bed", "root"] and Vector2(here.x - at.x, here.z - at.z).length() < r + 0.6 and absf(here.y - at.y) < 5.0:
			if p.d.get("thirsty", false):
				lost = lost or not p.on
				continue
			kept = true
			if p.kind == "basin" and not (p.goes and p.cap > p.full): # more clouds at once do not fill it faster
				p.cap = minf(1.0, p.cap + 1.0 / maxf(p.d.pours, 1.0))
			p.goes = true
	if lost and not kept:
		lv.hud.toast("The cursed ground drinks the rain. Only running water gets through", true)


## Agni's fire.
func burnt(at: Vector3, r: float) -> void:
	for p in all("fire"):
		if not p.burns and absf(p.at.y - at.y) < 4.0 and Vector2(p.at.x - at.x, p.at.z - at.z).length() < r + 0.8:
			_kindle(p)


## Lightning came down here. Water carries it to every pillar that stands in the same water.
func struck(at: Vector3, pool: bool) -> void:
	for p in all("pillar"):
		var far := Vector2(p.at.x - at.x, p.at.z - at.z).length()
		if far < PILLAR_R or pool and far < 26.0 and _one_water(at, p.at):
			if p.charge <= 0.0:
				lv.audio.play_at("ward", p.at, 0.0, 1.4)
			p.charge = maxf(p.d.stay, 1.0) if p.d.stay >= 0.0 else INF
			SliceGodFx.stroke(lv, at + Vector3(0, 0.5, 0), p.at + Vector3(0, 3.5, 0), 0.2, lv.gifts.col("indra"), 0.5, 2)


## Can one wade from here to within a step of there? Looked for in squares of a metre.
func _one_water(a: Vector3, b: Vector3) -> bool:
	var wet := func(q: Vector2i) -> bool:
		return lv.world.pond_at(q.x, q.y) > 0.0 or lv.height_at(q.x, q.y) < SliceCountry.WATER - 0.05
	var first := Vector2i(roundi(a.x), roundi(a.z))
	var seen := {first: true}
	var next: Array[Vector2i] = [first]
	while not next.is_empty() and seen.size() < 3000:
		var q: Vector2i = next.pop_back()
		if Vector2(q).distance_to(Vector2(b.x, b.z)) < 1.9:
			return true
		for s: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if not seen.has(q + s) and wet.call(q + s):
				seen[q + s] = true
				next.append(q + s)
	return false


func blown(from: Vector3, dir: Vector3, reach: float, arc: float) -> void:
	var share := func(p: Vector3, wide: float) -> float:
		var to := (p - from) * Vector3(1, 0, 1)
		if to.length() - wide > reach or to.length() > wide + 1.0 and rad_to_deg(dir.angle_to(to)) > arc * 0.5 + 8.0:
			return 0.0
		return 1.0 - 0.4 * clampf(to.length() / reach, 0.0, 1.0)
	for p in list:
		match p.kind:
			"smoke":
				for s in p.puffs:
					var k: float = share.call(s.at, 2.5)
					if k > 0.0:
						var side: Vector3 = (s.at - from) * Vector3(1, 0, 1)
						s.v = (dir * 1.4 + side.normalized() * 0.7) * randf_range(8.0, 13.0) + Vector3.UP * randf_range(0.5, 2.5)
						s.back = p.d.stay - 3.0 + randf() * 5.0 if p.d.stay >= 0.0 else INF
			"mill":
				if share.call(p.at, 2.5) > 0.0:
					p.spin = 9.0
					lv.audio.play_at("swing2", p.at, 0.0, 0.35)
			"boat":
				var me: bool = lv.hero.position.distance_to(p.node.position) < 3.2 and aboard(p, lv.hero.position)
				if me or share.call(p.node.position, 2.5) > 0.0: # from the deck too: he blows into his own sail
					var way := Vector3(p.b.x - p.a.x, 0, p.b.y - p.a.y).normalized()
					p.v += signf(way.dot(dir) + 0.001) * (7.5 if absf(way.dot(dir)) > 0.3 else 0.0)
					p.full = 1.0
					p.idle = 0.0


func aboard(boat: Dictionary, p: Vector3) -> bool:
	var q: Vector2 = boat.box.local(p).abs()
	return q.x < 1.1 and q.y < 2.4 and absf(p.y - boat.box.y1) < 0.7


func _stood_on(p: Vector3) -> bool:
	var who: Array = [lv.hero.position]
	if is_instance_valid(lv.gifts.twin):
		who.append(lv.gifts.twin.position)
	return who.any(func(q): return Vector2(q.x - p.x, q.z - p.z).length() < 1.15 and absf(q.y - p.y) < 0.8)


# ------------------------------------------------------------------ every frame
func _process(dt: float) -> void:
	if ghost or lv == null or lv.mode != "play":
		return
	var under := cave != null and all("cave").any(func(c): return c.cave.inside)
	var dark := all("dark").any(func(p): return Vector2(lv.hero.position.x - p.at.x, lv.hero.position.z - p.at.z).length() < p.d.wide)
	if lv.playground == null and (cave or not all("dark").is_empty()):
		lv.weather.hold = ["dark", "clear", 1.4] if dark else ["cave", "clear", 1.4] if under else []
	for p in list: # first who has done his part, then what that opens
		if p.kind in OPENED and bound(p):
			p.asked = (not _from.has(p.id) or asked(p.id, p.d.needs)) and lv.story.holds(p.d.get("when", []))
	for p in list:
		if has_method("_tick_" + p.kind):
			call("_tick_" + p.kind, p, dt)
	if not all("bay").is_empty():
		tide.tick(dt)
	for id in _from:
		if lv.plan.camps.has(id) and not _roused.has(id) and asked(id):
			_roused[id] = true
			for e in lv.demons:
				if is_instance_valid(e) and not e.dead and e.group == id:
					e.rouse()
					break


## On while `by` is true, and then for as long as its file says.
func _hold(p: Dictionary, by: bool, dt: float) -> void:
	if by:
		p.held = p.d.stay if p.d.stay >= 0.0 else INF
	else:
		p.held = maxf(0.0, p.held - dt)
	p.on = by or p.held > 0.0


func _near(p: Dictionary, far := 2.0) -> bool:
	return lv.hero.input_enabled and lv.hero.position.distance_to(p.at) < far


## A roof is not drawn while he is under it or close beside it; it still gives shade and stops him.
func _tick_block(p: Dictionary, _dt: float) -> void:
	if not p.d.roof:
		return
	var off: Vector3 = (lv.hero.position - p.at).rotated(Vector3.UP, -p.yaw)
	var away: bool = lv.hero.position.y < p.at.y + p.d.up and absf(off.x) < p.d.wide * 0.5 + 14.0 and absf(off.z) < p.d.deep * 0.5 + 14.0
	for m in p.parts:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if away else GeometryInstance3D.SHADOW_CASTING_SETTING_ON


func _tick_plate(p: Dictionary, dt: float) -> void:
	var by := _stood_on(p.at)
	if by and p.low < 0.1:
		lv.audio.play_at("click", p.at, 2.0, 0.6)
	_hold(p, by, dt)
	p.low = move_toward(p.low, 1.0 if p.on else 0.0, dt * 5.0)
	p.node.position.y = 0.12 - 0.09 * p.low
	p.node.material_override.emission_energy_multiplier = 0.05 + 1.2 * p.low


func _tick_lever(p: Dictionary, dt: float) -> void:
	if _near(p):
		lv.tip = "[s_interact]  Pull the lever"
		if Input.is_action_just_pressed("s_interact"):
			pull(p)
	if p.d.stay > 0.0 and p.pulled: # it goes back by itself
		p.held -= dt
		if p.held <= 0.0:
			p.pulled = false
			lv.audio.play_at("click", p.at, 0.0, 0.5)
	p.on = p.pulled
	p.arm.rotation.x = lerpf(p.arm.rotation.x, 0.6 if p.pulled else -0.6, 1.0 - exp(-12.0 * dt))


func pull(p: Dictionary) -> void:
	p.pulled = not p.pulled or p.d.stay != 0.0
	p.held = p.d.stay
	lv.audio.play_at("click", p.at, 3.0, 0.5)


func _tick_mirror(m: Dictionary, dt: float) -> void:
	m.glow = maxf(0.0, m.glow - dt * 0.35)
	m.face.emission_energy_multiplier = 0.12 + 3.0 * m.glow
	m.node.rotation.y = lerp_angle(m.node.rotation.y, m.yaw, 1.0 - exp(-10.0 * dt))
	if _near(m):
		lv.tip = "[s_interact]  Turn the mirror"
		if Input.is_action_just_pressed("s_interact"):
			m.yaw = wrapf(m.yaw + deg_to_rad(m.d.step), -PI, PI)
			lv.audio.play_at("click", m.at, 0.0, 0.7)


func _tick_veil(veil: Dictionary, dt: float) -> void:
	if veil.goes:
		veil.gone = minf(1.0, veil.gone + dt * 0.7)
		veil.mat.set_shader_parameter("gone", veil.gone)
		if randf() < dt * 30.0:
			SliceBits.of(lv).throw("glow", 5, veil.at + Vector3(0, 1.2, 0), {"spread": 180.0, "speed": [0.3, 1.5], "round": veil.d.wide * 0.5, "high": 1.2, "fall": -1.0, "life": [0.6, 1.4], "size": [0.03, 0.07], "colours": [Color(3.0, 1.8, 0.6), Color(1.4, 0.8, 2.6)]})
		if veil.box and veil.gone > 0.55:
			lv.world.boxes.erase(veil.box)
			veil.box = null
		if veil.gone >= 1.0:
			veil.hub.visible = false
			veil.goes = false
			veil.back = veil.d.stay if veil.d.stay >= 0.0 else INF
	elif veil.box == null:
		veil.back -= dt
		if veil.back <= 0.0 and not _near_veil(veil, lv.hero.position, 3.0):
			_wall_up(veil)


func _tick_spring(spring: Dictionary, dt: float) -> void:
	if spring.has("cover") and (spring.asked or spring.lid > 0.0) and spring.lid < 1.0: # the lid slides off, and stays off
		if spring.lid == 0.0:
			lv.audio.play_at("slam", spring.at, -4.0, 0.6)
		spring.lid = minf(1.0, spring.lid + dt * 0.6)
		spring.cover.position = Vector3(2.5 * smoothstep(0.0, 0.8, spring.lid), 0.48 - 0.3 * smoothstep(0.7, 1.0, spring.lid), 0)
		spring.cover.rotation.z = -0.35 * smoothstep(0.6, 1.0, spring.lid)
	if spring.goes:
		spring.clean = minf(1.0, spring.clean + dt * 0.8)
		if spring.clean >= 1.0:
			spring.goes = false
			spring.back = spring.d.stay if spring.d.stay >= 0.0 else INF
	elif spring.clean > 0.0:
		spring.back -= dt
		if spring.back <= 0.0:
			spring.clean = maxf(0.0, spring.clean - dt * 0.4)
	spring.on = spring.clean > 0.9
	spring.mat.set_shader_parameter("clean", spring.clean)
	var h := lv.hero
	spring.puff -= dt
	if spring.puff <= 0.0 and h.position.distance_to(spring.at) < 25.0: # foul vapour, or clean light
		spring.puff = 0.35
		if spring.clean < 0.5:
			SliceBits.of(lv).throw("puff", 2, spring.at + Vector3(0, 0.35, 0), {"spread": 30.0, "speed": [0.2, 0.7], "round": 0.8, "fall": -0.5, "drag": 0.8, "life": [1.0, 2.2], "size": [0.2, 0.5], "colours": [Color(0.20, 0.08, 0.26), Color(0.10, 0.05, 0.13)]})
		else:
			SliceBits.of(lv).throw("glow", 4, spring.at + Vector3(0, 0.35, 0), {"spread": 30.0, "speed": [0.3, 1.2], "round": 1.0, "fall": -0.5, "life": [0.8, 1.8], "size": [0.02, 0.05], "colours": [Color(1.4, 2.6, 2.6)]})


## Water rises while it is rained on or something runs into it, and stays as long as the file says.
func _fill(p: Dictionary, dt: float, secs: float) -> void:
	if p.asked:
		p.goes = true
		if p.has("cap"):
			p.cap = 1.0
	var cap: float = p.get("cap", 1.0)
	if p.goes:
		if p.full == 0.0:
			lv.audio.play_at("ignite", p.at, -3.0, 0.6)
		p.full = maxf(p.full, minf(cap, p.full + dt / secs))
		if p.full >= cap - 0.001:
			p.goes = false
			p.held = p.d.stay if p.d.stay >= 0.0 else INF
	elif p.full > 0.0:
		p.held -= dt
		if p.held <= 0.0:
			p.full = maxf(0.0, p.full - dt * 0.4)
			if p.full <= 0.0 and p.has("cap"):
				p.cap = 0.0
	p.on = p.full > 0.97
	p.node.visible = p.full > 0.02


func _tick_basin(p: Dictionary, dt: float) -> void:
	_fill(p, dt, p.d.secs * maxf(p.d.pours, 1.0))
	var left: float = clampf(p.held / p.d.stay, 0.0, 1.0) if p.d.stay > 0.0 and not p.goes and p.full >= 0.97 else 1.0
	p.node.position.y = 0.66 + 0.24 * p.full * (0.25 + 0.75 * left) # one sees it leak
	p.mat.set_shader_parameter("full", 1.0)


func _tick_bed(p: Dictionary, dt: float) -> void:
	_fill(p, dt, maxf(p.end.length() / maxf(p.d.pace, 0.5), 1.0))
	p.mat.set_shader_parameter("full", p.full)


func _tick_root(p: Dictionary, dt: float) -> void:
	if p.asked:
		p.goes = true
	if p.goes and p.grown < 1.0:
		if p.grown == 0.0:
			lv.audio.play_at("slam", p.at, -8.0, 1.5)
		p.grown = minf(1.0, p.grown + dt / 2.2)
		if p.grown >= 1.0:
			p.goes = false
			p.held = p.d.stay if p.d.stay >= 0.0 else INF
	elif p.grown > 0.0 and not p.goes:
		p.held -= dt
		if p.held <= 0.0:
			p.grown = maxf(0.0, p.grown - dt * 0.4)
	else:
		p.goes = false
	p.on = p.grown >= 1.0
	var n: int = p.bits.size()
	for i in n:
		var k := clampf(p.grown * (n + 3) / 3.0 - i / 3.0, 0.0, 1.0)
		p.bits[i].visible = k > 0.0
		p.bits[i].scale = Vector3.ONE * maxf(0.02, k)
	if p.on and p.boxes.is_empty(): # now it bears him
		for s in p.steps:
			var c: Vector3 = p.at + s[0]
			p.boxes.append(lv.world.add_box(Vector2(c.x, c.z), Vector2(0.62, s[1] * 0.5 + 0.12), p.turn, c.y - 0.35, c.y + 0.12))
	elif p.grown < 0.9 and not p.boxes.is_empty():
		for b in p.boxes:
			lv.world.boxes.erase(b)
		p.boxes = []


func _tick_sunstone(stone: Dictionary, dt: float) -> void:
	stone.lit = maxf(0.0, stone.lit - dt)
	stone.on = stone.lit > 0.0
	var k := clampf(stone.lit, 0.0, 1.0)
	stone.gem.rotation.y += dt * (0.2 + 1.5 * k)
	stone.gem.position.y = 1.5 + 0.25 * k + 0.06 * sin(lv.elapsed * 1.6) * k
	stone.mat.albedo_color = Color(0.24, 0.14, 0.08).lerp(Color(1.0, 0.72, 0.30), k)
	stone.mat.emission = Color(1.0, 0.66, 0.25)
	stone.mat.emission_energy_multiplier = 0.03 + 3.2 * k
	stone.light.light_energy = 8.0 * k



func _tick_pillar(p: Dictionary, dt: float) -> void:
	p.charge = maxf(0.0, p.charge - dt)
	p.on = p.charge > 0.0
	p.mat.emission = Color(0.55, 0.75, 1.0) if p.on else BRONZE
	p.mat.emission_energy_multiplier = 0.02 + (1.6 + 0.7 * sin(lv.elapsed * 31.0) * sin(lv.elapsed * 7.0)) * clampf(p.charge, 0.0, 1.0)


func _tick_fire(p: Dictionary, dt: float) -> void:
	if p.asked and not p.burns:
		_kindle(p)
	if p.burns and p.d.stay >= 0.0 and not p.d.lit and not p.asked:
		p.held += dt
		if p.held > maxf(p.d.stay, 1.0):
			p.burns = false
			p.held = 0.0
			p.flame.queue_free()
	p.on = p.burns


func _tick_smoke(p: Dictionary, dt: float) -> void:
	for s in p.puffs:
		if s.back > 0.0:
			s.back -= dt
			s.node.position += s.v * dt
			s.v *= exp(-1.1 * dt)
			s.k = maxf(0.0, s.k - dt * 1.1)
			if s.back <= 0.0:
				s.node.position = s.at
		else:
			s.k = minf(1.0, s.k + dt * 0.3)
			s.node.position = s.at + Vector3(sin(lv.elapsed * 0.4 + s.luck), 0.3 * sin(lv.elapsed * 0.6 + s.luck * 2.0), cos(lv.elapsed * 0.35 + s.luck)) * 0.45
		s.node.transparency = 1.0 - s.k
		s.node.visible = s.k > 0.01


func _tick_mill(p: Dictionary, dt: float) -> void:
	p.spin = move_toward(p.spin, 0.12, dt * 1.1)
	p.wheel.rotation.z -= p.spin * dt
	_hold(p, p.spin > 1.0, dt)


func _tick_gate(p: Dictionary, dt: float) -> void:
	var was: bool = p.on
	_hold(p, p.asked, dt)
	if p.on and not was:
		lv.audio.play_at("slam", p.at, -4.0, 0.6)
	p.up = move_toward(p.up, 1.0 if p.on else 0.0, dt * (0.7 if p.on else 0.25))
	p.gate.position.y = -(p.d.tall + 0.2) * p.up
	p.box.y1 = p.at.y + p.d.tall - (p.d.tall + 0.2) * p.up


func _tick_door(p: Dictionary, dt: float) -> void:
	_tick_gate(p, dt)


func _tick_chest(p: Dictionary, dt: float) -> void:
	var free: bool = not bound(p) or p.asked or p.empty
	if not p.empty and _near(p, 2.1):
		lv.tip = "[s_interact]  Open the chest" if free else "The chest is held shut"
		if free and Input.is_action_just_pressed("s_interact"):
			open_chest(p)
	p.on = p.empty
	p.lid.rotation.x = lerpf(p.lid.rotation.x, -1.9 if p.empty else 0.0, 1.0 - exp(-6.0 * dt))


func open_chest(p: Dictionary) -> void:
	p.empty = true
	lv.audio.play_at("bell", p.at, -4.0, 1.2)
	SliceBits.of(lv).throw("glow", 24, p.at + Vector3(0, 0.8, 0), {"spread": 40.0, "speed": [0.8, 2.6], "round": 0.4, "fall": 1.0, "life": [0.6, 1.4], "size": [0.03, 0.07], "colours": [Color(3.0, 2.0, 0.7)]})
	for good in p.d.holds:
		if int(p.d.holds[good]) > 0:
			lv.bag.take(good, int(p.d.holds[good]))


## The boat runs before the wind, and drifts back when nobody is aboard.
func _tick_boat(boat: Dictionary, dt: float) -> void:
	var long: float = boat.a.distance_to(boat.b)
	var way: Vector2 = (boat.b - boat.a) / long
	var was: Vector2 = boat.box.c
	var on := aboard(boat, lv.hero.position) and lv.hero.mover.state in ["ground", "air"]
	boat.idle += dt
	if boat.idle > 14.0 and not on:
		boat.v = -2.0 if boat.k > 0.02 else 0.0
	boat.v = move_toward(boat.v, 0.0, dt * 1.3) if absf(boat.v) <= 9.0 else signf(boat.v) * 9.0
	boat.k = clampf(boat.k + boat.v * dt / long, 0.0, 1.0)
	if boat.k <= 0.0 or boat.k >= 1.0:
		boat.v = 0.0
	boat.full = move_toward(boat.full, clampf(absf(boat.v) / 6.0, 0.0, 1.0), dt * 0.8)
	boat.sail.set_shader_parameter("full", boat.full)
	var at: Vector2 = boat.a + way * long * boat.k
	var by := at - was
	boat.box.c = at
	lv.world.moved(boat.box)
	boat.node.position = Vector3(at.x, SliceCountry.WATER + 0.05 * sin(lv.elapsed * 1.4), at.y)
	boat.node.rotation.z = 0.03 * sin(lv.elapsed * 1.1)
	boat.node.rotation.x = -0.02 * boat.v * 0.3
	if on and by.length() > 0.0: # it takes him with it
		var h := lv.hero
		h.mover.pos += Vector3(by.x, 0, by.y)
		h.position += Vector3(by.x, 0, by.y)
	if absf(boat.v) > 1.0 and randf() < dt * 40.0:
		SliceBits.of(lv).throw("drop", 5, boat.node.position + Vector3(way.x, 0.1, way.y) * 2.6 * signf(boat.v), {"spread": 60.0, "speed": [1.0, 3.0], "round": 0.5, "fall": 11.0, "life": [0.3, 0.7], "size": [0.04, 0.1], "colours": [Color(0.86, 0.97, 1.0)]})
