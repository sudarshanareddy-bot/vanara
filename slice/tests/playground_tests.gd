extends RefCounted
## The powers playground (level=playground part=playground): does X show and a click do, does each
## of the nine powers do what it says, and do the bands and the used things come back?
##   half=powers | half=spots | half=things | half=wave | half=sun | half=wings (pictures) | half=gallery (pictures, speed) | half=look (pictures) | half=mouse (real keys and a real mouse, with a screen) | half=film one=surya (many pictures of one power)

func run(t: Node, lv: SliceLevel) -> void:
	var g := lv.gifts as SlicePowers
	await t._frames(3)
	t._check(g != null and g.have.size() == 9 and not "kubera" in g.have, "nine powers are his, and Kubera's is gone")
	t._check(not lv.progress.going, "the playground keeps nothing of the journey")
	Engine.time_scale = 2.0
	var args := " ".join(OS.get_cmdline_user_args())
	if "half=mouse" in args:
		await _mouse(t, lv)
	elif "half=look" in args:
		await _look(t, lv)
	elif "half=film" in args:
		await _film(t, lv, args.get_slice("one=", 1).get_slice(" ", 0))
	elif "half=wave" in args:
		await _wave(t, lv)
	elif "half=sun" in args:
		await _sun(t, lv)
	elif "half=gallery" in args:
		await _gallery(t, lv)
	elif "half=wings" in args:
		await _wings(t, lv)
	elif "half=things" in args:
		await _things(t, lv)
	elif "half=spots" in args:
		await _spots(t, lv)
	else:
		await _powers(t, lv)
	Engine.time_scale = 1.0


func _wait(t: Node, lv: SliceLevel, secs: float) -> void:
	var until := lv.elapsed + secs
	while lv.elapsed < until:
		await t._frames(1)


func _put(t: Node, lv: SliceLevel, x: float, z: float) -> void:
	lv.gifts.clear()
	lv.loose.clear()
	lv.hero.mover.place(lv.ground([x, z]) + Vector3(0, 0.1, 0))
	lv.hero.position = lv.hero.mover.pos
	lv.hero.hp = lv.hero.max_hp
	await t._frames(4)


func _have(lv: SliceLevel, id: String) -> void:
	lv.gifts.at = SlicePlayground.ORDER.find(id)


## Nobody but those he wants: everyone else is taken away. They come where he says.
func _band(t: Node, lv: SliceLevel, kinds: Array, at: Array) -> Array:
	for d in lv.demons.duplicate():
		if is_instance_valid(d):
			lv.demons.erase(d)
			d.queue_free()
	var out := []
	for i in kinds.size():
		var d: SliceDemon = lv._spawn(kinds[i], lv.ground(at[i]), "test")
		d.wake()
		out.append(d)
	await _wait(t, lv, 1.0)
	for i in out.size():
		out[i].position = lv.ground(at[i])
	return out


func _press(t: Node, what: String, frames := 2) -> void:
	Input.action_press(what)
	await t._frames(frames)
	Input.action_release(what)
	await t._frames(3)


