class_name SliceForge
extends RefCounted
## Blows made for this game, pose by pose. A free clip is made for a man with a light
## stick; here the hips lead, the chest follows, the arm and the weapon come last, and
## the feet stand where the weight is.
##   godot --headless -s res://tools/forge_moves.gd      writes slice/assets/anim/forged.res
##   the clips themselves: slice/anim/blows.gd
##
## A clip is a list of moments [seconds, {channel: value}]. A channel that a moment does
## not name goes straight from the one before to the one after. Metres and degrees, for a
## man of 1.8 m who looks along +Z; his left is +X.
##   hip  [x, y, z]      the hips, from where they are when he stands straight
##   hr   [turn, lean, tilt]   turn: + to his left; lean: + forward; tilt: + to his left (his head goes to +X)
##   cr   [turn, bend, tilt]   the chest, from the hips
##   look [turn, down, tilt]   where the face points (it does not follow the chest); tilt: + to his left shoulder
##   rh   [x, y, z]      right fist, from the middle of the shoulders, turning with the chest
##   rw   [x, y, z]      where the weapon points, likewise
##        a fourth number of 1: not turning with the chest (to keep a point on its mark);
##        of 2 (rh only): from where his shoulders are when he stands, whatever he does (a staff on the ground)
##   lh   [x, y, z]      left fist, likewise
##        a fourth number: as rh. Both hands: 3 is like 2, but the height counts from the ground
##   lw   [x, y, z, 0..1, 0..1]   the left fist holds a shaft of its own (a walking stick): where it points,
##        whether it turns with the chest (as rw), and how much it holds
##   on   [0..1, m]      the left hand holds the shaft, so many metres from the right one
##   re, le              which way the elbows point
##   rf, lf  [x, z, turn, up, heel]   a foot: where it stands, how high it is lifted, heel up (degrees; past 90 he kneels on the back of his foot)
##   rt, lt  [0..1]      the foot does not stand but hangs from its shin; then x, z and up are the place of the ankle (sitting, lying)
##   op   [right, left]  0 the fist is closed, 1 the hand hangs open
##   rk, lk              which way the knees point
## For people's own manners (slice/anim/manners.gd), whose hands are mostly empty:
##   free [0..1]         the right hand holds nothing and hangs as its arm does
##   ra, la  [x, y, z, x, y, z, 0..1]   an empty hand: where its fingers point, where its palm
##        looks, and how much of that it does; turning with the chest

const REST := {
	"hip": [0.0, -0.05, 0.0], "hr": [0.0, 4.0, 0.0], "cr": [0.0, 6.0, 0.0], "look": [0.0, 4.0, 0.0],
	"rh": [-0.30, -0.34, 0.24, 0.0], "rw": [-0.15, 0.55, 0.80, 0.0], "lh": [0.32, -0.36, 0.20, 0.0], "lw": [0.0, 1.0, 0.0, 1.0, 0.0], "on": [0.0, 0.3],
	"re": [-0.7, -0.6, -0.5], "le": [0.7, -0.6, -0.5],
	"op": [0.0, 0.0],
	"free": [0.0], "ra": [0.0, 0.0, 1.0, 1.0, 0.0, 0.0, 0.0], "la": [0.0, 0.0, 1.0, -1.0, 0.0, 0.0, 0.0],
	"rf": [-0.17, -0.12, -28.0, 0.0, 0.0], "lf": [0.15, 0.16, 12.0, 0.0, 0.0], "rk": [-0.35, 0.0, 1.0], "lk": [0.25, 0.0, 1.0], "rt": [0.0], "lt": [0.0],
}
const FPS := 60.0

var fps := FPS
var life := {} ## what never stops in a living body: {"breath": seconds of one, "deep": 1.0, "sway": seconds, "wide": metres}
var _mid := Vector3(0, 1.441, -0.03) ## between the shoulders
var _ball := Vector3(0, 0.015, 0.13) ## the ball of the foot, from the place a foot is given
var _ankle := Vector3(0, 0.089, -0.15) ## and the ankle, from the ball

## What an arm can do, in degrees: how far an elbow folds, and how high it may stand over the shoulder while
## the hand hangs below it. Who walks or runs carries his elbows low. Without this a pose with the fist near the
## shoulder throws the elbow up beside the head, like a broken wing. Checked by tools/arms_check.gd.
## "upright": over the shoulder as the world sees it, however far he leans (else as his chest sees it).
const ARMS := {"fold": 140.0, "wing": 10.0, "upright": false}
const ARMS_GOING := {"fold": 112.0, "wing": -22.0, "upright": true}
## In the air the free hand reaches out: folded further, his gold guard lies against the armlet and the
## arm looks broken off (seen in First Feel 2).
const AIR := ["Leap_Up", "Leap_Fly", "Leap_Fall", "Air_Leap", "Vault_Up", "Vault_Across"]
const AIR_FOLD := 42.0
const GOING := ["Bound_Run", "Jog_Fwd", "Walk", "Walk_Formal", "Sprint", "Crouch_Fwd", "Polearm_Run", "Wade", "Arms_Run", "Arms_Walk", "Side_L", "Side_R"]

