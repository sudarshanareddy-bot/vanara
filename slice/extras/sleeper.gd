class_name SliceSleeper
extends SliceExtra
## The Sleeping Asura: the hills at the end of the ravine rise and sink, because a giant sleeps under them. "at": the middle of
## the front of the first hill; the way over him goes towards +z. "mouth": id of the scene in which he opens his eyes.
## Three questions, each on ground that moves with his breath:
##   hollow  rain while he breathes OUT stays in the deep hollow; when he breathes in, his arm presses it together, and the
##           water carries leaf and Angada up on his shoulder. While he is full of breath the rain runs off.
##   roots   dead roots on his flank wake in rain and can be climbed. Twice he holds his breath: whoever moves then is shaken off.
##   hand    an open hand far down in the last gap drifts with his sleep. Three breaths of rain that follows it fill it; he
##           closes it, and the fist is the bridge.
## Then he wakes: the hills fall down (fall()), and only the flat ground of the bowl is left for the fight.
## The heights of the world are written anew while he breathes, so everybody goes up and down with the ground.

const IN := 1.5 ## seconds: he draws breath, holds it, lets it go, rests
const FULL := 2.5
const OUT := 1.7
const REST := 3.4
const ROUND := IN + FULL + OUT + REST
const X := 26 ## the hills: so far to both sides,
const Z := 50 ## and so far on
const G := 3 ## points a metre in the picture
const NICHE := Vector2(-4.5, 3.5) ## the hollow behind his arm
const WIDE := 2.3
const VINES := 4.5 ## where on his flank the roots hang
const PALM := 27.5
const GRIP := Color(0.44, 0.41, 0.34)

var breath := 0.0 ## 0 out, 1 in
var down := 0.0 ## 1: he has risen, the hills are gone
var eyes := 0.0 ## how far they are open
var clock := 0.0
var water := 0.0 ## in the hollow
var life := 0.0 ## of the roots
var hand := 0.0 ## how full it is
var fist := 0.0 ## 1: closed
var done_ := {} ## hollow, roots, hand, fallen

var _lo := PackedFloat32Array()
var _hi := PackedFloat32Array()
var _land := PackedFloat32Array()
var _skin: MeshInstance3D
var _riders: Array = [] ## [node, x, z, how deep it stands in the ground]
var _pour := 0.0
var _keeps := 0.0
var _pool: MeshInstance3D
var _raft: SliceWorld.Box
var _leaves: Array = []
var _green: SliceVines
var _alive := 0.0
var _held := 0.0 ## seconds he still holds his breath because of the small thing on his skin
var _asked := 0 ## how many times he has done so on this climb
var _hand: Node3D
var _fingers: Array = []
var _palm_water: MeshInstance3D
var _top: SliceWorld.Box
var _wrist: SliceVines
var _balls: Array = []
var _free := false
var _was := 0.0
var _drawn := -1.0
var _green_land: SliceLife
var _falling := false
var _out_t := -1.0


# ------------------------------------------------------------------ the shape of him, x to the side, u into the ravine: [out, in]
func _hill(x: float, u: float) -> Vector2:
	var w := lv.world
	var n := w._edge.get_noise_2d(x * 1.3 + 9.0, u * 1.3) if w else 0.0
	var bump := (w._noise.get_noise_2d(x * 5.0, u * 5.0) if w else 0.0) * 0.45
	var near := absf(x - VINES) < 3.4
	var n1 := 0.0 if absf(x - NICHE.x) < 5.0 else n * 1.2
	var y := Vector2.ZERO
	# the shoulder, with the hollow behind his forearm in it
	var up := pow(smoothstep(3.2 + n1, 6.2 + n1, u), 0.72)
	y += Vector2(6.1, 7.1) * up + Vector2.ONE * 0.5 * sin(x * 0.33 + 1.0) * up * smoothstep(6.0, 9.0, u) * (1.0 - smoothstep(11.0, 13.5, u))
	var side := absf(x - NICHE.x)
	var inner := minf(smoothstep(WIDE + 0.6, WIDE, side), minf(smoothstep(0.9, 1.7, u), smoothstep(6.6, 5.7, u)))
	# a bent arm: round, thick at the elbow, thinner towards the wrist
	var bow := Vector2(x - NICHE.x, minf(u - 3.6, 0.0) * 1.05).length() - (WIDE + 1.15)
	var thick := 1.45 + 0.28 * sin(x * 0.7 + 2.0)
	var arm := sqrt(maxf(0.0, 1.0 - pow(bow / thick, 2.0))) * (1.0 - smoothstep(4.2, 5.6, u))
	y = y.max(Vector2(0.95, 7.4) * arm)
	y = y.lerp(Vector2(0.12, 0.9), inner)
	# his flank: ribs under the earth
	var rib := 0.55 * sin(x * 1.25 + 0.6) * (0.25 if near else 1.0)
	var n2 := 0.0 if near else n * 1.0
	y += Vector2(5.6, 5.6) * (smoothstep(13.6, 15.2, u) if near else pow(smoothstep(13.8 + n2 + rib, 16.2 + n2 + rib, u), 0.72))
	# the gap in which his hand lies
	var gap := smoothstep(22.2 + n * 0.5, 23.4 + n * 0.5, u) * (1.0 - smoothstep(31.0 + n * 0.5, 32.0 + n * 0.5, u))
	y = y.lerp(Vector2(3.6, 3.8), gap)
	# his head: a brow, a nose between two hollows
	var front := -1.3 * exp(-pow(x / 0.75, 2.0)) + 0.5 * exp(-pow((absf(x) - 1.9) / 0.8, 2.0))
	var r := Vector2(x / 9.0, (u - 43.0 - front) / 7.0).length()
	y += Vector2(6.0, 6.3) * (1.0 - smoothstep(0.5, 1.02, r))
	return y + Vector2(bump, bump) * (1.0 - inner) * (1.0 - arm) * smoothstep(3.0, 6.0, u)


