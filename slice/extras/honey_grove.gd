extends "res://slice/extras/grove.gd"
## The king's honey grove (chapter 7): combs as large as shields hang in the crowns. He loosens one, carries it on his back
## from crown to crown and throws it down to his friends, while the keepers sweep below and hang back whatever they catch
## him with on the ground. A bear who has a comb sits down against a young tree to eat, and as long as he eats it leans.
## "at" must be [0, 0]: everything here is placed on the land itself.
##   crowns: {name: {"at": [x, z] of the place where he SITS (not of the trunk), "tall", "kind", "combs": how many hang there,
##           "store": true: they never run out, and are for the bears, "leans": [x, z] the way a young tree leans, "only": name: nobody
##           gets in but from that young crown while it leans (or, without "leans", from any crown but not from the ground)}}
##   parts:  [{"step": id of the "solve" step, "flag": the flag that ends it, "need": combs, "from": [crowns], "mat": [x, z],
##           "eaters": [[who, x, z], ...], "says": [who, words] when it is done, "helps": 3 | 2 | 1 (how much the screen explains)}]
##   bears:  [{"tree": the young crown he leans on, "at": [x, z] where he waits, "secs": how long one comb lasts}]
##   keepers: [{"who", "way": [[x, z], ...], "when": [facts], "until": [facts]}]
##   fences: [{"from": [x, z], "to": [x, z], "down": facts from which on it lies on the ground}]; a scene lays them down with "breaks" in a shot
##   clear: [[x, z, r], ...]  open ground for the scenes: no tree of the land's own
##   pool: [x, z, r]  spilt honey, "pool_when": facts

const FAR := 15.0 ## so far he throws a comb
const LOOSE := 1.1 ## seconds to loosen one
const HEARS := 5.0 ## a keeper so near the trunk hears it
const SEES := 8.0
const LEAN := 0.50 ## radians
const RUNS := 4.7

var crowns := {} ## name -> {t (grove.gd), combs, left, perch, top, stem, lean, way, only}
var bears: Array[Dictionary] = []
var keepers: Array[Dictionary] = []
var got := {} ## step -> combs thrown down
var over := {} ## step -> true
var carried := "" ## the crown his comb comes from
var _load: Node3D
var _hold := 0.0
var _flying: Array[Dictionary] = []
var _mats := {}
var _eaters := {}
var _fences: Array[Dictionary] = []
var _pool: Node3D
var _told := {}
var _warned := 0.0
var _long := 0.0 ## seconds he has been at this part
var _at_part := ""


func first() -> Dictionary:
	return super.first().merged({"crowns": {}, "parts": [], "bears": [], "keepers": [], "fences": [], "pool": [], "pool_when": [], "clear": []}, true)


func _near_crown(x: float, z: float, r: float) -> bool:
	return d.crowns.values().any(func(c: Dictionary) -> bool: return Vector2(c.at[0] - x, c.at[1] - z).length() < r)


func keeps_clear(x: float, z: float) -> bool:
	return not d.pool.is_empty() and Vector2(d.pool[0] - x, d.pool[1] - z).length() < 5.0 or _near_crown(x, z, 5.0) or d.parts.any(func(p: Dictionary) -> bool: return Vector2(p.mat[0] - x, p.mat[1] - z).length() < 5.5) \
		or d.bears.any(func(b: Dictionary) -> bool: return Vector2(b.at[0] - x, b.at[1] - z).length() < 4.0)


func no_trees(x: float, z: float) -> bool:
	return d.clear.any(func(q: Array) -> bool: return Vector2(q[0] - x, q[1] - z).length() < q[2]) or _near_crown(x, z, 13.0)


# ------------------------------------------------------------------ what stands there
func begin() -> void:
	for n: String in d.crowns:
		_crown(n, d.crowns[n])
	for p: Dictionary in d.parts:
		got[p.step] = 0
		_mat(p)
	for b: Dictionary in d.bears:
		var v := _body("bear", "jambavan", Color("c8a080"))
		v.position = lv.ground(b.at)
		bears.append({"v": v, "d": b, "left": 0.0, "home": v.position, "near": 0.0, "comb": null, "low": false})
	for k: Dictionary in d.keepers:
		var v := _body(k.who, "runner", Color("d8c8b0"))
		v.position = lv.ground(k.way[0])
		_broom(v)
		keepers.append({"v": v, "d": k, "i": 1, "mode": "walk", "t": 0.0, "calm": 0.0})
	for f: Dictionary in d.fences:
		_fence(f)
	if not d.pool.is_empty():
		_pool = _honey(float(d.pool[2]))
		add_child(_pool)
		_pool.visible = false
	_load = comb(0.85)
	_load.top_level = true
	_load.visible = false
	add_child(_load)


func _body(who: String, look: String, tint: Color) -> SliceVanara:
	var v := SliceVanara.new()
	v.set_meta("who", who)
	add_child(v)
	v.setup(look, tint)
	return v


