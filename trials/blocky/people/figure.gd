class_name Figure
extends SliceActor
## A faceted person on the game's own skeleton, so every clip of the game fits.
## who: angada, hanuman, rama, lakshmana, jambavan, nala, worker

const GOLD := Color("d4932c")
const GOLD_DEEP := Color("a4661c")
const RED := Color("b3202c")
const ORANGE := Color("e8701f")
const SAFFRON := Color("ee8a22")
const DARK := Color("1d1512")
const BEAD := Color("6b2f1a")

const LOOK := {
	"angada": {"kind": "ape", "fur": Color("8a5635"), "fur2": Color("663d26"), "skin": Color("d99a6c"), "cloth": RED, "cloth2": ORANGE, "bulk": 1.14, "size": 1.06, "armour": true, "crown": "prince", "tail": true, "knee": 0.40},
	"hanuman": {"kind": "ape", "fur": Color("efe0c2"), "fur2": Color("cfae7c"), "skin": Color("e59468"), "cloth": Color("a3172e"), "cloth2": SAFFRON, "bulk": 1.28, "size": 1.16, "crown": "band", "tail": true, "knee": 0.60, "bands": true, "sash": Color("f0b03a"), "beads": true},
	"rama": {"kind": "man", "fur": Color("b98360"), "fur2": Color("a06d4c"), "skin": Color("b98360"), "cloth": Color("ec8a34"), "cloth2": Color("d9601f"), "bulk": 1.0, "size": 1.08, "crown": "jata", "knee": 0.16, "sash": Color("e2711d"), "beads": true, "quiver": true, "bow": true},
	"lakshmana": {"kind": "man", "fur": Color("d9a071"), "fur2": Color("c58a5c"), "skin": Color("d9a071"), "cloth": Color("a8552a"), "cloth2": Color("7a3a1e"), "bulk": 0.98, "size": 1.04, "crown": "jata", "knee": 0.18, "sash": Color("c96a2b"), "beads": true, "quiver": true, "bow": true},
	"jambavan": {"kind": "bear", "fur": Color("3b302c"), "fur2": Color("5e4c42"), "skin": Color("9a7a5c"), "cloth": Color("0f6b63"), "cloth2": GOLD_DEEP, "bulk": 1.5, "size": 1.18, "knee": 0.34, "sash": Color("7d2333"), "beads": true, "bands": true, "staff": true},
	"nala": {"kind": "ape", "fur": Color("9b8a78"), "fur2": Color("6f6054"), "skin": Color("d8a27e"), "cloth": Color("1f7f78"), "cloth2": Color("e6b04a"), "bulk": 1.0, "size": 1.0, "crown": "wrap", "tail": true, "knee": 0.44, "sash": Color("e6b04a"), "bands": true},
}
const RAKSHASA := {"kind": "ape", "fur": Color("4d5a63"), "fur2": Color("333c44"), "skin": Color("6d7c80"), "cloth": Color("2a2026"), "cloth2": Color("7a1420"), "bulk": 1.4, "size": 1.2, "knee": 0.46, "bands": true, "horns": true}
const WORK_FUR := ["8a5a34", "6b4a38", "b07a44", "a08a6c", "5a3c2c"]
const WORK_CLOTH := ["1f7f78", "a3172e", "2f5f9e", "d98a24", "5b7f2f"]

var who := ""
var look := {}
var pose: PoseMod
var tail := PackedInt32Array()
var body: MeshInstance3D
var _upright: Array[Node3D] = [] ## bows and staffs stay standing whatever the wrist does
var held: Node3D ## what is in the right hand
var tail_swing := 0.0
var tail_lift := 0.0
var _t := 0.0
var _last_yaw := 0.0
var _s: Shape
var _b := {}


func make(name_: String, seed_v := 1) -> Figure:
	who = name_
	_t = seed_v * 1.7
	if LOOK.has(who):
		look = LOOK[who]
	elif who == "rakshasa":
		look = RAKSHASA
	else:
		look = {"kind": "ape", "fur": Color(WORK_FUR[seed_v % 5]), "fur2": Color(WORK_FUR[seed_v % 5]).darkened(0.25), "skin": Color("dba27a"),
			"cloth": Color(WORK_CLOTH[(seed_v * 3 + 1) % 5]), "cloth2": Color("e0b45a"), "bulk": 0.94 + 0.05 * (seed_v % 4), "size": 0.9 + 0.035 * (seed_v % 5),
			"tail": true, "knee": 0.56, "bands": seed_v % 2 == 0, "beads": seed_v % 3 == 0}
	load_model(AnimLib.BASE, look.size)
	for m in meshes:
		m.queue_free()
	meshes.clear()
	mod.active = false
	for i in skel.get_bone_count():
		_b[skel.get_bone_name(i)] = i
	if look.get("tail", false):
		_add_tail()
	_s = Shape.new(skel, seed_v)
	_torso()
	for side in [1.0, -1.0]:
		_arm(side)
		_leg(side)
	_cloth()
	if not tail.is_empty():
		_tail_mesh()
	if look.kind == "bear":
		_bear_head()
	else:
		_head(look.kind == "ape")
	_wear()
	body = _s.node()
	skel.add_child(body)
	body.skin = skel.create_skin_from_rest_transforms()
	body.skeleton = NodePath("..")
	body.extra_cull_margin = 2.0
	pose = PoseMod.new()
	skel.add_child(pose)
	return self


# --- which bones move a point -------------------------------------------------

func _mix(a: String, b: String, k: float) -> Array:
	k = clampf(k, 0.0, 1.0)
	return [[_b[a], 1.0 - k], [_b[b], k]]


func w_torso(p: Vector3) -> Array:
	if p.y < 1.08:
		return _mix("DEF-hips", "DEF-spine.001", (p.y - 0.98) / 0.1)
	if p.y < 1.2:
		return _mix("DEF-spine.001", "DEF-spine.002", (p.y - 1.1) / 0.1)
	if p.y < 1.44:
		return _mix("DEF-spine.002", "DEF-spine.003", (p.y - 1.24) / 0.12)
	return _mix("DEF-spine.003", "DEF-neck", (p.y - 1.5) / 0.05)


func w_head(_p: Vector3) -> Array:
	return [[_b["DEF-head"], 1.0]]


func w_chest(_p: Vector3) -> Array:
	return [[_b["DEF-spine.003"], 1.0]]


func w_hips(_p: Vector3) -> Array:
	return [[_b["DEF-hips"], 1.0]]