func _here(x: float, z: float) -> Vector2: ## in his own directions
	return Vector2(x - float(d.at[0]), z - float(d.at[1]))


func _place(x: float, u: float, y: float) -> Vector3:
	return Vector3(float(d.at[0]) + x, y, float(d.at[1]) + u)


## How high his skin lies here now.
func skin(x: float, u: float) -> float:
	var h := _hill(x, u)
	return lerpf(h.x, h.y, breath)


func keeps_clear(x: float, z: float) -> bool:
	var p := _here(x, z)
	return absf(p.x) < X and p.y > -3.0 and p.y < Z


func no_grass(x: float, z: float) -> bool:
	return keeps_clear(x, z)


func begin() -> void:
	_green_land = SliceLife.of(lv)
	var w := lv.world
	for j in Z + 1:
		for i in X * 2 + 1:
			var h := _hill(i - X, j)
			_lo.append(h.x)
			_hi.append(h.y)
			_land.append(w.heights[_cell(i, j)])
	_draw_hills()
	_draw_trees()
	_draw_hollow()
	_draw_roots()
	_draw_hand()
	_draw_eyes()
	_lay(true)


func _cell(i: int, j: int) -> int:
	return (int(d.at[1]) + j - lv.world.z0) * (lv.world.wide + 1) + int(d.at[0]) + i - X - lv.world.x0


func _draw_hills() -> void:
	var wide := X * 2 * G + 1
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	var col := PackedColorArray()
	var uv := PackedVector2Array()
	var hs: Array = []
	for j in (Z + 1) * G:
		for i in wide:
			hs.append(_hill(i / float(G) - X, j / float(G) - 1.0))
	var w := lv.world
	for j in (Z + 1) * G:
		for i in wide:
			var x := i / float(G) - X
			var u := j / float(G) - 1.0
			var h: Vector2 = hs[j * wide + i]
			var p := _place(x, u, 0)
			var gx: Vector2 = (hs[j * wide + mini(i + 1, wide - 1)] - hs[j * wide + maxi(i - 1, 0)]) * G * 0.5
			var gz: Vector2 = (hs[mini(j + 1, (Z + 1) * G - 1) * wide + i] - hs[maxi(j - 1, 0) * wide + i]) * G * 0.5
			var steep := smoothstep(0.9, 1.9, Vector2(gx.y, gz.y).length()) # as steep as it ever is
			var under := lerpf(-0.6, 0.0, smoothstep(0.0, 0.35, h.x))
			var out := Vector3(-gx.y, 0.8, -gz.y).normalized()
			var own := absf(x - VINES) < 2.6 and u > 12.0 and u < 18.0 or absf(x - NICHE.x) < WIDE + 0.3 and u > 0.9 and u < 6.5
			var much := steep * (0.35 if own else 1.0)
			var push := out * (w.split.get_noise_3d(p.x * 1.5, h.x * 2.2, p.z * 1.5) * 0.75 + w.split.get_noise_3d(p.x * 4.0 + 90.0, h.x * 5.0, p.z * 4.0) * 0.28) * much
			a.append(p + Vector3(0, h.x + under, 0) + push)
			b.append(p + Vector3(0, h.y + under, 0) + push)
			col.append(Color(0.0, lv.corruption_at(p.x, p.z), 0.0, 1.0 - steep)) # no alpha: rock
			uv.append(Vector2(0.45 * (1.0 - steep), 0.0)) # earth that somebody has pulled over himself
	_skin = SliceExtra.sheet(lv, a, col, uv, wide, lv._ground_material(), b)
	_skin.custom_aabb = AABB(_place(-X, -2, -20), Vector3(X * 2, 45, Z + 4))


