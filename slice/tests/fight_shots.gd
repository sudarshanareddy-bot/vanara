extends "res://slice/tests/move_shots.gd"
## Films every weapon and the tail hang through the real buttons.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-fight scene=gada|heavy|spear|sling|tree|finish|hang|swing|drop|boss [near] [stills] [size=640x400]
## "near": a camera close beside him instead of the game's own.

var look_at_side := Vector3(-0.35, 0.28, -1.0).normalized() ## where the near camera stands
var far_off := 4.6
var foe: SliceDemon ## he is in the picture too
var watch := Vector3.ZERO ## a fixed place to look at


func _ready() -> void:
	if "near" in OS.get_cmdline_user_args():
		var main := get_parent()
		main.level.apply_quality(0)
		main.level.meadow.visible = false
		main.hud.hide()
		(main.level.get_node("Sun") as DirectionalLight3D).directional_shadow_max_distance = 9.0
		get_viewport().scaling_3d_scale = 1.0
	if "quick" in OS.get_cmdline_user_args(): # the game's own camera, but only the near jungle
		var main := get_parent()
		main.level.apply_quality(0)
		main.level.meadow.visible = false
		main.level.cam.far = 24.0
		(main.level.get_node("Sun") as DirectionalLight3D).directional_shadow_max_distance = 16.0
		get_viewport().scaling_3d_scale = 1.0
	if "clip" in OS.get_cmdline_user_args(): # to show to people
		var main := get_parent()
		main.level.apply_quality(1)
		main.level.cam.far = 70.0
	super()


## Nothing of the hud or of the playground's own signs in the picture: scene=tidy,<others>
func _tidy() -> void:
	get_tree().node_added.connect(func(nd: Node): # no damage numbers, no hovering marks
		if nd is Label3D or nd is Sprite3D:
			nd.set_deferred("visible", false))
	get_parent().hud.visible = false
	for c in lv.get_children():
		if c is SlicePlayground:
			c._row.visible = false
			c.set_process(false)
			c.spots.visible = false


func _foe(p: Vector3, hp := 400.0, still := true) -> SliceDemon:
	var d := lv._spawn("grunt", p, "film", false)
	d.visible = true
	d.state = "chase"
	d.max_hp = hp
	d.hp = hp
	d.cd = 999.0 if still else 0.5
	return d


func _clear() -> void:
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()


func _spot(at := Vector3(0, 0, 3)) -> void:
	_clear()
	h.mover.pos = at
	h.mover._go("ground")
	h.mover.floor_kind = "land"
	h.mover.floor_limb = null
	await _at(at)
	h.facing = PI * 0.25
	look_at_side = Vector3(-0.35, 0.28, -1.0).normalized()
	h.bhakti = 60.0


func _press(a: String, frames := 1, d := Vector3.ZERO) -> void:
	# sent as an event: a press made after a frame was drawn would come too late
	for down in [true, false]:
		var ev := InputEventAction.new()
		ev.action = a
		ev.pressed = down
		Input.parse_input_event(ev)
		if down:
			for i in frames:
				await _frame(d)


func _process(_dt: float) -> void:
	if "solo" in OS.get_cmdline_user_args() and lv: # no friends in the picture
		for n in lv.find_children("*", "Node3D", true, false):
			if n is SliceVanara:
				n.visible = false
	if "near" in OS.get_cmdline_user_args() and lv and lv.mode == "play":
		var f := h.position + Vector3(0, 1.0, 0)
		if h.mover.state == "hang":
			f = h.mover.bough.p + Vector3(0, -1.4, 0)
		var side := look_at_side
		if h.takedown or not h.finishing.is_empty():
			f = h.position + Vector3(0, 1.0, 0) if h.mover.state != "hang" else f
		if watch != Vector3.ZERO:
			f = watch
		elif is_instance_valid(foe):
			f = (f + foe.position + Vector3(0, foe.tall() * 0.5, 0)) * 0.5
		lv.cam.global_position = f + side * far_off
		lv.cam.look_at(f)
		lv.cam.fov = 45.0
		lv.cam.far = 26.0 if watch != Vector3.ZERO or foe else 11.0 # only what is around him, so that it films quickly


func _gada() -> void:
	await _spot()
	_foe(Vector3(1.6, 0, 4.6))
	await _wait(0.2)
	for i in 4:
		await _press("s_attack", 2)
		await _wait(0.24)
	await _wait(0.6)


