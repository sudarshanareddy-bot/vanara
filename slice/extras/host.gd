class_name SliceHost
extends SliceExtra
## A whole army, only to be seen: thousands of soldiers drawn by the graphics card alone (host.gdshader), with the bodies of the
## game's own people made light (slice/assets/host, made by tools/host/make.sh) in four sizes, each man by his own distance.
## They stand in ranks, cheer, run, fight, fall and throw, and step aside for Angada. They hit nothing and stop nobody.
## In a level's file, as an extra; docs/MAKING-LEVELS.md, "A whole army":
##   "troops": [{"id", "at": [x, z], "yaw": where they look (0: north), "files": side by side, "rows": one behind the other, "gap": 1.6, "loose": 0..1 out of line,
##               "who": VANARAS or a list, "foes": a list: each has one of these in front of him, "does": a word of DOES, "up": the floor they stand on (a wall), or "top",
##               "stream": so many metres run again and again, "speed": 5.4, "flags": banners in every block, "colour": "rama" | "lanka", "when": facts, without which they are away,
##               "then": [{"when": facts, "at", "yaw", "does", "stream", "speed", "gone": true}, ...] the last one whose facts hold counts; they run there. Where "gone" begins or ends: "comes": [x, z] they come running from there,
##               "leaves": [x, z] they run off there ("foes_come", "foes_leave" for the others of a pair); without it they wait until nobody looks; "late": seconds they come later;
##               "foes_gone": true with "foes_leave": only those before them run off}]
##   "flights": [{"from": [x, z, height], "wide", "deep", "to": [x, z, height], "over": how wide it comes down, "n", "what": "rock" | "tree" | "arrow" | "fire", "high", "secs", "every", "when", "until"}]
##   "clear": [[x, z, radius], ...] nobody stands there
## "anywhere": true: this troop stands on "clear" ground too. "dress": "6b2f8a" the colour of a troop's cloth and banners. In "when" also "cue:word": said by a scene, fx [secs, "extra:host:word"]; it stays said.
##   "cues": {"word": facts that say it too, for whoever skips the scene}
## Rakshasas who stand near him ("foes", or a troop of them that fights) fall under his blows, lie a while and get up: struck().
## Cost: one drawing call for each kind in each block of about 60 men; docs/SPEED.md.

const DIR := "res://slice/assets/host/"
const VANARAS := ["soldier", "hillman1", "scout", "bear", "hillman2"]
const RAKSHASAS := ["r_warrior", "r_shield", "r_pike"]
## four movements, each done by a quarter of them
const DOES := {
	"stand": ["stand", "stand", "ready", "stand"], "ready": ["ready", "ready", "stand", "ready"], "cheer": ["cheer", "cheer", "ready", "cheer"],
	"run": ["run", "run", "run", "run"], "walk": ["walk", "walk", "walk", "walk"], "fight": ["blows", "claws", "blows", "falls"],
	"throw": ["throw", "throw", "throw", "throw"], "shoot": ["shoot", "shoot", "shoot", "shoot"], "lose": ["falls", "falls", "blows", "falls"],
	"push": ["push", "push", "push", "push"],
}
const LEVELS := [[5.0, 18.0, 45.0], [7.0, 26.0, 65.0], [10.0, 36.0, 90.0]] ## Low, Medium, High: metres from the eye up to which a man has the full body, the middle one, the light one; beyond it the lightest
const SHADE := [0.0, 18.0, 28.0] ## who is nearer throws a shadow
const SHARE := [0.5, 0.85, 1.0] ## how many of them there are
const BLOCK := 8 ## files and rows of one block
const FPS := 15.0


## All men of one kind in one block: up to five drawings (near, middle, light, lightest, and the shadows of those who are not near).
class Men:
	extends RefCounted
	var who := ""
	var mid := Vector3.ZERO ## in the troop
	var shift := Vector3.ZERO ## when they go another way than the troop
	var foe := false
	var xf: Array[Transform3D] = []
	var own: Array[Color] = []
	var raw: Array[PackedFloat32Array] = []
	var level := PackedByteArray()
	var draws: Array = [null, null, null, null, null]
	var tells := {}
	var mat: Material
	var box := AABB()
	var eye := Vector3.INF ## from where the bodies were last dealt out
	var flags := 0
	var off := false ## they have run away

	func tell(word: String, v: Variant) -> void:
		if tells.get(word) == v:
			return
		tells[word] = v
		for n in draws:
			if n:
				n.set_instance_shader_parameter(word, v)

	func put() -> void:
		for n in draws:
			if n:
				n.position = mid + shift
				n.custom_aabb = box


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
var _far_h := PackedFloat32Array()
var _near_at := Vector4()
var _far_at := Vector4()
var _way := PackedVector4Array()
var said := {} ## the cues heard so far
var _joy := 0.0
var felled := 0 ## how many he has brought down here
var _prey: Array = [] ## the blocks of rakshasas he can strike: [troop, Men]
var _q := 1 ## Low, Medium, High
var _turn := 0 ## whose bodies are dealt out next
var _all: Array = [] ## every [troop, Men]
var _fresh := true ## somebody has just come: deal out all bodies at once
var _cut := false ## the picture has just jumped
var _ways := {} ## who is given room: id -> [x, z, strength 0..1, speed, seen]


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


