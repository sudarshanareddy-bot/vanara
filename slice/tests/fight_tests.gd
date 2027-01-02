extends RefCounted
## Checks every weapon and the tail through the real buttons.
##   godot --headless --fixed-fps 60 -- --slice-tests part=fight

var t: Node
var lv: SliceLevel
var h: SliceHero


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	h = lv.hero
	lv.using_pad = true
	SliceRanks.two_kinds = false # these checks are about blows, parries and warnings: everybody is a dangerous one
	await _takedown() # first, while the camps are still asleep
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()
	await _light()
	await _heavy()
	await _spear()
	await _sling()
	await _palm()
	await _finisher()
	await _seen_kill()
	await _swing()
	await _dodge_out()
	await _parry()
	await _parry_kinds()
	await _hammered()
	await _parry_bolts()
	await _on_a_head()
	await _kinds()


## A blow met in time is turned aside; the answer bites; held, the button blocks. Each difficulty has its own room, and so has the
## tightest "Parry timing". "flash": the button itself, pressed on the frame in which the weapon flashes.
func _parry() -> void:
	SliceDemon.doubles = 0.0
	var tries := []
	for set_ in [[1, 5], [0, 1], [2, 7], [1, 10]]:
		SliceDifficulty.timing = set_[1]
		var room := SliceDifficulty.of("parry")
		var clean := SliceDifficulty.of("clean")
		var late := SliceDifficulty.of("late")
		tries.append_array([[set_, "clean", clean * 0.6], [set_, "met", (room + clean) * 0.5], [set_, "flash", 0.0], [set_, "none", -9.0]])
		if set_[1] > 1: # an ordinary warrior swings no longer than the easiest room
			tries.append([set_, "tapped too early", room + 0.06])
		if late > 0.0:
			tries.append([set_, "late", -late * 0.4])
	tries.append([[1, 5], "held", 0.56])
	for q in tries:
		SliceDifficulty.level = q[0][0]
		SliceDifficulty.timing = q[0][1]
		var on := "%s, timing %d, %s" % [SliceDifficulty.KINDS[q[0][0]].name, q[0][1], q[1]]
		await _stand()
		h.parry = SliceParry.new(h)
		var d := _foe(Vector3(0, 0, 4.7))
		h.facing = 0.0
		d.cd = 0.0
		var asked := false
		var struck := -1.0
		var least := h.hp ## a health petal of a slain one may mend him right after
		for i in 240:
			await t.get_tree().process_frame
			least = minf(least, h.hp)
			if struck >= 0.0:
				struck += 1.0 / 60.0
			elif d.state == "strike":
				struck = 0.0
			if q[1] == "flash":
				if not asked and d._glinted:
					asked = true
					var left := d._windup() - d.st_t
					t._check(absf(left - minf(SliceParry.lead(), d._windup())) < 0.04, "%s: the weapon flashes %.2f s before the blow, the room is %.2f" % [on, left, SliceDifficulty.of("parry")])
					Input.action_press("s_parry")
				elif asked:
					Input.action_release("s_parry")
			elif not asked and (d.state == "windup" and d._windup() - d.st_t <= q[2] or q[2] < 0.0 and struck >= -q[2]):
				asked = true
				Input.action_press("s_parry")
				h.parry.press()
				if q[1] != "held":
					Input.action_release("s_parry")
			if d.state in ["opened", "recover"]:
				break
		Input.action_release("s_parry")
		var lost := h.max_hp - (h.hp if q[1] == "late" else least)
		var whole: float = d.dmg * SliceDifficulty.of("hurts")
		match q[1]:
			"clean", "met", "late", "flash":
				t._check(d.state == "opened" and lost < 0.01, "%s: the blow is turned aside (%s, lost %.1f)" % [on, d.state, lost])
				if q[1] in ["clean", "met"]:
					t._check(h.parry.clean == (q[1] == "clean") and (h._stunned() == d) == (q[1] == "clean"), "%s: only a clean one opens him to a finisher" % on)
				var was := d.hp
				await _press("s_attack")
				await _wait(0.9)
				t._check(was - d.hp > 19.0 * 1.4 / SliceDifficulty.of("endure"), "%s: the answer bites (%.0f)" % [on, was - d.hp])
			"held":
				t._check(d.state != "opened" and lost > 0.0 and lost < whole * 0.4, "%s: he blocks it (%.1f of %.1f)" % [on, lost, whole])
				await _wait(0.6)
				t._check(not h.parry.waiting() and h.anim.speed_scale > 0.0, "and his guard comes down when the button is let go")
			_:
				t._check(d.state != "opened" and absf(lost - whole) < 0.6, "%s: it hits him (%.1f of %.1f)" % [on, lost, whole])
	SliceDifficulty.level = 1
	# a slam cannot be parried
	await _stand()
	var s := _foe(Vector3(0, 0, 4.7))
	s.move_name = "slam"
	t._check(not s.parries(), "a slam gives no glint and cannot be parried")