func w_arm(p: Vector3) -> Array:
	var s := ".L" if p.x > 0.0 else ".R"
	var x := absf(p.x)
	if x < 0.24:
		var k := smoothstep(0.1, 0.23, x)
		return [[_b["DEF-spine.003"], (1.0 - k) * 0.5], [_b["DEF-shoulder" + s], (1.0 - k) * 0.5], [_b["DEF-upper_arm" + s], k]]
	if x < 0.6:
		return _mix("DEF-upper_arm" + s, "DEF-forearm" + s, (x - 0.43) / 0.075)
	return _mix("DEF-forearm" + s, "DEF-hand" + s, (x - 0.715) / 0.045)


func w_leg(p: Vector3) -> Array:
	var s := ".L" if p.x > 0.0 else ".R"
	if p.y > 0.7:
		return _mix("DEF-thigh" + s, "DEF-hips", (p.y - 0.86) / 0.16)
	if p.y > 0.3:
		return _mix("DEF-shin" + s, "DEF-thigh" + s, (p.y - 0.485) / 0.1)
	if p.z > 0.06 and p.y < 0.1:
		return _mix("DEF-foot" + s, "DEF-toe" + s, (p.z - 0.08) / 0.06)
	return _mix("DEF-foot" + s, "DEF-shin" + s, (p.y - 0.08) / 0.07)


## Cloth that hangs between the legs follows both of them.
func w_panel(p: Vector3) -> Array:
	var h := clampf((p.y - 0.84) / 0.14, 0.0, 1.0)
	var k := clampf((1.0 - h), 0.0, 1.0)
	return [[_b["DEF-hips"], h + k * 0.3], [_b["DEF-thigh.L"], k * 0.35], [_b["DEF-thigh.R"], k * 0.35]]


# --- the body -----------------------------------------------------------------

## A ring of 12 around the trunk: half width, depth in front and behind, how square.
func _trunk(y: float, hw: float, f: float, b: float, sq := 0.8, pec := 0.0, grow := 0.0) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in 12:
		var a := TAU * (i + 0.5) / 12.0 + PI / 2
		var c := cos(a)
		var s := sin(a)
		var x := signf(c) * pow(absf(c), sq) * (hw + grow)
		var z := signf(s) * pow(absf(s), sq) * ((f if s > 0 else b) + grow)
		if pec != 0.0 and s > 0.6:
			z += pec * (1.0 if absf(c) > 0.4 else -0.3)
		out.append(Vector3(x, y, z - 0.012))
	return out


func _trunk_rows(grow := 0.0) -> Array:
	var k: float = look.bulk
	var belly := 0.07 if look.kind == "bear" else 0.0
	var ke := lerpf(1.0, k, 0.7)
	return [
		_trunk(0.90, 0.165 * ke, 0.115, 0.125, 0.8, 0.0, grow),
		_trunk(1.00, 0.165 * ke + belly * 0.7, 0.112 + belly, 0.115, 0.8, 0.0, grow),
		_trunk(1.09, 0.148 * ke + belly, 0.108 + belly * 1.2, 0.098, 0.8, 0.006, grow),
		_trunk(1.18, 0.165 * k + belly * 0.6, 0.118 + belly, 0.108, 0.8, 0.008, grow),
		_trunk(1.27, 0.200 * k, 0.142 + belly * 0.4, 0.128, 0.8, 0.012, grow),
		_trunk(1.36, 0.218 * k, 0.158, 0.142, 0.78, 0.016, grow),
		_trunk(1.44, 0.205 * k, 0.122, 0.140, 0.78, 0.004, grow),
		_trunk(1.505, 0.125 * k, 0.078, 0.108, 0.9, 0.0, grow),
		_trunk(1.55, 0.072 * ke, 0.066, 0.076, 1.0, 0.0, grow),
		_trunk(1.62, 0.066 * ke, 0.062, 0.070, 1.0),
	]


func _torso() -> void:
	var front: Color = look.skin if look.kind != "man" else look.fur
	var paint := func(i: int, j: int) -> Color:
		# paler chest and belly between the pectoral edges
		return front if (j <= 1 or j >= 10) and i >= 1 and i <= 6 and look.kind != "man" else (look.fur2 if j in [4, 5, 6, 7] and look.kind != "man" else look.fur)
	_s.loft(_trunk_rows(), paint, w_torso)


func _arm(side: float) -> void:
	var k: float = lerpf(1.0, look.bulk, 0.85)
	var rows := [[0.10, 0.075, -0.005], [0.165, 0.092, 0.006], [0.225, 0.086, 0.004], [0.30, 0.070, 0.0], [0.365, 0.069, 0.004], [0.44, 0.050, 0.0], [0.49, 0.054, 0.0],
		[0.55, 0.062, 0.004], [0.63, 0.050, 0.0], [0.70, 0.037, 0.0], [0.745, 0.033, 0.0]]
	var rings := []
	for r in rows:
		rings.append(Shape.ring(Vector3(side * r[0], 1.441 + r[2], -0.066), Vector3(0, r[1] * k, 0), Vector3(0, 0, r[1] * k * 0.95), 8, 0.5))
	var paint := func(i: int, _j: int) -> Color: return look.fur2 if i in [7, 8] and look.kind != "man" else look.fur
	_s.loft(rings, paint, w_arm)
	# the hand: a palm, four fingers, a thumb, on the finger bones
	var s := ".L" if side > 0 else ".R"
	var hk := lerpf(1.0, look.bulk, 0.6) * (1.22 if look.kind != "man" else 1.05)
	var skin: Color = look.skin if look.kind != "bear" else look.fur2
	var hand := func(_p: Vector3) -> Array: return [[_b["DEF-hand" + s], 1.0]]
	var palm := []
	for r in [[0.735, 0.026, 0.017], [0.765, 0.040, 0.021], [0.815, 0.044, 0.018], [0.842, 0.040, 0.013]]:
		palm.append(Shape.ring(Vector3(side * r[0], 1.441, -0.066), Vector3(0, r[2] * hk, 0), Vector3(0, 0, r[1] * hk), 6, 0.5))
	_s.loft(palm, skin, hand)
	for f in ["f_index", "f_middle", "f_ring", "f_pinky", "thumb"]:
		var path := []
		for n in 3:
			path.append(skel.get_bone_global_rest(_b["DEF-%s.0%d%s" % [f, n + 1, s]]).origin)
		path.append(path[2] + (path[2] - path[1]) * 0.9)
		var r := 0.0125 * hk if f != "thumb" else 0.015 * hk
		var wf := func(p: Vector3) -> Array:
			var best := 0
			for n in 3:
				if absf(p.x) >= absf(path[n].x) - 0.004:
					best = n
			return [[_b["DEF-%s.0%d%s" % [f, best + 1, s]], 1.0]]
		_s.tube(path, [r, r * 1.05, r * 0.95, r * 0.6], 5, skin, wf)


