extends "res://slice/tests/ranks_tests.gd"
## Measures how hard ordinary fights are: a robot of middling skill meets three camps, on every
## difficulty. part=trial [seeds=4] [camp=early|middle|late] [way=mash]. Prints: won, seconds, share of his health lost.
## way=mash is the careless player: he only hammers the light blow and never parries or steps aside. On Normal he should be in real trouble.
## The camps have the numbers a level fills them up to (SliceRanks.BAND).

const CAMPS := [
	["early", 0.0, ["grunt", "grunt", "scout", "grunt", "scout", "grunt", "scout"]],
	["middle", 0.45, ["captain", "shield", "scout", "archer", "grunt", "grunt", "scout"]],
	["late", 1.0, ["captain", "shield", "stalker", "spy", "grunt", "bruiser", "grunt", "scout"]],
]
const TURNS_ASIDE := 0.5 ## of the blows he sees coming
const STEPS_ASIDE := 0.25
var mash := false


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	h = lv.hero
	await t.main._begin()
	await _wait(0.1)
	lv.plan.d.mix = false
	SliceDemon.doubles = 0.35
	var seeds := 4
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("seeds="):
			seeds = int(a.substr(6))
		if a.begins_with("camp="):
			only = a.substr(5)
		mash = mash or a == "way=mash"
	for camp in CAMPS:
		if only != "" and camp[0] != only:
			continue
		for hard in 3:
			SliceDifficulty.level = hard
			var won := 0
			var secs := 0.0
			var lost := 0.0
			for s in seeds:
				seed(s * 7 + 1)
				var r: Array = await _meet(camp)
				won += int(r[0])
				secs += r[1] / seeds
				lost += r[2] / seeds
			print("TRIAL %s %s%s: won %d of %d, %.0f s, lost %.0f%% of his health" % [camp[0], SliceDifficulty.KINDS[hard].name, " careless" if mash else "", won, seeds, secs, lost * 100.0])
	SliceDifficulty.level = 1


func _meet(camp: Array) -> Array:
	await _stand()
	h.dead = false
	h.parry = SliceParry.new(h)
	lv.set_meta("tier", camp[1])
	var n: int = camp[2].size()
	for i in n:
		var at := Vector3(0, 0, 3) + Vector3(sin((i - n * 0.5) * 0.5), 0, cos((i - n * 0.5) * 0.5)) * (11.0 if camp[2][i] in ["archer", "spy"] else 7.5)
		var d := lv._spawn(camp[2][i], at, "test", false)
		d.visible = true
		d.state = "chase"
		d.cd = randf_range(0.2, 1.2)
	var lost := 0.0
	var plans := {}
	var busy := 0
	for i in 60 * 90:
		var near: SliceDemon = null
		var act := ""
		var away := Vector3.ZERO
		for d in lv.demons:
			if not is_instance_valid(d) or d.dead:
				continue
			var by: float = d.position.distance_to(h.position)
			if near == null or by - (3.0 if d.kind == "captain" else 0.0) < near.position.distance_to(h.position):
				near = d
			if not mash and d.state == "windup" and by < (9.0 if d.move_name == "pounce" else 4.0):
				if not plans.has(d):
					var dice := randf()
					plans[d] = "parry" if dice < TURNS_ASIDE and d.parries() else "dodge" if dice < TURNS_ASIDE + STEPS_ASIDE or not d.parries() and dice < 0.7 else "none"
				var left: float = d._windup() - d.st_t
				if plans[d] == "parry" and left < 0.2 or plans[d] == "dodge" and left < 0.15:
					act = plans[d]
					away = (h.position - d.position).normalized().rotated(Vector3.UP, 1.2)
					plans[d] = "done"
			else:
				plans.erase(d)
		if near == null:
			return [true, i / 60.0, lost]
		var was := h.hp
		var to := ((near.position - h.position) * Vector3(1, 0, 1)).normalized()
		var by := near.position.distance_to(h.position)
		busy -= 1
		if act == "parry":
			await _press("s_parry")
			busy = 14
		elif act == "dodge":
			_steer(away)
			await _press("s_dodge")
			busy = 16
		elif by > 2.4:
			_steer(to)
			await t.get_tree().process_frame
		elif busy <= 0:
			_steer(to)
			await _press("s_heavy" if not mash and randf() < 0.25 else "s_attack")
			_steer(Vector3.ZERO)
			busy = 13
		else:
			_steer(Vector3.ZERO)
			await t.get_tree().process_frame
		lost += maxf(0.0, was - h.hp) / h.max_hp
		if h.dead or h.hp < 1.0 or lost > 1.0:
			_steer(Vector3.ZERO)
			h.hp = h.max_hp
			return [false, i / 60.0, lost]
		h.hp = maxf(h.hp, h.max_hp * 0.4)
	return [false, 90.0, lost]


## The way he runs, in the world, as the stick would say it.
func _steer(to: Vector3) -> void:
	for a in ["s_left", "s_right", "s_up", "s_down"]:
		Input.action_release(a)
	if to == Vector3.ZERO:
		return
	var yaw: float = lv.cam.global_rotation.y
	var s := to.rotated(Vector3.UP, -yaw)
	Input.action_press("s_right" if s.x > 0.0 else "s_left", absf(s.x))
	Input.action_press("s_down" if s.z > 0.0 else "s_up", absf(s.z))