## Presses just before each blow of this one lands, until it has ended.
func _meet_all(d: SliceDemon, secs := 4.0) -> void:
	for i in int(secs * 60):
		await t.get_tree().process_frame
		if d.state == "windup" and d._windup() - d.st_t <= 0.12 and not h.parry.waiting():
			h.parry.press()
		if d.state in ["opened", "launched"] or d.state == "recover":
			return


## What a parry does to each kind.
func _parry_kinds() -> void:
	await _stand()
	SliceDemon.doubles = 1.0
	h.parry = SliceParry.new(h)
	var d := _foe(Vector3(0, 0, 4.7))
	d.cd = 0.0
	await _meet_all(d)
	t._check(d.state == "opened" and h.parry.count == 2, "a warrior strikes twice, and opens after the second parry (%s, %d)" % [d.state, h.parry.count])
	SliceDemon.doubles = 0.0
	lv.set_meta("tier", 0.0) # a scout stays a scout: the test level is in no chapter any more, and a level of one's own mixes stalkers in
	for kind in ["scout", "bruiser"]:
		await _stand()
		h.parry = SliceParry.new(h)
		var by := _foe(Vector3(1.4, 0, 5.4))
		by.cd = 99.0
		d = lv._spawn(kind, Vector3(0, 0, 5.0), "test", false)
		d.visible = true
		d.state = "chase"
		d.cd = 0.0
		for i in 8: # a big one may choose the slam, which cannot be parried
			await _meet_all(d)
			if d.state in ["opened", "launched"]:
				break
			h.hp = h.max_hp
			await _wait(0.5)
		t._check(d.state == ("launched" if kind == "scout" else "opened"), "a parried %s is %s" % [kind, d.state])
		if kind == "bruiser":
			t._check(by.hp < by.max_hp, "and his weapon flies into the one beside him")
	await _stand()
	d = _foe(Vector3(0, 0, 12.0))
	d.cd = 99.0
	d.state = "stunned"
	for how in ["arrow", "stone", "fire"]:
		h.parry = SliceParry.new(h)
		h.hp = h.max_hp
		var was := d.hp
		var from := d.position + Vector3(0, 1.4, -0.8)
		match how:
			"arrow": lv.loose_arrow(from, h.position + Vector3(0, 0.95, 0), 11.0)
			"stone": lv.throw_stone(from, h.position + Vector3(0, 0.95, 0), 11.0)
			"fire": lv.spawn_bolt(from, h.position + Vector3(0, 0.95, 0), 11.0)
		for i in 150:
			await t.get_tree().process_frame
			if h.parry.count == 0 and not h.parry.waiting() and lv.bolts.any(func(b): return b.node.global_position.distance_to(h.position) < 4.0):
				h.parry.press()
			if d.state != "stunned" and d.hp < was:
				break
		if how == "fire":
			t._check(h.parry.count == 0, "a sorcerer's fire cannot be parried")
		else:
			t._check(h.parry.count == 1 and h.hp == h.max_hp and d.hp < was, "a parried %s flies back and hits (%.0f)" % [how, was - d.hp])
		await _wait(1.0)
		d.position = Vector3(0, lv.height_at(0, 12), 12.0)
		d.state = "stunned"
		d.st_t = 0.0
	SliceDemon.doubles = 0.3