func _leg(side: float) -> void:
	var k: float = lerpf(1.0, look.bulk, 0.55)
	var x := side * 0.092
	var rows := [[0.96, 0.098, 0.0], [0.84, 0.098, 0.004], [0.70, 0.083, 0.008], [0.57, 0.062, 0.008], [0.50, 0.060, 0.004], [0.40, 0.066, -0.014], [0.28, 0.052, -0.014], [0.15, 0.036, -0.02], [0.07, 0.042, -0.02]]
	var rings := []
	for r in rows:
		rings.append(Shape.ring(Vector3(x, r[0], r[2] - 0.004), Vector3(r[1] * k, 0, 0), Vector3(0, 0, r[1] * k * 1.05), 8, 0.5))
	var paint := func(i: int, _j: int) -> Color: return look.fur2 if i >= 5 and look.kind != "man" else look.fur
	_s.loft(rings, paint, w_leg)
	var fk := 1.18 if look.kind != "man" else 1.0
	var foot := []
	for r in [[-0.105, 0.028, 0.05], [-0.07, 0.042, 0.085], [0.0, 0.046, 0.092], [0.08, 0.052, 0.062], [0.15, 0.054, 0.040], [0.20, 0.040, 0.022]]:
		var ring := PackedVector3Array()
		for q in [[-1, 0], [-0.9, 0.6], [-0.35, 1], [0.35, 1], [0.9, 0.6], [1, 0]]:
			ring.append(Vector3(x + q[0] * r[1] * fk, q[1] * r[2], r[0] * fk))
		foot.append(ring)
	var fp := func(p: Vector3) -> Array:
		return _mix("DEF-foot" + (".L" if side > 0 else ".R"), "DEF-toe" + (".L" if side > 0 else ".R"), (p.z - 0.09) / 0.05)
	_s.loft(foot, look.skin if look.kind != "bear" else look.fur2, fp)


## A dhoti: two wrapped legs, a pleated fall in front, a belt, a sash.
func _cloth() -> void:
	var k: float = lerpf(1.0, look.bulk, 0.7)
	var hem: float = look.knee
	for side in [1.0, -1.0]:
		var rings := []
		for i in 6:
			var t := i / 5.0
			var y := lerpf(0.985, hem, t)
			var r: float = [0.104, 0.119, 0.118, 0.110, 0.104, 0.110][i]
			if hem < 0.3:
				r *= [1.0, 1.0, 0.98, 0.92, 0.84, 0.82][i]
			var rr := Shape.ring(Vector3(side * 0.09, y, -0.002), Vector3(r * k, 0, 0), Vector3(0, 0, r * k * 1.08), 9, 0.5)
			if i == 5: # an uneven hem
				for q in rr.size():
					rr[q].y += 0.022 if q % 2 == 0 else -0.015
			rings.append(rr)
		var paint := func(i: int, j: int) -> Color:
			return look.cloth2 if i == 4 else (look.cloth.darkened(0.14) if j % 3 == 0 else look.cloth)
		_s.loft(rings, paint, w_leg, Shape.PLAIN, true, false)
	# the fall of pleats
	var low := hem - 0.03
	var cols := 5
	for i in 4:
		var y0 := lerpf(1.0, low, i / 4.0)
		var y1 := lerpf(1.0, low, (i + 1) / 4.0)
		for j in cols:
			var f := func(jj: int, y: float) -> Vector3:
				var spread := lerpf(0.062, 0.098, (1.0 - y) / 0.6)
				var u := (jj / float(cols)) * 2.0 - 1.0
				return Vector3(u * spread, y - (0.03 if y == low else 0.0) * (1.0 - absf(u)), 0.118 * k + 0.028 + (0.045 if look.kind == "bear" else 0.0) + (0.02 if jj % 2 == 0 else 0.0) - 0.02 * absf(u) + (1.0 - y) * 0.03)
			for back in [1.0, -1.0]:
				_s.quad(f.call(j, y0), f.call(j + 1, y0), f.call(j + 1, y1), f.call(j, y1), Vector3(0, 0, back),
					look.cloth if i == 3 else (look.cloth2 if j % 2 == 0 else look.cloth2.darkened(0.12)), w_panel)
	# belt
	var kb: float = lerpf(1.0, look.bulk, 0.7)
	var belly := 0.05 if look.kind == "bear" else 0.0
	var gold: bool = look.get("armour", false) or look.get("bands", false) or who == "worker"
	_s.loft([_trunk(0.955, 0.178 * kb + belly * 0.7, 0.135 + belly, 0.138), _trunk(0.965, 0.192 * kb + belly * 0.7, 0.15 + belly, 0.15), _trunk(1.015, 0.188 * kb + belly * 0.7, 0.146 + belly, 0.146), _trunk(1.025, 0.17 * kb + belly * 0.7, 0.13 + belly, 0.13)],
		GOLD if gold else look.cloth2, w_hips, Shape.GOLD if gold else Shape.PLAIN)
	if gold:
		_s.ball(Vector3(0, 0.99, 0.15 + belly), Vector3(0.042, 0.042, 0.022), GOLD, w_hips, Shape.GOLD, 0.0, 0)
		_s.ball(Vector3(0, 0.99, 0.168 + belly), Vector3(0.018, 0.022, 0.014), Color("d3202e"), w_hips, Shape.PLAIN, 0.0, 0)
	if look.has("sash"):
		_sash(look.sash)


## A cloth over the left shoulder, across the chest, and round behind.
func _sash(col: Color) -> void:
	var rows := _trunk_rows(0.016)
	var at := func(ang: float, y: float) -> Vector3:
		var i := 0
		while i < rows.size() - 2 and rows[i + 1][0].y < y:
			i += 1
		var t := clampf((y - rows[i][0].y) / (rows[i + 1][0].y - rows[i][0].y), 0.0, 1.0)
		var f := fposmod(ang / TAU * 12.0 - 0.5, 12.0)
		var a0 := int(f) % 12
		var a1 := (a0 + 1) % 12
		var p: Vector3 = (rows[i][a0] as Vector3).lerp(rows[i][a1], f - int(f))
		var q: Vector3 = (rows[i + 1][a0] as Vector3).lerp(rows[i + 1][a1], f - int(f))
		return p.lerp(q, t)
	var n := 16
	for i in n:
		var g := func(ii: int, edge: float) -> Vector3:
			var t := ii / float(n)
			var ang := t * TAU # 0 = front middle
			var y := 1.235 + 0.225 * sin(-ang + 0.35) # high over the left shoulder
			var p: Vector3 = at.call(ang, clampf(y + edge, 0.99, 1.53))
			return p
		var a: Vector3 = g.call(i, 0.05)
		var b: Vector3 = g.call(i + 1, 0.05)
		var c: Vector3 = g.call(i + 1, -0.045)
		var d: Vector3 = g.call(i, -0.045)
		var o := (a + b + c + d) * 0.25
		o.y = 0
		_s.quad(a, b, c, d, o, col if i % 2 == 0 else col.darkened(0.1), w_torso)


