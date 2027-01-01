extends Node
## Entry point of the dark build: title screen over the live burning grove,
## options, pause menu, the Prologue level and the end card.
##   --slice-shots   save review screenshots to shots/slice/
##   --slice-wildlife   save shots of the jungle animals
##   --old-enemies   play against the former rakshasas
##   --old-angada   play with the old stand-in body
##   --slice-angada   save shots of the new Angada in the jungle
##   --slice-autoplay   play the first fight by itself and save the frames
##   --slice-pieces   save a look at each temple piece by itself
##   --slice-lush   save stills of the land from fixed places
##   --slice-poly   the polygonal skin (trial) beside the game as it is
##   --slice-reel   every movement with every weapon, frame by frame, at the game's camera
##   --slice-crude  find models that show a cruder mesh of themselves close by
##   --slice-moves   film running, climbing, leaping and striking
##   --slice-fight   film the weapons, finishers and the tail hang
##   --slice-model   a new body for Angada from close by, every movement
##   --slice-bhakti  film name stones, mercy, the shield, the great tree and the Bhakti page
##   --slice-craft   film the trees, the crafted weapons and the satchel
##   --slice-traps   film lifting, throwing and every trap
##   --slice-ui   save a picture of every screen, sign and hint
##   --slice-editor   save pictures of the level editor at work
##   --slice-tasks   film The Mango Groves being played (level=mango_groves)
##   --slice-story   save pictures of talks, films and leaves of lore
##   --slice-mood   film the land sickening near rakshasas, and healing
##   --slice-sky   save pictures of every hour and weather
##   --slice-plants   film what plants do when touched (tests/plant_shots.gd)
##   --slice-look   pictures of any level from any place (tests/look_shots.gd)
##   --slice-map   draw the level from above as a plan
##   --slice-print   write down where everything stands, to compare versions
##   --slice-stealth   film sneaking and the Eight Watchers
##   --slice-tests   run the slice's automated checks
##   --run-tests / --screenshots   old 2D build checks (still kept)

const SETTINGS := "user://slice_settings.cfg"

static var next_level := "" ## which level to build when the scene is loaded again
static var next_place := "" ## and where to begin at once; "" shows the title

var level: SliceLevel
var hud: SliceHud
var menu: SliceMenu
var film: SliceFilm
var still: SliceStill ## the land rests behind the menu
var paused := false
var _played := false ## this land has been played in: whoever goes on gets a new one
var settings := {"master": 0.9, "music": 0.75, "effects": 0.9, "fullscreen": false, "shake": true, "calm": true, "free_look": true, "flashes": true, "quality": 1, "fps": false,
	"hints": true, "buttons": true, "text": 0, "hold_crouch": false, "vibration": 2, "dead_zone": 1, "aim_speed": 0.5, "aim_invert": false, "difficulty": 1, "parry_timing": SliceDifficulty.KINDS[1].timing, "camera": 0.5, "eased": {}}
