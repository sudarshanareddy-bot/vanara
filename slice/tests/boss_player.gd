extends RefCounted
## Robot players who fight Vikata with the real buttons only, to see whether he
## is fair. They see what a player sees: the marks on the ground, the smoke,
## his colour. They differ in how quickly they see it and how greedy they are.
## With scene=fair and level=<id> they fight the boss of any other level too.
##   godot --headless --fixed-fps 24 -- --slice-boss scene=play skill=novice|usual|sharp seeds=1-6 every=9999 quick [bhakti=50] [secs=600] [camps] [log] [way=dhanvin|bhakta|veera many=3]
## The last line, PLAY, says how it went.

## late: seconds before he reacts to a mark; slips: how often he misreads one;
## climbs: how often he thinks of climbing out of the smoke; waits: how often he
## stays out of reach until there is an opening; sees: how often he notices one;
## turns: how often he parries what can be parried;
## thinks: seconds until he uses what breaks a guard, or finds the real one.
const SKILLS := {
	"novice": {"late": 0.55, "slips": 0.42, "climbs": 0.45, "waits": 0.15, "sees": 0.6, "slow": 0.30, "dives": 0.2, "heals": 25.0, "thinks": 3.5, "turns": 0.3},
	"usual": {"late": 0.38, "slips": 0.2, "climbs": 0.8, "waits": 0.45, "sees": 0.85, "slow": 0.14, "dives": 0.55, "heals": 45.0, "thinks": 1.6, "turns": 0.55},
	"sharp": {"late": 0.26, "slips": 0.06, "climbs": 0.97, "waits": 0.7, "sees": 1.0, "slow": 0.04, "dives": 0.95, "heals": 50.0, "thinks": 0.6, "turns": 0.85},
}

var s
var again := Callable() ## brings him back before the boss after a fall
var number := 1 ## which throw of the dice
var h: SliceHero
var lv: SliceLevel
var k: Dictionary
var skill := "usual"
var way := ""
var _back := 0
var _fills := false
var _seen := "" ## the warning he has made up his mind about
var _plan := ""
var _open_seen := ""
var _open_yes := false
var _flood_seen := ""
var _flood_yes := false
var _flood_dive := false
var _pillar := {}
var _last_beat := 0.0
var _low := 100.0
var _was := 100.0
var _ring_seen := {} ## a ring along the ground -> does he jump it?
var _guard_t := 0.0
var _turn_seen := "" ## the swing or arrow he has made up his mind to parry
var _turn_yes := false
var _sure := 0.0 ## since when he knows what this move asks
var _asked := ""


