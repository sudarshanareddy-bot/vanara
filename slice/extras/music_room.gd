extends SliceExtra
## A find on the roofs: Tara's music room. Its door is locked, its window is open. Dust lies on everything, but not on the
## instrument under the cloth. He lifts the cloth, touches one string, and lays it back as it was.
## "at": the middle, "y": the roof it stands on, "scene": the step that plays it (nothing: with the key, here)

const H := 2.7 ## half its width
const TALL := 4.0

var held: Array = [] ## its walls and roof, set into the roof below: they do not hang in the air
var _near := Node3D.new() ## the walls and the roof between him and the picture
var _own := Node3D.new() ## the instrument that stands here: the scene brings its own
var _cloth: MeshInstance3D
var _string := 0
var _t := 0.0


func first() -> Dictionary:
	return {"y": 0.0, "scene": ""}


func begin() -> void:
	add_child(_near)
	var y: float = d.y
	var c := Vector2(d.at[0], d.at[1])
	var far := Node3D.new()
	add_child(far)
	var q := func(x: float, z: float) -> Vector2: return c + Vector2(x, z)
	var first_box := lv.world.boxes.size()
	SliceBronze.wall(lv, far, q.call(-H, H), q.call(H, H), y, y + TALL, 0.5)
	SliceBronze.wall(lv, far, q.call(H, -H), q.call(H, H - 0.25), y, y + TALL, 0.5)
	SliceBronze.wall(lv, far, q.call(-H, -H), q.call(H - 0.25, -H), y, y + 0.9, 0.5, false) # below the eye: it stays
	SliceBronze.wall(lv, far, q.call(-H, -H + 0.25), q.call(-H, H - 0.25), y, y + 0.8, 0.5, false)
	SliceBronze.wall(lv, _near, q.call(-H, -H), q.call(H - 0.25, -H), y + 0.9, y + TALL, 0.5)
	SliceBronze.wall(lv, _near, q.call(-H, -H + 0.25), q.call(-H, -0.95), y + 0.8, y + TALL, 0.5) # left of the window
	SliceBronze.wall(lv, _near, q.call(-H, 0.95), q.call(-H, H - 0.25), y + 0.8, y + TALL, 0.5)
	var roof := SurfaceTool.new()
	roof.begin(Mesh.PRIMITIVE_TRIANGLES)
	SliceBronze.block(roof, Vector3(c.x, y + TALL + 0.75, c.y), Vector3(H + 0.7, 0.18, H + 0.7), 0.0, 0.95, 0.08)
	SliceBronze.block(roof, Vector3(c.x, y + TALL + 1.05, c.y), Vector3(H - 0.1, 0.14, H - 0.1), 0.0, 1.0, 0.08)
	_mesh(roof.commit(), SliceBronze.stone(lv), _near)
	var box := lv.world.add_box(c, Vector2(H + 0.7, H + 0.7), 0.0, y + TALL + 0.55, y + TALL + 1.18)
	box.y0 = y + TALL + 0.55
	held = lv.world.boxes.slice(first_box)
	var wood := SurfaceTool.new() # the door, carved and shut, a bronze bar before it; a low seat, the instrument on it
	wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.0, 1.0]:
		SliceBronze.block(wood, Vector3(c.x + s * 0.56, y + 1.35, c.y - H - 0.28), Vector3(0.53, 1.3, 0.07), 0.0, 0.9, 0.03)
		for r in 3:
			SliceBronze.block(wood, Vector3(c.x + s * 0.56, y + 0.55 + r * 0.8, c.y - H - 0.37), Vector3(0.36, 0.28, 0.04), 0.0, 1.1, 0.04)
	SliceBronze.block(wood, Vector3(c.x + 0.7, y + 0.22, c.y + 0.7), Vector3(1.05, 0.2, 0.55), 0.0, 1.0, 0.05)
	_mesh(wood.commit(), _wood())
	var bar := SurfaceTool.new()
	bar.begin(Mesh.PRIMITIVE_TRIANGLES)
	SliceBronze.block(bar, Vector3(c.x, y + 1.45, c.y - H - 0.46), Vector3(1.25, 0.07, 0.05), 0.0, 1.0, 0.02)
	_mesh(bar.commit(), SliceBronze.bronze())
	add_child(_own)
	_veena(Vector3(c.x + 0.7, y + 0.42, c.y + 0.7))