## Dead trees stand on him. They nod when he breathes.
func _draw_trees() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 48
	for q in [[-14.5, 9.0, 1.1, 1], [9.5, 8.0, 0.9, 2], [-10.0, 18.5, 1.0, 3], [14.0, 19.0, 1.15, 4], [-17.0, 27.0, 1.0, 5], [16.5, 35.0, 1.1, 0], [-7.5, 41.0, 0.8, 6], [6.0, 44.0, 0.9, 1], [-13.0, 36.0, 1.0, 2], [2.0, 9.5, 0.6, 7], [-1.5, 19.5, 0.6, 8]]:
		var m := MeshInstance3D.new()
		m.mesh = lv._make_tree_mesh(q[3])
		m.scale = Vector3.ONE * float(q[2])
		m.rotation.y = rng.randf() * TAU
		_ride(m, q[0], q[1], 0.25)
	var kinds := SliceBoulders.models()
	var stone := SliceBoulders.material(lv.ground_mask)
	stone.set_shader_parameter("rock_alive", 0.0)
	for i in 64: # stones that the rain washed out of the earth on him, most of them along the edges
		var x := rng.randf_range(-20, 20)
		var u: float = [5.6, 9.0, 12.4, 16.8, 20.8, 34.8, 38.0, 42.0][i % 8] + rng.randf_range(-0.9, 0.9)
		if absf(x - VINES) < 3.6 and u > 11.0 and u < 18.5 or absf(x - NICHE.x) < WIDE + 2.0 and u < 7.5 or absf(x) < 3.4 and u > 19.0:
			continue
		var by := _place(x, u, 0)
		if [Vector2.ZERO, Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)].any(func(q: Vector2) -> bool: return lv.height_at(by.x + q.x, by.z + q.y) > skin(x, u) - 0.5) or absf(skin(x, u + 0.5) - skin(x, u - 0.5)) > 0.8 or absf(skin(x + 0.5, u) - skin(x - 0.5, u)) > 0.8: # in the cliff, or on a steep place: nothing lies there
			continue
		var m := MeshInstance3D.new()
		m.mesh = kinds[i % kinds.size()]
		m.material_override = stone
		var s := rng.randf_range(0.18, 0.55) * (1.6 if i % 9 == 0 and absf(x) > 9.0 else 1.0)
		m.scale = Vector3(s, s * rng.randf_range(0.7, 1.0), s)
		m.rotation.y = rng.randf() * TAU
		_ride(m, x, u, 0.2 * s) # deeper, and the small ones are gone in the earth
	for q in [[-12.0, 5.8], [8.5, 5.4], [12.5, 16.4], [-3.0, 16.6], [-9.5, 16.9], [3.0, 38.4], [-4.5, 39.0]]: # dead roots hang over the edges
		var v := SliceVines.new()
		v.tangle(Vector3.ZERO, Vector3.FORWARD, Vector3.RIGHT, int(q[1] * 7.0))
		v.show_life(0.0, 0.0, 0.0)
		v.set_meta("hangs", true)
		_ride(v, q[0], q[1], 0.45)


func _ride(n: Node3D, x: float, u: float, deep := 0.0) -> void:
	n.set_meta("dressed", true)
	lv.add_child(n)
	n.position = _place(x, u, skin(x, u) - deep)
	_riders.append([n, x, u, deep])


func _draw_hollow() -> void:
	_pool = SliceWater.pool(WIDE * 2.0 + 1.3)
	_pool.set_meta("dressed", true)
	_pool.visible = false
	lv.add_child(_pool)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for q in [[0.1, 0.1, 2.7], [-1.5, 1.2, 1.2], [1.5, -1.0, 1.1], [1.4, 1.3, 0.9]]:
		var l := SliceDownpour.leaf(rng, q[2])
		lv.add_child(l)
		l.rotation.y = rng.randf() * TAU
		l.visible = false
		_leaves.append([l, q[0], q[1]])
	_raft = lv.world.add_box(Vector2(float(d.at[0]) + NICHE.x, float(d.at[1]) + NICHE.y), Vector2(1.9, 1.7), 0.0, -3.0, -1.0)


func _draw_roots() -> void:
	var faces := PackedVector3Array()
	for j in range(int(12.5 * G), int(17.5 * G)):
		for i in range(int((VINES - 3.5) * G), int((VINES + 3.5) * G)):
			var v: Array[Vector3] = []
			for q in [[0, 0], [1, 0], [1, 1], [0, 1]]:
				var x: float = float(i + q[0]) / G
				var u: float = float(j + q[1]) / G
				v.append(_place(x, u, _hill(x, u).x))
			faces.append_array([v[0], v[1], v[2], v[0], v[2], v[3]])
	var rock := TriangleMesh.new()
	rock.create_from_faces(faces)
	_green = SliceVines.new()
	lv.add_child(_green)
	_green.grow(lv, rock, _place(VINES, 15.2, _hill(VINES, 15.6).x), Vector3.FORWARD, Vector3.RIGHT, 1.9, _hill(VINES, 13.6).x, 11)
	_green.show_life(0.0, 0.0, 0.0)


