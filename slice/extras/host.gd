class_name SliceHost
extends SliceExtra
## A whole army, only to be seen: thousands of soldiers drawn by the graphics card alone (host.gdshader), with the bodies of the
## game's own people made light (slice/assets/host, made by tools/host/make.sh) in three sizes for near, middle and far.
## They stand in ranks, cheer, run, fight, fall and throw, and step aside for Angada. They hit nothing and stop nobody.
## In a level's file, as an extra; docs/MAKING-LEVELS.md, "A whole army":
##   "troops": [{"id", "at": [x, z], "yaw": where they look (0: north), "files": side by side, "rows": one behind the other, "gap": 1.6, "loose": 0..1 out of line,
##               "who": VANARAS or a list, "foes": a list: each has one of these in front of him, "does": a word of DOES, "up": the floor they stand on (a wall),
##               "stream": so many metres run again and again, "speed": 5.4, "flags": banners in every block, "colour": "rama" | "lanka", "when": facts, without which they are away,
##               "then": [{"when": facts, "at", "yaw", "does", "stream", "speed", "gone": true}, ...] the last one whose facts hold counts; they run there}]
##   "flights": [{"from": [x, z, height], "wide", "deep", "to": [x, z, height], "over": how wide it comes down, "n", "what": "rock" | "tree" | "arrow" | "fire", "high", "secs", "every", "when", "until"}]
##   "clear": [[x, z, radius], ...] nobody stands there
## "anywhere": true: this troop stands on "clear" ground too. "dress": "6b2f8a" the colour of a troop's cloth and banners. In "when" also "cue:word": said by a scene, fx [secs, "extra:host:word"]; it stays said.
##   "cues": {"word": facts that say it too, for whoever skips the scene}
## Rakshasas who stand near him ("foes", or a troop of them that fights) fall under his blows, and others come after them: struck().
## Cost: one drawing call for each kind in each block of about 60 men; docs/SPEED.md.

const DIR := "res://slice/assets/host/"
const VANARAS := ["soldier", "hillman1", "scout", "bear", "hillman2"]
const RAKSHASAS := ["r_warrior", "r_shield", "r_pike"]
## four movements, each done by a quarter of them
const DOES := {
	"stand": ["stand", "stand", "ready", "stand"], "ready": ["ready", "ready", "stand", "ready"], "cheer": ["cheer", "cheer", "ready", "cheer"],
	"run": ["run", "run", "run", "run"], "walk": ["walk", "walk", "walk", "walk"], "fight": ["blows", "claws", "blows", "falls"],
	"throw": ["throw", "throw", "throw", "throw"], "shoot": ["shoot", "shoot", "shoot", "shoot"], "lose": ["falls", "falls", "blows", "falls"],
}
const NEAR := 10.0 ## metres from the eye: full bodies, then middle ones, then the lightest
const MIDDLE := 40.0
const BLOCK := 8 ## files and rows of one block
const FALL := 0.45 ## the share of "falls" at which the blow lands
const SHARE := [0.45, 0.7, 1.0] ## how many of them at Low, Medium, High

static var _bodies := {}
static var _mats := {}
static var _flag_mesh: ArrayMesh
var troops := {}
var clock := 0.0
var _t := 0.0
var _eye := Vector3.INF
var _flights: Array = []
var _near_land: ImageTexture
var _far_land: ImageTexture
var _near_at := Vector4()
var _far_at := Vector4()
var _way := PackedVector4Array()
var _share := 1.0
var said := {} ## the cues heard so far
var _joy := 0.0
var felled := 0 ## how many he has brought down here
var _prey: Array = [] ## the blocks of rakshasas he can strike: [block, index, ...]
var _down_t := {} ## who lies there: [block, index] -> when he is up again


func first() -> Dictionary:
	return {"troops": [], "flights": [], "clear": [], "plain": [], "cues": {}}