func _powers(t: Node, lv: SliceLevel) -> void:
	var g := lv.gifts as SlicePowers
	var h := lv.hero
	lv.playground.set_process(false) # nobody comes back while this is looked at
	lv.checkpoint = lv.ground([0, 20])
	await _put(t, lv, 0, 20)
	# X shows, a click does, and the click is no blow
	_have(lv, "agni")
	g.aim.fixed = lv.ground([0, 27])
	await _press(t, "s_gift")
	t._check(g.aim.on and g._balls.is_empty(), "X shows where the power will land, and does nothing yet")
	await _press(t, "s_attack")
	t._check(not g.aim.on and g._balls.size() == 1, "a click lets it go")
	t._check(not h.attacking(), "and that click is no blow")
	await _press(t, "s_gift")
	await _press(t, "s_heavy")
	t._check(not g.aim.on and not h.attacking(), "the right button puts it away, and is no blow")
	await _wait(t, lv, 1.0)
	# fire
	var foes := await _band(t, lv, ["grunt", "grunt"], [[0, 27], [1.4, 27.5]])
	foes[0].hp = 500.0
	g.aim.fixed = foes[0].position
	var had: float = foes[0].hp
	t._check(g.use(h), "the fireball flies")
	await _wait(t, lv, 1.2)
	t._check(foes[0].hp < had and g.has(foes[0], "fire"), "it hurts whom it hits, and he burns")
	g._kindle(h)
	t._check(g.burns > 10.0, "a held click sets the weapon alight")
	# light
	await _put(t, lv, 0, 20)
	foes = await _band(t, lv, ["grunt", "brute"], [[0, 27], [2, 28]])
	_have(lv, "surya")
	g.aim.fixed = foes[0].position
	had = foes[0].hp + foes[1].hp
	g.use(h)
	await _wait(t, lv, 0.4)
	t._check(foes.all(func(d): return d.state == "dazed"), "sunlight blinds, the heavy ones too")
	t._check(is_equal_approx(had, foes[0].hp + foes[1].hp), "and hurts nobody")
	# rain
	await _put(t, lv, 0, 20)
	foes = await _band(t, lv, ["grunt", "brute", "grunt"], [[0, 26], [2, 27], [9, 34]])
	_have(lv, "varuna")
	g.aim.fixed = foes[0].position
	g.use(h)
	await _wait(t, lv, 0.3)
	var was: Array = foes.map(func(d): return d.position)
	await _wait(t, lv, 2.5)
	t._check(foes[0].position.distance_to(was[0]) < 0.05 and foes[1].position.distance_to(was[1]) < 0.05, "who is in the mud stays where he stands")
	t._check(foes[2].position.distance_to(was[2]) > 0.3, "who stood outside the circle goes on")
	had = foes[0].hp
	g._blow(foes[0], 5.0, h.position)
	t._check(foes[0].hp < had and g.has(foes[0], "mud"), "he can be struck in the mud")
	await _wait(t, lv, 4.5)
	t._check(not g.has(foes[0], "mud") and not foes[0].seized and foes[0].anim.speed_scale > 0.0, "and it lets him go")
	await _put(t, lv, -40, 34)
	_have(lv, "varuna")
	var root: Dictionary = lv.pieces.of("pg_root")
	t._check(not lv.pieces.of("pg_basin").on and root.boxes.is_empty(), "basin, stream and root are dry")
	g.aim.fixed = lv.pieces.of("pg_basin").at
	g.use(h)
	await _wait(t, lv, 8.0)
	t._check(lv.pieces.of("pg_basin").on and lv.pieces.of("pg_bed").on, "rain fills the basin, and it runs over into the stream")
	t._check(root.on and not root.boxes.is_empty(), "the stream wakes the root")
	h.mover.place(root.at + root.steps[-1][0] + Vector3(0, 0.6, 0))
	await _wait(t, lv, 0.5)
	t._check(h.position.y > root.at.y + 2.4, "and it bears him")
	await _put(t, lv, -28, 62)
	g.aim.fixed = lv.ground([-28, 72])
	g.wait.clear()
	g.use(h)
	t._check(g._made.filter(func(m): return m.leaf).size() > 6, "on water leaves open that bear him")
	# stone
	await _put(t, lv, 0, 20)
	_have(lv, "vishvakarma")
	for i in 3:
		g.height = i
		g.aim.fixed = lv.ground([-3 + i * 3, 25])
		g.use(h)
		await _wait(t, lv, 0.8)
		t._check(absf(g.stones().back().box.y1 - lv.ground([-3 + i * 3, 25]).y - SlicePowers.HEIGHTS[i]) < 0.05, "the stone is %.1f metres high" % SlicePowers.HEIGHTS[i])
	g.aim.fixed = h.position
	g.height = 2
	g.use(h)
	await _wait(t, lv, 0.8)
	t._check(h.position.y > lv.ground([0, 20]).y + 3.3, "a stone under his feet lifts him")
	g.aim.fixed = lv.ground([5, 21])
	g.use(h)
	await _wait(t, lv, 1.6)
	t._check(g.stones().size() == SlicePowers.STONES, "of five stones the oldest falls")
	# the twin
	await _put(t, lv, 0, 20)
	foes = await _band(t, lv, ["grunt", "grunt"], [[6, 27], [7, 26]])
	_have(lv, "ashvins")
	g.aim.fixed = lv.ground([5, 24])
	had = foes[0].hp + foes[1].hp
	g.use(h)
	await _wait(t, lv, 5.0)
	t._check(foes.any(func(d): return is_instance_valid(d) and d.lured == g.twin), "they go for the twin")
	t._check(foes.any(func(d): return not is_instance_valid(d)) or foes[0].hp + foes[1].hp < had, "and he strikes them")
	t._check(g._own.visible, "the star stands over Angada's head")
	var there: Vector3 = g.twin.position
	g.use(h)
	t._check(h.position.distance_to(there) < 1.0, "X again: they change places")
	await _wait(t, lv, 18.0)
	t._check(g.twin == null and foes.all(func(d): return not is_instance_valid(d) or d.lured == null), "his time runs out")
	# wind
	await _put(t, lv, 0, 20)
	foes = await _band(t, lv, ["grunt"], [[0, 25]])
	_have(lv, "vayu")
	g.aim.fixed = foes[0].position
	var from: Vector3 = foes[0].position
	g.use(h)
	await _wait(t, lv, 0.8)
	t._check(foes[0].position.distance_to(from) > 1.5, "the wind carries him off")
	# the sea answers only by the sea
	_have(lv, "ocean")
	t._check(not g.use(h), "far from the sea the Ocean does not answer")
	await _put(t, lv, -38, 15)
	foes = await _band(t, lv, ["grunt", "grunt"], [[-46, 14], [-47, 17]])
	g.aim.fixed = lv.ground([-44, 15])
	had = foes[0].hp + foes[1].hp
	var stood := SliceCountry.WATER
	t._check(g.use(h), "on the beach it does")
	await _wait(t, lv, 1.0)
	t._check(SliceCountry.WATER < stood - 0.5, "the sea draws back")
	await _wait(t, lv, 5.0)
	t._check(foes.any(func(d): return not is_instance_valid(d) or d.dead) or foes[0].hp + foes[1].hp < had, "and comes in over them")
	t._check(is_equal_approx(SliceCountry.WATER, stood), "then it lies as before")
	# wings, at once
	await _put(t, lv, 0, 20)
	_have(lv, "garuda")
	await _press(t, "s_gift")
	t._check(g.wings > 0.0 and not g.aim.on, "the wings need no click")