## His open hand: it looks like boulders until one sees that there are five.
func _draw_hand() -> void:
	_hand = Node3D.new()
	_hand.set_meta("hangs", true)
	lv.add_child(_hand)
	var m := SliceBoulders.material(lv.ground_mask)
	m.set_shader_parameter("rock_alive", 0.0)
	var palm := _limb(_hand, m, [Vector3(0, -0.35, -0.75), Vector3(0, -0.35, 0.45)], 1.15, 1.25)
	palm.scale = Vector3(1.05, 0.62, 1.0)
	_limb(_hand, m, [Vector3(0, -0.7, 1.0), Vector3(0.3, -1.9, 3.2), Vector3(0.7, -4.4, 5.6)], 0.78, 1.35)
	for i in 5:
		var thumb := i == 4
		var root := Node3D.new()
		_hand.add_child(root)
		root.position = Vector3(1.15, -0.15, 0.1) if thumb else Vector3(-0.93 + i * 0.62, -0.15, -1.45)
		root.rotation.y = -1.15 if thumb else 0.16 - i * 0.10
		var at := root
		var joints := []
		for k in 3:
			var j := Node3D.new()
			at.add_child(j)
			var long: float = [0.95, 0.72, 0.55][k] * (0.85 if thumb or i == 3 else 1.0)
			_limb(j, m, [Vector3.ZERO, Vector3(0, 0, -long)], 0.36 - k * 0.05, 0.32 - k * 0.05)
			var next := Node3D.new()
			j.add_child(next)
			next.position.z = -long
			at = next
			joints.append(j)
		_fingers.append([joints, thumb])
	_palm_water = MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 1.0
	disc.bottom_radius = 0.8
	disc.height = 0.05
	_palm_water.mesh = disc
	_palm_water.material_override = SliceWater.mat("pool.gdshader", "spring")
	_hand.add_child(_palm_water)
	_wrist = SliceVines.new()
	_hand.add_child(_wrist)
	_wrist.tangle(Vector3(0.1, -1.1, 1.6), Vector3.FORWARD, Vector3.RIGHT, 21)
	_wrist.show_life(0.0, 0.0, 0.0)
	_top = lv.world.add_box(Vector2(float(d.at[0]), float(d.at[1]) + PALM), Vector2(1.45, 1.5), 0.0, -4.0, -3.0)


## A round limb through these points.
func _limb(on_: Node3D, m: Material, pts: Array, r0: float, r1: float) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 9
	var rings := []
	for i in pts.size():
		var way: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var a := way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).normalized()
		var b := way.cross(a)
		var r := lerpf(r0, r1, float(i) / (pts.size() - 1))
		for cap in ([-0.92, -0.6, 0.0] if i == 0 else [0.0, 0.6, 0.92] if i == pts.size() - 1 else [0.0]):
			var ring := []
			for k in N:
				var q := (a * cos(TAU * k / N) + b * sin(TAU * k / N)) * r * sqrt(1.0 - cap * cap)
				var knob := 1.0 + 0.07 * sin(k * 2.7 + i * 1.9 + r * 9.0)
				ring.append(pts[i] + q * knob + way * r * cap)
			rings.append(ring)
	for i in rings.size() - 1:
		for k in N:
			var l: int = (k + 1) % N
			for v: Vector3 in [rings[i][k], rings[i + 1][k], rings[i][l], rings[i][l], rings[i + 1][k], rings[i + 1][l]]:
				st.add_vertex(v)
	for k in range(1, N - 1): # both ends
		for v: Vector3 in [rings[0][0], rings[0][k], rings[0][k + 1], rings[-1][0], rings[-1][k + 1], rings[-1][k]]:
			st.add_vertex(v)
	st.generate_normals()
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = m
	n.set_meta("dressed", true)
	on_.add_child(n)
	return n


func _draw_eyes() -> void:
	for s in [-1.0, 1.0]:
		var n := Node3D.new()
		lv.add_child(n)
		n.set_meta("hangs", true)
		var ball := MeshInstance3D.new()
		var o := SphereMesh.new()
		o.radius = 0.62
		o.height = 1.24
		ball.mesh = o
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = """
shader_type spatial;
varying vec3 at;
void vertex() { at = VERTEX / 0.62; }
void fragment() {
	float r = length(at.xy) + step(at.z, 0.0) * -9.0;
	r = at.z < 0.0 ? length(at.xy) : 9.0; // he looks the way they came
	float vein = sin(atan(at.y, at.x) * 23.0 + r * 9.0) * 0.5 + 0.5;
	vec3 c = mix(vec3(0.30, 0.20, 0.12), vec3(0.22, 0.07, 0.04), smoothstep(0.5, 1.0, r));
	c = mix(mix(vec3(0.95, 0.52, 0.10), vec3(0.62, 0.20, 0.04), vein), c, smoothstep(0.44, 0.50, r));
	c = mix(vec3(0.01), c, smoothstep(0.09, 0.12, abs(at.x) * 1.9 + abs(at.y) * 0.28));
	ALBEDO = c;
	EMISSION = c * smoothstep(0.52, 0.40, r) * 0.7;
	ROUGHNESS = 0.12;
}"""
		ball.material_override = m
		n.add_child(ball)
		var lids := []
		for up in [1.0, -1.0]:
			var lid := MeshInstance3D.new()
			lid.mesh = _lid(up)
			lid.material_override = lv._ground_material()
			n.add_child(lid)
			lids.append(lid)
		n.set_meta("dressed", true)
		_balls.append([n, lids, s * 1.9])