## "plain": [x0, z0, x1, z1]: no tree stands there, in the land or beyond its edge.
func on_plain(x: float, z: float) -> bool:
	return d.plain.size() == 4 and x > d.plain[0] and z > d.plain[1] and x < d.plain[2] and z < d.plain[3]


func sees_over(x: float, z: float) -> bool:
	return on_plain(x, z)


func no_trees(x: float, z: float) -> bool:
	return on_plain(x, z)


## A tower has fallen: they all shout, near and far.
func rejoice(secs := 9.0) -> void:
	_joy = secs
	lv.audio.play("wardrum", -2.0)


## A scene says: now they charge.
func cue(word: String, _at: Vector3, _scene: SliceScene) -> void:
	said[word] = true
	_t = 0.0


func memory() -> Dictionary:
	return {"on": on, "said": said.keys()}


func recall(m: Dictionary) -> void:
	super(m)
	for w in m.get("said", []):
		said[w] = true


func _holds(when: Array) -> bool:
	for w: String in when:
		if w.trim_prefix("!").begins_with("cue:"):
			var word := w.get_slice("cue:", 1)
			if (said.has(word) or d.cues.has(word) and lv.story.holds(d.cues[word])) == w.begins_with("!"):
				return false
		elif not lv.story.holds([w]):
			return false
	return true


## His blows reach those who only stand in the picture too: they fall, and after a while others stand in their place.
func struck(h: SliceHero, c: Dictionary) -> void:
	var at := h.global_position
	var ahead := h.forward()
	var far: float = float(c.get("range", 2.4)) + 1.7
	var wide: float = 360.0 if not c.get("shape", "") in ["arc", "line"] else maxf(float(c.get("arc", 110.0)), 110.0)
	var left := 7 if c.get("effect", "") != "" else 4
	for b: MultiMeshInstance3D in _prey:
		if not b.is_visible_in_tree():
			continue
		var off: Vector3 = b.global_position - at
		if Vector2(off.x, off.z).length() > 16.0:
			continue
		for i in b.multimesh.instance_count:
			var p: Vector3 = b.global_transform * b.multimesh.get_instance_transform(i).origin
			var to := Vector3(p.x - at.x, 0, p.z - at.z)
			if to.length() > far or to.length() > 0.6 and rad_to_deg(ahead.angle_to(to)) > wide * 0.5 or _down_t.has([b, i]):
				continue
			_fell(b, i, to)
			left -= 1
			if left <= 0:
				return


func _fell(b: MultiMeshInstance3D, i: int, to: Vector3) -> void:
	var q := b.multimesh.get_instance_custom_data(i)
	var f: Vector2 = body(b.get_meta("who")).get_meta("moves").falls
	_down_t[[b, i]] = [clock + f.y * (1.0 - FALL) / 15.0, q]
	b.multimesh.set_instance_custom_data(i, Color(fposmod(FALL - clock * 15.0 / f.y, 1.0), 0.9, q.b, q.a)) # the movement "falls", from the moment of the blow on
	felled += 1
	lv.kick(0.12)
	var p: Vector3 = lv.ground([lv.hero.position.x + to.x, lv.hero.position.z + to.z]) + Vector3(0, 1.2, 0)
	SliceFx.burst(lv, p, "ichor", (to.normalized() + Vector3.UP * 0.5).normalized(), 1.2)
	if felled % 2 == 0:
		lv.audio.play_at("hit1", p, -3.0, randf_range(0.8, 1.1))


func _rise() -> void:
	for k: Array in _down_t.keys():
		if clock > _down_t[k][0]:
			var q: Color = _down_t[k][1]
			k[0].multimesh.set_instance_custom_data(k[1], Color(q.r, minf(q.g, 0.74), q.b, q.a))
			_down_t.erase(k)


static func body(who: String) -> ArrayMesh:
	if not _bodies.has(who):
		_bodies[who] = load(DIR + who + ".res")
	return _bodies[who]


