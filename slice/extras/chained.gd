class_name SliceChained
extends SliceExtra
## The beasts that Ravana's people have chained to the sea floor (chapter 8). They are not enemies: they are set free.
## Needs an extra "ocean". "part":
##   first   one timingila between two roads, a ring at its neck in the first, one at its tail in the second.
##   calf    a slab lies on the calf: a pillar of water lifts it, and while it is up the closing sea carries the calf out.
##   mother  she lets nobody near before her calf is back; she lies on her own chains, so the water must lift her.
##   horn    the keepers' road: while their horn-bearer stands the sea stays open; without him it closes over all of them.
##           "pulls": {"at", "yaw", "size"}: the beast they hold on their chains beside the road ("anchors"); for its sake the sea stands back.
## "ways" [[id, [x, z], [x, z], [facts]], ...]: roads through the sea, from bank to bank. "at": the beast, "yaw": where it looks.

const BLOWS := 3.0
const NEWS := {
	2: {"kicker": "THE OCEAN'S GIFT HAS GROWN", "button": "s_gift", "does": "Open the sea", "how": "Stand at the water's edge and point along the chain. A road opens, and it stays while you are in it.", "first": "road"},
	3: {"kicker": "THE OCEAN'S GIFT HAS GROWN", "button": "s_gift", "does": "Raise the water", "how": "Point at something heavy. A pillar of water rises under it and bears it for a while.", "first": "lift"}}

var oc: SliceOcean
var beast: SliceSeaBeast
var rings: Array[Dictionary] = [] ## {chain, collar, z, anchor: Vector3, took, broken}
var _pw: SlicePowers
var _wait := 0.0
var _t := 0.0
var _said := {}
var _up := 0.0
# the calf
var slab: Node3D
var _slab_box: SliceWorld.Box
var tilt := 0.0
var loose_ := false ## the sea has carried it out from under the slab
var _goal := Vector3.INF
# the mother
var _swing := -1.0
# the horn
var foes: Array = []
var bearer: SliceDemon
var _came := false
var _sign := Vector3.INF ## where he has to go or what he has to do next


func first() -> Dictionary:
	return {"part": "first", "yaw": 0.0, "size": 1.0, "ways": [], "anchors": [], "when": [], "out": [0, 1], "grows": [], "kinds": []}


func other(part_: String) -> SliceChained:
	for x in lv.extras:
		if x is SliceChained and x.d.part == part_:
			return x
	return null


func begin() -> void:
	global_transform = Transform3D.IDENTITY
	oc = SliceOcean.of(lv)
	_pw = lv.gifts as SlicePowers
	for w in d.ways:
		oc.add_way(w[0], Vector3(w[1][0], 0, w[1][1]), Vector3(w[2][0], 0, w[2][1]), w[3])
	oc.shut.connect(_shut)
	oc.opened.connect(_opened)
	if d.part == "horn":
		if d.has("pulls"):
			_chain_up(d.pulls)
		return
	beast = SliceSeaBeast.new(lv, d.size)
	add_child(beast)
	beast.position = _floor(d.at[0], d.at[1], 1.34 * d.size)
	beast.rotation.y = deg_to_rad(d.yaw)
	var zs := {"first": [1.25, -4.55], "mother": [1.3, 0.2], "calf": []}[d.part] as Array
	for i in zs.size():
		var r := {"z": zs[i], "took": 0.0, "broken": false, "chain": SliceSeaChain.new(48), "anchor": _floor(d.anchors[i][0], d.anchors[i][1], 0.0)}
		var wide: float = 0.62 if zs[i] < -4.0 else 1.62
		r.collar = SliceSeaChain.collar(wide, 0.11)
		beast.add_child(r.collar)
		r.collar.position.z = zs[i]
		r.collar.scale = Vector3(1, 1, 0.86) # his body is wider than high
		add_child(r.chain)
		SliceSeaChain.anchor(lv, r.anchor, i * 0.7 + 0.3)
		rings.append(r)
	if not rings.is_empty():
		beast.sore(zs[0])
	if d.part == "mother":
		oc.heavies.append({"at": func(): return beast.to_global(Vector3(0, 0, 2.2)) if on_her_turn() else Vector3(9999, 0, 0), "r": 3.0, "floor": true})
	if d.part == "calf":
		_lay_slab()
		oc.heavies.append({"at": func(): return _lift_at() if not loose_ else Vector3(9999, 0, 0), "r": 2.4, "floor": true})


