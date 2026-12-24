class_name SliceBuildings
extends Node3D
## Temples and other built things: the model that is drawn, and the plain
## blocks that make it solid. Every block can be stood on and climbed.

const DIR := "res://slice/assets/build/"
## Houses, boats, war gear and palace things (docs/MODELS.md) are placed the same way, by their
## file's name here. They keep their own colours, and small ones are not solid.
const THINGS_DIR := "res://slice/assets/things/"
## These lie on the water, this deep in it (metres), wherever they are put: shallow, so that no water shows inside.
const AFLOAT := {"fishing_boat": 0.1, "rowing_boat": 0.0, "outrigger": 0.1, "sailing_boat": 0.7, "raft": 0.35, "warship": 1.5}
## And these hang in the air this high unless the level says how high (a sixth number in its place).
const HUNG := {"hanging_lamp": 2.6, "pushpaka": 4.0, "honeycomb": 2.4, "bamboo_bridge": 0.4, "rope_bridge": 0.4}

## Solid blocks: [x, z, half width, half depth, bottom, top] in the model's own metres.
const KINDS := {
	"gopuram": {"tint": Color(0.95, 0.97, 0.97), "flat": Vector2(6.0, 5.0), "blocks": [
		[-2.4, -0.54, 1.66, 2.36, -2, 3.0], [2.47, -0.54, 1.57, 2.36, -2, 3.0], [0, -0.54, 4.04, 2.3, 3.0, 5.0],
		[0, -0.54, 3.7, 2.18, 5.0, 6.3], [0, -0.55, 3.4, 1.84, 6.3, 7.8], [0, -0.56, 3.06, 1.52, 7.8, 9.3],
		[0, -0.55, 2.63, 1.18, 9.3, 10.8], [0, -0.55, 2.2, 0.88, 10.8, 12.3], [-0.02, -0.54, 1.82, 0.52, 12.3, 13.6],
	]},
	"hall": {"tint": Color(0.95, 0.97, 0.97), "flat": Vector2(14.0, 7.5), "blocks": [
		[0, -0.1, 11.9, 5.5, -2, 0.5],
		[-9.7, -4.33, 0.45, 0.45, 0.5, 3.92], [-2.9, -4.33, 0.45, 0.45, 0.5, 3.92], [4.3, -4.33, 0.45, 0.45, 0.5, 3.92], [9.7, -4.33, 0.45, 0.45, 0.5, 3.92],
		[-9.7, 4.35, 0.45, 0.45, 0.5, 3.92], [-2.9, 4.35, 0.45, 0.45, 0.5, 3.92], [4.3, 4.35, 0.45, 0.45, 0.5, 3.92], [9.7, 4.35, 0.45, 0.45, 0.5, 3.92],
		[-9.7, 0.08, 0.45, 0.45, 0.5, 3.92], [9.7, 0.08, 0.45, 0.45, 0.5, 3.92],
		[0.1, -0.13, 3.8, 1.9, 0.5, 3.92], [0, 0.02, 10.65, 4.83, 3.92, 5.66],
		[0.19, -0.14, 3.85, 2.18, 5.66, 7.0], [0.19, -0.13, 3.5, 1.8, 7.0, 8.6], [0.19, -0.14, 3.0, 1.45, 8.6, 10.0],
		[0.19, -0.14, 2.5, 1.1, 10.0, 11.5], [0.2, -0.14, 2.05, 0.75, 11.5, 13.6],
	]},
}

const ROCK := "granite/rock_boulder_dry_diff_1k.jpg"
const ROCK_BUMPS := "granite/rock_boulder_dry_nor_gl_1k.jpg"
const GRANITE := {"made": 1.0, "wall": ROCK, "bumps": ROCK_BUMPS, "tint": Color(1.12, 1.02, 0.88), "age": 0.4}
const GRANITE_OLD := {"made": 1.0, "wall": ROCK, "bumps": ROCK_BUMPS, "tint": Color(1.0, 0.94, 0.84), "age": 0.85}
const SANDSTONE := {"age": 0.5, "tint": Color(1.15, 1.0, 0.88)}
## White stone and gold, as Valmiki has it. For the dark city: tint (0.52, 0.45, 0.47), age 0.12
const LANKA := {"made": 1.0, "own_colour": true, "wall": ROCK, "bumps": ROCK_BUMPS, "tint": Color(1.7, 1.62, 1.5), "age": 0.05}

