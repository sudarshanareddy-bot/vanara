extends Node
## Automated checks for the slice. Run all of it, or in five parts side by
## side: -- --slice-tests part=moves1 | part=moves2 | part=story | part=fight | part=stealth | part=ui | part=save | part=mood | part=sky | part=boss | part=tale | part=craft | part=bhakti | part=traps | part=city (with level=rw_home_4) | part=tasks (with level=mango_groves). Plays the level by calling the
## same functions the controls use, and checks every stage can be finished.

var fails := 0
var checks := 0
var main: Node
var _ft := 0 # frame timing for slow machines
var _ft_n := 0


func _ready() -> void:
	main = get_parent()
	if "shots" in OS.get_cmdline_user_args() and not "part=still" in OS.get_cmdline_user_args():
		get_window().size = Vector2i(960, 540) if not "part=first" in OS.get_cmdline_user_args() else Vector2i(640, 360)
		get_viewport().disable_3d = true
	await get_tree().process_frame
	var lv: SliceLevel = main.level
	var only := OS.get_cmdline_user_args()
	if "watch" in only: # which parts of the level take too long in script
		load("res://slice/tests/speed_watch.gd").on(lv)
	if "strip" in only: # what the player sees, every ten seconds: tools/strip.sh
		load("res://slice/tests/strip.gd").on(lv)
	if "mix" in only: # how much is combat, puzzle, walking: tools/mix.sh
		load("res://slice/tests/mix.gd").on(lv)
	if "fallonce" in only: # falls once in every fight, then must win: tools/fall_once.sh
		load("res://slice/tests/fall_once.gd").on(lv)
	if "sights" in only: # how often the picture goes over to another view: counts while any part plays
		load("res://slice/tests/sights_watch.gd").on(lv)
	if "howlog" in only: # when do the lines of the lists tick
		HowLog.on(lv)
	if "looks" in only: # what is drawn for the first time in the middle of play
		load("res://slice/tests/looks_watch.gd").on(lv)
	if "part=still" in only: # needs a real picture
		await load("res://slice/tests/still_tests.gd").new().run(self, lv)
		return _done()
	if "part=fight" in only:
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/fight_tests.gd").new().run(self, lv)
		return _done()
	if "part=speed" in only: # with level=<id>
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/speed_tests.gd").new().run(self, lv)
		return _done()
	if "part=notes" in only: # with level=<id>; with "builder": the same from above in the level builder
		if not "builder" in OS.get_cmdline_user_args():
			await main._begin()
		await load("res://slice/tests/notes_tests.gd").new().run(self, lv)
		return _done()
	if "part=arms" in only:
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/arms_tests.gd").new().run(self, lv)
		return _done()
	if "part=drops" in only:
		await main._begin()
		await load("res://slice/tests/drop_tests.gd").new().run(self, lv)
		return _done()
	if "part=trunks" in only:
		await main._begin()
		load("res://slice/tests/trunk_tests.gd").new().run(self, lv)
		return _done()
	if "part=hidden" in only:
		await main._begin()
		await _frames(5)
		load("res://slice/tests/hidden_tests.gd").new().run(self, lv)
		return _done()
	if "part=lie" in only:
		await main._begin()
		await _frames(5)
		load("res://slice/tests/lie_tests.gd").new().run(self, lv)
		return _done()
	if "part=reach" in only: # with level=<id>: can every asked height be reached?
		await main._begin()
		await _frames(5)
		load("res://slice/tests/reach_tests.gd").new().run(self, lv)
		return _done()
	if "part=veil" in only: # with level=rw_drowned_fort: the window in walls that hide him
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/veil_tests.gd").new().run(self, lv)
		return _done()
	if "part=sight" in only:
		await main._begin()
		load("res://slice/tests/sight_tests.gd").new().run(self, lv)
		return _done()
	if "part=crowns" in only:
		await main._begin()
		await load("res://slice/tests/crown_probe.gd").new().run(self, lv)
		return _done()
	if "part=played" in only:
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/played_tests.gd").new().run(self, lv)
		return _done()
	if "part=allies" in only:
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/ally_tests.gd").new().run(self, lv)
		return _done()
	if "part=craft" in only:
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/craft_tests.gd").new().run(self, lv)
		return _done()
	if "part=traps" in only:
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/trap_tests.gd").new().run(self, lv)
		return _done()
	if "part=bhakti" in only:
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/devotion_tests.gd").new().run(self, lv)
		return _done()
	if "part=styles" in only:
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/styles_tests.gd").new().run(self, lv)
		return _done()
	if "part=sky" in only:
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/sky_tests.gd").new().run(self, lv)
		return _done()
	if "part=mood" in only:
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/mood_tests.gd").new().run(self, lv)
		return _done()
	if "part=fx" in only: # pictures of effects, best with level=test_fx
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/fx_film.gd").new().run(self, lv)
		return _done()
	if "part=aim" in only: # a gamepad and the powers of the gods; best with level=playground
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/aim_tests.gd").new().run(self, lv)
		return _done()
	if "part=playground" in only: # with level=playground
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/playground_tests.gd").new().run(self, lv)
		return _done()
	if "part=marks" in only: # with level=<id>: does the sign of every step stand where the step is?
		await load("res://slice/tests/mark_tests.gd").new().run(self, lv)
		return _done()
	if "part=arrive" in only: # with level=<id>: no enemy rises out of the ground or pops up in the picture
		await load("res://slice/tests/arrive_tests.gd").new().run(self, lv)
		return _done()
	if "part=goals" in only:
		await load("res://slice/tests/goal_tests.gd").new().run(self, main.level)
		return _done()
	if "part=ui" in only:
		await load("res://slice/tests/ui_tests.gd").new().run(self, lv)
		return _done()
	if "part=pad" in only:
		await load("res://slice/tests/pad_tests.gd").new().run(self, lv)
		return _done()
	if "part=powers" in only: # does the journey give every power?
		load("res://slice/tests/powers_tests.gd").new().run(self, lv)
		return _done()
	if "part=save" in only:
		await load("res://slice/tests/save_tests.gd").new().run(self, lv)
		return _done()
	if "part=look" in only:
		await load("res://slice/tests/look_tests.gd").new().run(self, lv)
		return
	if "part=passage" in only: # with level=<id>: the shared way in and out (slice/passage.gd)
		SlicePassage.walks = true
		await main._begin()
		await load("res://slice/tests/passage_tests.gd").new().run(self, lv)
		return _done()
	if "part=camera" in only: # with level=<id>: every move of the picture while a robot plays it
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/camera_tests.gd").new().run(self, lv)
		return _done()
	if "part=views" in only:
		await load("res://slice/tests/views_tests.gd").new().run(self, lv)
		return
	if "part=steps" in only:
		await load("res://slice/tests/steps_tests.gd").new().run(self, lv)
		return
	if "part=leap" in only:
		await load("res://slice/tests/leap_tests.gd").new().run(self, lv)
		return
	if "part=sea" in only:
		await load("res://slice/tests/sea_tests.gd").new().run(self, lv)
		return
	if "part=doors" in only: # with levels=<a folder with a copy of the level>
		await load("res://slice/tests/doors_tests.gd").new().run(self, lv)
		return
	if "part=falling" in only:
		await load("res://slice/tests/falling_tests.gd").new().run(self, lv)
		return
	if "part=ocean" in only: # Saagara's three steps, chapter 8
		await load("res://slice/tests/ocean_tests.gd").new().run(self, lv)
	if "part=script" in only: # orders written on the command line: slice/tests/script_tests.gd
		await load("res://slice/tests/script_tests.gd").new().run(self, lv)
		return
	if "part=stones" in only: # the bridge of floating stones, chapter 8
		await load("res://slice/tests/stones_tests.gd").new().run(self, lv)
		return
	if "part=play" in only: # a whole level in one go with real buttons
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/play_tests.gd").new().run(self, lv)
		return _done()
	if "part=chained" in only: # The Chained Sea Beasts, chapter 8
		await load("res://slice/tests/chained_tests.gd").new().run(self, lv)
		return
	if "part=beasts" in only:
		await load("res://slice/tests/beasts_tests.gd").new().run(self, lv)
		return
	if "part=helpers" in only:
		await load("res://slice/tests/helper_tests.gd").new().run(self, lv)
		return _done()
	if "part=music" in only: # best also with level=c5_65_court
		await load("res://slice/tests/music_tests.gd").new().run(self, lv)
		return _done()
	if "part=stone" in only:
		await main._begin()
		await load("res://slice/tests/stone_tests.gd").new().run(self, lv)
		return _done()
	if "part=waking" in only:
		RenderingServer.render_loop_enabled = false
		await main._begin()
		await load("res://slice/tests/waking_tests.gd").new().run(self, lv)
		return _done()
	if "part=leaves" in only:
		await main._begin()
		await load("res://slice/tests/leaves_tests.gd").new().run(self, lv)
		return _done()
	if "part=rings_live" in only: # with level=rw_rite_2: the same rings in real time, rakshasas on
		await main._begin()
		await load("res://slice/tests/rings_live.gd").new().run(self, lv)
		return _done()
	if "part=carry" in only:
		await main._begin()
		await load("res://slice/tests/carry_tests.gd").new().run(self, lv)
		return _done()
	if "part=crowd" in only: # with level=<id>: the drawn army, every man of it
		await main._begin()
		await load("res://slice/tests/crowd_tests.gd").new().run(self, lv)
		return _done()
	if "part=posts" in only:
		await main._begin()
		await load("res://slice/tests/posts_tests.gd").new().run(self, lv)
		return _done()
	if "part=road" in only: # with level=rw_road_2: the whole level with the real buttons
		RenderingServer.render_loop_enabled = false
		await main._begin()
		await load("res://slice/tests/road_tests.gd").new().run(self, lv)
		return _done()
	if "part=zoom" in only:
		await load("res://slice/tests/zoom_tests.gd").new().run(self, lv)
		return
	if "part=lightning" in only: # with level=test_lightning
		await load("res://slice/tests/lightning_tests.gd").new().run(self, lv)
		return
	if "part=fort" in only: # with level=rw_drowned_fort
		await load("res://slice/tests/fort_tests.gd").new().run(self, lv)
		return _done()
	if "part=dark" in only: # Karkasha in the dark, with level=rw_stranger
		await load("res://slice/tests/dark_tests.gd").new().run(self, lv)
		return _done()
	if "part=palace" in only: # with level=rw_stranger
		await load("res://slice/tests/palace_tests.gd").new().run(self, lv)
		return _done()
	if "part=rain" in only: # with level=rw_four_months [order=mill,weaver,shy]
		await load("res://slice/tests/rain_tests.gd").new().run(self, lv)
		return _done()
	if "part=own" in only: # with file=<name> level=<id>: the checks of one chapter's own mechanics, slice/tests/<name>.gd
		await main._begin()
		await _frames(5)
		for a in only:
			if a.begins_with("file="):
				await load("res://slice/tests/%s.gd" % a.substr(5)).new().run(self, lv)
		return _done()
	if "part=end" in only: # with level=<id>
		await main._begin()
		await _frames(5)
		await EndTests.run(self, lv)
		return _done()
	if "part=parts" in only or "part=shut" in only or "part=stray" in only or "part=well" in only or "part=hill" in only or "part=city" in only:
		await main._begin()
		if "part=shut" in only:
			ShutTests.run(self, lv)
		elif "part=stray" in only: # [draw=<file>]
			var to := ""
			for a in only:
				to = a.substr(5) if a.begins_with("draw=") else to
			StrayTests.run(self, lv, to)
		elif "part=well" in only:
			await WellTests.run(self, lv)
		elif "part=city" in only:
			await load("res://slice/tests/city_tests.gd").run(self, lv)
		elif "part=hill" in only:
			await HillTests.run(self, lv)
		else:
			await PartsTests.run(self, lv)
		_done()
		return
	if "part=how" in only:
		RenderingServer.render_loop_enabled = false # needs --fixed-fps; how_tests draws before a picture
		await main._begin()
		await HowTests.run(self, lv)
		_done()
		return
	if "part=side" in only:
		await main._begin()
		if lv.plan.d.id == "test_side":
			await SideTests.run(self, lv)
		else:
			await SideTests.run_level(self, lv)
		_done()
		return
	if "part=thrown" in only:
		await main._begin()
		await ThrownTests.run(self, lv)
		_done()
		return
	if "part=mountain" in only:
		await main._begin()
		await MountainTests.run(self, lv)
		_done()
		return
	if "part=golden" in only: # chapter 6, the small sun: level=test_small_sun and the levels rw_c2_25 to rw_c2_27
		await load("res://slice/tests/golden_tests.gd").new().run(self, lv)
		return
	if "part=fires" in only: # with level=test_fires
		await main._begin()
		await load("res://slice/tests/fires_tests.gd").new().run(self, lv)
		return
	if "part=twin" in only:
		await main._begin()
		await load("res://slice/tests/twin_tests.gd").new().run(self, main.level)
		return _done()
	if "part=grove" in only:
		await main._begin()
		await load("res://slice/tests/grove_tests.gd").new().run(self, main.level)
		return _done()
	if "part=streets" in only:
		await main._begin()
		await load("res://slice/tests/streets_tests.gd").new().run(self, main.level)
		return _done()
	if "part=farewell" in only:
		await main._begin()
		await load("res://slice/tests/farewell_tests.gd").new().run(self, main.level)
		return _done()
	if "part=pieces" in only:
		await load("res://slice/tests/pieces_tests.gd").new().run(self, lv)
		return
	if "part=hands" in only:
		await load("res://slice/tests/hands_tests.gd").new().run(self, lv)
		return
	if "part=builder" in only:
		await load("res://slice/tests/builder_tests.gd").new().run(self, lv)
		return
	if "part=ranks" in only:
		await load("res://slice/tests/ranks_tests.gd").new().run(self, lv)
		return _done()
	if "part=trial" in only:
		await load("res://slice/tests/trial_tests.gd").new().run(self, lv)
		return _done()
	if "part=treewatch" in only:
		await load("res://slice/tests/treewatch_tests.gd").new().run(self, lv)
		return _done()
	if "part=arts" in only:
		await load("res://slice/tests/arts_tests.gd").new().run(self, lv)
		return _done()
	if "part=boss" in only:
		await load("res://slice/tests/boss_tests.gd").new().run(self, lv)
		return _done()
	if "part=tale" in only:
		await load("res://slice/tests/tale_tests.gd").new().run(self, lv)
		return _done()
	if "part=trial" in only:
		await _trial(lv)
		return
	if "part=editor" in only:
		await load("res://slice/tests/editor_tests.gd").new().run(self, lv)
		return _done()
	if Array(only).any(func(a): return a.begins_with("hitch")):
		_watch()
	if "part=plan" in only:
		for q in SlicePlanCheck.of(lv):
			_check(not q.bad, "%s: %s %s" % [lv.plan.id, q.says, q.at])
		_check(lv.plan.trouble == "", "%s is read and checked" % lv.plan.id)
		return _done()
	if "part=tasks" in only: # with level=mango_groves
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/task_tests.gd").new().run(self, lv)
		return _done()
	if "part=first" in only: # with [level=<id>] [secs=90] [every=2.5] [skip=0]: the start of a level as a newcomer sees it, in pictures
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/walk_tests.gd").new().newcomer(self, lv)
		return _done()
	if "part=scene" in only: # with level=<id>, take=<step>: a great moment by itself
		RenderingServer.render_loop_enabled = "movie" in OS.get_cmdline_user_args() # warming up is not worth a drawn frame here
		if "motion" in only:
			get_tree().root.disable_3d = true
		await main._begin()
		if "motion" in only: # nor is the fine light
			lv.apply_quality(1)
			get_viewport().msaa_3d = Viewport.MSAA_DISABLED
			lv.env.volumetric_fog_enabled = false
		await _frames(5)
		var takes := [""]
		for a in only: # takes=night,morning: several, one after the other
			if a.begins_with("takes="):
				takes = Array(a.substr(6).split(","))
		for one in takes:
			await load("res://slice/tests/walk_tests.gd").new().scene(self, lv, one)
		return _done()
	if "part=talks" in only: # with level=<id>: a picture of every line that is spoken there
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/walk_tests.gd").new().talks(self, lv)
		return _done()
	if "part=walk" in only: # with level=<id>: a robot plays it from the first step to the last
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/walk_tests.gd").new().run(self, lv)
		return _done()
	if "part=gifts" in only: # with level=<id>: has he the power each step needs, also after a save is read?
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/gifts_tests.gd").new().run(self, lv)
		return _done()
	if "part=chain" in only: # with level=<id> take=a,b: scenes one right after the other, is any of them black?
		await load("res://slice/tests/chain_tests.gd").new().run(self, lv)
		return _done()
	if "part=honest" in only: # with level=<id>: the same robot without any help, does a player get to the end?
		await main._begin("continue" if "keep" in only else "start") # keep: from the save that quit_after= left behind
		await _frames(5)
		await load("res://slice/tests/honest_tests.gd").new().run(self, lv)
		return _done()
	if "part=pace" in only: # with level=<id>: what happens, second by second
		await main._begin()
		await load("res://slice/tests/pace_tests.gd").new().run(self, lv)
		return _done()
	if "part=blows" in only: # with level=<id>: a monkey at the buttons, and is anything where nothing can be?
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/blow_probe.gd").new().run(self, lv)
		return _done()
	if "part=careless" in only: # with level=<id>: real pad presses without any sense
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/careless_tests.gd").new().run(self, lv)
		return _done()
	if "part=winding" in only: # with level=<id>: is any shape inside out?
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/winding_tests.gd").new().run(self, lv)
		return _done()
	if "part=floating" in only: # with level=<id>: does anything hang in the air or lie buried?
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/floating_tests.gd").new().run(self, lv)
		return _done()
	if "part=soak" in only: # with level=<id>: a monkey at the buttons, and is anything where nothing can be?
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/soak_tests.gd").new().run(self, lv)
		return _done()
	if "part=journey" in only: # from=<id>: level after level in one sitting, as a player goes
		await _journey(lv)
		return
	if "part=birds" in only: # do they sit as well as fly, and never jump or sink?
		_birds(lv)
		_done()
		return
	if "part=lampmap" in only:
		load("res://slice/tests/save_tests.gd").new().lamp_map(self, lv)
		return _done()
	for a in only:
		if a.begins_with("part=save"):
			await load("res://slice/tests/save_tests.gd").new().across(self, lv, a.substr(5))
			return _done()
	if "part=stealth" in only:
		await main._begin()
		await _frames(5)
		await load("res://slice/tests/stealth_tests.gd").new().run(self, lv)
		return _done()
	if not "part=story" in only:
		load("res://slice/tests/move_tests.gd").new().run(self, lv.world)
	if "part=moves1" in only or "part=moves2" in only:
		return _done()
	_check(lv.wildlife.size() >= 2, "wildlife placed")
	for a in lv.wildlife:
		_check(lv.corruption_at(a.home.x, a.home.z) < 0.3, "%s lives in healthy jungle" % a.kind)
	await main._begin()
	await _frames(5)
	var h := lv.hero
	_check(h.visible and lv.mode == "play", "play starts")
	await _wildlife(lv)
	await _controls(h)
	_check(lv.demons.size() == 17 and lv._live_demons() == 0, "camps stand guard from the start (%d)" % lv.demons.size())
	h.position = Vector3(0, 0, 12)
	await _frames(5)
	_check(lv._live_demons() == 0, "guards do not see him from afar")
	h.position = Vector3(0, 0, 27)
	h.max_hp = 1000.0
	h.hp = 1000.0
	await _frames(5)
	var camp: int = lv.plan.camps.values()[0].guards.size()
	for i in 80: # game time, not clock time: a busy computer runs slowly
		if lv._live_demons() == camp:
			break
		await get_tree().create_timer(0.1).timeout
	_check(lv._live_demons() == camp, "the whole camp wakes when he is near (%d)" % lv._live_demons())
	await _up_a_tree(lv)
	await _clear_group(lv, "a1")
	await _frames(3)
	_check("a1" in lv.camps_broken, "first camp breaks")
	h.position = lv.ground(lv.plan.lamp("shrine").at) + Vector3(0, 0, 2.5)
	h.hp = 40
	await _frames(2)
	lv.light_shrine()
	_check(h.hp == h.max_hp and lv.checkpoint.z > 50, "shrine heals and saves")
	# skip the second camp and walk straight in on Vikata
	h.position = Vector3(-3, 0, 112)
	await _frames(5)
	_check(lv.stage == "boss" and lv.boss != null, "boss wakes, second camp skipped")
	await get_tree().create_timer(1.8).timeout
	h.position = lv.plan.boss_at + Vector3(30, 0, 0)
	await _frames(3)
	_check(Vector2(h.position.x - lv.plan.boss_at.x, h.position.z - lv.plan.boss_at.z).length() <= lv.plan.ring, "the ring of smoke holds him in the fight")
	# a fall in the fight: the ring drops and Vikata waits again
	h.invuln = 0.0
	h.dodge_t = 0.0
	h.take_hit(9999, h.position + Vector3.FORWARD)
	lv._respawn()
	lv._respawn_t = -1.0 # not a second time by itself
	await _frames(3)
	_check(lv.stage == "roam" and lv.world.ring_r == 0.0, "the ring opens when he falls")
	h.position = Vector3(-3, 0, 112)
	await _frames(5)
	_check(lv.stage == "boss" and is_instance_valid(lv.boss), "and the fight can start again")
	await get_tree().create_timer(1.8).timeout
	var b := lv.boss
	# real combat: swing at the boss until the next stage, then the warband comes
	h.hp = 9999
	h.max_hp = 9999
	for i in 400:
		if b.stage > 0:
			break
		h.position = b.position + b.forward() * 2.6
		h.facing = b.facing + PI
		lv.hero_strike(h, SliceMoves.M.g4)
		await _frames(2)
	_check(b.stage == 1, "real blows bring him to his second stage")
	var since := lv.elapsed
	while lv.elapsed - since < 20.0: # seconds of play, however fast the frames go
		if b.summons_done >= 1 and b.state != "call":
			break
		h.hp = 9999
		await _frames(1)
	_check(b.summons_done >= 1, "boss summons its warband")
	for i in 2: # the last stage, then his knees
		b._set_state("chase")
		b.take_hit(99999, h.global_position)
	for i in 300:
		if b.st_t > 0.7:
			break
		await _frames(1)
	b.take_hit(1, h.global_position)
	await get_tree().create_timer(2.0, true, false, true).timeout
	_check(lv.stage == "won" and lv.world.ring_r == 0.0, "boss dies, the ring opens and the slice is won")
	Engine.time_scale = 1.0
	# hero death and respawn
	lv.stage = "roam" # once the level is won nothing harms him
	h.max_hp = 100
	h.hp = 1
	h.invuln = 0
	h.dodge_t = 0
	h.take_hit(10, h.global_position + Vector3.FORWARD)
	_check(h.dead, "hero can die")
	lv._respawn()
	_check(not h.dead and h.hp == h.max_hp, "hero respawns")
	_done()


