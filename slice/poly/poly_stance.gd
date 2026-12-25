class_name PolyStance
extends SkeletonModifier3D
## How each of them stands when nothing else asks for them: the bearing that tells who it is
## before the face does. After Valmiki and the temple bronzes: Rama at ease in the gentle
## three-bend, Lakshmana upright and watchful, Sita quiet with a lotus, Hanuman bowed a
## little with a hand on his heart, Angada proud, Jambavan leaning on his staff.
## Works on the skeleton of the game's Angada: he faces +Z, his left side is +X.

## hips: moved x, y, z and turned (degrees); chest, neck, head: turned (nod, look to his left, lean).
## arm: upper arm, forearm, fingers and thumb, each a direction. foot: across, forward, toes turned out.
const HOW := {
	"rama": {"sole": 0.040, "hips": [Vector3(-0.045, -0.02, 0), Vector3(0, -4, -4)], "chest": Vector3(-3, 4, 5), "head": Vector3(-2, 6, -4),
		"L": [Vector3(0.66, -0.74, 0.10), Vector3(0.46, 0.10, 0.88), Vector3(0.25, 0, 0.97), Vector3.UP],
		"R": [Vector3(-0.34, -0.93, -0.06), Vector3(0.02, -0.50, 0.86), Vector3(0.10, -0.25, 0.96), Vector3(0.10, 0.92, 0.38)],
		"foot": [[0.115, 0.07, 20], [-0.085, -0.02, 12]]},
	"lakshmana": {"sole": 0.040, "hips": [Vector3(0, -0.015, 0), Vector3(0, 8, 0)], "chest": Vector3(-5, 6, 0), "head": Vector3(-1, 20, 0),
		"L": [Vector3(0.50, -0.86, 0.08), Vector3(0.36, -0.30, 0.88), Vector3(0.20, 0, 0.98), Vector3(0.05, 1, 0.05)],
		"R": [Vector3(-0.62, -0.74, -0.26), Vector3(0.52, -0.42, 0.74), Vector3(0.80, -0.30, 0.52), Vector3(0.10, 0.92, 0.38)],
		"foot": [[0.15, 0.05, 24], [-0.15, -0.05, 24]]},
	"sita": {"sole": 0.030, "hips": [Vector3(0.03, -0.01, 0), Vector3(0, 3, 3)], "chest": Vector3(0, -3, -4), "head": Vector3(5, -6, 4),
		"L": [Vector3(0.20, -0.97, -0.02), Vector3(0.12, -0.96, 0.24), Vector3(0.10, -0.96, 0.24), Vector3(-0.20, 0.22, 0.95)],
		"R": [Vector3(-0.26, -0.96, 0.04), Vector3(0.24, 0.10, 0.96), Vector3(0.44, 0.34, 0.80), Vector3(-0.18, 0.90, -0.36)],
		"foot": [[0.07, 0.03, 10], [-0.07, 0, 10]]},
	"hanuman": {"hips": [Vector3(0, -0.03, -0.02), Vector3(3, 0, 0)], "chest": Vector3(6, 0, 0), "head": Vector3(4, -4, 0),
		"L": [Vector3(0.42, -0.90, 0.12), Vector3(-0.62, 0.30, 0.72), Vector3(-0.96, 0.24, 0.10), Vector3(0.24, 0.96, 0.10)],
		"R": [Vector3(-0.42, -0.90, 0.08), Vector3(-0.12, -0.62, 0.78), Vector3(0.10, -0.30, 0.95), Vector3(-0.10, 0.94, 0.30)],
		"foot": [[0.16, 0.03, 22], [-0.16, 0, 22]]},
	"angada": {"hips": [Vector3(-0.02, -0.02, 0), Vector3(0, -8, -2)], "chest": Vector3(-8, 4, 2), "head": Vector3(-2, 8, 0),
		"L": [Vector3(0.80, -0.56, -0.20), Vector3(-0.52, -0.52, 0.68), Vector3(-0.30, -0.86, 0.42), Vector3(0.50, 0.20, 0.84)],
		"R": [Vector3(-0.40, -0.90, 0.10), Vector3(-0.22, -0.30, 0.93), Vector3(0.10, 0.05, 1.0), Vector3(-0.42, 0.90, 0.10)],
		"foot": [[0.19, 0.06, 28], [-0.14, -0.04, 20]]},
	"king": {"hips": [Vector3(0, -0.02, 0), Vector3(0, 6, 0)], "chest": Vector3(-6, 2, 0), "head": Vector3(1, 6, 0),
		"L": [Vector3(0.56, -0.82, -0.02), Vector3(-0.30, -0.36, 0.88), Vector3(-0.50, -0.40, 0.76), Vector3(0.60, 0.60, 0.50)],
		"R": [Vector3(-0.42, -0.90, 0.08), Vector3(-0.12, -0.62, 0.78), Vector3(0.10, -0.30, 0.95), Vector3(-0.10, 0.94, 0.30)],
		"foot": [[0.17, 0.05, 26], [-0.17, -0.03, 24]]},
	"guard": {"hips": [Vector3(0, -0.015, 0), Vector3(0, 4, 0)], "chest": Vector3(-3, 2, 0), "head": Vector3(0, 8, 0),
		"L": [Vector3(0.36, -0.93, -0.02), Vector3(0.10, -0.92, 0.36), Vector3(0.02, -0.95, 0.30), Vector3(-0.30, 0.25, 0.90)],
		"R": [Vector3(-0.44, -0.88, 0.18), Vector3(-0.20, 0.06, 0.98), Vector3(0.0, 0, 1.0), Vector3(-0.02, 1, 0.02)],
		"foot": [[0.15, 0.04, 22], [-0.15, -0.02, 22]]},
	"ease": {"hips": [Vector3(-0.035, -0.02, 0), Vector3(0, -4, -3)], "chest": Vector3(-2, 4, 4), "head": Vector3(-1, 10, -3),
		"L": [Vector3(0.80, -0.56, -0.20), Vector3(-0.60, -0.46, 0.64), Vector3(-0.42, -0.82, 0.38), Vector3(0.50, 0.20, 0.84)],
		"R": [Vector3(-0.30, -0.95, 0.02), Vector3(-0.06, -0.72, 0.68), Vector3(0.06, -0.50, 0.86), Vector3(0.10, 0.86, 0.50)],
		"foot": [[0.13, 0.07, 26], [-0.10, -0.02, 14]]},
	"calm": {"hips": [Vector3(0, -0.015, 0), Vector3(0, 0, 0)], "chest": Vector3(2, 0, 0), "head": Vector3(2, -4, 0),
		"L": [Vector3(0.32, -0.94, 0.08), Vector3(-0.34, 0.02, 0.94), Vector3(-0.60, 0.10, 0.78), Vector3(0.10, 0.98, 0.10)],
		"R": [Vector3(-0.30, -0.95, 0.02), Vector3(-0.08, -0.80, 0.58), Vector3(0.05, -0.62, 0.78), Vector3(0.10, 0.80, 0.58)],
		"foot": [[0.12, 0.03, 18], [-0.12, 0.0, 18]]},
	"queen": {"sole": 0.030, "hips": [Vector3(0.025, -0.01, 0), Vector3(0, 3, 3)], "chest": Vector3(-3, -3, -3), "head": Vector3(0, -8, 3),
		"L": [Vector3(0.24, -0.96, -0.02), Vector3(-0.42, -0.30, 0.86), Vector3(-0.80, -0.16, 0.58), Vector3(0.10, 0.98, 0.16)],
		"R": [Vector3(-0.28, -0.95, 0.10), Vector3(-0.10, 0.36, 0.93), Vector3(-0.10, 0.62, 0.78), Vector3(0.50, 0.56, -0.66)],
		"foot": [[0.07, 0.03, 10], [-0.07, 0, 10]]},
	"jambavan": {"hips": [Vector3(0, -0.05, -0.03), Vector3(4, 0, 0)], "chest": Vector3(9, 0, 0), "head": Vector3(-9, 5, 0),
		"L": [Vector3(0.50, -0.86, 0.06), Vector3(0.10, -0.86, 0.50), Vector3(0.0, -0.92, 0.38), Vector3(-0.50, 0.30, 0.80)],
		"R": [Vector3(-0.44, -0.86, 0.26), Vector3(-0.16, 0.10, 0.98), Vector3(0.0, 0, 1.0), Vector3(-0.04, 1, 0.02)],
		"foot": [[0.19, 0.03, 20], [-0.19, 0.0, 20]]},
	# the great rakshasas. "brute": bent forward over his own weight, knees loose, the club hanging to the ground.
	# "lord": square on wide feet, chest out, the blade held low before him.
	"brute": {"hips": [Vector3(0, -0.10, -0.05), Vector3(12, 8, 0)], "chest": Vector3(30, 6, 2), "head": Vector3(6, -4, 0),
		"L": [Vector3(0.62, -0.76, 0.20), Vector3(0.16, -0.72, 0.68), Vector3(0.02, -0.92, 0.38), Vector3(-0.62, 0.20, 0.76)],
		"R": [Vector3(-0.62, -0.78, -0.02), Vector3(-0.22, -0.88, 0.42), Vector3(-0.04, -0.90, -0.42), Vector3(-0.30, -0.38, 0.87)],
		"foot": [[0.27, 0.14, 30], [-0.27, -0.08, 34]]},
	"lord": {"hips": [Vector3(0, -0.06, 0), Vector3(2, 10, 0)], "chest": Vector3(2, 8, 0), "head": Vector3(5, -2, 0),
		"L": [Vector3(0.66, -0.72, 0.02), Vector3(0.10, -0.62, 0.78), Vector3(0.02, -0.66, 0.75), Vector3(-0.60, 0.40, 0.70)],
		"R": [Vector3(-0.62, -0.76, -0.12), Vector3(-0.16, -0.66, 0.73), Vector3(0.10, -0.80, 0.02), Vector3(0.20, -0.18, 0.96)],
		"foot": [[0.24, 0.12, 28], [-0.24, -0.06, 32]]},
	# padmasana: he sits on the ground, legs folded, back straight, eyes lowered, the hands open on his knees
	"lotus": {"hips": [Vector3(0, -0.80, -0.06), Vector3(-6, 0, 0)], "chest": Vector3(-3, 0, 0), "head": Vector3(9, 0, 0),
		"L": [Vector3(0.40, -0.90, 0.14), Vector3(0.40, -0.62, 0.70), Vector3(0.36, -0.22, 0.90), Vector3(0.95, 0.10, -0.30)],
		"R": [Vector3(-0.40, -0.90, 0.14), Vector3(-0.40, -0.62, 0.70), Vector3(-0.36, -0.22, 0.90), Vector3(-0.95, 0.10, -0.30)],
		"legs": [[Vector3(0.80, -0.16, 0.58), Vector3(-0.97, -0.02, -0.05)], [Vector3(-0.80, -0.08, 0.58), Vector3(0.95, 0.10, 0.10)]]},
}