# --- heads --------------------------------------------------------------------

## Mirrors half an outline (front to back) into a closed ring.
func _half(y: float, pts: Array, k := 1.0) -> PackedVector3Array:
	var out := PackedVector3Array()
	for p in pts:
		out.append(Vector3(p[0] * k, 1.555 + y * k, p[1] * k + 0.012))
	for i in range(pts.size() - 2, 0, -1):
		out.append(Vector3(-pts[i][0] * k, 1.555 + y * k, pts[i][1] * k + 0.012))
	return out


func _head(ape: bool) -> void:
	var k := 1.2 if ape else 1.1
	var skin: Color = look.skin
	var fur: Color = look.fur if ape else Color("17120f")
	var rows: Array
	if ape:
		rows = [
			[0.0, [[0, .05], [.025, .045], [.045, .03], [.062, 0], [.062, -.035], [.04, -.062], [0, -.072]]],
			[0.024, [[0, .132], [.030, .122], [.054, .078], [.074, .02], [.080, -.03], [.052, -.08], [0, -.092]]],
			[0.058, [[0, .158], [.040, .140], [.064, .088], [.090, .02], [.094, -.035], [.060, -.092], [0, -.106]]],
			[0.066, [[0, .150], [.036, .134], [.063, .087], [.091, .02], [.094, -.035], [.060, -.092], [0, -.106]]],
			[0.074, [[0, .164], [.041, .144], [.064, .088], [.092, .02], [.095, -.035], [.061, -.093], [0, -.107]]],
			[0.104, [[0, .158], [.031, .132], [.062, .090], [.092, .02], [.097, -.035], [.063, -.096], [0, -.112]]],
			[0.132, [[0, .118], [.022, .104], [.064, .086], [.091, .02], [.098, -.035], [.064, -.097], [0, -.114]]],
			[0.160, [[0, .108], [.024, .096], [.066, .082], [.090, .02], [.097, -.035], [.063, -.096], [0, -.113]]],
			[0.178, [[0, .124], [.034, .128], [.074, .096], [.092, .02], [.096, -.035], [.062, -.095], [0, -.112]]],
			[0.198, [[0, .112], [.034, .114], [.070, .084], [.090, .015], [.094, -.035], [.060, -.092], [0, -.108]]],
			[0.245, [[0, .080], [.032, .074], [.058, .050], [.076, 0], [.078, -.035], [.050, -.078], [0, -.09]]],
			[0.282, [[0, .025], [.018, .022], [.032, .008], [.040, -.015], [.040, -.035], [.026, -.055], [0, -.06]]],
		]
	else:
		rows = [
			[0.0, [[0, .05], [.022, .046], [.044, .03], [.058, 0], [.058, -.03], [.038, -.06], [0, -.07]]],
			[0.018, [[0, .112], [.020, .106], [.046, .070], [.066, .015], [.070, -.03], [.048, -.078], [0, -.09]]],
			[0.048, [[0, .114], [.026, .106], [.056, .070], [.076, .015], [.082, -.035], [.056, -.09], [0, -.104]]],
			[0.060, [[0, .110], [.022, .104], [.057, .071], [.078, .015], [.084, -.035], [.058, -.092], [0, -.106]]],
			[0.072, [[0, .116], [.022, .106], [.058, .072], [.079, .015], [.085, -.035], [.059, -.094], [0, -.108]]],
			[0.090, [[0, .136], [.017, .108], [.060, .074], [.080, .015], [.087, -.035], [.060, -.096], [0, -.112]]],
			[0.122, [[0, .118], [.014, .100], [.060, .078], [.081, .015], [.088, -.035], [.061, -.098], [0, -.114]]],
			[0.146, [[0, .108], [.018, .094], [.060, .080], [.082, .015], [.089, -.035], [.062, -.098], [0, -.115]]],
			[0.166, [[0, .112], [.030, .108], [.064, .084], [.083, .015], [.089, -.035], [.062, -.098], [0, -.115]]],
			[0.205, [[0, .106], [.032, .100], [.062, .074], [.081, .010], [.087, -.035], [.060, -.096], [0, -.112]]],
			[0.245, [[0, .078], [.030, .072], [.054, .050], [.072, 0], [.075, -.035], [.050, -.08], [0, -.094]]],
			[0.275, [[0, .025], [.018, .022], [.032, .008], [.040, -.015], [.040, -.035], [.026, -.055], [0, -.06]]],
		]
	var rings := []
	for r in rows:
		rings.append(_half(r[0], r[1], k))
	var lip := skin.darkened(0.45)
	var paint := func(i: int, j: int) -> Color:
		var f := mini(j, 11 - j) # 0 at the nose, 5 at the back
		if ape:
			if i == 2 and f <= 1:
				return lip
			if f <= 1 and i <= 8:
				return skin.darkened(0.1) if i in [6, 7] else skin
			return look.fur2 if f == 2 and i < 9 else fur
		if i == 3 and f <= 0:
			return lip
		if (f <= 2 and i <= 8) or (f == 3 and i <= 4):
			return skin
		return fur
	_s.loft(rings, paint, w_head)
	var c := 1.555
	for side in [1.0, -1.0]:
		var x: float = side
		# the eye: white, dark iris, a lid that gives the gaze its weight
		var ey := (0.147 if ape else 0.135) * k + c
		var ez := (0.103 if ape else 0.097) * k + 0.012
		var ex := (0.043 if ape else 0.037) * k * x
		var e := func(dx: float, dy: float, dz := 0.0) -> Vector3: return Vector3(ex + dx * x * k, ey + dy * k, ez + (dz - maxf(dx, 0.0) * 0.45 - minf(dx, 0.0) * 0.1) * k)
		var white := Color("fff6e4")
		var pts := [e.call(-0.019, -0.002), e.call(-0.006, 0.0085), e.call(0.010, 0.008), e.call(0.021, 0.001), e.call(0.009, -0.0075), e.call(-0.007, -0.0085)]
		for q in range(1, 5):
			_s.tri(pts[0], pts[q], pts[q + 1], Vector3(0, 0, 1), white, w_head)
		var iris := Color("5a2c0c") if ape else Color("20120c")
		for q in 6:
			var a0 := TAU * q / 6.0
			var a1 := TAU * (q + 1) / 6.0
			_s.tri(e.call(0.001, 0.0, 0.003), e.call(0.001 + cos(a0) * 0.0078, sin(a0) * 0.0078, 0.0025), e.call(0.001 + cos(a1) * 0.0078, sin(a1) * 0.0078, 0.0025), Vector3(0, 0, 1), iris if q % 2 else iris.darkened(0.3), w_head)
		# brow
		var br := fur.darkened(0.25) if ape else Color("17120f")
		var tilt := 0.010 if ape else 0.004
		var y0 := 0.026 if ape else 0.021
		var th := 0.013 if ape else 0.007
		_s.quad(e.call(-0.022, y0 - tilt, 0.017), e.call(0.004, y0 + th * 0.4, 0.017), e.call(0.004, y0 + th + 0.003, 0.012), e.call(-0.022, y0 - tilt + th, 0.014), Vector3(0, 0.1, 1), br, w_head)
		_s.quad(e.call(0.004, y0 + th * 0.4, 0.017), e.call(0.030, y0 - 0.006, 0.010), e.call(0.030, y0 + 0.001, 0.006), e.call(0.004, y0 + th + 0.003, 0.012), Vector3(0, 0.1, 1), br, w_head)
		if ape:
			# nostrils, cheek fur, ears
			_s.tri(Vector3(x * 0.005, c + 0.100 * k, 0.160 * k + 0.014), Vector3(x * 0.017, c + 0.098 * k, 0.149 * k + 0.014), Vector3(x * 0.012, c + 0.092 * k, 0.157 * k + 0.0145), Vector3(0, 0, 1), lip, w_head)
			for q in 3:
				var b0 := Vector3(x * (0.078 - q * 0.004), c + (0.125 - q * 0.042) * k, 0.035 * k)
				_s.spike(b0, b0 + Vector3(x * 0.052, -0.052, -0.012), Vector3(0, 0.034, 0.008), Vector3(-x * 0.01, 0, 0.036), 4, look.fur2 if q % 2 else fur, w_head)
			_s.ball(Vector3(x * 0.112 * k, c + 0.140 * k, -0.02), Vector3(0.018, 0.036, 0.028), skin, w_head, Shape.PLAIN, 0.0, 0)
		else:
			_s.ball(Vector3(x * 0.088 * k, c + 0.110 * k, -0.005), Vector3(0.010, 0.030, 0.018), skin.darkened(0.08), w_head, Shape.PLAIN, 0.0, 0)
		if look.get("beads", false) or look.get("armour", false) or look.get("bands", false):
			_s.ball(Vector3(x * (0.120 if ape else 0.092) * k, c + (0.096 if ape else 0.072) * k, -0.008), Vector3(0.015, 0.021, 0.015), GOLD, w_head, Shape.GOLD, 0.0, 0)
	if not ape: # the tilak and long hair behind
		var z := 0.114 * k + 0.0135
		_s.quad(Vector3(-0.004, c + 0.172 * k, z), Vector3(0.004, c + 0.172 * k, z), Vector3(0.0035, c + 0.200 * k, z - 0.005), Vector3(-0.0035, c + 0.200 * k, z - 0.005), Vector3(0, 0, 1), Color("e03a1e"), w_head)
		_s.loft([Shape.ring(Vector3(0, c + 0.15 * k, -0.055), Vector3(0.085, 0, 0), Vector3(0, 0, 0.055), 7), Shape.ring(Vector3(0, c + 0.04, -0.082), Vector3(0.095, 0, 0), Vector3(0, 0, 0.04), 7), Shape.ring(Vector3(0, c - 0.075, -0.118), Vector3(0.07, 0, 0), Vector3(0, 0, 0.026), 7)], fur, func(p: Vector3) -> Array: return _mix("DEF-spine.003", "DEF-head", (p.y - 1.47) / 0.12))
	else: # a crest of fur
		for q in 4:
			var b0 := Vector3(0, c + [0.245, 0.27, 0.262, 0.21][q] * k, [0.05, 0.0, -0.05, -0.085][q] * k)
			if look.get("crown", "") == "" or (q > 1 and look.crown == "prince"):
				_s.spike(b0, b0 + Vector3(0, 0.05, -0.05), Vector3(0.036, 0, 0), Vector3(0, 0, 0.038), 4, look.fur2 if q % 2 else fur, w_head)