## He comes down on somebody's head: he slides off beside him at once.
func _on_a_head() -> void:
	h.revive(Vector3(0, 0, 3))
	await _wait(0.3)
	var d := _foe(h.position + Vector3(4, 0, 0))
	await _wait(0.1)
	h.mover.pos = d.position + Vector3(0, 3.0, 0)
	h.position = h.mover.pos
	h._shown = h.position
	h.mover.vel = Vector3.ZERO
	h.mover._go("air")
	var over := 0.0
	var highest := 0.0
	for i in 90:
		await _wait(1.0 / 60.0)
		var flat := Vector2(h.position.x - d.position.x, h.position.z - d.position.z).length()
		highest = maxf(highest, h.position.y - d.position.y)
		if flat < 0.35 and h.position.y - d.position.y > 0.3:
			over += 1.0 / 60.0
	t._check(highest > 2.0 and over < 0.5 and h.position.distance_to(d.position) > 0.6 and h.mover.grounded() and absf(h.position.y - d.position.y) < 0.6, "nobody stands on a head (from %.1f m, %.2f s above it, %.1f high at the end, %.1f m beside)" % [highest, over, h.position.y - d.position.y, Vector2(h.position.x - d.position.x, h.position.z - d.position.z).length()])


func _wait(sec: float) -> void:
	for i in int(sec * 60):
		await t.get_tree().process_frame


func _press(a: String, sec := 0.05) -> void:
	Input.action_press(a)
	await _wait(sec)
	Input.action_release(a)
	await _wait(0.02)


func _foe(at: Vector3, hp := 500.0) -> SliceDemon:
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()
	return _more(at, hp)


func _more(at: Vector3, hp := 500.0) -> SliceDemon:
	var d := lv._spawn("grunt", at, "test", false)
	d.visible = true
	d.state = "chase"
	d.max_hp = hp
	d.hp = hp
	d.cd = 999.0
	return d


func _stand(at := Vector3(0, 0, 3), weapon := "gada") -> void:
	h._end_attack()
	h.finishing.clear()
	h.takedown = {}
	h.uproot = {}
	h.stop_action()
	h.hp = h.max_hp
	h.mover.pos = Vector3(at.x, lv.height_at(at.x, at.z), at.z)
	h.mover.vel = Vector3.ZERO
	h.mover._go("ground")
	h.mover.floor_kind = "land"
	h.mover.floor_limb = null
	h.position = h.mover.pos
	h.facing = 0.0
	if h.weapon == "tree":
		h.drop_palm()
	h.equip(weapon)
	h.spears = SliceMoves.SPEARS
	await _wait(0.3)


func _light() -> void:
	await _stand()
	var d := _foe(Vector3(0, 0, 5))
	var seen := {}
	for i in 200:
		if i % 6 == 0:
			Input.action_press("s_attack")
		elif i % 6 == 3:
			Input.action_release("s_attack")
		await t.get_tree().process_frame
		if "trace" in OS.get_cmdline_user_args() and i % 8 == 0:
			print(i, " ", h.position, " ", h.mover.state, " ", h.move_id, " %.2f " % h.ct, h.target, " f ", h.facing, " aim ", h.aim, " foe ", d.position, " ", d.state, d.hp)
		if h.move_id != "":
			seen[h.move_id] = true
	Input.action_release("s_attack")
	t._check(seen.has("g1") and seen.has("g2") and seen.has("g3") and seen.has("g4"), "four different gada blows follow each other %s" % [seen.keys()])
	t._check(d.hp < 440.0, "and they hurt (%.0f), he at %s, it at %s %s" % [500.0 - d.hp, h.position, d.position, d.state])
	await _wait(1.5)
	if h.attacking():
		print("still ", h.move_id, " ct ", h.ct, " queued ", h.queued, " to ", h.mv.to, " out ", h.mv.out)
		await _wait(1.0)
	t._check(not h.attacking(), "he comes to rest after a combo")


func _heavy() -> void:
	var d: SliceDemon
	var quick := 500.0
	for i in 3: # a lucky blow does twice as much: the plainest of three counts
		await _stand()
		d = _foe(Vector3(0, 0, 5))
		await _press("s_heavy")
		await _wait(0.9)
		quick = minf(quick, 500.0 - d.hp)
	t._check(quick > 20.0, "a heavy blow lands (%.0f)" % quick)
	await _stand()
	d = _foe(Vector3(0, 0, 5))
	await _press("s_heavy", 1.6)
	await _wait(0.9)
	t._check(500.0 - d.hp > quick * 1.35, "held back, it lands far harder (%.0f)" % (500.0 - d.hp))
	# light, light, heavy: up into the air
	await _stand()
	d = _foe(Vector3(0, 0, 5))
	await _press("s_attack")
	await _wait(0.25)
	await _press("s_attack")
	await _wait(0.1)
	await _press("s_heavy")
	var flew := false
	for i in 90:
		await t.get_tree().process_frame
		flew = flew or is_instance_valid(d) and d.state == "launched"
	t._check(flew, "light, light, heavy throws him into the air")
	await _wait(3.5)
	t._check(d.state in ["chase", "windup", "recover", "strike"], "and he gets up again (%s)" % d.state)