func _spots(t: Node, lv: SliceLevel) -> void:
	var g := lv.gifts as SlicePowers
	var h := lv.hero
	var s := lv.playground.spots
	var smoke: Dictionary = s.of("pg_smoke")
	var boat: Dictionary = s.of("pg_boat")
	# lightning in the pool
	await _put(t, lv, -16, 12)
	_have(lv, "indra")
	var pool: Array = lv.demons.filter(func(d): return d.group == "pool")
	t._check(pool.size() == 4 and pool.all(func(d): return d.unaware()), "four guards stand in the pool and know nothing")
	g.aim.fixed = lv.ground([-16, 21])
	g.use(h)
	await t._frames(3)
	t._check(pool.all(func(d): return not is_instance_valid(d) or d.dead), "one stroke into the water, and all of them fall")
	# the cave
	await _put(t, lv, 1, 113)
	await _wait(t, lv, 2.0)
	t._check(lv.weather.time == "dark", "the cave is dark")
	_have(lv, "surya")
	s.of("pg_mirror2").yaw = PI / 2
	g.aim.fixed = lv.ground([6, 115])
	g.use(h)
	t._check(g._path.size() == 4, "the light goes over both mirrors")
	t._check(s.of("pg_sun").lit > 0.0, "and wakes the sun stone")
	await _put(t, lv, -5, 116)
	g.aim.fixed = lv.ground([-11, 115.6])
	g.use(h)
	await _wait(t, lv, 1.5)
	t._check(s.of("pg_veil").box == null, "the false wall goes in the light")
	await _put(t, lv, 0, 110)
	g.aim.fixed = lv.ground([3.5, 112])
	g.use(h)
	await _wait(t, lv, 1.5)
	t._check(s.of("pg_spring").clean > 0.9, "the black spring runs clear")
	# wind
	await _put(t, lv, -34, 136)
	_have(lv, "vayu")
	g.aim.fixed = lv.ground([-34, 142])
	g.use(h)
	await _wait(t, lv, 1.5)
	t._check(smoke.puffs.filter(func(q): return q.k < 0.1).size() > 25, "the wind clears the smoke")
	await _put(t, lv, -41, 144)
	g.aim.fixed = lv.ground([-44, 149])
	g.use(h)
	await _wait(t, lv, 2.5)
	t._check(s.of("pg_gate").up > 0.9, "the windmill turns and opens the gate")
	h.mover.place(boat.node.position + Vector3(0, 0.5, 0))
	h.position = h.mover.pos
	await t._frames(6)
	g.aim.fixed = h.position + Vector3(-6, 0, 0)
	g.use(h)
	await _wait(t, lv, 2.0)
	t._check(boat.k > 0.2 and s.aboard(boat, h.position), "the boat runs before the wind and takes him with it")
	# two plates
	await _put(t, lv, 18, 9)
	_have(lv, "ashvins")
	g.aim.fixed = lv.ground([23, 9])
	g.use(h)
	h.mover.place(lv.ground([13, 9]))
	h.position = h.mover.pos
	await _wait(t, lv, 3.0)
	t._check(s.of("pg_door").up > 0.9, "he on one plate and the twin on the other: the gate opens")
	# the boss
	var at := lv.plan.boss_at
	await _put(t, lv, at.x, at.z - 9.0)
	await _wait(t, lv, 1.5)
	t._check(lv.stage == "boss" and is_instance_valid(lv.boss), "the boss comes when he steps into the ring")
	await _wait(t, lv, 8.0)
	h.hp = h.max_hp
	_have(lv, "varuna")
	g.aim.fixed = lv.boss.position
	g.use(h)
	await t._frames(2)
	var stood: Vector3 = lv.boss.position
	await _wait(t, lv, 2.0)
	t._check(Vector2(lv.boss.position.x - stood.x, lv.boss.position.z - stood.z).length() < 0.05, "mud holds the boss by his feet")
	g.clear()
	_have(lv, "ashvins")
	g.aim.fixed = lv.boss.position + Vector3(2.5, 0, 0)
	var had: float = lv.boss.hp
	g.use(h)
	h.hp = h.max_hp
	await _wait(t, lv, 5.0)
	t._check(lv.boss.hp < had, "the twin strikes the boss")
	h.hp = h.max_hp
	for i in 12: # stage by stage
		h.hp = h.max_hp
		if lv.stage == "boss" and is_instance_valid(lv.boss):
			lv.boss.take_hit(99999.0, h.position, 1.0, "", 0.0)
		await _wait(t, lv, 1.6)
	t._check(lv.stage == "roam" and lv.mode == "play", "he falls, and the playground goes on")


