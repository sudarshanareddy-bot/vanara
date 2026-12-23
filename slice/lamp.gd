class_name SliceLamp
extends Node3D
## A diya on a small stone shrine by the trail. Lit, it heals him, fills his
## salves, saves the journey, and is where he wakes after a fall.

## [id, name, where it stands, where he wakes]. Never rename an id: saves use it.
const PROLOGUE := [
	["edge", "The Edge of the Grove", Vector2(2.9, 10.5), Vector2(1.1, 10.2)],
	["shrine", "The Old Diya Shrine", Vector2(8, 50), Vector2(8, 53.5)],
	["smoke", "The Edge of the Smoke", Vector2(1.7, 91.4), Vector2(-0.6, 91.6)],
]
const REACH := 2.3

var lv: SliceLevel
var id := ""
var title := ""
var at := Vector3.ZERO
var lit := false
var great := false ## the big shrine, which the level builds itself
var flame: Node3D


func setup(level: SliceLevel, line: Array) -> void:
	lv = level
	id = line[0]
	title = line[1]
	name = "Lamp_" + id
	great = id == "shrine"
	position = Vector3(line[2].x, lv.height_at(line[2].x, line[2].y), line[2].y)
	at = Vector3(line[3].x, lv.height_at(line[3].x, line[3].y), line[3].y)
	if great:
		flame = lv.shrine_flame
	else:
		_build()


func reach(p: Vector3) -> bool:
	return p.distance_to(position) < (4.2 if great else REACH)


## What he can do here, shown on the screen; and does it.
func offer(h: SliceHero) -> void:
	if lit and h.hp >= h.max_hp and h.salves >= h.max_salves and lv.checkpoint.is_equal_approx(at):
		return
	if lit and _chased(h):
		return
	lv.tip = "[s_interact]  Rest at the diya" if lit else "[s_interact]  Light the diya"
	if Input.is_action_just_pressed("s_interact") and h.input_enabled:
		if lit:
			rest(h)
		else:
			kindle()


func _chased(h: SliceHero) -> bool:
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and not d.unaware() and d.position.distance_to(h.position) < 14.0:
			return true
	return false


## He lights it, or finds it burning when the journey goes on (quiet).
func kindle(quiet := false) -> void:
	if lit:
		return
	lit = true
	var f := SliceFx.fire(0.35 if great else 0.2)
	var l := f.get_child(f.get_child_count() - 1) as FlickerLight
	if l:
		l.light_color = Color(1.0, 0.72, 0.35)
		l.base_energy = 4.5 if great else 3.0
		l.omni_range = 12.0 if great else 7.0
		l.shadow_enabled = great
	flame.add_child(f)
	if great:
		lv.shrine_lit = true
	if quiet:
		return
	var h := lv.hero
	SliceFx.burst(lv, position + Vector3(0, 0.5 if great else 1.0, 0), "gold", Vector3.UP, 1.6 if great else 1.0)
	lv.audio.play("ignite", -4.0)
	lv.audio.play("bell", -2.0, 0.0)
	h.bhakti = h.max_bhakti if great else minf(h.max_bhakti, h.bhakti + 25.0)
	_restore(h)
	lv.hud.toast("%s. You will wake here if you fall" % title)


func rest(h: SliceHero) -> void:
	lv.audio.play("bell", -8.0, 0.0)
	SliceFx.burst(lv, h.position + Vector3(0, 1.0, 0), "gold", Vector3.UP, 0.7)
	_restore(h)


func _restore(h: SliceHero) -> void:
	h.hp = h.max_hp
	h.salves = h.max_salves
	lv.checkpoint = at


# ------------------------------------------------------------------ the small shrine
func _build() -> void:
	var stone := StandardMaterial3D.new()
	stone.albedo_texture = lv._tex("rocky_trail/rocky_trail_diff_1k.jpg")
	stone.albedo_color = Color(0.72, 0.67, 0.62)
	stone.uv1_triplanar = true
	stone.uv1_scale = Vector3(0.7, 0.7, 0.7)
	stone.roughness = 0.92
	var y := -0.25
	for s in [[1.15, 0.43], [0.85, 0.18], [0.36, 0.5], [0.58, 0.1]]: # two steps, a post, the slab the lamp stands on
		var m := MeshInstance3D.new()
		m.mesh = lv._stone_mesh(Vector3(s[0], s[1], s[0]))
		m.material_override = stone
		m.position.y = y + s[1] * 0.5
		add_child(m)
		y += s[1]
	var face := atan2(at.x - position.x, at.z - position.z)
	rotation.y = face
	lv.world.add_box(Vector2(position.x, position.z), Vector2(0.575, 0.575), face, position.y - 0.3, position.y + 0.18)
	lv.world.add_box(Vector2(position.x, position.z), Vector2(0.29, 0.29), face, position.y, position.y + 0.96)
	var diya := (lv._scene("brass_diya_lantern") as PackedScene).instantiate() as Node3D
	diya.scale = Vector3.ONE * 1.5
	diya.position.y = y
	add_child(diya)
	flame = Node3D.new()
	flame.position.y = y + 0.16
	add_child(flame)
	_garland(Vector3(0, y - 0.1, 0), 0.31, 22, 0.05)
	# marigolds laid on the step
	for i in 7:
		var a := -0.9 + i * 0.3
		_bloom(Vector3(sin(a) * 0.36, 0.4, cos(a) * 0.36), 0.045, i)


func _garland(c: Vector3, half: float, n: int, dip: float) -> void:
	for i in n * 2:
		var k := float(i) / (n * 2) * 4.0
		var side := int(k)
		var u := k - side
		var p := Vector2(lerpf(-half, half, u), half).rotated(-PI * 0.5 * side)
		_bloom(c + Vector3(p.x, -sin(u * PI) * dip * 2.4, p.y), 0.036, i)


static var _petal: SphereMesh
static var _gold: Array = []


func _bloom(p: Vector3, r: float, i: int) -> void:
	if _petal == null:
		_petal = SphereMesh.new()
		_petal.radius = 1.0
		_petal.height = 1.5
		_petal.radial_segments = 8
		_petal.rings = 4
		for c in [Color(0.95, 0.42, 0.03), Color(0.98, 0.66, 0.06)]:
			var m := StandardMaterial3D.new()
			m.albedo_color = c
			m.roughness = 0.85
			_gold.append(m)
	var b := MeshInstance3D.new()
	b.mesh = _petal
	b.material_override = _gold[i % 2]
	b.scale = Vector3.ONE * r
	b.position = p
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(b)