## His blows reach those who only stand in the picture too: they fall, lie a while and get up again.
func struck(h: SliceHero, c: Dictionary) -> void:
	var at := Vector2(h.global_position.x, h.global_position.z)
	var ahead := Vector2(h.forward().x, h.forward().z)
	var far: float = float(c.get("range", 2.4)) + 1.7
	var wide: float = 360.0 if not c.get("shape", "") in ["arc", "line"] else maxf(float(c.get("arc", 110.0)), 110.0)
	var left := 7 if c.get("effect", "") != "" else 4
	for z: Array in _prey:
		var t: Dictionary = z[0]
		var b: Men = z[1]
		if not t.node.visible or b.box.grow(4.0).has_point(t.node.transform.affine_inverse() * h.global_position - b.mid - b.shift) == false:
			continue
		for i in b.own.size():
			if not shown(b, i):
				continue
			var m := where(t, b, i, clock)
			var to: Vector2 = m.at - at
			if to.length() > far or to.length() > 0.6 and rad_to_deg(absf(ahead.angle_to(to))) > wide * 0.5 or m.down:
				continue
			_fell(b, i, m.at, to)
			left -= 1
			if left <= 0:
				return


func _fell(b: Men, i: int, p: Vector2, to: Vector2) -> void:
	b.own[i].g = maxf(floorf(clock * 20.0), 1.0) + fposmod(b.own[i].g, 1.0)
	_line(b, i)
	_deal(b)
	felled += 1
	lv.kick(0.12)
	var at := Vector3(p.x, lv.height_at(p.x, p.y) + 1.2, p.y)
	SliceFx.burst(lv, at, "ichor", (Vector3(to.x, 0, to.y).normalized() + Vector3.UP * 0.5).normalized(), 1.2)
	if felled % 2 == 0:
		lv.audio.play_at("hit1", at, -3.0, randf_range(0.8, 1.1))


static func _fr(x: float) -> float:
	return x - floorf(x)


## Is he there at all, at this setting of the graphics? Man and foe have the same pace (a), so they stay or go together.
func shown(b: Men, i: int) -> bool:
	return not b.off and _fr(b.own[i].a * 17.3) <= SHARE[_q]


static func _toward(a: Vector2, b: Vector2, k: float) -> Vector2:
	return (a.lerp(b, k) + Vector2(a.y, -a.x) * (1.0 - absf(2.0 * k - 1.0)) * maxf(0.0, -a.dot(b)) * 0.5).normalized()