func _things(t: Node, lv: SliceLevel) -> void:
	var h := lv.hero
	for camp in lv.plan.camps:
		t._check(lv._group_left(camp) == lv.plan.camps[camp].guards.size(), camp + ": the whole band is there")
	for d in lv.demons.duplicate():
		if d.group == "meadow":
			d.take_hit(9999.0, h.position, 1.0, "", 0.0)
	await t._frames(3)
	t._check(lv._group_left("meadow") == 0, "the band in the meadow is beaten")
	await _wait(t, lv, 8.0)
	t._check(lv._group_left("meadow") == 9, "it comes back")
	for one in [["pg_thorns", "agni"], ["pg_banners", "surya"], ["pg_pools", "varuna"], ["pg_altars", "surya"]]:
		var m: SliceMarks = lv._mission(one[0])
		m.entered = true
		for q in m.d.marks:
			(lv.gifts as SlicePowers)._felt(one[1], lv.ground(q), 1.0)
		t._check(m.got.size() == m.d.marks.size() or m.done, one[0] + " answers to " + one[1])
		m._finish()
		await _wait(t, lv, 8.0)
		var now: SliceMarks = lv._mission(one[0])
		t._check(now != m and not now.done and now.got.is_empty(), one[0] + " is whole again")
	for id in SlicePlayground.SPOT: # and can he be sent to each place?
		_have(lv, id)
		lv.playground.go_to(SlicePlayground.SPOT[id])
		await t._frames(6)
		t._check(h.mover.state == "ground" and h.position.y > SliceCountry.WATER, id + ": he stands at the place to try it")
	# can he walk from land to land? the ways must not be too steep
	for s in lv.plan.trail:
		var a: Vector2 = s[0]
		var b: Vector2 = s[1]
		for i in int(a.distance_to(b)) + 1:
			var p := a.move_toward(b, i)
			if lv.world.grad(p.x, p.y).length() > SliceWorld.STEEP:
				t._check(false, "the way is too steep at %.0f, %.0f" % [p.x, p.y])
				break