func _floor(x: float, z: float, up: float) -> Vector3:
	return Vector3(x, lv.height_at(x, z) + up, z)


func sign_at() -> Vector3:
	if _sign != Vector3.INF:
		return _sign
	if beast and not beast.free:
		return beast.position + Vector3(0, SliceCountry.WATER - beast.position.y + 1.5, 0)
	return super()


## The keepers' beast, on two chains that end beside the road.
func _chain_up(q: Dictionary) -> void:
	beast = SliceSeaBeast.new(lv, q.size)
	add_child(beast)
	beast.position = _floor(q.at[0], q.at[1], 1.34 * float(q.size))
	beast.rotation.y = deg_to_rad(q.yaw)
	for i in d.anchors.size():
		var r := {"z": 1.3 - 1.1 * i, "took": 0.0, "broken": false, "chain": SliceSeaChain.new(48), "anchor": _floor(d.anchors[i][0], d.anchors[i][1], 0.0)}
		r.collar = SliceSeaChain.collar(1.62, 0.11)
		beast.add_child(r.collar)
		r.collar.position.z = r.z
		r.collar.scale = Vector3(1, 1, 0.86)
		add_child(r.chain)
		SliceSeaChain.anchor(lv, r.anchor, i * 0.7 + 0.3)
		rings.append(r)
	beast.sore(1.3)


## While the horn sounds it is made to pull; once the keepers are gone it swims away.
func _pulled(dt: float) -> void:
	if beast == null or beast.gone or beast.free:
		return
	var made := _came and oc.barred != ""
	beast.fear = move_toward(beast.fear, 1.0 if made else 0.0, dt * 0.9)
	beast.watch = lv.hero.position + Vector3(0, 1.4, 0) if lv.hero.position.distance_to(beast.position) < 16.0 else null
	for r in rings:
		r.chain.hang(_ring_at(r), r.anchor + Vector3(0, 0.95, 0), 0.05 if made else 0.5, r.anchor.y)


func _say(key: String, who: String, what: String, secs := 5.0) -> void:
	if not _said.has(key):
		_said[key] = true
		lv.hud.say(who, what, secs, lv.hero if who == "Angada" else null)


# ------------------------------------------------------------------ what comes next, said and shown
func _point(goal: String, at: Vector3, tip := "", reach := 12.0, tip_at := Vector3.INF) -> void:
	_sign = Vector3(at.x, maxf(at.y, SliceCountry.WATER) + 1.6, at.z)
	oc.lead(d.opens[0], goal, at if tip_at == Vector3.INF else tip_at, tip, reach)


## To the nearer end of a road of this level, and there: open it.
func _to_road(id_: String, goal: String) -> void:
	var e := oc.way_end(id_)
	if not e.is_empty():
		_point(goal, e.at, SliceOcean.with_gift("Open the sea"), 9.0)


func _to_close(goal: String) -> void:
	_point(goal, lv.hero.position, SliceOcean.with_gift("Let the sea close"))
	_sign = Vector3.INF


func _next_ring() -> Dictionary:
	var best := {}
	for r in rings:
		if not r.broken and (best.is_empty() or d.part == "mother" and _ring_at(r).distance_to(lv.hero.position) < _ring_at(best).distance_to(lv.hero.position)):
			best = r
	return best