func begin() -> void:
	global_transform = Transform3D.IDENTITY
	_share = SHARE[clampi(lv.quality, 0, 2)]
	_way.resize(6)
	_maps()
	for q: Dictionary in d.troops:
		_troop(q)
	for q: Dictionary in d.flights:
		_flight(q)
	_process(0.0)


## The land as two pictures, so that the card itself knows how high each man stands.
func _maps() -> void:
	var w := lv.world
	var img := Image.create_from_data(w.wide + 1, w.deep + 1, false, Image.FORMAT_RF, w.heights.to_byte_array())
	_near_land = ImageTexture.create_from_image(img)
	_near_at = Vector4(w.x0, w.z0, w.wide, w.deep)
	var far: SliceFar = null
	for c in lv.get_children():
		if c is SliceFar:
			far = c
	const N := 160
	const S := 5.0
	var mid := Vector2(w.x0 + w.wide * 0.5, w.z0 + w.deep * 0.5)
	_far_at = Vector4(mid.x - N * S * 0.5, mid.y - N * S * 0.5, N * S, N * S)
	var h := PackedFloat32Array()
	h.resize(N * N)
	for j in N:
		for i in N:
			var x := _far_at.x + (i + 0.5) * S
			var z := _far_at.y + (j + 0.5) * S
			h[j * N + i] = far._at(x, z)[0] if far else lv.height_at(x, z)
	_far_land = ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_RF, h.to_byte_array()))


func _mat(who: String) -> ShaderMaterial:
	if not _mats.has(who):
		var m := ShaderMaterial.new()
		m.shader = load("res://slice/host.gdshader")
		m.set_shader_parameter("bones", body(who).get_meta("bones"))
		m.set_shader_parameter("shy", 0.55 if who.begins_with("r_") else 1.0)
		_mats[who] = m
	return _ground_of(_mats[who])


func _ground_of(mat: ShaderMaterial) -> ShaderMaterial:
	mat.set_shader_parameter("near_land", _near_land)
	mat.set_shader_parameter("far_land", _far_land)
	mat.set_shader_parameter("near_at", _near_at)
	mat.set_shader_parameter("far_at", _far_at)
	return mat


func _blocked(x: float, z: float) -> bool:
	for c in d.clear:
		if Vector2(x - c[0], z - c[1]).length() < c[2]:
			return true
	return false