var arms := ARMS
## What back, neck and wrists can do, in degrees. Without it a blow that winds itself up turns the chest right round over
## the hips, and a fist whose shaft points along the forearm breaks at the wrist. Empty: no limits. For whom: "joints" in
## the LIFE of his file (slice/anim/people); a person needs to be looked at again when he gets it. Checked by tools/joints_check.gd.
const JOINTS := {"back": 44.0, "neck": 78.0, "wrist": 62.0, "twist": 95.0}
var joints := {}
var trunk := {} ## the shape of his chest and belly (slice/anim/trunk.gd): then no empty hand goes into it

var sk: Skeleton3D
var prefix := ""
var _rest: Array[Transform3D] = [] ## of every bone, in the body's own space
var _grip := {} ## side -> [shaft, fingers] in the hand bone's own space
var _fist := {} ## bone -> how the finger lies closed round a shaft


func setup(skel: Skeleton3D, where: String, fists: Animation) -> void:
	sk = skel
	prefix = where
	for i in sk.get_bone_count():
		_rest.append(sk.get_bone_global_rest(i))
	for s in ["L", "R"]:
		var hand := _rest[sk.find_bone("DEF-hand." + s)]
		var idx := _rest[sk.find_bone("DEF-f_index.01." + s)].origin
		var pky := _rest[sk.find_bone("DEF-f_pinky.01." + s)].origin
		var shaft := (idx - pky).normalized()
		var out := (idx + pky) * 0.5 - hand.origin
		out = (out - shaft * out.dot(shaft)).normalized()
		_grip[s] = Basis(shaft.cross(out), shaft, out).transposed() * hand.basis.orthonormalized() # hand as seen from the shaft
	for t in fists.get_track_count():
		var p := str(fists.track_get_path(t))
		var bone := p.get_slice(":", 1)
		if fists.track_get_type(t) == Animation.TYPE_ROTATION_3D and bone.ends_with(".R") and (bone.contains("f_") or bone.contains("thumb")):
			_fist[bone] = fists.rotation_track_interpolate(t, 0.2)


## For one person's own body: his shoulders, his feet, the middle under his hips.
func measure() -> void:
	var at := func(b: String) -> Vector3: return _rest[sk.find_bone(b)].origin
	_mid = (at.call("DEF-upper_arm.L") + at.call("DEF-upper_arm.R")) * 0.5
	var foot: Vector3 = at.call("DEF-foot.L")
	var toe: Vector3 = at.call("DEF-toe.L")
	var long := Vector2(toe.x - foot.x, toe.z - foot.z).length()
	_ankle = Vector3(0, foot.y - toe.y, -long)
	for s in ["L", "R"]: # a weapon lies in his fist as SliceRakshasa.hold puts it there: along +Z while he rests
		var hand := _rest[sk.find_bone("DEF-hand." + s)]
		var out: Vector3 = ((at.call("DEF-f_index.01." + s) + at.call("DEF-f_pinky.01." + s)) * 0.5 - hand.origin) * Vector3(1, 1, 0)
		out = out.normalized()
		_grip[s] = Basis(Vector3.BACK.cross(out), Vector3.BACK, out).transposed() * hand.basis.orthonormalized()
	_ball = Vector3(0, toe.y, at.call("DEF-thigh.L").z - 0.02 + long)


## Breath and balance, on top of whatever he does.
func _live(v: Dictionary, t: float) -> void:
	if life.is_empty():
		return
	var b := sin(TAU * t / float(life.get("breath", 3.6)))
	var deep: float = life.get("deep", 1.0)
	v.cr[1] -= b * 1.3 * deep
	v.look[1] += b * 0.5 * deep
	v.hip[1] += b * 0.003 * deep
	for h in ["rh", "lh"]: # the shoulders rise, the hands a little later
		var late := sin(TAU * t / float(life.get("breath", 3.6)) - 0.7)
		if v[h][3] > 1.0:
			continue
		v[h][1] += late * 0.007 * deep
		v[h][0] += late * 0.005 * deep * (1.0 if h == "lh" else -1.0)
	var s := TAU * t / float(life.get("sway", 7.2))
	var wide: float = life.get("wide", 0.012)
	v.hip[0] += sin(s) * wide
	v.hip[2] += sin(2.0 * s + 0.6) * wide * 0.4
	v.hr[2] -= sin(s) * wide * 90.0
	v.cr[2] += sin(s - 0.4) * wide * 90.0
	v.look[0] += sin(s - 0.9) * wide * 110.0


# ------------------------------------------------------------------ between the moments
## One number that passes through every [t, v] without overshooting, at rest at both ends.
static func _through(keys: Array, t: float) -> float:
	var n := keys.size()
	if n == 1 or t <= keys[0][0]:
		return keys[0][1]
	if t >= keys[n - 1][0]:
		return keys[n - 1][1]
	var i := 0
	while t > keys[i + 1][0]:
		i += 1
	var slope := func(k: int) -> float:
		if k <= 0 or k >= n - 1:
			return 0.0
		var h0: float = keys[k][0] - keys[k - 1][0]
		var h1: float = keys[k + 1][0] - keys[k][0]
		var d0: float = (keys[k][1] - keys[k - 1][1]) / h0
		var d1: float = (keys[k + 1][1] - keys[k][1]) / h1
		if d0 * d1 <= 0.0:
			return 0.0
		var w1 := 2.0 * h1 + h0
		var w2 := h1 + 2.0 * h0
		return (w1 + w2) / (w1 / d0 + w2 / d1)
	var h: float = keys[i + 1][0] - keys[i][0]
	var u: float = (t - keys[i][0]) / h
	var m0: float = slope.call(i) * h
	var m1: float = slope.call(i + 1) * h
	var u2 := u * u
	var u3 := u2 * u
	return (2.0 * u3 - 3.0 * u2 + 1.0) * float(keys[i][1]) + (u3 - 2.0 * u2 + u) * m0 + (-2.0 * u3 + 3.0 * u2) * float(keys[i + 1][1]) + (u3 - u2) * m1


