extends Node
## The heavy test for every build: the densest wood of a real level, as many foes as any level ever
## has at once, two companions, blows and effects without a pause, and then the same at night among
## five fires. Says how fast it is and fails below the floor.
##   With a picture (on a PC with a graphics card, nothing else open):
##     godot -- --blocky old-world --slice-heavy level=rw_forbidden_hill [size=3440x1440] [grade=2] [secs=12] [parts] [out=<folder>]
##   Without (anywhere, only the script's time; the picture's own cost cannot be seen this way):
##     godot --headless -- --blocky old-world --slice-heavy level=rw_forbidden_hill
## docs/SPEED.md explains the numbers.

const FOES := 14 ## no step sends more than 7 at once (30 Dec); here two such crowds have run together
const KINDS := ["grunt", "scout", "archer", "bruiser", "spy", "sparrer", "shield", "captain", "stalker", "ghoul"]
const FRIENDS := ["chapala", "laghu"]
const FIRES := 5
const BURSTS := ["ichor", "sparks", "dust", "ash", "embers", "chips", "leaves", "gold", "violet", "stones", "smoke"]
const FLOOR := {"average": 60.0, "worst second": 30.0} ## pictures a second, on the PC
const SCRIPT := {"average": 9.0, "one picture": 30.0} ## milliseconds of the level's own turn; the machine in the cloud is about as fast as Reddy's

var o := {"size": "3440x1440", "secs": "12", "out": ""}
var lv: SliceLevel
var drawn := DisplayServer.get_name() != "headless"
var bad := 0
var at := Vector3.ZERO
var _busy := false
var _t := 0.0
var _n := 0
var _script: Array[float] = []
var _was := [Viewport.SCALING_3D_MODE_BILINEAR, 1.0]
var _laps := {} ## what each part of the level's script took
var _turn := 0 ## when this picture's work began
var _nodes := 0.0 ## all nodes' own work: the level's script, figures' movements, small effects, in microseconds
var _own := 0.0 ## this test's own bursts


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 1000
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	var main := get_parent()
	main.films = false
	await main._begin()
	main.hud.fade.color.a = 0.0
	lv = main.level
	if drawn:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
		get_window().mode = Window.MODE_WINDOWED
		get_window().borderless = true
		get_window().size = Vector2i(int(o.size.get_slice("x", 0)), int(o.size.get_slice("x", 1)))
		get_window().position = Vector2i.ZERO
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
		if o.has("scale"): # as the game itself draws on a slow card (pace.gd)
			SlicePace.sharp = float(o.scale)
			SlicePace.card = 12.0
			SlicePace.settle(lv)
		_was = [get_viewport().scaling_3d_mode, get_viewport().scaling_3d_scale]
	get_tree().process_frame.connect(func(): _turn = Time.get_ticks_usec())
	at = _densest()
	print("HEAVY %s at %d,%d: %d trees within 25 m, graphics %d, %s" % [lv.plan.id, at.x, at.z, lv.world.near_perches(at, 25.0).size(), SliceLevel.quality, get_viewport().get_visible_rect().size if drawn else "no picture"])
	lv.hero.max_hp = 1e7
	lv.hero.hp = 1e7
	lv.hero.mover.place(at)
	lv.hero.position = lv.hero.mover.pos
	lv.snap_camera()
	await _measure("wood alone", false)
	_foes()
	await _measure("fight by day")
	if drawn and "parts" in OS.get_cmdline_user_args():
		await _parts("day")
	if "nodes" in OS.get_cmdline_user_args():
		await _kinds()
	_night()
	await _measure("fight at night, %d fires" % FIRES)
	if drawn and "parts" in OS.get_cmdline_user_args():
		await _parts("night")
	print("HEAVY: %s (%d below the floor)" % ["PASS" if bad == 0 else "FAIL", bad])
	get_tree().quit(1 if bad else 0)


## Where the most trees stand round a spot on which one can fight.
func _densest() -> Vector3:
	var best := lv.hero.position
	var most := -1
	var w := lv.world
	for x in range(int(lv.plan.middle.x - lv.plan.half.x) + 12, int(lv.plan.middle.x + lv.plan.half.x) - 12, 4):
		for z in range(int(lv.plan.middle.y - lv.plan.half.y) + 12, int(lv.plan.middle.y + lv.plan.half.y) - 12, 4):
			var p := lv.ground([x, z])
			if p.y < SliceWorld.WATER + 0.5 or w.country.in_thorns(p) or not w.near_boxes(p).is_empty():
				continue
			var open := true
			for i in 8:
				var q := p + Vector3(cos(TAU * i / 8.0), 0, sin(TAU * i / 8.0)) * 5.0
				open = open and absf(w.height(q.x, q.z) - p.y) < 2.5
			if not open:
				continue
			var n := w.near_perches(p, 25.0).size()
			if n > most:
				most = n
				best = p
	return best