## Others who stand in the same way.
const LIKE := {"sugriva": "king", "vali": "king", "soldier": "guard", "bear": "guard", "dadhimukha": "guard", "chapala": "guard", "scout": "guard", "tara": "queen",
	"laghu": "ease", "mother": "queen", "child": "ease", "pilgrim": "calm", "elder": "calm", "mainda": "ease", "dvivida": "ease", "gandhamadana": "guard", "honey": "guard", "svayamprabha": "queen", "indra": "king", "ocean": "king", "nala": "ease", "nila": "angada", "messenger": "ease", "sushena": "calm", "vibhishana": "calm",
	"citizen1": "calm", "citizen2": "ease", "citizen3": "calm", "woman1": "queen", "woman2": "queen", "woman3": "queen", "maid1": "queen", "maid2": "ease", "hillman1": "guard", "hillman2": "ease"}

var how := {}
var asked := -1.0 ## seconds he still keeps this bearing, when it is held for a while only (sit)
var anim: AnimationPlayer
var _t := 0.0
var _down := 0.0


func _process(delta: float) -> void:
	if how.has("legs") and asked != -1.0: # down and up again, gently
		asked = maxf(0.0, asked - delta)
		_down = move_toward(_down, 1.0 if asked > 0.0 else 0.0, delta * 1.9)
		influence = smoothstep(0.0, 1.0, _down)
		active = _down > 0.0
	if anim:
		influence = move_toward(influence, 1.0 if anim.current_animation == "Idle" else 0.0, delta * 3.0)
		active = influence > 0.0