func _troop(q: Dictionary) -> void:
	q = {"who": VANARAS, "foes": [], "yaw": 0.0, "files": 8, "rows": 8, "gap": 1.6, "loose": 0.3, "does": "stand", "when": [], "then": [], "speed": 5.4, "stream": 0.0, "up": -1000.0, "flags": 0, "colour": "rama", "dress": ""}.merged(q, true)
	var n := Node3D.new()
	add_child(n)
	var t := {"d": q, "node": n, "blocks": [], "now": "", "state": {}, "k": 1.0, "march": 0.0}
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(q.get("id", "")) + str(q.at))
	var s0 := _state(t)
	var at0 := Vector2(s0.at[0], s0.at[1])
	var turn0 := Basis(Vector3.UP, deg_to_rad(s0.yaw))
	var still: bool = q.stream == 0.0 and not q.then.any(func(x): return x.has("at"))
	for bj in range(0, int(q.rows), BLOCK):
		for bi in range(0, int(q.files), BLOCK):
			var men := {}
			var kinds: Array = q.who.duplicate() # two kinds in each block: each is a drawing call
			while kinds.size() > 2:
				kinds.remove_at(rng.randi() % kinds.size())
			for j in range(bj, mini(bj + BLOCK, int(q.rows))):
				for i in range(bi, mini(bi + BLOCK, int(q.files))):
					var p: Vector3 = Vector3((i - (q.files - 1) * 0.5) * q.gap, 0, -j * q.gap) + Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.5, 0.5)) * q.gap * q.loose * 1.6
					var g: Vector3 = turn0 * p
					var c := Color(rng.randf(), rng.randf(), rng.randf(), rng.randf())
					if still and not q.get("anywhere", false) and _blocked(g.x + at0.x, g.z + at0.y):
						continue
					var out := rng.randf_range(-0.25, 0.25) * (1.0 if q.loose > 0.2 else 0.3)
					var who: String = kinds[rng.randi() % kinds.size()]
					men.get_or_add(who, []).append([Transform3D(Basis(Vector3.UP, out), p), c])
					if not q.foes.is_empty():
						var foe: String = q.foes[rng.randi() % q.foes.size()]
						men.get_or_add(foe, []).append([Transform3D(Basis(Vector3.UP, PI + out), p + Vector3(sin(out), 0, cos(out)) * 1.45), Color(fposmod(c.r + 0.37, 1.0), fposmod(c.g + 0.5, 1.0), c.b, c.a)])
			for who: String in men:
				var b := MultiMeshInstance3D.new()
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.use_custom_data = true
				mm.mesh = body(who).get_meta("lods")[1]
				mm.instance_count = men[who].size()
				var mid := Vector3.ZERO
				men[who].shuffle()
				for i in mm.instance_count:
					mid += men[who][i][0].origin / mm.instance_count
				for i in mm.instance_count:
					var x: Transform3D = men[who][i][0]
					mm.set_instance_transform(i, Transform3D(x.basis, x.origin - mid))
					mm.set_instance_custom_data(i, men[who][i][1])
				b.multimesh = mm
				b.material_override = _mat(who)
				var cloth := Color(str(q.dress)) if q.dress != "" else Color(0, 0, 0, 0)
				b.set_instance_shader_parameter("dress", Vector4(cloth.r, cloth.g, cloth.b, cloth.a if not who.begins_with("r_") else 0.0))
				if who.begins_with("r_") and q.up < -999.0 and (not q.foes.is_empty() or q.does == "fight"):
					_prey.append(b)
				b.set_meta("hangs", true)
				b.set_meta("dressed", true)
				b.set_meta("who", who)
				b.position = mid
				var wide: float = BLOCK * q.gap * 0.5 + 3.0
				var long: float = wide + q.stream * 0.5 + 5.0
				b.custom_aabb = AABB(Vector3(-wide, -30, -long), Vector3(wide * 2, 70, long * 2))
				n.add_child(b)
				t.blocks.append(b)
	if int(q.flags) > 0:
		_banners(t, rng)
	troops[str(q.get("id", troops.size()))] = t
	_enter(t, s0, true)