## loop: its length; then what comes before the first moment is the end of the round before.
static func _channels(moments: Array, loop := 0.0) -> Dictionary:
	var out := {}
	for c in REST:
		var parts := []
		for j in REST[c].size():
			parts.append([])
		for m in moments:
			if m[1].has(c):
				for j in REST[c].size():
					var v: Array = m[1][c]
					parts[j].append([float(m[0]), float(v[j]) if j < v.size() else float(REST[c][j])])
		for j in parts.size():
			if parts[j].is_empty():
				parts[j].append([0.0, float(REST[c][j])])
			elif loop > 0.0:
				var once: Array = parts[j]
				parts[j] = once.map(func(k): return [k[0] - loop, k[1]]) + once + once.map(func(k): return [k[0] + loop, k[1]])
		out[c] = parts
	return out


## A hand that is counted from the shoulders in one moment and from the ground in another would swing wide between the two:
## then all its moments are counted from the ground.
func _same_ground(moments: Array, loop: float) -> Array:
	var out := moments
	for c in ["rh", "lh"]:
		var ground := moments.filter(func(m): return m[1].has(c) and m[1][c].size() > 3 and m[1][c][3] > 2.5).size()
		if ground == 0 or ground == moments.filter(func(m): return m[1].has(c)).size():
			continue
		var ch := _channels(moments, loop)
		if out == moments:
			out = moments.duplicate(true)
		for m in out:
			var h: Array = m[1].get(c, [])
			if h.is_empty() or h.size() > 3 and h[3] > 2.5:
				continue
			var v := {}
			for k in ch:
				v[k] = ch[k].map(func(part): return _through(part, m[0]))
			var c3 := sk.find_bone("DEF-spine.003")
			var at := _hand_at(v[c], pose(v)[c3] * (_rest[c3].affine_inverse() * _mid), _turn(v.hr[0], v.hr[1], v.hr[2]) * _turn(v.cr[0], v.cr[1], v.cr[2]))
			m[1][c] = [at.x - _mid.x, at.y, at.z - _mid.z, 3.0]
	return out


# ------------------------------------------------------------------ one clip
## loop: seconds, for a clip that goes round; then the last moment is not repeated.
## ground: how deep the weapon may go into the ground.
## steps_: a foot that stands elsewhere in the next moment is lifted on its way there, one after the other,
## if it has at least so many seconds for it (in a blow he drives himself forward over the ground); -1: never.
func make(moments: Array, loop := 0.0, ground := 0.04, steps_ := -1.0) -> Animation:
	var ch := _channels(_same_ground(moments, loop), loop)
	var a := Animation.new()
	a.length = loop if loop > 0.0 else moments[-1][0]
	var tracks := {}
	for i in sk.get_bone_count():
		var n := sk.get_bone_name(i)
		if n == "root" or not n.begins_with("DEF-"):
			continue
		tracks[i] = a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(tracks[i], NodePath(prefix + ":" + n))
	var hips := sk.find_bone("DEF-hips")
	var ht := a.add_track(Animation.TYPE_POSITION_3D)
	a.track_set_path(ht, NodePath(prefix + ":DEF-hips"))
	var steps := int(ceil(a.length * fps))
	var last := {}
	var mended := []
	for again in 3 if clear else 0: # what softening left over is mended once more
		var more := _mend(ch, a.length, steps, loop > 0.0, ground, mended)
		if more.is_empty():
			break
		mended = more
	for s in steps + 1:
		var t := minf(s / fps, a.length)
		var v := {}
		for c in ch:
			var q := []
			for part in ch[c]:
				q.append(_through(part, t))
			v[c] = q
		if steps_ >= 0.0:
			_step(v, moments, t, loop, steps_)
		_live(v, t)
		_fix = mended[s] if not mended.is_empty() else {}
		var g := pose(v)
		_fix = {}
		for i in tracks:
			var par := sk.get_bone_parent(i)
			var r: Quaternion = (g[par].basis.orthonormalized().inverse() * g[i].basis.orthonormalized()).get_rotation_quaternion().normalized()
			if last.has(i) and (last[i] as Quaternion).dot(r) < 0.0:
				r = -r
			last[i] = r
			a.rotation_track_insert_key(tracks[i], t, r)
		var root := g[sk.get_bone_parent(hips)]
		a.position_track_insert_key(ht, t, root.affine_inverse() * g[hips].origin)
	return a