func _spear() -> void:
	await _stand(Vector3(0, 0, 3), "spear")
	var d := _foe(Vector3(0, 0, 6.4))
	await _press("s_attack")
	await _wait(0.6)
	t._check(d.hp < 500.0, "the spear reaches where the gada does not")
	await _stand(Vector3(0, 0, 3), "spear")
	d = _foe(Vector3(0, 0, 11))
	await _press("s_heavy")
	var held := false
	for i in 80:
		await t.get_tree().process_frame
		held = held or d.state == "pinned"
	t._check(held and h.spears == SliceMoves.SPEARS - 1, "a thrown spear pins him and is gone from the hand (%s, %d left)" % [d.state, h.spears])


func _sling() -> void:
	await _stand(Vector3(0, 0, 3), "sling")
	var d := _foe(Vector3(0, 0, 13))
	await _press("s_attack")
	await _wait(1.0)
	t._check(d.hp < 500.0, "a slung stone hits from ten metres")


func _palm() -> void:
	var p: Vector3 = lv.palms[0].at
	await _stand(p + Vector3(0.6, 0, -0.9))
	var d := _foe(p + Vector3(0.5, 0, 2.6))
	var e := _more(p + Vector3(-1.2, 0, 2.4))
	await _press("s_interact")
	await _wait(1.3)
	t._check(h.weapon == "tree", "he tears a young palm out of the ground")
	await _press("s_attack")
	await _wait(1.2)
	t._check(d.hp < 480.0 and e.hp < 480.0, "one sweep of it hits them both (%.0f, %.0f)" % [d.hp, e.hp])
	for i in 12:
		await _press("s_attack")
		await _wait(0.9)
	t._check(h.weapon != "tree", "and at last it breaks")


func _finisher() -> void:
	for w in ["gada", "spear", "sling"]:
		await _stand(Vector3(0, 0, 3), w)
		var d := _foe(Vector3(0, 0, 5), 46.0)
		await _wait(0.1)
		d.take_hit(35.0, h.position)
		await _wait(0.3)
		t._check(d.state == "stunned", "nearly beaten, he stands dazed")
		await _press("s_interact")
		var took := 0.0
		while took < 4.0 and (took < 0.3 or not h.finishing.is_empty()):
			await _wait(0.1)
			took += 0.1
		print("FINISHER %s: %.1f s" % [w, took])
		t._check(not is_instance_valid(d) or d.dead, "the finisher with the %s kills" % w)
		t._check(h.finishing.is_empty(), "and lets him go")


## Turns every other guard's eyes to this one, or away from him.
func _look(at: SliceDemon, to_him: bool) -> void:
	for o in lv.demons:
		if is_instance_valid(o) and is_instance_valid(at) and o != at and not o.dead:
			var v: Vector3 = at.position - o.position
			o.facing = atan2(v.x, v.z) + (0.0 if to_him else PI)
			o._goal_yaw = o.facing


## A kill in plain sight of another guard is no secret: the prompt says so
## beforehand, and he comes to look.
func _seen_kill() -> void:
	var d := _foe(Vector3(0, 0, 6), 46.0)
	var o := _more(Vector3(0, 0, 12), 46.0)
	for x: SliceDemon in [d, o]:
		x._set_state("guard")
		x.aware = 0.0
	_look(d, true)
	t._check(lv.witnesses(d).size() == 1 and lv.witnesses(d)[0] == o, "a guard who looks on is a witness")
	lv.silent_kill(h, d)
	t._check(o.state == "suspect", "and comes to see what fell (%s)" % o.state)