func _foes() -> void:
	for i in FOES:
		var a := TAU * i / FOES
		var d := lv._spawn(KINDS[i % KINDS.size()], at + Vector3(cos(a), 0, sin(a)) * (5.0 + i % 3 * 2.0), "heavy")
		d.max_hp = 1e7 # nobody falls: the load stays the same to the end
		d.hp = 1e7
	for who in FRIENDS:
		lv.allies._new(who, at + Vector3(-2, 0, -2 if who == FRIENDS[0] else 2))
	_busy = true


func _night() -> void:
	lv.weather.hold = ["night", "clear", 0.1]
	for i in FIRES:
		var a := TAU * (i + 0.5) / FIRES
		var f := SliceFx.fire(1.2)
		lv.add_child(f)
		var p := at + Vector3(cos(a), 0, sin(a)) * 6.0
		f.position = lv.ground([p.x, p.z])


## He runs in a circle and strikes, and something bursts somewhere all the time.
func _process(dt: float) -> void:
	if lv == null:
		return
	var now := Time.get_ticks_usec()
	_nodes += now - _turn
	_load(dt)
	_own += Time.get_ticks_usec() - now


func _load(dt: float) -> void:
	var sum := 0.0
	for k in SlicePace.laps:
		sum += SlicePace.laps[k]
		_laps[k] = _laps.get(k, 0) + SlicePace.laps[k]
	_script.append(sum / 1000.0)
	if not _busy or get_tree().paused:
		return
	_t += dt
	if int(_t * 5.0) == _n:
		return
	_n = int(_t * 5.0)
	var a := _n * 1.3
	var p: Vector3 = lv.hero.position + Vector3(cos(a), 0, sin(a)) * 3.0
	p.y = lv.height_at(p.x, p.z) + 0.8
	SliceFx.burst(lv, p, BURSTS[_n % BURSTS.size()], Vector3.UP, 1.5)
	if _n % 5 == 0:
		SliceFx.crack(lv, p - Vector3(0, 0.75, 0), 2.0)
		SliceFx.stain(lv, p - Vector3(0, 0.75, 0), 1.0)
	if _n % 3 == 0:
		lv.hero.start_attack(_n % 2 == 0)
	if lv.hero.position.distance_to(at) > 9.0: # thrown out of the ring by a blow
		lv.hero.mover.place(at)
		lv.hero.position = lv.hero.mover.pos


func _measure(what: String, counts := true) -> void:
	for i in 90: # looks and shadows settle
		await get_tree().process_frame
	_script.clear()
	_laps.clear()
	_nodes = 0.0
	_own = 0.0
	var setup := 0.0
	var rid := get_viewport().get_viewport_rid()
	var t0 := Time.get_ticks_usec()
	var last := t0
	var second := t0
	var in_second := 0
	var worst := INF
	var slowest := 0.0
	var n := 0
	var card := 0.0
	var until := float(o.secs) * 1e6
	while Time.get_ticks_usec() - t0 < until if drawn else n < float(o.secs) * 60.0:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		n += 1
		setup += RenderingServer.get_frame_setup_time_cpu()
		in_second += 1
		slowest = maxf(slowest, (now - last) / 1000.0)
		last = now
		if now - second >= 1000000:
			worst = minf(worst, in_second * 1e6 / (now - second))
			second = now
			in_second = 0
		if drawn:
			card += RenderingServer.viewport_get_measured_render_time_gpu(rid)
	var most: float = _script.max()
	var mean: float = _script.reduce(func(a, b): return a + b, 0.0) / _script.size()
	print("       %d of %d rakshasas awake, %d of them outside the picture" % [lv.demons.filter(func(d): return is_instance_valid(d) and not d.has_meta("rests")).size(), lv.demons.size(), lv.demons.filter(func(d): return is_instance_valid(d) and d.has_meta("plain") and not d.has_meta("rests")).size()])
	var parts: Array = _laps.keys()
	parts.sort_custom(func(x, y): return _laps[x] > _laps[y])
	print("       the level's script: ", ", ".join(parts.slice(0, 7).map(func(k): return "%s %.2f" % [k, _laps[k] / 1000.0 / n])))
	print("       where a picture's %.1f ms go: all nodes %.1f (the level's script %.1f of it), the test's own bursts %.1f, drawing prepared %.1f; the rest is bodies set right after their movements, and waiting for the card" % [(last - t0) / 1000.0 / n, _nodes / 1000.0 / n, mean, _own / 1000.0 / n, setup / n])
	if not drawn:
		_say(what, "script %.1f ms a picture, at most %.0f; the whole picture %.1f" % [mean, most, (last - t0) / 1000.0 / n], not counts or mean <= SCRIPT.average and most <= SCRIPT["one picture"])
		return
	var fps := n * 1e6 / (last - t0)
	_say(what, "%.0f a second, worst second %.0f, slowest picture %.0f ms | card %.1f ms, script %.1f, at most %.0f | %d draw calls, %.1f M triangles, %d MB" % [fps, worst, slowest, card / n, mean, most,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576], not counts or fps >= FLOOR.average and worst >= FLOOR["worst second"])
	if o.out != "":
		get_viewport().get_texture().get_image().save_jpg("%s/heavy, %s.jpg" % [o.out, what], 0.9)