var notes: SliceNotes ## the note key, F8
var films := false ## a check wants to see the films
var _testing := false ## filmed or checked by a script: keeps nothing, never pauses by itself


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if "--run-tests" in args or "--screenshots" in args:
		get_tree().change_scene_to_file.call_deferred("res://scenes/main.tscn")
		return
	_testing = Array(args).any(func(a): return a.begins_with("--slice-"))
	SliceSave.checked = _testing
	SlicePassage.walks = not _testing or "passage" in args # checks begin on the level's own spot
	add_to_group("keeps_settings")
	if not _testing:
		_load_settings()
		SliceDesk.settle()
	SlicePace.on = not _testing or "still" in args
	SlicePace.known = settings.eased
	SliceDesk.by_itself = not _testing
	setup_input()
	if _testing: # checks never touch the player's own journey
		var part := "".join(Array(args).filter(func(a): return a.begins_with("part="))).trim_prefix("part=")
		if part.trim_prefix("save").is_valid_int():
			part = "across" # one journey through several runs of the game
		SliceSave.dir = "user://test_saves/%s/" % (part if part != "" else "other") # so that checks can run side by side
		if not "keep" in args and next_level == "": # a journey through many levels goes on
			SliceSave.wipe()
	SliceSave.open()
	process_mode = Node.PROCESS_MODE_ALWAYS
	SliceHero.new_look = not "--old-angada" in args
	SliceRakshasa.old = "--old-enemies" in args
	SliceLevel.quality = int(settings.quality)
	SliceLevel.set_own_dist(settings.camera) # before the land is made: it says how far plants are drawn
	for a in args: # a check may ask for a grade of its own
		if a.begins_with("grade="):
			SliceLevel.quality = clampi(int(a.substr(6)), 0, 2)
	PolyGame.on = PolyGame.wanted()
	level = SliceLevel.new()
	level.plan = SliceDesk.plan() if SliceDesk.on else SlicePlan.open(_which_level(args))
	level.draft = SliceDesk.on and not SliceDesk.trying
	level.trial = SliceDesk.on and SliceDesk.trying
	level.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(level)
	if PolyGame.on:
		var poly := PolyGame.new()
		add_child(poly)
		poly.setup(level, not PolyGame.old_land())
	SliceDrawn.of(level)
	hud = SliceHud.new()
	hud.level = level
	add_child(hud)
	level.hud = hud
	hud.chart.setup(level, hud.board)
	menu = SliceMenu.new()
	menu.main = self
	add_child(menu)
	film = SliceFilm.new()
	add_child(film)
	var pace := SlicePace.new()
	pace.main = self
	add_child(pace)
	notes = SliceNotes.new()
	notes.main = self
	add_child(notes)
	level.story.reads.connect(_read)
	if not _testing or "still" in args: # checks look at the land behind the menu
		still = SliceStill.new()
		still.main = self
		add_child(still)
	_apply_settings()
	hud.set_play_visible(false)
	level.finished.connect(_on_finished)
	if SliceRound.wanted():
		add_child(SliceRound.new())
	if "--slice-passage" in args: # films beginnings and ends, level after level (tests/passage_film.gd)
		add_child(load("res://slice/tests/passage_film.gd").new())
	if "--slice-chain" in args: # from level to level to the end of the journey (tests/chain.gd)
		add_child(load("res://slice/tests/chain.gd").new())
	if "--slice-tests" in args:
		add_child(load("res://slice/tests/slice_tests.gd").new())
		return
	if "--slice-print" in args:
		add_child(load("res://slice/tests/land_print.gd").new())
		return
	if "--slice-take" in args:
		add_child(load("res://slice/tests/take_shots.gd").new())
		return
	if "--slice-map" in args:
		add_child(load("res://slice/tests/map_shot.gd").new())
		return
	if "--slice-closeup" in args:
		add_child(load("res://slice/tests/closeup.gd").new())
		return
	if "--slice-wildlife" in args:
		add_child(load("res://slice/tests/wildlife_shots.gd").new())
		return
	if "--slice-notes" in args:
		add_child(load("res://slice/tests/note_shots.gd").new())
		return
	if "--slice-birds" in args:
		add_child(load("res://slice/tests/bird_film.gd").new())
		return
	if "--slice-angada" in args:
		add_child(load("res://slice/tests/angada_shots.gd").new())
		return
	if "--slice-pieces" in args:
		add_child(load("res://slice/tests/piece_shots.gd").new())
		return
	if "--slice-poly" in args:
		add_child(load("res://slice/tests/poly_shots.gd").new())
		return
	if "--slice-lush" in args:
		add_child(load("res://slice/tests/lush_shots.gd").new())
		return
	if "--slice-mood" in args:
		add_child(load("res://slice/tests/mood_shots.gd").new())
		return
	if "--slice-sky" in args:
		add_child(load("res://slice/tests/sky_shots.gd").new())
		return
	if "--slice-crude" in args:
		add_child(load("res://slice/tests/crude.gd").new())
		return
	if "--slice-reel" in args:
		add_child(load("res://slice/tests/reel.gd").new())
		return
	if "--slice-moves" in args:
		add_child(load("res://slice/tests/move_shots.gd").new())
		return
	if "--slice-stealth" in args:
		add_child(load("res://slice/tests/stealth_shots.gd").new())
		return
	if "--slice-craft" in args:
		add_child(load("res://slice/tests/craft_shots.gd").new())
		return
	if "--slice-traps" in args:
		add_child(load("res://slice/tests/trap_shots.gd").new())
		return
	if "--slice-allies" in args:
		add_child(load("res://slice/tests/ally_shots.gd").new())
		return
	if "--slice-bhakti" in args:
		add_child(load("res://slice/tests/devotion_shots.gd").new())
		return
	if "--slice-editor" in args:
		add_child(load("res://slice/tests/editor_shots.gd").new())
		return
	if "--slice-tasks" in args:
		add_child(load("res://slice/tests/task_shots.gd").new())
		return
	if "--slice-story" in args:
		add_child(load("res://slice/tests/story_shots.gd").new())
		return
	if "--slice-ui" in args:
		add_child(load("res://slice/tests/ui_shots.gd").new())
		return
	if "--slice-boss" in args:
		add_child(load("res://slice/tests/boss_shots.gd").new())
		return
	if "--slice-model" in args:
		add_child(load("res://slice/tests/model_shots.gd").new())
		return
	if "--slice-styles" in args:
		add_child(load("res://slice/tests/styles_shots.gd").new())
		return
	if "--slice-fight" in args:
		add_child(load("res://slice/tests/fight_shots.gd").new())
		return
	if "--slice-heavy" in args:
		add_child(load("res://slice/tests/heavy_test.gd").new())
		return
	if "--slice-speed" in args:
		add_child(load("res://slice/tests/speed_shot.gd").new())
		return
	if "--slice-group" in args:
		add_child(load("res://slice/tests/group_shot.gd").new())
		return
	if "--slice-blockyfilm" in args:
		add_child(load("res://slice/tests/blocky_film.gd").new())
		return
	if "--slice-autoplay" in args:
		add_child(load("res://slice/tests/autoplay.gd").new())
		return
	if "--slice-plants" in args:
		add_child(load("res://slice/tests/plant_shots.gd").new())
		return
	if "--slice-look" in args:
		add_child(load("res://slice/tests/look_shots.gd").new())
		return
	if "--slice-shots" in args:
		add_child(load("res://slice/tests/slice_shots.gd").new())
		return
	if SliceDesk.on:
		if SliceDesk.trying:
			_begin()
		else:
			add_child(SliceEditor.new())
		return
	if next_place != "":
		var place := next_place
		next_place = ""
		menu.wait_for(level.plan.title) # the page stays, with no black frames, until the level is ready
		begin_from(place)
		return
	show_title()