func _birds(lv: SliceLevel) -> void:
	lv.hero.position = Vector3(500, 0, 500)
	for a in lv.wildlife.filter(func(q): return q.kind == "myna"):
		a.set_process(false)
		var spent := {}
		var worst := 0.0
		for i in 60 * 120:
			var was: Vector3 = a.position
			a.tick(1.0 / 60.0)
			worst = maxf(worst, was.distance_to(a.position))
			spent[a.state] = spent.get(a.state, 0.0) + 1.0 / 60.0
		var sat: float = spent.get("sit", 0.0) + spent.get("peck", 0.0)
		_check(sat > 30.0 and sat < 112.0 and worst < 0.75, "a myna sits %.0f of 120 s, biggest step %.2f m %s" % [sat, worst, spent])


static var _lost := 0 ## failures in the levels before this one


func _journey(lv: SliceLevel) -> void:
	var id: String = lv.plan.id
	for a in OS.get_cmdline_user_args():
		if a.begins_with("from=") and main.next_place == "" and id == "prologue":
			main.open_level(a.substr(5), "start")
			return
	main.next_place = ""
	await main._begin("start")
	await _frames(5)
	await load("res://slice/tests/walk_tests.gd").new().run(self, lv)
	_check(int(SliceSave.part("levels", {}).get(id, {}).get("done", 0)) > 0, "%s is kept as finished" % id)
	var next := SliceCampaign.after(id)
	_check(next == "" or SliceCampaign.now() == next, "%s leads to %s" % [id, next])
	print("JOURNEY %s: %s | skills %s | memory %d MB" % [id, "ok" if fails == 0 else "FAIL", SliceSave.part("satchel", {}), OS.get_static_memory_usage() / 1048576])
	_lost += fails
	if next == "":
		fails = _lost
		return _done()
	main.open_level(next, "start")