## Banners on high poles, one drawing call for a whole troop.
func _banners(t: Dictionary, rng: RandomNumberGenerator) -> void:
	var q: Dictionary = t.d
	if _flag_mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var put := func(a: Vector3, uv: Vector2, off: float) -> void:
			st.set_uv(uv)
			st.set_uv2(Vector2(off, 0))
			st.set_normal(Vector3.BACK)
			st.add_vertex(a)
		for side in 3: # the pole
			var a := Vector3(sin(side * TAU / 3.0), 0, cos(side * TAU / 3.0)) * 0.05
			var b := Vector3(sin((side + 1) * TAU / 3.0), 0, cos((side + 1) * TAU / 3.0)) * 0.05
			for v in [a, a + Vector3(0, 5.6, 0), b + Vector3(0, 5.6, 0), a, b + Vector3(0, 5.6, 0), b]:
				put.call(v, Vector2.ZERO, 0.0)
		for i in 5: # the cloth, a long swallow tail
			var u := [i / 5.0, (i + 1) / 5.0]
			for c in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var x: float = u[c[0]]
				put.call(Vector3(0.05 + x * 2.3, 5.4 - c[1] * 1.25 * (1.0 - x * 0.45) - x * 0.25, 0), Vector2(x, c[1]), 0.05 + x * 2.3)
		_flag_mesh = st.commit()
	var key := "flag " + str(q.colour) + str(q.dress)
	if not _mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = load("res://slice/host_flag.gdshader")
		if q.colour == "lanka":
			m.set_shader_parameter("cloth", Color(0.10, 0.02, 0.03))
			m.set_shader_parameter("hem", Color(0.75, 0.08, 0.05))
		elif q.dress != "":
			m.set_shader_parameter("cloth", Color(str(q.dress)))
		_mats[key] = m
	var mat := _ground_of(_mats[key])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _flag_mesh
	var many := int(q.flags) * ceili(q.files / float(BLOCK)) * ceili(q.rows / float(BLOCK))
	mm.instance_count = many
	for i in many:
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(rng.randf_range(-0.5, 0.5) * q.files * q.gap, 0, -rng.randf() * q.rows * q.gap)))
		mm.set_instance_custom_data(i, Color(rng.randf(), 0, 0, 0))
	var b := MultiMeshInstance3D.new()
	b.multimesh = mm
	b.material_override = mat
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.set_meta("hangs", true)
	b.set_meta("dressed", true)
	var w: float = maxf(q.files, q.rows) * q.gap + 6.0
	b.custom_aabb = AABB(Vector3(-w, -30, -w), Vector3(w * 2, 70, w * 2))
	t.node.add_child(b)
	b.set_instance_shader_parameter("up", float(q.up))


func _state(t: Dictionary) -> Dictionary:
	var q: Dictionary = t.d
	var s := {"at": q.at, "yaw": q.yaw, "does": q.does, "stream": q.stream, "speed": q.speed, "up": q.up, "gone": not (_holds(q.when) if not q.when.is_empty() else true), "no": -1}
	for i in q.then.size():
		if _holds(q.then[i].get("when", [])):
			s.merge(q.then[i], true)
			s.no = i
	return s


func _moves(who: String, does: String) -> Array:
	var m: Dictionary = body(who).get_meta("moves")
	var l: Array = DOES[does].map(func(k): return m.get(k, m.ready))
	return [Vector4(l[0].x, l[0].y, l[1].x, l[1].y), Vector4(l[2].x, l[2].y, l[3].x, l[3].y)]


func _do(t: Dictionary, does: String, at_once := false) -> void:
	if t.now == does:
		return
	var was: String = t.now if t.now != "" else does
	t.now = does
	t.k = 1.0 if at_once else 0.0
	for b: MultiMeshInstance3D in t.blocks:
		var who: String = b.get_meta("who")
		var a := _moves(who, was)
		var c := _moves(who, does)
		b.set_instance_shader_parameter("was0", a[0])
		b.set_instance_shader_parameter("was1", a[1])
		b.set_instance_shader_parameter("m0", c[0])
		b.set_instance_shader_parameter("m1", c[1])
		var f: Vector2 = body(who).get_meta("moves").falls
		b.set_instance_shader_parameter("more", Vector4(f.x, f.y, t.march, 0.0))


## How far into the change, the floor, the stream.
func _tell(t: Dictionary) -> void:
	for b: MultiMeshInstance3D in t.blocks:
		b.set_instance_shader_parameter("how", Vector4(t.k, t.state.up, t.state.stream, t.state.speed))


func _enter(t: Dictionary, s: Dictionary, at_once := false) -> void:
	t.state = s
	var n: Node3D = t.node
	if at_once or not n.visible or s.gone:
		n.position = Vector3(s.at[0], 0, s.at[1])
		n.rotation.y = deg_to_rad(s.yaw)
		n.visible = not s.gone
		_do(t, "run" if s.stream > 0.0 else s.does, true)
	_tell(t)


## Sends a troop somewhere from outside: a scene, a step.
func send(id_: String, s: Dictionary) -> void:
	_enter(troops[id_], troops[id_].state.merged(s, true))