## Half a shell that closes over the eye, with a thick edge.
func _lid(up: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(Color(0, 0, 0, 1))
	st.set_uv(Vector2(0.75, 0))
	const A := 12
	const B := 6
	var at := func(i: int, j: int) -> Vector3: # from ear to ear, from the edge backwards
		var a := PI * i / A
		var b := PI * 0.62 * j / B
		var r := 0.70 + 0.05 * sin(a * 7.0) * sin(b * 4.0) + (0.05 if j == 0 else 0.0)
		return Vector3(cos(a), sin(a) * sin(b) * up, -sin(a) * cos(b)) * r
	for i in A:
		for j in B:
			var q := [at.call(i, j), at.call(i + 1, j), at.call(i, j + 1), at.call(i + 1, j + 1)]
			for k in ([0, 2, 1, 1, 2, 3] if up > 0.0 else [0, 1, 2, 1, 3, 2]):
				st.add_vertex(q[k])
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


# ------------------------------------------------------------------ what the rain does
func gifted(what: String, at: Vector3, _dir: Vector3, reach: float) -> void:
	if what != "varuna" or down > 0.0:
		return
	var p := _here(at.x, at.z)
	if p.distance_to(NICHE) < reach * 0.5 + 1.6:
		if breath < 0.45 and water < 0.5:
			_pour = 1.0
			_keeps = 17.0
			_say("deep", "The hollow holds the rain while he breathes out")
		elif water < 0.5:
			SliceFx.splash(lv, _place(NICHE.x, -0.6, 1.0), 1.6)
			_say("runs_off", "His arm is closed now, and the rain runs off. Wait until he breathes out")
	if absf(p.x - VINES) < reach * 0.5 + 1.8 and p.y > 11.5 and p.y < 18.0 and not done_.get("roots", false):
		_alive = 34.0


func _say(id_: String, words: String) -> void:
	if not done_.has("said_" + id_):
		done_["said_" + id_] = true
		lv.hud.toast(words)


func gift_spots(what: String) -> Array:
	if what != "varuna" or down > 0.0:
		return []
	var out := []
	if water < 0.5 and not done_.get("hollow", false):
		out.append(_place(NICHE.x, NICHE.y, skin(NICHE.x, NICHE.y)))
	if _alive <= 0.0 and not done_.get("roots", false):
		out.append(_place(VINES, 13.4, skin(VINES, 13.4)))
	if fist <= 0.0 and done_.get("roots", false):
		out.append(Vector3(_hand.position.x, skin(0, PALM), _hand.position.z))
	return out


# ------------------------------------------------------------------ may he hold on here?
func rock_holds(p: Vector3) -> int:
	var q := _here(p.x, p.z)
	if down >= 1.0 or q.y < -1.5 or q.y > Z or absf(q.x) > X:
		return 0
	if absf(q.x - VINES) < 2.3 and q.y > 12.6 and q.y < 16.8 and (life > 0.55 or _free):
		return 1
	return -1


func swallows(p: Vector3) -> bool:
	var q := _here(p.x, p.z)
	return down <= 0.0 and q.y > 22.0 and q.y < 33.0 and p.y < 9.2


func all_open() -> void:
	_free = true


func steps() -> Array:
	if not _free:
		return []
	var out := []
	for k in 4:
		out.append(_place(NICHE.x, NICHE.y, 0.3 + k * 1.8))
		out.append(_place(VINES, 14.0, 6.0 + k * 1.7))
	out.append(_place(0, PALM, 11.4))
	return out


func parts() -> Array:
	return ["hollow", "roots", "hand", "fallen"].map(func(q): return {"id": q})


func has_done(part: String) -> bool:
	return done_.get(part, false) == true


func sign_at() -> Vector3:
	return _place(0, 34, 12.5)


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	if down >= 1.0:
		return
	_breathe(dt)
	_tick_hollow(dt)
	_tick_roots(dt)
	_tick_hand(dt)
	_lay(false)
	_carry_him()
	if lv.tip == "" and not lv.in_scene():
		lv.tip = _what_now()


## He stands on the leaf that floats in the hollow (slice/how.json).
func on_leaf() -> bool:
	var h := lv.hero.position
	var q := _here(h.x, h.z)
	return water > 0.5 and absf(q.x - NICHE.x) < WIDE and absf(q.y - NICHE.y) < 2.4 and h.y > skin(NICHE.x, NICHE.y) + 0.3


## What he can do where he stands, with the button for it.
func _what_now() -> String:
	var h := lv.hero
	var q := _here(h.position.x, h.position.z)
	if not done_.get("hollow", false) and q.distance_to(NICHE) < 10.0 and q.y < 6.5:
		if water < 0.5:
			return "[s_gift], then [s_attack]  Rain into the hollow" if breath < 0.45 else "Wait until he breathes out"
		if on_leaf():
			return "Stay on the leaf until he breathes in" if breath < 0.9 else "Now run up onto his shoulder"
		return "[s_jump]  Jump onto the leaf in the hollow" if breath < 0.3 else "Wait until he breathes out"
	if done_.get("hollow", false) and not done_.get("roots", false) and q.y > 6.0 and q.y < 14.5 and absf(q.x - VINES) < 9.0 and not h.mover.on_climb():
		return "[s_gift], then [s_attack]  Rain on the dead roots" if life < 0.55 else "Run against the green roots to climb"
	if done_.get("roots", false) and q.y > 15.0 and q.y < 23.0:
		if fist <= 0.0:
			return "[s_gift], then hold [s_attack]  Keep the rain over the hand"
		if fist >= 1.0:
			return "[s_jump]  Leap over the closed fist"
	return ""


func _breathe(dt: float) -> void:
	if _held > 0.0:
		_held -= dt
		return
	var before := fposmod(clock, ROUND)
	clock += dt
	var t := fposmod(clock, ROUND)
	breath = smoothstep(0.0, IN, t) * (1.0 - smoothstep(IN + FULL, IN + FULL + OUT, t))
	var near := _here(lv.hero.position.x, lv.hero.position.z).y
	if near < -34.0:
		return
	if t < before: # the ground draws breath
		lv.audio.play_at("roar", _place(0, 20, 6), -17.0, 0.32)
		lv.kick(0.07)
	elif before < IN + FULL and t >= IN + FULL:
		lv.audio.play_at("roar", _place(0, 34, 8), -13.0, 0.24)
		for x in [-9.0, -2.0, 3.0, 11.0]: # dust runs out from under the hills
			SliceFx.burst(lv, _place(x, -0.8, 0.3), "dust", Vector3(0, 0.3, -1), 0.9)


## The world's ground as he lies now.
func _lay(all: bool) -> void:
	var now := breath + down * 10.0
	if not all and absf(now - _drawn) < 0.004:
		return
	_drawn = now
	var hs := lv.world.heights
	var n := 0
	var left := 1.0 - down
	for j in Z + 1:
		var k := _cell(0, j)
		for i in X * 2 + 1:
			hs[k] = lerpf(_land[n], maxf(_land[n], _lo[n] + (_hi[n] - _lo[n]) * breath), left) # when he is gone it is the land itself again, also where that lies lower than 0
			k += 1
			n += 1
	lv.world.heights = hs
	_skin.set_blend_shape_value(0, breath)
	_skin.scale.y = maxf(left, 0.001)
	_skin.position.y = -0.9 * down
	_skin.visible = down < 1.0
	for r in _riders:
		if r[0].visible:
			r[0].position.y = skin(r[1], r[2]) * left - r[3]
	_green.position.y = breath
	for b in _balls:
		var y0 := 3.0 + 11.6 + breath
		b[0].position = _place(b[2], 37.9, y0 * left - down * 2.0)
		b[1][0].rotation.x = 0.15 + eyes * 0.62
		b[1][1].rotation.x = -0.1 - eyes * 0.42


func _carry_him() -> void:
	var h := lv.hero
	var q := _here(h.position.x, h.position.z)
	if q.y < -1.5 or h.dead or h.mounted:
		return
	# nobody rides up on the arm itself: he moves it, and brushes him off
	var side := absf(q.x - NICHE.x)
	if breath > 0.12 and breath < 0.98 and _was < breath and q.y < 1.9 and side < WIDE + 2.2 and h.mover.state == "ground" and h.position.y > 1.2 and water < 0.5:
		_shake_off(Vector3(0, 3.5, -5.5))
	elif breath > 0.12 and _was < breath and side > WIDE + 0.2 and side < WIDE + 2.2 and q.y < 4.4 and h.mover.state == "ground" and h.position.y > 1.2 and h.position.y < 6.6:
		_shake_off(Vector3(signf(q.x - NICHE.x) * 5.0, 3.5, -3.0))
	_was = breath
	if swallows(h.position) and h.mover.state != "fly": # down there is nothing but the dark and a hand
		if _out_t < 0.0:
			_out_t = 0.0
			lv.audio.play_at("roar", h.position, -9.0, 0.5)
			_say("tossed", "The hand shakes him off like a fly")
	if _out_t >= 0.0:
		_out_t += get_process_delta_time()
		if _out_t > 0.3:
			_out_t = -1.0
			h.mover.place(_place(1.5, 20.0, skin(1.5, 20.0)))
			h.position = h.mover.pos
			lv.kick(0.4)


func _shake_off(way: Vector3) -> void:
	var h := lv.hero
	h.mover.pos.y += 0.3
	h.mover._go("air")
	h.mover.vel = way
	h.mover._no_grab = 0.7
	lv.kick(0.35)
	lv.audio.play_at("roar", h.position, -10.0, 0.6)
	SliceFx.burst(lv, h.position, "dust", way.normalized(), 1.2)


func _tick_hollow(dt: float) -> void:
	var h := lv.hero
	var q := _here(h.position.x, h.position.z)
	var in_it := absf(q.x - NICHE.x) < WIDE and absf(q.y - NICHE.y) < 2.2 and h.position.y < 7.8
	_keeps -= dt
	if _keeps <= 0.0 and not in_it:
		_pour = 0.0
	water = move_toward(water, _pour, dt * (0.9 if _pour > water else 0.35))
	_pool.visible = water > 0.02
	var floor_ := lerpf(0.12, 0.9, breath)
	var top := lerpf(floor_, lerpf(0.72, 7.05, breath), water)
	_pool.position = _place(NICHE.x, NICHE.y + 0.1, top)
	for l in _leaves:
		l[0].visible = water > 0.05
		l[0].scale = Vector3.ONE * smoothstep(0.0, 0.7, water)
		l[0].position = _place(NICHE.x + l[1], NICHE.y + l[2], top - 0.05 + 0.02 * sin(lv.elapsed * 1.7 + l[1] * 5.0))
	var was := _raft.y1
	_raft.y1 = top + 0.05 if water > 0.6 else -1.0
	if _raft.y1 > 0.0 and in_it and h.mover.state == "ground" and (absf(h.position.y - was) < 0.5 or h.position.y < top):
		h.mover.pos.y = top + 0.05
		h.position.y = top + 0.05
	if q.y > 5.5 and h.position.y > 5.0 and q.y < 13.0 and h.mover.grounded() and not done_.get("hollow", false):
		_has("hollow")
		_green_land.wake(_place(NICHE.x, NICHE.y + 3.0, 6.0), 5.0)


func _tick_roots(dt: float) -> void:
	var h := lv.hero
	var q := _here(h.position.x, h.position.z)
	var on_it := h.mover.on_climb() and absf(q.x - VINES) < 3.0 and q.y > 12.0 and q.y < 17.5
	if not done_.get("roots", false):
		_alive -= dt
	life = move_toward(life, 1.0 if _alive > 0.0 or done_.get("roots", false) or on_it else 0.0, dt * (0.6 if _alive > 0.0 else 0.2))
	_green.show_life(life, 0.0, 0.0)
	if not on_it:
		if h.mover.grounded():
			_asked = 0
			if q.y > 15.5 and q.y < 23.0 and h.position.y > 10.0 and not done_.get("roots", false):
				_has("roots")
				_green_land.wake(_place(VINES, 16.5, 12.0), 5.0)
		return
	var far := (h.position.y - skin(VINES, 13.0)) / 5.6
	if _asked < 2 and _held <= 0.0 and far > [0.16, 0.52][_asked]:
		_asked += 1
		_held = 2.6
		lv.audio.play_at("roar", h.position, -7.0, 0.42)
		lv.kick(0.2)
		lv.hud.toast("He holds his breath. Hang still!", true)
	elif _held > 0.0 and _held < 1.8:
		lv.tip = "Hang still"
		if h._stick().length() > 0.3 or Input.is_action_just_pressed("s_jump"):
			_held = 0.0
			_asked = 0
			eyes = 0.3
			_shake_off(Vector3(0, 2.0, -5.0))
			_say("felt", "He has felt something, and shaken himself. When he holds his breath, do not move")


func _tick_hand(dt: float) -> void:
	eyes = move_toward(eyes, 0.0, dt * 0.25)
	var drift := sin(lv.elapsed * 0.42) * 4.2 * (1.0 - smoothstep(0.0, 0.6, fist)) # he dreams
	_hand.visible = true
	if fist <= 0.0:
		var rain: Vector3 = lv.gifts.rain_at() if lv.gifts is SlicePowers else Vector3.INF
		var near := rain != Vector3.INF and Vector2(rain.x - _hand.position.x, rain.z - _hand.position.z).length() < 2.9
		hand = clampf(hand + dt * (1.0 / 3.6 if near else -0.03), 0.0, 1.0)
		if near and hand > 0.15:
			_say("hand", "Rain gathers in the hand. Keep the cloud over it")
		if hand >= 1.0:
			fist = 0.001
			_has("hand")
			lv.audio.play_at("roar", _hand.position, -6.0, 0.4)
	else:
		if fist < 1.0 and fist + dt / 2.2 >= 1.0:
			lv.kick(0.4)
			lv.audio.play_at("hit1", _hand.position, 0.0, 0.5)
			_green_land.wake(_place(0, PALM, 11.0), 4.5)
		if fist < 0.45 and fist + dt / 2.2 >= 0.45:
			SliceFx.splash(lv, _hand.position + Vector3(0, 1, 0), 2.4)
		fist = minf(1.0, fist + dt / 2.2)
	var k := smoothstep(0.0, 1.0, fist)
	var up := smoothstep(0.25, 1.0, fist)
	var y := lerpf(6.6 + breath * 0.3, 10.45 + breath, up)
	_hand.position = _place(drift * (1.0 - k), PALM, y)
	_hand.rotation = Vector3(0, sin(lv.elapsed * 0.31) * 0.12 * (1.0 - k), 0)
	for f in _fingers:
		for i in 3:
			(f[0][i] as Node3D).rotation.x = lerpf(0.28, 1.45 if i > 0 else 1.05, k) + 0.05 * sin(lv.elapsed * 0.6 + i)
	_palm_water.visible = hand > 0.03 and fist < 0.6
	_palm_water.position = Vector3(0, 0.12 + 0.24 * hand - 0.4 * k, -0.35)
	_palm_water.scale = Vector3(1, 1, 1) * lerpf(0.35, 1.05, hand)
	_wrist.show_life(maxf(hand * 0.5, k), 0.0, 0.0)
	var closed := fist >= 1.0
	_top.y0 = y - 1.5 if closed else -4.0
	_top.y1 = y + 0.95 if closed else -3.0
	var h := lv.hero
	if closed and h.mover.state == "ground" and _top.local(h.position).abs().x < 1.6 and _top.local(h.position).abs().y < 1.65 and absf(h.position.y - _top.y1) < 0.5:
		h.mover.pos.y = _top.y1
		h.position.y = _top.y1


func _has(part: String) -> void:
	done_[part] = true
	lv.progress.want()


# ------------------------------------------------------------------ he wakes
## While the scene of his waking plays, tick() rests: he opens his eyes in its second picture and rises in its last.
func _process(dt: float) -> void:
	if down >= 1.0 or d.get("mouth", "") == "":
		return
	var s: SliceScene = lv.played if is_instance_valid(lv.played) else null
	if s and s.on and s.d.get("id", "") == d.mouth:
		var n: int = s.d.shots.size()
		if s._i >= 1:
			eyes = move_toward(eyes, 1.0, dt * 0.55)
		if s._i >= n - 1:
			_falling = true
		_lay(true)
	elif lv.story != null and not _falling and lv.missions.any(func(m): return m.id == d.mouth and m.done):
		_falling = true # he left the scene at once
	if _falling:
		_fall(dt)


func _fall(dt: float) -> void:
	if down == 0.0:
		lv.kick(1.0)
		lv.audio.play_at("roar", _place(0, 24, 6), 3.0, 0.5)
	if fmod(down, 0.12) + dt / 2.4 >= 0.12:
		for i in 5:
			var x := randf_range(-15, 15)
			var u := randf_range(2, 42)
			SliceFx.burst(lv, _place(x, u, skin(x, u) * (1.0 - down) + 0.4), "dust", Vector3.UP, 3.2)
			SliceFx.burst(lv, _place(x, u, skin(x, u) * (1.0 - down) + 0.6), "stones", Vector3.UP, 1.6)
	down = minf(1.0, down + dt / 2.4)
	var h := lv.hero
	if not (is_instance_valid(lv.played) and lv.played.on) and _here(h.position.x, h.position.z).y > 0.0:
		h.invuln = maxf(h.invuln, 1.0)
	if down >= 1.0:
		_gone()
	_lay(true)


func _gone() -> void:
	down = 1.0
	_falling = false
	for r in _riders:
		r[0].visible = false
	for b in _balls:
		b[0].visible = false
	for n in [_pool, _green, _hand, _skin]:
		n.visible = false
	for l in _leaves:
		l[0].visible = false
	for b in [_raft, _top]:
		b.y0 = -9.0
		b.y1 = -8.0
	_has("fallen")
	var h := lv.hero
	if _here(h.position.x, h.position.z).y > 1.0: # he has slid down with the earth
		h.mover.place(_place(0, 7.0, 0.5))
		h.position = h.mover.pos
	_drawn = -1.0


# ------------------------------------------------------------------ the save
func memory() -> Dictionary:
	return {"done": done_.duplicate()}


func recall(m: Dictionary) -> void:
	done_ = m.get("done", {}).duplicate()
	if done_.get("roots", false):
		life = 1.0
	if done_.get("hand", false):
		hand = 1.0
		fist = 0.999
	if done_.get("fallen", false):
		_gone()
		_lay(true)


func report() -> String:
	return "breath %.2f, water %.2f raft %.1f, roots %.2f (held %.1f), hand %.2f at x %.1f fist %.2f, down %.2f, %s" % [breath, water, _raft.y1, life, _held, hand, _hand.position.x, fist, down, str(done_.keys())]