## [where he stands, where he points, hour]
const SCENES := {
	"surya": [[1, 109], [6, 115]], "surya2": [[-1, 116], [-11, 115.6]], "indra": [[-16, 12], [-16, 21]], "vayu": [[-34, 135], [-33, 142]],
	"agni": [[0, 31], [0, 39]], "agni2": [[-30, 104], [-30, 112]], "ashvins": [[0, 30], [2, 37]], "varuna": [[0, 33], [0, 39]], "varuna3": [[-40, 34], [-44, 34]], "varuna2": [[-37, 60], [-38, 67]], "vishvakarma": [[26, 146], [24, 151]],
	"ocean": [[-36, 15], [-43, 16]], "garuda": [[38, 62], [38, 70]], "boat": [[-38, 67.5], [-46, 67.5]], "mill": [[-39, 142], [-43, 148]], "boss": [[0, 154], [0, 160]], "twin": [[13, 9], [23, 9]],
}


## The tide against every kind of foe, all over its breadth: it must take each one along, and pass through nobody.
func _wave(t: Node, lv: SliceLevel) -> void:
	var g := lv.gifts as SlicePowers
	lv.playground.set_process(false)
	await _put(t, lv, -38, 15)
	_have(lv, "ocean")
	g.aim.fixed = lv.ground([-41, 15])
	g._plan(lv.hero)
	var band: Dictionary = g._band.duplicate()
	var way: Vector3 = band.way
	var side := way.cross(Vector3.UP)
	var kinds := ["grunt", "scout", "bruiser", "archer", "ghoul", "spy", "grunt", "scout", "bruiser", "grunt", "ghoul", "grunt"]
	var at := []
	for i in kinds.size(): # three rows, out to the edges of the water that is seen
		var p: Vector3 = band.from + way * (3.5 + 3.0 * (i % 3)) + side * lerpf(-6.0, 6.0, i / 11.0)
		at.append([p.x, p.z])
	var foes := await _band(t, lv, kinds, at)
	for d in foes:
		d.hp = 5000.0
		d.max_hp = 5000.0
	g.use(lv.hero)
	var through := {}
	var hit := {}
	var names := {}
	for d in foes:
		names[d.get_instance_id()] = d.kind
	while not g._tide.is_empty():
		var q := g._tide
		for d in q.hit:
			if is_instance_valid(d):
				hit[d.get_instance_id()] = true
		for d in foes.filter(func(x): return is_instance_valid(x)):
			if d.dead and not hit.has(d.get_instance_id()): # the undertow had him before the wave came
				names.erase(d.get_instance_id())
				continue
			var a: float = (d.position - band.from).dot(way)
			var off := absf((d.position - band.from).dot(side))
			if q.at > -8.0 and not hit.has(d.get_instance_id()) and off > SlicePowers.TIDE_HALF + d.radius:
				names.erase(d.get_instance_id()) # he ran out of the water's way in time
			if q.node and q.at < q.far + 0.5 and a < q.at - 1.6 and a > 0.0 and off < SlicePowers.TIDE_HALF:
				through[d.get_instance_id()] = maxf(through.get(d.get_instance_id(), 0.0), q.at - a)
		await t._frames(1)
	print("  ", names.size(), " of ", foes.size(), " stood in its way; the wave missed ", names.keys().filter(func(k): return not hit.has(k)).map(func(k): return names[k]), ", went through ", through.keys().map(func(k): return "%s %.1f m" % [names[k], through[k]]))
	t._check(names.keys().all(func(k): return hit.has(k)) and names.size() >= 8, "the wave hits every foe in the water")
	t._check(through.is_empty(), "and goes through none of them")