func _takedown() -> void:
	t._check(lv.over_beat.size() == lv.plan.d.boughs.size() + (lv.missions[0] as SliceMission).d.boughs.size(), "a bough hangs over every guard's beat")
	h.max_hp = 1000.0
	var slowest := 0
	for key in lv.world.limbs: # choosing the camera's place must not be felt, on any bough
		var l: SliceWorld.Limb = lv.world.limbs[key][0]
		var since := Time.get_ticks_usec()
		lv._clear_view(l.at(l.length * 0.5))
		slowest = maxi(slowest, Time.get_ticks_usec() - since)
	print("choosing a view takes at most %.1f ms" % (slowest / 1000.0))
	for b in lv.over_beat.slice(0, lv.plan.d.boughs.size()):
		var kills := h.kills
		var l := _bough(b)
		t._check(l != null, "a bough to hang from at %s" % b)
		if l == null:
			continue
		h.mover.pos = l.at(l.length * 0.5) + Vector3(0, l.r(l.length * 0.5), 0)
		h.mover._go("ground")
		h.mover.floor_kind = "limb"
		h.mover.floor_limb = l
		h.position = h.mover.pos
		await _wait(0.2)
		await _press("s_hang")
		await _wait(0.8)
		t._check(h.mover.state == "hang", "he hangs by the tail")
		for i in 1500:
			await t.get_tree().process_frame
			var q := h._silent_prey()
			if q and not q.drop: # right below him
				break
		# the others look away: what nobody sees, nobody may notice
		var under: SliceDemon = h._silent_prey().get("d")
		_look(under, false)
		t._check(under and lv.witnesses(under).is_empty(), "nobody is looking his way")
		Input.action_press("s_interact")
		for i in 60 * 2:
			await t.get_tree().process_frame
			_look(under, false)
			if i == 3:
				Input.action_release("s_interact")
		t._check(h.kills == kills + 1, "the guard below dies at %s" % b)
		# in this camp, that is: at the last one a patrol may since have found the body
		var awake := 0
		for o in lv.demons:
			if is_instance_valid(o) and not o.dead and not o.state in ["dormant", "guard", "return", "suspect"] and o.position.distance_to(b) < 25.0:
				awake += 1
				print("    awake: %s %s, knows of %.1v" % [o.kind, o.state, o.known])
		t._check(awake == 0, "and nobody noticed (%d awake)" % awake)
		await _press("s_hang")
		await _wait(0.6)


func _bough(p: Vector3) -> SliceWorld.Limb:
	var best: SliceWorld.Limb = null
	var least := 1.2
	for k in lv.world.limbs:
		for l: SliceWorld.Limb in lv.world.limbs[k]:
			var far := l.at(l.length * 0.5).distance_to(p)
			if absf(l.dir.y) < 0.75 and far < least:
				least = far
				best = l
	return best


func _swing() -> void:
	var l := _bough(lv.over_beat[1])
	await _stand()
	h.mover.pos = l.at(l.length * 0.5) + Vector3(0, l.r(l.length * 0.5), 0)
	h.mover.floor_kind = "limb"
	h.mover.floor_limb = l
	h.position = h.mover.pos
	await _wait(0.1)
	await _press("s_hang")
	var wide := 0.0
	for i in 240:
		var a := "s_right" if i % 100 < 50 else "s_left"
		Input.action_press(a)
		Input.action_release("s_left" if a == "s_right" else "s_right")
		await t.get_tree().process_frame
		wide = maxf(wide, Vector2(h.position.x - h.mover.bough.p.x, h.position.z - h.mover.bough.p.z).length() if h.mover.state == "hang" else 0.0)
	t._check(wide > 0.6, "he swings to and fro (%.1f m)" % wide)
	Input.action_release("s_left")
	Input.action_release("s_right")
	await _press("s_jump")
	t._check(h.mover.state == "air", "and flings himself off")
	await _wait(2.0)


func _dodge_out() -> void:
	await _stand()
	_foe(Vector3(0, 0, 5))
	h.dodge_cd = 0.0
	await _press("s_heavy")
	await _press("s_dodge")
	t._check(h.dodge_t > 0.0 and not h.attacking(), "a dodge breaks off any blow")
	await _wait(0.8)