## The limits for the clip of this name; before make().
## `cuffed`: whose forearm is in a stiff gold guard up to the elbow (Angada): folded further, it swallows the elbow.
func limit(clip: String, cuffed := false) -> void:
	arms = (ARMS_GOING if clip in GOING else ARMS).duplicate()
	if cuffed:
		arms.fold = minf(arms.fold, AIR_FOLD if clip in AIR else 104.0)


# ------------------------------------------------------------------ out of his own body
## For a body measured by SliceClear: weapon and arms are moved just as far as they would lie in the
## body or in the ground, and gently, so that nothing jerks. The left hand goes with the shaft.
var clear: SliceClear
var weapon: Array = [] ## [node in the right hand, its lowest and highest point along the shaft]
var _fix := {} ## what pose() moves: {"turn": the shaft, "rh", "lh", "re", "le"}, each a vector


func _rings_of(g: Array[Transform3D]) -> void:
	clear._rings.clear()
	for q: Dictionary in clear._m.rings:
		q.now = g[sk.find_bone(q.bone)] * (q.rest as Transform3D)
		q.inv = (q.now as Transform3D).affine_inverse()
		clear._rings.append(q)
	if clear._m.has("row"): # Ravana's heads
		clear._wall = g[sk.find_bone("DEF-head")] * (clear._m.row.rest as Transform3D)
		clear._wall_inv = clear._wall.affine_inverse()


func _lies_in(fist: Vector3, y: Vector3, ground: float) -> float:
	var sum := 0.0
	for i in 12:
		var at := lerpf(weapon[1], weapon[2], i / 11.0)
		var p := fist + y * at
		if absf(at) > 0.14:
			sum += clear._out(p, 0.035, true).length()
		sum += maxf(0.0, -ground - p.y)
	return sum


static func _turned(y: Vector3, by: Vector3) -> Vector3:
	return y if by.length() < 0.001 else y.rotated(by.normalized(), by.length())


func _mend(ch: Dictionary, length: float, steps: int, round_: bool, ground: float, so_far := []) -> Array:
	var out := []
	var none := {"turn": Vector3.ZERO, "rh": Vector3.ZERO, "lh": Vector3.ZERO, "re": Vector3.ZERO, "le": Vector3.ZERO}
	var any := false
	var before := none
	for s in steps + 1:
		var t := minf(s / fps, length)
		var v := {}
		for c in ch:
			v[c] = ch[c].map(func(part): return _through(part, t))
		_live(v, t)
		_fix = so_far[s] if not so_far.is_empty() else {}
		var g := pose(v)
		_fix = {}
		_rings_of(g)
		var f := none.duplicate()
		for side in ["R", "L"]:
			var e := g[sk.find_bone("DEF-forearm." + side)].origin
			var h := _palm(g[sk.find_bone("DEF-hand." + side)], side)
			var thick: float = clear._m.arm.get(side, 0.05)
			var off := clear._out(h, thick * 0.7, false)
			f["rh" if side == "R" else "lh"] = off
			var el := clear._out(e.lerp(h, 0.35), thick * 0.8, false)
			f["re" if side == "R" else "le"] = el * 6.0
		if not weapon.is_empty():
			var x := g[sk.find_bone("DEF-hand.R")] * (weapon[0] as Node3D).transform
			var y := x.basis.y.normalized()
			var fist: Vector3 = x.origin + f.rh
			if _lies_in(fist, y, ground) > 0.02:
				var best := INF
				var side := y.cross(Vector3.UP if absf(y.y) < 0.9 else Vector3.FORWARD).normalized()
				var away := (fist - g[sk.find_bone("DEF-spine.003")].origin) * Vector3(1, 0, 1)
				away = away.normalized()
				for k in 9:
					for j in 12 if k > 0 else 1:
						var by := side.rotated(y, TAU * j / 12.0) * deg_to_rad(k * 9.0)
						for o: Vector3 in [Vector3.ZERO, away * 0.08, away * 0.16, Vector3.UP * 0.10, (away + Vector3.UP) * 0.10]:
							var cost := _lies_in(fist + o, _turned(y, by), ground) * 5.0 + by.length() * 0.8 + o.length() * 1.6 + (by - (before.turn as Vector3)).length() * 0.5
							if cost < best:
								best = cost
								f.turn = by
								f.rh = clear._out(x.origin, 0.04, false) + o
		before = f
		for k in f:
			any = any or (f[k] as Vector3).length() > 0.004
		out.append(f)
	if not any:
		return []
	# what one moment needs, those around it prepare
	var n := out.size()
	var far := int(round(fps * 0.14))
	var soft := []
	for s in n:
		var f := {}
		for k in none:
			var sum := Vector3.ZERO
			var w := 0.0
			for d in range(-far, far + 1):
				var i := posmod(s + d, n - 1) if round_ and n > 1 else clampi(s + d, 0, n - 1)
				var u: Vector3 = out[i][k]
				var weight := (1.0 - absf(d) / (far + 1.0)) * (0.06 + u.length()) # the one that needs most counts most
				sum += u * weight
				w += weight
			f[k] = sum / w
			if not so_far.is_empty():
				f[k] += so_far[s][k]
		soft.append(f)
	return soft