## "at" is where he sits: the trunk stands wherever this kind of tree wants it.
func _crown(n: String, c: Dictionary) -> void:
	var kind: String = c.get("kind", "k_mango")
	lv._mm_load(kind)
	var e: Dictionary = lv._mm[kind][0]
	var wood := SliceLevel._wood(kind)
	var turn := float(c.get("turn", fposmod(c.at[0] * 37.0 + c.at[1] * 91.0, 360.0)))
	var b := Basis(Vector3.UP, deg_to_rad(turn)).scaled(Vector3.ONE * float(c.tall) / float(e.h))
	var foot: Vector3 = (e.off as Transform3D) * Vector3(wood[0][0], 0, wood[0][2])
	var crown: Dictionary = lv._crown_of(kind, e)
	var off: Vector3 = b * ((e.off as Transform3D) * (crown.top as Vector3) - foot)
	_stand([kind, c.at[0] - off.x, c.at[1] - off.z, c.tall, turn])
	var t: Dictionary = trees[-1]
	var p: SliceWorld.Perch = t.perch
	var way := Vector3(c.leans[0], 0, c.leans[1]).normalized() if c.has("leans") else Vector3.ZERO
	if c.has("leans") or c.has("only"): # its boughs are too thin to pull himself up on
		for l in p.limbs:
			if l != p.limbs[0] and l != p.limb:
				lv.world.drop_limb(l)
		p.closed = true
	var hung: Array[Node3D] = []
	for i in int(c.get("combs", 0)):
		var a: float = -0.75 * PI + float([0.0, 0.9, -0.9, 1.8, -1.8][i % 5]) # towards the picture first
		var m := comb(1.5 if c.has("only") and not c.has("leans") else 1.0)
		var r := minf(float(p.wide) * 0.62, 2.1)
		m.position = p.top + Vector3(sin(a) * r, -0.55, cos(a) * r)
		m.rotation.y = a
		add_child(m)
		_bough(p.top + Vector3(0, -0.75, 0), m.position + Vector3(0, 0.05, 0))
		hung.append(m)
	crowns[n] = {"t": t, "perch": p, "top": p.top, "stem": t.at, "hung": hung, "left": hung.size(), "lean": 0.0, "way": way, "d": c}


func _bough(a: Vector3, b: Vector3) -> void:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.06
	c.bottom_radius = 0.11
	c.height = a.distance_to(b)
	c.radial_segments = 6
	m.mesh = c
	m.material_override = SliceArsenal._mat(Color(0.22, 0.145, 0.09), 0.95)
	m.position = (a + b) * 0.5
	m.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	add_child(m)


static var _wax: StandardMaterial3D
static var _drop: StandardMaterial3D

## A comb as large as a shield: broad leaves of wax side by side, drawn down to a drop, honey running off its edge. It hangs from its top.
static func comb(size := 1.0) -> Node3D:
	if _wax == null:
		_wax = StandardMaterial3D.new()
		_wax.albedo_color = Color(0.80, 0.46, 0.08)
		_wax.roughness = 0.45
		_wax.emission_enabled = true
		_wax.emission = Color(1.0, 0.55, 0.08)
		_wax.emission_energy_multiplier = 0.28
		_drop = StandardMaterial3D.new()
		_drop.albedo_color = Color(0.86, 0.46, 0.06)
		_drop.roughness = 0.12
		_drop.emission_enabled = true
		_drop.emission = Color(1.0, 0.6, 0.1)
		_drop.emission_energy_multiplier = 0.12
	var n := Node3D.new()
	for i in 5:
		var b := SphereMesh.new()
		b.radial_segments = 9
		b.rings = 5
		b.radius = 0.5
		b.height = 1.0
		var m := MeshInstance3D.new()
		m.mesh = b
		m.material_override = _wax
		var k := 1.0 - 0.22 * absf(i - 2.0)
		m.scale = Vector3(0.95 * k, 1.15 * k, 0.17)
		m.position = Vector3(0, -0.55 * k, (i - 2.0) * 0.13)
		n.add_child(m)
	for i in 4:
		var s := SphereMesh.new()
		s.radial_segments = 7
		s.rings = 4
		s.radius = 0.07
		s.height = 0.34
		var m := MeshInstance3D.new()
		m.mesh = s
		m.material_override = _drop
		m.position = Vector3([-0.2, 0.05, 0.22, -0.05][i], [-1.0, -1.18, -0.98, -1.1][i], [0.1, 0.0, -0.1, 0.2][i])
		n.add_child(m)
	n.scale = Vector3.ONE * size
	return n


