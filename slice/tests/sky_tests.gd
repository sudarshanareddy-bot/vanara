extends RefCounted
## Checks the hours and weathers, and what they do to the guards.
##   godot --headless --fixed-fps 60 -- --slice-tests part=sky


func run(t: Node, lv: SliceLevel) -> void:
	var h := lv.hero
	var w := lv.weather
	h.max_hp = 1e6
	h.hp = 1e6
	var stand := func(x: float, z: float) -> void:
		h.mover.place(Vector3(x, lv.height_at(x, z), z))
		h.position = h.mover.pos
	# the book
	for time in w.book.times:
		if time in ["cave", "dark", "lightless"]: # dark on purpose: he carries his own light
			continue
		for kind in w.book.weathers:
			var s := SliceWeather.sky(time, kind)
			if time == "night": # dark since 30 Dec (Reddy: "much darker"): fires light it, the moon only shows the shapes
				t._check(s.sky > 0.35 and s.power > 0.15, "%s, %s is dark but never black" % [time, kind])
				continue
			t._check(s.sky > 0.5 and s.power > 0.3, "%s, %s is never black" % [time, kind])
	# a plain day is the light the game always had
	stand.call(0.0, 0.0)
	await t._frames(90)
	t._check(w.time == "day" and w.weather == "clear", "the grove begins on a clear day")
	t._check(is_equal_approx(w.seen, 1.0) and is_equal_approx(w.now.hear, 1.0), "and guards see and hear as they always did")
	lv.mood.show_air(0.0)
	t._check(PolyGame.on or is_equal_approx(lv.get_node("Sun").light_energy, 2.1) and is_equal_approx(lv.env.fog_density, 0.003), "with the same light")
	lv.mood.show_air(1.0)
	t._check(PolyGame.on or absf(lv.get_node("Sun").light_energy - 1.45) < 0.01 and absf(lv.env.fog_density - 0.0085) < 0.0001, "and the same dread")
	# what has been done decides
	var m: SliceTask = lv._mission("watchers")
	m.entered = true
	await t._frames(3)
	t._check(w.weather == "rain" and w._k < 0.1, "rain comes when he reaches the watchers")
	await t._frames(60 * 17)
	t._check(w.now.rain > 0.5 and w.wet > 0.9, "it falls, and the ground is wet (%.2f)" % w.wet)
	lv.progress.want()
	m.done = true
	await t._frames(3)
	t._check(w.weather == "mist", "mist rises when they are beaten")
	lv.camps_broken.append("a2")
	await t._frames(3)
	t._check(w.time == "evening" and w.weather == "clear", "evening after the second camp")
	m.done = false
	await t._frames(3)
	t._check(w.time == "evening" and w.weather == "rain", "whichever of the two comes first")
	lv.camps_broken.erase("a2")
	m.entered = false
	await t._frames(60 * 17)
	t._check(w.weather == "clear" and w.wet > 0.3, "the ground stays wet for a while after rain (%.2f)" % w.wet)
	# guards at night
	var d := lv._spawn("grunt", Vector3(0, 0, 8), "extra", false)
	d.facing = PI
	stand.call(0.0, -3.0)
	await t._frames(2)
	for x in lv.demons:
		if x != d:
			x.set_process(false)
	var sees := func(sky_: Array, z: float) -> bool:
		lv.plan.d.sky = {"time": sky_[0], "weather": sky_[1], "changes": []}
		w.show_now(sky_[0], sky_[1])
		h.position = Vector3(0, lv.height_at(0, z), z)
		h.crouching = false
		w._look_t = 0.0
		w.tick(0.0)
		d.position = Vector3(0, lv.height_at(0, 8), 8)
		d.facing = PI
		d.state = "guard"
		return d._notices(8.0 - z, h.position.y - d.position.y, false) > 0.0
	t._check(sees.call(["day", "clear"], -3.0), "by day he sees Angada at eleven metres")
	t._check(not sees.call(["night", "clear"], -3.0), "at night he does not")
	t._check(sees.call(["night", "clear"], 2.0), "but at six he does")
	t._check(not sees.call(["day", "mist"], -3.0), "nor in mist by day")
	var fire := SliceFx.fire(0.55)
	fire.position = Vector3(1.0, lv.height_at(1, -3), -3)
	lv.add_child(fire)
	await t._frames(1)
	t._check(sees.call(["night", "clear"], -3.0), "firelight gives him away (%.2f)" % w.bright)
	t._check(not sees.call(["day", "mist"], -3.0), "a fire does not lift the mist")
	fire.free()
	# noises in the rain
	var hears := func(kind: String) -> bool:
		lv.plan.d.sky = {"time": "day", "weather": kind, "changes": []}
		w.show_now("day", kind)
		d.state = "guard"
		d.aware = 0.0
		d.wary = 0.0
		lv.noise(d.position + Vector3(0, 0, -5.0), SliceSenses.STEP)
		return d.aware > 0.0
	t._check(hears.call("clear"), "he hears steps at five metres")
	t._check(not hears.call("rain"), "in rain he does not")
	d.queue_free()
	lv.demons.erase(d)
	# lightning keeps to the player's wish
	SliceWeather.flashes = false
	w.show_now("day", "monsoon")
	lv.plan.d.sky.weather = "monsoon"
	w._bolt_t = 0.0
	w._flash = -1.0
	await t._frames(3)
	t._check(not w._bolt.visible, "no lightning when it is switched off")
	SliceWeather.flashes = true
	await t._frames(3)
	t._check(w._bolt.visible, "lightning when it is on")
	# drops know the land
	var land: Image = w._air._mats.rain.get_shader_parameter("land").get_image()
	for p in [Vector2i(0, 30), Vector2i(12, 60), Vector2i(-31, 76)]:
		t._check(absf(land.get_pixel(p.x - lv.world.x0, p.y - lv.world.z0).r - maxf(lv.height_at(p.x, p.y), lv.world.WATER)) < 0.1, "rain falls on the ground at %s" % p)
	var fast := Time.get_ticks_usec()
	for i in 200:
		w.tick(0.0)
	t._check(Time.get_ticks_usec() - fast < 200 * 300, "the sky costs little (%d us a frame)" % ((Time.get_ticks_usec() - fast) / 200))