## The one asked for, else that of the journey under way, else the first.
func _which_level(args: Array) -> String:
	for a: String in args:
		if a.begins_with("level="):
			return a.substr(6)
	var id := next_level
	next_level = ""
	if id == "":
		id = str(SliceSave.part("run", {}).get("level", ""))
	return id if SlicePlan.exists(id) else "blocky_kishkindha" if PolyGame.trial() else "prologue"


static func setup_input() -> void:
	SliceKeys.setup()


func _input(ev: InputEvent) -> void:
	if level == null or notes and notes.open:
		return
	if SliceKeys.notice(ev):
		get_tree().call_group("shows_buttons", "queue_redraw")
		_pointer()
	level.using_pad = SliceKeys.pad
	if level.mode == "play" and not paused:
		if SliceKeys.hit(ev, "s_pause"):
			toggle_pause()
			get_viewport().set_input_as_handled()
		elif SliceKeys.hit(ev, "s_moves"):
			toggle_pause(true)
			get_viewport().set_input_as_handled()
		elif SliceKeys.hit(ev, "s_map"):
			if SliceKeys.held("s_bag"): # tapped the map, held the satchel
				_map_t = 0.0
			else:
				toggle_pause(false, false, true)
			get_viewport().set_input_as_handled()
		elif SliceKeys.hit(ev, "s_bag") and not level.hero.dead:
			toggle_pause(false, true)
			get_viewport().set_input_as_handled()