func _honey(r: float) -> Node3D: # every spot of it lies on the ground under it
	var n := Node3D.new()
	for i in 13:
		var c := CylinderMesh.new()
		c.top_radius = r * [0.42, 0.3, 0.26, 0.34, 0.24, 0.3, 0.2][i % 7]
		c.bottom_radius = c.top_radius * 1.05
		c.height = 0.05
		c.radial_segments = 16
		var m := MeshInstance3D.new()
		m.mesh = c
		m.material_override = _drop
		var out := 0.0 if i == 0 else r * (0.36 if i < 6 else 0.72)
		var x: float = d.pool[0] + sin(i * 1.13) * out
		var z: float = d.pool[1] + cos(i * 1.13) * out
		m.position = Vector3(x, lv.height_at(x, z) + 0.015 + i * 0.002, z)
		n.add_child(m)
	return n


## Woven grass on the ground, where his friends wait for honey.
func _mat(p: Dictionary) -> void:
	var n := Node3D.new()
	n.position = lv.ground(p.mat) + Vector3(0, 0.03, 0)
	add_child(n)
	for i in 4:
		var c := CylinderMesh.new()
		c.top_radius = 1.7 - i * 0.4
		c.bottom_radius = c.top_radius
		c.height = 0.03
		c.radial_segments = 20
		var m := MeshInstance3D.new()
		m.mesh = c
		m.material_override = SliceArsenal._mat([Color(0.62, 0.50, 0.26), Color(0.55, 0.22, 0.12)][i % 2], 0.95)
		m.position.y = i * 0.008
		n.add_child(m)
	_mats[p.step] = n
	_eaters[p.step] = []
	for q: Array in p.get("eaters", []):
		var who: Dictionary = SliceStory.read("people")[q[0]]
		var v := _body(q[0], who.look, Color(who.get("tint", "ffffff")))
		v.position = lv.ground([q[1], q[2]])
		v.rotation.y = atan2(p.mat[0] - q[1], p.mat[1] - q[2])
		_eaters[p.step].append(v)


func _broom(v: SliceVanara) -> void:
	var n := Node3D.new()
	var s := CylinderMesh.new()
	s.top_radius = 0.02
	s.bottom_radius = 0.022
	s.height = 1.3
	var m := MeshInstance3D.new()
	m.mesh = s
	m.material_override = SliceArsenal._mat(Color(0.42, 0.29, 0.16), 0.9)
	m.position.y = 0.15
	n.add_child(m)
	var h := CylinderMesh.new()
	h.top_radius = 0.05
	h.bottom_radius = 0.19
	h.height = 0.5
	h.radial_segments = 8
	var w := MeshInstance3D.new()
	w.mesh = h
	w.material_override = SliceArsenal._mat(Color(0.70, 0.56, 0.28), 0.95)
	w.position.y = -0.72
	n.add_child(w)
	n.top_level = true
	v.add_child(n)
	v.set_meta("broom", n)


func _fence(f: Dictionary) -> void:
	var a := Vector2(f.from[0], f.from[1])
	var b := Vector2(f.to[0], f.to[1])
	var count := maxi(1, roundi(a.distance_to(b) / 2.4))
	var wood := SliceArsenal._mat(Color(0.36, 0.25, 0.15), 0.95)
	var one := {"d": f, "panels": [], "boxes": [], "fell": -1.0}
	var yaw := atan2((b - a).x, (b - a).y) - PI * 0.5
	for i in count:
		var c := a.lerp(b, (i + 0.5) / count)
		var n := Node3D.new()
		n.position = lv.ground([c.x, c.y])
		n.rotation.y = yaw
		add_child(n)
		var wide := a.distance_to(b) / count
		for q: Array in [[Vector3(-wide * 0.5, 0.55, 0), Vector3(0.13, 1.35, 0.13)], [Vector3(0, 0.38, 0.05), Vector3(wide + 0.1, 0.10, 0.07)], [Vector3(0, 0.72, 0.05), Vector3(wide + 0.1, 0.09, 0.07)], [Vector3(0, 1.04, 0.05), Vector3(wide + 0.1, 0.09, 0.07)]]:
			var x := BoxMesh.new()
			x.size = q[1]
			var m := MeshInstance3D.new()
			m.mesh = x
			m.material_override = wood
			m.position = q[0]
			m.rotation.z = 0.02 * sin(i * 3.7 + q[0].y * 9.0)
			n.add_child(m)
		one.panels.append(n)
		one.boxes.append(lv.world.add_box(c, Vector2(wide * 0.5, 0.12), yaw, n.position.y - 0.4, n.position.y + 1.1))
	_fences.append(one)


## They go through it as if it were not there.
func _lay(f: Dictionary, quiet := false) -> void:
	if f.fell >= 0.0:
		return
	f.fell = 1.0 if quiet else 0.0
	for b: SliceWorld.Box in f.boxes:
		b.y1 = b.y0 - 5.0
	if not quiet:
		lv.audio.play_at("slam", f.panels[f.panels.size() / 2].position, 0.0, 1.3)