## Every blow of the gada, one after the other, against men who stand still.
## at=<degrees round him>: where the near camera stands; blows=four,over,turn,rise,rush,dive
func _mace() -> void:
	var at := 90.0
	var which := "four,over,turn,rise,rush,dive"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("at="):
			at = float(a.substr(3))
		if a.begins_with("blows="):
			which = a.substr(6)
	for one in which.split(","):
		await _spot(Vector3(0, 0, 3))
		seed(3)
		far_off = 5.2
		var way := Vector3(sin(PI * 0.25), 0, cos(PI * 0.25))
		look_at_side = (way.rotated(Vector3.UP, deg_to_rad(at)) + Vector3(0, 0.22, 0)).normalized()
		foe = _foe(h.position + way * (5.0 if one in ["rush", "dive"] else 2.3), 900.0)
		h.facing = PI * 0.25
		await _wait(0.35)
		print("frame %d: %s" % [n, one])
		match one:
			"four":
				for i in 4:
					await _press("s_attack", 2)
					await _wait(0.27)
				await _wait(0.9)
			"over":
				await _press("s_heavy", 2)
				await _wait(1.4)
			"turn", "rise":
				for i in (1 if one == "turn" else 2):
					await _press("s_attack", 2)
					await _wait(0.2)
				await _press("s_heavy", 2)
				await _wait(1.2)
			"rush":
				await _press("s_dodge", 2)
				await _wait(0.12)
				await _press("s_attack", 2)
				await _wait(1.1)
			"dive":
				await _press("s_jump", 2)
				await _wait(0.3)
				await _press("s_attack", 2)
				await _wait(1.5)



## The small ones: a dodge, a double jump, an arrow, the rally cry, Garuda's feather.
func _extras() -> void:
	await _spot()
	await _wait(0.3)
	var way := Vector3(1, 0, 0)
	for d in [way, -way]:
		print("frame %d: dodge" % n)
		await _press("s_dodge", 2, d)
		await _wait(0.9)
	print("frame %d: jump" % n)
	await _press("s_jump", 2)
	await _wait(0.25)
	await _press("s_jump", 2)
	await _wait(1.0)
	_foe(h.position + Vector3(4, 0, 4))
	h.arrows = 9
	h.equip("bow")
	print("frame %d: arrow" % n)
	await _press("s_attack", 2)
	await _wait(0.5)
	lv.hero_shot(h.position + Vector3(0, 1.4, 0), h.position + Vector3(6, 1.0, 6), SliceMoves.M.b2.merged({"charge": 1.0}))
	await _wait(0.8)
	print("frame %d: rally" % n)
	h.equip("gada")
	lv.allies.rally()
	SliceBlaze.at(lv, h.position, 2.4, false) # also when nobody is with him here
	await _wait(0.7)
	print("frame %d: feather" % n)
	h.feather()
	await _wait(0.9)


## One warrior strikes, Angada turns it aside and finishes him.
func _parry() -> void:
	await _spot()
	look_at_side = Vector3(0.95, 0.22, -0.5).normalized()
	far_off = 4.4
	foe = _foe(Vector3(1.5, 0, 4.7), 90.0, false)
	h.facing = PI * 0.25
	await _robot(3.5)


## What a parry does to an arrow, a scout, and a big one with somebody beside him.
func _kinds() -> void:
	SliceDemon.doubles = 0.0
	for a in [["archer", Vector3(-0.6, 0, 11.5), 2.6], ["scout", Vector3(1.2, 0, 7.0), 2.4], ["bruiser", Vector3(0.6, 0, 6.4), 3.4]]:
		await _spot()
		seed(5)
		var d := lv._spawn(a[0], a[1], "film", false)
		d.visible = true
		d.state = "chase"
		d.cd = 0.1
		if a[0] == "bruiser":
			_foe(Vector3(-1.6, 0, 6.0), 58.0)
		h.parry = SliceParry.new(h)
		var pressed := 0
		for i in int(a[2] * 24):
			var due := is_instance_valid(d) and d.state == "windup" and d.parries() and d._windup() - d.st_t < 0.13
			due = due or lv.bolts.any(func(q): return not q.has("back") and q.node.global_position.distance_to(h.position) < 6.0)
			if due and pressed < i - 14:
				pressed = i
				print("%s frame %d: parry" % [a[0], n])
				await _press("s_parry", 1)
			else:
				await _frame(Vector3.ZERO)
		print("%s: parried %d, hp %d, he %s" % [a[0], h.parry.count, h.hp, d.state if is_instance_valid(d) else "gone"])


## A camp under the trees: the lookout's beam, and Angada above them.
func _watch() -> void:
	await _spot()
	var best: SliceWorld.Perch = null
	for p: SliceWorld.Perch in lv.world.perches:
		var high := p.top.y - p.foot.y
		if high > 3.5 and high < 8.0 and p.gives() and p.foot.length() < 60.0 and (best == null or p.foot.length() < best.foot.length()):
			best = p
	h.mover.pos = best.top
	h.mover.floor_kind = "perch"
	h.mover.perch = best
	h.position = best.top
	for i in 3:
		var q := best.foot + Vector3(-3.0 + i * 3.5, 0, 6.5 + i % 2)
		q.y = lv.height_at(q.x, q.z)
		var d := lv._spawn("grunt", q, "film", false)
		d.home = q
		d.stand_guard()
		if i == 1:
			lv.treewatch.lookout(d)
			d.st_t = 4.0
	for i in 24 * 6:
		await _frame(Vector3.ZERO)