## The same sums as in host_march.gdshaderinc and host.gdshader: where he is at the time c, which way he looks, how much he runs (legs), how far he has gone
## (trod), does he lie (down), since when he falls (since, or -1), does he wait for the other one (waits), is he in the picture (shown).
func where(t: Dictionary, b: Men, i: int, c: float, aside := true) -> Dictionary:
	var x: Transform3D = t.node.transform * Transform3D(b.xf[i].basis, b.xf[i].origin + b.mid + b.shift)
	var own := b.own[i]
	var at := Vector2(x.origin.x, x.origin.z)
	var face := Vector2(x.basis.z.x, x.basis.z.z).normalized()
	var how: Vector4 = b.tells.how
	var came: Vector4 = b.tells.came
	var goes: Vector4 = b.tells.goes
	var gait: Vector4 = b.tells.gait
	var r := {"legs": 0.0, "trod": 0.0, "down": false, "since": -1.0, "waits": false, "shown": true, "home": at, "step": 0.0}
	var k := clampf((c - how.x) * 2.2 - own.r * 0.9, 0.0, 1.0)
	if how.z > 0.0:
		var u := _fr(c * how.w / how.z + own.r * 7.31 + own.a)
		at += face * (u - 0.5) * how.z
		r.trod = u * how.z
		r.legs = 1.0
		r.shown = u >= 0.01 and u <= 0.99
	elif t.led:
		r.trod = came.x
		r.legs = came.y
	elif came.w > -99.0:
		var off := at - Vector2(goes.x, goes.y)
		var from := Vector2(came.x, came.y) + Vector2(off.x * goes.w + off.y * goes.z, off.y * goes.w - off.x * goes.z)
		var far := from.distance_to(at)
		if far >= 0.3:
			var dir := (at - from) / far
			var first_ := Vector2(face.x * goes.w + face.y * goes.z, face.y * goes.w - face.x * goes.z)
			var v := minf(how.w * (0.92 + 0.16 * _fr(own.a * 5.3)), far / 0.7)
			var all := far / v + 0.7
			var s: float = c - came.w - own.a * 0.9
			r.trod = 0.0 if s <= 0.0 else v * s * s / 1.4 if s < 0.7 else v * (s - 0.35) if s < all - 0.7 else far - v * (all - s) * (all - s) / 1.4 if s < all else far
			at = from + dir * r.trod
			r.legs = smoothstep(0.0, 0.25, s) * (1.0 - smoothstep(all - 0.2, all + 0.15, s))
			k = 1.0 if s >= 0.3 else 0.0
			face = _toward(first_, dir, smoothstep(0.0, 0.4, s)) if s < all * 0.5 else _toward(dir, face, smoothstep(all - 0.25, all + 0.2, s))
	r.k = k
	# does he fall?
	var more: Vector4 = b.tells.more
	var y := _fr(own.g)
	var since: float = c - floorf(own.g) / 20.0 if own.g >= 1.0 else 1000.0
	var fall := more.y / FPS
	var all_ := fall + 2.5 + 3.0 * _fr(own.a * 7.7) + more.w / FPS
	var m1: Vector4 = b.tells.m1
	if since >= all_ and m1.z == more.x and (y >= 0.75 or int(gait.w) & 2 and y >= 0.25 and y < 0.5):
		var u := fposmod(since if own.g >= 1.0 else c + own.a * 50.0, all_ + 6.0 + 7.0 * _fr(own.a * 3.3))
		if y >= 0.75:
			since = u
		elif u > 0.5 and u < all_:
			r.waits = true
	if since < all_:
		r.since = since
		r.down = since > 0.5 and since < all_ - 0.3
		r.up = since > all_ - more.w / FPS
		r.all = all_
	if aside and int(gait.w) & 1 and not r.down:
		var to := Vector2.ZERO
		for w in _way:
			var wide: float = w.z * (0.55 if b.who.begins_with("r_") else 1.0)
			var off := at - Vector2(w.x, w.y)
			var far := off.length()
			if far < wide * 1.6:
				var side := Vector2(face.y, -face.x)
				var by := off.dot(side)
				var runs := side * clampf(by * 2.5, -1.0, 1.0) * maxf(0.0, wide * (1.0 - pow(off.dot(face) / (wide * 1.6), 2.0)) - absf(by))
				to += (off / maxf(far, 0.05) * maxf(0.0, wide - far * 0.625)).lerp(runs, r.legs)
				r.step = maxf(r.step, minf(w.w, 1.0) * smoothstep(0.0, 0.25, wide - far * 0.625))
		at += to
	r.at = at
	r.face = face
	r.y = maxf(ground(at), how.y)
	return r


## The land as the card sees it.
func ground(p: Vector2) -> float:
	var u := (p - Vector2(_near_at.x, _near_at.y)) / Vector2(_near_at.z, _near_at.w)
	if u.x > 0.0 and u.y > 0.0 and u.x < 1.0 and u.y < 1.0:
		return lv.height_at(p.x, p.y)
	var g := (p - Vector2(_far_at.x, _far_at.y)) / 5.0 - Vector2(0.5, 0.5)
	var i := clampi(int(floorf(g.x)), 0, 158)
	var j := clampi(int(floorf(g.y)), 0, 158)
	var f := (g - Vector2(i, j)).clampf(0.0, 1.0)
	return lerpf(lerpf(_far_h[j * 160 + i], _far_h[j * 160 + i + 1], f.x), lerpf(_far_h[j * 160 + 160 + i], _far_h[j * 160 + 161 + i], f.x), f.y)


static func body(who: String) -> ArrayMesh:
	if not _bodies.has(who):
		_bodies[who] = load(DIR + who + ".res")
	return _bodies[who]


func begin() -> void:
	global_transform = Transform3D.IDENTITY
	_q = clampi(lv.quality, 0, 2)
	_way.resize(10)
	_maps()
	for q: Dictionary in d.troops:
		if str(q.get("up", "")) == "top": # on the wall that stands there; where it is only to be seen, as high over the land as the file says ("high")
			var y: float = lv.world.floor_at(Vector3(q.at[0], 200.0, q.at[1]), 0.0, false).y
			var land: float = lv.height_at(q.at[0], q.at[1])
			q = q.merged({"up": y if y > land + 1.0 else ground(_v2(q.at)) + float(q.get("high", 11.0))}, true)
		_troop(q)
	for q: Dictionary in d.flights:
		_flight(q)
	clock = 1.0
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
	_far_h = h
	_far_land = ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_RF, h.to_byte_array()))


