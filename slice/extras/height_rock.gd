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
	for q in marks:
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.20 if q[0] != 0.0 else 0.13, 0.016, 0.02)
		m.mesh = b
		m.material_override = cut
		m.position = Vector3(q[0], q[1], deep * (0.86 - 0.22 * absf(q[1] - 1.2)))
		m.rotation.z = 0.06 * sin(q[1] * 17.0)
		add_child(m)