## The special ones, each met with its own answer (slice/ranks.gd). who=shield,captain,stalker,ward
func _ranks() -> void:
	SliceDemon.doubles = 0.0
	lv.set_meta("tier", 0.5)
	var who := ["shield", "captain", "stalker", "ward"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("who="):
			who = Array(a.substr(4).split(","))
	for k in who:
		folder = "rank_" + k
		DirAccess.make_dir_recursive_absolute("res://shots/moves/" + folder)
		await _spot()
		n = 0
		seed(5)
		h.max_hp = 500.0
		h.hp = 500.0
		h.parry = SliceParry.new(h)
		h.facing = 0.0
		print("%s from frame %d" % [k, n])
		var from := {"shield": Vector3(0.3, 0, 7), "captain": Vector3(0.3, 0, 8), "stalker": Vector3(0.6, 0, 9), "ward": Vector3(0.4, 0, 8)}
		var d := lv._spawn("grunt" if k == "ward" else k, from[k], "film", false)
		var more: Array[SliceDemon] = [d]
		if k == "captain":
			more.append(lv._spawn("grunt", Vector3(-3, 0, 9), "film", false))
			more.append(lv._spawn("grunt", Vector3(3.4, 0, 9.5), "film", false))
		elif k == "ward":
			more.append(lv._spawn("spy", Vector3(-1.5, 0, 13), "film", false))
		for m in more:
			m.visible = true
			m.state = "chase"
			m.cd = 0.4 if m == d else 2.0
		var pressed := -20
		for i in int(24 * {"shield": 6.5, "captain": 9.0, "stalker": 4.5, "ward": 7.0}[k]):
			var near: SliceDemon = null
			var due := false
			for m in lv.demons:
				if is_instance_valid(m) and not m.dead:
					due = due or m.state == "windup" and m.parries() and m._windup() - m.st_t < 0.13 and m.position.distance_to(h.position) < 3.5
					if near == null or m.position.distance_to(h.position) < near.position.distance_to(h.position):
						near = m
			if near == null:
				await _frame(Vector3.ZERO)
				continue
			var to := ((near.position - h.position) * Vector3(1, 0, 1)).normalized()
			var by := near.position.distance_to(h.position)
			if k == "stalker" and near.pouncing and near.st_t < 0.1:
				await _press("s_dodge", 1, to.cross(Vector3.UP))
			elif due and pressed < i - 12 and k != "shield":
				pressed = i
				await _press("s_parry", 1)
			elif k == "shield" and i % 26 == 25 and by < 3.4:
				await _press("s_attack" if i < 70 else "s_heavy", 1, to)
			elif k != "shield" and i % 12 == 0 and by < 2.8 and near.state in ["opened", "recover", "dazed"]:
				await _press("s_attack", 1, to)
			elif k == "ward" and i % 12 == 0 and by < 2.8 and i < 110:
				await _press("s_attack", 1, to)
			else:
				await _frame(Vector3.ZERO)


## Four of them, and he goes from one to the next without a pause.
func _chain() -> void:
	await _spot()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("seed="): # the same fight again
			seed(int(a.substr(5)))
	for p in [Vector3(0.9, 0, 5.2), Vector3(-2.4, 0, 5.4), Vector3(-3.4, 0, 2.2), Vector3(-1.6, 0, 8.4)]:
		_foe(p, 90.0, false)
	var secs := 11.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("secs="):
			secs = float(a.substr(5))
		if a.begins_with("sky="): # sky=night/clear: the same fight under another sky
			var q := a.substr(4).split("/")
			lv.plan.d.sky = {"time": q[0], "weather": q[1], "changes": []}
			lv.weather.show_now(q[0], q[1])
		if a == "fire": # a camp fire beside them, to see its light and the shadows it throws
			var at := h.position + Vector3(3.0, 0, 4.4)
			at.y = lv.height_at(at.x, at.z)
			var f := SliceFx.fire(1.1)
			f.position = at
			lv.add_child(f)
			for i in 4:
				var log_ := MeshInstance3D.new()
				var m := CylinderMesh.new()
				m.top_radius = 0.09
				m.bottom_radius = 0.11
				m.height = 1.3
				log_.mesh = m
				var mat := StandardMaterial3D.new()
				mat.albedo_color = Color(0.16, 0.10, 0.07)
				log_.material_override = mat
				log_.position = at + Vector3(0, 0.14, 0)
				log_.rotation = Vector3(PI * 0.5 - 0.18, i * 0.8, 0)
				lv.add_child(log_)
	await _robot(secs)


## Plays as a good player would: parries what comes, answers, finishes, goes on.
func _robot(secs: float) -> void:
	var strikes := 0
	for i in int(secs * fps):
		var free := h.finishing.is_empty() or h.finished()
		var near: SliceDemon = null
		var due := false
		for d in lv.demons:
			if not is_instance_valid(d) or d.dead:
				continue
			due = due or d.state == "windup" and d.parries() and d._windup() - d.st_t < 0.13 and d.position.distance_to(h.position) < 3.2
			if near == null or d.position.distance_to(h.position) < near.position.distance_to(h.position):
				near = d
		if near == null:
			await _frame(Vector3.ZERO)
			continue
		var to := ((near.position - h.position) * Vector3(1, 0, 1)).normalized()
		if free and due and not h.parry.waiting():
			print("frame %d: parry" % n)
			await _press("s_parry", 1)
		elif h._stunned() and h.finishing.is_empty() and not h.parry.waiting() and (h._stunned().state == "stunned" or h.parry.count % 2 == 1):
			print("frame %d: finish" % n)
			await _press("s_interact", 1)
			if "dbg" in OS.get_cmdline_user_args():
				print("   after: fin ", h.finishing, " move ", h.move_id, " act ", h.action, " foe ", h._stunned(), " t ", h.parry.t, " in ", h.input_enabled, " scale ", Engine.time_scale, " gather ", h.gather, " tip ", lv.tip)
		elif free and not h.parry.waiting() and (h.parry.counter > 0.0 or i > 34 * fps / 24) and (not h.attacking() or h.finished()) and near.position.distance_to(h.position) < 6.0:
			strikes += 1
			print("frame %d: strike" % n)
			await _press("s_heavy" if h.parry.counter > 0.0 and strikes % 2 == 0 else "s_attack", 1, to)
		else:
			await _frame(Vector3.ZERO)


func _ash() -> void: # how the dead go
	await _spot()
	var d := _foe(Vector3(2.0, 0, 5.0), 10.0)
	await _press("s_attack", 2)
	await _wait(0.5)
	if is_instance_valid(d) and d.state != "dead":
		d.die(Vector3(0.7, 0, 0.7))
	await _wait(2.4)


func _heavy() -> void:
	await _spot()
	_foe(Vector3(1.6, 0, 4.6))
	_foe(Vector3(0.3, 0, 5.2))
	await _press("s_attack", 2)
	await _press("s_heavy", 2)
	await _wait(1.0)
	await _press("s_attack", 2)
	await _wait(0.2)
	await _press("s_attack", 2)
	await _press("s_heavy", 2)
	await _wait(1.3)
	await _press("s_heavy", 26)
	await _wait(0.9)


func _spear() -> void:
	await _spot()
	h.equip("spear")
	_foe(Vector3(1.9, 0, 4.9))
	await _wait(0.4)
	for i in 3:
		await _press("s_attack", 2)
		await _wait(0.26)
	await _wait(0.5)
	await _press("s_attack", 2)
	await _press("s_heavy", 2)
	await _wait(0.8)
	await _press("s_heavy", 12)
	await _wait(1.0)


func _sling() -> void:
	await _spot()
	h.equip("sling")
	_foe(Vector3(5.5, 0, 8.6))
	await _wait(0.4)
	for i in 2:
		await _press("s_attack", 2)
		await _wait(0.4)
	await _press("s_heavy", 28)
	await _wait(0.9)


func _tree() -> void:
	await _spot(Vector3(3.0, 0, 11.6))
	_foe(Vector3(1.0, 0, 15.5))
	_foe(Vector3(3.0, 0, 15.8))
	await _wait(0.2)
	await _press("s_interact", 2)
	await _wait(1.0)
	await _hold(Vector3(-0.4, 0, 1), 0.4)
	await _press("s_attack", 2)
	await _wait(0.6)
	await _press("s_attack", 2)
	await _wait(1.0)
	await _press("s_heavy", 6)
	await _wait(1.0)


func _finish() -> void:
	for w in ["gada", "gada", "spear", "sling"]:
		await _spot()
		h.equip(w)
		var d := _foe(Vector3(1.6, 0, 4.8), 46.0)
		await _wait(0.15)
		d.take_hit(35.0, h.position)
		await _wait(0.3)
		await _press("s_interact", 2)
		await _wait(1.4)


## A branch to hang from, with somebody walking below it.
func _bough_near(p: Vector3) -> Dictionary:
	var best := {}
	var least := INF
	for k in lv.world.limbs:
		for l: SliceWorld.Limb in lv.world.limbs[k]:
			if absf(l.dir.y) > 0.5 or l.length < 0.7 or l.r(0.3) < 0.08:
				continue
			var q := l.at(l.length * 0.5)
			var far := Vector2(q.x - p.x, q.z - p.z).length()
			var up := q.y - lv.height_at(q.x, q.z)
			if up < 3.3 or up > 4.6:
				continue
			if far < least and h.mover._room_to_hang(q, l.r(l.length * 0.5)):
				least = far
				best = {"p": q, "limb": l}
	return best


func _on_bough(p: Vector3) -> Dictionary:
	var b := _bough_near(p)
	var l: SliceWorld.Limb = b.limb
	# filmed from the side away from the trunk
	var root := l
	while root.prev:
		root = root.prev
	look_at_side = ((b.p - root.a) * Vector3(1, 0, 1)).normalized().rotated(Vector3.UP, 0.7) + Vector3(0, 0.12, 0)
	h.mover.pos = b.p + Vector3(0, l.r(l.length * 0.5), 0)
	h.mover._go("ground")
	h.mover.floor_kind = "land"
	h.mover.floor_limb = null
	h.mover.floor_kind = "limb"
	h.mover.floor_limb = l
	h.position = h.mover.pos
	h._shown = h.position
	lv.snap_camera()
	print("bough ", b.p, " above ground ", b.p.y - lv.height_at(b.p.x, b.p.z), " kind ", l.tree.get("kind"))
	return b


func _hang() -> void:
	_clear()
	var where := Vector3(18, 0, 50)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("at="):
			var q := a.substr(3).split(",")
			where = Vector3(float(q[0]), 0, float(q[1]))
	var b := _on_bough(where)
	var d := _foe(b.p + Vector3(0.7, 0, 0.5), 46.0)
	d.beat = []
	d.state = "guard"
	d.home = d.position
	await _wait(0.5)
	await _press("s_hang", 2)
	await _wait(1.0)
	await _press("s_interact", 2)
	await _wait(2.2)
	await _press("s_hang", 2)
	await _wait(0.8)


var _turned := 0.0

func _swing() -> void:
	_clear()
	var where := Vector3(18, 0, 50)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("at="):
			var q := a.substr(3).split(",")
			where = Vector3(float(q[0]), 0, float(q[1]))
		if a.begins_with("far="):
			far_off = float(a.substr(4))
		if a.begins_with("turn="):
			_turned = float(a.substr(5))
	var b := _on_bough(where)
	look_at_side = look_at_side.rotated(Vector3.UP, _turned)
	await _wait(0.2)
	await _press("s_hang", 2)
	await _wait(0.5)
	for i in 3:
		await _hold(Vector3(1, 0, 0.3), 0.5)
		await _hold(Vector3(-1, 0, -0.3), 0.55)
	await _hold(Vector3(1, 0, 0.3), 0.45)
	await _leap(Vector3(1, 0, 0.3))
	await _hold(Vector3(1, 0, 0.3), 1.2)


func _drop() -> void:
	_clear()
	var l := _tree_near(Vector3(-8.5, 0, 18.0))
	while not l.nexts.is_empty():
		l = l.nexts[0]
	h.mover.pos = l.b
	h.mover._stand()
	h.position = h.mover.pos
	lv.snap_camera()
	var d := _foe(l.b + Vector3(1.0, 0, 1.2), 46.0)
	d.beat = []
	d.state = "guard"
	await _wait(0.5)
	await _press("s_interact", 2)
	await _wait(2.2)


## A real fight against the first camp, no help from the script but the buttons.
func _brawl() -> void:
	await _at(Vector3(0, 0, 21))
	h.max_hp = 400.0
	h.hp = 400.0
	var t := 0
	while t < 260:
		var foe: SliceDemon = null
		for d in lv.demons:
			if is_instance_valid(d) and not d.dead and d.group == "a1" and (foe == null or d.position.distance_to(h.position) < foe.position.distance_to(h.position)):
				foe = d
		if foe == null:
			break
		var to := foe.position - h.position
		if foe.state == "stunned" and to.length() < 3.0:
			await _press("s_interact", 2)
			t += 2
		elif to.length() > 3.2:
			await _frame((to * Vector3(1, 0, 1)).normalized())
			t += 1
		else:
			await _press("s_heavy" if t % 7 == 0 else "s_attack", 2, (to * Vector3(1, 0, 1)).normalized())
			t += 2
	await _wait(1.0)
	print("brawl: hp ", h.hp, " kills ", h.kills)


## What hangs over the guards' beats, in words.
func _boughs() -> void:
	for b in lv.over_beat:
		var near := _bough_near(b)
		print("bough planned ", b, "  found ", near.get("p", "none"), " up ", near.p.y - lv.height_at(near.p.x, near.p.z) if near else 0.0)


## The takedown as the player meets it: a guard on his beat, the game's own camera.
func _beat() -> void:
	var which := 1 if "second" in OS.get_cmdline_user_args() else (2 if "third" in OS.get_cmdline_user_args() else 0)
	for a in OS.get_cmdline_user_args(): # or bough=3, any of them
		if a.begins_with("bough="):
			which = int(a.substr(6))
	print("boughs over beats: ", lv.over_beat)
	var b := _on_bough(lv.over_beat[which])
	await _wait(0.6)
	await _press("s_hang", 2)
	await _wait(0.8)
	var drew := step
	for i in 400:
		step = maxi(24, drew) # waiting for him: a picture now and then
		await _frame(Vector3.ZERO)
		var q := h._silent_prey()
		if q and not q.drop:
			print("bough: within reach after %.1f s" % (i / 24.0))
			break
	step = drew
	await _press("s_interact", 2)
	await _wait(2.0)
	print("bough: camp awake ", lv._live_demons(), " kills ", h.kills)


## The camp comes at him and he only stands there: do they surround him, how hard do they hit?
func _crowd() -> void:
	await _at(Vector3(0, 0, 87) if "second" in OS.get_cmdline_user_args() else Vector3(0, 0, 21))
	h.max_hp = 1000.0
	h.hp = 1000.0
	var was := {}
	for i in 200:
		await _frame(Vector3.ZERO)
		if "tell" in OS.get_cmdline_user_args():
			for d in lv.demons:
				if is_instance_valid(d) and d.state != "guard" and was.get(d) != d.state:
					was[d] = d.state
					print("%d %s %s at %.1f, hp %d" % [i, d.kind, d.state, d.position.distance_to(h.position), h.hp])
		if i % 25 == 0:
			var angles := []
			for d in lv.demons:
				if is_instance_valid(d) and d.group == "a1" and not d.dead:
					var o: Vector3 = d.position - h.position
					angles.append("%d°/%.1f/%s" % [rad_to_deg(atan2(o.x, o.z)), o.length(), d.state])
			print("brawl crowd ", i, " hp ", h.hp, " ", angles)


## One of each new rakshasa in the jungle, and each one's way of striking.
const LINE := {"scout": Vector3(3.5, 0, 6.4), "archer": Vector3(2.3, 0, 8.0), "grunt": Vector3(1.1, 0, 5.9),
	"brute": Vector3(0.1, 0, 9.0), "bruiser": Vector3(-1.5, 0, 6.6), "spy": Vector3(-3.4, 0, 6.8)}


func _lineup() -> void:
	await _spot(Vector3(1.0, 0, -4.5))
	h.facing = 0.0
	get_parent().hud.hide()
	if "gamecam" in OS.get_cmdline_user_args(): # the player sees them like this
		h.mover.pos = Vector3(0, 0, 9.5)
		h.position = h.mover.pos
		lv.snap_camera()
	watch = Vector3(0.1, 1.75, 7.0)
	look_at_side = Vector3(0.05, 0.12, -1.0).normalized()
	far_off = 7.6
	for k in LINE:
		var d := lv._spawn(k, LINE[k], "film", false)
		d.visible = true
		d.state = "dormant"
		d.facing = PI
		d.rotation.y = PI + LINE[k].x * 0.08
		d.anim.play(d.anim_names.idle)
		d.anim.advance(0.4 * LINE[k].x + 2.0)
	await _wait(0.9)
	if "cost" in OS.get_cmdline_user_args(): # what the six of them add to a picture
		var tris := []
		for on in [true, false]:
			for d in lv.demons:
				d.visible = on
			step = 1
			for i in 3:
				await _frame(Vector3.ZERO)
			tris.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
			tris.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		print("cost: triangles %d with them, %d without; draw calls %d and %d" % [tris[0], tris[2], tris[1], tris[3]])


## foe=scout|archer|grunt|bruiser|spy|brute: he fights, Angada stands still. "struck": at the end he is slain.
func _foes() -> void:
	for a in OS.get_cmdline_user_args():
		if not a.begins_with("foe="):
			continue
		for k in a.substr(4).split(","):
			folder = "foe_" + k # each kind has his own folder, so that several can be filmed at once
			DirAccess.make_dir_recursive_absolute("res://shots/moves/" + folder)
			await _spot(Vector3(0, 0, 3.0))
			n = 0
			h.max_hp = 4000.0
			h.hp = 4000.0
			var far := k in ["archer", "spy"]
			var d := lv._spawn(k, Vector3(2.0, 0, 11.0 if far else 7.0), "film", false)
			d.visible = true
			d.state = "chase"
			d.cd = 0.1
			look_at_side = Vector3(-0.55, 0.32, 0.1).normalized() if far else Vector3(0.9, 0.3, -0.75).normalized()
			var was := ""
			foe = d
			far_off = 9.0 if far else 6.5 if k == "brute" else 5.0
			for i in 24 * 7:
				if not is_instance_valid(d):
					break
				if d.state != was:
					was = d.state
					print("%s frame %d: %s %s, distance %.1f, hero %d" % [k, n, was, d.move_name, d.position.distance_to(h.position), h.hp])
				if "struck" in OS.get_cmdline_user_args(): # two light blows and the last one
					if i in [84, 98]:
						d.take_hit(6.0, h.position, 0.8)
					elif i == 114:
						d.take_hit(999.0, h.position, 1.6)
				await _frame(Vector3.ZERO)


## From the bank into the river, deep, and out again.
func _wade() -> void:
	_clear()
	var x := lv.plan.middle.x
	var z := 20.0
	while lv.world.height(x, z) > SliceWorld.WATER + 0.25 and x > lv.plan.middle.x - lv.plan.half.x - 60.0:
		x -= 0.25
	print("water's edge at ", Vector2(x, z), " land ", lv.world.height(x, z))
	await _at(Vector3(x + 2.0, lv.world.height(x + 2.0, z), z))
	h.mover.place(h.position)
	look_at_side = Vector3(0.75, 0.42, -0.8).normalized()
	far_off = 5.2
	await _hold(Vector3(-1, 0, 0.1), 3.0)
	await _hold(Vector3(1, 0, 0.6), 3.4)
	await _wait(0.5)


## A run over grass and trail, a stop, a jump and a roll.
## A brawl where the ground does not help: in the shallows, on a slope, under a
## tree, against a wall. scene=where on=water|slope|tree|wall every=4 [level=...]
func _where() -> void:
	var on := "water"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("on="):
			on = a.substr(3)
	var best := Vector3.INF
	var worth := -INF
	var from := h.position
	for i in range(-60, 61, 2):
		for j in range(-60, 61, 2):
			var x := from.x + i
			var z := from.z + j
			var y := lv.height_at(x, z)
			var tilt := Vector2(lv.height_at(x + 2, z) - lv.height_at(x - 2, z), lv.height_at(x, z + 2) - lv.height_at(x, z - 2)).length() / 4.0
			var here := Vector3(x, y, z)
			if lv.world.in_stone(here + Vector3(0, 0.8, 0)):
				continue
			var w := -0.02 * Vector2(i, j).length()
			match on:
				"water": w -= absf(y - (SliceCountry.WATER - 0.55)) * 4.0 + tilt * 3.0
				"slope": w += (tilt * 6.0 if tilt < 0.75 else -9.0) - (9.0 if y < SliceCountry.WATER + 0.3 else 0.0)
				"wall": w += (5.0 if lv.world.in_stone(here + Vector3(1.6, 0.8, 0)) else 0.0) - (9.0 if y < SliceCountry.WATER + 0.3 else 0.0)
				"tree":
					var b := _bough_near(here)
					w += (6.0 if b and Vector2(b.p.x - x, b.p.z - z).length() < 1.5 else 0.0) - (9.0 if y < SliceCountry.WATER + 0.3 else 0.0)
			if w > worth:
				worth = w
				best = here
	print("where: ", on, " at ", best, " worth ", worth)
	_clear()
	folder = "where_" + on
	DirAccess.make_dir_recursive_absolute("res://shots/moves/" + folder)
	await _at(best)
	h.max_hp = 9999.0
	h.hp = 9999.0
	var foes := []
	for i in 3:
		var p := best + Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * 3.4
		foes.append(_foe(Vector3(p.x, lv.height_at(p.x, p.z), p.z), 260.0, false))
	for t_ in 110:
		var foe: SliceDemon = null
		for d in foes:
			if is_instance_valid(d) and not d.dead and (foe == null or d.position.distance_to(h.position) < foe.position.distance_to(h.position)):
				foe = d
		if foe == null:
			break
		var to := (foe.position - h.position) * Vector3(1, 0, 1)
		if to.length() > 3.0:
			await _frame(to.normalized())
		else:
			await _press("s_dodge" if t_ % 11 == 5 else "s_heavy" if t_ % 7 == 0 else "s_attack", 2, to.normalized())
	await _wait(1.0)


func _steps() -> void:
	await _spot(Vector3(-1.5, 0, 0.0))
	look_at_side = Vector3(-0.9, 0.35, -0.35).normalized()
	far_off = 4.2
	await _hold(Vector3(0.1, 0, 1), 1.4)
	await _wait(0.5)
	await _hold(Vector3(0.9, 0, 0.4), 0.4)
	await _leap(Vector3(0.9, 0, 0.4))
	await _hold(Vector3(0.9, 0, 0.4), 1.2)
	await _press("s_dodge", 2, Vector3(0.9, 0, 0.4))
	await _wait(0.9)


## The gifts of the gods, one after another, as the game's camera would see them:
##   scene=gifts gods=vayu,ocean every=2 quick
func _gifts() -> void:
	var gods := SliceGifts.book().keys().filter(func(k): return k != "about")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("gods="):
			gods = Array(a.substr(5).split(","))
	var was := step
	var from := Vector3(-3.6, 3.4, -6.2)
	var eye := func():
		var c: Vector3 = Vector3(1.8, 1.0, 2.6) + _ground
		RenderingServer.camera_set_transform(lv.cam.get_camera_rid(), Transform3D(Basis(), _ground + from).looking_at(c, Vector3.UP))
		RenderingServer.camera_set_perspective(lv.cam.get_camera_rid(), 56.0, 0.05, 60.0)
	RenderingServer.frame_pre_draw.connect(eye)
	for g: String in gods:
		step = 100000
		await _spot()
		_ground = Vector3(0, lv.height_at(0, 3), 3)
		for q in [[2.2, 3.4], [3.6, 2.4], [1.4, 5.0]]:
			_foe(Vector3(q[0], 0, 3 + q[1]), 120.0)
		lv.gifts.clear()
		lv.gifts.have = [g]
		lv.gifts.at = 0
		lv.gifts.wait.clear()
		await _wait(0.5)
		folder = "gift_" + g
		DirAccess.make_dir_recursive_absolute("res://shots/moves/" + folder)
		n = 0
		step = was
		h.facing = 0.6
		if g == "vayu" and "air" in OS.get_cmdline_user_args():
			await _press("s_jump", 2)
			await _wait(0.2)
		lv.gifts.use(h)
		await _wait(1.6 if not g in ["ocean", "varuna"] else 4.6)
		if g in ["agni", "ashvins", "varuna"]:
			await _press("s_attack", 2)
			await _wait(1.0)
	RenderingServer.frame_pre_draw.disconnect(eye)


var _ground := Vector3.ZERO


## How the slain fall: on the flat, on steps, over an edge. scene=falls (level=blocky_kishkindha)
func _falls() -> void:
	var m: SliceSpan = null
	for q in lv.missions:
		if q is SliceSpan:
			m = q
	await _spot(m._along(3.0) - Vector3(0, m.d.high, 0) - m._side * 7.0)
	var set_ := [[m._along(4.6, 0, -0.8), -m._ahead * 5.0 + Vector3.UP * 2.0], [m._along(9.0, 0, -1.4), -m._side * 5.0 + Vector3.UP * 3.0], [m._along(1.0, 0, -3.2), -m._ahead * 4.0 + Vector3.UP * 3.0], [m._along(11.5, 0, -1.7), -m._side * 1.5]]
	watch = m._along(3.6, -2.0, -2.5)
	look_at_side = (-m._side * 1.0 + Vector3.UP * 0.35 - m._ahead * 0.25).normalized()
	far_off = 6.5
	var some := []
	for q in set_:
		var d := lv._spawn(SlicePlan.rakshasa(["warrior", "scout", "warrior", "archer"][some.size()]), q[0], "film", false)
		d.position = q[0]
		d.position.y = lv.world.floor_at(q[0] + Vector3(0, 0.5, 0), 0.5, false).y
		d.visible = true
		d.state = "chase"
		d.cd = 99.0
		some.append(d)
	await _wait(0.25)
	for i in some.size():
		some[i].die(set_[i][1])
		some[i].fly = set_[i][1]
	await _wait(3.4)


## He runs into what lies there, strikes it, and the wind takes the rest. scene=things
func _things() -> void:
	await _spot(Vector3(0, 0, 6))
	for q in [["pot", 0.1, 8.0], ["pot", 0.6, 8.3], ["stone", -0.2, 9.0], ["log", 0.2, 10.5], ["pot", 1.6, 12.0], ["pot", 2.0, 12.4], ["stone", 1.2, 12.6], ["boulder", 0.2, 14.0], ["pot", 0.0, 17.0], ["stone", 0.7, 17.4], ["firepot", -0.8, 17.2]]:
		lv.loose.lay(q[0], lv.ground([q[1], q[2]]))
	await _wait(0.5)
	for i in 28:
		await _frame(Vector3(0, 0, 1))
	h.facing = 0.9
	await _press("s_attack", 1, Vector3(1.5, 0, 0.9))
	await _wait(0.9)
	for i in 26:
		await _frame(Vector3(0.05, 0, 1))
	lv.gifts.grant("vayu", false)
	await _press("s_gift", 1, Vector3(0, 0, 1))
	await _wait(1.4)
	for th in lv.loose.all:
		print("THING ", th.kind, " ", th.state, " ", th.node.global_position)


## He prays at the altar of a god: he sits down, prays, stands up. scene=pray level=c1_14_armies
func _pray() -> void:
	for m in lv.missions:
		if m is SliceGiftStep:
			m.d.after = ""
			var at: Vector3 = lv.ground(m.d.area)
			await _spot(at + Vector3(-1.2, 0, -1.2))
			look_at_side = Vector3(-0.9, 0.3, 0.5).normalized()
			await _wait(0.6)
			await _press("s_interact", 24 * 4)
			await _wait(4.0)
			return


## His companions at their work, one after the other: every blow, then the call. Add "near".
func _friends() -> void:
	for who in ["hanuman", "jambavan", "chapala"]:
		await _spot(Vector3(0, 0, 3))
		h.max_hp = 9000.0
		h.hp = 9000.0
		lv.allies.clear()
		var a := lv.allies._new(who, Vector3(2.6, 0, 6.2))
		a._set_state("with")
		foe = _foe(Vector3(3.0, 0, 8.4), 4000.0)
		foe.hate(a.ward, 99.0)
		watch = Vector3(2.8, 1.1, 7.2)
		look_at_side = Vector3(1.0, 0.3, -0.25).normalized() # from the side, past Angada
		h.position = Vector3(-1.5, 0, 7.5)
		h.mover.pos = h.position
		await _wait(0.2)
		print("friends: ", who, " from step ", step)
		await _wait(5.0)
		a.called(foe)
		await _wait(2.2)
	lv.allies.clear()