static func _step(v: Dictionary, moments: Array, t: float, loop: float, least := 0.0) -> void:
	var go := {}
	for c in ["lf", "rf"]:
		var had := moments.filter(func(m): return m[1].has(c))
		for i in had.size() - (0 if loop > 0.0 else 1):
			var from: float = had[i][0]
			var to: float = had[i + 1][0] if i + 1 < had.size() else had[0][0] + loop
			var a: Array = had[i][1][c] + REST[c].slice(had[i][1][c].size())
			var b: Array = had[(i + 1) % had.size()][1][c]
			b = b + REST[c].slice(b.size())
			var far := Vector2(b[0] - a[0], b[1] - a[1]).length()
			if t < from or t > to or to - from < maxf(0.01, least) or far < 0.035 or a[3] > 0.02 or b[3] > 0.02 or a[4] > 60.0 or b[4] > 60.0:
				continue
			var other: String = "rf" if c == "lf" else "lf"
			if least > 0.0 and moments.any(func(m): return m[0] >= from - 0.01 and m[0] <= to + 0.01 and m[1].has(other) and m[1][other].size() > 3 and m[1][other][3] > 0.02): # he stands on this one
				continue
			go[c] = [(t - from) / (to - from), a, b, far]
	for c in go:
		var u: float = go[c][0]
		if go.size() > 1: # never both at once
			u = clampf(u * 2.0 - (0.0 if c == "lf" else 1.0), 0.0, 1.0)
		var w := smoothstep(0.0, 1.0, u)
		for k in 5:
			v[c][k] = lerpf(go[c][1][k], go[c][2][k], w)
		v[c][3] += sin(PI * u) * minf(0.4 * go[c][3], 0.07)
		v[c][4] += sin(PI * minf(u * 1.4, 1.0)) * 10.0


static func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


static func _turn(yaw: float, lean: float, tilt: float) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(yaw)) * Basis(Vector3.RIGHT, deg_to_rad(lean)) * Basis(Vector3.BACK, -deg_to_rad(tilt))


## Where every bone is, in the body's own space.
func pose(v: Dictionary) -> Array[Transform3D]:
	var g: Array[Transform3D] = []
	g.resize(sk.get_bone_count())
	g[0] = _rest[0]
	var hr := _turn(v.hr[0], v.hr[1], v.hr[2])
	var back: float = v.cr[0] if joints.is_empty() else _soft(v.cr[0], joints.back)
	var cr := _turn(back, v.cr[1], v.cr[2])
	var chest := hr * cr
	var gaze: float = v.look[0]
	if not joints.is_empty(): # the head stays behind when the chest goes farther round than a neck does
		gaze = v.hr[0] + back + _soft(gaze - v.hr[0] - back, joints.neck)
	var look := _turn(gaze, v.look[1], v.look[2])
	var part := {
		"DEF-hips": hr,
		"DEF-spine.001": hr * Basis(Quaternion.IDENTITY.slerp(cr.get_rotation_quaternion(), 0.30)),
		"DEF-spine.002": hr * Basis(Quaternion.IDENTITY.slerp(cr.get_rotation_quaternion(), 0.66)),
		"DEF-spine.003": chest,
		"DEF-neck": Basis(chest.get_rotation_quaternion().slerp(look.get_rotation_quaternion(), 0.45)),
		"DEF-head": Basis(chest.get_rotation_quaternion().slerp(look.get_rotation_quaternion(), 0.9)),
	}
	var set_turn := func(i: int, turn: Basis) -> void:
		var p := sk.get_bone_parent(i)
		g[i] = Transform3D(turn * _rest[i].basis, g[p] * (_rest[p].affine_inverse() * _rest[i].origin))
	for i in sk.get_bone_count():
		var n := sk.get_bone_name(i)
		if part.has(n):
			set_turn.call(i, part[n])
			if n == "DEF-hips":
				g[i].origin = _rest[i].origin + _v(v.hip)
	# the arms, from the middle of the shoulders
	var c3 := sk.find_bone("DEF-spine.003")
	var mid := g[c3] * (_rest[c3].affine_inverse() * _mid)
	var rh := _hand_at(v.rh, mid, chest)
	var rw := (chest * _v(v.rw).normalized()).lerp(_v(v.rw).normalized(), clampf(v.rw[3], 0.0, 1.0)).normalized()
	var lh := _hand_at(v.lh, mid, chest)
	var lw := (chest * _v(v.lw).normalized()).lerp(_v(v.lw).normalized(), clampf(v.lw[3], 0.0, 1.0)).normalized()
	var re := chest * _v(v.re)
	var le := chest * _v(v.le)
	if not _fix.is_empty():
		rh += _fix.rh
		lh += _fix.lh
		rw = _turned(rw, _fix.turn)
		re += _fix.re
		le += _fix.le
	var on: float = clampf(v.on[0], 0.0, 1.0)
	if not trunk.is_empty():
		rh = rh.lerp(_outside(rh, g, chest, hr), clampf(v.free[0], 0.0, 1.0))
		lh = lh.lerp(_outside(lh, g, chest, hr), 1.0 - clampf(v.lw[4], 0.0, 1.0))
	_arm(g, set_turn, "R", rh, rw, 1.0 - clampf(v.free[0], 0.0, 1.0), re, chest, v.ra)
	var right := g[sk.find_bone("DEF-hand.R")]
	var fist_at := _palm(right, "R")
	if not joints.is_empty() and v.free[0] <= 0.0: # where his wrist lets the shaft point
		rw = (right.basis.orthonormalized() * (_grip.R as Basis).inverse()).y.normalized()
	_arm(g, set_turn, "L", lh.lerp(fist_at + rw * float(v.on[1]), on), lw if v.lw[4] > 0.0 else rw, maxf(on, clampf(v.lw[4], 0.0, 1.0)), le, chest, v.la, on)
	for s in ["R", "L"]:
		_leg(g, set_turn, s, v["rf" if s == "R" else "lf"], _v(v["rk" if s == "R" else "lk"]), clampf(v["rt" if s == "R" else "lt"][0], 0.0, 1.0))
	for i in sk.get_bone_count(): # fingers, toes
		if g[i] == Transform3D():
			var p := sk.get_bone_parent(i)
			g[i] = g[p] * sk.get_bone_rest(i)
			var n := sk.get_bone_name(i)
			var f := n.trim_suffix(".L").trim_suffix(".R") + ".R"
			if _fist.has(f):
				var q: Quaternion = _fist[f]
				if n.ends_with(".L"): # the other hand is its mirror
					q = Quaternion(q.x, -q.y, -q.z, q.w)
				q = q.slerp(sk.get_bone_rest(i).basis.get_rotation_quaternion(), clampf(v.op[1 if n.ends_with(".L") else 0], 0.0, 1.0))
				g[i].basis = g[p].basis.orthonormalized() * Basis(q)
	return g