func _process(dt: float) -> void:
	if lv == null:
		return
	clock += dt
	_joy -= dt
	for m: ShaderMaterial in _mats.values():
		m.set_shader_parameter("clock", clock)
	for f in _flights:
		f.mat.set_shader_parameter("clock", clock)
	for t: Dictionary in troops.values():
		_go(t, dt)
	_room()
	_rise()
	_t -= dt
	var cam := get_viewport().get_camera_3d()
	if cam and cam.global_position.distance_to(_eye) > 2.5: # a cut, or a long glide
		_t = 0.0
	if _t <= 0.0:
		_t = 0.25
		_look()


func _go(t: Dictionary, dt: float) -> void:
	var n: Node3D = t.node
	var s: Dictionary = t.state
	if t.k < 1.0:
		t.k = minf(t.k + dt * 1.4, 1.0)
		_tell(t)
	if not n.visible or s.stream > 0.0:
		return
	var to := Vector3(s.at[0], 0, s.at[1]) - n.position
	var far := to.length()
	var was: float = t.march
	if far > 0.05:
		if t.now != "run" and far > 0.6:
			_do(t, "run")
		n.position += to / far * minf(far, s.speed * clampf(t.march + 0.25, 0.0, 1.0) * dt)
		t.march = move_toward(t.march, clampf(far / 12.0, 0.0, 1.0), dt * 0.5)
		n.rotation.y = lerp_angle(n.rotation.y, atan2(to.x, to.z) if far > 9.0 and cos(atan2(to.x, to.z) - deg_to_rad(s.yaw)) > 0.5 else deg_to_rad(s.yaw), minf(dt * 1.2, 1.0))
	else:
		t.march = move_toward(t.march, 0.0, dt)
		n.rotation.y = lerp_angle(n.rotation.y, deg_to_rad(s.yaw), minf(dt * 2.0, 1.0))
		_do(t, "cheer" if _joy > 0.0 and t.d.foes.is_empty() and t.d.colour == "rama" and not s.does in ["walk", "fight"] else s.does)
	if was != t.march:
		for b: MultiMeshInstance3D in t.blocks:
			var f: Vector2 = body(b.get_meta("who")).get_meta("moves").falls
			b.set_instance_shader_parameter("more", Vector4(f.x, f.y, t.march, 0.0))


## They keep clear of him and of everybody who really fights.
func _room() -> void:
	_way[0] = Vector4(lv.hero.position.x, lv.hero.position.z, 1.7, 1.0)
	var i := 1
	for m in lv.demons:
		if i < 6 and is_instance_valid(m) and not m.dead and m.visible:
			_way[i] = Vector4(m.position.x, m.position.z, 1.9, 1.0)
			i += 1
	for j in range(i, 6):
		_way[j] = Vector4(0, 0, 0, 0)
	for m: ShaderMaterial in _mats.values():
		m.set_shader_parameter("makes_way", _way)


## Near ones get better bodies and throw shadows; and whose facts have changed goes where he now belongs.
func _look() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var eye := cam.global_position
	_eye = eye
	var zoom := clampf(cam.fov / 50.0, 0.35, 1.4) # through a long lens the far ones are near
	for t: Dictionary in troops.values():
		var s := _state(t)
		if s.no != t.state.get("no", -1) or s.gone != t.state.gone:
			_enter(t, s)
		if not t.node.visible:
			continue
		for b: MultiMeshInstance3D in t.blocks:
			var p := eye - b.global_position
			var size := b.custom_aabb.size
			var l: Vector3 = p * b.global_basis
			var far := Vector3(maxf(0.0, absf(l.x) - size.x * 0.5 + 3.0), l.y, maxf(0.0, absf(l.z) - size.z * 0.5 + 8.0)).length() * zoom
			var mesh := body(b.get_meta("who"))
			if far > NEAR:
				mesh = mesh.get_meta("lods")[0 if far < MIDDLE else 1]
			if b.multimesh.mesh != mesh:
				b.multimesh.mesh = mesh
			b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if far < 34.0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var n := b.multimesh.instance_count
			b.multimesh.visible_instance_count = n if _share >= 1.0 or far < 20.0 or not t.d.foes.is_empty() else int(ceil(n * _share))
	for f in _flights:
		f.node.visible = (f.d.get("when", []).is_empty() or _holds(f.d.when)) and (f.d.get("until", []).is_empty() or not _holds(f.d.until))