## Gives him his bearing; null if he has none of his own. With `anim` he only takes it while he
## stands idle: walking, talking and every other movement stay what they are.
static func take(skel: Skeleton3D, who: String, player: AnimationPlayer = null) -> PolyStance:
	who = LIKE.get(who, who)
	if not HOW.has(who):
		return null
	var m := PolyStance.new()
	m.anim = player
	m.influence = 0.0 if player else 1.0
	m.name = "PolyStance"
	m.how = HOW[who]
	m._t = hash(who) % 7
	skel.add_child(m)
	return m


## He sits down with folded legs and stays so for `secs`; asked again, he stays longer.
static func sit(skel: Skeleton3D, secs := 0.4) -> void:
	var m := skel.get_node_or_null("Lotus") as PolyStance
	if m == null:
		if skel.find_bone("DEF-thigh.L") < 0:
			return
		m = PolyStance.new()
		m.name = "Lotus"
		m.how = HOW.lotus
		m.influence = 0.0
		m.asked = 0.0
		skel.add_child(m)
	m.asked = maxf(m.asked, secs)


static func seated(skel: Skeleton3D) -> bool:
	var m := skel.get_node_or_null("Lotus") as PolyStance
	return m != null and m._down > 0.3


static func rise(skel: Skeleton3D) -> void:
	var m := skel.get_node_or_null("Lotus") as PolyStance
	if m:
		m.asked = 0.0