func _say(what: String, numbers: String, ok: bool) -> void:
	print("  %s %-26s %s" % ["ok  " if ok else "FAIL", what, numbers])
	if not ok:
		bad += 1


## Everything stands still, and one thing after another is taken away: what does each cost the card?
func _parts(when: String) -> void:
	get_tree().paused = true
	var env: Environment = lv.env
	var sun: DirectionalLight3D = lv.get_node("Sun")
	var vp := get_viewport()
	var rid := vp.get_viewport_rid()
	var plants := lv.get_children().filter(func(m): return int(m.get_meta("shades", 0)) > 1)
	var trees := lv.get_children().filter(func(m): return int(m.get_meta("shades", 0)) == 1)
	var bodies: Array = (lv.demons + lv.allies.bodies()).filter(func(m): return is_instance_valid(m))
	var msaa := vp.msaa_3d
	var far := sun.directional_shadow_max_distance
	var tries := {
		"as it is": [func(): pass, func(): pass],
		"no sun shadows": [func(): sun.shadow_enabled = false, func(): sun.shadow_enabled = true],
		"sun shadows 45 m": [func(): sun.directional_shadow_max_distance = 45.0, func(): sun.directional_shadow_max_distance = far],
		"sun shadows 2 splits": [func(): sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, func(): sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS],
		"no mist": [func(): env.volumetric_fog_enabled = false, func(): env.volumetric_fog_enabled = true],
		"no glow": [func(): env.glow_enabled = false, func(): env.glow_enabled = true],
		"no contact shade": [func(): env.ssao_enabled = false, func(): env.ssao_enabled = SliceLevel.quality > 1],
		"edges 2x": [func(): vp.msaa_3d = Viewport.MSAA_2X, func(): vp.msaa_3d = msaa],
		"edges off": [func(): vp.msaa_3d = Viewport.MSAA_DISABLED, func(): vp.msaa_3d = msaa],
		"no grass": [func(): lv.meadow.hide(), func(): lv.meadow.show()],
		"no low plants": [func(): plants.map(func(m): m.hide()), func(): plants.map(func(m): m.show())],
		"no trees": [func(): trees.map(func(m): m.hide()), func(): trees.map(func(m): m.show())],
		"no bodies": [func(): bodies.map(func(m): m.hide()), func(): bodies.map(func(m): m.show())],
		"drawn at 0.8": [func(): _size(vp, 0.8), func(): _size(vp, 0.0)],
		"drawn at 0.67": [func(): _size(vp, 0.67), func(): _size(vp, 0.0)],
		"as it is, again": [func(): pass, func(): pass],
	}
	if "cheaper" in OS.get_cmdline_user_args():
		tries = _cheaper(trees)
	for k in tries:
		tries[k][0].call()
		for i in 12:
			await get_tree().process_frame
		var card := 0.0
		var cpu := 0.0
		for i in 40:
			await get_tree().process_frame
			card += RenderingServer.viewport_get_measured_render_time_gpu(rid)
			cpu += RenderingServer.viewport_get_measured_render_time_cpu(rid)
		print("  PART %s, %-28s card %5.2f ms, processor for drawing %4.2f ms, %.1f M triangles" % [when, k, card / 40.0, cpu / 40.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6])
		if o.out != "" and "pictures" in OS.get_cmdline_user_args():
			get_viewport().get_texture().get_image().save_png("%s/part %s, %s.png" % [o.out, when, k])
		tries[k][1].call()
	get_tree().paused = false