## Surya's light: gone after a flash, but in the dark, where nobody stands, it stays and lights the place.
func _sun(t: Node, lv: SliceLevel) -> void:
	var g := lv.gifts as SlicePowers
	Engine.time_scale = 3.0
	await _put(t, lv, 0, 20)
	lv.playground.set_process(false)
	_have(lv, "surya")
	await _band(t, lv, ["grunt"], [[0, 27]])
	g.aim.fixed = lv.demons[0].position
	g.use(lv.hero)
	t._check(g._suns.size() == 1, "aimed at a foe, the sun flares up")
	await _wait(t, lv, 2.5)
	t._check(g._suns.is_empty() and g._globe.is_empty(), "and is gone two seconds later, with nothing left in the air")
	await _band(t, lv, [], [])
	g.aim.fixed = lv.ground([0, 27])
	g.use(lv.hero)
	await _wait(t, lv, 2.5)
	t._check(g._suns.is_empty() and g._globe.is_empty(), "by day it does not stay either")
	lv.playground.set_process(true)
	await _put(t, lv, 0, 113)
	await _wait(t, lv, 3.0)
	await _band(t, lv, [], [])
	g.aim.fixed = lv.ground([2, 119])
	g.use(lv.hero)
	await _wait(t, lv, 5.0)
	print("  night ", lv.weather.now.get("night"), " dark ", lv.playground._dark)
	t._check(g._suns.size() == 1 and g._suns[0].n.light.light_energy > 4.0, "in the cave it stays and lights the place")
	t._check(not g._globe.is_empty(), "and a small one goes with him")
	await _put(t, lv, 0, 20)


## With a screen: the gallery, whole and close by, and what it costs (shots/playground/gallery_*.jpg).
func _gallery(t: Node, lv: SliceLevel) -> void:
	Engine.time_scale = 1.0
	DirAccess.make_dir_recursive_absolute("res://shots/playground")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	t.get_window().size = Vector2i(1920, 1080)
	var g := lv.playground.gallery
	t._check(g.all.size() == 68, "68 stand in the gallery")
	await _put(t, lv, 0, 6)
	lv.snap_camera()
	print("  1 fps at the start ", await _fps(t))
	g.set_process(false)
	g.visible = false
	for d in g.all:
		d.n.process_mode = Node.PROCESS_MODE_DISABLED
	await _wait(t, lv, 0.5)
	print("  1 fps at the start, gallery hidden ", await _fps(t))
	if "quick" in " ".join(OS.get_cmdline_user_args()):
		for what in ["demons", "hud", "sun", "scale"]:
			if what == "demons":
				for d in lv.demons:
					d.process_mode = Node.PROCESS_MODE_DISABLED
			elif what == "hud":
				lv.hud.visible = false
				lv.playground.visible = false
			elif what == "sun":
				for l in lv.find_children("*", "DirectionalLight3D", true, false):
					l.shadow_enabled = false
			else:
				t.get_viewport().scaling_3d_scale = 0.4
			await _wait(t, lv, 0.3)
			print("  1 fps without ", what, " ", await _fps(t), " script ", snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000, 0.1), " ms")
		return
	g.set_process(true)
	lv.playground.go_to(SlicePlaygroundGallery.ENTRY)
	await _wait(t, lv, 1.5)
	print("  1 fps before the gallery ", await _fps(t))
	await _shot(t, "gallery_0")
	g.next()
	await _wait(t, lv, 1.0)
	print("  1 fps, they run ", await _fps(t))
	await _shot(t, "gallery_1")
	g.next()
	await _put(t, lv, 2.3, -33)
	lv.snap_camera()
	await _wait(t, lv, 1.0)
	print("  1 fps in the middle, they strike ", await _fps(t))
	await _shot(t, "gallery_2")
	g.next()
	g.look_closer(true)
	for k in 3:
		await _put(t, lv, [0.0, -25.2, 26.0][k], [-49.0, -49.0, -24.5][k])
		await _wait(t, lv, 1.5)
		await _shot(t, "closer_%d" % k)
	g.look_closer(false)
	t._check(lv.cam.current and lv.hud.visible, "and back to the camera of the game")
	lv.hud.visible = false
	lv.playground.visible = false
	var eye := Camera3D.new()
	eye.attributes = lv.cam.attributes
	lv.add_child(eye)
	eye.make_current()
	eye.fov = 50.0
	for i in 6: # along each row
		await _put(t, lv, 30, -50)
		var z: float = SlicePlaygroundGallery.ROWS[i][0]
		var high: float = [1.3, 1.3, 1.3, 1.6, 2.4, 6.0][i]
		for k in (2 if i < 5 else 1):
			var x := (k - 0.5) * 26.0 if i < 5 else 0.0
			var y := lv.ground([x, z]).y
			eye.look_at_from_position(Vector3(x, y + high + [1.2, 1.2, 1.2, 1.4, 2.0, 1.0][i], z - [15.0, 14.0, 14.0, 14.0, 17.0, 16.0][i]), Vector3(x, y + high, z))
			await _wait(t, lv, 0.3)
			await _shot(t, "row_%d%d" % [i, k])
	eye.queue_free()
	lv.cam.make_current()