func _bear_head() -> void:
	var k := 1.32
	var rows := [
		[0.0, [[0, .05], [.03, .046], [.055, .03], [.07, 0], [.07, -.035], [.045, -.07], [0, -.08]]],
		[0.026, [[0, .185], [.022, .178], [.052, .085], [.078, .02], [.085, -.03], [.055, -.085], [0, -.095]]],
		[0.052, [[0, .205], [.027, .196], [.056, .088], [.088, .02], [.095, -.035], [.062, -.095], [0, -.108]]],
		[0.060, [[0, .200], [.024, .192], [.056, .088], [.089, .02], [.095, -.035], [.062, -.095], [0, -.108]]],
		[0.096, [[0, .212], [.024, .196], [.058, .092], [.094, .02], [.098, -.035], [.064, -.098], [0, -.112]]],
		[0.122, [[0, .165], [.022, .150], [.060, .092], [.094, .02], [.098, -.035], [.064, -.098], [0, -.114]]],
		[0.148, [[0, .112], [.028, .104], [.064, .086], [.092, .02], [.097, -.035], [.063, -.096], [0, -.113]]],
		[0.172, [[0, .112], [.034, .110], [.068, .084], [.090, .02], [.095, -.035], [.062, -.095], [0, -.112]]],
		[0.225, [[0, .085], [.034, .078], [.060, .052], [.080, 0], [.082, -.035], [.052, -.08], [0, -.092]]],
		[0.262, [[0, .025], [.02, .022], [.036, .008], [.044, -.015], [.044, -.035], [.03, -.055], [0, -.06]]],
	]
	var rings := []
	for r in rows:
		rings.append(_half(r[0], r[1], k))
	var paint := func(i: int, j: int) -> Color:
		var f := mini(j, 11 - j)
		if i == 2 and f <= 1:
			return DARK
		return look.skin if f <= 1 and i <= 4 else (look.fur2 if f == 2 or i >= 6 else look.fur)
	_s.loft(rings, paint, w_head)
	var c := 1.555
	_s.ball(Vector3(0, c + 0.094 * k, 0.215 * k), Vector3(0.026, 0.018, 0.016), DARK, w_head, Shape.PLAIN, 0, 0)
	for x in [1.0, -1.0]:
		_s.ball(Vector3(x * 0.044 * k, c + 0.142 * k, 0.110 * k), Vector3(0.017, 0.015, 0.012), Color("e8a23a"), w_head, Shape.PLAIN, 0, 0)
		_s.ball(Vector3(x * 0.044 * k, c + 0.142 * k, 0.120 * k), Vector3(0.007, 0.009, 0.007), DARK, w_head, Shape.PLAIN, 0, 0)
		# old, heavy white brows
		_s.spike(Vector3(x * 0.03, c + 0.165 * k, 0.115 * k), Vector3(x * 0.115, c + 0.158 * k, 0.09 * k), Vector3(0, 0.017, 0), Vector3(0, 0, 0.016), 4, Color("cfc4b2"), w_head)
		_s.ball(Vector3(x * 0.082 * k, c + 0.232 * k, -0.02), Vector3(0.034, 0.036, 0.018), look.fur, w_head, Shape.PLAIN, 0, 0)
		for q in 3:
			var b0 := Vector3(x * (0.085 - q * 0.012), c + (0.09 - q * 0.04) * k, 0.03)
			_s.spike(b0, b0 + Vector3(x * 0.04, -0.09, 0.01), Vector3(0, 0.03, 0), Vector3(0, 0, 0.045), 4, look.fur2 if q % 2 else Color("8d8176"), w_head)
	for q in 3: # the beard
		var b0 := Vector3((q - 1) * 0.03, c + 0.03, 0.12 * k)
		_s.spike(b0, b0 + Vector3((q - 1) * 0.02, -0.14 + absf(q - 1) * 0.04, 0.0), Vector3(0.03, 0, 0), Vector3(0, 0, 0.04), 4, Color("cfc4b2") if q == 1 else Color("a89c8c"), w_head)