func _process(dt: float) -> void:
	if lv == null:
		return
	var s: SliceScene = lv.played if is_instance_valid(lv.played) and lv.played.on else null
	for i in _fences.size():
		var f := _fences[i]
		if s and s._i >= 0 and s._i < s.d.shots.size() and int(s.d.shots[s._i].get("breaks", -1)) == i:
			_lay(f)
		if f.fell >= 0.0 and f.fell <= 1.0:
			f.fell = minf(1.01, f.fell + dt * 2.2)
			for n: Node3D in f.panels:
				if not n.has_meta("yaw"):
					n.set_meta("yaw", n.rotation.y)
				n.basis = Basis(Vector3.UP, float(n.get_meta("yaw"))) * Basis(Vector3.RIGHT, (PI * 0.5 - 0.07) * minf(f.fell, 1.0) * minf(f.fell, 1.0))
	if _pool:
		_pool.visible = lv.story.holds(d.pool_when)
	for v: SliceVanara in _people(): # a scene brings everybody itself
		v.visible = s == null


func _people() -> Array:
	var out := bears.map(func(b): return b.v) + keepers.map(func(k): return k.v)
	for p in _eaters:
		out.append_array(_eaters[p])
	return out


# ------------------------------------------------------------------ the play
func part() -> Dictionary:
	for p: Dictionary in d.parts:
		var m := task(p.step)
		if m and not m.done and not m.waits():
			return p
	return {}


func task(step: String) -> SliceTask:
	for m in lv.missions:
		if m.id == step:
			return m
	return null


func here() -> String:
	var p := lv.hero.mover.perch
	for n: String in crowns:
		if p and crowns[n].perch == p:
			return n
	return ""


func tick(dt: float) -> void:
	for f in _fences:
		if f.fell < 0.0 and not f.d.get("down", []).is_empty() and lv.story.holds(f.d.down):
			_lay(f, true)
	for b in bears:
		_bear(b, dt)
	_lean(dt)
	for k in keepers:
		_keeper(k, dt)
	_fly(dt)
	_eat(dt)
	_warned = maxf(0.0, _warned - dt)
	var p := part()
	if carried != "":
		_on_his_back()
		if p.is_empty():
			_drop_it()
	if p.is_empty():
		return
	_long = _long + dt if _at_part == str(p.step) else 0.0
	_at_part = p.step
	_goal_words(p)
	if not lv.hero.input_enabled or lv.hero.dead:
		_hold = 0.0
		return
	_hands(p, dt)


func _on_his_back() -> void:
	var h := lv.hero
	var back := h.skel.find_bone("DEF-spine.003")
	var at: Vector3 = h.skel.global_transform * h.skel.get_bone_global_pose(back).origin if back >= 0 else h.position + Vector3(0, 1.2, 0)
	var f := Vector3(sin(h.facing), 0, cos(h.facing))
	_load.global_transform = Transform3D(Basis(Vector3.UP, h.facing).scaled(Vector3.ONE * 0.85), at - f * 0.36 + Vector3(0, 0.45, 0))
	_load.visible = lv.played == null or not is_instance_valid(lv.played) or not lv.played.on


func _drop_it() -> void:
	if carried != "":
		_hang(carried)
	carried = ""
	_load.visible = false


## A comb is in its place again.
func _hang(n: String) -> void:
	var c: Dictionary = crowns[n]
	if c.left < c.hung.size():
		c.hung[c.left].visible = true
		c.left += 1


func _goal_words(p: Dictionary) -> void:
	var m := task(p.step)
	if not m.has_meta("goal"):
		m.set_meta("goal", m.d.goal)
	var s: String = m.get_meta("goal")
	if int(p.need) > 1:
		s += "    %d / %d" % [got[p.step], int(p.need)]
	for b in bears:
		if b.left > 0.0 and b.d.tree in p.from:
			s += "    The %sbear eats: %d" % ["" if bears.filter(func(q): return q.d.tree in p.from).size() < 2 else ["first ", "second "][bears.filter(func(q): return q.d.tree in p.from).find(b)], ceili(b.left)]
	m.d.goal = s


## What a comb from this crown is for: "mat" or "bear".
func _meant(n: String) -> String:
	return "bear" if crowns[n].d.get("store", false) else "mat"


## Who could catch it from here: {"at", "bear"}, or {}.
func catcher(p: Dictionary) -> Dictionary:
	var h := lv.hero.position
	if carried == "":
		return {}
	if _meant(carried) == "mat":
		var at: Vector3 = _mats[p.step].position
		return {"at": at, "name": "your friends"} if Vector2(at.x - h.x, at.z - h.z).length() < FAR else {}
	var best := {}
	var least := FAR
	for b in bears:
		var far := Vector2(b.v.position.x - h.x, b.v.position.z - h.z).length()
		if b.d.tree in p.from and b.left < 12.0 and far < least and not _flying.any(func(q): return q.to.get("bear") == b):
			least = far
			best = {"at": b.v.position, "bear": b, "name": "the bear"}
	return best