func _arg(name: String, or_else: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(name + "="):
			return a.substr(name.length() + 1)
	return or_else


func _now() -> float:
	return s.n / 24.0


func run(from) -> void:
	s = from
	h = s.h
	lv = s.lv
	skill = _arg("skill", "usual")
	k = SKILLS[skill]
	seed(number)
	var dv := lv.devotion
	for key in ["points", "level"]:
		dv.d[key] = 0
	dv.d.powers.clear()
	dv.d.deeds.clear()
	dv._grow(int(_arg("bhakti", "0"))) # his devotion in this fight
	way = _arg("way", "")
	if way != "":
		var line: Array = {"veera": ["v_whirl", "v_shock", "v_answer"], "dhanvin": ["d_release", "d_three", "d_room"], "bhakta": ["b_lights", "b_gather", "b_answer"]}[way]
		lv.styles.d.known = line.slice(0, int(_arg("many", "3")))
		if way == "dhanvin":
			if not lv.bag.made("bow"):
				lv.bag.d.made.append("bow")
				lv.bag.arm()
			h.equip("bow")
	h.hp = h.max_hp
	var limit := float(_arg("secs", "600"))
	var falls := 0
	var fell_in := []
	var stage_at := []
	var hits := {}
	var lost := 0.0
	var salves := 0
	var tell := "log" in OS.get_cmdline_user_args()
	var last_state := ""
	var began := _now()
	var stage := 0
	while lv.stage != "won" and not "boss" in lv.camps_broken and _now() < limit:
		var b := lv.boss as SliceBoss
		if h.dead:
			falls += 1
			fell_in.append(lv.arena.reached + 1)
			while h.dead:
				await s._frame(Vector3.ZERO)
			_was = h.hp
			if again.is_valid():
				await again.call()
			continue
		if h.hp < _was - 0.1:
			lost += _was - h.hp
			var by: String = b.move_id if is_instance_valid(b) else "camp"
			if is_instance_valid(b) and b._helpers() > 0 and not b.state in ["strike", "exposed", "rush", "under"]:
				by = "helpers"
			hits[by] = hits.get(by, 0) + 1
			if tell:
				print("%6.1f   hurt %.0f by %s, hp %.0f (%s)" % [_now(), _was - h.hp, by, h.hp, h.mover.state])
		_was = h.hp
		if not is_instance_valid(b) or b.dead or lv.stage != "boss":
			await s._frame(((lv.plan.boss_at - h.position) * Vector3(1, 0, 1)).normalized())
			continue
		if tell and b.state != last_state:
			last_state = b.state
			print("%6.1f %s %s  boss %.0f  at %.1f m, veil %.1f" % [_now(), b.state, b.move_id, b.hp, b.position.distance_to(h.position), b.get("veil")])
		if b.stage != stage:
			stage = b.stage
			stage_at.append(roundi(_now() - began))
		await _turn(b)
	var b2 = lv.boss
	if lv.stage != "won" and is_instance_valid(b2):
		print("OPEN boss %s %.1f s at %s, hero %s at %s hp %.0f input %s mounted %s" % [b2.state, b2.st_t, b2.position, h.mover.state, h.position, h.hp, h.input_enabled, h.mounted])
	print("PLAY skill=%s seed=%d won=%s secs=%.0f falls=%d in_stage=%s stages_at=%s lost=%.0f hits=%s tally=%s left=%.0f" % [skill, number, (lv.stage == "won" or "boss" in lv.camps_broken), _now() - began, falls, fell_in, stage_at, lost, hits, b2.tally if is_instance_valid(b2) else {}, b2.hp if is_instance_valid(b2) else 0.0])


func _flat(v: Vector3) -> Vector3:
	return (v * Vector3(1, 0, 1)).normalized()


## Inside a mark that lies on the ground now?
func _in_mark(b: SliceBoss, p: Vector3) -> bool:
	var all: Array = b.marks.duplicate()
	if b is SliceLord:
		for q in b._things:
			if q.secs - q.t < 0.95 - k.late:
				all.append(q.mark)
	for m in all:
		if not is_instance_valid(m):
			continue
		var mat: ShaderMaterial = m.mat
		var q: Vector3 = (p - m.global_position) * Vector3(1, 0, 1)
		var yaw: float = mat.get_shader_parameter("turn")
		var ahead := Vector3(sin(yaw), 0, cos(yaw))
		match mat.get_shader_parameter("shape"):
			0:
				if q.length() < mat.get_shader_parameter("far") + 0.4:
					return true
			1:
				if q.length() < mat.get_shader_parameter("far") + 0.4 and ahead.angle_to(q) < mat.get_shader_parameter("half_arc") + 0.15:
					return true
			2:
				if q.dot(ahead) > 0.0 and absf(q.dot(ahead.cross(Vector3.UP))) < mat.get_shader_parameter("wide") * 0.5 + 0.9:
					return true
	return false


## Swings and arrows can be turned aside.
func _parries(b: SliceBoss, to: Vector3) -> bool:
	var id := ""
	if b.parries() and to.length() < b.tall() + 2.0:
		if b.wind - b.st_t < 0.25:
			id = "%s%d%d" % [b.move_id, b.tally[b.move_id][0], b.blow_i]
	else:
		for q in lv.bolts:
			if not q.has("back") and q.get("fx") == "dust" and q.node.global_position.distance_to(h.position + Vector3(0, 1, 0)) < q.speed * 0.2:
				id = str(q.node.get_instance_id())
	if id == "" or id == _turn_seen:
		return false
	_turn_seen = id
	if randf() > k.turns:
		return false
	h._end_attack()
	await s._press("s_parry", 2)
	return true


## The questions of slice/boss/arts.gd, and what he makes of them. True: this turn is spent.
func _arts(b: SliceArts, to: Vector3) -> bool:
	if _asked != b.state + b.move_id:
		_asked = b.state + b.move_id
		_sure = 0.0
	_sure += 1.0 / 24.0
	var knows: bool = _sure > k.late + k.thinks * 0.4
	if b is SliceVikarala and await _night(b, to, knows):
		return true
	if b is SliceFaceTaker and await _faces(b, to, knows):
		return true
	match b.state:
		"ride": # round and round: away from the walls, arrows go back
			if to.length() < 3.4:
				await _strike(b, to)
			else:
				await s._frame(_flat(lv.arena.centre - h.position + _flat(to).cross(Vector3.UP) * 3.0))
			return true
		"aims", "across", "gallop":
			var side := b.forward().cross(Vector3.UP)
			var off := to.dot(side)
			if to.length() < 3.0 and b.state == "across" and absf(off) > 1.8:
				await _strike(b, to)
			elif b.st_t > k.late and absf(off) < 3.2:
				await s._frame(side * (-1.0 if off > 0.0 else 1.0))
			else:
				await s._frame(Vector3.ZERO)
			return true
		"seize":
			var f := b._fire_by(h.position, 16.0)
			if knows and not f.is_empty():
				var goal: Vector3 = f.at + _flat(f.at - b.position) * 1.8
				await s._frame(_flat(goal - h.position) if goal.distance_to(h.position) > 0.5 else Vector3.ZERO)
			else:
				await s._frame(_flat(-to))
			return true
		"stance":
			if knows:
				await s._frame(_flat(to).cross(Vector3.UP) if to.length() < 5.0 else _flat(to))
				return true
		"unseen":
			if b.marks.is_empty() or not knows:
				await s._frame(_flat(to).cross(Vector3.UP))
			else:
				await _strike(b, to)
			return true
	if b.plan.stages[b.stage].get("yields", 0.0) > 0.0 and _now() - _yield_from(b) > 4.0 + k.thinks * 3.0:
		if b.state in ["chase", "recover", "exposed"]:
			await s._frame(_flat(-to) if to.length() < 5.0 else Vector3.ZERO)
			return true
	return false


var _light_t := 0.0


## Vikarala: light shows him, and on the wall a stone turned back or the lightning brings him down.
## The Stealer of Faces: into the nearest pool when the fires fly, and round what still burns.
func _faces(b: SliceFaceTaker, to: Vector3, knows: bool) -> bool:
	if b.move_id == "fires" and b.state == "hurl" and knows and b.yard:
		var best := Vector3.INF
		for p in b.yard.d.pools:
			var at: Vector3 = b.yard.global_position + Vector3(p[0], 0, p[1])
			if (at - h.position).length() < (best - h.position).length():
				best = at
		var way := (best - h.position) * Vector3(1, 0, 1)
		await s._frame(_flat(way) if way.length() > 0.7 else Vector3.ZERO)
		return true
	for f in b._burning:
		var off: Vector3 = (h.position - f.at) * Vector3(1, 0, 1)
		if off.length() < 1.9:
			await s._frame(_flat(off))
			return true
	return false


func _night(b: SliceVikarala, to: Vector3, knows: bool) -> bool:
	if b.state == "onwall":
		for q in b._things:
			if q.secs - q.t < 0.2 and h.position.distance_to(q.to) < q.r + 0.4 and _turn_seen != str(q.node.get_instance_id()):
				_turn_seen = str(q.node.get_instance_id())
				if randf() < k.turns:
					await s._press("s_parry", 2)
					return true
	_light_t += 1.0 / 24.0
	if knows and lv.gifts.wait.get("indra", 0.0) <= 0.0 and b.state in ["chase", "recover", "onwall"] and b.in_dark() and _light_t > 4.0 + k.thinks * 3.0:
		_light_t = 0.0
		if randf() < k.sees:
			var g := lv.gifts as SlicePowers
			g.aim.fixed = g.aim.on_top(b.position)
			g.use(h)
			g.aim.fixed = Vector3.INF
			b.tally["bolts"] = b.tally.get("bolts", 0) + 1
			return true
	if b.state in ["climbs", "onwall", "leaps"]:
		await s._frame(_flat(h.position - b.position) if _sure > k.late and _in_mark(b, h.position) else Vector3.ZERO)
		return true
	return false


var _yields := {}


func _yield_from(b: SliceBoss) -> float:
	var id := "%d%d" % [b.get_instance_id(), b.stage]
	if not _yields.has(id):
		_yields[id] = _now()
	return _yields[id]


## What the other lords do, and Vikata does not. True: this turn is spent.
func _lord(b: SliceLord, to: Vector3) -> bool:
	if b.has_method("has_gone") and b.has_gone() and b.tree: # Indrajit in the leaves: a blow on the trunk
		var way: Vector3 = (b.tree.position - h.position) * Vector3(1, 0, 1)
		if way.length() > 4.0:
			await s._frame(_flat(way))
		else:
			await s._press("s_attack", 3, _flat(way))
		return true
	if b is SliceGiant and await _giant(b as SliceGiant, to):
		return true
	if await _parries(b, to):
		return true
	if b is SliceArts and not b is SliceGiant and await _arts(b as SliceArts, to):
		return true
	# stones and arrows on their way down: out from under them
	if not b._things.is_empty() and randf() > k.slips * 0.5 and _in_mark(b, h.position) and not h.mover.on_climb():
		var push := Vector3.ZERO
		for q in b._things:
			var d: Vector3 = (h.position - q.to) * Vector3(1, 0, 1)
			if d.length() < q.r + 1.5:
				push += (d.normalized() if d.length() > 0.05 else Vector3.RIGHT) / maxf(d.length(), 0.3)
		await s._frame(_flat(push))
		return true
	# rings that run along the ground: jump
	for q in b._rings:
		var far: float = Vector2(h.position.x - q.node.position.x, h.position.z - q.node.position.z).length()
		if q.hit or far < q.r or far - q.r > 3.4 or not h.mover.grounded():
			continue
		if not _ring_seen.has(q.node):
			_ring_seen[q.node] = randf() > k.slips
		if _ring_seen[q.node]:
			await s._press("s_jump", 3, Vector3.ZERO)
			return true
	# he is pulled in: run
	if b.state == "pull" and b.st_t > k.late + 0.3 and not b.move.get("away", false):
		await s._frame(_flat(-to))
		return true
	# many of him: after a while he sees who throws a shadow
	if b.state == "among":
		var it: Vector3 = to
		var who: SliceDemon = b
		if b.st_t < k.thinks + 0.8:
			for c in b._copies:
				if is_instance_valid(c) and not c.dead and c.position.distance_to(h.position) < it.length():
					who = c
					it = (c.position - h.position) * Vector3(1, 0, 1)
		await _strike(who, it)
		return true
	if b is SliceTen and b._part_ != "": # his father: he strikes twice, then he understands
		if b._part_ == "waits":
			if b._struck_gold < 2 and to.length() < 3.6:
				await _strike(b, to)
			elif b._struck_gold < 2:
				await s._frame(_flat(to))
			else:
				await s._press("s_interact", 3)
		elif b._part_ == "walks":
			await s._frame(_flat(to))
		else:
			await s._frame(Vector3.ZERO)
		return true
	# a guard that has to be broken
	if not b.guard.is_empty() and b.broken <= 0.0 and b.state in ["chase", "recover", "exposed", "stunned"]:
		_guard_t += 1.0 / 24.0
		if _guard_t < k.thinks:
			return false
		var by: Array = b.guard.by
		for g in lv.gifts.have:
			if g == b.guard.get("wants", "") and "pool" in by: # he leads him into the water first
				var pools: Array = b._spots.filter(func(q): return q.kind == "pool")
				if not pools.any(func(q): return b._flat_far(q.at, b.position) < q.r):
					var q_: Dictionary = pools[0]
					var past: Vector3 = q_.at + (q_.at - b.position).normalized() * 4.5 - h.position
					await s._frame(_flat(past if past.length() > 1.0 else to))
					return true
			if (g in by or g == b.guard.get("wants", "") and not (g == "ashvins" and is_instance_valid(lv.gifts.twin))) and lv.gifts.wait.get(g, 0.0) <= 0.0:
				var reach := 12.0 if g in ["ashvins", "garuda"] else 3.2 if g in ["agni", "vishvakarma"] else 7.0
				if to.length() > reach:
					await s._frame(_flat(to))
				else:
					var turns := posmod(lv.gifts.have.find(g) - lv.gifts.at, lv.gifts.have.size())
					for i in turns: # the button held, once for each gift he passes over
						lv.gifts.at = (lv.gifts.at + 1) % lv.gifts.have.size()
						await s._wait(0.4)
					await s._press("s_gift", 3, _flat(to))
				return true
		if "dive" in by and b.state != "stunned" and randf() < k.dives * 0.5 and to.length() < 6.0:
			await _dive(to)
			return true
		if "heavy" in by and b.state != "stunned":
			if to.length() > 3.2:
				await s._frame(_flat(to))
			else:
				await s._press("s_heavy", 8, _flat(to))
				await s._wait(0.3)
			return true
	elif b.broken > 0.0:
		_guard_t = 0.0
	return false


func _giant(b: SliceGiant, to: Vector3) -> bool:
	if b.rider:
		var hold: bool = b._shake < SliceGiant.WARN - k.late * 0.4 and randf() > k.slips * 0.04
		var g := b.guide()
		var there: bool = b.scar().distance_to(h.position + b._up) < SliceGiant.REACH * 0.8
		if hold:
			Input.action_press("s_interact")
			Input.action_release("s_attack")
			await s._frame(Vector3.ZERO)
			return true
		Input.action_release("s_interact")
		if b._swat > 1.2 and h.position.distance_to(b.hide.spot(b._swat_at[0], b._swat_at[1], b._swat_at[2])) < 1.6 and randf() > k.slips * 0.1:
			Input.action_press("s_interact") # too late to get away: hold on and bear it
			await s._frame(Vector3.ZERO)
			return true
		if b._swat > k.late and b._swat_at.size() == 3 and b._charge <= 0.0: # away from under his hand
			var q := b.hide.spot(b._swat_at[0], b._swat_at[1], b._swat_at[2])
			var off := h.position + b._up - q
			g = Vector2(off.dot(b._up.cross(b._away)), off.dot(b._up))
			g = g.normalized() if g.length() > 0.1 else Vector2(1, 0)
		elif there and b._stab < 0.0:
			if b._charge < SliceGiant.DRAWN + k.late * 0.3:
				Input.action_press("s_attack")
			else:
				Input.action_release("s_attack")
			await s._frame(Vector3.ZERO)
			return true
		Input.action_release("s_attack")
		# the world direction that the stick turns back into this push
		await s._frame(Vector3(-1, 0, 1).normalized() * g.x + Vector3(1, 0, 1).normalized() * g.y)
		return true
	Input.action_release("s_interact")
	if b._may_climb(h) and b.st_t > k.late:
		var it := b._nearest(h.position + Vector3(0, 1.1, 0))
		if it[1] < SliceGiant.GRAB - 0.2:
			await s._press("s_interact", 2)
		else:
			await s._frame(_flat(b.hide.spot(it[0][0], it[0][1], it[0][2]) - h.position))
		return true
	if b.state in ["chase", "recover", "idle"]: # nothing to be won from below: keep a little away
		var want: float = b.plan.get("near", 6.0) + 2.5
		await s._frame((_flat(to).cross(Vector3.UP) * 0.6 + _flat(to) * clampf((to.length() - want) * 0.5, -1, 1)).normalized())
		return true
	return false


func _turn(b: SliceBoss) -> void:
	if not h.input_enabled:
		await s._frame(Vector3.ZERO)
		return
	if h.hp < k.heals and h.salves > 0 and h.heal_left <= 0.0:
		await s._press("s_heal", 2)
		return
	if lv.devotion.has("shield") and lv.devotion.shield.left <= 0.0 and h.bhakti >= 30.0 and (b.state == "under" and lv.arena.in_smoke(h.position) or h.hp < 45.0 and b.state == "windup") and randf() < k.sees * 0.3:
		await s._press("s_shield", 2)
		return
	var to := (b.position - h.position) * Vector3(1, 0, 1)
	if b is SliceLord and await _lord(b as SliceLord, to):
		return
	# ---- a blow is announced
	if (b.state in ["windup", "raise", "paw", "blink", "lanes", "quake", "palm", "stomp"]) and not b.marks.is_empty():
		var id := "%s%d%d" % [b.move_id, b.tally[b.move_id][0], b.blow_i * 10 + (b.get("steps") if b.move.kind == "step" else 0)]
		if _seen != id:
			_seen = id
			_plan = "slip" if randf() < k.slips else "dodge"
		var left: float = b.wind - b.st_t if b.state != "blink" else 9.0
		if _plan == "dodge" and b.st_t > k.late and _in_mark(b, h.position):
			if left < 0.34 + randf() * 0.06 and h.dodge_cd <= 0.0 and h.mover.grounded():
				var way := _flat(h.position - b.position)
				if b.state == "paw":
					way = b.forward().cross(Vector3.UP) * (1.0 if to.dot(b.forward().cross(Vector3.UP)) < 0.0 else -1.0)
				elif b.state == "raise":
					way = _flat(h.position - b.target_pos)
				await s._press("s_dodge", 2, way if way.length() > 0.1 else Vector3.RIGHT)
				return
			# until then he walks out of it
			var out := _flat(h.position - (b.target_pos if b.state in ["raise", "blink"] else b.position))
			if b.state == "paw":
				out = b.forward().cross(Vector3.UP) * (1.0 if to.dot(b.forward().cross(Vector3.UP)) < 0.0 else -1.0)
			await s._frame(out)
			return
	# ---- the floor is filling with smoke
	if b.state in ["sink", "under"]:
		await _in_flood(b)
		return
	# ---- down from wherever he sits
	if h.mover.on_climb() or h.position.y - b.position.y > 1.6 and h.mover.grounded():
		if randf() < k.dives * 0.2 and b.state in ["chase", "recover", "exposed"] and to.length() < 6.5:
			await _dive(to)
		else:
			await s._frame(_flat(to))
		return
	# ---- he is on his knees
	if b.state == "stunned":
		if to.length() < 3.4:
			await s._press("s_interact", 2)
			await s._wait(0.3)
		else:
			await s._frame(_flat(to))
		return
	# ---- an opening?
	if b.state == "exposed":
		var id := str(b.tally)
		if _open_seen != id:
			_open_seen = id
			_open_yes = randf() < k.sees
		if _open_yes and b.st_t > k.late:
			await _strike(b, to)
			return
	# ---- helpers first
	for d in lv.demons:
		if is_instance_valid(d) and d != b and not d.dead and d.group == "boss" and d.visible and not d.state in ["dormant", "emerge"]:
			var t2: Vector3 = (d.position - h.position) * Vector3(1, 0, 1)
			if d.state == "windup" and d.st_t > 0.3 and t2.length() < 2.6 and h.dodge_cd <= 0.0 and randf() > k.slips + 0.3:
				await s._press("s_dodge", 2, _flat(t2.cross(Vector3.UP)))
				return
			if t2.length() < 6.0:
				await _strike(d, t2)
				return
	# ---- otherwise: worry him, or keep away
	if h.bhakti >= 80.0 and to.length() < 5.0 and randf() < k.sees * 0.1 and b.state == "chase":
		await s._press("s_power", 2)
		return
	if int(_now() / 2.5) % 10 < k.waits * 10.0:
		var want := 5.6
		var around := _flat(to).cross(Vector3.UP)
		await s._frame((around + _flat(to) * clampf((to.length() - want) * 0.5, -1, 1)).normalized())
	else:
		await _strike(b, to)


## One of the ways to play (slice/styles): from a distance with the bow, or with lights of devotion. False: as always, with the mace.
func _from_afar(d: SliceDemon, to: Vector3) -> bool:
	var away := (-_flat(to) + _flat(lv.plan.boss_at - h.position) * clampf((h.position - lv.plan.boss_at).length() * 0.1, 0.0, 1.2)).normalized()
	if way == "bhakta": # the lotus is empty: blows fill it again, until it is worth stepping back
		_fills = h.bhakti < (50.0 if _fills else 10.0)
		if _fills:
			return false
	if to.length() < 5.5 and d.state != "exposed" and _back < 20:
		_back += 1
		await s._frame(away)
		return true
	_back = maxi(0, _back - 8)
	if to.length() > 17.0:
		await s._frame(_flat(to))
		return true
	if way == "bhakta":
		await _held("s_power", 14, to, d)
	elif to.length() < 3.2:
		await s._press("s_attack", 2, _flat(to)) # the kick
	elif h.arrows <= 0:
		await s._frame(away)
	else:
		await _held("s_heavy", 60, to, d)
	return true


## Holds a button; lets go when it shines, or when a blow is coming.
func _held(a: String, most: int, to: Vector3, d: SliceDemon) -> void:
	Input.action_press(a)
	for i in most:
		await s._frame(_flat(to) * 0.2 if i < 2 else Vector3.ZERO)
		if h.dead or a == "s_heavy" and h.charge >= 1.0 and randf() < 1.0 - k.slow:
			break
		var b := lv.boss as SliceBoss
		if is_instance_valid(b) and b.st_t > k.late and not b.marks.is_empty() and _in_mark(b, h.position):
			break
	Input.action_release(a)
	await s._frame(Vector3.ZERO)


func _strike(d: SliceDemon, to: Vector3) -> void:
	if way in ["dhanvin", "bhakta"] and await _from_afar(d, to):
		return
	if to.length() > d.radius + 2.4:
		await s._frame(_flat(to))
		return
	await s._press("s_attack", 2, _flat(to))
	for i in roundi(k.slow * 24):
		await s._frame(Vector3.ZERO)


func _dive(to: Vector3) -> void:
	await s._press("s_jump", 3, _flat(to))
	await s._hold(_flat(to), 0.12)
	await s._press("s_attack", 2, _flat(to))
	await s._wait(0.5)


func _in_flood(b: SliceBoss) -> void:
	var id := "f%d" % b.tally.flood[0]
	if _flood_seen != id:
		_flood_seen = id
		_flood_yes = randf() < k.climbs
		_flood_dive = randf() < k.dives
		_pillar = {}
		for p in lv.arena.pillars:
			if not p.down and (_pillar.is_empty() or (p.at as Vector3).distance_to(h.position) < (_pillar.at as Vector3).distance_to(h.position)):
				_pillar = p
	var up := h.position.y - lv.height_at(h.position.x, h.position.z)
	if up > 2.2 and h.mover.grounded():
		var to := (b.position - h.position) * Vector3(1, 0, 1)
		if b.state == "under" and _flood_dive and to.length() < 5.5 and b.st_t > 0.5 + k.late:
			await _dive(to)
		else:
			await s._frame(Vector3.ZERO)
		return
	if not _flood_yes or _pillar.is_empty() or b.state == "sink" and b.st_t < k.late * 1.5:
		var away := _flat(h.position - b.position)
		await s._frame(away.cross(Vector3.UP))
		return
	if _pillar.boxes[0].seat and h.mover.grounded() and _flat_far(_pillar.at) < 3.2: # a tree: one jump
		await s._press("s_jump", 2, _flat((_pillar.at as Vector3) - h.position))
		await s._wait(0.7)
		return
	await s._frame(_flat((_pillar.at as Vector3) - h.position))


func _flat_far(at: Vector3) -> float:
	return Vector2(at.x - h.position.x, at.z - h.position.z).length()