## Which kind of node costs the processor how much: each kind is put to sleep in turn while the fight goes on.
func _kinds() -> void:
	var count := {}
	for n in get_tree().root.find_children("*", "", true, false):
		count[n.get_class()] = int(count.get(n.get_class(), 0)) + 1
	print("       nodes: ", count)
	await _measure("nothing asleep", false)
	var took := [0, 0]
	for i in 24: # now with what is spared outside the picture, now without, by turns
		SliceLevel.spares = i % 2 == 0
		for k in 12:
			await get_tree().process_frame
		var t := Time.get_ticks_usec()
		for k in 60:
			await get_tree().process_frame
		took[i % 2] += Time.get_ticks_usec() - t
	SliceLevel.spares = true
	print("       spared outside the picture: %.2f ms a picture, without that %.2f" % [took[0] / 720000.0, took[1] / 720000.0])
	var mods := {}
	for m: SkeletonModifier3D in get_tree().root.find_children("*", "SkeletonModifier3D", true, false):
		if m.active and m.get_script():
			var f: String = m.get_script().resource_path.get_file()
			mods[f] = mods.get(f, []) + [m]
	for f in mods:
		mods[f] = mods[f].filter(func(m): return is_instance_valid(m))
		for m in mods[f]:
			m.active = false
		await _measure("still: %d %s" % [mods[f].size(), f], false)
		for m in mods[f]:
			if is_instance_valid(m):
				m.active = true
	for k in ["AnimationMixer", "MeshInstance3D"]:
		var them := get_tree().root.find_children("*", k, true, false).filter(func(n): return n.process_mode != PROCESS_MODE_DISABLED)
		var was := them.map(func(n): return n.process_mode)
		for n in them:
			n.process_mode = PROCESS_MODE_DISABLED
		await _measure("asleep: %d %s" % [them.size(), k], false)
		for i in them.size():
			if is_instance_valid(them[i]):
				them[i].process_mode = was[i]


## How large the picture is drawn; 0 = as it was when the test began.
func _size(vp: Viewport, k: float) -> void:
	if k == 0.0:
		vp.scaling_3d_mode = _was[0]
		vp.scaling_3d_scale = _was[1]
		return
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR if k > 0.99 else Viewport.SCALING_3D_MODE_FSR
	vp.scaling_3d_scale = k


## With the word "cheaper": the same picture made with less work, one change after another, all of them
## at four fifths of the size (as the game itself chooses on a slow card).
func _cheaper(trees: Array) -> Dictionary:
	var vp := get_viewport()
	var sun: DirectionalLight3D = lv.get_node("Sun")
	var ao := func(q: int, half: bool) -> void: RenderingServer.environment_set_ssao_quality(q, half, 0.5, 2, 50.0, 300.0)
	var crowns := func(on: int) -> void: trees.map(func(m): m.cast_shadow = on)
	var fires := func(n: int) -> void:
		var had := 0
		for l in get_tree().get_nodes_in_group("firelight"):
			if l.shadow_enabled or l.has_meta("off"):
				had += 1
				l.set_meta("off", true)
				l.shadow_enabled = had <= n
	var back := func() -> void:
		vp.scaling_3d_scale = 1.0
		lv.apply_quality(SliceLevel.quality)
		_size(vp, 0.8)
		ao.call(RenderingServer.ENV_SSAO_QUALITY_MEDIUM, true)
		crowns.call(1)
		fires.call(9)
	var soft := func() -> void: RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	var split := func(k: float) -> void:
		sun.directional_shadow_max_distance = k
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	back.call()
	return {
		"0.8": [func(): pass, back],
		"0.8, edges 2x": [func(): vp.msaa_3d = Viewport.MSAA_2X, back],
		"0.8, sun softness low": [soft, back],
		"0.8, sun sheet 2048": [func(): RenderingServer.directional_shadow_atlas_set_size(2048, true), back],
		"0.8, sun 45 m in 2": [func(): split.call(45.0), back],
		"0.8, sun 36 m in 2": [func(): split.call(36.0), back],
		"0.8, crowns no shadow": [func(): crowns.call(0), back],
		"0.8, no contact shade": [func(): lv.env.ssao_enabled = false, back],
		"0.8, contact shade lowest": [func(): ao.call(RenderingServer.ENV_SSAO_QUALITY_VERY_LOW, true), back],
		"0.8, no sun shadows": [func(): sun.shadow_enabled = false, func(): sun.shadow_enabled = true; back.call()],
		"0.8, fires 2 shadows": [func(): fires.call(2), back],
		"0.8, fires 1 shadow": [func(): fires.call(1), back],
		"0.8, fires no shadow": [func(): fires.call(0), back],
		"0.8, several": [func(): vp.msaa_3d = Viewport.MSAA_2X; soft.call(); split.call(45.0); ao.call(RenderingServer.ENV_SSAO_QUALITY_VERY_LOW, true); fires.call(2), back],
		"0.7, several": [func(): _size(vp, 0.7); vp.msaa_3d = Viewport.MSAA_2X; soft.call(); split.call(45.0); ao.call(RenderingServer.ENV_SSAO_QUALITY_VERY_LOW, true); fires.call(2), back],
		"0.7, several, no contact": [func(): _size(vp, 0.7); vp.msaa_3d = Viewport.MSAA_2X; soft.call(); split.call(45.0); lv.env.ssao_enabled = false; fires.call(2), back],
		"0.8 again": [func(): pass, func(): back.call(); _size(vp, 1.0)],
	}