func _mat(who: String) -> ShaderMaterial:
	if not _mats.has(who):
		var m := ShaderMaterial.new()
		m.shader = load("res://slice/host.gdshader")
		m.set_shader_parameter("bones", body(who).get_meta("bones"))
		m.set_shader_parameter("ready", body(who).get_meta("moves").ready)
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
	var t := {"d": q, "node": n, "blocks": [], "flags": [], "now": "", "state": {}, "until": 0.0, "hide": false, "led": false, "trod": 0.0, "legs": 0.0}
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(q.get("id", "")) + str(q.at))
	var s0 := _state(t)
	var at0 := Vector2(s0.at[0], s0.at[1])
	var turn0 := Basis(Vector3.UP, deg_to_rad(s0.yaw))
	var still: bool = q.stream == 0.0 and not q.then.any(func(x): return x.has("at"))
	var spots := _spots(q, rng)
	for bj in range(0, int(q.rows), BLOCK):
		for bi in range(0, int(q.files), BLOCK):
			var men := {}
			var kinds: Array = q.who.duplicate() # two kinds in each block: each is a drawing call
			while kinds.size() > 2:
				kinds.remove_at(rng.randi() % kinds.size())
			for j in range(bj, mini(bj + BLOCK, int(q.rows))):
				for i in range(bi, mini(bi + BLOCK, int(q.files))):
					var p: Vector3 = spots[j * int(q.files) + i]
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
				var b := Men.new()
				b.who = who
				b.foe = not q.foes.is_empty() and who in q.foes
				b.mat = _mat(who)
				men[who].shuffle()
				for x in men[who]:
					b.mid += x[0].origin / men[who].size()
				var box := AABB()
				for x in men[who]:
					b.xf.append(Transform3D(x[0].basis, x[0].origin - b.mid))
					b.own.append(x[1])
					b.raw.append(PackedFloat32Array())
					_line(b, b.own.size() - 1)
					box = box.expand(x[0].origin - b.mid)
				b.level.resize(b.own.size())
				b.level.fill(9)
				b.set_meta("box", box)
				var cloth := Color(str(q.dress)) if q.dress != "" else Color(0, 0, 0, 0)
				b.tell("dress", Vector4(cloth.r, cloth.g, cloth.b, cloth.a if not who.begins_with("r_") else 0.0))
				var w: Dictionary = body(who).get_meta("moves")
				b.tell("more", Vector4(w.falls.x, w.falls.y, w.up.x, w.up.y))
				b.tell("came", Vector4(0, 0, 0, -100))
				b.tell("goes", Vector4(0, 0, 0, 1))
				if who.begins_with("r_") and q.up < -999.0 and (not q.foes.is_empty() or q.does in ["fight", "push"]):
					_prey.append([t, b])
				t.blocks.append(b)
				_all.append([t, b])
	if int(q.flags) > 0:
		_banners(t, rng)
	troops[str(q.get("id", troops.size()))] = t
	_enter(t, s0, true)


## Out of line, but nobody in another: who stands too near is moved away.
func _spots(q: Dictionary, rng: RandomNumberGenerator) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var wide := int(q.files)
	var deep := int(q.rows)
	for j in deep:
		for i in wide:
			out.append(Vector3((i - (wide - 1) * 0.5) * q.gap, 0, -j * q.gap) + Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.5, 0.5)) * q.gap * q.loose * 1.6)
	var room: float = minf(q.gap * 0.92, 2.5 if not q.foes.is_empty() else 1.15)
	for pass_ in (4 if q.loose > 0.25 else 0):
		for j in deep:
			for i in wide:
				var k := j * wide + i
				for z: Vector2i in [Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 0), Vector2i(0, 2)]:
					if i + z.x < 0 or i + z.x >= wide or j + z.y >= deep:
						continue
					var o := (j + z.y) * wide + i + z.x
					var off := out[o] - out[k]
					var far := off.length()
					if far < room:
						var push := (off / far if far > 0.01 else Vector3.RIGHT) * (room - far) * 0.5
						out[o] += push
						out[k] -= push
	return out