## The same place, or the nearest one before his body if it is inside it.
func _outside(p: Vector3, g: Array[Transform3D], chest: Basis, hr: Basis) -> Vector3:
	var c3 := sk.find_bone("DEF-spine.003")
	var hips := sk.find_bone("DEF-hips")
	var q := chest.inverse() * (p - g[c3].origin)
	var up := (hr.inverse() * (p - g[hips].origin)) + _rest[hips].origin - _rest[c3].origin # the belly goes with the hips
	var low := smoothstep(-0.18, -0.30, q.y)
	q = q.lerp(up, low)
	var at := q.y / 0.05
	var a: Array = trunk.get(int(floor(at)), [])
	var b: Array = trunk.get(int(floor(at)) + 1, [])
	if a.is_empty() or b.is_empty():
		return p
	var f := at - floorf(at)
	const HAND := 0.040 # half as thick as a hand, and a little air
	var wide := lerpf(a[0], b[0], f) + HAND
	var deep := (lerpf(a[1], b[1], f) if q.z > 0.0 else lerpf(a[2], b[2], f)) + HAND
	var r := sqrt(pow(q.x / wide, 2.0) + pow(q.z / deep, 2.0))
	if r >= 1.0 or r < 0.05:
		return p
	var out := Vector3(q.x / r, q.y, q.z / r) - q
	return p + (chest * out).lerp(hr * out, low)


## Where a fist is meant to be: see rh above for the fourth number.
func _hand_at(h: Array, mid: Vector3, chest: Basis) -> Vector3:
	var from := mid.lerp(_mid, clampf(h[3] - 1.0, 0.0, 1.0)).lerp(Vector3(_mid.x, 0.0, _mid.z), clampf(h[3] - 2.0, 0.0, 1.0))
	return from + (chest * _v(h)).lerp(_v(h), clampf(h[3], 0.0, 1.0))


## The middle of the closed fist.
func _palm(hand: Transform3D, s: String) -> Vector3:
	var i := sk.find_bone("DEF-hand." + s)
	var idx := _rest[sk.find_bone("DEF-f_index.01." + s)].origin
	var pky := _rest[sk.find_bone("DEF-f_pinky.01." + s)].origin
	return hand * (_rest[i].affine_inverse() * (_rest[i].origin.lerp((idx + pky) * 0.5, 0.95)))