## Rocks and trees of the vanaras, arrows and fire of the rakshasas: each thing flies its bow again and again.
func _flight(q: Dictionary) -> void:
	q = {"wide": 20.0, "deep": 6.0, "over": 20.0, "n": 30, "what": "rock", "high": 8.0, "secs": 2.0, "every": 3.07, "yaw": 0.0}.merged(q, true)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://slice/host_flight.gdshader")
	var mesh: Mesh
	match q.what:
		"arrow":
			var c := CylinderMesh.new()
			c.top_radius = 0.02
			c.bottom_radius = 0.03
			c.height = 1.5
			c.radial_segments = 4
			c.rings = 1
			var st := SurfaceTool.new()
			st.append_from(c, 0, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO))
			mesh = st.commit()
			mat.set_shader_parameter("spin", 0.0)
			mat.set_shader_parameter("tint", Color(0.16, 0.10, 0.06))
		"tree":
			var st := SurfaceTool.new()
			var c := CylinderMesh.new()
			c.top_radius = 0.10
			c.bottom_radius = 0.22
			c.height = 5.0
			c.radial_segments = 6
			c.rings = 1
			st.append_from(c, 0, Transform3D.IDENTITY)
			var o := SphereMesh.new()
			o.radius = 1.1
			o.height = 1.7
			o.radial_segments = 7
			o.rings = 4
			for p in [Vector3(0, 2.4, 0), Vector3(0.7, 1.7, 0.3), Vector3(-0.6, 1.9, -0.4)]:
				st.append_from(o, 0, Transform3D(Basis.from_scale(Vector3(0.9, 0.8, 0.9)), p))
			mesh = st.commit()
			mat.set_shader_parameter("tint", Color(0.16, 0.27, 0.08))
			mat.set_shader_parameter("spin", 2.6)
		_:
			var o := SphereMesh.new()
			o.radius = 0.42
			o.height = 0.72
			o.radial_segments = 6
			o.rings = 3
			mesh = o
	mat.set_shader_parameter("every", float(q.every))
	mat.set_shader_parameter("secs", float(q.secs))
	mat.set_shader_parameter("high", float(q.high))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = int(ceil(q.n * _share))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(q))
	var on_ := Basis(Vector3.UP, deg_to_rad(q.yaw))
	for i in mm.instance_count:
		var a: Vector3 = Vector3(q.from[0], q.from[2], q.from[1]) + on_ * Vector3(rng.randf_range(-0.5, 0.5) * q.wide, 0, rng.randf_range(-0.5, 0.5) * q.deep)
		var b: Vector3 = Vector3(q.to[0], q.to[2], q.to[1]) + on_ * Vector3(rng.randf_range(-0.5, 0.5) * q.over, 0, rng.randf_range(-0.5, 0.5) * q.deep)
		var k := rng.randf_range(0.7, 1.5) if q.what == "rock" else rng.randf_range(0.85, 1.15)
		mm.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(rng.randf() * 6.0, rng.randf() * 6.0, 0)) * Basis.from_scale(Vector3(k, k * rng.randf_range(0.8, 1.1), k)), a))
		mm.set_instance_custom_data(i, Color(b.x - a.x, b.y - a.y, b.z - a.z, rng.randf()))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-400, -40, -400), Vector3(800, 160, 800))
	n.set_meta("hangs", true)
	n.set_meta("dressed", true)
	add_child(n)
	_flights.append({"d": q, "node": n, "mat": mat})