## Pictures a second, over two seconds, and the slowest one.
func _fps(t: Node) -> String:
	var n := 0
	var worst := 0.0
	var last := Time.get_ticks_usec()
	var began := last
	while Time.get_ticks_usec() - began < 2000000:
		await t.get_tree().process_frame
		var now := Time.get_ticks_usec()
		worst = maxf(worst, (now - last) / 1000.0)
		last = now
		n += 1
	return "%.0f (slowest %.0f ms, %d thousand triangles)" % [n / 2.0, worst, Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000]


## With a screen: his wings from close by, in every pose he has them in (shots/playground/wings_*.jpg).
func _wings(t: Node, lv: SliceLevel) -> void:
	Engine.time_scale = 1.0
	DirAccess.make_dir_recursive_absolute("res://shots/playground")
	t.get_window().size = Vector2i(640, 480)
	await _put(t, lv, 0, 20)
	await _band(t, lv, [], [])
	_have(lv, "garuda")
	lv.hud.visible = false
	lv.playground.visible = false
	var eye := Camera3D.new()
	eye.fov = 45.0
	eye.attributes = lv.cam.attributes
	lv.add_child(eye)
	eye.make_current()
	var h := lv.hero
	await _press(t, "s_gift")
	Input.action_press("s_jump")
	Input.action_press("s_up")
	for i in 9:
		for k in 14:
			var a: float = h.rotation.y + [PI, PI * 0.75, PI / 2, PI * 1.25, 0.6][i % 5]
			var mid := h.position + Vector3(0, 1.2, 0)
			eye.look_at_from_position(mid + Vector3(sin(a), 0.35, cos(a)) * 4.0, mid)
			await t.get_tree().process_frame
		await _shot(t, "wings_%d" % i)
	Input.action_release("s_jump")
	Input.action_release("s_up")
	eye.queue_free()
	t._check(true, "pictures taken")


func _shot(t: Node, name_: String) -> void:
	await RenderingServer.frame_post_draw
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/playground/%s.jpg" % name_, 0.9)


## With a screen: the preview of each power (shots/playground).
func _look(t: Node, lv: SliceLevel) -> void:
	Engine.time_scale = 1.0
	DirAccess.make_dir_recursive_absolute("res://shots/playground")
	t.get_window().size = Vector2i(1280, 720)
	for k in ["surya", "indra", "vayu", "agni", "ashvins", "varuna", "vishvakarma", "ocean"]:
		await _go(t, lv, k)
		(lv.gifts as SlicePowers).choose_aim()
		await t.get_tree().create_timer(0.8).timeout
		await _shot(t, "aim_" + k)
		print("%s: %d frames a second" % [k, Engine.get_frames_per_second()])
	t._check(true, "pictures taken")


func _go(t: Node, lv: SliceLevel, k: String) -> void:
	var s: Array = SCENES[k]
	var id: String = {"surya2": "surya", "agni2": "agni", "varuna2": "varuna", "varuna3": "varuna", "boat": "vayu", "mill": "vayu", "boss": "ashvins", "twin": "ashvins"}.get(k, k)
	await _put(t, lv, s[0][0], s[0][1])
	if k == "boat":
		lv.hero.mover.place(lv.pieces.of("pg_boat").node.position + Vector3(0, 0.5, 0))
	_have(lv, id)
	(lv.gifts as SlicePowers).aim.fixed = lv.ground(s[1])
	if k == "surya":
		lv.playground.spots.of("pg_mirror2").yaw = PI / 2
	lv.snap_camera()
	for i in 70:
		lv.hero.hp = lv.hero.max_hp
		await t.get_tree().process_frame