func _lead() -> void:
	_sign = Vector3.INF
	if d.part == "horn" and on and not lv.is_done("breath"): # the sea may have set him down on either bank
		var here := lv.hero.position.z < 106.0
		oc.lead("breath", "Open the sea again and walk to the temple tower" if here and oc.road.is_empty() else "Go to the western edge of the temple bank", oc.way_end("keepers").at, SliceOcean.with_gift("Open the sea") if here and oc.road.is_empty() else "", 9.0)
		return
	if d.part == "mother" and on: # the same road leads on to the third sandbank
		if oc.road.is_empty() and lv.story.holds(["!done:bank3"]) and lv.hero.position.x > beast_home().x:
			oc.lead("bank3", "Open the sea once more and walk to the third sandbank", oc.way_end("temple").at, SliceOcean.with_gift("Open the sea"), 9.0)
		return
	if on or d.opens.is_empty() or lv.is_done(d.opens[0]) or not lv.story.holds(d.when):
		return
	var dry := not oc.road.is_empty()
	if dry and d.part in ["calf", "mother"] and (d.part == "calf" or other("calf").on) and lv.story.holds(["done:breath"]) and oc.ours.get("id", "") != "temple":
		return _to_close("Let the sea close behind you, then open it beside the temple")
	match d.part:
		"first":
			if not lv.story.holds(["done:dark"]):
				return
			var id_: String = oc.ours.get("id", "") if dry else ""
			var r := _next_ring()
			if r.is_empty():
				_to_close("Let the sea close: it can swim away now")
			elif r.z > 0.0:
				if not dry:
					_to_road("one", "Stand at the water's edge and open the sea along the chain")
				elif id_ == "one":
					_point("Break the ring at its neck", _ring_at(r), "[s_attack]  Strike the ring", 5.0)
				else:
					_to_close("Let the sea close, and open it along the chain")
			elif id_ == "two":
				_point("Break the ring at its tail", _ring_at(r), "[s_attack]  Strike the ring", 5.0)
			elif lv.hero.position.x < 14.0:
				if dry:
					_point("Go on to the second sandbank", Vector3(20, 0, 78))
				else:
					_to_road("one", "Go through the sea to the second sandbank")
			elif dry:
				_to_close("Let the sea close behind you")
			else:
				_to_road("two", "Open the sea again, along the chain at its tail")
		"horn":
			if not _came:
				if dry:
					_to_close("Let the sea close, and open it towards the temple tower")
				else:
					_to_road("keepers", "Open the sea towards the temple tower")
			elif oc.barred != "" and is_instance_valid(bearer) and not bearer.dead:
				_point("Silence the horn-bearer: at his horn the beast must pull at its chains", bearer.position + Vector3(0, 2.4, 0))
			elif dry:
				_to_close("Let the sea close over the keepers")
			else:
				_point("Defeat the last of the keepers", foes.filter(func(x): return is_instance_valid(x) and not x.dead).map(func(x): return x.position).front() if foes.any(func(x): return is_instance_valid(x) and not x.dead) else lv.hero.position)
		"calf":
			if not lv.story.holds(["done:breath"]):
				return
			if not dry:
				if _goal == Vector3.INF:
					_to_road("temple", "Open the sea beside the temple" if not loose_ else "Open the sea again: the calf is not with its mother yet")
			elif loose_ or tilt > 0.45:
				_point("Point towards the mother and let the sea close", other("mother").beast.position, SliceOcean.with_gift("Let the sea close towards the mother"), 30.0, beast.position)
			elif oc.on_pillar(_lift_at(), 2.6):
				_point("The water lifts the slab", _lift_at())
			else:
				_point("Raise the water under the high end of the slab", _lift_at(), SliceOcean.with_gift("Raise the water under the slab"), 13.0)
		"mother":
			if not other("calf").on:
				return
			var r := _next_ring()
			if not dry:
				_to_road("temple", "Open the sea again and go to the mother")
			elif r.is_empty():
				_to_close("Let the sea close: they can swim away now")
			elif _up > 1.2:
				_point("Break her chains while the water bears her", _ring_at(r), "[s_attack]  Strike the chain", 5.0, r.anchor)
			elif oc.on_pillar(beast.position, 3.2) or oc.on_pillar(beast.to_global(Vector3(0, 0, 2.6)), 2.4):
				_point("The water lifts her", _ring_at(r))
			else:
				_point("She lies on her own chain: raise the water under her", beast.position + Vector3(0, 1.5, 0), SliceOcean.with_gift("Raise the water under her"), 13.0)