func _mesh(m: Mesh, mat: Material, on_: Node3D = null) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = mat
	n.set_meta("dressed", true)
	n.top_level = true # all places here are those of the land
	(on_ if on_ else self).add_child(n)
	return n


static func _wood() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.36, 0.20, 0.11)
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.7
	return m


## A veena: a long neck on two gourds, seven strings.
func _veena(at: Vector3) -> void:
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.42, 0.17, 0.08)
	red.roughness = 0.35
	for q in [[-0.55, 0.26, 1.0], [0.62, 0.20, 0.8]]:
		var g := _mesh(SliceBronze.turned([[0.0, 0.0], [0.13, 0.02], [0.23, 0.11], [0.26, 0.22], [0.20, 0.34], [0.09, 0.40], [0.0, 0.41]], 18), red, _own)
		g.position = at + Vector3(q[0], 0.0, 0.0)
		g.scale = Vector3.ONE * q[2]
	var neck := SurfaceTool.new()
	neck.begin(Mesh.PRIMITIVE_TRIANGLES)
	SliceBronze.block(neck, at + Vector3(0.05, 0.40, 0), Vector3(0.85, 0.035, 0.06), 0.0, 1.0, 0.02)
	for i in 14:
		SliceBronze.block(neck, at + Vector3(-0.35 + i * 0.075, 0.445, 0), Vector3(0.006, 0.012, 0.06), 0.0, 1.3, 0.003)
	_mesh(neck.commit(), red, _own)
	var strings := SurfaceTool.new()
	strings.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		SliceBronze.block(strings, at + Vector3(0.05, 0.465, -0.04 + i * 0.02), Vector3(0.82, 0.0025, 0.0025), 0.0, 1.0, 0.001)
	_mesh(strings.commit(), SliceBronze.bronze(), _own)
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.62, 0.20, 0.24)
	cloth.roughness = 0.95
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	var st := SurfaceTool.new() # it hangs over neck and gourds down to the seat
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 28
	var k := 12
	var p := func(i: int, j: int) -> Vector3:
		var x := lerpf(-0.95, 0.95, float(i) / n)
		var z := lerpf(-0.42, 0.42, float(j) / k)
		var hump := maxf(exp(-pow((x + 0.55) / 0.30, 2.0)), exp(-pow((x - 0.62) / 0.26, 2.0)) * 0.8)
		var wide := lerpf(0.12, 0.27, hump)
		var up := 0.50 if absf(z) < wide else maxf(0.02, 0.50 - (absf(z) - wide) * 3.0)
		up *= 1.0 - smoothstep(0.82, 0.95, absf(x)) * 0.9
		return at + Vector3(x, up + 0.012 * sin(x * 23.0 + z * 9.0), z + 0.015 * sin(x * 17.0))
	for i in n:
		for j in k:
			for v in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]:
				st.add_vertex(p.call(v[0], v[1]))
	st.generate_normals()
	_cloth = _mesh(st.commit(), cloth, _own)


func tick(dt: float) -> void:
	var h := lv.hero
	var off := Vector2(h.position.x - d.at[0], h.position.z - d.at[1])
	var inside := absf(off.x) < H + 0.1 and absf(off.y) < H and absf(h.position.y - d.y) < 3.0
	_near.visible = not inside
	_t += dt
	if d.scene != "":
		_own.visible = lv.played == null or not lv.played.on
		if not on and lv.story.holds(["done:" + d.scene]):
			finish()
			lv.devotion.keep({"petals": 1})
		return
	if _string == 2 and _t > 3.4:
		_string = 3
		_cloth.visible = true
		lv.hud.toast("He lays the cloth back as it was")
		if not on:
			finish()
			lv.devotion.keep({"petals": 1})
	if not inside or _string >= 2 or off.distance_to(Vector2(0.7, 0.7)) > 1.9:
		return
	lv.tip = "[s_interact]  %s" % ["Lift the cloth", "Touch one string"][_string]
	if Input.is_action_just_pressed("s_interact"):
		_t = 0.0
		h.play_action("PickUp_Table" if h.anim.has_animation("PickUp_Table") else "Interact", 1.0, 0.15)
		if _string == 0:
			_string = 1
			_cloth.visible = false
			lv.hud.toast("Dust lies on everything in his mother's room, but not on this. Somebody comes here, and does not play")
		else:
			_string = 2
			lv.audio.play_at("bell", Vector3(d.at[0], d.y + 0.8, d.at[1]), -4.0, 1.9)


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		_string = 3