## Shoulder, elbow, wrist: the fist arrives at `to` with the shaft along `shaft`.
## `both`: how much this hand is on the other's shaft; there it must arrive, however far the elbow folds.
func _arm(g: Array[Transform3D], set_turn: Callable, s: String, to: Vector3, shaft: Vector3, holds: float, elbow: Vector3, chest: Basis, aim: Array, both := 0.0) -> void:
	var cl := sk.find_bone("DEF-shoulder." + s)
	var ua := sk.find_bone("DEF-upper_arm." + s)
	var fa := sk.find_bone("DEF-forearm." + s)
	var ha := sk.find_bone("DEF-hand." + s)
	set_turn.call(cl, chest)
	set_turn.call(ua, chest)
	# the shoulder itself goes a little way with a high or a far arm
	var want := chest.inverse() * (to - g[ua].origin)
	var side := 1.0 if s == "L" else -1.0
	var up := clampf(want.y * 0.55, -0.12, 0.42)
	var fore := clampf(want.z * 0.4, -0.25, 0.3)
	set_turn.call(cl, chest * Basis(Vector3.BACK, side * up) * Basis(Vector3.UP, -side * fore))
	set_turn.call(ua, chest)
	var a := g[ua].origin
	var l1 := _rest[ua].origin.distance_to(_rest[fa].origin)
	var l2 := _rest[fa].origin.distance_to(_rest[ha].origin)
	var reach := 0.085 # from the wrist to the middle of the fist
	var least := sqrt(l1 * l1 + l2 * l2 + 2.0 * l1 * l2 * cos(deg_to_rad(lerpf(arms.fold, maxf(arms.fold, ARMS.fold), both))))
	var solve := func(w: Vector3) -> Array: # [elbow, wrist]
		var way := w - a
		if way.length() < least: # too near for the elbow: past the shoulder a hand goes below it
			way += chest * Vector3(side * 0.05, -0.20, 0.04) * (1.0 - way.length() / least)
		var d := clampf(way.length(), least, (l1 + l2) * 0.985)
		var dir := way.normalized()
		var along := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
		return [a + dir * along + _elbow(dir, elbow, chest, along, sqrt(maxf(l1 * l1 - along * along, 0.0)), d), a + dir * d]
	var wrist := to - (to - a).normalized() * reach
	var elb := a
	var hand := Basis()
	for turn in 3 if joints.is_empty() else 7: # the fist hangs on the wrist, and the wrist on where the fist must be
		var so_far: Array = solve.call(wrist)
		elb = so_far[0]
		wrist = so_far[1]
		var f := (wrist - elb).normalized()
		var free := _hinge(f, (elb - a).normalized().cross(f), chest)
		var free_hand := free * (_rest[fa].basis.orthonormalized().inverse() * _rest[ha].basis.orthonormalized())
		var fingers := f - shaft * f.dot(shaft) * 0.92
		fingers = (fingers - shaft * fingers.dot(shaft)).normalized()
		hand = Basis(shaft.cross(fingers), shaft, fingers) * (_grip[s] as Basis)
		if holds < 1.0:
			hand = Basis(free_hand.get_rotation_quaternion().slerp(hand.get_rotation_quaternion(), holds))
		if aim[6] > 0.0:
			var tips := (chest * Vector3(aim[0], aim[1], aim[2])).normalized()
			var palm := chest * Vector3(aim[3], aim[4], aim[5])
			palm = (palm - tips * palm.dot(tips)).normalized()
			var thumb := tips.cross(palm) if s == "R" else palm.cross(tips)
			var so := Basis(thumb.cross(tips), thumb, tips) * (_grip[s] as Basis)
			hand = Basis(hand.get_rotation_quaternion().slerp(so.get_rotation_quaternion(), clampf(aim[6], 0.0, 1.0)))
		if not joints.is_empty():
			hand = _wrist(free_hand, hand, f)
		wrist = to - hand * (_rest[ha].basis.orthonormalized().inverse() * (_palm(_rest[ha], s) - _rest[ha].origin))
	var last: Array = solve.call(wrist)
	elb = last[0]
	wrist = last[1]
	var u := (elb - a).normalized()
	var f := (wrist - elb).normalized()
	var x := u.cross(f)
	if x.length() < 0.02:
		x = -elbow.cross(u)
	var ub := _hinge(u, x, chest)
	var fb := _hinge(f, x, chest)
	if not joints.is_empty(): # the last step moved the forearm a little
		var hangs := fb * (_rest[fa].basis.orthonormalized().inverse() * _rest[ha].basis.orthonormalized())
		hand = _wrist(hangs, Basis(hangs.get_rotation_quaternion().slerp(hand.get_rotation_quaternion(), maxf(holds, clampf(aim[6], 0.0, 1.0)))), f)
	# the forearm takes half the turn of the wrist, as bones do
	var rel := (fb.inverse() * hand).get_rotation_quaternion() * (_rest[fa].basis.orthonormalized().inverse() * _rest[ha].basis.orthonormalized()).get_rotation_quaternion().inverse()
	var tw := 2.0 * atan2(rel.y, rel.w)
	tw = wrapf(tw, -PI, PI)
	fb = fb * Basis(Vector3.UP, tw * 0.55)
	g[ua] = Transform3D(ub, a)
	g[fa] = Transform3D(fb, a + u * l1)
	g[ha] = Transform3D(hand, a + u * l1 + f * l2)


## As it is while it is small, and never more than `most`.
static func _soft(x: float, most: float) -> float:
	var free := most * 0.6
	return x if absf(x) <= free else signf(x) * (free + (most - free) * (1.0 - exp(-(absf(x) - free) / (most - free))))


## The hand as near to `hand` as its wrist lets it: `hangs` is how it hangs from the forearm by itself, `f` the way of the forearm.
func _wrist(hangs: Basis, hand: Basis, f: Vector3) -> Basis:
	var q := (hand.orthonormalized() * hangs.orthonormalized().inverse()).get_rotation_quaternion()
	var tw := wrapf(2.0 * atan2(Vector3(q.x, q.y, q.z).dot(f), q.w), -PI, PI)
	var bend := q * Quaternion(f, tw).inverse()
	if bend.w < 0.0:
		bend = -bend
	var much := 2.0 * acos(clampf(bend.w, -1.0, 1.0))
	if much > 0.001:
		bend = Quaternion(bend.get_axis(), deg_to_rad(_soft(rad_to_deg(much), joints.wrist)))
	return Basis(bend * Quaternion(f, deg_to_rad(_soft(rad_to_deg(tw), joints.twist)))) * hangs.orthonormalized()