# --- what they wear -------------------------------------------------------------

func _wear() -> void:
	var c := 1.555
	match look.get("crown", ""):
		"prince": # a band with five flame points and a red stone
			var k := 1.2
			var lo := []
			var hi := []
			for g in [0.0, 0.012]:
				lo.append(_half(0.188, [[0, .134 + g], [.042, .126 + g], [.080 + g, .084], [.102 + g, .015], [.104 + g, -.04], [.068, -.104 - g], [0, -.122 - g]], k))
				hi.append(_half(0.232, [[0, .126 + g], [.042, .118 + g], [.076 + g, .078], [.097 + g, .012], [.099 + g, -.04], [.065, -.1 - g], [0, -.117 - g]], k))
			_s.loft([lo[0], lo[1], hi[1], hi[0]], GOLD, w_head, Shape.GOLD, false, false)
			for j in 12:
				var f := mini(j, 12 - j)
				var h: float = [0.15, 0.098, 0.075, 0.05, 0.04, 0.035, 0.035][f]
				var a: Vector3 = hi[0][j].lerp(hi[0][(j + 11) % 12], 0.5)
				var b: Vector3 = hi[0][j].lerp(hi[0][(j + 1) % 12], 0.5)
				var m: Vector3 = hi[1][j]
				var tip: Vector3 = (a + b) * 0.5 * Vector3(1.02, 1, 1.02) + Vector3(0, h, 0)
				for o in [1.0, -1.0]:
					var od: Vector3 = Vector3(m.x, 0, m.z) * o
					_s.tri(a, m, tip, od, GOLD, w_head, Shape.GOLD)
					_s.tri(m, b, tip, od, GOLD, w_head, Shape.GOLD)
			_s.ball(Vector3(0, c + 0.222 * k, 0.142 * k + 0.012), Vector3(0.020, 0.028, 0.012), Color("d3202e"), w_head, Shape.PLAIN, 0, 0)
			for x in [1.0, -1.0]:
				_s.ball(Vector3(x * 0.063 * k, c + 0.212 * k, 0.110 * k + 0.014), Vector3(0.010, 0.013, 0.008), Color("138a72"), w_head, Shape.PLAIN, 0, 0)
		"band":
			var k := 1.2
			var lo := _half(0.196, [[0, .128], [.040, .122], [.076, .088], [.099, .015], [.102, -.04], [.066, -.102], [0, -.119]], k)
			var hi := _half(0.224, [[0, .120], [.040, .114], [.072, .080], [.094, .012], [.097, -.04], [.063, -.098], [0, -.115]], k)
			_s.loft([lo, hi], GOLD, w_head, Shape.GOLD, false, false)
			var z := 0.128 * k + 0.012
			for o in [1.0, -1.0]:
				_s.quad(Vector3(-0.03, c + 0.196 * k, z), Vector3(0.0, c + 0.186 * k, z + 0.012), Vector3(0, c + 0.32 * k, z - 0.03), Vector3(-0.034, c + 0.238 * k, z - 0.012), Vector3(-0.4 * o, 0, o), GOLD, w_head, Shape.GOLD)
				_s.quad(Vector3(0.03, c + 0.196 * k, z), Vector3(0.0, c + 0.186 * k, z + 0.012), Vector3(0, c + 0.32 * k, z - 0.03), Vector3(0.034, c + 0.238 * k, z - 0.012), Vector3(0.4 * o, 0, o), GOLD, w_head, Shape.GOLD)
			_s.ball(Vector3(0, c + 0.222 * k, z + 0.004), Vector3(0.013, 0.019, 0.01), Color("d3202e"), w_head, Shape.PLAIN, 0, 0)
		"wrap":
			var k := 1.2
			for q in 3:
				var y := 0.186 + q * 0.03
				var g := [0.012, 0.018, 0.006][q] as float
				_s.loft([_half(y, [[0, .112], [.036, .112], [.072, .082], [.092, .015], [.096, -.035], [.062, -.095], [0, -.11]], k), _half(y + 0.016, [[0, .118 + g], [.036, .116 + g], [.074 + g, .084], [.094 + g, .015], [.097 + g, -.035], [.063, -.096 - g], [0, -.112 - g]], k), _half(y + 0.034, [[0, .096], [.034, .09], [.066, .064], [.084, .008], [.088, -.035], [.056, -.088], [0, -.1]], k)], look.sash if q != 1 else look.sash.darkened(0.15), w_head)
		"jata": # matted hair wound up, tied with beads
			var y := c + 0.275
			_s.ball(Vector3(0, y + 0.035, -0.02), Vector3(0.058, 0.05, 0.058), Color("1f1712"), w_head, Shape.PLAIN, 0.12, 1)
			_s.ball(Vector3(0, y + 0.095, -0.025), Vector3(0.036, 0.038, 0.036), Color("241a14"), w_head, Shape.PLAIN, 0.12, 1)
			for q in 12:
				var a := TAU * q / 12.0
				_s.ball(Vector3(cos(a) * 0.045, y + 0.072, sin(a) * 0.045 - 0.022), Vector3.ONE * 0.010, BEAD.lightened(0.1), w_head, Shape.PLAIN, 0, 0)
	if look.get("horns", false):
		for x in [1.0, -1.0]:
			_s.tube([Vector3(x * 0.075, c + 0.25, 0.05), Vector3(x * 0.15, c + 0.31, 0.06), Vector3(x * 0.185, c + 0.40, 0.09), Vector3(x * 0.165, c + 0.49, 0.13)], [0.034, 0.028, 0.018, 0.003], 6, func(i: int, _j: int) -> Color: return Color("d9c9a4") if i > 0 else Color("7d6a4c"), w_head)
			_s.spike(Vector3(x * 0.042, c + 0.07, 0.172), Vector3(x * 0.056, c + 0.145, 0.195), Vector3(0.012, 0, 0), Vector3(0, 0, 0.012), 4, Color("f0e4c4"), w_head)
			_s.ball(Vector3(x * 0.050, c + 0.177, 0.139), Vector3(0.016, 0.011, 0.007), Color("ffb01f"), w_head, Shape.PLAIN, 0, 0)
	if look.get("beads", false) or look.get("armour", false):
		_beads(0.030 if look.get("armour", false) else 0.012)
	if look.get("bands", false) or look.get("armour", false):
		var k: float = lerpf(1.0, look.bulk, 0.85)
		for x in [1.0, -1.0]:
			for band in ([[0.60, 0.72, 0.058, 0.043]] if look.get("armour", false) else [[0.675, 0.715, 0.047, 0.043], [0.315, 0.35, 0.077, 0.077]]):
				var rr := []
				for q in [[0.0, 0.0], [0.0, 1.0], [0.5, 1.12], [1.0, 1.0], [1.0, 0.0]]:
					var rad := lerpf(band[2], band[3], q[0]) * k * (1.0 if q[1] > 0 else 0.8) * maxf(q[1], 1.0)
					rr.append(Shape.ring(Vector3(x * lerpf(band[0], band[1], q[0]), 1.443, -0.066), Vector3(0, rad, 0), Vector3(0, 0, rad), 8, 0.5))
				_s.loft(rr, GOLD, w_arm, Shape.GOLD, false, false)
			_s.loft([Shape.ring(Vector3(x * 0.092, 0.115, -0.024), Vector3(0.050, 0, 0), Vector3(0, 0, 0.052), 8), Shape.ring(Vector3(x * 0.092, 0.135, -0.024), Vector3(0.058, 0, 0), Vector3(0, 0, 0.060), 8), Shape.ring(Vector3(x * 0.092, 0.155, -0.024), Vector3(0.048, 0, 0), Vector3(0, 0, 0.050), 8)], GOLD, w_leg, Shape.GOLD)
	if look.get("armour", false):
		_armour()
	if look.get("quiver", false):
		var base := Vector3(0.06, 1.06, -0.19)
		var top := Vector3(-0.14, 1.52, -0.23)
		var d := (top - base).normalized()
		var u := d.cross(Vector3.BACK).normalized()
		var v := u.cross(d)
		_s.loft([Shape.ring(base, u * 0.045, v * 0.045, 7), Shape.ring(base + d * 0.03, u * 0.055, v * 0.055, 7), Shape.ring(top, u * 0.066, v * 0.066, 7)], Color("6d3218"), w_chest)
		_s.loft([Shape.ring(top - d * 0.05, u * 0.074, v * 0.074, 7), Shape.ring(top, u * 0.074, v * 0.074, 7)], GOLD, w_chest, Shape.GOLD)
		for q in 5:
			var a := TAU * q / 5.0
			var p := top + u * cos(a) * 0.035 + v * sin(a) * 0.035
			_s.tube([p, p + d * 0.13], [0.006, 0.006], 4, Color("d9b26a"), w_chest)
			_s.spike(p + d * 0.08, p + d * 0.2, u * 0.022, v * 0.022, 4, Color("d6402a") if q % 2 else Color("f3e6c8"), w_chest)