func _hands(p: Dictionary, dt: float) -> void:
	var h := lv.hero
	var n := here()
	if carried != "" and _meant(carried) == "bear" and n == p.from[-1]: # in the great tree his hands must be free for the great comb
		_drop_it()
	var lists := _steps(p)
	if carried != "":
		_hold = 0.0
		var to := catcher(p)
		if to.is_empty():
			lv.guide.steps(lists[0], lists[1])
			return
		lv.guide.steps(lists[0], lists[1])
		lv.guide.press("s_interact", "Throw the comb to %s" % to.name)
		if Input.is_action_just_pressed("s_interact"):
			_throw(to)
		return
	lv.guide.steps(lists[0], lists[1])
	if n == "" or not n in p.from or crowns[n].left <= 0:
		_hold = 0.0
		if n != "" and _lost(p):
			lv.guide.press("s_dodge", "Let yourself down")
		return
	var near := _listener(crowns[n].stem)
	if not near.is_empty():
		_hold = 0.0
		lv.tip = "A keeper is under the tree. Wait until he has gone past"
		if Input.is_action_just_pressed("s_interact"):
			near.mode = "looks"
			near.t = 2.6
			near.v.play_clip("Talk_Loud", 0.2)
			lv.hud.toast("He has heard you. Sit still until he goes on", true)
		return
	lv.guide.hold("s_interact", "Loosen the comb", _hold / LOOSE)
	if Input.is_action_pressed("s_interact"):
		_hold += dt
		if fmod(_hold, 0.35) < dt:
			lv.rustle(h.position, 1.0)
		if _hold >= LOOSE:
			_hold = 0.0
			carried = n
			crowns[n].left -= 1
			crowns[n].hung[crowns[n].left].visible = false
			lv.audio.play_at("click", h.position, 0.0, 0.7)
	else:
		_hold = 0.0


func _listener(stem: Vector3) -> Dictionary:
	for k in keepers:
		if awake(k) and Vector2(k.v.position.x - stem.x, k.v.position.z - stem.z).length() < HEARS:
			return k
	return {}


## The list under the goal: all of it the first time, less the second, one line the third.
func _steps(p: Dictionary) -> Array:
	var has := carried != ""
	var up := here() != ""
	match int(p.get("helps", 1)):
		3:
			return [["Leap up into a tree with a comb", "Sit still and loosen the comb", "Throw it down to your friends"], 2 if has else 1 if up and crowns[here()].left > 0 else 0]
		2:
			return [["The keepers walk their rounds below", "Carry the comb from crown to crown", "On the ground they take it from you"], 1 if has else 0]
		4:
			var young: Dictionary = crowns[_young(p)[0]]
			var great := has and _meant(carried) == "mat"
			return [["Take a comb from the store tree", "Throw it to the bear", "Leap on while the tree leans", "Bring the great comb down"],
				3 if great or here() == p.from[-1] else 2 if young.lean > 0.5 else 1 if has else 0]
	if _long < 70.0:
		return [["Two bears, two young trees", "Each tree leans only while its bear eats"], 1 if bears.any(func(b): return b.left > 0.0) else 0]
	var young := _young(p) # he has tried for a while: now all of it
	var second: bool = crowns[young[1]].lean > 0.5
	return [["Feed the first bear from the store tree", "Take a second comb and leap on with it", "Feed the second bear from his own tree", "Leap to the great tree while he eats"],
		3 if second or here() == p.from[-1] else 2 if here() == young[1] else 1 if crowns[young[0]].lean > 0.5 else 0]


func _young(p: Dictionary) -> Array:
	return p.from.filter(func(n): return crowns[n].d.has("leans"))


func _throw(to: Dictionary) -> void:
	var c := comb(crowns[carried].d.get("size", 0.85))
	add_child(c)
	c.global_position = _load.global_position
	_flying.append({"n": c, "from": c.position, "to": to, "t": 0.0, "of": carried})
	carried = ""
	_load.visible = false
	var h := lv.hero
	h.facing = atan2(to.at.x - h.position.x, to.at.z - h.position.z)
	if h.mover.perch == null:
		h.play_action("Throw" if h.anim.has_animation("Throw") else "PickUp_Table", 1.3)
	lv.audio.play_at("whoosh", h.position, -4.0, 0.9)


func _fly(dt: float) -> void:
	for q in _flying.duplicate():
		q.t += dt / 0.8
		var k := minf(q.t, 1.0)
		var end: Vector3 = q.to.at + Vector3(0, 1.3 if q.to.has("bear") else 0.5, 0)
		q.n.position = (q.from as Vector3).lerp(end, k) + Vector3(0, sin(k * PI) * 2.2, 0)
		q.n.rotation.x = k * TAU
		if k < 1.0:
			continue
		_flying.erase(q)
		q.n.queue_free()
		if q.to.has("bear"):
			var b: Dictionary = q.to.bear
			b.left = float(b.d.secs)
			b.low = false
			_hang(q.of)
			lv.audio.play_at("growl0", b.v.position, -8.0, 1.5)
			if b.comb == null:
				b.comb = comb(0.7)
				b.comb.top_level = true
				add_child(b.comb)
		else:
			_caught(q.of)