## What the card is told of one man.
func _line(b: Men, i: int) -> void:
	var x := b.xf[i]
	var c := b.own[i]
	b.raw[i] = PackedFloat32Array([x.basis.x.x, x.basis.y.x, x.basis.z.x, x.origin.x, x.basis.x.y, x.basis.y.y, x.basis.z.y, x.origin.y, x.basis.x.z, x.basis.y.z, x.basis.z.z, x.origin.z, c.r, c.g, c.b, c.a])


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
	var carry := [] # each stands beside a man, and goes with him
	for b: Men in t.blocks:
		for i in b.own.size():
			if not b.foe and _fr(b.own[i].a * 17.3) < SHARE[0]:
				carry.append([b.xf[i].origin + b.mid, b.own[i].a])
	many = mini(many, carry.size())
	mm.instance_count = many
	for i in many:
		var c: Array = carry.pop_at(rng.randi() % carry.size())
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, c[0] + Vector3(-0.42, 0, 0.1)))
		mm.set_instance_custom_data(i, Color(rng.randf(), 0, 0, c[1]))
	var b := MultiMeshInstance3D.new()
	b.multimesh = mm
	b.material_override = mat
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.set_meta("hangs", true)
	b.set_meta("dressed", true)
	var w: float = maxf(q.files, q.rows) * q.gap + 6.0
	b.custom_aabb = AABB(Vector3(-w, -30, -w), Vector3(w * 2, 70, w * 2))
	t.node.add_child(b)
	t.flags.append(b)


func _state(t: Dictionary) -> Dictionary:
	var q: Dictionary = t.d
	var s := {"at": q.at, "yaw": q.yaw, "does": q.does, "stream": q.stream, "speed": q.speed, "up": q.up, "gone": not (_holds(q.when) if not q.when.is_empty() else true), "no": -1}
	for k in ["comes", "foes_come", "late"]:
		if q.has(k):
			s[k] = q[k]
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
	t.change = clock - (100.0 if at_once else 0.0)
	for b: Men in t.blocks:
		var a := _moves(b.who, was)
		var c := _moves(b.who, does)
		b.tell("was0", a[0])
		b.tell("was1", a[1])
		b.tell("m0", c[0])
		b.tell("m1", c[1])


## The floor, the stream, the legs, and how far the block reaches (so that what is out of the picture is not drawn).
func _tell(t: Dictionary) -> void:
	var s: Dictionary = t.state
	var v := Vector4(t.get("change", -100.0), s.up, s.stream, s.speed)
	for b: Men in t.blocks:
		b.tell("how", v)
		var go := "walk" if s.speed < 2.3 or t.led else "run"
		var w: Vector2 = body(b.who).get_meta("moves")[go]
		b.flags = (b.flags & 1) | (2 if not t.d.foes.is_empty() else 0) | (4 if t.led else 0)
		b.tell("gait", Vector4(w.x, w.y, body(b.who).get_meta("gait")[go], b.flags))
		var box: AABB = b.get_meta("box")
		var c: Vector4 = b.tells.came
		if s.stream > 0.0:
			box = box.grow(s.stream * 0.5)
		elif c.w > -99.0:
			for x in 8:
				var p: Vector3 = b.get_meta("box").get_endpoint(x) + b.mid
				var q := p.rotated(Vector3.UP, t.node.rotation.y + c.z) + Vector3(c.x, 0, c.y)
				box = box.expand(t.node.transform.affine_inverse() * q - b.mid - b.shift)
		box = box.grow(2.5)
		b.box = AABB(Vector3(box.position.x, -30, box.position.z), Vector3(box.size.x, 70, box.size.z))
		b.eye = Vector3.INF
		b.put()
	for f: MultiMeshInstance3D in t.flags:
		f.set_instance_shader_parameter("how", v)
		f.set_instance_shader_parameter("came", t.get("came", Vector4(0, 0, 0, -100)))
		f.set_instance_shader_parameter("goes", t.get("goes", Vector4(0, 0, 0, 1)))


## From where they stood to where they now belong: each runs his own way there. foes: those of a pair may come another way.
func _march(t: Dictionary, from: Vector2, yaw: float, to: Vector2, yaw2: float, foes_from := Vector2.INF, foes_to := Vector2.INF) -> void:
	var n: Node3D = t.node
	n.position = Vector3(to.x, 0, to.y)
	n.rotation.y = yaw2
	var far := 0.0
	var go: float = clock + (float(t.state.get("late", 0.0)) if foes_from != Vector2.INF and not t.state.gone else 0.0) # only when they come
	for b: Men in t.blocks:
		var a := foes_from if b.foe and foes_from != Vector2.INF else from
		var z := foes_to if b.foe and foes_to != Vector2.INF else to
		b.shift = n.transform.basis.inverse() * Vector3(z.x - to.x, 0, z.y - to.y)
		b.tell("came", Vector4(a.x, a.y, yaw - yaw2, go))
		b.tell("goes", Vector4(z.x, z.y, sin(yaw - yaw2), cos(yaw - yaw2)))
		far = maxf(far, a.distance_to(z))
	t.came = Vector4(from.x, from.y, yaw - yaw2, go)
	t.goes = Vector4(to.x, to.y, sin(yaw - yaw2), cos(yaw - yaw2))
	far += absf(angle_difference(yaw, yaw2)) * maxf(t.d.files, t.d.rows) * t.d.gap
	t.until = go + far / (t.state.speed * 0.92) + 2.2