func _beads(grow: float) -> void:
	var rows := _trunk_rows(grow)
	for turn in 2:
		var n := 26
		for i in n:
			var a := TAU * i / n
			var front := maxf(cos(a), 0.0)
			var y := 1.50 - front * (0.12 + turn * 0.09)
			var r := 5
			while r < 8 and rows[r + 1][0].y < y:
				r += 1
			if y < rows[5][0].y:
				r = 4
			var t := clampf((y - rows[r][0].y) / (rows[r + 1][0].y - rows[r][0].y), 0, 1)
			var hw := lerpf(rows[r][3].x, rows[r + 1][3].x, t)
			hw = absf(hw)
			var spread := lerpf(0.095, 0.115, float(turn))
			var x := -sin(a) * minf(spread, hw)
			var zf := lerpf(rows[r][0].z, rows[r + 1][0].z, t) + 0.010
			var z := zf if cos(a) > 0 else lerpf(zf, -0.125, minf(1.0, -cos(a) * 1.6))
			_s.ball(Vector3(x, y, z), Vector3.ONE * (0.0135 if i != 0 else 0.022), BEAD if i % 2 else BEAD.darkened(0.25), w_chest, Shape.PLAIN, 0, 0)


## Angada's engraved gold: breastplate, lion shoulders.
func _armour() -> void:
	var rows := _trunk_rows(0.018).slice(3, 8)
	rows.push_front(_trunk(1.13, 0.160 * look.bulk, 0.112, 0.104, 0.8, 0.006, 0.03))
	var deep := Color("9a5a1c")
	var plate := func(i: int, j: int) -> Color:
		if i == 0:
			return RED.darkened(0.1)
		return deep if (j == 0 or j == 11) and i in [1, 2] else GOLD if j in [0, 1, 10, 11, 4, 5, 6, 7] else GOLD_DEEP
	_s.loft(rows, plate, w_torso, Shape.GOLD, false, false)
	# a sun on the breast
	var z := 0.196
	for q in 8:
		var a := TAU * q / 8.0
		var b := TAU * (q + 0.5) / 8.0
		var e := TAU * (q - 0.5) / 8.0
		var o := Vector3(0, 1.30, z)
		_s.tri(o + Vector3(cos(e) * 0.022, sin(e) * 0.022, 0), o + Vector3(cos(a) * 0.055, sin(a) * 0.055, -0.012), o + Vector3(cos(b) * 0.022, sin(b) * 0.022, 0), Vector3(0, 0, 1), GOLD.lightened(0.2), w_chest, Shape.GOLD)
	_s.ball(Vector3(0, 1.30, z), Vector3(0.021, 0.021, 0.014), Color("d3202e"), w_chest, Shape.PLAIN, 0, 0)
	for x in [1.0, -1.0]:
		var s := ".L" if x > 0 else ".R"
		var on := func(_p: Vector3) -> Array: return [[_b["DEF-shoulder" + s], 0.65], [_b["DEF-upper_arm" + s], 0.35]]
		var o := Vector3(x * 0.235, 1.475, -0.045)
		# two curved plates, then the lion looking out over the arm
		for q in 2:
			var cx: float = x * (0.27 + q * 0.055)
			var rr := []
			for e in [[-0.045, 0.118 - q * 0.014], [0.0, 0.132 - q * 0.016], [0.04, 0.122 - q * 0.016]]:
				var ring := PackedVector3Array()
				for i in 7:
					var a := PI * (i / 6.0) * 1.16 - PI * 0.08
					ring.append(Vector3(cx + x * e[0], 1.435 + sin(a) * e[1], -0.066 + cos(a) * e[1]))
				rr.append(ring)
			for i in 2:
				for j in 6:
					for side in [1.0, -1.0]:
						var m: Vector3 = (rr[i][j] + rr[i + 1][j + 1]) * 0.5 - Vector3(cx, 1.43, -0.066)
						_s.quad(rr[i][j], rr[i][j + 1], rr[i + 1][j + 1], rr[i + 1][j], m * side, GOLD_DEEP if q == 0 else GOLD, on, Shape.GOLD)
		for q in 9: # mane
			var a := PI * (q / 8.0) * 1.3 - PI * 0.15
			var d := Vector3(x * 0.25, sin(a), cos(a)).normalized()
			var b0 := o + Vector3(x * 0.005, 0.02, 0) + d * 0.05
			_s.spike(b0, b0 + d * 0.085 - Vector3(x * 0.02, 0, 0), d.cross(Vector3.RIGHT).normalized() * 0.026, Vector3(0.03, 0, 0), 4, GOLD_DEEP if q % 2 else GOLD, on, Shape.GOLD)
		_s.ball(o + Vector3(x * 0.03, 0.03, 0.0), Vector3(0.062, 0.066, 0.066), GOLD, on, Shape.GOLD, 0.0, 1)
		var f := o + Vector3(x * 0.088, 0.018, 0.0) # muzzle
		_s.loft([Shape.ring(f - Vector3(x * 0.03, 0, 0), Vector3(0, 0.036, 0), Vector3(0, 0, 0.042), 6), Shape.ring(f + Vector3(x * 0.018, -0.008, 0), Vector3(0, 0.024, 0), Vector3(0, 0, 0.030), 6)], GOLD.lightened(0.15), on, Shape.GOLD)
		_s.ball(f + Vector3(x * 0.022, 0.008, 0), Vector3(0.008, 0.009, 0.013), deep.darkened(0.4), on, Shape.PLAIN, 0, 0)
		for z2 in [1.0, -1.0]:
			_s.ball(f + Vector3(x * -0.004, 0.040, z2 * 0.027), Vector3(0.008, 0.008, 0.008), Color("d3202e"), on, Shape.PLAIN, 0, 0)
			_s.ball(o + Vector3(x * 0.028, 0.092, z2 * 0.046), Vector3(0.012, 0.022, 0.018), GOLD, on, Shape.GOLD, 0, 0)