func _caught(n: String) -> void:
	for p: Dictionary in d.parts:
		if n in p.from and not over.get(p.step, false):
			got[p.step] += 1
			var c := comb(0.7)
			_mats[p.step].add_child(c)
			var i: int = got[p.step]
			c.position = Vector3(sin(i * 2.2) * 0.7, 0.42, cos(i * 2.2) * 0.7)
			c.rotation = Vector3(PI * 0.5, i * 1.3, 0)
			lv.audio.tone("bell", -10.0, 1.0 + 0.12 * i)
			SliceFx.burst(lv, _mats[p.step].position + Vector3(0, 0.6, 0), "sparks", Vector3.UP, 0.4)
			if got[p.step] >= int(p.need):
				over[p.step] = true
				var said: Array = p.get("says", [])
				if not said.is_empty():
					lv.hud.say(SliceStory.read("people")[said[0]].name, said[1], 4.0)
				preload("res://slice/extras/flag.gd").raise(lv, p.flag)
			lv.progress.want()
			return


func _eat(_dt: float) -> void:
	for step: String in _eaters:
		for i in _eaters[step].size():
			var v: SliceVanara = _eaters[step][i]
			if got[step] > i or over.get(step, false):
				v.play_clip("Dance" if i % 2 == 0 and v.anim.has_animation(v.anim_names.get("Dance", "Dance")) else "Sit_Eat" if v.anim.has_animation(v.anim_names.get("Sit_Eat", "Sit_Eat")) else "Cheer", 0.3)
			else:
				v.play_clip("Idle", 0.3)
				v.eyes.at = lv.hero.position + Vector3(0, 1.2, 0)


# ------------------------------------------------------------------ bears and young trees
func _bear(b: Dictionary, dt: float) -> void:
	var v: SliceVanara = b.v
	var c: Dictionary = crowns[b.d.tree]
	var seat: Vector3 = c.stem - c.way * (0.75 + float(c.t.r)) # he pushes it the way it leans
	seat.y = lv.height_at(seat.x, seat.z)
	b.left = maxf(0.0, b.left - dt)
	var eats: bool = b.left > 0.0
	b.near = move_toward(b.near, 1.0 if eats else 0.0, dt / 1.1)
	var to: Vector3 = seat if eats else b.home
	var step := (to - v.position) * Vector3(1, 0, 1)
	if step.length() > 0.12:
		v.position += step.normalized() * minf(step.length(), 3.6 * dt)
		v.position.y = lv.height_at(v.position.x, v.position.z)
		v.rotation.y = lerp_angle(v.rotation.y, atan2(step.x, step.z), minf(1.0, dt * 9.0))
		v.play_clip("Walk", 0.2, 1.8)
	elif eats:
		v.rotation.y = lerp_angle(v.rotation.y, atan2(-c.way.x, -c.way.z), minf(1.0, dt * 9.0))
		v.play_clip("Sit", 0.35)
	else:
		var h := (lv.hero.position - v.position) * Vector3(1, 0, 1)
		v.rotation.y = lerp_angle(v.rotation.y, atan2(h.x, h.z), minf(1.0, dt * 3.0))
		v.play_clip("Idle", 0.3)
		v.eyes.at = lv.hero.position + Vector3(0, 1.4, 0)
	v.tick_common(dt)
	if b.comb:
		b.comb.visible = eats and v.visible
		var f := Vector3(sin(v.rotation.y), 0, cos(v.rotation.y))
		b.comb.global_transform = Transform3D(Basis(Vector3.UP, v.rotation.y).scaled(Vector3.ONE * lerpf(0.25, 0.7, b.left / float(b.d.secs))), v.position + f * 0.55 + Vector3(0, 1.25, 0))
	if eats and b.left < 7.0 and not b.low:
		b.low = true
		lv.hud.toast("The bear has nearly finished. The tree will stand up again", true)


func _lean(dt: float) -> void:
	var n := here()
	for name_: String in crowns:
		var c: Dictionary = crowns[name_]
		if c.d.has("leans"):
			var b: Dictionary = bears.filter(func(q): return q.d.tree == name_)[0]
			var sits: bool = b.left > 0.0 and Vector2(b.v.position.x - c.stem.x, b.v.position.z - c.stem.z).length() < 1.5 + float(c.t.r)
			var was: float = c.lean
			c.lean = move_toward(c.lean, 1.0 if sits else 0.0, dt / 1.3)
			if was != c.lean:
				var tip := Basis(Vector3.UP.cross(c.way).normalized(), LEAN * smoothstep(0.0, 1.0, c.lean))
				c.t.node.basis = tip
				_seat(c.perch, c.t.node.position + tip * (c.top - c.t.node.position))
				if int(was * 5.0) != int(c.lean * 5.0):
					lv.rustle(c.perch.top, 2.0)
		if c.d.has("only") or c.d.has("leans"): # from the ground nobody gets up here
			c.perch.closed = not _open(name_, n)