## From the line shoulder to wrist out to the elbow: as asked for, but turned down as far as it must be
## so that the elbow does not stand over the shoulder. A hand that is raised takes its elbow with it.
func _elbow(dir: Vector3, asked: Vector3, chest: Basis, along: float, off: float, d: float) -> Vector3:
	var top_of: Vector3 = Vector3.UP if arms.upright else chest.y
	var out := (asked - dir * asked.dot(dir)).normalized()
	var down := dir * top_of.dot(dir) - top_of
	var raised := smoothstep(-0.05, 0.18, dir.dot(top_of) * d)
	var top := sin(deg_to_rad(lerpf(arms.wing, 90.0, raised))) * sqrt(along * along + off * off)
	var high := func(o: Vector3) -> float: return (dir * along + o * off).dot(top_of)
	if high.call(out) <= top or down.length() < 0.05:
		return out * off
	down = down.normalized()
	var axis := dir
	var way := out.signed_angle_to(down, axis)
	var lo := 0.0
	var hi := 1.0
	for i in 12:
		var m := (lo + hi) * 0.5
		if high.call(out.rotated(axis, way * m)) > top:
			lo = m
		else:
			hi = m
	return out.rotated(axis, way * hi) * off


## A bone that points along `y` and folds round `x`.
func _hinge(y: Vector3, x: Vector3, chest: Basis) -> Basis:
	x = x - y * x.dot(y)
	if x.length() < 0.0001:
		x = chest.x - y * chest.x.dot(y)
	x = x.normalized()
	return Basis(x, y, x.cross(y))


func _leg(g: Array[Transform3D], set_turn: Callable, s: String, foot: Array, knee: Vector3, hangs := 0.0, once := true) -> void:
	var th := sk.find_bone("DEF-thigh." + s)
	var sh := sk.find_bone("DEF-shin." + s)
	var fo := sk.find_bone("DEF-foot." + s)
	var hips := sk.find_bone("DEF-hips")
	g[th] = Transform3D(Basis(), g[hips] * (_rest[hips].affine_inverse() * _rest[th].origin))
	var a := g[th].origin
	var yaw := Basis(Vector3.UP, deg_to_rad(foot[2]))
	var heel := deg_to_rad(foot[4])
	var ball := Vector3(foot[0], float(foot[3]), foot[1]) + yaw * _ball
	var sole := yaw * Basis(Vector3.RIGHT, heel)
	var ankle := (ball + sole * _ankle).lerp(Vector3(foot[0], foot[3], foot[1]), hangs)
	var l1 := _rest[th].origin.distance_to(_rest[sh].origin)
	var l2 := _rest[sh].origin.distance_to(_rest[fo].origin)
	var way := ankle - a
	var d := clampf(way.length(), 0.12, (l1 + l2) * 0.995)
	var dir := way.normalized()
	knee = yaw * knee if knee.z >= 0.0 else knee
	var out := (knee - dir * knee.dot(dir)).normalized()
	var along := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var kn := a + dir * along + out * sqrt(maxf(l1 * l1 - along * along, 0.0))
	var u := (kn - a).normalized()
	var f := (a + dir * d - kn).normalized()
	var x := u.cross(f)
	if x.length() < 0.02:
		x = out.cross(u) * -1.0
	g[th] = Transform3D(_hinge(u, x, Basis()), a)
	g[sh] = Transform3D(_hinge(f, x, Basis()), kn)
	var stands := (sole * _rest[fo].basis.orthonormalized()).get_rotation_quaternion()
	if hangs > 0.0: # and a little stretched, as a foot is that carries nothing
		var free := g[sh].basis * _rest[sh].basis.orthonormalized().inverse() * Basis(Vector3.RIGHT, 0.45) * _rest[fo].basis.orthonormalized()
		stands = stands.slerp(free.get_rotation_quaternion(), hangs)
	g[fo] = Transform3D(Basis(stands), a + dir * d)
	var to := sk.find_bone("DEF-toe." + s) # the toes stay on the ground when the heel comes up
	var toes := minf(heel, 0.0) if foot[4] < 90.0 else heel * smoothstep(90.0, 135.0, foot[4])
	var toe_turn := (yaw * Basis(Vector3.RIGHT, toes) * _rest[to].basis.orthonormalized()).get_rotation_quaternion()
	if hangs > 0.0:
		toe_turn = toe_turn.slerp((g[fo].basis * _rest[fo].basis.orthonormalized().inverse() * _rest[to].basis.orthonormalized()).get_rotation_quaternion(), hangs)
	g[to] = Transform3D(Basis(toe_turn), g[fo] * (_rest[fo].affine_inverse() * _rest[to].origin))
	var under := _rest[to].origin.y - g[to].origin.y
	if hangs > 0.0:
		under = maxf(under, _rest[fo].origin.y * 0.75 - g[fo].origin.y)
	if once and under > 0.004: # no foot goes through the ground
		_leg(g, set_turn, s, [foot[0], foot[1], foot[2], foot[3] + under, foot[4]], knee, hangs, false)