## Many pictures of one power as it happens: film_<name>_00.jpg and on, 12 a second.
func _film(t: Node, lv: SliceLevel, names: String) -> void:
	Engine.time_scale = 1.0
	DirAccess.make_dir_recursive_absolute("res://shots/playground")
	t.get_window().size = Vector2i(960, 540)
	for k in names.split(","):
		await _go(t, lv, k)
		var g := lv.gifts as SlicePowers
		lv.hud.visible = false
		lv.playground.visible = false
		var mid: Vector3 = lv.hero.position.lerp(g.aim.fixed, 0.6)
		var eye := Camera3D.new()
		eye.fov = lv.cam.fov
		eye.attributes = lv.cam.attributes
		lv.add_child(eye)
		eye.look_at_from_position(mid + Vector3(-7.0, 10.6, -7.0), mid)
		eye.make_current()
		g.use(lv.hero)
		var start := Time.get_ticks_msec()
		for i in 9 if "slow" in OS.get_cmdline_user_args() else 24:
			if "slow" in OS.get_cmdline_user_args(): # without a graphics card, with --fixed-fps 12: nine pictures, 0.8 s apart
				await t._frames(10)
			while not "slow" in OS.get_cmdline_user_args() and Time.get_ticks_msec() - start < i * (190 if k == "ocean" else 180 if k in ["ashvins", "boss", "twin", "boat"] else 85):
				await t.get_tree().process_frame
			await _shot(t, "film_%s_%02d" % [k, i])
		lv.cam.make_current()
		eye.queue_free()
	t._check(true, "filmed")


func _real(t: Node, ev: InputEvent, down: bool) -> void:
	ev.pressed = down
	Input.parse_input_event(ev)
	await t._frames(3)


## With a screen: real keys and a real mouse, as at the table.
func _mouse(t: Node, lv: SliceLevel) -> void:
	Engine.time_scale = 1.0
	var g := lv.gifts as SlicePowers
	DirAccess.make_dir_recursive_absolute("res://shots/playground")
	t.get_window().size = Vector2i(1280, 720)
	await _put(t, lv, 0, 22)
	lv.snap_camera()
	await _band(t, lv, ["brute"], [[-3, 28]])
	var foe: SliceDemon = lv.demons[0]
	for k in [[KEY_4, "agni"], [KEY_6, "varuna"], [KEY_2, "indra"], [KEY_7, "vishvakarma"], [KEY_1, "surya"]]:
		var key := InputEventKey.new()
		key.physical_keycode = k[0]
		key.keycode = k[0]
		await _real(t, key, true)
		await _real(t, key.duplicate(), false)
		t._check(g.now() == k[1], "the number chooses " + k[1])
		var x := InputEventKey.new()
		x.physical_keycode = KEY_X
		x.keycode = KEY_X
		await _real(t, x, true)
		await _real(t, x.duplicate(), false)
		var at := lv.cam.unproject_position(foe.position if k[1] != "vishvakarma" else lv.ground([-2, 24]))
		t.get_viewport().warp_mouse(at)
		var move := InputEventMouseMotion.new()
		move.position = at
		move.global_position = at
		Input.parse_input_event(move)
		await t.get_tree().create_timer(0.3).timeout
		var want: Vector3 = lv.cam.project_position(at, 1.0)
		t._check(g.aim.on and lv.cam.unproject_position(g.aim.spot).distance_to(at) < 60.0, "%s: the area lies under the mouse (%s, %s)" % [k[1], lv.cam.unproject_position(g.aim.spot).round(), at.round()])
		t._check(want != Vector3.ZERO and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "the pointer is to be seen")
		await _shot(t, "mouse_" + k[1])
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = at
		click.global_position = at
		await _real(t, click, true)
		await _real(t, click.duplicate(), false)
		t._check(not g.aim.on, k[1] + ": the click does it")
		t._check(not lv.hero.attacking(), "and is no blow")
		await t.get_tree().create_timer(1.2).timeout
		lv.hero.hp = lv.hero.max_hp
		if is_instance_valid(foe):
			foe.hp = foe.max_hp