func _rest(t: Dictionary) -> void:
	t.until = 0.0
	t.came = Vector4(0, 0, 0, -100)
	for b: Men in t.blocks:
		b.tell("came", Vector4(0, 0, 0, -100))
		b.off = b.foe and t.get("foes_gone", false)
		if b.off:
			b.level.fill(9)
			_deal(b)
	_tell(t)


func _v2(a: Array) -> Vector2:
	return Vector2(a[0], a[1])


## Would somebody see it if they came or went now?
func _seen(at: Vector2) -> bool:
	var cam := get_viewport().get_camera_3d()
	if cam == null or _cut:
		return false
	var p := Vector3(at.x, lv.height_at(at.x, at.y) + 1.0, at.y)
	if cam.global_position.distance_to(p) > 150.0:
		return false
	for x: float in [-9.0, 0.0, 9.0]:
		for z: float in [-6.0, 0.0, 6.0]:
			if cam.is_position_in_frustum(p + Vector3(x, 0, z)):
				return true
	return false


## Nobody appears or vanishes in the picture: they come running ("comes"), run off ("leaves"), or wait until nobody looks.
func _enter(t: Dictionary, s: Dictionary, at_once := false) -> void:
	var n: Node3D = t.node
	var at := _v2(s.at)
	var yaw := deg_to_rad(s.yaw)
	var does: String = "run" if s.stream > 0.0 else s.does
	if not at_once and (s.gone and n.visible or not s.gone and not n.visible):
		if s.gone and s.has("leaves"):
			var was := Vector2(n.position.x, n.position.z)
			t.state = s
			_do(t, "ready")
			_march(t, was, n.rotation.y, _v2(s.leaves), n.rotation.y, was, _v2(s.get("foes_leave", s.leaves)))
			t.hide = true
			_tell(t)
			return
		if not s.gone and s.has("comes") and not _cut:
			t.state = s
			n.visible = true
			_fresh = true
			_do(t, does, true)
			_march(t, _v2(s.comes), yaw, at, yaw, _v2(s.get("foes_come", s.comes)))
			_tell(t)
			return
		if _seen(Vector2(n.position.x, n.position.z) if s.gone else at):
			return # not now
		at_once = true
	t.state = s
	if t.led:
		t.led = false
		_rest(t)
	if s.get("foes_gone", false) != t.get("foes_gone", false): # only those of Lanka run off; the others stay
		t.foes_gone = s.get("foes_gone", false)
		if not at_once:
			_do(t, does)
			_march(t, Vector2(n.position.x, n.position.z), yaw, at, yaw, at, _v2(s.foes_leave))
			_tell(t)
			return
	if at_once or not n.visible or s.stream > 0.0:
		n.position = Vector3(at.x, 0, at.y)
		n.rotation.y = yaw
		n.visible = not s.gone
		_fresh = true
		t.hide = false
		for b: Men in t.blocks:
			b.shift = Vector3.ZERO
		_do(t, does, true)
		_rest(t)
		return
	_do(t, does)
	if not t.led and (Vector2(n.position.x, n.position.z).distance_to(at) > 0.05 or absf(angle_difference(n.rotation.y, yaw)) > 0.01):
		_march(t, Vector2(n.position.x, n.position.z), n.rotation.y, at, yaw)
	_tell(t)


## Sends a troop somewhere from outside: a scene, a step.
func send(id_: String, s: Dictionary) -> void:
	_enter(troops[id_], troops[id_].state.merged(s, true))


## Somebody else moves them, every moment (the ram): their legs follow the ground, forwards and backwards.
func lead(id_: String, at: Vector2, floor_: float, dt: float) -> void:
	var t: Dictionary = troops[id_]
	var n: Node3D = t.node
	var gone := (Vector3(at.x, 0, at.y) - n.position).dot(n.basis.z)
	var was: float = t.legs
	t.trod += gone if absf(gone) < 2.0 else 0.0
	t.legs = move_toward(t.legs, 1.0 if dt > 0.0 and absf(gone) / dt > 0.25 and absf(gone) < 2.0 else 0.0, dt * 4.0)
	n.position = Vector3(at.x, 0, at.y)
	t.state.at = [at.x, at.y]
	if not t.led or t.state.up != floor_:
		t.led = true
		t.state.up = floor_
		_tell(t)
	if gone != 0.0 or was != t.legs:
		for b: Men in t.blocks:
			b.tell("came", Vector4(t.trod, t.legs, 0, -100))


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
		_go(t)
	_room(dt)
	_t -= dt
	var cam := get_viewport().get_camera_3d()
	if cam:
		_cut = cam.global_position.distance_to(_eye) > 2.5 + dt * 60.0 # a cut in a scene
		_eye = cam.global_position
	if _t <= 0.0 or _cut:
		_t = 0.25
		_look()
	_cut = _cut or _fresh
	_fresh = false
	_bodies_for_all(cam)
	_cut = false


