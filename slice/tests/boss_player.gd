extends RefCounted
## Robot players who fight Vikata with the real buttons only, to see whether he
## is fair. They see what a player sees: the marks on the ground, the smoke,
## his colour. They differ in how quickly they see it and how greedy they are.
##   godot --headless --fixed-fps 24 -- --slice-boss scene=play skill=novice|usual|sharp seeds=1-6 every=9999 quick [bhakti=50] [secs=600] [camps] [log]
## The last line, PLAY, says how it went.

## late: seconds before he reacts to a mark; slips: how often he misreads one;
## climbs: how often he thinks of climbing out of the smoke; waits: how often he
## stays out of reach until there is an opening; sees: how often he notices one.
const SKILLS := {
	"novice": {"late": 0.55, "slips": 0.42, "climbs": 0.45, "waits": 0.15, "sees": 0.6, "slow": 0.30, "dives": 0.2, "heals": 25.0},
	"usual": {"late": 0.38, "slips": 0.2, "climbs": 0.8, "waits": 0.45, "sees": 0.85, "slow": 0.14, "dives": 0.55, "heals": 45.0},
	"sharp": {"late": 0.26, "slips": 0.06, "climbs": 0.97, "waits": 0.7, "sees": 1.0, "slow": 0.04, "dives": 0.95, "heals": 50.0},
}

var s
var number := 1 ## which throw of the dice
var h: SliceHero
var lv: SliceLevel
var k: Dictionary
var skill := "usual"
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
	while lv.stage != "won" and _now() < limit:
		var b := lv.boss as SliceBoss
		if h.dead:
			falls += 1
			fell_in.append(lv.arena.reached + 1)
			while h.dead:
				await s._frame(Vector3.ZERO)
			_was = h.hp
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
	print("PLAY skill=%s seed=%d won=%s secs=%.0f falls=%d in_stage=%s stages_at=%s lost=%.0f hits=%s tally=%s left=%.0f" % [skill, number, lv.stage == "won", _now() - began, falls, fell_in, stage_at, lost, hits, b2.tally if is_instance_valid(b2) else {}, b2.hp if is_instance_valid(b2) else 0.0])


func _flat(v: Vector3) -> Vector3:
	return (v * Vector3(1, 0, 1)).normalized()


## Inside a mark that lies on the ground now?
func _in_mark(b: SliceBoss, p: Vector3) -> bool:
	for m in b.marks:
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
	# ---- a blow is announced
	if b.state in ["windup", "raise", "paw", "blink"] and not b.marks.is_empty():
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


func _strike(d: SliceDemon, to: Vector3) -> void:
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
	await s._frame(_flat((_pillar.at as Vector3) - h.position))