func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	_t += delta
	var breath := sin(_t * 1.5)
	var turned := {} # bone: how far it is turned from its rest, seen from the whole body
	var where := {}
	var deg: Callable = func(v: Vector3) -> Basis: return Basis.from_euler(v * PI / 180.0)
	var put := func(bone: String, turn: Basis) -> void:
		var b := sk.find_bone(bone)
		var p := sk.get_bone_parent(b)
		var pn := String(sk.get_bone_name(p)) if p >= 0 else ""
		var over: Basis = turned.get(String(pn), Basis())
		var at: Vector3 = where[bone] if where.has(bone) else (where[pn] + over * (sk.get_bone_global_rest(b).origin - sk.get_bone_global_rest(p).origin) if where.has(pn) else sk.get_bone_global_rest(b).origin)
		turned[String(bone)] = turn
		where[String(bone)] = at
		sk.set_bone_global_pose(b, Transform3D(turn * sk.get_bone_global_rest(b).basis, at))
	var rest := func(bone: String) -> Vector3: return sk.get_bone_global_rest(sk.find_bone(bone)).origin
	where["DEF-hips"] = rest.call("DEF-hips") + how.hips[0] - Vector3(0, how.get("sole", 0.0), 0)
	var hips: Basis = deg.call(how.hips[1])
	put.call("DEF-hips", hips)
	for i in 3:
		put.call("DEF-spine.00%d" % (i + 1), hips.slerp(deg.call(how.chest + Vector3(-0.7 * breath, 0, 0)), (i + 1) / 3.0))
	var chest: Basis = turned["DEF-spine.003"]
	var head: Basis = deg.call(how.head)
	put.call("DEF-neck", chest.slerp(head, 0.5))
	put.call("DEF-head", head)
	for s in ["L", "R"]:
		var a: Array = how[s]
		var out := Vector3.RIGHT if s == "L" else Vector3.LEFT
		var up: Vector3 = (a[0] as Vector3).normalized()
		put.call("DEF-shoulder." + s, chest * Basis(Vector3.BACK, deg_to_rad(-7.0 + breath * 0.8) * out.x))
		var elbow: Vector3 = rest.call("DEF-forearm." + s)
		var wrist: Vector3 = rest.call("DEF-hand." + s)
		var r0 := Basis(Quaternion((elbow - rest.call("DEF-upper_arm." + s)).normalized(), up))
		put.call("DEF-upper_arm." + s, r0)
		var lower := (wrist - elbow).normalized()
		var bend := Basis(Quaternion((r0 * lower).normalized(), (a[1] as Vector3).normalized())) * r0
		# the hand: fingers along a[2], thumb along a[3]
		var f: Vector3 = (a[2] as Vector3).normalized()
		var th: Vector3 = ((a[3] as Vector3) - f * f.dot(a[3])).normalized()
		var f0: Vector3 = (rest.call("DEF-f_middle.01." + s) - wrist).normalized()
		var th0 := (Vector3.BACK - f0 * f0.z).normalized()
		var hand := Basis(f, th.cross(f), th) * Basis(f0, th0.cross(f0), th0).transposed()
		var twist := Basis(Quaternion((hand * lower).normalized(), (bend * lower).normalized())) * hand
		put.call("DEF-forearm." + s, bend.slerp(twist, 0.5))
		put.call("DEF-hand." + s, hand)
	if how.has("legs"):
		return _fold(sk, put, rest)
	for i in 2:
		var s: String = ["L", "R"][i]
		var f: Array = how.foot[i]
		var hip: Vector3 = where["DEF-hips"] + hips * (rest.call("DEF-thigh." + s) - rest.call("DEF-hips"))
		var knee0: Vector3 = rest.call("DEF-shin." + s)
		var foot0: Vector3 = rest.call("DEF-foot." + s)
		var goal := Vector3(f[0], foot0.y - float(how.get("sole", 0.0)), foot0.z + f[1])
		var l1: float = (knee0 - rest.call("DEF-thigh." + s)).length()
		var l2 := (foot0 - knee0).length()
		var to := goal - hip
		var d := minf(to.length(), (l1 + l2) * 0.999)
		to = to.normalized()
		var ahead: Vector3 = (rest.call("DEF-toe." + s) - foot0) * Vector3(1, 0, 1)
		ahead = ahead.normalized()
		var fore := Vector3.BACK.rotated(Vector3.UP, deg_to_rad(f[2]) * (1.0 if s == "L" else -1.0))
		var toes := Basis(Quaternion(ahead, fore))
		fore = (fore - to * fore.dot(to)).normalized()
		var c := clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0)
		var knee := hip + (to * c + fore * sqrt(1.0 - c * c)) * l1
		var turn := func(from: Vector3, dir: Vector3) -> Basis: # the bone along dir, the kneecap to the toes
			var fr := from.normalized()
			var z0 := (ahead - fr * fr.dot(ahead)).normalized()
			var z1 := (fore - dir * fore.dot(dir)).normalized()
			return Basis(z1.cross(dir), z1, dir) * Basis(z0.cross(fr), z0, fr).transposed()
		put.call("DEF-thigh." + s, turn.call(knee0 - rest.call("DEF-thigh." + s), (knee - hip).normalized()))
		put.call("DEF-shin." + s, turn.call(foot0 - knee0, (goal - knee).normalized()))
		put.call("DEF-foot." + s, toes)
		put.call("DEF-toe." + s, toes)
	for n in ["cloth_b", "cloth_f"]:
		for k in 3:
			var b := sk.find_bone("%s.0%d" % [n, k + 1])
			if b >= 0:
				sk.set_bone_pose_rotation(b, sk.get_bone_rest(b).basis.get_rotation_quaternion())