func _go(t: Dictionary) -> void:
	if t.until > 0.0 and clock > t.until:
		if t.hide:
			t.hide = false
			t.node.visible = false
			for b: Men in t.blocks:
				b.shift = Vector3.ZERO
		_rest(t)
		_fresh = true
	elif t.until <= 0.0 and not t.led and t.node.visible and t.state.stream <= 0.0:
		var s: Dictionary = t.state
		var does: String = "cheer" if _joy > 0.0 and t.d.foes.is_empty() and t.d.colour == "rama" and not s.does in ["walk", "fight", "push"] else s.does
		if does != t.now:
			_do(t, does)
			_tell(t)


## They keep clear of him and of everybody who really fights. Room opens and closes slowly, so that nobody jumps aside.
func _room(dt: float) -> void:
	for k in _ways:
		_ways[k][4] = false
	var all: Array = [[lv.hero, 1.7]]
	for m in lv.demons:
		if is_instance_valid(m) and not m.dead and m.visible:
			all.append([m, 1.9])
	for m in lv.allies.band:
		if is_instance_valid(m) and m.visible:
			all.append([m, 1.3])
	var cam := get_viewport().get_camera_3d()
	if cam and not lv.in_scene(): # and nobody stands between him and the picture
		var to := (cam.global_position - lv.hero.global_position) * Vector3(1, 0, 1)
		for far: float in [2.4, 4.8]:
			all.insert(1, [lv.hero, 1.5, to.normalized() * minf(far, to.length() * 0.5), 1 if far < 3.0 else 2])
	for a in all:
		var p: Vector3 = a[0].global_position + (a[2] if a.size() > 2 else Vector3.ZERO)
		var k: int = a[0].get_instance_id() + (a[3] if a.size() > 2 else 0)
		if not _ways.has(k):
			if _ways.size() >= 10:
				continue
			_ways[k] = [p.x, p.z, 0.0, 0.0, true, a[1]]
		var w: Array = _ways[k]
		var v: float = Vector2(p.x - w[0], p.z - w[1]).length() / maxf(dt, 0.001)
		w[3] = lerpf(w[3], clampf(v * 0.5, 0.0, 1.0) if v < 30.0 else 0.0, minf(dt * 8.0, 1.0))
		w[0] = p.x
		w[1] = p.z
		w[4] = true
	var i := 0
	for k in _ways.keys():
		var w: Array = _ways[k]
		var was: float = w[2]
		w[2] = move_toward(w[2], 1.0 if w[4] else 0.0, dt * 0.8)
		if not w[4] and w[2] <= 0.0:
			_ways.erase(k)
			continue
		_way[i] = Vector4(w[0], w[1], w[5] * smoothstep(0.0, 1.0, w[2]), maxf(w[3], 1.0 if was != w[2] else 0.0))
		i += 1
	for j in range(i, 10):
		_way[j] = Vector4(0, 0, 0, 0)
	for m: ShaderMaterial in _mats.values():
		m.set_shader_parameter("makes_way", _way)


## Whose facts have changed goes where he now belongs.
func _look() -> void:
	if _q != clampi(lv.quality, 0, 2):
		_q = clampi(lv.quality, 0, 2)
		for z in _all:
			z[1].eye = Vector3.INF
			z[1].level.fill(9)
	for t: Dictionary in troops.values():
		if t.until <= 0.0: # who is on his way first gets there
			var s := _state(t)
			if s.no != t.state.get("no", -1) or s.gone != t.state.gone:
				_enter(t, s)
		if not t.node.visible:
			continue
		for b: Men in t.blocks: # is anybody near for whom they step aside?
			var back: Transform3D = t.node.transform.affine_inverse()
			var near := false
			for w in _way:
				if w.z > 0.0:
					var p := back * Vector3(w.x, 0, w.y) - b.mid - b.shift
					near = near or b.box.grow(5.0).has_point(Vector3(p.x, 0, p.z))
			if near != bool(b.flags & 1):
				b.flags ^= 1
				var g: Vector4 = b.tells.gait
				b.tell("gait", Vector4(g.x, g.y, g.z, b.flags))
	for f in _flights:
		f.node.visible = (f.d.get("when", []).is_empty() or _holds(f.d.when)) and (f.d.get("until", []).is_empty() or not _holds(f.d.until))