func _done() -> void:
	# a script that does not load runs no checks: that is no pass
	if checks == 0 or not main.level or not main.level.hero:
		fails += 1
		print("  FAIL nothing was checked: did every script load?")
	print("SLICE TESTS: %s (%d failed)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)


## The real buttons, through the real hero.
func _controls(h: SliceHero) -> void:
	h.position = Vector3(0, 0, 4)
	await _frames(3)
	var y := h.position.y
	var at := h.position
	Input.action_press("s_jump")
	var top := 0.0
	for i in 40:
		await get_tree().process_frame
		top = maxf(top, h.position.y - y)
		if h.mover.grounded() and i > 5:
			break
	Input.action_release("s_jump")
	_check_camera()
	_check(top > 1.0 and Vector2(h.position.x - at.x, h.position.z - at.z).length() < 0.2, "the jump button jumps up (%.1f m)" % top)
	await get_tree().create_timer(0.8).timeout
	at = h.position
	h.dodge_cd = 0.0
	await get_tree().process_frame
	Input.action_press("s_dodge")
	await get_tree().create_timer(0.6).timeout
	Input.action_release("s_dodge")
	_check(h.position.distance_to(at) > 2.5 and absf(h.position.y - at.y) < 0.6, "the dodge button dodges (%.1f m)" % h.position.distance_to(at))


## Up a tree the claws cannot reach him, but thrown rocks can.
func _up_a_tree(lv: SliceLevel) -> void:
	var h := lv.hero
	h.max_hp = 1000.0
	h.hp = 1000.0
	var best: SliceWorld.Limb = null
	for k in lv.world.limbs:
		for l in lv.world.limbs[k]:
			if l.nexts.is_empty() and l.steep() and l.b.y > 5.0 and (best == null or Vector2(l.b.x, l.b.z - 28).length() < Vector2(best.b.x, best.b.z - 28).length()):
				best = l
	h.mover.pos = best.b
	h.mover._stand()
	h.position = h.mover.pos
	await _frames(2)
	_check(h.mover.floor_kind == "perch", "he can sit at the top of a tree by the camp")
	var threw := false
	for i in 80:
		await get_tree().create_timer(0.1).timeout
		for b in lv.bolts:
			threw = threw or b.fx == "dust"
		if threw:
			break
	_check(threw, "grunts throw rocks at him up there")
	h.max_hp = 100.0
	h.hp = 100.0


func _wildlife(lv: SliceLevel) -> void:
	var h := lv.hero
	for a in lv.wildlife:
		a.set_process(false)
	var dog: SliceWildlife = lv.wildlife.filter(func(a): return a.kind == "dhole")[0]
	h.position = dog.position + Vector3(-7, 0, 0)
	_run(dog, 0.5)
	_check(dog.state == "watch", "dhole watches the hero (%s)" % dog.state)
	h.position = dog.position + Vector3(-3, 0, 0)
	_run(dog, 0.2)
	_check(dog.state == "flee", "dhole bolts when he is close (%s)" % dog.state)
	_run(dog, 4.0)
	_check(dog.state == "hidden" and dog._hero_dist(dog.position) > 10.0, "dhole reaches the trees (%s)" % dog.state)
	h.position = dog.home + Vector3(-20, 0, 0)
	_run(dog, 40.0)
	_check(dog.position.distance_to(dog.home) < 5.0, "dhole comes back later (%s)" % dog.state)
	var kite: SliceWildlife = lv.wildlife.filter(func(a): return a.state == "perched")[0]
	h.position = kite.home + Vector3(-2.5, 0, -2.5)
	_run(kite, 3.0)
	_check(kite.state == "circle", "kite takes off (%s)" % kite.state)
	var low := INF
	var far := 0.0
	for i in 600:
		_run(kite, 1.0 / 60.0)
		low = minf(low, kite.position.y - lv.height_at(kite.position.x, kite.position.z))
		far = maxf(far, Vector2(kite.position.x - kite.home.x, kite.position.z - kite.home.z).length())
	_check(low > 1.4 and far < 12.0, "kite stays up and near home (low %.1f, far %.1f)" % [low, far])
	h.position = kite.home + Vector3(-30, 0, 0)
	_run(kite, 60.0)
	_check(kite.state == "perched" and kite.position.distance_to(kite.perch) < 0.05, "kite lands on its perch (%s)" % kite.state)
	for a in lv.wildlife:
		a.set_process(true)


func _run(a: SliceWildlife, secs: float) -> void:
	for i in maxi(1, int(secs * 60)):
		a.anim.advance(1.0 / 60.0)
		a.tick(1.0 / 60.0)


func _clear_group(lv: SliceLevel, g: String) -> void:
	for d in lv.demons.duplicate():
		if is_instance_valid(d) and not d.dead and d.group == g:
			if d.state in ["dormant", "emerge"]:
				d.wake()
				d.state = "chase"
			d.take_hit(d.hp * 9.0 + 1, lv.hero.global_position)
			await _frames(1)


## From the editor into play, and back: the scene is built anew each time.
static var _leg := 0
static var _score := [0, 0]
static var _was := ""

func _trial(lv: SliceLevel) -> void:
	fails = _score[0]
	checks = _score[1]
	_leg += 1
	match _leg:
		1:
			SlicePlan.dir = "user://test_levels/"
			SliceDesk.open("mango_groves")
			var d := SliceDesk.now()
			d.name = "Tried Out"
			SliceDesk.remember(d)
			SliceDesk.trying = true
			SliceDesk.from = Vector3(2, 0, 60)
			main.get_tree().reload_current_scene.call_deferred()
		2:
			_check(lv.plan.title == "Tried Out" and not lv.draft, "Play builds the level as it lies on the desk")
			_was = JSON.stringify(SliceSave.data)
			SliceSave.part("bag", {"wood": 0}).wood = 7
			await main._begin()
			await _frames(5)
			_check(Vector2(lv.hero.position.x - 2, lv.hero.position.z - 60).length() < 3.0, "and begins where the editor looked")
			lv.progress.want()
			lv.progress.save()
			main.leave()
		3:
			_check(SliceDesk.on and not SliceDesk.trying and lv.draft, "leaving the game leads back to the editor")
			_check(JSON.stringify(SliceSave.data) == _was, "the player's journey and satchel are as they were")
			main.add_child(SliceEditor.new())
			await _frames(3)
			_check(SliceDesk.steps.size() == 2 and SliceDesk.now().name == "Tried Out", "with everything that could be undone")
			SliceDesk.close()
			_done()
	_score = [fails, checks]


## With "hitch": says which frames took long (over hitch=<ms>, 60) and what came into the game just then.
func _watch() -> void:
	var over := 60.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("hitch="):
			over = float(a.substr(6))
	var came := {}
	get_tree().node_added.connect(func(n: Node) -> void:
		var s: Script = n.get_script()
		var k: String = s.resource_path.get_file() if s else String(n.get_parent().name if n.get_parent() else "") + "/" + n.get_class()
		came[k] = came.get(k, 0) + 1)
	var was := Time.get_ticks_usec()
	var n := 0
	while is_inside_tree():
		came.clear()
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		n += 1
		if (now - was) / 1000.0 > over:
			print("HITCH frame %d %.0f ms, new: %s" % [n, (now - was) / 1000.0, str(came).left(1500)])
		was = Time.get_ticks_usec()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _check(ok: bool, what: String) -> void:
	print(("  ok   " if ok else "  FAIL ") + what)
	checks += 1
	if not ok:
		fails += 1


## Wherever he stands or swims, the camera must have clear air to him.
func _check_camera() -> void:
	var lv: SliceLevel = main.level
	var spots := 0
	var blind := 0
	for x in range(-88, 90, 3):
		for z in range(-72, 194, 3):
			var f := Vector3(x, maxf(lv.height_at(x, z), SliceWorld.WATER - 0.9), z)
			spots += 1
			var pitch := lv._clear_pitch(f)
			var up := deg_to_rad(pitch)
			var c := f + Vector3(-0.7071 * cos(up), sin(up), -0.7071 * cos(up)) * lv.cam_dist
			if lv.height_at(c.x, c.z) > c.y - 0.2:
				blind += 1
	_check(blind == 0, "the camera never ends up inside a cliff (%d of %d places)" % [blind, spots])


func _process(_dt: float) -> void:
	if "timing" in OS.get_cmdline_user_args():
		_ft_n += 1
		if Time.get_ticks_msec() - _ft > 5000:
			print("      %d frames in 5 s, draws %s" % [_ft_n, RenderingServer.render_loop_enabled])
			_ft = Time.get_ticks_msec()
			_ft_n = 0
