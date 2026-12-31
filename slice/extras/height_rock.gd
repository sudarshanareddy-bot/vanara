extends "res://slice/extras/find.gd"
## The rock where two brothers were measured as they grew (The First Lamp of Harvest): a tall boulder with two rows of
## scratches side by side and one small scratch low down. A find like any other (find.gd): "what": "" and this draws it.

func begin() -> void:
	super()
	var rock := MeshInstance3D.new()
	rock.mesh = SliceBoulders.models()[0]
	var stone := StandardMaterial3D.new()
	stone.albedo_texture = lv._tex("mossy_rock/mossy_rock_diff_1k.jpg")
	stone.albedo_color = Color(0.86, 0.80, 0.72)
	stone.uv1_triplanar = true
	stone.uv1_scale = Vector3.ONE * 0.4
	stone.roughness = 0.95
	rock.material_override = stone
	var box := rock.mesh.get_aabb()
	var tall := 2.7
	var k := tall / maxf(box.size.y, 0.01)
	rock.scale = Vector3(k * 0.75, k, k * 0.6)
	rock.position = Vector3(0, -box.position.y * k - 0.25, 0)
	add_child(rock)
	var deep := box.size.z * k * 0.6 * 0.5
	lv.world.add_box(Vector2(global_position.x, global_position.z), Vector2(box.size.x * k * 0.3, deep * 0.8), rotation.y, global_position.y - 0.5, global_position.y + tall - 0.4)
	# the scratches: cut lines, pale where the stone is fresh; two rows that climb together, and one alone at a child's height
	var cut := StandardMaterial3D.new()
	cut.albedo_color = Color(0.93, 0.90, 0.82)
	cut.roughness = 1.0
	var marks := [[0.0, 0.62]]
	for i in 7:
		marks.append([-0.24, 0.80 + i * 0.16])
		marks.append([0.24, 0.76 + i * 0.155])
	_faces = rock.mesh.generate_triangle_mesh()
	_rock = rock.transform
	for q in marks:
		_scratch(self, q[0], q[1], 0.20 if q[0] != 0.0 else 0.13, cut)
	if d.has("third"): # two fresh lines, one above the other, once these facts hold (The Lamps of Ayodhya)
		_third = Node3D.new()
		add_child(_third)
		for y in [1.84, 1.95]:
			_scratch(_third, 0.0, y, 0.22, cut)
		_third.visible = false


var _faces: TriangleMesh
var _rock: Transform3D
var _third: Node3D


func _process(_dt: float) -> void:
	if _third and not _third.visible and lv.story.holds(d.third):
		_third.visible = true


## A cut line in short pieces, each laid on the stone where it really is: nothing stands off from the rock.
func _scratch(on_: Node3D, x: float, y: float, wide: float, cut: Material) -> void:
	var bits := 5
	var back := _rock.affine_inverse()
	for i in bits:
		var px := x + (i - (bits - 1) * 0.5) * wide / bits
		var py := y + 0.06 * sin(y * 17.0) * (px - x)
		var hit := _faces.intersect_ray(back * Vector3(px, py, 3.0), (back.basis * Vector3(0, 0, -1)).normalized())
		if hit.is_empty():
			continue
		var p: Vector3 = _rock * (hit.position as Vector3)
		var out: Vector3 = (_rock.basis.inverse().transposed() * (hit.normal as Vector3)).normalized()
		if out.z < 0.0:
			out = -out
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(wide / bits * 1.12, 0.016, 0.012)
		m.mesh = b
		m.material_override = cut
		m.transform = Transform3D(Basis.looking_at(-out, Vector3.UP), p)
		on_.add_child(m)