func beast_home() -> Vector3:
	return Vector3(d.at[0], 0, d.at[1])


# ------------------------------------------------------------------ the slab over the calf
func _lay_slab() -> void:
	slab = Node3D.new()
	var m := MeshInstance3D.new()
	m.mesh = SliceCauseway._block()
	m.scale = Vector3(2.3, 0.62, 5.0)
	m.position = Vector3(0, 0.1, 2.5)
	m.material_override = SliceCauseway.stone(lv)
	m.set_meta("dressed", true)
	slab.add_child(m)
	slab.set_meta("hangs", true)
	add_child(slab)
	var way := Vector3(sin(beast.rotation.y), 0, cos(beast.rotation.y)).cross(Vector3.UP)
	slab.position = beast.position - way * 1.9 - beast.global_basis.z.normalized() * 1.0 + Vector3(0, -0.15, 0)
	slab.rotation.y = atan2(way.x, way.z)
	var mid := slab.position + way * 2.4
	_slab_box = lv.world.add_box(Vector2(mid.x, mid.z), Vector2(1.1, 2.4), slab.rotation.y, slab.position.y - 2.0, slab.position.y + 0.75)


## The end of the slab that the water has to take hold of.
func _lift_at() -> Vector3:
	return slab.position + Vector3(sin(slab.rotation.y), 0, cos(slab.rotation.y)) * 4.6


# ------------------------------------------------------------------ the sea opens and closes
func _opened(_from: Vector3, dir: Vector3, _far: float) -> void:
	if d.part == "horn" and not on and oc.ours.get("id", "") == d.ways[0][0] and lv.story.holds(d.when):
		_come(oc.road.at, dir)


func _shut(dir: Vector3) -> void:
	match d.part:
		"calf":
			if loose_ and not on:
				_goal = _carried(dir)
			elif tilt > 0.45:
				loose_ = true
				beast.fear = 0.0
				_goal = _carried(dir)
			elif lv.hero.position.distance_to(beast.position) < 22.0:
				_say("held", "Angada", "The stone is still on it. The water can't take it along.")
		"horn":
			for x in foes:
				if is_instance_valid(x) and not x.dead:
					x.die(dir * 6.0)
			_over()
		_:
			if rings.all(func(r): return r.broken) and not beast.free:
				var calf := other("calf") if d.part == "mother" else null
				beast.go(Vector3(d.out[0], 0, d.out[1]))
				if calf:
					calf.beast.go(Vector3(d.out[0] + 0.25, 0, d.out[1]))
				finish()


## Where the sea lays the calf down: 16 m on, but never past its mother.
func _carried(dir: Vector3) -> Vector3:
	var she: SliceSeaBeast = other("mother").beast
	var to := beast.position + dir * 16.0
	var past := (to - she.position).dot(dir)
	if (beast.position - she.position).dot(dir) < 0.0 and past > -5.0:
		to = _beside()
	else:
		for k in 30: # not up on the bank
			if lv.height_at(to.x, to.z) < SliceCountry.WATER - 3.0:
				break
			to -= dir
	return _floor(to.x, to.z, 1.34 * d.size)


func _beside() -> Vector3:
	var she: SliceSeaBeast = other("mother").beast
	var f := she.global_basis.z.normalized()
	var p := she.position + f * 5.4 * she.size + f.cross(Vector3.UP) * 2.3
	return _floor(p.x, p.z, 1.34 * d.size)


# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	_t += dt
	_wait -= dt
	for g in d.grows:
		if lv.gifts.grown("ocean") < g[1] and lv.story.holds([g[0]]):
			lv.gifts.grow("ocean", int(g[1]), true, NEWS[int(g[1])])
	if not lv.in_scene():
		_lead()
	if d.part == "horn":
		_pulled(dt)
		return _keepers()
	if beast.gone or beast.free:
		if not beast.gone and d.part != "calf" and beast._age > 3.4 and beast._age < 8.6 and oc._ride.is_empty() and lv.demons.all(func(x): return not is_instance_valid(x) or x.dead or x.state in ["guard", "return", "dormant"]):
			var to := (beast.position - lv.hero.position) * Vector3(1, 0, 1) # one look after it
			lv.frame_shot(lv.hero.position - to.normalized() * 5.0 + to.normalized().cross(Vector3.UP) * 1.6 + Vector3(0, 3.0, 0), Vector3(beast.position.x, SliceCountry.WATER + 1.0, beast.position.z), 44.0, 1.0, 0.9)
		return
	var h := lv.hero
	var by := h.position.distance_to(beast.to_global(Vector3(0, 0, 3.0)))
	beast.watch = h.position + Vector3(0, 1.4, 0) if by < 16.0 else null
	match d.part:
		"first": _first(dt, by)
		"calf": _calf(dt)
		"mother": _mother(dt, by)
	for r in rings:
		if not r.broken:
			var c: Vector3 = _ring_at(r)
			r.chain.hang(c, r.anchor + Vector3(0, 0.95, 0), 0.05 if beast.fear > 0.5 or _up > 1.2 else 0.5, r.anchor.y)


func _ring_at(r: Dictionary) -> Vector3:
	var to: Vector3 = beast.to_local(r.anchor)
	var out := Vector3(to.x, minf(to.y, 0.0) - 0.3, 0).normalized()
	return beast.to_global(out * (0.62 if r.z < -4.0 else 1.62) + Vector3(0, 0, r.z))


func _first(dt: float, by: float) -> void:
	var h := lv.hero
	var fast := h.velocity_flat() > 4.5 or _wait > 0.0
	beast.fear = move_toward(beast.fear, 1.0 if by < 8.0 and fast else 0.0, dt * (1.6 if fast else 0.7))
	if by < 9.0 and oc._in_road(h.position):
		_say("easy", "Angada", "Easy. I'm not going to hurt you. I'm only here for that thing round your neck.", 6.0)
	if rings[0].broken and not rings[1].broken and _said.has("one") and not oc.road.is_empty():
		_say("tail", "Angada", "There's another one at its tail. I can't reach it from here.", 5.0)


func _calf(dt: float) -> void:
	if loose_ and tilt > 0.0: # nothing holds the slab up any more
		tilt = maxf(tilt - dt * 0.7, 0.0)
		slab.rotation.x = -asin(tilt)
		_slab_box.y1 = slab.position.y + 0.75
		lv.world.moved(_slab_box)
	if _goal != Vector3.INF: # the sea has it
		beast.mood = "carried"
		var to := _goal - beast.position
		var flat := Vector3(to.x, 0, to.z)
		beast.position += flat.normalized() * minf(flat.length(), 5.5 * dt)
		beast.position.y = lerpf(beast.position.y, _goal.y + (2.2 if flat.length() > 2.5 else 0.0), 1.0 - exp(-1.6 * dt))
		beast.rotation.z = 0.25 * sin(_t * 1.7) * minf(flat.length() * 0.2, 1.0)
		if flat.length() < 0.3 and absf(to.y) < 0.15:
			var home := _goal.distance_to(_beside()) < 1.0
			_goal = Vector3.INF
			beast.mood = "calm"
			if home:
				finish()
			else:
				lv.hud.toast("The sea has carried the calf a little way")
		return
	if loose_:
		return
	var up := 0.0
	if oc.on_pillar(_lift_at(), 2.6):
		up = clampf((oc.top() - slab.position.y) / 4.6, 0.0, 0.72)
	tilt = move_toward(tilt, up, dt * (0.9 if up > tilt else 0.5))
	slab.rotation.x = -asin(clampf(tilt, 0.0, 0.9))
	_slab_box.y1 = slab.position.y + (0.75 if tilt < 0.1 else 0.2)
	lv.world.moved(_slab_box)
	beast.fear = 0.35 + 0.35 * maxf(sin(_t * 0.8), 0.0) if tilt < 0.4 else 0.0
	if tilt > 0.45:
		if not _said.has("up"):
			lv.hud.toast("The slab is up. The calf cannot walk: let the sea close and carry it")
		_said["up"] = true
	elif lv.hero.position.distance_to(beast.position) < 7.0:
		_say("calf", "Angada", "You're only a child. Hold still, I'll get that off you.")