## Scans and models whose blocks were measured by tools/prepare_props.py and
## stand beside the model as <kind>.blocks.json. age: how much moss has grown.
const SCANS := {
	"gopuram_old": {"tint": Color(0.86, 0.84, 0.78), "age": 0.8},
	"arch": {"tint": Color(0.95, 0.9, 0.82), "age": 0.65, "wall": "rabdentse_ruins_wall/rabdentse_ruins_wall_diff_1k.jpg"},
	"wall": {"age": 0.6}, "pillar": {"tint": Color(0.85, 0.88, 0.88), "age": 0.7},
	"elephant_stone": {"age": 1.0, "tint": Color(0.6, 0.6, 0.58)}, "nandi": {"age": 0.25}, "hut": {"age": 0.0, "tint": Color(0.8, 0.76, 0.68)},
	# scans and models lightened by tools/prepare_ruins.py
	"shrine_carved": {"age": 0.6, "tint": Color(1.0, 0.96, 0.9)}, "royal_platform": {"age": 0.5}, "temple_red": {"age": 0.6, "tint": Color(1.05, 0.95, 0.86)},
	"round_ruin": {"age": 0.6}, "guardian": {"age": 0.45, "tint": Color(0.8, 0.78, 0.74)}, "split_gate": {"age": 0.6, "tint": Color(0.85, 0.8, 0.76)},
	"stone_chariot": {"age": 0.35}, "narasimha": {"age": 0.45, "tint": Color(0.92, 0.86, 0.78)}, "tower_a": SANDSTONE, "tower_b": SANDSTONE, "tower_c": SANDSTONE,
	"rock_peak": {"age": 0.45, "tint": Color(1.5, 1.4, 1.25)}, "relief_wall": {"age": 0.6}, "pillar_carved": {"age": 0.4},
	"pillar_yali": {"age": 0.4, "tint": Color(1.3, 1.25, 1.15)}, "doorway": {"age": 0.6, "tint": Color(0.95, 0.9, 0.84)}, "carved_base": {"age": 0.6},
	"lion_seated": {"age": 0.4, "tint": Color(1.6, 1.5, 1.35)}, "hero_stone": {"age": 0.5}, "terrace_ruin": {"age": 0.7}, "stone_temple": {"age": 0.6},
	# these belong to Lanka
	"naga": {"age": 0.1}, "lion_guard": {"age": 0.3}, "palace_tower": {"age": 0.1, "tint": Color(1.2, 1.1, 0.95)}, "lanka_temple": {"age": 0.2, "tint": Color(1.15, 1.02, 1.0)},
	# built by tools/make_temple_pieces.py: Kishkindha's granite, then Lanka's dark stone and gold
	"mandapa": GRANITE, "mandapa_ruin": GRANITE_OLD, "hill_shrine": GRANITE, "lamp_tower": GRANITE, "well": GRANITE_OLD,
	"balance_gate": GRANITE, "steps": GRANITE_OLD, "tank": GRANITE, "court_wall": GRANITE, "court_wall_broken": GRANITE_OLD, "cave": GRANITE_OLD,
	"lanka_wall": LANKA, "lanka_gate": LANKA, "lanka_tower": LANKA, "lanka_hall": LANKA,
}

static var _mats := {}


static var _blocks := {}


static func is_thing(kind: String) -> bool:
	return not (kind in KINDS or kind in SCANS) and ResourceLoader.exists(THINGS_DIR + kind + ".glb")


## How big a mesh of a piece is, in the piece's own metres.
static func extent(n: Node3D, m: Node3D) -> AABB:
	var box := (m as VisualInstance3D).get_aabb()
	var up: Node = m
	while up != n and up is Node3D:
		box = (up as Node3D).transform * box
		up = up.get_parent()
	return box


static func file(kind: String) -> String:
	return (THINGS_DIR if is_thing(kind) else DIR) + kind


static func blocks(kind: String) -> Array:
	if kind in KINDS:
		return KINDS[kind].blocks
	if not _blocks.has(kind):
		_blocks[kind] = (load(file(kind) + ".blocks.json") as JSON).data
	return _blocks[kind]