## May he leap into this crown from where he sits?
func _open(name_: String, from: String) -> bool:
	if from == "":
		return lv.hero.mover.bound_for == crowns[name_].perch and lv.hero.mover.state == "vault"
	if from == name_:
		return true
	var only: String = crowns[name_].d.get("only", "")
	return only == "" or from != only or crowns[only].lean > 0.75


## A seat that moves must be found where it is now.
func _seat(p: SliceWorld.Perch, top: Vector3) -> void:
	var cell := func(v: Vector3) -> Vector2i: return Vector2i(floori(v.x / SliceWorld.PERCH_CELL), floori(v.z / SliceWorld.PERCH_CELL))
	var a: Vector2i = cell.call(p.top)
	var b: Vector2i = cell.call(top)
	p.top = top
	if a != b:
		(lv.world._perches[a] as Array).erase(p)
		if not lv.world._perches.has(b):
			lv.world._perches[b] = []
		lv.world._perches[b].append(p)


# ------------------------------------------------------------------ the keepers
func awake(k: Dictionary) -> bool:
	return lv.story.holds(k.d.get("when", [])) and (k.d.get("until", []).is_empty() or not lv.story.holds(k.d.until))


func _keeper(k: Dictionary, dt: float) -> void:
	var v: SliceVanara = k.v
	var h := lv.hero
	var by := (h.position - v.position) * Vector3(1, 0, 1)
	k.calm = maxf(0.0, k.calm - dt)
	k.t = maxf(0.0, k.t - dt)
	var low: bool = h.mover.perch == null and h.mover.state != "vault" and h.position.y < v.position.y + 1.6
	var broom: Node3D = v.get_meta("broom")
	if not awake(k):
		v.play_clip("Idle", 0.3)
	elif k.mode in ["looks", "scolds"]:
		v.rotation.y = lerp_angle(v.rotation.y, atan2(by.x, by.z), minf(1.0, dt * 8.0))
		v.eyes.at = h.position + Vector3(0, 1.4, 0)
		if k.t <= 0.0:
			k.mode = "walk"
	elif k.mode == "runs":
		if not low or by.length() > SEES * 1.7 or k.t <= 0.0:
			k.mode = "looks"
			k.t = 1.6
			k.calm = 3.0
			v.play_clip("Talk_1", 0.2)
		elif by.length() < 1.5:
			_catches(k)
		else:
			_walk_to(v, h.position, RUNS, dt)
	elif low and k.calm <= 0.0 and by.length() < SEES and not part().is_empty():
		k.mode = "runs"
		k.t = 7.0
		if carried != "" and _warned <= 0.0:
			_warned = 6.0
			lv.hud.toast("A keeper has seen you. Up into a tree!", true)
	else:
		var way: Array = k.d.way
		var to := lv.ground(way[k.i % way.size()])
		if Vector2(to.x - v.position.x, to.z - v.position.z).length() < 0.4:
			k.i += 1
		else:
			_walk_to(v, to, float(k.d.get("pace", 1.5)), dt)
	v.tick_common(dt)
	var hand := v.skel.find_bone("DEF-hand.R")
	var at: Vector3 = v.skel.global_transform * v.skel.get_bone_global_pose(hand).origin
	broom.global_position = at
	broom.global_rotation = Vector3(0.35, v.rotation.y, 0.12)
	broom.visible = v.visible


func _walk_to(v: SliceVanara, to: Vector3, pace: float, dt: float) -> void:
	var way := (to - v.position) * Vector3(1, 0, 1)
	var p := lv.world.collide(v.position + way.normalized() * minf(pace * dt, way.length()), 0.4).p as Vector3
	v.position = Vector3(p.x, lv.height_at(p.x, p.z), p.z)
	v.rotation.y = lerp_angle(v.rotation.y, atan2(way.x, way.z), minf(1.0, dt * 7.0))
	if pace > 2.5:
		v.play_clip("Jog_Fwd", 0.2, pace / v.stride)
	else:
		v.play_clip("Walk", 0.25, pace / 1.3)


func _catches(k: Dictionary) -> void:
	k.mode = "scolds"
	k.t = 2.4
	k.calm = 7.0
	k.v.play_clip("Talk_Loud" if k.v.anim.has_animation(k.v.anim_names.get("Talk_Loud", "Talk_Loud")) else "Talk_1", 0.15)
	if carried == "":
		return
	_drop_it()
	lv.audio.tone("hurt", -14.0, 0.9)
	lv.hud.toast("The keeper takes the comb and hangs it back in its tree", true)


