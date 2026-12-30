class_name SliceNameStone
extends Node3D
## A standing stone on which someone has written Rama's name in vermilion.
## Chanting the name before it fills the lotus; the first time, devotion grows
## and the letters keep a golden light. In the level's file: {id, at}.

const REACH := 2.4
const GLOW := 0.55
const NAME := "राम"

var lv: SliceLevel
var id := ""
var letters: Label3D
var light: OmniLight3D


func setup(level: SliceLevel, line: Dictionary) -> void:
	lv = level
	id = line.id
	name = "NameStone_" + id
	position = lv.ground(line.at)
	rotation.y = PI * 1.25 # its face to the camera
	var rock := StandardMaterial3D.new()
	rock.albedo_texture = lv._tex("rocky_trail/rocky_trail_diff_1k.jpg")
	rock.albedo_color = Color(0.92, 0.86, 0.78)
	rock.uv1_triplanar = true
	rock.uv1_scale = Vector3(0.55, 0.55, 0.55)
	rock.roughness = 0.95
	var foot := _block(Vector3(1.75, 0.42, 1.25), rock)
	foot.position.y = 0.02
	var slab := _block(Vector3(1.12, 2.0, 0.42), rock)
	slab.position = Vector3(0, 1.12, -0.1)
	slab.rotation = Vector3(-0.2, 0, 0.035) # old, and sunk a little to one side
	# the smooth face the name was written on
	var face := _block(Vector3(0.94, 1.36, 0.05), rock.duplicate())
	(face.material_override as StandardMaterial3D).albedo_color = Color(0.98, 0.88, 0.74)
	face.reparent(slab, false)
	face.position = Vector3(0, 0.18, 0.2)
	letters = word(150, 0.0052)
	letters.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	letters.shaded = true
	letters.outline_size = 0
	letters.modulate = Color(0.78, 0.07, 0.03)
	letters.position = Vector3(0, 0.26, 0.232)
	slab.add_child(letters)
	letters.visible = SliceDevotion.rama_known # before he knows Rama it is an old bare stone with a garland
	light = OmniLight3D.new()
	light.light_color = Color(1.0, 0.72, 0.32)
	light.light_energy = 0.0
	light.omni_range = 4.5
	light.position = Vector3(0, 1.5, 1.1)
	add_child(light)
	for i in 9: # marigolds along its foot
		var x := -0.72 + i * 0.18
		SliceLamp.bloom(self, Vector3(x, 0.26, 0.44 + 0.05 * sin(i * 2.4)), 0.075, i)
	for i in 11: # and a garland over its shoulders
		var u := i / 10.0
		SliceLamp.bloom(slab, Vector3(lerpf(-0.56, 0.56, u), 0.95 - sin(u * PI) * 0.17, 0.25), 0.058, i)
	lv.world.add_box(Vector2(position.x, position.z), Vector2(0.86, 0.6), rotation.y, position.y - 0.3, position.y + 0.23)
	lv.world.add_box(Vector2(position.x, position.z), Vector2(0.58, 0.32), rotation.y, position.y, position.y + 2.0)


func _block(size: Vector3, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = lv._stone_mesh(size)
	m.material_override = mat
	add_child(m)
	return m


## Rama's name as light or paint.
static func word(size: int, pixel: float) -> Label3D:
	var l := Label3D.new()
	l.text = NAME
	l.font = load("res://slice/assets/fonts/Eczar.ttf")
	l.font_size = size
	l.pixel_size = pixel
	l.outline_size = 10
	l.outline_modulate = Color(0.55, 0.16, 0.0, 0.85)
	l.modulate = Color(1.4, 0.86, 0.2)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return l


## The name rises from his lips.
func say(at: Vector3, n: int) -> void:
	if not SliceDevotion.rama_known: # he sits in silence: only the light grows
		create_tween().tween_property(light, "light_energy", 0.4 * n, 0.3)
		return
	var l := word(120, 0.0042 + 0.0008 * n)
	lv.add_child(l)
	var side: Vector3 = lv.cam.global_basis.x * [0.0, -0.75, 0.75][n % 3]
	l.global_position = at + Vector3(0, 0.3, 0)
	l.modulate.a = 0.0
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 1.0, 0.25)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.85, 0.25).from(0.0)
	tw.parallel().tween_property(l, "global_position", at + side + Vector3(0, 2.0, 0), 1.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.5)
	tw.tween_callback(l.queue_free)
	var up := create_tween()
	up.tween_property(light, "light_energy", 0.4 * n, 0.3)


func shine() -> void:
	lit(true)
	var tw := create_tween()
	tw.tween_property(light, "light_energy", 2.6, 0.15)
	tw.tween_property(light, "light_energy", GLOW, 1.4)


## Once he has chanted here the letters keep their light.
func lit(on: bool) -> void:
	letters.shaded = not on
	# red still, but burning, with a rim of gold: pale gold would be lost on the stone
	letters.modulate = Color(1.15, 0.2, 0.02) if on else Color(0.78, 0.07, 0.03)
	letters.outline_size = 22 if on else 0
	letters.outline_modulate = Color(1.6, 0.95, 0.25)
	light.light_energy = GLOW if on else 0.0