func on_her_turn() -> bool:
	return other("calf").on and not on


func _mother(dt: float, by: float) -> void:
	var h := lv.hero
	var calf := other("calf")
	if not calf.on:
		beast.watch = calf.beast.position if by > 11.0 else beast.watch
		beast.fear = move_toward(beast.fear, 0.8 if by < 11.0 else 0.25, dt)
		beast.gape = 0.0
		if _swing >= 0.0:
			_swing += dt
			beast.gape = 1.0
			if _swing > 0.75:
				_swing = -1.0
				_wait = 1.6
				lv.audio.play_at("slam", beast.position, 0.0, 0.6)
				if by < 8.0 and oc._in_road(h.position):
					var back := (calf.beast.position - beast.position) * Vector3(1, 0, 1)
					h.knock(back.normalized())
					h.mover.shove(back.normalized() * 3.0)
					h.mover.vel += back.normalized() * 9.0
					_say("no", "Angada", "She thinks I'm one of them. She only wants her calf.")
		elif by < 7.5 and oc._in_road(h.position) and _wait <= 0.0:
			_swing = 0.0
			beast.fear = 1.0
		return
	beast.gape = 0.0
	beast.mood = "calm"
	beast.fear = move_toward(beast.fear, 0.0, dt)
	var up := 0.0
	if oc.on_pillar(beast.position, 3.2) or oc.on_pillar(beast.to_global(Vector3(0, 0, 2.6)), 2.4):
		up = clampf(oc.top() - beast.position.y + _up, 0.0, 2.3)
	_up = move_toward(_up, up, dt * 2.0)
	beast.position.y = lv.height_at(d.at[0], d.at[1]) + 1.34 * d.size + _up
	if by < 8.0 and _up < 0.3:
		_say("under", "Angada", "She's lying on her own chain. If the water could lift her a little...")


# ------------------------------------------------------------------ his blows
func struck(h: SliceHero, c: Dictionary) -> void:
	if beast == null or beast.free or d.part == "horn" or _wait > 0.0 and d.part != "mother":
		return
	if d.part == "mother" and not other("calf").on or not oc._in_road(h.position):
		return
	for r in rings:
		if r.broken:
			continue
		var at: Vector3 = _ring_at(r)
		var a: Vector3 = r.anchor
		var near := INF
		for p: Vector3 in [at, a, at.lerp(a, 0.5)]:
			var to := (p - h.position) * Vector3(1, 0, 1)
			if to.length() < 1.2 or to.normalized().dot(h.forward()) > 0.35:
				near = minf(near, to.length())
		if near > 3.3 or d.part == "first" and r.z < 0.0 and at.distance_to(h.position) > 6.0:
			continue
		if d.part == "mother" and _up < 1.2:
			lv.hud.toast("The chain lies slack under her. It gives way to every blow")
			return
		var heavy: bool = c.dmg >= 22.0
		r.took += 2.0 if heavy else 1.0
		_wait = 0.2
		var hit := h.position + h.forward() * 1.5 + Vector3(0, 1.0, 0)
		SliceFx.burst(lv, hit, "spark", -h.forward() + Vector3.UP * 0.6, 1.3 if heavy else 0.8)
		lv.audio.play_at("slam", hit, -4.0, 1.5)
		lv.kick(0.25 if heavy else 0.12)
		if d.part == "first":
			beast.fear = 0.8
		if r.took >= BLOWS:
			_break(r)
			lv.hud.toast("One ring is open" if rings.any(func(q): return not q.broken) else "Nothing holds it any more. Go, and let the sea close")
			_said["one"] = true
		return