## Each man gets the body that fits his distance, a few blocks in every picture; all at once after a cut.
func _bodies_for_all(cam: Camera3D) -> void:
	if cam == null or _all.is_empty():
		return
	var eye := cam.global_position
	var zoom := clampf(cam.fov / 50.0, 0.35, 1.4) # through a long lens the far ones are near
	var dealt := 0
	for i in _all.size() if _cut else ceili(_all.size() / 10.0):
		var z: Array = _all[_turn % _all.size()]
		_turn += 1
		if z[0].node.visible and _levels(z[0], z[1], eye, zoom):
			dealt += 1
			if dealt > 5 and not _cut:
				return


func _levels(t: Dictionary, b: Men, eye: Vector3, zoom: float) -> bool:
	var marching: bool = t.until > 0.0 or t.state.stream > 0.0
	var moved := eye.distance_to(b.eye)
	if b.off or moved < 0.4 and not marching:
		return false
	var at: Transform3D = t.node.transform * Transform3D(Basis.IDENTITY, b.mid + b.shift)
	var l := at.affine_inverse() * eye
	var c := b.box.get_center()
	var far := Vector3(maxf(0.0, absf(l.x - c.x) - b.box.size.x * 0.5), l.y, maxf(0.0, absf(l.z - c.z) - b.box.size.z * 0.5)).length() * zoom
	var steps: Array = LEVELS[_q]
	if moved < far * 0.04: # from far away a small step changes nothing
		return false
	b.eye = eye
	var news := false
	if far > steps[2] * 1.06:
		if b.level.count(3) == b.level.size():
			return false
		b.level.fill(3)
		news = true
	else:
		var back := Vector3.ZERO # on a march: about so far he still has to go
		if t.until > 0.0:
			var c_: Vector4 = b.tells.came
			back = (Vector3(c_.x, 0, c_.y) - t.node.position - t.node.basis * b.shift) * (1.0 - clampf((clock - c_.w - 0.8) / (t.until - c_.w - 2.0), 0.0, 1.0))
		for i in b.own.size():
			var p: Vector3
			p = at * b.xf[i].origin
			if t.state.stream > 0.0:
				p += t.node.basis.z * (_fr(clock * t.state.speed / t.state.stream + b.own[i].r * 7.31 + b.own[i].a) - 0.5) * t.state.stream
			else:
				p += back
			var s := Vector3(p.x - eye.x, l.y, p.z - eye.z).length() * zoom
			var was := b.level[i] & 7
			var now := 3
			for k in 3:
				if s < steps[k] * (1.06 if was <= k else 0.97):
					now = k
					break
			if now > 0 and s < SHADE[_q] * (1.06 if b.level[i] & 8 else 0.97):
				now |= 8
			if b.level[i] != now:
				b.level[i] = now
				news = true
	if news:
		_deal(b, t.node)
	return news


func _deal(b: Men, in_: Node3D = null) -> void:
	var lists: Array = [PackedFloat32Array(), PackedFloat32Array(), PackedFloat32Array(), PackedFloat32Array(), PackedFloat32Array()]
	for i in b.own.size():
		if shown(b, i) and b.level[i] != 9:
			lists[b.level[i] & 7].append_array(b.raw[i])
			if b.level[i] & 8:
				lists[4].append_array(b.raw[i])
	for k in 5:
		var n: MultiMeshInstance3D = b.draws[k]
		var many: int = lists[k].size() / 16
		if many == 0:
			if n:
				n.visible = false
			continue
		if n == null:
			if in_ == null:
				continue
			n = MultiMeshInstance3D.new()
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_custom_data = true
			mm.mesh = body(b.who) if k == 0 else body(b.who).get_meta("lods")[mini(k, 2) - 1 if k != 3 else 2]
			mm.instance_count = b.own.size()
			n.multimesh = mm
			n.material_override = b.mat
			n.cast_shadow = [GeometryInstance3D.SHADOW_CASTING_SETTING_ON if SHADE[_q] > 0.0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY][k]
			n.set_meta("hangs", true)
			n.set_meta("dressed", true)
			n.set_meta("who", b.who)
			b.draws[k] = n
			in_.add_child(n)
			for w in b.tells:
				n.set_instance_shader_parameter(w, b.tells[w])
			b.put()
		n.visible = true
		lists[k].resize(b.own.size() * 16)
		n.multimesh.buffer = lists[k]
		n.multimesh.visible_instance_count = many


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
	mm.instance_count = int(ceil(q.n * SHARE[_q]))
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