## Every kind of rakshasa comes for him in his own way, and lands his blow.
func _kinds() -> void:
	for k in ["grunt", "scout", "bruiser", "archer", "spy", "captain", "stalker"]:
		await _stand()
		var d := _foe(Vector3(0, 0, 11), 500.0)
		d.queue_free()
		lv.demons.clear()
		d = lv._spawn(k, Vector3(0, 0, 11), "test", false)
		d.visible = true
		d.state = "chase"
		d.cd = 0.0
		var nearest := 99.0
		var hurt := false
		for i in 60 * 7:
			h.hp = maxf(h.hp, 50.0)
			var was := h.hp
			await t.get_tree().process_frame
			nearest = minf(nearest, d.position.distance_to(h.position))
			hurt = hurt or h.hp < was
		t._check(hurt, "a %s comes and strikes him (nearest %.1f m)" % [k, nearest])
		if k in ["archer", "spy"] and not SliceRakshasa.old:
			t._check(nearest > 3.5, "and the %s keeps his distance" % k)
		# a heavy one shrugs off a light blow, the others do not
		d._set_state("chase")
		d.take_hit(5.0, h.position)
		t._check((d.state == "chase") == d.heavy(), "a light blow %s a %s" % ["does not stop" if d.heavy() else "stops", k])
		d.take_hit(9999.0, h.position)
		await _wait(0.2)
		t._check(d.dead, "and he can be killed")


## Hammering the button loses against one press at the flash; one honest press too early does not cost him the next blow.
func _hammered() -> void:
	SliceDemon.doubles = 0.0
	for n in [1, 5, 10]:
		for every in [7, 11, 17]: # frames from one press to the next
			var met := 0
			for k in 8:
				var d := await _one_blow(n)
				for i in 240:
					await t.get_tree().process_frame
					if (i + k * 3) % every == 0:
						Input.action_press("s_parry")
					elif (i + k * 3) % every == 3:
						Input.action_release("s_parry")
					if d.state in ["opened", "recover"]:
						met += int(d.state == "opened")
						break
				Input.action_release("s_parry")
			t._check(met >= 7 if n == 1 else met <= 2, "timing %d, hammering every %.2f s: %d of 8 turned aside" % [n, every / 60.0, met])
	for n in [5, 10]:
		var d := await _one_blow(n)
		SliceDemon.doubles = 1.0 # he strikes twice
		var early := false
		var blow := 0
		var was := ""
		for i in 400:
			await t.get_tree().process_frame
			if d.state == "windup" and was != "windup":
				blow += 1
			was = d.state
			if d.state == "windup" and not h.parry.waiting():
				if blow == 1 and not early and d._windup() - d.st_t <= SliceDifficulty.of("parry") + 0.06:
					early = true
					h.parry.press()
				elif blow == 2 and d._glinted:
					h.parry.press()
			if d.state in ["opened", "recover"] and blow >= 2:
				break
		t._check(early and blow == 2 and h.parry.count == 1, "timing %d: a press too early for the first blow, and the second is still parried (%d blows, %d)" % [n, blow, h.parry.count])
		SliceDemon.doubles = 0.0
	SliceDifficulty.level = 1


func _one_blow(timing: int) -> SliceDemon:
	SliceDifficulty.level = 1
	SliceDifficulty.timing = timing
	await _stand()
	h.parry = SliceParry.new(h)
	var d := _foe(Vector3(0, 0, 4.7))
	h.facing = 0.0
	d.cd = 0.0
	return d


## Arrows and stones flash on their way and have the same room as a weapon.
func _parry_bolts() -> void:
	for n in [1, 5, 10]:
		for how in ["arrow", "stone"]:
			for when in ["flash", "too early"]:
				if n == 1 and when == "too early":
					continue
				await _one_blow(n)
				lv.demons[0].cd = 99.0
				lv.demons[0].position = Vector3(0, lv.height_at(0, 30), 30.0)
				var from := h.position + Vector3(0, 1.4, 14.0)
				if how == "arrow":
					lv.loose_arrow(from, h.position + Vector3(0, 0.95, 0), 11.0)
				else:
					lv.throw_stone(from, h.position + Vector3(0, 0.95, 0), 11.0)
				var b: Dictionary = lv.bolts.back()
				var asked := false
				var left := 0.0
				for i in 120:
					await t.get_tree().process_frame
					if not b in lv.bolts or b.has("back"):
						break
					var eta: float = (b.node.global_position.distance_to(h.position + Vector3(0, 1.0, 0)) - SliceParry.REACH) / b.speed
					if not asked and (b.has("flashed") if when == "flash" else eta <= SliceDifficulty.of("parry") + 0.07):
						asked = true
						left = eta
						h.parry.press()
				t._check(asked and h.parry.count == int(when == "flash"), "timing %d: %s, pressed %s, %.2f s before: %s" % [n, how, when, left, "flies back" if h.parry.count else "not turned aside"])
				await _wait(0.4)
	SliceDifficulty.level = 1