var _map_t := -1.0 ## how long the button of map and satchel has been held


func _process(_dt: float) -> void:
	SliceKeys.beat()
	if _map_t < 0.0:
		return
	if level.mode != "play" or paused:
		_map_t = -1.0
		return
	_map_t += get_process_delta_time() / maxf(Engine.time_scale, 0.01)
	if not Input.is_action_pressed("s_map"):
		_map_t = -1.0
		toggle_pause(false, false, true)
	elif _map_t > SliceKeys.LONG and not level.hero.dead:
		_map_t = -1.0
		toggle_pause(false, true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and SliceDesk.on and SliceDesk.by_itself:
		SliceDesk.close()
	if what == NOTIFICATION_WM_CLOSE_REQUEST and level and level.progress:
		level.progress.save()
	# he switches to another window in the middle of a fight
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and level and level.mode == "play" and not paused and not _testing and not film.playing():
		toggle_pause()


# ------------------------------------------------------------------ what the menus ask for
func show_title() -> void:
	get_tree().paused = false
	paused = false
	level.mode = "title"
	hud.set_play_visible(false)
	menu.title()
	_pointer()
	if SliceSave.trouble != "":
		menu.say(SliceSave.trouble)
		SliceSave.trouble = ""


## From a menu. Waits until the button that chose it is no longer "just pressed".
func begin_from(place: String, id := "") -> void:
	if place == "continue":
		id = level.progress.run().level
	if _played or id != "" and id != level.plan.id:
		open_level(id if id != "" else level.plan.id, place)
		return
	var film_first: bool = place == "start" and not level.story.film("opening").is_empty()
	if film_first or menu.page != "wait": # a loading page that stands already stays whole until the level is ready
		menu.close()
	hud.fade.color.a = 1.0
	if film_first:
		await _show("opening")
	await get_tree().process_frame
	await get_tree().process_frame
	_begin(place)


## The game's own level in the place of his version, or the other way round: the land that stands is out of date.
func original_back(id: String) -> bool:
	_played = true
	return SliceOwnLevels.back(id)


## Opens the level editor: "" makes a new level.
func edit(id: String, only_play := false) -> void:
	if id == "":
		SliceDesk.fresh()
	else:
		SliceDesk.open(id)
	SliceDesk.only_play = only_play # a level of one's own never takes the place of the journey
	SliceDesk.trying = only_play
	menu.wait_for("The level editor" if not only_play else SlicePlan.open(id).title)
	for i in 3:
		await get_tree().process_frame
	get_tree().paused = false
	level.audio.score.leave(get_tree().root)
	get_tree().reload_current_scene()


## Builds another level, and begins it at this place.
func open_level(id: String, place := "") -> void:
	next_level = id
	next_place = place
	menu.wait_for(SlicePlan.open(id).title)
	for i in 3: # the page must be seen before the work begins
		await get_tree().process_frame
	get_tree().paused = false
	Engine.time_scale = 1.0
	SlicePassage.of(level).tell("left")
	level.audio.score.leave(get_tree().root)
	get_tree().reload_current_scene()


func _begin(place := "start") -> void:
	menu.close()
	hud.fade.color.a = 1.0
	SlicePace.settle(level)
	save_settings()
	if not _testing or "loading" in OS.get_cmdline_user_args():
		menu.wait_for(level.plan.title) # a dark screen would look as if the game had stopped
	await SliceWarm.run(level)
	menu.close()
	level.progress.keeps = not SliceDesk.trying and not level.plan.d.playground
	level.start_play(place)
	SliceDesk.whole_way = SliceDesk.trying and SliceDesk.from == Vector3.INF and not SliceDesk.fight
	if SliceDesk.trying and SliceDesk.from != Vector3.INF:
		level.stand_at(SliceDesk.from)
	if SliceDesk.trying and SliceDesk.fight:
		SliceDesk.fight = false
		level.own_trial.fight()
	hud.set_play_visible(true)
	hud.fade_to(0.0, 1.1)
	_pointer()


func toggle_pause(to_moves := false, to_bag := false, to_map := false) -> void:
	paused = not paused
	if paused:
		get_tree().paused = true
		SliceKeys.still()
		level.progress.save()
		Engine.time_scale = 1.0 # a blow may have slowed time; the level sets it again
		if to_moves:
			menu.moves(toggle_pause)
		elif to_bag:
			menu.satchel(toggle_pause)
		elif to_map:
			menu.chart(toggle_pause)
		else:
			menu.pause()
	else:
		menu.close()
		await get_tree().process_frame
		await get_tree().process_frame
		get_tree().paused = paused
	_pointer()


## Pause menu: give up this fight and stand at the last lamp again.
func last_light() -> void:
	toggle_pause()
	hud.fade.color.a = 1.0
	hud.fade_to(0.0, 1.2)
	level.back_to_light()


func leave() -> void:
	await notes.ask(false)
	level.progress.save()
	SlicePassage.of(level).tell("left")
	SliceDesk.trying = false # tried out from the editor: back to it
	if SliceDesk.only_play:
		SliceDesk.close()
	Engine.time_scale = 1.0
	if PolyGame.on and not SliceDesk.on: # the title covers the land: it need not be built again to be hidden
		_played = true
		paused = false
		level.mode = "title"
		hud.visible = false # with whatever stood on it, words or the death of the hero; every way back builds it anew
		level.story.box.visible = false
		level.audio.score.hush()
		menu.title()
		get_tree().paused = true # the land behind it stands still and makes no sound
		_pointer()
		return
	menu.wait_for("Main menu" if not SliceDesk.on else "The level editor")
	for i in 3: # the page must be seen before the work begins
		await get_tree().process_frame
	get_tree().paused = false
	level.audio.score.leave(get_tree().root)
	get_tree().reload_current_scene()


## A film out of the level's story, over everything; the land stands still behind it.
func _show(what: String) -> void:
	var pictures := level.story.film(what)
	if _testing and not films or pictures.is_empty():
		return
	get_tree().paused = true
	get_viewport().disable_3d = true
	film.play(pictures)
	await film.over
	get_viewport().disable_3d = false
	get_tree().paused = false


## He picked up a bundle of palm leaves: the game waits while he reads.
func _read(card: String) -> void:
	if level.mode == "play" and not paused:
		paused = true
		get_tree().paused = true
		menu.leaf(card)
		_pointer()


func _on_finished(stats: Dictionary) -> void:
	if SliceDesk.trying and SliceDesk.whole_way:
		SliceOwnLevels.finished(SliceDesk.steps[SliceDesk.at]) # it can be finished: own_levels.gd
	level.hero.input_enabled = false
	hud.set_play_visible(false)
	await _show("ending")
	if SliceCampaign.goes_on(level.plan.id) == "":
		await notes.ask(true)
	var on := SliceCampaign.goes_on(level.plan.id) if not SliceDesk.trying and (not _testing or "chain" in OS.get_cmdline_user_args()) else ""
	if on != "": # the same level goes on in another place
		begin_from("start", on)
		return
	if not SliceDesk.trying and SliceCampaign.after(level.plan.id) == "" and SliceCampaign.all().any(func(q): return q.id == level.plan.id) and (not _testing or "last_words" in OS.get_cmdline_user_args()):
		var words := SliceLastWords.new() # the last level of all: the names, then the home screen
		add_child(words)
		await words.over
		leave()
		return
	menu.finished(stats)
	_pointer()


## In play the pointer is a small ring that aims his blows; in menus a hand's
## arrow. With a gamepad there is none.
func _pointer() -> void:
	if DisplayServer.get_name() == "headless":
		return
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if SliceKeys.pad else Input.MOUSE_MODE_VISIBLE
	var play: bool = level.mode == "play" and not paused
	Input.set_custom_mouse_cursor(load("res://slice/ui/icons/%s.svg" % ("ring" if play else "arrow")), Input.CURSOR_ARROW, Vector2(20, 20) if play else Vector2(5, 3))


## A setting was changed in the menu.
func change(key: String, v: Variant) -> void:
	settings[key] = v
	if key == "difficulty":
		settings.parry_timing = SliceDifficulty.KINDS[int(v)].timing
	_apply_settings()
	if key == "vibration":
		SliceKeys.still()
		SliceKeys.feel("choice") # so that he feels what he chose
	if key == "quality":
		level.apply_quality(int(v))
	if key == "camera":
		level.show_own_dist()
	if still:
		still.again()
	save_settings()


# ------------------------------------------------------------------ settings
func _load_settings() -> void:
	SliceScribe.finish()
	var c := ConfigFile.new()
	if c.load(SETTINGS) != OK:
		return
	for k in settings:
		settings[k] = c.get_value("s", k, settings[k])
	if not c.has_section_key("s", "parry_timing"): # kept by an older version
		settings.parry_timing = SliceDifficulty.KINDS[clampi(int(settings.difficulty), 0, 2)].timing
	SliceKeys.take_back(c.get_value("keys", "layouts", {}), c.get_value("keys", "custom", {}))
	SliceCoach.learned = c.get_value("coach", "learned", {})


func save_settings() -> void:
	if _testing:
		return
	var c := ConfigFile.new()
	for k in settings:
		c.set_value("s", k, settings[k])
	c.set_value("keys", "layouts", SliceKeys.to_keep())
	c.set_value("coach", "learned", SliceCoach.learned)
	SliceScribe.later("settings", _put.bind(c.encode_to_text())) # in the middle of play: a disk may be slow


static func _put(text: String) -> void:
	var f := FileAccess.open(SETTINGS, FileAccess.WRITE)
	if f:
		f.store_string(text)


func _exit_tree() -> void:
	if level and is_instance_valid(level.passage):
		level.passage.tell("left")
	SliceScribe.finish()
	SliceLevel.forget_fliers()


func _apply_settings() -> void:
	for pair in [["Master", "master"], ["Music", "music"], ["Effects", "effects"]]:
		var i := AudioServer.get_bus_index(pair[0])
		if i >= 0:
			AudioServer.set_bus_volume_db(i, linear_to_db(maxf(settings[pair[1]], 0.0001)))
	SliceCoach.enabled = settings.hints
	SliceWeather.flashes = settings.flashes
	SliceViews.calm = settings.calm
	SliceGaze.on = settings.free_look
	SliceHero.hold_crouch = settings.hold_crouch
	SliceDifficulty.level = clampi(int(settings.difficulty), 0, 2)
	SliceDifficulty.timing = clampi(int(settings.parry_timing), 1, SliceDifficulty.TIMING.size())
	if settings.vibration is bool: # kept by an older version: on or off
		settings.vibration = 2 if settings.vibration else 0
	SliceKeys.strength = [0.0, 0.45, 0.75, 1.0][int(settings.vibration)]
	SliceLevel.set_own_dist(settings.camera)
	SliceKeys.aim_speed = pow(2.5, settings.aim_speed * 2.0 - 1.0) # 50 is as it always was; 0.4 to 2.5 times
	SliceKeys.aim_up = -1.0 if settings.aim_invert else 1.0
	var zone: float = [0.12, 0.2, 0.32][int(settings.dead_zone)]
	if not is_equal_approx(zone, SliceKeys.dead_zone):
		SliceKeys.dead_zone = zone
		SliceKeys.setup()
	get_window().content_scale_factor = [1.0, 1.15, 1.3][int(settings.text)]
	if level:
		level.shake_enabled = settings.shake
		hud.show_buttons = settings.buttons
		hud.show_fps(settings.fps)
	if not _testing and DisplayServer.get_name() != "headless":
		var want := DisplayServer.WINDOW_MODE_FULLSCREEN if settings.fullscreen else DisplayServer.WINDOW_MODE_MAXIMIZED
		if DisplayServer.window_get_mode() != want:
			DisplayServer.window_set_mode(want)