# --- the tail --------------------------------------------------------------------

func _add_tail() -> void:
	var path: Array[Vector3] = []
	var n := 11
	var p := Vector3(0, 0.99, -0.10)
	for i in n + 1:
		path.append(p)
		var a := lerpf(-0.75, 0.0, minf(i / 4.0, 1.0)) # first down, then level
		p += Vector3(0, sin(a), -cos(a)) * 0.118
	var parent: int = _b["DEF-hips"]
	var g := skel.get_bone_global_rest(parent)
	for i in n:
		var id := skel.add_bone("tail.%02d" % i)
		skel.set_bone_parent(id, parent)
		var t := Transform3D(Basis(), path[i])
		skel.set_bone_rest(id, g.affine_inverse() * t)
		skel.reset_bone_pose(id)
		tail.append(id)
		parent = id
		g = t
	set_meta("tail_path", path)


func _tail_mesh() -> void:
	var path: Array = get_meta("tail_path")
	var radii := []
	for i in path.size():
		radii.append(lerpf(0.034, 0.020, i / 11.0))
	var w := func(p: Vector3) -> Array:
		var best := 0
		for i in tail.size():
			if p.z <= path[i].z + 0.02:
				best = i
		return [[tail[best], 0.7], [tail[maxi(best - 1, 0)], 0.3]]
	_s.tube(path, radii, 6, func(i: int, _j: int) -> Color: return look.fur if i % 2 else look.fur2, w)
	var tip: Vector3 = path[-1]
	var on := func(_p: Vector3) -> Array: return [[tail[-1], 1.0]]
	var rings := []
	for r in [[0.03, 0.020], [-0.03, 0.050], [-0.10, 0.070], [-0.18, 0.058]]:
		var ring := Shape.ring(tip + Vector3(0, 0, r[0]), Vector3(r[1], 0, 0), Vector3(0, r[1], 0), 8)
		for i in 8:
			ring[i].z += 0.03 if i % 2 else -0.015
		rings.append(ring)
	_s.loft(rings, func(i: int, j: int) -> Color: return look.fur2.darkened(0.25 if (i + j) % 2 else 0.1), on)
	for q in 4:
		var a := TAU * (q + 0.5) / 4.0
		var o := tip + Vector3(cos(a) * 0.022, sin(a) * 0.022, -0.17)
		_s.spike(o, tip + Vector3(cos(a) * 0.02, sin(a) * 0.02, -0.34 + 0.03 * (q % 2)), Vector3(0.036, 0, 0), Vector3(0, 0.036, 0), 4, look.fur2.darkened(0.2), on)


func _process(dt: float) -> void:
	_t += dt
	for u in _upright:
		u.global_basis = Basis(Vector3.UP, global_rotation.y) * u.get_meta("tilt", Basis(Vector3.RIGHT, 0.10))
	if tail.is_empty():
		return
	var turn := wrapf(global_rotation.y - _last_yaw, -PI, PI) / maxf(dt, 0.001)
	_last_yaw = global_rotation.y
	tail_swing = lerpf(tail_swing, clampf(-turn * 0.05, -0.3, 0.3), 1.0 - exp(-6.0 * dt))
	for i in tail.size():
		var f := i / float(tail.size())
		# an S: down from the hips, then curling up; a slow wave runs along it
		var up := lerpf(-0.12, 0.42, smoothstep(0.1, 0.9, f)) + tail_lift * 0.1
		var wave := sin(_t * 1.9 - i * 0.62)
		var side := wave * (0.05 + 0.10 * f) + tail_swing * (0.4 + f)
		skel.set_bone_pose_rotation(tail[i], skel.get_bone_rest(tail[i]).basis.get_rotation_quaternion() * Quaternion.from_euler(Vector3(up * 0.62 + 0.04 * sin(_t * 1.3 - i * 0.5), side, 0)))


## Puts something in a hand. grip: where the hand holds it.
func hold(thing: Node3D, hand := "R", at := Transform3D(), upright := false) -> void:
	var ba := BoneAttachment3D.new()
	ba.bone_name = "DEF-hand." + hand
	skel.add_child(ba)
	ba.add_child(thing)
	thing.transform = at
	if hand == "R":
		held = thing
	if upright:
		_upright.append(thing)