## The ground is levelled for them before anything is built: [x, z, half width, half depth, turn].
static func footings(places: Array) -> Array:
	var feet := []
	for p in places:
		if is_thing(p[0]):
			if p[0] in AFLOAT or p[0] in HUNG or p.size() > 5 or blocks(p[0]).is_empty():
				continue
			var room := Vector2.ZERO
			for q in blocks(p[0]):
				room = room.max(Vector2(absf(q[0]) + q[2], absf(q[1]) + q[3]))
			feet.append([p[1], p[2], room.x * p[4] + 0.2, room.y * p[4] + 0.2, p[3]])
			continue
		var b: Array = blocks(p[0])[0]
		var f: Vector2 = KINDS[p[0]].flat if p[0] in KINDS else Vector2(absf(b[0]) + b[2] + 0.5, absf(b[1]) + b[3] + 0.5)
		feet.append([p[1], p[2], f.x * p[4], f.y * p[4], p[3]])
	return feet


## Too near a building for a tree: open ground all round, and more on the side
## the camera looks from, so the stone is seen and not just its roof.
static func crowds(feet: Array, x: float, z: float, room := 2.5) -> bool:
	for f in feet:
		var here := Vector2(x, z) - Vector2(f[0], f[1])
		if here.length_squared() > 900.0:
			continue
		for k in 3 if f[2] > 3.0 else 1:
			var q := (here + Vector2(3.5, 3.5) * k).rotated(f[4])
			if absf(q.x) < f[2] + room and absf(q.y) < f[3] + room:
				return true
	return false


func build(lv: SliceLevel) -> void:
	for p in lv.plan.d.buildings:
		_raise(lv, p[0], Vector2(p[1], p[2]), p[3], p[4], p[5] if p.size() > 5 else INF)


func _raise(lv: SliceLevel, kind: String, at: Vector2, turn: float, size: float, up := INF) -> void:
	var y := lv.height_at(at.x, at.y)
	if kind in AFLOAT:
		y = maxf(y, SliceCountry.WATER - AFLOAT[kind] * size)
	y += up if up != INF else float(HUNG.get(kind, 0.0)) * size
	var n := (load(file(kind) + ".glb") as PackedScene).instantiate() as Node3D
	n.position = Vector3(at.x, y, at.y)
	n.rotation.y = turn
	n.scale = Vector3.ONE * size
	add_child(n)
	if kind in ["wall", "relief_wall", "carved_base"]: # scanned from one side only: its twin stands at its back
		var half := Vector3(sin(turn), 0, cos(turn)) * 0.45 * size
		var twin := n.duplicate() as Node3D
		n.position += half
		twin.position -= half
		twin.rotation.y = turn + PI
		_dress(lv, twin, kind)
		add_child(twin)
	_dress(lv, n, kind)
	for b in blocks(kind):
		var c := at + Vector2(b[0], b[1]).rotated(-turn) * size
		lv.world.add_box(c, Vector2(b[2], b[3]) * size, turn, y + b[4] * size, y + b[5] * size)


func _dress(lv: SliceLevel, n: Node3D, kind: String) -> void:
	for m: MeshInstance3D in SliceActor._all(n, "MeshInstance3D", []):
		m.visibility_range_end = 110.0
		if is_thing(kind):
			var span := extent(n, m).get_longest_axis_size() * n.scale.x
			m.visibility_range_end = clampf(span * 40.0, 25.0, 160.0)
			continue
		for i in m.mesh.get_surface_count():
			m.set_surface_override_material(i, _stone(lv, m.mesh.surface_get_material(i), KINDS.get(kind, SCANS.get(kind, {}))))


func _stone(lv: SliceLevel, src: BaseMaterial3D, spec: Dictionary) -> ShaderMaterial:
	var realm := lv.plan.realm
	var key: String = "%d%s" % [src.get_instance_id(), realm.id]
	if _mats.has(key):
		return _mats[key]
	var m := ShaderMaterial.new()
	m.shader = load("res://slice/temple.gdshader")
	m.set_shader_parameter("albedo_tex", lv._tex(spec.wall) if "wall" in spec else src.albedo_texture)
	if "bumps" in spec:
		m.set_shader_parameter("normal_tex", lv._tex(spec.bumps))
	elif src.normal_texture:
		m.set_shader_parameter("normal_tex", src.normal_texture)
	m.set_shader_parameter("moss", lv._tex("mossy_rock/mossy_rock_diff_1k.jpg"))
	m.set_shader_parameter("patches", lv.ground_mask)
	# Lanka's own pieces are painted in Lanka's colours already; the rest take the realm's
	m.set_shader_parameter("tint", spec.get("tint", Color.WHITE) * (Color.WHITE if "own_colour" in spec else SliceRealm.col(realm.stone)))
	m.set_shader_parameter("age", spec.get("age", 1.0) * realm.moss)
	m.set_shader_parameter("made", spec.get("made", 0.0))
	_mats[key] = m
	return m
