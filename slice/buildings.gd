class_name SliceBuildings
extends Node3D
## Temples and other built things: the model that is drawn, and the plain
## blocks that make it solid. Every block can be stood on and climbed.

const DIR := "res://slice/assets/build/"

## Solid blocks: [x, z, half width, half depth, bottom, top] in the model's own metres.
const KINDS := {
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
const DRIP := {"made": 1.0, "wall": ROCK, "bumps": ROCK_BUMPS, "tint": Color(1.35, 1.12, 0.86), "age": 0.0}
const SANDSTONE := {"made": 1.0, "wall": ROCK, "bumps": ROCK_BUMPS, "tint": Color(0.98, 0.60, 0.40), "age": 0.45}
const WHITE := {"made": 1.0, "own_colour": true, "wall": ROCK, "bumps": ROCK_BUMPS, "tint": Color(1.85, 1.76, 1.62), "age": 0.03, "plain": 0.55} ## Lanka of white stone and gold (tools/make_lanka_pieces.py)
const NIGHTSTONE := {"made": 1.0, "own_colour": true, "wall": ROCK, "bumps": ROCK_BUMPS, "tint": Color(0.40, 0.39, 0.46), "age": 0.03}
const WHITE_HOUSE := {"made": 1.0, "own_colour": true, "wall": ROCK, "bumps": ROCK_BUMPS, "tint": Color(1.85, 1.76, 1.62), "age": 0.03, "plain": 0.6, "house": 1.0, "leaf": 1.0, "trim": Color(1.55, 1.42, 1.25)}
const LANKA := {"made": 1.0, "own_colour": true, "wall": ROCK, "bumps": ROCK_BUMPS, "tint": Color(0.52, 0.45, 0.47), "age": 0.12}

## Scans and models whose blocks were measured by tools/prepare_props.py and
## stand beside the model as <kind>.blocks.json. age: how much moss has grown.
const SCANS := {
	"arch": {"tint": Color(0.95, 0.9, 0.82), "age": 0.65, "wall": "rabdentse_ruins_wall/rabdentse_ruins_wall_diff_1k.jpg"},
	"nandi": {"age": 0.25}, "hut": {"wall": ROCK, "bumps": ROCK_BUMPS, "own_colour": true, "painted": 1.0, "age": 0.25},
	# scans and models lightened by tools/prepare_ruins.py
	"royal_platform": {"age": 0.5}, "temple_red": {"age": 0.6, "tint": Color(1.05, 0.95, 0.86)},
	"round_ruin": {"age": 0.6}, "guardian": {"age": 0.45, "tint": Color(0.8, 0.78, 0.74)}, "split_gate": {"age": 0.6, "tint": Color(0.85, 0.8, 0.76)},
	"stone_chariot": {"age": 0.35}, "narasimha": {"age": 0.45, "tint": Color(0.92, 0.86, 0.78)}, "tower_a": SANDSTONE, "tower_c": SANDSTONE,
	"rock_peak": {"age": 0.45, "tint": Color(1.5, 1.4, 1.25)}, "relief_wall": GRANITE_OLD,
	"pillar_yali": {"age": 0.4, "tint": Color(1.3, 1.25, 1.15)}, "doorway": {"age": 0.6, "tint": Color(0.95, 0.9, 0.84)},
	"hero_stone": {"age": 0.5}, "terrace_ruin": {"age": 0.7}, "stone_temple": {"age": 0.6},
	# these belong to Lanka
	"naga": {"age": 0.1}, "lion_guard": {"age": 0.3}, "palace_tower": LANKA, "lanka_temple": LANKA,
	# built by tools/make_temple_pieces.py: Kishkindha's granite, then Lanka's dark stone and gold
	"pillar": GRANITE_OLD, "pillar_carved": GRANITE, "wall": GRANITE_OLD, "shrine_carved": GRANITE, "shrine_1": GRANITE, "shrine_2": GRANITE, "shrine_3": GRANITE, "carved_base": GRANITE_OLD, "elephant_stone": GRANITE_OLD, "lion_seated": GRANITE,
	"mandapa": GRANITE, "mandapa_ruin": GRANITE_OLD, "hill_shrine": GRANITE, "gopuram": GRANITE, "gopuram_old": GRANITE_OLD, "tower_b": GRANITE, "lamp_tower": GRANITE, "lamp_shrine": GRANITE_OLD, "well": GRANITE_OLD,
	"balance_gate": GRANITE, "balance_gate_worn": GRANITE_OLD, "steps": GRANITE_OLD, "tank": GRANITE, "court_wall": GRANITE, "court_wall_broken": GRANITE_OLD, "cave": GRANITE_OLD, "dripstone": DRIP, "cave_column": DRIP,
	"lanka_wall": LANKA, "lanka_gate": LANKA, "lanka_tower": LANKA, "lanka_hall": LANKA,
	"wl_wall": WHITE, "wl_bastion": WHITE, "wl_gate": WHITE, "wl_tower": WHITE, "wl_front": WHITE, "wl_bell": WHITE, "wl_hall": WHITE, "wl_top": NIGHTSTONE, "wl_dark": NIGHTSTONE,
	"wl_house_a": WHITE_HOUSE, "wl_house_b": WHITE_HOUSE, "wl_house_c": WHITE_HOUSE,
	# Ayodhya: lime plaster, rose and ochre washes
	"house_a": {"made": 1.0, "own_colour": true, "wall": ROCK, "bumps": ROCK_BUMPS, "tint": Color(1.75, 1.64, 1.38), "age": 0.12, "plain": 0.85, "house": 1.0, "leaf": 0.0, "trim": Color(1.22, 1.08, 0.90)},
	"house_b": {"made": 1.0, "own_colour": true, "wall": ROCK, "bumps": ROCK_BUMPS, "tint": Color(1.62, 1.22, 0.92), "age": 0.12, "plain": 0.85, "house": 1.0, "leaf": 0.0, "trim": Color(1.12, 0.80, 0.60)},
	"house_c": {"made": 1.0, "own_colour": true, "wall": ROCK, "bumps": ROCK_BUMPS, "tint": Color(1.72, 1.42, 0.92), "age": 0.12, "plain": 0.85, "house": 1.0, "leaf": 0.0, "trim": Color(1.22, 1.00, 0.72)},
	# the same houses in Ravana's city: black stone and gold, lamps behind every pane at night
	"lanka_house_a": {"made": 1.0, "own_colour": true, "wall": ROCK, "bumps": ROCK_BUMPS, "tint": Color(0.70, 0.52, 0.50), "age": 0.06, "plain": 0.25, "house": 1.0, "leaf": 1.0, "trim": Color(0.62, 0.50, 0.47)},
	"lanka_house_b": {"made": 1.0, "own_colour": true, "wall": ROCK, "bumps": ROCK_BUMPS, "tint": Color(0.52, 0.47, 0.58), "age": 0.06, "plain": 0.25, "house": 1.0, "leaf": 1.0, "trim": Color(0.50, 0.45, 0.52)},
	"lanka_house_c": {"made": 1.0, "own_colour": true, "wall": ROCK, "bumps": ROCK_BUMPS, "tint": Color(0.66, 0.38, 0.33), "age": 0.06, "plain": 0.25, "house": 1.0, "leaf": 1.0, "trim": Color(0.60, 0.42, 0.38)},
}

var homes: Array[MeshInstance3D] = [] ## houses whose windows can be lit

static var _mats := {}


static var _blocks := {}


## The levels know the towers by their old names; the pieces come from tools/make_temple_pieces.py.
const DRAWN := {"gopuram": "gate_tower", "gopuram_old": "old_temple", "tower_b": "slim_tower", "palace_tower": "slim_tower", "hut": "village_hut", "lanka_temple": "demon_temple", "tower_a": "slim_tower", "tower_c": "gate_tower", "relief_wall": "court_wall_broken", "wl_hall": "lanka_hall", "wl_dark": "wl_tower", "wl_house_a": "house_a", "wl_house_b": "house_b", "wl_house_c": "house_c"}


## Two peoples may build after one plan.
static func _model(kind: String) -> String:
	return DRAWN.get(kind, kind.replace("lanka_house", "house"))


static func blocks(kind: String, more := {}) -> Array:
	if SliceOrnate.KINDS.has(kind):
		return SliceOrnate.cut(kind, more).solids
	if kind in KINDS:
		return KINDS[kind].blocks
	if not _blocks.has(kind):
		_blocks[kind] = (load(DIR + _model(kind) + ".blocks.json") as JSON).data
	return _blocks[kind]


## The ground is levelled for them before anything is built: [x, z, half width, half depth, turn].
static func footings(places: Array) -> Array:
	var feet := []
	for p in places:
		var b: Array = blocks(p[0], p[5] if p.size() > 5 and p[5] is Dictionary else {})[0]
		if p.size() > 5 and p[5] is Dictionary and (p[5].has("y") or p[5].has("up")):
			continue # it stands on something else, or in the air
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
		if SliceOrnate.KINDS.has(p[0]):
			SliceOrnate.raise(self, lv, p)
			continue
		_raise(lv, p[0], Vector2(p[1], p[2]), p[3], p[4])


func _raise(lv: SliceLevel, kind: String, at: Vector2, turn: float, size: float) -> void:
	var y := lv.height_at(at.x, at.y)
	var n := (load(DIR + _model(kind) + ".glb") as PackedScene).instantiate() as Node3D
	n.position = Vector3(at.x, y, at.y)
	n.rotation.y = turn
	n.scale = Vector3.ONE * size
	add_child(n)
	_dress(lv, n, kind)
	for b in blocks(kind):
		var c := at + Vector2(b[0], b[1]).rotated(-turn) * size
		lv.world.add_box(c, Vector2(b[2], b[3]) * size, turn, y + b[4] * size, y + b[5] * size)


func _dress(lv: SliceLevel, n: Node3D, kind: String) -> void:
	for m: MeshInstance3D in SliceActor._all(n, "MeshInstance3D", []):
		SliceGreat.stand(m, n.scale.x, 110.0)
		if kind.begins_with("house_"):
			homes.append(m)
		elif (kind.begins_with("lanka_house_") or kind.begins_with("wl_")) and lv.plan.d.sky.get("time", "day") in ["night", "dusk"]:
			m.set_instance_shader_parameter("lit", 0.55 + 0.45 * absf(sin(n.position.x * 7.0 + n.position.z * 3.0)))
		for i in m.mesh.get_surface_count():
			m.set_surface_override_material(i, _stone(lv, m.mesh.surface_get_material(i), KINDS.get(kind, SCANS.get(kind, {}))))


func _stone(lv: SliceLevel, src: BaseMaterial3D, spec: Dictionary) -> ShaderMaterial:
	var realm := lv.plan.realm
	var key: String = "%d%s%s" % [src.get_instance_id(), realm.id, spec.get("tint", Color.WHITE)]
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
	m.set_shader_parameter("painted", spec.get("painted", 0.0))
	m.set_shader_parameter("plain", spec.get("plain", 0.0))
	m.set_shader_parameter("house", spec.get("house", 0.0))
	m.set_shader_parameter("leaf", spec.get("leaf", 1.0))
	m.set_shader_parameter("trim", spec.get("trim", Color.WHITE))
	_mats[key] = m
	return m