func _break(r: Dictionary) -> void:
	r.broken = true
	r.chain.snap(lv, _ring_at(r))
	r.collar.hide()
	oc.hold(26.0)


# ------------------------------------------------------------------ the keepers' road
func _come(from: Vector3, dir: Vector3) -> void:
	_clear()
	var side := dir.cross(Vector3.UP)
	for i in d.kinds.size():
		var p: Vector3 = from + dir * (13.0 + 3.1 * i) + side * (1.7 if i % 2 else -1.7)
		var x: SliceDemon = lv._spawn(SlicePlan.rakshasa(d.kinds[i]), p, "horn", false)
		x.set_meta("keeps", true)
		x.wake() # else they stand there unseen for ever, and the sea stays open: nobody could end this step
		foes.append(x)
	bearer = foes[-1]
	var horn := SliceSeaChain.collar(0.3, 0.05) # his horn, bent round like an old war horn, on his shoulder
	(horn.material_override as StandardMaterial3D).albedo_color = Color(0.62, 0.42, 0.14)
	bearer.add_child(horn)
	horn.position = Vector3(0.42, 1.65, -0.1)
	oc.barred = "While he blows, the beast must pull at its chains, and the sea stands back for its sake. Silence him first"
	_came = true
	lv.hud.toast("A horn sounds from the sea floor")
	lv.audio.play_at("drum", bearer.position, 2.0, 0.6)


func _keepers() -> void:
	if not _came or on:
		return
	if oc.barred != "":
		oc.hold(20.0)
		if bearer == null or not is_instance_valid(bearer) or bearer.dead:
			oc.barred = ""
			lv.hud.toast("The horn is silent. The sea listens to you again")
			_say("horn", "Angada", "Now let it close!", 3.0)
	if foes.all(func(x): return not is_instance_valid(x) or x.dead):
		_over()


func _over() -> void:
	if _came and not on and foes.all(func(x): return not is_instance_valid(x) or x.dead):
		oc.barred = ""
		if beast and not beast.free:
			for r in rings:
				r.broken = true
				r.chain.snap(lv, _ring_at(r))
				r.collar.hide()
			beast.go(Vector3(d.out[0], 0, d.out[1]))
		finish()


func _clear() -> void:
	for x in foes:
		if is_instance_valid(x):
			lv.demons.erase(x)
			x.queue_free()
	foes.clear()
	bearer = null
	_came = false


# ------------------------------------------------------------------ falls, the save, the checks
func again() -> void:
	_swing = -1.0
	if d.part == "horn" and not on:
		_clear()


## Nothing lies loose any more: how it is once solved. The roads are firm ground for the search robot.
func solved() -> void:
	on = true
	for w in oc.ways:
		if w.ends.size() == 2:
			var a: Vector3 = w.ends[0].at
			var b: Vector3 = w.ends[1].at
			var mid := (a + b) * 0.5
			lv.world.add_box(Vector2(mid.x, mid.z), Vector2(2.0, a.distance_to(b) * 0.5 + 2.0), atan2(b.x - a.x, b.z - a.z), SliceCountry.WATER - 4.0, SliceCountry.WATER + 0.2)


func memory() -> Dictionary:
	return {"on": on, "rings": rings.map(func(r): return r.broken), "loose": loose_, "at": [beast.position.x, beast.position.z] if beast else []}


func recall(m: Dictionary) -> void:
	super(m)
	for i in rings.size():
		if on or i < m.get("rings", []).size() and m.rings[i]:
			rings[i].broken = true
			rings[i].chain.hide()
			rings[i].collar.hide()
	loose_ = m.get("loose", false)
	if loose_ and beast and m.get("at", []).size() == 2:
		beast.position = _floor(m.at[0], m.at[1], 1.34 * d.size)
	if on and beast and d.part in ["first", "mother", "horn"]:
		for b in [beast, other("calf").beast if d.part == "mother" else null]:
			if b:
				b.free = true
				b.gone = true
				b.hide()