# ------------------------------------------------------------------ the way there
## The next crown on the way from where he is to one of these, or "": there is none just now.
func next_crown(to: Array, down := false) -> String:
	var from := "" if down else here()
	if from in to:
		return from
	var seen := {}
	var row := []
	if from != "":
		row = [[from, ""]]
	else: # from the ground: whichever crown he can leap into and get on from
		var near := crowns.keys().filter(func(n): return not (crowns[n].d.has("only") or crowns[n].d.has("leans")))
		near.sort_custom(func(a, b): return lv.hero.position.distance_squared_to(crowns[a].stem) < lv.hero.position.distance_squared_to(crowns[b].stem))
		row = near.map(func(n): return [n, n])
		for n in near:
			if n in to:
				return n
	for q in row:
		seen[q[0]] = true
	while not row.is_empty():
		var q: Array = row.pop_front()
		for n: String in crowns:
			if seen.has(n) or not reaches(q[0], n):
				continue
			var head: String = n if q[1] == "" else q[1]
			if n in to:
				return head
			seen[n] = true
			row.append([n, head])
	return ""


func reaches(a: String, b: String) -> bool:
	var p: Vector3 = crowns[a].perch.top
	var q: Vector3 = crowns[b].perch.top
	var far := Vector2(p.x - q.x, p.z - q.z).length()
	return far > 1.5 and far < 11.95 and q.y - p.y < 8.9 and _open(b, a)


## Where the sign of the goal goes ahead of him (flag.gd).
func leads(flag_: String) -> Vector3:
	for p: Dictionary in d.parts:
		if p.flag == flag_ and not over.get(p.step, false):
			return _ahead(p)
	return Vector3.INF


func _ahead(p: Dictionary) -> Vector3:
	var up := Vector3(0, 1.2, 0)
	var young := _young(p)
	if carried != "" and _meant(carried) == "mat":
		if not catcher(p).is_empty():
			return _mats[p.step].position + up
		var near: Array = p.from.filter(func(n): return Vector2(crowns[n].perch.top.x - p.mat[0], crowns[n].perch.top.z - p.mat[1]).length() < FAR - 0.5)
		var go := next_crown(near)
		return crowns[go].perch.top + up if go != "" and here() != "" else _mats[p.step].position + up
	if young.is_empty():
		var full: Array = p.from.filter(func(n): return crowns[n].left > 0)
		var n := next_crown(full)
		if n == "": # no crown leads on from here: down, and up again over there
			n = next_crown(full, true)
			return crowns[n].stem + up * 1.5 if n != "" else _mats[p.step].position + up
		return crowns[n].perch.top + up
	var great: String = p.from[-1]
	var at := here()
	var i := young.find(at)
	if at == great:
		return crowns[great].perch.top + up
	if i >= 0: # in a young tree: onward, if it leans
		if crowns[at].lean > 0.5:
			return crowns[young[i + 1] if i + 1 < young.size() else great].perch.top + up
		return _bear_of(at) + up
	if carried != "":
		if _bear_of(young[0]) != Vector3.INF and crowns[young[0]].lean < 0.5:
			return _bear_of(young[0]) + up
		return crowns[young[0]].perch.top + up
	if crowns[young[0]].lean > 0.5 and young.size() == 1 and at != "":
		return crowns[young[0]].perch.top + up
	var store := next_crown([p.from[0]])
	return crowns[store].perch.top + up if store != "" else crowns[p.from[0]].stem + up * 1.5


## He sits in a crown from which no way leads on.
func _lost(p: Dictionary) -> bool:
	return next_crown(p.from.filter(func(n): return crowns[n].left > 0) if _young(p).is_empty() else [p.from[0]]) == "" and (_young(p).is_empty() or not here() in _young(p) and here() != p.from[-1])


func _bear_of(tree: String) -> Vector3:
	for b in bears:
		if b.d.tree == tree:
			return b.v.position
	return Vector3.INF


func offers() -> String:
	return "honey" if not part().is_empty() else ""


func stands_open() -> void:
	for f in _fences:
		_lay(f, true)
	for n: String in crowns:
		crowns[n].perch.closed = false


func again() -> void:
	_drop_it()
	for k in keepers:
		k.mode = "walk"


func memory() -> Dictionary:
	return {"on": on, "got": got, "over": over}


func recall(m: Dictionary) -> void:
	super.recall(m)
	for k: String in m.get("over", {}):
		over[k] = m.over[k]
		got[k] = int(m.get("got", {}).get(k, 0))
	for p: Dictionary in d.parts:
		if not over.get(p.step, false):
			got[p.step] = 0


## Only the test robot asks: it plays with the real buttons (tests/honey_robot.gd).
func robot(walker: Object, m: SliceTask) -> bool:
	for p: Dictionary in d.parts:
		if p.step == m.id:
			await preload("res://slice/tests/honey_robot.gd").new().play(walker, self, p)
			return true
	return false