## Legs folded under him: each thigh and shin along a direction, the foot pointed, the cloth in his lap.
func _fold(sk: Skeleton3D, put: Callable, rest: Callable) -> void:
	for i in 2:
		var s: String = ["L", "R"][i]
		var thigh: Vector3 = how.legs[i][0].normalized()
		var shin: Vector3 = how.legs[i][1].normalized()
		var knee: Vector3 = rest.call("DEF-shin." + s)
		var foot: Vector3 = rest.call("DEF-foot." + s)
		var ahead: Vector3 = ((rest.call("DEF-toe." + s) - foot) * Vector3(1, 0, 1)).normalized()
		var turn := func(from: Vector3, dir: Vector3, front: Vector3) -> Basis: # the bone along dir, its front side to front
			var fr := from.normalized()
			var z0 := (ahead - fr * fr.dot(ahead)).normalized()
			var z1 := (front - dir * front.dot(dir)).normalized()
			return Basis(z1.cross(dir), z1, dir) * Basis(z0.cross(fr), z0, fr).transposed()
		put.call("DEF-thigh." + s, turn.call(knee - rest.call("DEF-thigh." + s), thigh, -shin))
		put.call("DEF-shin." + s, turn.call(foot - knee, shin, thigh))
		var back := (thigh - shin * thigh.dot(shin)).normalized()
		var toes := Basis(back.cross(shin), back, shin) * Basis(Vector3.UP.cross(ahead), Vector3.UP, ahead).transposed()
		put.call("DEF-foot." + s, toes)
		put.call("DEF-toe." + s, toes)
	for n in ["f", "b"]:
		for k in 3:
			if sk.find_bone("cloth_%s.0%d" % [n, k + 1]) >= 0:
				put.call("cloth_%s.0%d" % [n, k + 1], Basis(Vector3.RIGHT, [-1.35, -0.35, 0.0][k] if n == "f" else 1.35))
	for k in 9: # the tail lies round him on the ground
		var a: Vector3 = rest.call("tail.%02d" % (k + 1))
		var b: Vector3 = rest.call("tail.%02d" % (k + 2))
		var round_ := clampf(k * 0.24 - 0.4, 0.0, 1.8)
		put.call("tail.%02d" % (k + 1), Basis(Quaternion((b - a).normalized(), Vector3(sin(round_), [-1.6, -1.1, -0.5, -0.1][k] if k < 4 else 0.0, -cos(round_)).normalized())))
