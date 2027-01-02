class_name SliceLevel
extends Node3D
## Builds a level from its file (plan.gd): ground, cliffs, trees, ruins, river,
## fires, light. Runs the camera, the open rakshasa camps, the tasks and the
## boss, and owns hit feedback (hit-stop, numbers, blood, ash). What is solid
## is in world.gd. Nothing in here belongs to one level alone.

signal finished(stats)

const ENV := "res://slice/assets/env/"
const CAM_WING := 24.0
const CAM_PITCH := 49.0
const CAM_BOSS := 42.0
const CAM_SURVEY := 44.0 ## before a camp that has not noticed him
const CALM_TILT := 32.0 ## degrees a second the usual camera tilts at most with "Calm camera" on
const CALM_AIM := 34.0 ## and the picture as a whole, whatever moves the camera: a hill it must rise over, a leap off a lookout
const CAM_DIST := 12.1 ## 15% farther back than before v0.24
## The player's own camera distance (Settings, Picture): 1 = the usual one. The angle stays the same.
const CAM_NEAR := 0.7
const CAM_FAR := 1.5
static var own_dist := 1.0


var plan: SlicePlan ## the level's file; set before this enters the tree
var draft := false ## the editor's quick view: no wild plants, nobody plays
var views: SliceViews ## camera areas
var canopy: SliceCanopy ## treetops: which one he would reach, and how they give under him
var limits: SliceLimits ## which moves he has where (limits.gd)
var extras: Array[SliceExtra] = [] ## mechanics only this level has (extra.gd)
var pieces: SlicePieces ## puzzle pieces, when the level has any
var trial := false ## a level of one's own is being played: all powers, and a way back to building
var missions: Array[SliceTask] = [] ## the tasks of its file
var view: SliceStealthView
var pond: SlicePond
var mood: SliceMood ## the land under the rakshasas' shadow, and free of it
var trail := {} ## group -> [where they last saw him, when]
var scouts_freed := false
var hero: SliceHero
var hud: Node
var audio: SliceAudio
var cam: Camera3D
var demons: Array = []
var bag: SliceBag ## what he carries and has made (craft/)
var loose: SliceLoose ## what lies about to be lifted and thrown
var traps: SliceTraps
var tip_before := "" ## a hint somebody else gave last frame
var trap_tip := ""
var grove: SliceGrove ## the trees that give it
var devotion: SliceDevotion ## Bhakti: his good deeds, blessings and powers (devotion/)
var wildlife: Array = []
var bolts: Array = []
var played: SliceScene ## the great moment that is on just now
var orbs: Array = []
var mode := "title" ## title, play, done
var stage := "roam" ## roam, boss, won
var checkpoint := Vector3.ZERO: ## where he wakes after a fall; a new one is saved
	set(v):
		if not v.is_equal_approx(checkpoint):
			checkpoint = v
			if progress:
				progress.want()
var progress: SliceProgress
var lamps: Array[SliceLamp] = []
var shrine_lit := false
var world: SliceWorld
var leader: SliceLeader ## who goes ahead on the way; null where nobody does
var objectives := SliceObjectives.new() ## what the screen and the maps point to
var camps_broken: Array = []
var buildings: SliceBuildings
var meadow: SliceMeadow
var finds := SliceFinds.new() ## what he has found: all that the map tells
var lookouts: SliceLookouts ## high places, and the wide view from them
var ground_mask: Texture2D ## the soft noise that ground and grass share
var allies: SliceAllies ## companions who follow and fight (allies/)
var gifts: SliceGifts ## what a god has lent him (gifts/)
var events: SliceEvents ## tides, falling rocks, the people of the place
var story: SliceStory ## who talks, what is told (slice/stories/prologue.json)
var weather: SliceWeather ## the hour and the weather (weather/)
var arena: SliceArena ## Vikata's ground: the wall of smoke, pillars, the flood
var cam_pitch := CAM_PITCH
var boss: SliceDemon
var boss_started := false
var champion: SliceChampion ## a sub boss has the field (tasks/champion.gd)
var boss_met := false ## he has fought him before, and fell
var thickets := 0 ## patches of tall fern the rule for camps has grown
var using_pad := false
var mark := SliceEye.new(self) ## the foe he keeps his eye on, with a pad
var wheel_open := false ## he is choosing a weapon: time nearly stops
var shake_enabled := true
var elapsed := 0.0
var cam_dist := CAM_DIST
var styles: SliceStyles ## Veera, Dhanvin, Bhakta: the moves he has learned (styles/)
var om_view := 0.0 ## 1: he sits in meditation, the camera has come nearer and lower (devotion/meditation.gd)
var _kick := Vector3.ZERO
var _cam_pos := Vector3.ZERO
var _cam_focus := Vector3.ZERO
var _title_t := 0.0
var _hitstop_until := 0.0
var _scenes := {}
var _reinforced: Array = [] ## camps whose second wave has come
var _respawn_t := -1.0
var shrine_flame: Node3D
var _duck := 0.0 ## 1 when the camera has ducked under the crown
var _duck_view := Vector3(31, 0, 7) ## see _clear_view
var _duck_for := Vector3.INF ## the bough it was chosen for
var _duck_turn := 0.0
var _duck_pitch := 16.0
var mouth_view := 0.0 ## 1: he stands before the mouth of a cave, and the camera sinks so that all of it is seen (cave_mouth.gd)
var _room := 1.0 ## how wide the leaves fold open round him
var brush := SliceBrush.new() ## which plants somebody has touched
var woke_at := Vector3.INF ## where he came to himself after a fall; nobody looks there until he stirs
static var _globals_made := false
var env: Environment
var _won_t := -1.0


func _ready() -> void:
	progress = SliceProgress.new(self)
	if plan == null:
		plan = SlicePlan.open("prologue")
	checkpoint = plan.start
	SliceManners.lame = SliceChapters.of(plan.id) >= 6 # Laghu was hurt at the end of chapter 5
	if draft: # the level builder builds the land again and again: trees once made ready are kept
		var kind := str(plan.realm)
		if not _ready_trees.has(kind):
			_ready_trees[kind] = [{}, {}, {}, {}]
		_clear = _ready_trees[kind][0]
		_scenes = _ready_trees[kind][1]
		_woods = _ready_trees[kind][2]
		_dead_wood = _ready_trees[kind][3]
	for q: Dictionary in plan.d.extras: # mechanics of this level alone
		var x := SliceExtra.make(q)
		if x:
			x.lv = self
			extras.append(x)
	plan.extras = extras
	world = SliceWorld.new(plan)
	if not _globals_made:
		_globals_made = true
		RenderingServer.global_shader_parameter_add("hero_chest", RenderingServer.GLOBAL_VAR_TYPE_VEC3, Vector3(0, -1000, 0))
		RenderingServer.global_shader_parameter_add("hero_room", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 1.0)
		RenderingServer.global_shader_parameter_add("crown_at", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4())
		RenderingServer.global_shader_parameter_add("crown_give", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4())
	SliceMood.declare()
	RenderingServer.global_shader_parameter_set("fight_ring", Vector4())
	audio = SliceAudio.new()
	add_child(audio)
	bag = SliceBag.new(self)
	gifts = SlicePowers.new() if plan.d.playground or trial or not (plan.d.pieces.is_empty() and plan.d.extras.is_empty()) else SliceGifts.new() # puzzle pieces answer to an aimed power only
	add_child(gifts)
	gifts.setup(self)
	devotion = SliceDevotion.new()
	add_child(devotion)
	devotion.setup(self)
	styles = SliceStyles.new()
	add_child(styles)
	styles.setup(self)
	grove = SliceGrove.new()
	add_child(grove)
	grove.setup(self)
	_build_environment()
	_build_ground()
	var boulders := SliceBoulders.new()
	add_child(boulders)
	boulders.build(self)
	if not plan.d.stacks.is_empty():
		add_child(SliceSurf.new(self))
	_build_ruins()
	SlicePalace.build_all(self)
	SliceLitter.build(self)
	if plan.realm.sand > -50.0 and plan.realm.water in ["sea", "isle"]:
		add_child(SliceStrand.new(self))
	buildings = SliceBuildings.new()
	add_child(buildings)
	buildings.build(self)
	arena = SliceArena.new()
	add_child(arena)
	if not plan.boss.is_empty():
		arena.build(self, plan.boss_book(), plan.boss_at, plan.ring)
	for f in plan.d.tasks:
		var m := SliceTask.open(f)
		missions.append(m)
		add_child(m)
		m.lv = self
	_must_be_seen()
	_dress()
	meadow = SliceMeadow.new()
	add_child(meadow)
	if plan.realm.grass > 0.0 and (not draft or not plan.d.plants.is_empty()):
		meadow.build(self, ground_mask)
	var flutter := SliceFlutter.new()
	add_child(flutter)
	flutter.build(self, meadow.beds)
	_build_story_props()
	for line in plan.d.lamps:
		if line.get("great", false):
			_build_shrine(ground(line.at))
	for line in plan.d.lamps:
		var l := SliceLamp.new()
		add_child(l)
		l.setup(self, line)
		lamps.append(l)
	devotion.build()
	_plant_palms()
	_build_water()
	story = SliceStory.new()
	add_child(story)
	story.setup(self, plan.d.story)
	allies = SliceAllies.new()
	add_child(allies)
	allies.setup(self)
	for m in missions:
		m.build()
	traps = SliceTraps.new()
	add_child(traps)
	traps.setup(self)
	treewatch.setup(self)
	loose = SliceLoose.new()
	add_child(loose)
	loose.setup(self)
	world.measure_sight()
	world.measure_ways()
	traps.settle()
	view = SliceStealthView.new()
	add_child(view)
	view.setup(self)
	grove.ripen_all()
	_build_wildlife()
	cam = Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.5
	cam.far = 1100.0 # from the lookouts one sees the whole country
	add_child(cam)
	cam.current = true
	var embers := SliceFx.ambient_embers()
	embers.name = "Embers"
	add_child(embers)
	mood = SliceMood.new()
	add_child(mood)
	hero = SliceHero.new()
	add_child(hero)
	hero.position = plan.start
	hero.setup(self)
	hero.died.connect(_on_hero_died)
	hero.visible = false
	weather = SliceWeather.new()
	add_child(weather)
	weather.setup(self)
	mood.setup(self)
	canopy = SliceCanopy.new()
	add_child(canopy)
	canopy.setup(self)
	views = SliceViews.new()
	add_child(views)
	views.setup(self)
	gaze = SliceGaze.new()
	add_child(gaze)
	gaze.setup(self)
	guide = SliceGuide.new()
	add_child(guide)
	guide.setup(self)
	veil = SliceVeil.new()
	add_child(veil)
	veil.setup(self)
	limits = SliceLimits.new()
	limits.setup(self)
	lookouts = SliceLookouts.new()
	add_child(lookouts)
	lookouts.setup(self)
	if not plan.d.duel.is_empty():
		duel = SliceDuel.new()
		add_child(duel)
		duel.setup(self, plan.d.duel)
	events = SliceEvents.new()
	add_child(events)
	events.setup(self)
	gifts.used.connect(func(what, from, dir, reach):
		for m in missions:
			if not m.done and not m.waits():
				m.gifted(what, from, dir, reach)
		for x in extras:
			x.gifted(what, from, dir, reach))
	objectives.setup(self)
	finds.setup(self)
	if not draft and SliceWayside.leads_in(plan):
		leader = SliceLeader.new()
		add_child(leader)
		leader.setup(self)
	if plan.d.playground:
		playground = SlicePlayground.new()
		add_child(playground)
		playground.setup(self)
	elif trial:
		own_trial = SliceEditorTrial.new()
		add_child(own_trial)
		own_trial.setup(self)
	if pieces == null and not (plan.d.pieces.is_empty() and plan.d.extras.is_empty()):
		pieces = SlicePieces.new()
		add_child(pieces)
		pieces.setup(self)
		if gifts is SlicePowers:
			(gifts as SlicePowers).spots = pieces
	for x in extras:
		add_child(x)
		x.position = ground(x.d.at) if x.d.at != [0, 0] else Vector3.ZERO # without a place of its own it counts in the land's metres
		x.begin()
	SliceRehearsal.of(self)


# ------------------------------------------------------------------ world shape
static func _tree_turn(t: Array, luck: float) -> float:
	return float(t[4]) if t.size() > 4 else luck


func shape_dist(p: Vector2) -> float:
	return plan.trail_dist(p)


func height_at(x: float, z: float) -> float:
	return world.height(x, z)


## A place written [x, z] in a level's file, on the ground.
func ground(at: Array) -> Vector3:
	return Vector3(at[0], height_at(at[0], at[1]), at[1])


func aim_point() -> Vector3:
	if using_pad or cam == null or not is_inside_tree():
		var rs := Input.get_vector("s_aim_left", "s_aim_right", "s_aim_up", "s_aim_down")
		if gifts.pad and gifts.pad.pointing():
			return gifts.pad.at()
		if mark.on():
			return mark.foe.global_position
		if rs.length() > 0.3:
			var right := views.right()
			var fwd := views.ahead()
			return hero.global_position + (right * rs.x - fwd * rs.y) * 3.0
		return hero.global_position + hero.forward() * 3.0
	var mp := get_viewport().get_mouse_position()
	var o := cam.project_ray_origin(mp)
	var d := cam.project_ray_normal(mp)
	var on_wall := views.pointed(o, d)
	if on_wall != Vector3.INF:
		return on_wall
	var plane := Plane(Vector3.UP, hero.global_position.y + 1.0)
	var hit: Variant = plane.intersects_ray(o, d)
	if hit == null:
		return hero.global_position + hero.forward() * 3.0
	return hit


# ------------------------------------------------------------------ environment
func _build_environment() -> void:
	## Lush daytime Kishkindha jungle: warm afternoon sun, blue sky, light haze.
	var we := WorldEnvironment.new()
	env = Environment.new()
	var sky := Sky.new()
	var pano := PanoramaSkyMaterial.new()
	pano.panorama = load(ENV + "sky/kloofendal_48d_partly_cloudy_puresky_2k.hdr")
	sky.sky_material = pano
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.95
	env.ssao_enabled = true
	env.ssao_radius = 1.2
	env.ssao_intensity = 1.6
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.02
	env.glow_hdr_threshold = 1.2
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.006
	env.volumetric_fog_albedo = Color(0.85, 0.9, 0.95)
	env.volumetric_fog_anisotropy = 0.35
	env.volumetric_fog_length = 80.0
	env.volumetric_fog_ambient_inject = 0.25
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.74, 0.86)
	env.fog_density = 0.003
	env.fog_sky_affect = 0.0
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.12
	we.environment = env
	add_child(we)
	apply_quality(quality)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = Color(1.0, 0.9, 0.74)
	sun.light_energy = 2.1
	sun.rotation_degrees = Vector3(-50, 145, 0)
	sun.shadow_enabled = true
	_sun_shadows(sun)
	sun.light_volumetric_fog_energy = 0.9 # beams between the leaves
	sun.shadow_blur = 1.3
	sun.shadow_bias = 0.02 # near the sole; the last finger's breadth is filled by the marks of anim/soles.gd
	sun.shadow_normal_bias = 0.45
	add_child(sun)
	# rakshasa smoke hangs only over the corrupted clearings
	for c in plan.burnt:
		var fv := FogVolume.new()
		fv.size = Vector3(c.z * 2.2, 5.0, c.z * 2.2)
		fv.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
		fv.position = Vector3(c.x, 1.5, c.y)
		var fm := FogMaterial.new()
		fm.density = 0.07
		fm.albedo = Color(0.28, 0.25, 0.25)
		fm.height_falloff = 0.8
		fm.edge_fade = 0.6
		fv.material = fm
		fv.add_to_group("camp_smoke")
		add_child(fv)


## Two sheets of shadow are enough: the camera hangs 14 m above him, so the first one reaches past
## the fight and is as fine as the second of four was; four drew every tree crown up to four times (docs/SPEED.md).
func _sun_shadows(sun: DirectionalLight3D) -> void:
	sun.directional_shadow_max_distance = [26.0, 45.0, 45.0][quality] * maxf(own_dist, 1.0)
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1 = 0.1 if quality < 1 else 0.5


## Graphics: Low for weak machines, Medium the game as it is meant, High with finer edges, shade and
## more plants. All of it changes at once but for the number of plants, which is settled when a level is built.
## Who fights and what must be found looks the same on each: only the land, light and air grow plainer.
func apply_quality(q: int) -> void:
	quality = q
	env.ssao_enabled = q >= 2
	env.volumetric_fog_enabled = q >= 1
	env.glow_enabled = q >= 1
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 4096][q], true)
	RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW][q])
	RenderingServer.environment_set_volumetric_fog_volume_size(64 if q < 2 else 96, 48 if q < 2 else 64)
	# firelight: how many fires throw shadows, how soft, and whether the flame's wandering moves them
	SliceWeather.casters = [1, 3, 3][q] # High had 5: with five fires near, 60 fps fell to 46 on the RTX 2060
	FlickerLight.sway = [0.0, 1.0, 1.0][q]
	FlickerLight.soft = [0.0, 0.0, 0.0][q] # High as Medium: soft, finer fire shadows gave 37 fps among five fires on the RTX 2060 (First Feel 3: 58)
	FlickerLight.cube = false
	RenderingServer.positional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW][q])
	var vp := get_viewport()
	if vp:
		vp.positional_shadow_atlas_size = [2048, 4096, 4096][q]
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if q < 1 else Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = [0.6, 1.0, 1.0][q]
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if q < 1 else Viewport.SCREEN_SPACE_AA_DISABLED
		vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][q] # 2x when drawn smaller (pace.gd)
		SlicePace.fit(vp)
	if meadow:
		meadow.set_quality(q)
	if hero and hero.look:
		AngadaLook.set_fur(hero.model, q)
	var sun := get_node_or_null("Sun") as DirectionalLight3D
	if sun:
		_sun_shadows(sun)
	for m in get_children():
		if m.has_meta("shades"):
			m.visibility_range_end = float(m.get_meta("far")) * reach(0.7, q)
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q >= int(m.get_meta("shades")) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## How scorched the ground is by rakshasas, 0 to 1. Everything else is lush jungle.
func corruption_at(x: float, z: float) -> float:
	var c := 0.0
	for v in plan.burnt:
		var d := Vector2(x - v.x, z - v.y).length()
		c = maxf(c, 1.0 - smoothstep(v.z * 0.55, v.z, d))
	return c


func _tex(path: String) -> Texture2D:
	return load(ENV + path)


func _build_ground() -> void:
	## Drawn in 32 m tiles, so the land behind the camera costs nothing.
	const TILE := 32
	var mat := _ground_material()
	var i0 := 0
	while i0 < world.wide:
		var j0 := 0
		while j0 < world.deep:
			_ground_tile(i0, j0, mini(TILE, world.wide - i0), mini(TILE, world.deep - j0), mat)
			j0 += TILE
		i0 += TILE


static var _shade: StandardMaterial3D

static func _shade_only() -> StandardMaterial3D:
	if _shade == null:
		_shade = StandardMaterial3D.new()
	return _shade


static var _ready_trees := {} ## a kind of land -> its trees, for the level builder

## The level builder builds the land again after every change: the pieces of ground that are as they were are kept.
static var _tiles := {} ## Vector2i: where it lies -> [what it was made from, mesh]
var tiles := {} ## Vector2i -> the piece of ground lying there

func _tile_made_from(i0: int, j0: int, w: int, h: int) -> int:
	var row := world.wide + 1
	var a := maxi(i0 - 3, 0)
	var b := mini(i0 + w + 4, row)
	var here := Rect2(world.x0 + i0, world.z0 + j0, w, h)
	var rows := [world.x0, world.z0, w, h, world.dug]
	for s in plan.trail: # only paths and scorched ground that reach it colour it
		if here.grow(s[2] + 2.0).intersects(Rect2(s[0], Vector2.ZERO).expand(s[1]).grow(0.01)):
			rows.append(s)
	for f in plan.roads + plan.paving:
		if here.grow(2.0).intersects(SliceLines.bounds(f)):
			rows.append(hash([f.x, f.z, f.gap]))
	for v: Vector3 in plan.burnt:
		if here.grow(v.z).has_point(Vector2(v.x, v.y)):
			rows.append(v)
	for j in range(maxi(j0 - 3, 0), mini(j0 + h + 4, world.deep + 1)):
		rows.append(world.land.slice(j * row + a, j * row + b))
	return hash(rows)


## The ground was shaped by hand: lays this stroke on the land that is there and draws the pieces anew that it
## has touched. What stands on them moves when the whole land is built again.
func reshape(stroke: Dictionary) -> void:
	var a := Vector2(INF, INF)
	var b := -a
	for q in stroke.way:
		a = a.min(Vector2(q[0], q[1]))
		b = b.max(Vector2(q[0], q[1]))
	var more := Vector2.ONE * (float(stroke.wide) + 8.0)
	a -= more
	b += more
	var stony := world.heights # with the boulders that lie on the land
	world.heights = world.land
	SliceShape._stroke(world, stroke)
	world.land = world.heights
	world.heights = stony
	SliceShape._stroke(world, stroke)
	world.forget_steep()
	for t: Vector2i in tiles.keys():
		var r := Rect2(world.x0 + t.x, world.z0 + t.y, 32, 32)
		if r.intersects(Rect2(a, b - a)):
			var was: MeshInstance3D = tiles[t]
			_ground_tile(t.x, t.y, mini(32, world.wide - t.x), mini(32, world.deep - t.y), was.material_override)
			was.queue_free()


func _ground_tile(i0: int, j0: int, w: int, h: int, mat: Material) -> void:
	var from := 0
	var place := Vector2i(world.x0 + i0, world.z0 + j0)
	if draft:
		from = _tile_made_from(i0, j0, w, h)
		if _tiles.has(place) and _tiles[place][0] == from:
			return _lay_tile(i0, j0, _tiles[place][1], mat)
	var n := (w + 1) * (h + 1)
	var pos := PackedVector3Array()
	var nor := PackedVector3Array()
	var tan := PackedFloat32Array()
	var col := PackedColorArray()
	var uv := PackedVector2Array()
	pos.resize(n)
	nor.resize(n)
	col.resize(n)
	uv.resize(n)
	tan.resize(n * 4)
	var row := world.wide + 1
	var hs := world.land # the boulders on it are drawn by themselves
	for j in h + 1:
		for i in w + 1:
			var gi := i0 + i
			var gj := j0 + j
			var k := j * (w + 1) + i
			var x := float(world.x0 + gi)
			var z := float(world.z0 + gj)
			pos[k] = Vector3(x, hs[gj * row + gi], z)
			var dx := hs[gj * row + mini(gi + 1, world.wide)] - hs[gj * row + maxi(gi - 1, 0)]
			var dz := hs[mini(gj + 1, world.deep) * row + gi] - hs[maxi(gj - 1, 0) * row + gi]
			nor[k] = Vector3(-dx, 2.0, -dz).normalized()
			tan[k * 4] = 1.0
			tan[k * 4 + 3] = 1.0
			uv[k] = Vector2(1.0 if world.in_pit(x, z) else 0.0, 0.0 if plan.paving.is_empty() else 1.0 - smoothstep(-0.7, 0.7, plan.stone_dist(Vector2(x, z)))) # dug earth, a stone road
			var sd := shape_dist(Vector2(x, z))
			col[k] = Color(1.0 - smoothstep(-1.5, 1.2, sd), corruption_at(x, z), smoothstep(-3.3, -1.0, sd))
	var idx := PackedInt32Array()
	var crag: Array = [] ## the steep squares, cut as broken granite by themselves
	for j in h:
		for i in w:
			var a := j * (w + 1) + i
			if world.steep_square(i0 + i, j0 + j):
				crag.append(Vector2i(i, j))
				continue
			idx.append_array([a, a + 1, a + w + 2, a, a + w + 2, a + w + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = nor
	arr[Mesh.ARRAY_TANGENT] = tan
	arr[Mesh.ARRAY_COLOR] = col
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	if not idx.is_empty():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	if not crag.is_empty():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _crags(crag, i0, j0, w, col))
	if draft:
		_tiles[place] = [from, mesh]
	_lay_tile(i0, j0, mesh, mat)


func _lay_tile(i0: int, j0: int, mesh: ArrayMesh, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF # land that shades itself is covered with fine stripes
	var under := MeshInstance3D.new() # its shadow comes from the same land, lying a little deeper
	under.mesh = mi.mesh
	under.material_override = _shade_only()
	under.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	under.position.y = -0.3
	mi.add_child(under)
	add_child(mi)
	tiles[Vector2i(i0, j0)] = mi


## Cliffs and steep flanks: each square metre in nine, pushed out and in as
## blocks of split granite, every face with an edge of its own. At the border
## with gentler land nothing is moved, so there is no gap.
func _crags(squares: Array, i0: int, j0: int, w: int, col: PackedColorArray) -> Array:
	const K := 3
	var pos := PackedVector3Array()
	var nor := PackedVector3Array()
	var tan := PackedFloat32Array()
	var cs := PackedColorArray()
	var row := world.wide + 1
	var hs := world.land
	var made := {} # corners are shared by the squares round them: [place, how free, the land's own direction]
	for s: Vector2i in squares:
		var gi := i0 + s.x
		var gj := j0 + s.y
		var c := col[s.y * (w + 1) + s.x]
		var v: Array[Vector3] = []
		var soft: Array = []
		for b in K + 1:
			for a in K + 1:
				var key := Vector2i(gi * K + a, gj * K + b)
				if not made.has(key):
					made[key] = _crag_at(hs, row, gi, gj, a / float(K), b / float(K))
				v.append(made[key][0])
				soft.append(made[key])
		for b in K:
			for a in K:
				var q := b * (K + 1) + a
				# the shorter diagonal, so that edges run along the rock and not across it
				var turn: bool = v[q].distance_squared_to(v[q + K + 2]) > v[q + 1].distance_squared_to(v[q + K + 1])
				for t: Array in ([[q, q + 1, q + K + 1], [q + 1, q + K + 2, q + K + 1]] if turn else [[q, q + 1, q + K + 2], [q, q + K + 2, q + K + 1]]):
					var n := (v[t[2]] - v[t[0]]).cross(v[t[1]] - v[t[0]]).normalized()
					for p: int in t: # towards its border the rock goes over into the land, in shape and in colour
						var free: float = soft[p][1]
						pos.append(v[p])
						nor.append((soft[p][2] as Vector3).lerp(n, free).normalized())
						tan.append_array([1.0, 0.0, 0.0, 1.0])
						cs.append(Color(c.r, c.g, c.b, 0.0 if free > 0.35 else 1.0)) # no alpha: it is rock whichever way it faces
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = nor
	arr[Mesh.ARRAY_TANGENT] = tan
	arr[Mesh.ARRAY_COLOR] = cs
	return arr


func _crag_at(hs: PackedFloat32Array, row: int, gi: int, gj: int, u: float, v: float) -> Array:
	var k := gj * row + gi
	var h00 := hs[k]
	var h10 := hs[k + 1]
	var h01 := hs[k + row]
	var h11 := hs[k + row + 1]
	var y := lerpf(lerpf(h00, h10, u), lerpf(h01, h11, u), v)
	var p := Vector3(world.x0 + gi + u, y, world.z0 + gj + v)
	var free := lerpf(lerpf(world.crag_free(gi, gj), world.crag_free(gi + 1, gj), u), lerpf(world.crag_free(gi, gj + 1), world.crag_free(gi + 1, gj + 1), u), v)
	var flat := func(i: int, j: int) -> Vector3: # the same direction as the ground mesh has there
		return Vector3(hs[j * row + maxi(i - 1, 0)] - hs[j * row + mini(i + 1, world.wide)], 2.0, hs[maxi(j - 1, 0) * row + i] - hs[mini(j + 1, world.deep) * row + i]).normalized()
	var smooth: Vector3 = (flat.call(gi, gj) as Vector3).lerp(flat.call(gi + 1, gj), u).lerp((flat.call(gi, gj + 1) as Vector3).lerp(flat.call(gi + 1, gj + 1), u), v)
	if free <= 0.0:
		return [p, 0.0, smooth]
	# the slope as it is at the corners: the squares on both sides of an edge must push it the same way,
	# or the rock tears open where one patch of land ends and the next begins
	var gx := -smooth.x / maxf(smooth.y, 0.02)
	var gz := -smooth.z / maxf(smooth.y, 0.02)
	var out := Vector3(-gx, 0.7, -gz).normalized()
	var split := world.split.get_noise_3d(p.x, p.y * 1.7, p.z) # one number for each block
	var fine := world.split.get_noise_3d(p.x * 2.6 + 90.0, p.y * 3.4, p.z * 2.6)
	# a wall is drawn with long thin faces: small splits would hang on it like the folds of a curtain,
	# so it bulges in great rounded buttresses, and its faces take their light from the whole wall
	var wall := smoothstep(1.6, 4.0, Vector2(gx, gz).length())
	if wall > 0.0:
		var bulge := world.split.get_noise_3d(p.x * 0.3, p.y * 0.36 + 40.0, p.z * 0.3)
		p += out * bulge * 1.1 * wall * free
	return [p + out * (split * 0.42 * (1.0 - wall * 0.45) + fine * 0.13 * (1.0 - wall)) * free, free * (1.0 - 0.6 * wall), smooth]


func _ground_material() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://slice/ground.gdshader")
	mat.set_shader_parameter("litter", _tex("leaves_forest_ground/leaves_forest_ground_diff_1k.jpg"))
	var bare: bool = plan.realm.id == "cave" # nothing has ever grown there
	mat.set_shader_parameter("bare", 1.0 if bare else 0.0)
	mat.set_shader_parameter("ga", _tex(SliceBuildings.ROCK if bare else "leafy_grass/leafy_grass_diff_1k.jpg"))
	mat.set_shader_parameter("gn", _tex(SliceBuildings.ROCK_BUMPS if bare else "leafy_grass/leafy_grass_nor_gl_1k.jpg"))
	mat.set_shader_parameter("pa", _tex("red_laterite_soil_stones/red_laterite_soil_stones_diff_1k.jpg"))
	mat.set_shader_parameter("pn", _tex("red_laterite_soil_stones/red_laterite_soil_stones_nor_gl_1k.jpg"))
	mat.set_shader_parameter("ba", _tex("burned_ground_01/burned_ground_01_diff_1k.jpg"))
	mat.set_shader_parameter("bn", _tex("burned_ground_01/burned_ground_01_nor_gl_1k.jpg"))
	var r := plan.realm
	for k in [["low_a", r.low_a], ["low_b", r.low_b], ["sand_col", r.sand_col]]:
		mat.set_shader_parameter(k[0], SliceRealm.col(k[1]))
	mat.set_shader_parameter("earth_tint", SliceRealm.vec(r.earth))
	mat.set_shader_parameter("parched", 1.0 if r.get("parched", r.dry > 0.0) else 0.0) # a field can be bare without being a dried up lake
	mat.set_shader_parameter("rock_alive", 0.35 if r.dry > 0.0 else 1.0)
	mat.set_shader_parameter("sand", r.sand)
	mat.set_shader_parameter("grit", _tex("coast_sand_01/coast_sand_01_diff_1k.jpg"))
	mat.set_shader_parameter("litter_much", float(r.litter))
	mat.set_shader_parameter("soil", SliceRealm.col(r.soil))
	mat.set_shader_parameter("soil_much", float(r.soil_much))
	mat.set_shader_parameter("paved", float(plan.d.get("paved", r.paved)))
	if plan.realm.water in ["sea", "isle"]:
		mat.set_shader_parameter("tide", float(plan.realm.level))
	mat.set_shader_parameter("landfall", float(plan.d.get("landfall", 9999.0)))
	if not plan.d.courts.is_empty(): # [middle x, z, half x, z, 0: bare earth, no slabs]
		var laid: Array = plan.d.courts.filter(func(c): return c.size() < 5 or c[4] > 0)
		mat.set_shader_parameter("court_count", mini(laid.size(), 4))
		mat.set_shader_parameter("courts", laid.slice(0, 4).map(func(c): return Vector4(c[0], c[1], c[2], c[3])))
	mat.set_shader_parameter("slab", SliceRealm.col(plan.d.get("slab", r.slab)))
	SliceBoulders.dress(mat)
	var nt := NoiseTexture2D.new()
	var nn := FastNoiseLite.new()
	nn.frequency = 0.02
	nn.fractal_octaves = 4
	nt.noise = nn
	nt.seamless = true
	nt.generate_mipmaps = true
	ground_mask = nt
	mat.set_shader_parameter("mask", nt)
	return mat


func _scene(name: String) -> PackedScene:
	if not _scenes.has(name):
		_scenes[name] = load(ENV + name + "/" + name + ".gltf")
	return _scenes[name]


func _place(name: String, pos: Vector3, scale_v: float, yaw: float, tilt := 0.0) -> Node3D:
	var n := _scene(name).instantiate() as Node3D
	n.position = pos
	n.rotation = Vector3(tilt, yaw, tilt * 0.5)
	n.scale = Vector3.ONE * scale_v
	add_child(n)
	return n


var plants: SlicePlants ## what was painted in the level builder


func _dress() -> void:
	## Lush tropical jungle, scattered with MultiMeshes so thousands of plants stay cheap.
	## Rakshasa clearings (plan.burnt) get dead, burning trees instead. Every tree
	## standing on Angada's side of the river can be climbed.
	var rng := RandomNumberGenerator.new()
	rng.seed = int(plan.d.seed)
	seed(int(plan.d.seed)) # plant variants, so the same trees stand in the same places
	var patch := FastNoiseLite.new() # what grows together: ferns here, broad leaves there
	patch.seed = 9
	patch.frequency = 0.045
	for x in extras:
		x.plant()
	for m in missions:
		m.plant(self)
	for t in plan.d.trees:
		if t[0] == "k_banana": # it has no wood to climb
			_mm_add(t[0], Vector3(t[1], height_at(t[1], t[2]), t[2]), t[3], _tree_turn(t, 0.0))
			continue
		_grow(t[0], Vector3(t[1], height_at(t[1], t[2]), t[2]), t[3], _tree_turn(t, rng.randf() * TAU))
	for h in plan.d.hides:
		grow_hide(h[0], h[1], h[2])
	for r in plan.d.rocks:
		_mm_add(r[0], ground([r[1], r[2]]) - Vector3(0, 0.08, 0), r[3], r[4], true)
	plants = SlicePlants.new(self)
	_sowing = true
	plants.grow()
	var realm := plan.realm
	var past := Vector2.ONE * (SliceWorld.PAST - 4.0)
	var from := plan.middle - plan.half - past
	var to := plan.middle + plan.half + past
	var z := from.y if not draft else INF
	while z < to.y:
		var x := from.x
		while x < to.x:
			var px := x + rng.randf_range(-0.7, 0.7)
			var pz := z + rng.randf_range(-0.7, 0.7)
			var r := rng.randf()
			var yaw := rng.randf() * TAU
			var size := rng.randf()
			x += 1.5
			if plants.mix_at(px, pz) != "": # painted in the level builder: that grows there and nothing else
				continue
			var e := world.rim(px, pz)
			var s := world.country.wet(px, pz)
			if s > 4.5 and s < 13.0 and r < 0.1 and not plan.realm.water in ["sea", "isle"]: # no lotus grows in salt water
				_mm_add("k_lotus", Vector3(px, SliceWorld.WATER + 0.03, pz), 0.9 + size * 0.7, yaw, true)
			if s > -1.5 or world.was_stony(px, pz) or in_court(px, pz):
				continue
			if realm.thin > 0.0 and SliceRealm.luck(px, pz) < realm.thin or realm.walls > 0.0 and e > -1.0:
				continue
			var y := height_at(px, pz)
			if y < realm.sand - 0.5 or plan.d.town and y < SliceWorld.WATER: # the bed of a city's river
				continue
			var pos := Vector3(px, y - 0.05, pz)
			if e > SliceCountry.HILLS - 1.0:
				# the thorn forest: bamboo and bramble, too thick to go through
				if r < 0.16 and not realm.edge.is_empty():
					var k := SliceRealm.luck(pz, px) # [share, kind, lowest, how much taller]
					for one: Array in realm.edge:
						k -= float(one[0])
						if k <= 0.0:
							_mm_add(one[1], pos - Vector3(0, 0.2, 0), float(one[2]) + size * float(one[3]), yaw)
							break
				elif r < 0.45 and extras.any(func(x_): return x_.sees_over(px, pz)):
					if r > 0.3:
						_mm_add("k_bush", pos, 0.6 + size * 0.4, yaw)
				elif r < 0.13:
					_mm_add("k_bamboo", pos - Vector3(0, 0.3, 0), 6.5 + size * 4.0, yaw)
				elif r < 0.16:
					_mm_add(["k_banyan", "island_tree", "k_peepal"][int(size * 2.99)], pos - Vector3(0, 0.3, 0), 9.0 + size * 4.0, yaw)
				elif r < 0.45 and e < SliceCountry.HILLS + 5.0:
					_mm_add("k_bush", pos, 1.1 + size * 0.9, yaw)
				continue
			if r < 0.2 and plan.d.lookouts.any(func(l): return Vector2(px - l.at[0], pz - l.at[1]).length() < 5.0 or Vector2(px - l.at[0] - 6.0, pz - l.at[1] - 6.0).length() < 7.0):
				continue # nothing tall stands in the view
			if e > 2.0 and r > 0.12 and size > 0.6: # the hills are barer than the grove
				continue
			var steep := world.was_steep(px, pz)
			if steep > 0.9 or _in_ruin(px, pz):
				continue
			if r < 0.2 and _hides_somebody(px, pz):
				continue
			var d := shape_dist(Vector2(px, pz))
			var open_: bool = plan.d.meadows.any(func(m): return Vector2(px - m[0], pz - m[1]).length() < m[2])
			if open_ or missions.any(func(m): return m.keeps_clear(px, pz)) or extras.any(func(x_): return x_.keeps_clear(px, pz) or x_.no_trees(px, pz)) or SliceViews.before_stage(plan, px, pz) or SlicePieces.no_trees(plan, px, pz):
				_meadow(pos, d, r, size, yaw, patch.get_noise_2d(px * 2.2, pz * 2.2) * 1.8, rng, corruption_at(px, pz) > 0.45)
				continue
			var cor := corruption_at(px, pz)
			var wet := patch.get_noise_2d(px, pz) * 1.6 # -1 dry and flowery, 1 deep green
			if d < -0.5:
				# a few flowers on the trail edges, none in fights
				if cor < 0.3 and d > -1.6 and r < 0.12:
					_mm_add(["flower_gazania", "shrub_sorrel_01"][rng.randi() % 2], pos, 0.2 + size * 0.15, yaw)
			elif cor > 0.45:
				if d > 0.3 and d < 3.0 and r < 0.3:
					_mm_add(["root_cluster_01", "tree_stump_01", "dead_tree_trunk"][rng.randi() % 3], pos, 0.5 + size * 0.7, yaw, true)
				elif d >= 2.5 and r < 0.06:
					_dead_tree(Vector3(px, y - 0.2, pz), 0.9 + size * 0.6, rng.randi(), rng.randf() < 0.12)
			elif d < 2.5:
				if r < 0.42:
					_mm_add(_low_plant(wet, rng), pos, 0.45 + size * 0.45, yaw)
				elif r < 0.52 and wet < 0.2:
					_mm_add("k_fern3", pos, 0.4 + size * 0.25, yaw)
				elif r < 0.7:
					_mm_add(["flower_gazania", "shrub_sorrel_01"][rng.randi() % 2], pos, 0.25 + size * 0.2, yaw)
				elif r < 0.78:
					_mm_add("rock_moss_set_01", pos - Vector3(0, 0.1, 0), 0.4 + size * 0.4, yaw, true)
			else:
				var t := _tree_for(pz, s, size, rng) if r < 0.09 else []
				if not t.is_empty() and d > t[2] * 0.45 and _room_for_tree(px, pz, t[2]):
					if SliceRealm.luck(px + 5.0, pz) > realm.trees or _covers_the_way(px, pz, t[2] * 0.5): # its room stays taken, so that the rest of the jungle grows as before
						_tree_spots.append(Vector3(px, pz, t[2]))
					else:
						_grow(t[0], pos, t[1], yaw, t[2])
				elif r < 0.17:
					# by the path they stay low: tall leaves there always mean a place to hide
					_mm_add(_tall_plant(wet, rng), pos, 1.3 + size * 1.1 if d > DEEP else 0.7 + size * 0.45, yaw)
				elif r < 0.2:
					_mm_add(["k_banana", "k_banana2"][rng.randi() % 2], pos, 2.4 + size * 1.3, yaw)
				elif r < 0.58:
					_mm_add(_low_plant(wet, rng), pos, 0.5 + size * 0.7, yaw)
				elif r < 0.64 and wet < 0.1:
					_mm_add("calathea_orbifolia_01", pos, 0.45 + size * 0.3, yaw)
				elif r <= 0.8:
					_mm_add(["flower_gazania", "shrub_sorrel_01"][rng.randi() % 2], pos, 0.3 + size * 0.2, yaw)
		z += 1.5
	_sowing = false
	if not draft: # the editor shows only what stands in the file
		thickets = SliceThicket.round_all(self) # now that it can grow at the feet of the trees
	# fires the rakshasas set at the edge of each clearing
	for q in plan.d.burning:
		var p := ground(q)
		_dead_tree(p, 1.3, int(p.x * 7 + p.z), true)
	for q in plan.d.boughs:
		_grow_over(q[0], Vector3(q[1], 0, q[2]), Vector3(q[3], 0, q[4]))
	for m in missions:
		m.plant_boughs()
	if not draft:
		SliceBorder.plants(self)
	pond = SlicePond.new()
	add_child(pond)
	pond.build(self)
	_mm_build()
	if not draft and realm.far:
		var far := SliceFar.new()
		add_child(far)
		far.build(self)
	if not draft and realm.id == "cave":
		var vault := SliceVault.new()
		add_child(vault)
		vault.build(self)
	randomize()


## Open ground to fight and walk on: flowers and low ferns in drifts, never tall
## enough to hide a foe, and nothing on the bare earth.
func _meadow(pos: Vector3, d: float, r: float, size: float, yaw: float, drift: float, rng: RandomNumberGenerator, burnt: bool) -> void:
	if d < -0.3 or burnt or world.cover_at(pos.x, pos.z) or extras.any(func(q): return q.no_grass(pos.x, pos.z)):
		return
	if drift > 0.35:
		if r < 0.55:
			_mm_add(["flower_gazania", "shrub_sorrel_01"][int(yaw * 7.0) % 2 if r < 0.1 else (0 if drift > 0.7 else 1)], pos, 0.22 + size * 0.2, yaw)
	elif drift < -0.3:
		if r < 0.4:
			_mm_add(["k_fern1", "k_fern3", "k_fern4", "k_fern5"][rng.randi() % 4], pos, 0.3 + size * 0.35, yaw)
		elif r < 0.44:
			_mm_add("rock_moss_set_01", pos - Vector3(0, 0.1, 0), 0.25 + size * 0.3, yaw, true)
	elif r < 0.1:
		_mm_add(_low_plant(drift, rng), pos, 0.35 + size * 0.3, yaw)


## Round a stone of prayer only grass and small flowers grow: there he kneels, and the
## picture is taken from close to the ground.
func prays_at(x: float, z: float) -> bool:
	return missions.any(func(m: SliceTask) -> bool: return m is SliceGiftStep and Vector2(x - m.d.area[0], z - m.d.area[1]).length() < 9.0)


## A place to hide: a clump of chest-high leaves, as they grow in the wild: a few
## heads run together along the way, tall in the middle and low at the skirt, with
## red ixora on one side. Red flowers in tall leaves always mean "crouch here".
func in_court(x: float, z: float) -> bool:
	return plan.d.courts.any(func(c): return absf(x - c[0]) < c[2] and absf(z - c[1]) < c[3])


func grow_hide(x: float, z: float, r: float, way := Vector2.ZERO) -> void:
	if in_court(x, z):
		return
	if not plan.dry() and height_at(x, z) < SliceWorld.WATER + 0.2:
		return
	if prays_at(x, z):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = int(x * 91.0 + z * 57.0)
	if way == Vector2.ZERO:
		way = Vector2.from_angle(rng.randf() * TAU)
	var mid := Vector2(x, z)
	var heads: Array[Vector3] = [Vector3(x, z, r * 0.82)]
	for side: float in [-1.0, 1.0]:
		var q := mid + way * side * r * rng.randf_range(0.55, 0.8) + way.orthogonal() * r * rng.randf_range(-0.4, 0.4)
		heads.append(Vector3(q.x, q.y, r * rng.randf_range(0.42, 0.6)))
	var kinds: Array = ["k_fern1", "k_fern2", "k_fern4"]
	var main: String = kinds[rng.randi() % 3]
	if plan.realm.grass < 0.7: # by the sea and on burnt fields: scrub
		main = "k_bush"
	var red := rng.randf() * TAU
	for h in heads:
		world.add_cover(h.x, h.y, h.z)
		var n := int(h.z * h.z * 5.5) + 1
		for i in n:
			var q := sqrt((i + 0.5) / n)
			var p := Vector2(h.x, h.y) + Vector2.from_angle(i * 2.39996 + rng.randf() * 0.9) * q * h.z * 0.95
			var out := 0.0 # 0 in the heart of the whole clump, 1 at its skirt
			for o in heads:
				out = maxf(out, 1.0 - p.distance_to(Vector2(o.x, o.y)) / o.z)
			out = 1.0 - out
			var at := Vector3(p.x, height_at(p.x, p.y) - 0.05, p.y)
			var tall := lerpf(1.25, 0.8, out * out) * rng.randf_range(0.9, 1.1)
			var yaw := rng.randf() * TAU
			if out > 0.6 and absf(angle_difference((p - mid).angle(), red)) < 0.9:
				_plant_sure("k_ixora", at, 0.7 + rng.randf() * 0.25, yaw)
			else:
				_plant_sure(main if rng.randf() < 0.75 else kinds[rng.randi() % 3], at, tall, yaw)


## Like _mm_add, but on every graphics setting.
func _plant_sure(name: String, pos: Vector3, tall: float, yaw: float) -> void:
	_mm_load(name)
	var vs: Array = _mm[name]
	var e: Dictionary = vs[randi() % vs.size()]
	e.list.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * tall / e.h), pos))


func _low_plant(wet: float, rng: RandomNumberGenerator) -> String:
	if wet > 0.15:
		return ["k_fern1", "k_fern2", "k_fern3", "k_fern4", "k_fern5", "k_fern2"][rng.randi() % 6]
	return ["k_bush", "calathea_orbifolia_01", "k_fern3", "k_bush", "k_fern2"][rng.randi() % 5]


func _tall_plant(wet: float, rng: RandomNumberGenerator) -> String:
	if wet > -0.1:
		return ["k_monstera1", "k_monstera2", "k_monstera3"][rng.randi() % 3]
	return ["pachira_aquatica_01", "shrub_04"][rng.randi() % 2]


## Which tree grows here, how tall, and how much room it wants. Each stretch of
## the way has its own (the file's "groves"); palms stand along the river.
func _tree_for(z: float, wet: float, size: float, rng: RandomNumberGenerator) -> Array:
	var k := rng.randf()
	if wet > -11.0:
		return ["k_palm", 8.0 + size * 4.0, 5.0] if k < 0.6 else ["k_arecanut%d" % (1 + rng.randi() % 3), 6.0 + size * 3.0, 3.0]
	for g in plan.grove(z):
		if k <= g[1]:
			var t: Array = {
				"k_mango": [7.0, 3.0, 6.5], "k_peepal": [9.5, 3.0, 9.0], "k_banyan": [11.0, 4.0, 11.0], "k_banyan_old": [13.0, 5.0, 10.0],
				"k_bamboo": [6.5, 3.5, 2.4], "island_tree": [6.0, 4.0, 4.5],
			}.get(g[0], [6.0, 3.0, 3.0])
			return [g[0], t[0] + size * t[1], t[2]]
	return []


static var _measured := {}


## The climbable limbs of a tree: measured by hand (WOOD), or by
## tools/prepare_plants.py, which leaves them beside the model.
static func _wood(kind: String) -> Array:
	if kind == "k_neem": # its small paired leaves are the jacaranda's
		kind = "jacaranda"
	if kind in WOOD:
		return WOOD[kind]
	if not _measured.has(kind):
		_measured[kind] = (load(ENV + "kish/" + kind + ".wood.json") as JSON).data
	return _measured[kind]


var over_beat: Array = [] ## boughs above a guard's beat, to hang from


## Turns and sizes a tree until one of its boughs passes over the spot, high
## enough to hang from and low enough to reach a guard's head.
func _grow_over(kind: String, spot: Vector3, camp: Vector3) -> void:
	_mm_load(kind)
	var e: Dictionary = _mm[kind][0]
	var pts: Array = _wood_of(kind, e).pts
	var base: Array = _wood(kind)
	var foot := (e.off as Transform3D) * Vector3(base[0][0], 0, base[0][2])
	var best := {}
	var most := -INF
	for tall in [7.5, 8.5, 9.5, 10.5, 11.5]:
		var sc: float = tall / e.h
		var at: Array[Vector3] = [] # the wood, with the foot of the trunk at 0
		for p in pts:
			at.append(((e.off as Transform3D) * Vector3(p[0], p[1], p[2]) - foot) * sc - Vector3(0, 0.2, 0))
		for i in pts.size():
			if pts[i][4] < 0:
				continue
			var a := at[pts[i][4]]
			var b := at[i]
			var thick: float = minf(pts[i][3], pts[pts[i][4]][3]) * sc
			if a.distance_to(b) < 0.6 or absf((b - a).normalized().y) > 0.6 or thick < 0.05:
				continue
			for t in [0.35, 0.65]:
				var m := a.lerp(b, t)
				var out := Vector2(m.x, m.z).length()
				if m.y < 2.6 or m.y > 5.6 or out < 1.5 or not _open_below(at, pts, i, m):
					continue
				for turn in 24:
					var yaw := turn * TAU / 24.0
					var trunk := spot - Basis(Vector3.UP, yaw) * Vector3(m.x, 0, m.z)
					var rise := height_at(trunk.x, trunk.z) + m.y - height_at(spot.x, spot.z)
					if rise < 3.55 or rise > 4.25 or not _room_for_tree(trunk.x, trunk.z, 3.0) or _in_ruin(trunk.x, trunk.z) or _on_a_beat(trunk):
						continue
					# the camera ducks in from (-1, 0, -1): keep the trunk out of its way
					if (trunk - spot).normalized().dot(Vector3(0.7071, 0, 0.7071)) < -0.2:
						continue
					var score := trunk.distance_to(camp) + out * 0.8 - absf(rise - 3.8) * 3.0
					if score + 100.0 > most and _in_view(at, pts, sc, i, m, yaw): # seen from the ducking camera
						score += 100.0
					if score > most:
						most = score
						best = {"trunk": trunk, "tall": tall, "yaw": yaw, "bough": Vector3(spot.x, height_at(spot.x, spot.z) + rise, spot.z)}
	if best.is_empty():
		push_warning("no bough of %s fits over %s" % [kind, spot])
		return
	var trunk: Vector3 = best.trunk
	_grow(kind, Vector3(trunk.x, height_at(trunk.x, trunk.z), trunk.z), best.tall, best.yaw)
	over_beat.append(best.bough)


## Does a guard walk here? A trunk in his way would hold him fast.
func _on_a_beat(p: Vector3) -> bool:
	for m in missions:
		if not m.d.get("guards") is Array:
			continue
		for g in m.d.guards:
			var beat: Array = g.get("beat", []) if g is Dictionary else []
			for i in beat.size():
				var a := Vector2(beat[i][0], beat[i][1])
				var b := Vector2(beat[(i + 1) % beat.size()][0], beat[(i + 1) % beat.size()][1])
				if Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), a, b).distance_to(Vector2(p.x, p.z)) < 1.3:
					return true
	return false


## No bough between the ducking camera and him, when the tree is turned by yaw.
func _in_view(at: Array[Vector3], pts: Array, sc: float, i: int, m: Vector3, yaw: float) -> bool:
	var to_cam := (Basis(Vector3.UP, -yaw) * Vector3(-0.7071, 0.36, -0.7071)).normalized()
	for low in [0.5, 1.9]:
		var body := m - Vector3(0, low, 0)
		for k in pts.size():
			if k == i or pts[k][4] < 0:
				continue
			var q := Geometry3D.get_closest_points_between_segments(body + to_cam * 0.6, body + to_cam * 7.0, at[pts[k][4]], at[k])
			if q[0].distance_to(q[1]) < pts[k][3] * sc + 0.3:
				return false
	return true


## No other wood where he would hang below the point m of piece i.
func _open_below(at: Array[Vector3], pts: Array, i: int, m: Vector3) -> bool:
	for k in pts.size():
		if k == i or pts[k][4] < 0:
			continue
		var q := Geometry3D.get_closest_points_between_segments(m - Vector3(0, 0.6, 0), m - Vector3(0, 2.4, 0), at[pts[k][4]], at[k])
		if q[0].distance_to(q[1]) < 0.55:
			return false
	return true


## The solid wood of each tree model, measured from its mesh: x, y, z, radius,
## and which point it grows from. In the model's own metres.
const WOOD := {
	"island_tree": [
		[0.0, 0.0, 0.0, 0.22, -1], [-0.05, 0.4, 0.13, 0.20, 0], [-0.10, 0.75, 0.33, 0.20, 1],
		[0.12, 0.95, 0.52, 0.11, 2], [0.26, 1.3, 0.71, 0.09, 3], [0.39, 1.7, 1.13, 0.09, 4], [0.45, 1.9, 1.41, 0.10, 5], [0.70, 2.25, 1.57, 0.11, 6],
		[-0.48, 0.95, 0.36, 0.11, 2], [-0.64, 1.3, 0.57, 0.10, 8], [-0.67, 1.7, 1.03, 0.10, 9], [-0.86, 1.95, 1.34, 0.13, 10],
		[0.17, 1.1, 0.38, 0.10, 2], [0.31, 1.5, 0.27, 0.075, 12], [0.42, 1.9, 0.21, 0.065, 13], [0.46, 2.2, 0.14, 0.055, 14],
	],
	"jacaranda": [
		[-0.03, 0.0, -0.35, 0.75, -1], [0.14, 1.0, -0.53, 0.66, 0], [0.25, 1.35, -0.5, 0.6, 1],
		[-0.28, 1.7, -0.77, 0.4, 2], [-0.3, 2.7, -0.9, 0.35, 3], [-0.15, 3.8, -1.03, 0.28, 4], [0.08, 5.2, -1.23, 0.29, 5], [0.12, 6.6, -1.52, 0.29, 6], [0.2, 7.3, -2.12, 0.19, 7], [0.23, 8.0, -2.64, 0.2, 8], [0.05, 8.7, -3.4, 0.2, 9],
		[-1.24, 3.8, -0.54, 0.3, 4], [-1.85, 4.5, -0.32, 0.29, 11], [-3.12, 5.9, -0.25, 0.28, 12],
		[0.87, 1.7, -0.21, 0.38, 2], [1.14, 2.4, -0.17, 0.44, 14], [1.0, 3.1, 0.15, 0.35, 15], [1.38, 4.5, 0.94, 0.32, 16], [1.46, 5.9, 1.42, 0.33, 17], [1.5, 6.6, 1.63, 0.36, 18], [1.18, 8.0, 1.46, 0.19, 19], [1.41, 9.4, 1.83, 0.18, 20], [1.5, 10.1, 2.0, 0.2, 21],
		[2.0, 3.1, -0.32, 0.3, 15], [2.71, 3.8, -0.34, 0.3, 23], [3.42, 5.2, -0.03, 0.27, 24], [3.83, 6.6, -0.49, 0.27, 25], [4.86, 8.0, -0.37, 0.19, 26],
	],
}

var tree_kinds: Array = [] ## [kind, x, z] of every living tree, for the map
var _tree_spots: Array[Vector3] = [] ## x, z and the room each tree wants


## Everybody whom the player must see: the people of the story, captives, guards
## at their posts, whatever a step asks him to find.
var _seen_spots := PackedVector2Array()


func _must_be_seen() -> void:
	_seen_spots.clear()
	var add := func(p: Variant) -> void:
		if p is Array and p.size() >= 2 and (p[0] is float or p[0] is int) and (p[1] is float or p[1] is int):
			_seen_spots.append(Vector2(p[0], p[1]))
	if plan.d.story != "":
		for lines in SliceStory.read(plan.d.story).get("cast", {}).values():
			for l in lines:
				add.call(l.at)
	for l in plan.d.lamps:
		add.call(l.at)
	for f in plan.d.folk:
		add.call(f.at)
	for m in missions:
		for key in ["captives", "guards", "marks", "items", "to"]:
			for q in m.d.get(key, []) if m.d.get(key) is Array else []:
				add.call(q.get("at", q.beat[0] if q.get("beat", []) else null) if q is Dictionary else q)
		if m.d.type != "sneak":
			add.call(m.d.entry)


## How far beyond the ground of the nearest battle line; there nobody creeps, and nothing may cover the fighters.
func off_the_line(x: float, z: float) -> float:
	var least := INF
	for m in missions:
		if m.d.type == "line":
			var p := Vector2(x, z)
			least = minf(least, p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(m.d.from[0], m.d.from[1]), Vector2(m.d.to[0], m.d.to[1]))) - float(m.d.get("wide", 12)) * 0.5)
	return least


## The camera looks from the south-west (-x, -z). What is tall and stands between
## it and one of them would cover him.
func _hides_somebody(x: float, z: float, crown := 1.0) -> bool:
	if off_the_line(x + 3.5, z + 3.5) < 3.0 + crown:
		return true
	for t in plan.d.traps: # no trunk grows through a trap
		var a: Array = t.get("at", t.get("from", [INF, INF])) # a rolling log has a way instead of a place
		if Vector2(x - a[0], z - a[1]).length() < 1.3:
			return true
		if not t.has("at") and SliceShape.gap([t.from, t.to], Vector2(x, z)) < 1.8:
			return true
	for s in _seen_spots:
		var v := Vector2(x, z) - s
		if absf(v.x) > 12.0 or absf(v.y) > 12.0:
			continue
		var near := -(v.x + v.y) * 0.7071
		if v.length() < 2.4 + crown or near > 0.0 and near < 5.5 + crown * 2.2 and absf(v.x - v.y) * 0.7071 < 1.6 + crown:
			return true
	return false


## Reddy, 30 December: "too many trees on the way up and the monsters were tough to spot". The camera looks
## from the south-west and from above: a wild tree up to 8 m on that side of a path, or of the ground of a
## fight, stands in front of him. The far side stays as lush as it was. Trees a level's file names are not asked.
func _covers_the_way(x: float, z: float, crown: float) -> bool:
	for n in range(1, int(9.0 + crown * 0.5)):
		if plan.trail_dist(Vector2(x + n * 0.7071, z + n * 0.7071)) < crown * 0.8:
			return true
	for m in missions:
		if m.d.type == "fight" and m.d.get("area") is Array and m.d.area.size() >= 3:
			var r := minf(float(m.d.area[2]), 9.0)
			if Vector2(x - m.d.area[0] + 2.8, z - m.d.area[1] + 2.8).length() < r * 0.75 + 4.0:
				return true
	return false


func _room_for_tree(x: float, z: float, gap := 4.5) -> bool:
	if _hides_somebody(x, z, gap * 0.5):
		return false
	for o in [Vector2(2, 0), Vector2(-2, 0), Vector2(0, 2), Vector2(0, -2)]:
		if world.grad(x + o.x, z + o.y).length() > 0.9:
			return false
	if SliceBuildings.crowds(world.feet, x, z, gap * 0.5):
		return false
	for t in _tree_spots:
		var room := maxf(gap, t.z) if minf(gap, t.z) > 4.0 else maxf(minf(gap, t.z), maxf(gap, t.z) * 0.45)
		if absf(t.x - x) < room and Vector2(t.x, t.y).distance_to(Vector2(x, z)) < room:
			return false
	return true


## A living tree he can climb: the model, and its wood in the solid world.
var barren := false ## while true, what is planted bears no fruit (ashokas have the mango's leaves)


func _grow(kind: String, pos: Vector3, tall: float, yaw: float, room := 4.5) -> void:
	if not plan.dry() and pos.y < SliceWorld.WATER + 0.2: # an arm of the sea has come here
		return
	_tree_spots.append(Vector3(pos.x, pos.z, room))
	tree_kinds.append([kind, pos.x, pos.z])
	if world.pond_at(pos.x, pos.z) > -1.2:
		return
	if plan.realm.dead > 0.0 and SliceRealm.luck(pos.z, pos.x) < plan.realm.dead:
		return _dead_tree(pos - Vector3(0, 0.2, 0), clampf(tall / 8.0, 0.8, 1.7), int(absf(pos.x * 7.0 + pos.z)), false)
	_mm_load(kind)
	var e: Dictionary = _mm[kind][0]
	var sc: float = tall / e.h
	# the models are centred on their leaves: stand the trunk on the spot instead
	var wood := _wood(kind)
	var foot: Vector3 = (e.off as Transform3D) * Vector3(wood[0][0], 0, wood[0][2])
	var side := Basis(Vector3.UP, yaw) * Vector3(foot.x, 0, foot.z) * sc
	var at := pos - side - Vector3(0, 0.2, 0)
	_mm_add(kind, at, tall, yaw)
	var stand := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc), at) * (e.off as Transform3D)
	world.add_tree(wood, stand, sc, _wood_of(kind, e), _crown_of(kind, e))
	if grove.wants(kind) and not barren: # its fruit hangs from the outer, higher limbs
		var crown := []
		for p in wood:
			var q := stand * Vector3(p[0], p[1], p[2])
			if q.y - pos.y > (0.9 if kind == "k_palm" else 0.38) * _top_of(wood) * sc:
				crown.append(q)
		grove.planted(kind, at, pos, tall, clampf(wood[0][3] * sc, 0.12, 1.4), crown)


func _top_of(wood: Array) -> float:
	return wood.reduce(func(most, p): return maxf(most, p[1]), 0.01)


var _woods := {}
## Trees whose trunk tools/prepare_plants.py cast anew: their limbs already
## run through the heart of the wood.
const CAST := ["k_banyan", "k_banyan_old", "k_peepal", "k_mango"]


## The measured bark of a kind of tree (its trunk mesh, not twigs or leaves).
func _wood_of(kind: String, e: Dictionary) -> Dictionary:
	if not _woods.has(kind):
		for part in e.parts:
			var label: String = part[0].surface_get_material(0).resource_name
			if not label.ends_with("leaves") and not label.ends_with("branches"):
				_woods[kind] = SliceWorld.measure_bark(_wood(kind), part[0], (e.off as Transform3D).affine_inverse() * part[1], not kind in CAST)
				_woods[kind].kind = kind
	return _woods[kind]


static var _crowns := {}


## Where he sits on top of this kind of tree, in the space of its wood.
func _crown_of(kind: String, e: Dictionary) -> Dictionary:
	if not _crowns.has(kind):
		var back := (e.off as Transform3D).affine_inverse()
		var leaves: Array = e.parts.filter(func(p): return p[0].surface_get_material(0).resource_name.ends_with("leaves")).map(func(p): return [p[0], back * p[1]])
		_crowns[kind] = SliceWorld.measure_crown(leaves, _wood(kind))
		if not _crowns[kind].is_empty():
			var trunk: Array = e.parts.filter(func(p): return not p[0].surface_get_material(0).resource_name.ends_with("leaves") and not p[0].surface_get_material(0).resource_name.ends_with("branches"))
			if not trunk.is_empty():
				_crowns[kind].merge(SliceRoost.make(kind, _wood(kind), _crowns[kind], float(e.h) / 9.0, trunk[0][0].surface_get_material(0)), true)
	if _crowns[kind].has("mesh") and not e.has("seat"):
		e.seat = [_crowns[kind].mesh, e.off]
	return _crowns[kind]


var _mm := {}


const LITE := ["jacaranda", "island_tree", "pachira_aquatica_01", "anthurium_botany_01", "calathea_orbifolia_01",
	"shrub_04", "fern_02", "shrub_03", "flower_gazania", "shrub_sorrel_01"]
const TREES := ["jacaranda", "island_tree", "k_banyan", "k_banyan_old", "k_peepal", "k_mango", "k_palm", "k_bamboo", "k_neem",
	"k_arecanut1", "k_arecanut2", "k_arecanut3"]
## Bark whose photograph leans to violet.
const BARKS := {"k_mango": Color(1.02, 1.05, 0.72)}
## Leaf colours that need more than the usual step from studio light to sun.
const TINTS := {"k_mango": Color(0.5, 0.62, 0.4), "k_banyan_old": Color(1.5, 1.6, 1.2), "k_lotus": Color(1.5, 1.5, 1.5),
	"k_banana": Color(0.55, 0.8, 0.42), "k_neem": Color(0.62, 0.95, 0.5)}
## 0 low, 1 medium, 2 high. Set by the menu before the level is built.
static var quality := 1


func _mm_path(name: String) -> String:
	if name == "k_neem":
		name = "jacaranda"
	if name.begins_with("k_"):
		return ENV + "kish/" + name + ".glb"
	if name in LITE:
		return ENV + "lite/" + name + ".glb"
	return ENV + name + "/" + name + ".gltf"


var _sowing := false ## the land sows by itself: nobody put this plant there


## Queues one copy of a model (a random variant if the file holds several),
## scaled so it stands `height` metres tall, or by `height` when raw is true.
func _mm_add(name: String, pos: Vector3, height: float, yaw: float, raw := false) -> void:
	var size := 1.0
	var hides := name in HIDING
	if _sowing:
		var here := SliceSown.instead(plan.realm, name, pos.x, pos.z) # only what belongs to this place
		if here.is_empty():
			return
		name = here[0]
		size = here[1]
	_mm_load(name)
	if not name in TREES and randf() > [0.45, 0.7, 1.0][quality]:
		return
	var vs: Array = _mm[name]
	var e: Dictionary = vs[randi() % vs.size()]
	height *= size
	var sc: float = height if raw or e.has("true_size") else height / e.h
	var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc), pos)
	if plan.realm.dry > 0.0 and name in LUSH:
		return
	if name != "k_lotus" and world.pond_at(pos.x, pos.z) > -0.5:
		return # drawn from the same luck, so that no other tree moves
	if not raw and height > 0.3 and not name in TREES and prays_at(pos.x, pos.z):
		return
	e.list.append(xf)
	if hides and height > 1.25:
		world.add_cover(pos.x, pos.z, height * 0.42)
	if grove.wants(name) and not name in TREES:
		grove.planted(name, pos, pos, sc * e.h, 0.9 * sc if name in LUMPS else 0.35, [])
	if name in LUMPS:
		if not e.has("lump"):
			e.lump = SliceWorld.measure_lump(e.parts[0][0], e.parts[0][1])
		world.add_lump(e.lump, xf)


func _mm_load(name: String) -> void:
	if not _mm.has(name) and name in SliceSown.OWN:
		_mm[name] = SliceSown.models(name).map(func(m: ArrayMesh): return {"off": Transform3D(), "parts": [[m, Transform3D()]], "h": maxf(m.get_aabb().end.y, 0.01), "list": []})
		if name in ["l_drift", "l_torn", "l_nuts"]: # wood lies as long as it is
			for v: Dictionary in _mm[name]:
				v.true_size = true
	if not _mm.has(name):
		var inst := (load(_mm_path(name)) as PackedScene).instantiate() as Node3D
		var vars := []
		var meshes := SliceActor._all(inst, "MeshInstance3D", [])
		# Poly Haven packs lay several variants side by side: one variant per mesh,
		# except trees and pachira, whose meshes form one plant.
		var whole := name.begins_with("k_") or name in ["jacaranda", "island_tree", "pachira_aquatica_01"] or meshes.size() == 1
		var groups := [meshes] if whole else meshes.map(func(m): return [m])
		for g in groups:
			var box := AABB()
			var parts := []
			for i in g.size():
				var xf := _rel_xform(inst, g[i])
				parts.append([g[i].mesh, xf])
				_places[g[i].mesh] = xf
				var bb: AABB = xf * g[i].mesh.get_aabb()
				box = bb if i == 0 else box.merge(bb)
			var off := Transform3D(Basis(), -Vector3(box.get_center().x, box.position.y, box.get_center().z))
			for part in parts:
				part[1] = off * part[1]
			vars.append({"off": off, "parts": parts, "h": maxf(box.size.y, 0.01), "list": []})
		inst.free()
		_mm[name] = vars


func _rel_xform(root: Node3D, n: Node3D) -> Transform3D:
	var xf := Transform3D()
	var c: Node = n
	while c != root and c is Node3D:
		xf = (c as Node3D).transform * xf
		c = c.get_parent()
	return xf


## Solid things to step on or walk round, measured from the model.
const LUMPS := ["l_drift", "l_torn", "rock_moss_set_01", "root_cluster_01", "tree_stump_01", "dead_tree_trunk"]

const LITTLE := ["flower_gazania", "shrub_sorrel_01"] ## flowers that keep the colours of their photographs
const TALL := ["pachira_aquatica_01", "shrub_04", "calathea_orbifolia_01", "k_monstera1", "k_monstera2", "k_monstera3", "k_banana", "k_banana2"]
const LUSH := ["flower_gazania", "shrub_sorrel_01", "calathea_orbifolia_01", "k_monstera1", "k_monstera2", "k_monstera3", "k_banana", "k_banana2", "k_lotus", "pachira_aquatica_01"] ## what cannot stand in a dead land, not even dry
const DEEP := 7.0 ## this far from every path the jungle grows tall, and hides him
const HIDING := ["k_monstera1", "k_monstera2", "k_monstera3", "shrub_04", "pachira_aquatica_01"] ## big enough to crouch under
var _clear := {}
var _places := {} ## mesh -> where it sits in its model, before the model is put on its feet


## The same plant, drawn so that it opens up in front of Angada.
## wood: the limbs that never fold, which its branches grow from.
func _see_through(mesh: Mesh, name: String, wood: Mesh = null) -> Mesh:
	if _clear.has(mesh):
		return _clear[mesh]
	var tall := name in TREES or name in TALL # the rest are too low to hide him
	var out := _with_leaf_middles(mesh, wood, name) if tall else mesh.duplicate() as ArrayMesh
	var painted: Dictionary = SliceLeaves.KINDS.get(name, {})
	for i in out.get_surface_count():
		var m := out.surface_get_material(i) as BaseMaterial3D
		if m == null:
			continue
		var sm := ShaderMaterial.new()
		sm.shader = load("res://slice/foliage.gdshader")
		sm.set_shader_parameter("albedo_tex", m.albedo_texture)
		sm.set_shader_parameter("normal_tex", m.normal_texture)
		sm.set_shader_parameter("orm_tex", m.roughness_texture)
		var leafy := m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
		var ours := name.begins_with("k_")
		# the scans were shot in a dry season: leaves get their monsoon green back
		sm.set_shader_parameter("tint", m.albedo_color * (BARKS.get(name, Color.WHITE) if name in CAST and not leafy else TINTS.get(name, Color(0.6, 0.76, 0.5) if leafy else Color.WHITE) if ours else Color.WHITE if name in LITTLE else Color(0.66, 0.9, 0.42) if leafy else Color.WHITE))
		if leafy and not name in LITTLE:
			sm.set_shader_parameter("tint", sm.get_shader_parameter("tint") * SliceRealm.col(plan.realm.leaf))
		if leafy and not painted.is_empty():
			sm.set_shader_parameter("albedo_tex", load(SliceLeaves.PICTURES % painted.picture))
			sm.set_shader_parameter("normal_tex", null)
			sm.set_shader_parameter("orm_tex", null)
			sm.set_shader_parameter("tint", painted.tint * SliceRealm.col(plan.realm.leaf))
		sm.set_shader_parameter("stirs", 1.0 if tall and _folds(m) else 0.0)
		sm.set_shader_parameter("limb", 1.0 if _is_limb(m, name) else 0.0)
		sm.set_shader_parameter("dry", float(plan.realm.dry) if leafy else 0.0)
		sm.set_shader_parameter("cut", 0.0 if not leafy else maxf(m.alpha_scissor_threshold, 0.3) if painted.is_empty() else 0.3)
		sm.set_shader_parameter("folds", (2.0 if m.resource_name.ends_with("cast_branches") else 1.0) if tall and _folds(m) else 0.0)
		sm.set_shader_parameter("bows", _reach(out) if leafy and not name in TREES or name in ["l_straw", "l_kans", "l_pandan"] else 0.0)
		sm.set_shader_parameter("stiff", 0.4 if tall else 1.0) # a banana or a tall shrub gives a little, a fern a lot
		sm.set_shader_parameter("keeps", 0.65 if name == "k_ixora" else 0.0) # its red still says "hide here"
		out.surface_set_material(i, sm)
	_clear[mesh] = out
	return out


## Everybody near him who goes through the plants stirs them: he, rakshasas, companions, animals.
## Only where a body is, and the way that body goes: never round anybody (the "fisheye lens" of v0.39).
var _aloft := 0.0 ## how far he has fallen since he left the ground
func _tick_brush(dt: float) -> void:
	var at := hero.position
	brush.plain = quality < 1
	if at.y - height_at(at.x, at.z) < 0.9:
		brush.touch(at, hero.vel, 0.34, 0.6 if hero.crouching else 1.0)
		if _aloft > 1.2: # he came down on it: trodden flat under his feet, no more
			brush.press(at, 0.45, clampf(_aloft * 0.25, 0.4, 0.9))
		_aloft = 0.0
	else:
		_aloft = maxf(_aloft, 0.0) + maxf(-hero.vel.y, 0.0) * dt
	for d in demons:
		if is_instance_valid(d) and d.visible and d.position.distance_squared_to(at) < 58.0 and d.position.y - height_at(d.position.x, d.position.z) < 0.9:
			brush.touch(d.position, d.vel, d.radius * 0.75, 1.0)
	for a in allies.bodies() if allies else []:
		if a.position.distance_squared_to(at) < 58.0 and a.position.y - height_at(a.position.x, a.position.z) < 0.9:
			brush.touch(a.position, a.position - a.get_meta("trod", a.position), 0.3, 0.8)
		a.set_meta("trod", a.position)
	for w in wildlife:
		if is_instance_valid(w) and w.visible and w.position.distance_squared_to(at) < 58.0 and w.position.y - height_at(w.position.x, w.position.z) < 0.6:
			brush.touch(w.position, w.vel, 0.3, 0.7)
	brush.tick(dt, at)


## A blow of his goes through whatever grows there: swept along with the stroke, flat under a blow on the ground,
## and where there is green a few leaves are torn off.
func _blow_in_plants(h: SliceHero, c: Dictionary) -> void:
	var at := h.global_position
	if at.y - height_at(at.x, at.z) > 1.2 or not c.shape in ["arc", "line", "slam", "ring"]:
		return
	var ahead := h.forward()
	var reach := minf(float(c.get("range", 2.0)), 4.5)
	var hard: bool = c.get("effect", "") != "" or float(c.get("dmg", 0.0)) >= 22.0
	var mid := atan2(ahead.x, ahead.z)
	var fly: Vector3 = h.arsenal.way() if h.arsenal else Vector3.ZERO
	var turn := signf(fly.dot(Vector3(ahead.z, 0, -ahead.x)))
	if turn == 0.0:
		turn = 1.0
	var where := at + ahead * minf(reach * 0.7, 1.6)
	match c.shape:
		"arc":
			var half := deg_to_rad(float(c.get("arc", 120.0))) * 0.5
			brush.sweep(at, mid - half * turn, mid + half * turn, reach, 1.0 if hard else 0.8)
		"ring":
			brush.sweep(at, mid, mid + TAU * turn, reach, 1.0)
			where = at
		"line":
			for i in int(reach / 0.4) + 1:
				brush.touch(at + ahead * (0.5 + i * 0.4), ahead * 8.0, maxf(float(c.get("width", 0.8)) * 0.5, 0.3), 1.0)
		"slam":
			where = at + ahead * 1.3
			brush.press(where, minf(reach * 0.55, 2.2), 1.0, 0.4)
	if SliceTread.ground(self, where) == "grass" or world.cover_at(where.x, where.z):
		SliceBits.of(self).throw("leaf", 12 if hard else 4, where + Vector3(0, 0.35, 0), {"dir": (fly if fly != Vector3.ZERO else ahead) * 0.8 + Vector3.UP, "spread": 55.0, "speed": [1.2, 4.2 if hard else 2.6], "round": 0.5,
			"fall": 5.0, "drag": 1.8, "life": [0.6, 1.3], "size": [0.09, 0.17], "spin": 3.0, "colours": [Color(0.36, 0.56, 0.14), Color(0.24, 0.42, 0.10), Color(0.5, 0.58, 0.2)]})


## How far a plant's leaves reach from its root.
static func _reach(m: Mesh) -> float:
	var b := m.get_aabb()
	return clampf(maxf(b.size.x, b.size.z) * 0.5, 0.05, 1.5)


## Leaves and twigs fold aside in front of the camera; trunks never do.
func _folds(m: BaseMaterial3D) -> bool:
	return m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or m.resource_name.ends_with("branches")


## The solid wood of a tree: where a fight or he himself is seen through a crown, its limbs go with the leaves.
func _is_limb(m: BaseMaterial3D, name: String) -> bool:
	return m != null and name in TREES and not _folds(m)


const BRANCH_LENGTH := 0.8 ## as cut by tools/prepare_plants.py


## Copies a plant's mesh, telling every corner of a leaf where that leaf's
## middle is. Keeps the simpler far-away versions of the mesh.
func _with_leaf_middles(mesh: ArrayMesh, wood: Mesh = null, name := "") -> ArrayMesh:
	var out := ArrayMesh.new()
	for s in mesh.get_surface_count():
		var m := mesh.surface_get_material(s) as BaseMaterial3D
		var arrays := mesh.surface_get_arrays(s)
		var leafy := m != null and m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
		var hung := leafy and name in SliceLeaves.KINDS
		if hung:
			arrays = SliceLeaves.hung(arrays, name)
		var vs: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var flags := 0
		if _is_limb(m, name):
			arrays[Mesh.ARRAY_CUSTOM0] = SliceLeaves.marrow(vs, _wood(name), (_places.get(mesh, Transform3D()) as Transform3D).affine_inverse())
			flags = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		if m and _folds(m):
			var ix: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var root := PackedInt32Array(range(vs.size()))
			for i in range(0, ix.size(), 3):
				var a := ix[i]
				while root[a] != a:
					root[a] = root[root[a]]
					a = root[a]
				for k in [1, 2]:
					var b := ix[i + k]
					while root[b] != b:
						root[b] = root[root[b]]
						b = root[b]
					root[b] = a
			var grown := PackedFloat32Array() # and how far it is from the limb it grows on
			var heart := PackedVector3Array() # a branch: the middle of the wood beside each corner
			var sum := PackedVector3Array()
			sum.resize(vs.size())
			var count := PackedInt32Array()
			count.resize(vs.size())
			for i in vs.size():
				var a := i
				while root[a] != a:
					a = root[a]
				root[i] = a
				sum[a] += vs[i]
				count[a] += 1
			if m.resource_name.ends_with("cast_branches"):
				# lengths of branch, not leaves: the scraps of one length that touch go together
				var cell := {}
				for i in vs.size():
					if root[i] == i:
						cell[i] = Vector3i((sum[i] / count[i] / BRANCH_LENGTH).floor())
				var seen := {}
				var into := PackedInt32Array(range(vs.size()))
				for i in vs.size():
					var a := root[i]
					while into[a] != a:
						a = into[a]
					var key := [cell[root[i]], Vector3i((vs[i] * 500.0).round())]
					var b: int = seen.get_or_add(key, a)
					while into[b] != b:
						b = into[b]
					if a != b:
						into[a] = b
						sum[b] += sum[a]
						count[b] += count[a]
				for i in vs.size():
					var a := root[i]
					while into[a] != a:
						a = into[a]
					root[i] = a
				heart = _along(vs, root, sum, count)
				grown = _from_limb(vs, wood)
			var mids := PackedFloat32Array()
			mids.resize(vs.size() * 4)
			for i in vs.size():
				var c := sum[root[i]] / count[root[i]] if heart.is_empty() else heart[i]
				mids[i * 4] = c.x
				mids[i * 4 + 1] = c.y
				mids[i * 4 + 2] = c.z
				mids[i * 4 + 3] = fposmod(root[i] * 0.618034, 1.0) if heart.is_empty() else grown[i]
			arrays[Mesh.ARRAY_CUSTOM0] = mids
			if leafy:
				SliceLeaves.soften(arrays, mids)
			flags = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		var lods := {}
		for l in [] if hung else RenderingServer.mesh_get_surface(mesh.get_rid(), s).get("lods", []):
			var raw: PackedByteArray = l.index_data
			var list := PackedInt32Array()
			if vs.size() <= 65536:
				list.resize(raw.size() / 2)
				for i in list.size():
					list[i] = raw.decode_u16(i * 2)
			else:
				list = raw.to_int32_array()
			lods[l.edge_length] = list
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], lods, flags)
		out.surface_set_material(s, m)
	return out


## The limbs of a tree that never fold: he climbs them.
func _limbs(parts: Array) -> Mesh:
	for p in parts:
		var m: Material = p[0].surface_get_material(0)
		if m and m.resource_name.ends_with("cast_wood"):
			return p[0]
	return null


const NEAR_LIMB := 1.2


## How far every corner is from the place where its branch leaves a limb;
## NEAR_LIMB if there is none so near.
static func _from_limb(vs: PackedVector3Array, wood: Mesh) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(vs.size())
	out.fill(NEAR_LIMB)
	if wood == null:
		return out
	var limb := {}
	for v in wood.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		limb[Vector3i((v * 500.0).round())] = true
	var joints := {} # cell -> the corners that branch and limb share
	for v in vs:
		if limb.has(Vector3i((v * 500.0).round())):
			joints.get_or_add(Vector3i((v / NEAR_LIMB).floor()), {})[Vector3i((v * 8.0).round())] = v
	for i in vs.size():
		var c := Vector3i((vs[i] / NEAR_LIMB).floor())
		for x in 3:
			for y in 3:
				for z in 3:
					var k := c + Vector3i(x - 1, y - 1, z - 1)
					if joints.has(k):
						for v in joints[k].values():
							out[i] = minf(out[i], vs[i].distance_to(v))
	return out


## For every corner of these lengths of branch the nearest place on the line
## through the length, so that a branch can thin out to a point like a twig.
static func _along(vs: PackedVector3Array, root: PackedInt32Array, sum: PackedVector3Array, count: PackedInt32Array) -> PackedVector3Array:
	var way := PackedVector3Array() # of each length: from its middle towards its farthest corner
	way.resize(vs.size())
	for i in vs.size():
		var off := vs[i] - sum[root[i]] / count[root[i]]
		if off.length_squared() > way[root[i]].length_squared():
			way[root[i]] = off
	var line := PackedVector3Array() # and then the way all its corners lean, which is truer
	line.resize(vs.size())
	for i in vs.size():
		var off := vs[i] - sum[root[i]] / count[root[i]]
		line[root[i]] += off * off.dot(way[root[i]].normalized())
	var out := PackedVector3Array()
	out.resize(vs.size())
	for i in vs.size():
		var mid := sum[root[i]] / count[root[i]]
		var d := line[root[i]].normalized()
		out[i] = mid + d * (vs[i] - mid).dot(d)
	return out


const CELL := 16.0


func _mm_build() -> void:
	## One MultiMesh per mesh per 16 m cell, so plants off screen are culled.
	for name in _mm:
		var tree: bool = name in TREES
		for e in _mm[name]:
			var cells := {}
			for xf in e.list:
				var k := Vector2i(floori(xf.origin.x / CELL), floori(xf.origin.z / CELL))
				if not cells.has(k):
					cells[k] = []
				cells[k].append(xf)
			for k in cells:
				var list: Array = cells[k]
				if tree and not draft: # farther off, a picture of it stands in its place
					add_child(SliceFar.pictures(list.map(func(xf): return {"kind": "k_mango" if name == "k_neem" else name, "at": xf.origin, "tall": xf.basis.y.length() * e.h}), SliceFar.NEAR))
				for part in e.parts + ([e.seat] if e.has("seat") else []):
					var mm := MultiMesh.new()
					mm.transform_format = MultiMesh.TRANSFORM_3D
					mm.mesh = _see_through(part[0], name, _limbs(e.parts)) if tree or name in TALL or name.begins_with("k_") or name in LITTLE or name in SliceSown.OWN else part[0]
					mm.instance_count = list.size()
					for i in list.size():
						mm.set_instance_transform(i, list[i] * part[1])
						if grove.wants(name):
							grove.drawn(name, list[i].origin, mm, i)
					var mmi := MultiMeshInstance3D.new()
					mmi.multimesh = mm
					mmi.name = "MM_" + name
					mmi.set_meta("plant", name)
					mmi.set_meta("far", 70.0 if tree else 42.0)
					mmi.set_meta("shades", 1 if tree else 2 if name == "rock_moss_set_01" else 9) # from which setting on it throws a shadow
					mmi.visibility_range_end = float(mmi.get_meta("far")) * reach(0.7, quality)
					mmi.visibility_range_end_margin = 6.0
					mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
					if quality < int(mmi.get_meta("shades")):
						mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					add_child(mmi)


## Procedural gnarled dead tree, merged into one mesh. Burning ones get fire.
func _dead_tree(pos: Vector3, s: float, seed_v: int, burning: bool) -> void:
	if not plan.boss.is_empty(): # no trunk between the camera and a boss's ground
		var v := Vector2(pos.x - plan.boss_at.x, pos.z - plan.boss_at.z)
		if v.length() < plan.ring + 9.0 and v.x + v.y < 2.0:
			return
	var form := absi(seed_v) % STUMP
	for c in plan.burnt: # on the camera's side of a camp only stumps are left: a tree there would hide the fight
		var v := Vector2(pos.x - c.x, pos.z - c.y)
		if v.length() < c.z + 5.0 and v.x + v.y < c.z * 0.35:
			form = STUMP + absi(seed_v) % 3
	var key := "tree%d" % form
	if not _scenes.has(key):
		_scenes[key] = _make_tree_mesh(form)
		_woods[key] = SliceWorld.measure_bark(_dead_wood[form], _scenes[key], Transform3D())
	var mi := MeshInstance3D.new()
	mi.mesh = _scenes[key]
	mi.position = pos
	mi.rotation.y = float(seed_v % 628) / 100.0
	mi.scale = Vector3.ONE * s
	add_child(mi)
	world.add_tree(_dead_wood[form], mi.transform, s, _woods[key])
	_tree_spots.append(Vector3(pos.x, pos.z, 4.5))
	if burning:
		var f := SliceFx.fire(1.1)
		f.position = pos + Vector3(0, (2.6 if form < STUMP else 0.7) * s, 0)
		add_child(f)
		var f2 := SliceFx.fire(0.6, false)
		f2.position = pos + (Vector3(0.4, 4.2 * s, 0.3) if form < STUMP else Vector3(0.25, 0.2, 0.3))
		add_child(f2)
		f.add_to_group("camp_fire")
		f2.add_to_group("camp_fire")
		audio.attach_loop(f, "fire", -4.0)


func _make_tree_mesh(variant: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77 + variant * 13
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bark := StandardMaterial3D.new()
	bark.albedo_texture = _tex("dead_tree_trunk/textures/dead_tree_trunk_diff_1k.jpg")
	bark.normal_enabled = true
	bark.normal_texture = _tex("dead_tree_trunk/textures/dead_tree_trunk_nor_gl_1k.jpg")
	bark.albedo_color = Color(0.46, 0.40, 0.37)
	bark.uv1_scale = Vector3(2, 3, 1)
	bark.roughness = 0.95
	var wood := [[0.0, 0.0, 0.0, 0.42, -1]]
	_rough.seed = 300 + variant
	if variant >= STUMP: # broken off low, where a tree would stand before the fight
		_limb(st, Transform3D(), 0.46, 1.25, 0, true)
		wood.append([0.0, 1.1, 0.0, 0.36, 0])
	else:
		_branch(st, rng, Transform3D(), 0.42, 4.2 + rng.randf() * 1.5, 0, wood, 0)
	_dead_wood[variant] = wood
	st.generate_normals()
	st.generate_tangents()
	var mesh := st.commit()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://slice/foliage.gdshader")
	sm.set_shader_parameter("albedo_tex", bark.albedo_texture)
	sm.set_shader_parameter("normal_tex", bark.normal_texture)
	sm.set_shader_parameter("tint", bark.albedo_color)
	sm.set_shader_parameter("dead", 1.0) # it opens where it would hide him
	mesh.surface_set_material(0, sm)
	return mesh


const STUMP := 7 ## the kinds of dead tree from here on are stumps
var _dead_wood := {}
var _rough := RandomNumberGenerator.new() ## the shape of dead wood; where it stands has its own luck


## A limb of a burnt tree: it bends, swells and thins, and where it broke it is splintered.
func _limb(st: SurfaceTool, xf: Transform3D, r: float, length: float, depth: int, broken: bool) -> void:
	var sides := 11 if depth == 0 else (8 if depth == 1 else 5)
	var rings := maxi(3, int(length * (2.6 if depth < 2 else 1.6)))
	var foot := -0.45 if depth == 0 else 0.0 # its foot goes into the ground, on a slope too
	var wave_ := _rough.randf() * TAU
	var bend := r * _rough.randf_range(0.5, 1.1)
	var knots := []
	for i in sides:
		knots.append(_rough.randf_range(0.84, 1.16))
	var rows: Array[PackedVector3Array] = []
	for k in rings + 1:
		var t := k / float(rings)
		var thick := r * lerpf(1.0, 0.62, t) * _rough.randf_range(0.93, 1.07)
		if depth == 0: # the foot spreads into its roots
			thick *= 1.0 + 0.55 * pow(maxf(0.0, 1.0 - t * length / 0.7), 2.0)
		var mid := Vector3(cos(wave_), 0, sin(wave_)) * bend * sin(t * PI) + Vector3(0, lerpf(foot, length, t), 0)
		var row := PackedVector3Array()
		for i in sides + 1:
			var a := TAU * i / sides
			var out := Vector3(cos(a), 0, sin(a)) * thick * lerpf(knots[i % sides], 1.0, t * 0.4) * (1.0 + 0.10 * sin(a * 3.0 + wave_ + t * 2.0))
			var up := 0.0
			if k == rings and broken:
				up = r * 2.2 * absf(sin(i % sides * 2.4 + wave_)) # splinters
				out *= 0.55
			row.append(xf * (mid + out + Vector3(0, up, 0)))
		rows.append(row)
	for k in rings:
		for i in sides:
			for q: Array in [[k, i], [k, i + 1], [k + 1, i], [k, i + 1], [k + 1, i + 1], [k + 1, i]]:
				st.set_smooth_group(0)
				st.set_uv(Vector2(float(q[1]) / sides * maxf(1.0, roundf(r * 5.0)), q[0] / float(rings) * length * 0.55))
				st.add_vertex(rows[q[0]][q[1]])
	var heart := xf * Vector3(0, length + (-r * 0.8 if broken else r * 0.2), 0) # the torn heart, or a blunt tip
	for i in sides:
		for v: Vector3 in [rows[rings][i], rows[rings][i + 1], heart]:
			st.set_smooth_group(1)
			st.set_uv(Vector2(v.x, v.z) * 1.5)
			st.add_vertex(v)


## wood collects the solid pieces he can climb: x, y, z, radius, parent.
func _branch(st: SurfaceTool, rng: RandomNumberGenerator, xf: Transform3D, r: float, length: float, depth: int, wood: Array, from: int) -> void:
	_limb(st, xf, r, length, depth, depth > 0 and _rough.randf() < 0.45)
	for i in 3 if depth in [1, 2] else 0: # what the fire left of the twigs
		var at := xf * Transform3D(Basis(Vector3.UP, _rough.randf() * TAU) * Basis(Vector3.RIGHT, _rough.randf_range(0.6, 1.2)), Vector3(0, length * _rough.randf_range(0.35, 0.95), 0))
		_limb(st, at, r * 0.2, length * _rough.randf_range(0.18, 0.36), 3, false)
	if depth >= 3 or r < 0.05:
		return
	var tip := xf * Transform3D(Basis(), Vector3(0, length * 0.92, 0))
	wood.append([tip.origin.x, tip.origin.y, tip.origin.z, r * 0.65, from])
	var me := wood.size() - 1
	var n := rng.randi_range(2, 3)
	for i in n:
		var yaw := TAU * i / n + rng.randf_range(-0.5, 0.5)
		var pitch := rng.randf_range(0.35, 0.9)
		var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
		_branch(st, rng, tip * Transform3D(b, Vector3.ZERO), r * 0.6, length * rng.randf_range(0.55, 0.75), depth + 1, wood, me)


func _build_story_props() -> void:
	# The slain: fallen vanara scouts near the start and in the first clearing.
	var ash := StandardMaterial3D.new() # burnt black, still glowing in the cracks
	var tex := NoiseTexture2D.new()
	tex.noise = FastNoiseLite.new()
	tex.noise.frequency = 0.02
	tex.noise.fractal_octaves = 5
	tex.seamless = true
	var ramp := Gradient.new()
	ramp.offsets = [0.25, 0.5, 0.75]
	ramp.colors = [Color(0.03, 0.022, 0.02), Color(0.1, 0.065, 0.045), Color(0.3, 0.26, 0.23)]
	tex.color_ramp = ramp
	ash.albedo_texture = tex
	ash.uv1_triplanar = true
	ash.uv1_scale = Vector3.ONE * 1.6
	ash.roughness = 1.0
	var kin := load("res://slice/assets/angada/angada_shadow.glb") as PackedScene
	var lost := ["citizen1", "soldier", "citizen3", "scout", "citizen2"]
	for i in plan.d.fallen.size():
		var p: Array = plan.d.fallen[i]
		if PolyGame.on:
			_lay_down(lost[i % lost.size()], ground(p))
			continue
		var c := kin.instantiate() as Node3D
		c.scale = Vector3.ONE * randf_range(0.8, 0.95)
		c.position = ground(p)
		c.rotation = Vector3(0, randf() * TAU, 0)
		add_child(c)
		var sk := SliceActor._find(c, "Skeleton3D") as Skeleton3D
		var ap := AnimationPlayer.new()
		c.add_child(ap)
		ap.root_node = NodePath("..")
		ap.add_animation_library("", AngadaLook.clips(sk))
		ap.play("Death01")
		ap.seek(ap.get_animation("Death01").length - 0.01, true)
		ap.pause()
		for m in SliceActor._all(c, "MeshInstance3D"):
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF # they lie flat
			for s in m.mesh.get_surface_count():
				m.set_surface_override_material(s, ash)
		SliceFx.stain(self, c.position, 2.6)
	# Rakshasa stakes with tattered banners
	for p in plan.d.stakes:
		war_stake(ground(p))
	for p in plan.d.props: # [a name from tasks/props.gd, x, z, turn in degrees, size]
		var n := SliceProps.make(p[0])
		add_child(n)
		n.position = ground([p[1], p[2]])
		n.rotation.y = deg_to_rad(p[3])
		n.scale = Vector3.ONE * p[4]
		var half: Array = {"chariot": [0.9, 1.1, 1.3], "wreck": [1.2, 1.6, 1.0], "boat": [0.7, 2.2, 0.8], "drum": [0.6, 0.6, 1.2], "sledge": [0.6, 1.1, 0.5]}.get(p[0], [])
		if half:
			world.add_box(Vector2(p[1], p[2]), Vector2(half[0], half[1]) * p[4], n.rotation.y, n.position.y - 0.4, n.position.y + half[2] * p[4])


func war_stake(at: Vector3) -> void:
	var b := SliceBanner.make("camp")
	b.position = at - Vector3(0, 0.1, 0)
	b.rotation = Vector3(randf_range(-0.12, 0.12), randf_range(-0.5, 0.5), randf_range(-0.12, 0.12))
	add_child(b)


## The great diya shrine; its lamp has "great": true in the file.
func _build_shrine(at: Vector3) -> void:
	var shrine := SliceBuildings.new()
	add_child(shrine)
	shrine._raise(self, "lamp_shrine", Vector2(at.x, at.z), 0.0, 1.0)
	shrine_flame = Node3D.new()
	shrine_flame.position = at + Vector3(0, 3.62, 0) # in the bowl on its head
	add_child(shrine_flame)
	# the little lamps on its arms take fire from the great one (SliceLamp.kindle)
	for ring in 3:
		for i in 4:
			var a := PI / 4 + PI / 2 * i
			var arm := 0.70 - ring * 0.05
			var cup := Node3D.new()
			cup.name = "Cup%d" % (ring * 4 + i)
			shrine_flame.add_child(cup)
			cup.global_position = at + Vector3(cos(a) * arm, 1.72 + ring * 0.55, sin(a) * arm)
	SliceFx.stain(self, at + Vector3(1.9, 0.02, 2.1), 1.6) # who fell defending it


func _in_ruin(x: float, z: float) -> bool:
	for b in world.boxes:
		var q := b.local(Vector3(x, 0, z)).abs()
		if q.x < b.h.x + 0.8 and q.y < b.h.y + 0.8:
			return true
	return false


## Old temple stones, each [x, z, half width, half depth, turn, bottom, top];
## heights above the ground at the ruin's middle.
func _build_ruins() -> void:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://slice/ruin.gdshader")
	mat.set_shader_parameter("wall", _tex("rabdentse_ruins_wall/rabdentse_ruins_wall_diff_1k.jpg"))
	mat.set_shader_parameter("wall_n", _tex("rabdentse_ruins_wall/rabdentse_ruins_wall_nor_gl_1k.jpg"))
	mat.set_shader_parameter("moss", _tex("mossy_rock/mossy_rock_diff_1k.jpg"))
	var nt := NoiseTexture2D.new()
	nt.noise = FastNoiseLite.new()
	nt.noise.frequency = 0.02
	nt.seamless = true
	mat.set_shader_parameter("patches", nt)
	for r in plan.d.ruins:
		var mid := Vector2(r.at[0], r.at[1])
		var base := height_at(mid.x, mid.y)
		for s in r.stones:
			var c := mid + Vector2(s[0], s[1]).rotated(-r.turn)
			var b := world.add_box(c, Vector2(s[2], s[3]), r.turn + s[4], base + s[5], base + s[6])
			var mi := MeshInstance3D.new()
			mi.mesh = _stone_mesh(Vector3(s[2] * 2.0, s[6] - s[5], s[3] * 2.0))
			mi.material_override = mat
			mi.position = Vector3(c.x, (b.y0 + b.y1) * 0.5, c.y)
			mi.rotation.y = b.yaw
			add_child(mi)


## A block with worn, bevelled edges.
func _stone_mesh(size: Vector3) -> ArrayMesh:
	var bev := minf(0.09, minf(size.x, minf(size.y, size.z)) * 0.2)
	var h := size * 0.5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1) # hewn stone: flat faces, sharp edges
	var rings := [[-h.y, 0.0], [h.y - bev, 0.0], [h.y, bev]]
	var corners := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	var at := func(ring: Array, k: int) -> Vector3:
		# eight points a ring: every corner is cut
		var c: Vector2 = corners[(k / 2) % 4]
		var nx: Vector2 = corners[((k / 2) + (1 if k % 2 else 3)) % 4]
		var full := Vector2(c.x * (h.x - ring[1]), c.y * (h.z - ring[1]))
		var to := Vector2(nx.x * (h.x - ring[1]), nx.y * (h.z - ring[1]))
		var p: Vector2 = full + (to - full).normalized() * bev
		return Vector3(p.x, ring[0], p.y)
	for i in 2:
		for k in 8:
			var a: Vector3 = at.call(rings[i], k)
			var b: Vector3 = at.call(rings[i], (k + 1) % 8)
			var c: Vector3 = at.call(rings[i + 1], (k + 1) % 8)
			var d: Vector3 = at.call(rings[i + 1], k)
			for v in [a, b, c, a, c, d]: # clockwise from outside, or the block is a hollow shell
				st.add_vertex(v)
	for k in range(1, 7):
		for v in [at.call(rings[2], 0), at.call(rings[2], k), at.call(rings[2], k + 1)]:
			st.add_vertex(v)
	st.generate_normals()
	st.index()
	return st.commit()


var sea: SliceSea ## salt water, where there is any
var water_mat: ShaderMaterial


func _build_water() -> void:
	if plan.realm.water in ["sea", "isle"] and not plan.d.silt:
		sea = SliceSea.new(self)
		water_mat = sea.material_override
		sea.position = Vector3(plan.middle.x, SliceWorld.WATER, plan.middle.y)
		add_child(sea)
		world.sea = sea
		if plan.d.get("land", {}).has("road"):
			add_child(SliceCauseway.new(self))
			if plan.d.land.has("grows"):
				add_child(SliceCauseway.End.new(self, plan.d.land.grows))
		return
	var m := SliceWater.mat("river.gdshader", "flood" if plan.d.silt else "river")
	m.set_shader_parameter("silt", 1.0 if plan.d.silt else 0.0)
	var mi := MeshInstance3D.new()
	mi.name = "Water"
	var q := PlaneMesh.new()
	q.size = Vector2.ONE * SliceCountry.REACH * 2.0
	mi.mesh = q
	mi.material_override = m
	water_mat = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(plan.middle.x, SliceWorld.WATER, plan.middle.y)
	add_child(mi)


## Living jungle: {kind, at, up: perch height above ground (kites: -1 circles),
## round: where an elephant feeds in turn}. Animals keep away from the camps.
func _build_wildlife() -> void:
	SliceWildlife._taken.clear()
	for w in plan.d.animals:
		var a := _animal(w)
		if w.has("round"):
			a.round_trip.assign(w.round.map(func(p): return Vector2(p[0], p[1])))


func _animal(w: Dictionary) -> SliceWildlife:
	var a := SliceWildlife.new()
	add_child(a)
	a.setup(self, w.kind, Vector2(w.at[0], w.at[1]), float(w.get("up", 0.0)))
	wildlife.append(a)
	return a


## Who comes home when a camp is beaten: its "returns" in the file.
func life_returns(id: String) -> void:
	var wait := 2.5
	for w in _returns(id):
		wait += 0.9
		get_tree().create_timer(wait).timeout.connect(func():
			_animal(w).come_home())


func _returns(id: String) -> Array:
	if plan.camps.has(id):
		return plan.camps[id].returns
	if id == "boss":
		return plan.boss.returns
	var m := _mission(id)
	return m.d.get("returns", []) if m else []


# ------------------------------------------------------------------ flow
## Behind the title: Angada before the huts of his people, the wind in the palms.
func _title_scene(dt: float) -> void:
	var at := plan.start + Vector3(2.4, 0, 2.2)
	if _title_t == 0.0:
		hero.visible = true
		hero.input_enabled = false
		at.y = height_at(at.x, at.z)
		hero.mover.place(at)
		hero.position = hero.mover.pos
	_title_t += dt
	hero.facing = 1.02
	hero.tick(dt)
	hero.facing = 1.02
	var o := plan.start + Vector3(6.0, 0, 6.0)
	o.y = height_at(o.x, o.z)
	var eye := o + Vector3(0, 1.3, 0) + Vector3(0.45, 0.10, -0.8) * sin(_title_t * 0.11)
	cam.fov = 48.0
	cam.global_position = eye
	cam.look_at(o + Vector3(-14.0, 3.0, -8.0))


## Where he may start: "start", one of the file's "places" (menu Chapters), or
## "continue", the saved journey.
func start_play(place := "start") -> void:
	mode = "play"
	progress.clear()
	SlicePassage.of(self).begin()
	grove.clear()
	loose.clear()
	traps.clear()
	devotion.clear()
	styles.clear()
	allies.clear()
	cam.fov = 40.0
	hero.input_enabled = true
	hero.visible = true
	hero.position = plan.start
	stage = "roam"
	for g in plan.camps:
		for q in plan.camps[g].guards:
			_guard(q, g)
	for m in missions:
		m.start()
	var quiet := false
	for p in plan.places():
		if p.id != place:
			continue
		if p.has("lamp"):
			var l := progress.lamp(p.lamp)
			l.kindle(not l.great)
			checkpoint = l.at
			hero.position = checkpoint
			if p.get("bhakti", false):
				hero.bhakti = hero.max_bhakti
		elif p.has("task"):
			checkpoint = ground(_mission(p.task).d.entry)
			hero.position = checkpoint
			quiet = true # that place tells its own story
	if place == "continue":
		progress.go_on()
		finds.setup(self)
		hud.note(plan.title, progress.where(), "", 2.5)
		snap_camera()
		return
	progress.begin(place)
	finds.setup(self)
	if not quiet:
		hud.story(SliceHud._titled(plan.d.kicker), plan.title, plan.d.intro)
	snap_camera()
	if place == "start" and not quiet:
		SlicePassage.of(self).arrive()


## Puts him down here, wherever the level begins.
func stand_at(p: Vector3) -> void:
	hero.position = world.collide(ground([p.x, p.z]) + Vector3(0, 0.2, 0), 0.5).p
	hero.mover.place(hero.position)
	checkpoint = hero.position
	snap_camera()


## A guard of a camp: {kind, at, beat, looks}.
func _guard(q: Dictionary, g: String) -> void:
	var d := _spawn(SlicePlan.rakshasa(q.kind), SlicePlan.v3(q.at), g, false)
	d.looks = q.get("looks", []).map(func(a): return deg_to_rad(a))
	d.stand_guard()
	fit(d, q)
	d.beat = q.get("beat", []).map(func(p): return SlicePlan.v3(p))


## The player gives up a fight: back to the last lamp, as after a fall, but
## it does not count as one.
func back_to_light() -> void:
	if mode != "play" or stage == "won":
		return
	_respawn_t = -1.0
	_respawn()
	snap_camera()


## A day of mourning: no enemies, no weapons, no hurry.
func solemn() -> bool:
	return plan.peace() and plan.d.ending.get("quiet", false) or hero != null and hero.bears != null and hero.bears.has_method("solemn") # the last walk with Laghu


## The war is over: his mace hangs on his back and no button draws it ("at_rest": true in the level's file).
func at_rest() -> bool:
	return plan.d.at_rest


## Does the use button already mean something else here? Whatever wrote a hint
## that is neither his own nor a trap's comes first.
func busy_hands(p: Vector3) -> bool:
	return tip_before != "" or grove._other_use(p) or lamps.any(func(l): return l.reach(p) and l.wanted(hero))


func _process(dt: float) -> void:
	if mode == "title":
		_title_scene(dt)
		return
	elapsed += dt
	_clock += dt / maxf(Engine.time_scale, 0.01)
	_pace_was = Engine.time_scale
	_set_pace()
	SlicePace.begin()
	if hero:
		hero.tick(dt)
	views.hold(dt)
	limits.tick(dt)
	SlicePace.lap("Angada")
	_turn = (_turn + 1) % 4
	var nth := 0
	var rest := in_scene() # while the story speaks nobody hunts or strikes, near or far
	for d in demons.duplicate() if not rest else []:
		if is_instance_valid(d):
			nth += 1
			_wakes(d, dt, nth % 4 == _turn)
	if not rest:
		treewatch.tick(dt)
	SlicePace.lap("rakshasas")
	if not rest:
		allies.tick(dt)
	SlicePace.lap("companions")
	gifts.tick(dt)
	SlicePace.lap("gifts")
	if not rest:
		for x in extras:
			x.tick(dt)
	events.tick(dt)
	SlicePace.lap("events")
	_separate()
	if not rest:
		_tick_bolts(dt)
		_tick_shots(dt)
	_tick_palms(dt)
	loose.tick(dt)
	if not rest:
		traps.tick(dt)
	SlicePace.lap("things")
	grove.tick(dt)
	SlicePace.lap("trees")
	bag.tick(dt)
	devotion.tick(dt)
	styles.tick(dt)
	_tick_orbs(dt)
	SlicePace.lap("satchel")
	story.tick(dt)
	SlicePace.lap("story")
	_tick_stage(dt)
	SlicePace.lap("steps")
	progress.tick(dt)
	SlicePace.lap("saving")
	view.tick(dt)
	weather.tick(dt)
	mood.tick(dt)
	SlicePace.lap("weather")
	_tick_brush(dt)
	SlicePace.lap("grass")
	_tick_camera(dt)
	SlicePace.lap("camera")
	_tick_boss(dt)
	SlicePace.lap("boss")
	if _respawn_t >= 0.0:
		_respawn_t -= dt / maxf(Engine.time_scale, 0.01)
		if _respawn_t < 0.0:
			_respawn()
	var embers := get_node_or_null("Embers")
	if embers:
		embers.global_position = hero.global_position
	audio.set_combat((_live_demons() > 0 or (boss_started and boss and not boss.dead)) and not (stage == "boss" and plan.boss.get("hush", false))) # hush: a fight without the drums


## Do the people of the story play a great moment just now?
func in_scene() -> bool:
	return is_instance_valid(played) and played.on


## A scene begins: what flies is gone, and strikes already begun are called off.
func call_off() -> void:
	for list: Array in [bolts, shots]:
		for b in list:
			if is_instance_valid(b.node):
				b.node.queue_free()
		list.clear()
	for d in demons:
		if not is_instance_valid(d) or d.dead or d.group == "boss":
			continue
		if d.telegraph:
			d.telegraph.queue_free()
			d.telegraph = null
		if d.state in ["windup", "strike", "leap"]:
			d.stop_action()
			d.fly = Vector3.ZERO
			d.position.y = height_at(d.position.x, d.position.z)
			d._set_state("chase")
		d.cd = maxf(d.cd, 1.5)
	hero.poison = 0.0
	hud.hurt_t = 0.0


var _turn := 0
const FAR_OFF := 34.0 ## metres: nobody can be fought or heard from here


## Far from Angada and outside the picture?
func unseen(p: Vector3) -> bool:
	return p.distance_squared_to(hero.position) > FAR_OFF * FAR_OFF and not cam.is_position_in_frustum(p + Vector3(0, 1.0, 0))


## Rakshasas far away and out of the picture go on with their rounds, but only at
## every fourth picture, and their bodies rest. Whoever fights is always awake.
func _wakes(d: SliceDemon, dt: float, his_turn: bool) -> void:
	if d.group != "boss" and not d.dead and d.state in ["guard", "return", "dormant"] and d.fly == Vector3.ZERO and unseen(d.position):
		d.owed += dt
		if d.process_mode == Node.PROCESS_MODE_INHERIT:
			d.process_mode = Node.PROCESS_MODE_DISABLED
			d.set_meta("rests", true)
		if not his_turn:
			return
		dt = d.owed
	elif d.has_meta("rests"):
		d.remove_meta("rests")
		d.process_mode = Node.PROCESS_MODE_INHERIT
		dt += d.owed
	d.owed = 0.0
	if his_turn or not d.anim.active and d.state != "guard": # whoever stirs has his limbs at once
		_fine(d)
	d.tick(dt)


static var spares := true ## for comparing in a test

## Outside the picture nobody needs his fingers closed, his soles on the stones and his weapon kept out of his
## body: that is the dearest work on a figure. It wakes a little before he comes into the picture.
func _fine(d: SliceDemon) -> void:
	var p := d.global_position + Vector3(0, 1.0, 0)
	var seen := d.group == "boss" or not spares or in_scene() or cam.is_position_in_frustum(p + (hero.global_position + Vector3(0, 1.0, 0) - p).limit_length(4.0))
	var still := not seen and d.state == "guard" and d.fly == Vector3.ZERO # and on his round his limbs may rest altogether
	if d.anim.active == still:
		d.anim.active = not still
	if seen == not d.has_meta("plain"):
		return
	if seen:
		d.remove_meta("plain")
	else:
		d.set_meta("plain", true)
	for m in d.skel.get_children():
		if m is SliceClear or m is SliceSoles or m is PolyFingers or m is PolyPad:
			m.active = seen


## Does the picture show him, all but the outermost edge? Whoever shoots at Angada
## must be seen: no arrow and no spell comes from outside the picture.
func in_picture(p: Vector3) -> bool:
	return cam.is_position_in_frustum(p + Vector3(0, 1.0, 0)) and cam.is_position_in_frustum(p + Vector3(0, 1.0, 0) + (p - hero.position).normalized() * 0.6)


const SURVEY := 27.0 ## metres: from here on the eye shows him a camp that has not noticed him
var _survey := 0.0
var _survey_to := Vector3.ZERO


## The one who flees from Angada in a chase (tasks/chase.gd).
func quarry() -> SliceDemon:
	for d in demons:
		if is_instance_valid(d) and d.quarry and not d.dead:
			return d
	return null


## Before a camp the eye steps back and leans toward it, so that he sees the guards
## before they can see him. Once one of them is on to him it is the usual picture.
func _look_ahead(dt: float) -> Vector3:
	var d := quarry()
	if d: # whoever he hunts stays in the picture
		if mode == "play" and _shot_k <= 0.0:
			_survey = move_toward(_survey, 1.0, dt * 1.2)
			_survey_to = _survey_to.lerp(((d.position - hero.position) * Vector3(0.45, 0, 0.45)).limit_length(4.8), clampf(dt * 2.5, 0, 1))
			return _survey_to * smoothstep(0.0, 1.0, _survey)
	var sum := Vector3.ZERO
	var n := 0
	if mode == "play" and not arena.up() and not hero.crouching and hero.mover.grounded() and _shot_k <= 0.0:
		for e in demons:
			if not is_instance_valid(e) or e.dead or not e.visible or e.group == "boss" or e.state == "dormant":
				continue
			var to: Vector3 = (e.position - hero.position) * Vector3(1, 0, 1)
			if to.length() > SURVEY:
				continue
			if not e.state in ["guard", "return"]:
				n = 0
				break
			sum += to
			n += 1
	_survey = move_toward(_survey, 1.0 if n >= 2 else 0.0, dt * (0.8 if n >= 2 else 1.8))
	if n >= 2:
		_survey_to = _survey_to.lerp((sum / n).limit_length(4.0), clampf(dt * 2.0, 0, 1))
	return _survey_to * smoothstep(0.0, 1.0, _survey)


func _cam_target(focus: Vector3) -> Vector3:
	var near := smoothstep(0.0, 1.0, om_view)
	var p := deg_to_rad(cam_pitch) - 0.2 * near
	var far := cam_dist * lerpf(1.0, 0.62, near)
	var back := Vector3(-1, 0, -1).normalized() * far * cos(p)
	return focus + back + Vector3(0, far * sin(p), 0)


## Is the way from the camera to him clear of rock at this angle?
func _pitch_clear(focus: Vector3, a: float, ruins := false) -> bool:
	var p := deg_to_rad(a)
	var ray := Vector3(-0.7071 * cos(p), sin(p), -0.7071 * cos(p))
	var d := 0.8
	while d < cam_dist + 0.9:
		var q := focus + Vector3(0, 0.9 * (1.0 - d / (cam_dist + 0.9)), 0) + ray * d
		if height_at(q.x, q.z) > q.y - minf(1.0, d / 6.0):
			return false
		if ruins and d > 1.2 and world.in_stone(q):
			return false
		d += 0.7
	return true


## Before a boss the eye sinks a little: he stands up against the smoke, as tall as he is.
func _lowest() -> float:
	if canopy.up() and not arena.up(): # over the treetops he sees where they lead
		return 42.0
	return CAM_BOSS if arena.up() and arena.giant() <= 0.0 else lerpf(CAM_PITCH, CAM_SURVEY, smoothstep(0.0, 1.0, _survey))


## The lowest camera angle from which no rock stands between it and him. Under
## a cliff that is nearly straight down.
func _clear_pitch(focus: Vector3) -> float:
	var open_ := [_lowest(), 55.0, 61.0, 67.0, 73.0, 79.0, 84.0, 88.0]
	if hero.flying: # on the wing he looks over the land and sees who flies ahead
		open_ = [CAM_WING, 32.0, 40.0, 47.0] + open_
	for a in open_:
		if _pitch_clear(focus, a, true):
			return a
	# under an arch there is no such angle: look from where the land allows
	for a in [_lowest(), 55.0, 61.0, 67.0, 73.0, 79.0, 84.0]:
		if _pitch_clear(focus, a):
			return a
	return 88.0


## Where the ducking camera sees him and the guard below the bough with no wood
## in between: how steep (degrees), how far turned (radians) and how far away.
## Far enough back for the whole of him and the ground below. His keys turn with
## the picture (hero.gd), so that left stays left.
func _clear_view(bough: Vector3) -> Vector3:
	var ground := height_at(bough.x, bough.z)
	var tall := bough.y - ground
	var need := maxf(6.2, (tall + 1.0) / 0.70)
	var best := Vector3(31.0, 0.0, need)
	var least := INF
	for far in [need, need * 1.25, need * 0.9]:
		for turn in [0.0, 0.3, -0.3]: # lower and nearer, but the same view (Reddy, 1 Jan: no other views but the greatest moments)
			for a in [31.0, 36.0]:
				var p := deg_to_rad(a)
				var eye: Vector3 = Vector3(bough.x, ground + tall * 0.5, bough.z) + (Vector3(-0.7071 * cos(p), 0, -0.7071 * cos(p)).rotated(Vector3.UP, turn) + Vector3(0, sin(p), 0)) * far
				var cost: float = absf(need - far) * 0.5 + absf(turn) * 0.8 + (a - 31.0) * 0.03
				if cost >= least:
					continue
				if height_at(eye.x, eye.z) > eye.y - 0.5 or world.in_stone(eye) or world.in_stone(eye.lerp(bough - Vector3(0, 1.5, 0), 0.4)):
					cost += 9.0
				var limbs := {}
				for t in [0.0, 0.35, 0.7, 1.0]:
					for l in world.near_limbs(eye.lerp(bough, t)):
						limbs[l] = true
				for l in limbs:
					if cost >= least:
						break
					if minf(l.a.distance_to(bough), l.b.distance_to(bough)) > 14.0:
						continue
					var c: Vector3 = Geometry3D.get_closest_point_to_segment(eye, l.a, l.b)
					if c.distance_to(eye) < l.r(0.0) + 0.7: # wood right before the lens
						cost += 6.0
					for low in [0.7, 1.7, 2.6, tall - 1.0]:
						var body: Vector3 = bough - Vector3(0, low, 0)
						var q := Geometry3D.get_closest_points_between_segments(body + (eye - body).normalized() * 0.5, eye, l.a, l.b)
						if q[0].distance_to(q[1]) < l.r(q[1].distance_to(l.a)) + 0.12:
							cost += 3.0
				if cost < least:
					least = cost
					best = Vector3(a, turn, far)
	return best


## How far the picture is turned from its usual north, radians: only under a bough.
func view_turn() -> float:
	return _duck_turn * smoothstep(0.0, 1.0, _duck) if _duck > 0.0 else 0.0


var _beneath := Vector2.ZERO ## the angle and distance that see under the boughs while he fights there; zero = the usual
var _wood_t := 0.0
var _open := 0.0 ## how far the crown over a fight stands open, 0 to 1
var _open_at := Vector3.ZERO


## Boughs do not dissolve, and through a great tree nobody sees a fight. So while he
## fights beneath one the camera comes down under its crown, as far as it must.
func _look_under(focus: Vector3, foe: Vector3) -> void:
	var marks := [focus + Vector3(0, 1.1, 0), foe + Vector3(0, 1.1, 0)]
	var limbs := {}
	for i in range(-2, 3):
		for j in range(-2, 3):
			for l in world.near_limbs(focus + Vector3(i, 0, j) * SliceWorld.CELL):
				if l.r(0.0) > 0.07:
					limbs[l] = true
	var best := Vector2.ZERO
	var least := INF
	for o: Vector2 in [Vector2.ZERO, Vector2(40, 11.5), Vector2(33, 10.0)]:
		var a := deg_to_rad(o.x if o.x > 0.0 else _lowest())
		var far := minf(o.y, usual_dist()) if o.y > 0.0 else usual_dist()
		var eye := focus + Vector3(-0.7071 * cos(a), sin(a), -0.7071 * cos(a)) * far
		var cost := 0.0 if o == _beneath else 0.6 # rather stay than swing to and fro
		cost += 0.0 if o.x == 0.0 else 0.8 + (40.0 - o.x) * 0.03
		if o.x > 0.0 and (height_at(eye.x, eye.z) > eye.y - 0.7 or world.in_stone(eye) or not _pitch_clear(focus, o.x, true)):
			continue
		for l in limbs:
			for m: Vector3 in marks:
				var q := Geometry3D.get_closest_points_between_segments(m + (eye - m).normalized() * 0.6, eye, l.a, l.b)
				if q[0].distance_to(q[1]) < l.r(q[1].distance_to(l.a)) + 0.25:
					cost += 1.0
		if cost < least:
			least = cost
			best = o
	_beneath = best


func _over_a_fight(dt: float, focus: Vector3) -> void:
	_wood_t -= dt
	var foe := Vector3.INF
	if stage == "boss" or arena.up() or hero.mover.state in ["hang", "climb"]:
		_beneath = Vector2.ZERO
	elif _in_a_fight():
		for d in demons:
			if is_instance_valid(d) and not d.dead and d.visible and (foe == Vector3.INF or d.position.distance_squared_to(hero.position) < foe.distance_squared_to(hero.position)):
				foe = d.position
		if _wood_t <= 0.0 and foe != Vector3.INF:
			_wood_t = 0.5
			_look_under(focus, foe)
	elif _wood_t < -1.2: # the fight has been over for a moment
		_beneath = Vector2.ZERO
	# and the leaves over the two of them draw back like a curtain
	if arena.up():
		_open = 0.0
		if plan.boss.leafy and boss and is_instance_valid(boss): # trees stand in his ground: they keep their leaves, but for those before the two
			var gap := boss.position.distance_to(hero.position) # not the camera's focus: that hangs between the two already
			var mid := (hero.position + boss.position) * 0.5
			_open_at = mid if _open_at.distance_to(mid) > 25.0 else _open_at.lerp(mid, clampf(dt * 3.0, 0, 1))
			RenderingServer.global_shader_parameter_set("fight_ring", Vector4(_open_at.x, arena.centre.y, _open_at.z, 1.2 + maxf(0.0, gap * 0.5 - 2.5)))
		return
	var crown := foe != Vector3.INF and foe.distance_to(focus) < 9.0
	var prey := Vector3.INF
	if not crown and canopy.prey_at() != Vector3.INF: # a small window in the leaves, over the guard he could drop on
		prey = canopy.prey_at()
		_open_at = prey if _open <= 0.0 else _open_at.lerp(prey, clampf(dt * 8.0, 0, 1))
	if crown and _open <= 0.0:
		_open_at = focus
	if crown:
		_open_at = _open_at.lerp((focus + foe) * 0.5, clampf(dt * 3.0, 0, 1))
	var was := _open
	var wide := 1.0 if crown else 0.22 if prey != Vector3.INF else 0.0
	_open = move_toward(_open, wide, dt * (1.6 if wide > _open else 0.7))
	if _open > 0.0 or was > 0.0:
		RenderingServer.global_shader_parameter_set("fight_ring", Vector4(_open_at.x, _open_at.y, _open_at.z, _open * 1.2))


var _pitch_want := 0.0


var _downward := 0.0 ## how far the picture leans towards the guard under his tree, 0 to 1
var _fell_on := Vector3.INF ## where he drops, or has just dropped, on somebody out of a tree
var _fell_t := 0.0


## A point over the place where he comes down on somebody, for as long as the picture stays under the leaves there.
func _drop_spot(dt: float) -> Vector3:
	var k := hero.takedown
	if k.get("drop", false) and k.get("home") and is_instance_valid(k.d):
		if _fell_t <= 0.0:
			_fell_on = k.at + Vector3(0, 4.6, 0)
		_fell_t = 0.8
	else:
		_fell_t -= dt
		if hero.mover.state == "vault" or _in_a_fight() or Vector2(hero.position.x - _fell_on.x, hero.position.z - _fell_on.z).length() > 3.0:
			_fell_t = 0.0
	return _fell_on if _fell_t > 0.0 else Vector3.INF


func _tick_camera(dt: float) -> void:
	var focus := hero.global_position + arena.lean() # a boss is kept in the picture
	# rises quickly when a cliff comes between them, settles back slowly
	if _turn % 2 == 0 or _pitch_want == 0.0:
		_pitch_want = _clear_pitch(_cam_focus)
		# and starts rising before he is behind it
		if Vector2(hero.vel.x, hero.vel.z).length() > 0.5:
			_pitch_want = maxf(_pitch_want, _clear_pitch(_cam_focus + Vector3(hero.vel.x, 0, hero.vel.z) * 0.5))
	var want := _pitch_want
	_over_a_fight(dt, focus)
	if _beneath.x > 0.0:
		want = _beneath.x
	var pitch_was := cam_pitch
	cam_pitch = lerpf(cam_pitch, want, clampf(dt * ((40.0 if world.in_stone(cam.global_position) else 14.0) if want > cam_pitch else 3.0), 0, 1))
	if SliceViews.calm and not world.in_stone(cam.global_position): # a calm camera never tilts with a jerk, not even for a cliff
		cam_pitch = clampf(cam_pitch, pitch_was - CALM_TILT * dt, pitch_was + CALM_TILT * dt)
	# under a bough near the ground the camera ducks beneath the leaves
	# and it goes down with him when he drops on somebody: from above a crown hides them both
	var over := _drop_spot(dt)
	if hero.mover.state == "hang" and hero.mover.bough.p.y - height_at(focus.x, focus.z) < 6.0:
		over = hero.mover.bough.p
	var ducks := over != Vector3.INF
	_duck = move_toward(_duck, 1.0 if ducks else 0.0, dt / maxf(Engine.time_scale, 0.1) * (3.0 if canopy.up() or not hero.takedown.is_empty() else 1.8))
	var low := smoothstep(0.0, 1.0, _duck)
	if ducks:
		if _duck_for != over:
			_duck_for = over
			_duck_view = _clear_view(_duck_for)
		if hero.mover.state != "hang": # on the two of them, not on the trunk
			focus = Vector3(over.x, focus.y, over.z)
		var floor_y := height_at(focus.x, focus.z)
		focus.y = floor_y + (over.y - floor_y) * 0.5 - 0.9
	_downward = move_toward(_downward, 1.0 if hero.mover.perch and canopy.prey_at() != Vector3.INF else 0.0, dt * 2.0)
	if _downward > 0.0 and canopy._prey_at != Vector3.INF: # both of them in the picture: him, and the guard underneath
		focus = focus.lerp(canopy._prey_at, 0.55 * smoothstep(0.0, 1.0, _downward))
	if hero.mover.state == "vault": # the picture rises ahead of him, out of the leaves
		focus.y = lerpf(focus.y, hero.mover.bound_for.top.y, 0.75)
	# step back a little when he is off the ground, to show where he can go
	var high: float = focus.y - height_at(focus.x, focus.z)
	var off: bool = hero.mover.on_climb() or high > 2.5
	if _clock < _close_until and not SliceViews.calm:
		# leans in for a finisher or a silent kill
		cam_dist = lerpf(cam_dist, 10.5 if stage in ["boss", "won"] else 7.2, clampf(dt / maxf(_pace_was, 0.03) * 6.0, 0, 1))
	else:
		cam_dist = lerpf(cam_dist, minf(_beneath.y, usual_dist()) if _beneath.y > 0.0 else usual_dist() + ((1.5 if hero.flying else 0.0) + arena.back() + (canopy.back() if canopy.up() else 3.0 if off and hero.mover.state != "hang" else (2.5 if hero.crouching else 4.9 * smoothstep(0.0, 1.0, _survey)))) / maxf(own_dist, 1.0), clampf(dt * (1.6 if cam_dist > usual_dist() - 0.5 else 4.0), 0, 1))
	focus += mark.peek(dt) + _look_ahead(dt)
	var follow := Vector3(6, 6.0 + absf(hero.mover.vel.y) * 0.4, 6) * dt
	_cam_focus = Vector3(lerpf(_cam_focus.x, focus.x, minf(follow.x, 1)), lerpf(_cam_focus.y, focus.y, minf(follow.y, 1)), lerpf(_cam_focus.z, focus.z, minf(follow.z, 1)))
	_cam_pos = _cam_target(_cam_focus)
	lookouts.note(_cam_pos, _cam_focus)
	var wide := lookouts.tick(dt) * (1.0 - low)
	if wide > 0.0:
		_cam_pos = lookouts.eye(_cam_pos, _cam_focus, wide)
	var held := lookouts.hold(_cam_pos, _cam_focus)
	if not held.is_empty():
		_cam_pos = held[0]
		_cam_focus = held[1]
	elif lookouts.snap:
		lookouts.snap = false
		_cam_focus = focus
		_cam_pos = _cam_target(_cam_focus)
	if low > 0.0:
		var a := _duck_view.x
		_duck_pitch = lerpf(_duck_pitch, a, clampf(dt * 5.0, 0, 1))
		var p := deg_to_rad(lerpf(cam_pitch, _duck_pitch, low))
		var far := lerpf(cam_dist, _duck_view.z, low)
		_duck_turn = lerpf(_duck_turn, _duck_view.y, clampf(dt * 5.0, 0, 1))
		_cam_pos = _cam_focus + Vector3(-0.7071 * cos(p), 0, -0.7071 * cos(p)).rotated(Vector3.UP, _duck_turn * low) * far + Vector3(0, far * sin(p), 0)
	_kick = _kick.lerp(Vector3.ZERO, clampf(dt * 14.0, 0, 1))
	if mouth_view > 0.0:
		var mp := deg_to_rad(lerpf(cam_pitch, 38.0, mouth_view))
		var mf := cam_dist + 2.0 * mouth_view
		_cam_pos = _cam_focus + Vector3(-0.7071 * cos(mp), 0, -0.7071 * cos(mp)) * mf + Vector3(0, mf * sin(mp), 0)
	if mouth_view <= 0.0: # never inside a hill: there he sees torn slivers of rock and holes between them
		for o in [Vector2.ZERO, Vector2(1, 1), Vector2(-1, -1)]:
			_cam_pos.y = maxf(_cam_pos.y, height_at(_cam_pos.x + o.x, _cam_pos.z + o.y) + 1.2)
	cam.global_position = _cam_pos + _kick
	cam.look_at(_cam_focus + _kick + Vector3(0, 1.0 + wide * SliceLookouts.LIFT + mouth_view * 1.6, 0))
	_calm_aim(dt, low)
	# the leaves open wider where he stands on a bough or hangs from it
	var aloft: bool = hero.mover.floor_kind in ["limb", "perch"] and hero.mover.grounded()
	_room = lerpf(_room, 2.0 if ducks else (1.45 if aloft else (1.7 if hero.crouching else 1.5 if _in_a_fight() else 1.0)), clampf(dt * 5.0, 0, 1))
	RenderingServer.global_shader_parameter_set("hero_room", _room)
	var chest: Vector3 = Vector3(hero.global_position.x, focus.y, hero.global_position.z) + Vector3(0, 0.8 if hero.mover.floor_kind == "perch" and hero.mover.grounded() else 1.1, 0)
	if low > 0.0: # and behind him too, so that no sprig hangs between him and the guard
		chest += (chest - _cam_pos).normalized() * 1.1 * low
	RenderingServer.global_shader_parameter_set("hero_chest", chest)
	canopy.tick(dt)
	views.lean(cam, dt)
	story.lean(cam)
	_lean_shot(dt)
	if _shot_k <= 0.0:
		gaze.lean(cam, dt) # the player's own small turn, last of all


var gaze: SliceGaze
var guide: SliceGuide ## the held button, the steps and the place to stand (guide.gd)
var veil: SliceVeil
var _aim_tilt := INF


## With a calm camera he may slip from the middle of the picture for a moment; it follows him evenly instead of jerking
## after him. The farther he slips, the quicker it follows, so that he never leaves it.
func _calm_aim(dt: float, low: float) -> void:
	var tilt := cam.rotation.x
	var off := absf(tilt - _aim_tilt)
	if not SliceViews.calm or _aim_tilt == INF or off > deg_to_rad(25.0): # set down somewhere else: at once
		_aim_tilt = tilt
		return
	_aim_tilt = move_toward(_aim_tilt, tilt, maxf(deg_to_rad(lerpf(CALM_AIM * (1.5 if arena.up() else 1.0), 200.0, low)), off * 3.5) * dt)
	cam.rotation.x = _aim_tilt


# ------------------------------------------------------------------ a camera of its own for a great moment
var _shot := Transform3D()
var _shot_fov := 40.0
var _shot_k := 0.0
var _shot_new := 0
var _shot_pace := 1.6
var _shot_since := 0.0 ## when this shot came up


## Whoever wants the picture (a foot that nobody moves, a climb on a giant) asks
## for it every frame; when nobody does, the usual camera comes back by itself.
func frame_shot(from: Vector3, at: Vector3, fov := 40.0, follow := 1.0, pace := 1.6) -> void:
	from = _free_eye(from, at)
	var want := Transform3D(Basis(), from).looking_at(at)
	if _shot_k <= 0.0:
		_shot_since = _clock
	_shot = want if _shot_k <= 0.0 or _eye_jump else _shot.interpolate_with(want, clampf(follow, 0.0, 1.0))
	_eye_jump = false
	_shot_fov = fov
	_shot_new = 3
	_shot_pace = pace


## The nearest place for the camera from which nothing solid stands before `at`: a little round. During one shot it keeps
## the side it chose; only when something has stood in the way for a while does it look for another one, and cuts there.
func _free_eye(from: Vector3, at: Vector3) -> Vector3:
	var off := from - at
	if _shot_k <= 0.0 and _shot_way == 0:
		_eye_turn = INF
	if _eye_turn != INF:
		_eye_shut = 0 if _eye_free(at, off.rotated(Vector3.UP, _eye_turn)) else _eye_shut + 1
		if _eye_shut < EYE_WAITS:
			return at + off.rotated(Vector3.UP, _eye_turn)
	_eye_shut = 0
	for turn in [0.0, 0.3, -0.3, 0.6, -0.6, 0.95, -0.95, 1.4, -1.4]:
		if _eye_free(at, off.rotated(Vector3.UP, turn)):
			_eye_jump = _eye_turn != INF and absf(turn - _eye_turn) > 0.4
			_eye_turn = turn
			return at + off.rotated(Vector3.UP, turn)
	_eye_turn = 0.0 if _eye_turn == INF else _eye_turn
	return at + off.rotated(Vector3.UP, _eye_turn)


func _eye_free(at: Vector3, to: Vector3) -> bool:
	var side := to.cross(Vector3.UP).normalized() * 0.35
	return world.sees(at, at + to) and world.sees(at + side, at + to + side) and world.sees(at - side, at + to - side)


const EYE_WAITS := 40 ## frames
var _eye_turn := INF ## radians the shot of this moment is turned from where it was asked for
var _eye_shut := 0
var _eye_jump := false


## The same, at once: a cut instead of a flight.
func cut_shot(from: Vector3, at: Vector3) -> void:
	from = _free_eye(from, at)
	_shot = Transform3D(Basis(), from).looking_at(at)
	_shot_k = 1.0


var _shot_way := 0 ## with a calm camera a shot of something far away is not flown to: 1 the picture closes, 2 it shows the shot, 3 it closes again
var _shot_dip := 0.0


func _lean_shot(dt: float) -> void:
	_shot_new -= 1
	var was := _shot_k
	var real := dt / maxf(Engine.time_scale, 0.1)
	var pace := _shot_pace
	var calm: bool = SliceViews.calm and not in_scene() and is_instance_valid(hud) and hud.has_method("fade_to")
	if calm and pace < 50.0: # a short flight takes the time its turn asks for
		pace = minf(pace, SliceViews.TURN * 1.3 / maxf(rad_to_deg(_shot.basis.z.angle_to(cam.global_basis.z)), 1.0))
	_shot_k = move_toward(_shot_k, 1.0 if _shot_new > 0 else 0.0, real * pace)
	_shot_dip -= real
	var apart := _shot.origin.distance_to(cam.global_position) > 18.0 or _shot.basis.z.angle_to(cam.global_basis.z) > deg_to_rad(40.0)
	if _shot_way == 0 and _shot_new > 0 and calm and apart and (was <= 0.0 and _shot_pace > 3.0 or was >= 1.0):
		_shot_way = 2 # a blow, a boss who rises: a cut, as in a film, not a swing round the two of them; and back through black
	elif _shot_way == 0 and was <= 0.0 and _shot_new > 0 and calm and apart:
		_shot_way = 1
		_shot_dip = SliceViews.DIP
		hud.fade_to(1.0, SliceViews.DIP)
	if _shot_way == 1:
		_shot_k = 0.0
		if _shot_dip <= 0.0:
			_shot_way = 2
			_shot_k = 1.0
			was = 1.0
			hud.fade_to(0.0, SliceViews.DIP * 1.6)
	elif _shot_way == 2 and _shot_new <= 0:
		_shot_way = 3
		_shot_dip = SliceViews.DIP
		hud.fade_to(1.0, SliceViews.DIP)
	if _shot_way >= 2:
		_shot_k = 1.0
		if _shot_way == 3 and _shot_dip <= 0.0:
			_shot_way = 0
			_shot_k = 0.0
			views.settle()
			_aim_tilt = INF
			if not passage.left: # also when a scene began meanwhile: nobody else would open it again, and he would play on in black
				hud.fade_to(0.0, SliceViews.DIP * 1.6)
	if _shot_k <= 0.0:
		if was > 0.0:
			cam.fov = 40.0
		return
	var k := smoothstep(0.0, 1.0, _shot_k)
	cam.global_transform = cam.global_transform.interpolate_with(_shot, k)
	cam.global_position += _kick * 0.5 * k
	cam.fov = lerpf(cam.fov if _shot_new > 0 and was <= 0.0 else 40.0, _shot_fov, k)
	RenderingServer.global_shader_parameter_set("hero_room", 1.9)


## How far the camera stands in ordinary play. In a boss fight never quite as near as he may like it: he must see the blow coming.
func usual_dist() -> float:
	return CAM_DIST * (maxf(own_dist, 0.85) if arena.up() else own_dist)


## Share of their full distance at which plants are still drawn: less on Low, but never so little
## that they vanish inside the picture of someone who looks from far away.
static func reach(low: float, q: int) -> float:
	return minf(low * maxf(own_dist, 1.0), 1.0) if q < 1 else 1.0


## The slider in the settings, 0 to 1; its middle is the usual distance.
static func set_own_dist(v: float) -> void:
	own_dist = lerpf(CAM_NEAR, 1.0, v * 2.0) if v < 0.5 else lerpf(1.0, CAM_FAR, v * 2.0 - 1.0)


## He moves the slider while the land stands still behind the menu: show it at once.
func show_own_dist() -> void:
	apply_quality(quality)
	if mode != "play" or _shot_k > 0.0 or _duck > 0.0 or lookouts.wide > 0.0 or not views.now.is_empty():
		return
	cam_dist = usual_dist()
	_cam_pos = _cam_target(_cam_focus)
	cam.global_position = _cam_pos
	cam.look_at(_cam_focus + Vector3(0, 1.0, 0))


func snap_camera() -> void:
	cam_dist = usual_dist()
	lookouts.wide = 0.0
	_cam_focus = hero.global_position
	cam_pitch = _clear_pitch(_cam_focus)
	_cam_pos = _cam_target(_cam_focus)
	views.snap()


## The picture shakes, and the hands feel it: `feel` is a pattern of SliceKeys.FEEL, "" for none.
func kick(amount: float, feel := "quake") -> void:
	if feel == "quake" and amount >= 0.1: # the many small tremors are for the eye only
		SliceKeys.feel("quake", clampf(amount * 1.6, 0.25, 1.0))
	elif feel != "" and feel != "quake":
		SliceKeys.feel(feel)
	if not shake_enabled or SliceViews.calm or amount < 0.2: # an ordinary blow never moves the picture
		return
	_kick += Vector3(randf_range(-1, 1), randf_range(-0.5, 0.5), randf_range(-1, 1)).normalized() * amount


func _live_demons() -> int:
	var n := 0
	for d in demons:
		if is_instance_valid(d) and not d.dead and not d.state in ["dormant", "guard", "return", "suspect"]:
			n += 1
	return n


func _group_left(g: String) -> int:
	var n := 0
	for d in demons:
		if is_instance_valid(d) and not d.dead and d.group == g:
			n += 1
	return n


var _plays: Variant = null ## whom the player plays now, as the level wrote it


## A step of the level may hand the player somebody else to play (played.gd).
func _who_plays() -> void:
	var now: Variant = SlicePlayed.now(self)
	var fresh := _plays == null # just opened: he stands where he should already
	if not fresh and (typeof(now) == typeof(_plays) and now == _plays or not story.talk.is_empty()):
		return
	_plays = now
	if fresh or now is String or not now.has("at"):
		hero.become(now)
		return
	hero.input_enabled = false
	await hud.fade_to(1.0, 0.5).finished
	hero.become(now)
	stand_at(Vector3(now.at[0], 0, now.at[1]))
	hud.fade_to(0.0, 0.8)
	hero.input_enabled = true


func _tick_stage(dt: float) -> void:
	if hero.dead:
		return
	var hp := hero.global_position
	var busy := false
	objectives.busy = null
	_who_plays()
	var said := [hud._task, hud._task_t, ""] # as it was, and what the one he is about says: whoever comes after it in the row and is not at work must not write over it
	for m in missions:
		if not m.waits() and m.tick(dt):
			busy = true
			objectives.busy = m
			said[2] = hud._task
	if busy:
		hud._task = said[2]
		hud._task_t = said[1] if said[2] == said[0] else 0.0
	if stage == "roam" and not in_scene() and story.talk.is_empty():
		for m in missions:
			if m == objectives.busy or (objectives.busy == null or not objectives.busy.d.main) and m.d.main and not m.done and not m.waits():
				m.show_how()
				break
	if stage == "roam" and tip == "":
		for l in lamps:
			if l.reach(hp):
				l.offer(hero)
	hud.prompt("")
	if tip != "":
		hud.prompt(tip)
	for g in plan.camps:
		if g in camps_broken:
			continue
		var n := _group_left(g)
		var more: Dictionary = plan.camps[g].get("more", {})
		if not more.is_empty() and not g in _reinforced and n <= int(more.when_left):
			reinforce(g)
			hud.toast(more.get("says", "More of them are coming"))
		elif n == 0 and playground == null:
			camps_broken.append(g)
			progress.want()
			hud.toast(plan.camps[g].beaten)
	if champion and champion.fell:
		champion.leave(dt)
	match stage:
		"roam":
			if not busy:
				hud.objective(_goal())
			if champion:
				pass
			elif not plan.boss.is_empty() and not (own_trial and own_trial.beaten) and not "boss" in camps_broken:
				if Vector2(hp.x - plan.boss_at.x, hp.z - plan.boss_at.z).length() < plan.boss.wake and hero.mover.state != "swim" and (trial or (story.holds(plan.boss.when) if plan.boss.has("when") else _main_done())):
					_start_boss()
			elif _main_done() and missions.any(func(m): return m.d.main) and story.talk.is_empty():
				_level_done()
		"boss":
			if boss and is_instance_valid(boss) and not boss.dead:
				hud.objective(plan.boss.goal)
				if boss.state == "stunned":
					hud.prompt("[s_interact]  Finish %s" % ("her" if boss is SliceBoss and boss.plan.get("she", false) else "him"))
				hud.boss_bar(boss.title, boss.hp / boss.max_hp, boss.enraged)
	objectives.tick(dt)
	if leader:
		leader.tick(dt)
	finds.tick(dt)


## What the corner of the screen says while no task has the word: the next
## thing that must be done, or else the level's own goal.
func _goal() -> String:
	for m in missions:
		if m.d.main and not m.done and not m.waits():
			return m.d.goal
	if boss_met and not plan.boss.is_empty(): # he knows by now who waits there
		return plan.boss.goal
	return plan.d.goal + ("    Camps broken  %d / %d" % [camps_broken.size(), plan.camps.size()] if not plan.camps.is_empty() else "")


## Is this task done, or this camp broken?
func is_done(id: String) -> bool:
	var m := _mission(id)
	return m.done if m else id in camps_broken or extras.any(func(x): return x.has_done(id))


## Everything that must be done before the end.
func _main_done() -> bool:
	return missions.all(func(m): return m.done or not m.d.main)


## The second wave of a camp; on a journey that goes on they stand ready.
func reinforce(g: String, wake_now := true) -> void:
	_reinforced.append(g)
	for q in plan.camps[g].more.guards:
		var d := _spawn(SlicePlan.rakshasa(q.kind), SlicePlan.v3(q.at), g, wake_now)
		fit(d, q)
		if not wake_now:
			d.stand_guard()


## What a level's file says of one rakshasa: how far he notices, and how many times the usual
## his health, his blows and his speed are ("sees", "health", "damage", "speed").
func fit(d: SliceDemon, q: Dictionary) -> void:
	if q.get("danger", false) and not d.grave:
		d.grave = true
		d.max_hp = float(d.look.hp)
		d.dmg = float(d.look.dmg)
		SliceRanks.strengthen(d)
	if q.has("sees"):
		d.senses = SliceSenses.seeing(d.kind, q.sees)
	if q.has("lookout"):
		d.may_look = q.lookout
		if q.lookout:
			treewatch.lookout(d)
	d.does = q.get("does", "")
	if q.has("strolls"):
		d.strolls = q.strolls
	d.max_hp *= float(q.get("health", 1.0))
	d.hp = d.max_hp
	d.dmg *= float(q.get("damage", 1.0))
	d.speed *= float(q.get("speed", 1.0))


func _spawn(kind: String, p: Vector3, g: String, wake_now := true, who: SliceDemon = null) -> SliceDemon:
	var d := who if who else SliceDemon.new()
	add_child(d)
	d.position = world.collide(Vector3(p.x, height_at(p.x, p.z), p.z), 0.6).p
	if g == "boss":
		d.position = world.in_ring(d.position, 0.6)
	d.position.y = world.floor_at(d.position + Vector3(0, 0.6, 0), 0.0, false).y
	d.home = d.position
	var to_hero := hero.global_position - d.position
	d.facing = atan2(to_hero.x, to_hero.z)
	d.setup(self, SliceRanks.mixed(self, SliceOutlaws.kind(self, kind) if d.own_look.is_empty() else kind, p, g))
	d.group = g
	d.grave = SliceRanks.is_grave(d)
	if not d.grave:
		d.shield_left = mini(d.shield_left, SliceRanks.WEAK_SHIELD)
	if g != "boss":
		SliceRanks.strengthen(d)
	if g != "boss" and not plan.d.might.is_empty(): # all of this level's, also those who come in waves
		fit(d, plan.d.might)
	if g != "boss":
		d.set_meta("post", "%s@%.1f,%.1f" % [g, p.x, p.z]) # how a save knows him
		progress.placed[d.get_meta("post")] = true
	demons.append(d)
	d.visible = false
	SliceWeather.moonlit(d)
	if wake_now:
		get_tree().create_timer(randf_range(0.0, 0.7)).timeout.connect(func():
			if is_instance_valid(d):
				d.wake())
	return d


func sheltered() -> bool:
	return hero.position.distance_to(woke_at) < 1.0 or lamps.any(func(l): return l.shelters(hero))


func light_shrine() -> void:
	for l in lamps:
		if l.great:
			l.kindle()


## Vikata breathes a wall of smoke round the fight: the one place Angada
## cannot simply leave. It goes when either of them falls (slice/boss/arena.gd).
func _start_boss() -> void:
	if stage == "boss" and is_instance_valid(boss):
		return
	stage = "boss"
	boss_started = true
	boss_met = true
	if plan.boss.lamp != "":
		checkpoint = progress.lamp(plan.boss.lamp).at
	var book := plan.boss_book()
	var v: SliceBoss = load("res://slice/boss/%s.gd" % book.get("script", "lord")).new()
	v.dress_as(book)
	var place := Vector3(0, 0, 4)
	if plan.boss.leafy: # a great tree stands in the middle: he waits beside it in the open, not under its crown
		var to := (hero.position - plan.boss_at) * Vector3(1, 0, 1)
		place = (to.normalized() if to.length() > 0.5 else Vector3.BACK).rotated(Vector3.UP, 0.9) * 7.6
	boss = _spawn("brute", plan.boss_at + place, "boss", false, v)
	v.prepare(plan.boss_book(), arena, arena.reached)
	boss.died.connect(func(_b): _on_boss_dead())
	var first: bool = not arena.told.has("intro") and arena.reached == 0
	arena.told["intro"] = true
	if arena.free: # a sub boss: his name over the running fight, no film
		hud.story("", v.plan.name.get_slice(",", 0).to_upper(), "", 2.4, true) # no sentence: it would lie over the keys while he fights
		first = false
	arena.raise(boss, first)
	hud.boss_marks = v.marks_on_bar()
	if first:
		hero.input_enabled = false
		hero._end_attack()
		if arena.entrance == null: # else his name comes when he is seen
			hud.story("", v.plan.name.get_slice(",", 0).to_upper(), v.plan.intro, 2.4, true)
	elif not arena.free:
		hud.toast({"spray": "The sea closes round you again", "dust": "The ring closes round you again"}.get(arena.look, "The smoke closes round you again" if v.plan.get("smoky", v.plan.get("script", "") == "") else "%s waits for you" % v.plan.name.get_slice(",", 0)))
	boss.wake()
	if arena.free: # he walks up, and is not simply there
		SliceArrive.send(boss)
	boss.visible = not first
	kick(0.4)


## A new stage of the fight has begun: after a fall he starts from here.
func on_boss_stage(n: int) -> void:
	arena.reached = n
	arena.falls = 0


## The painted map, once the screen has one.
func hud_map() -> SlicePainting:
	return hud.chart.painting if hud else null


func _tick_boss(dt: float) -> void:
	arena.tick(dt)
	if arena.intro_t >= 0.0:
		for a in ["s_attack", "s_jump", "s_interact", "s_dodge"]:
			if Input.is_action_just_pressed(a):
				arena.skip_intro()
		arena.film(cam, dt / maxf(Engine.time_scale, 0.01))
		if not arena.intro_on():
			arena.intro_t = -1.0
			if arena.entrance and is_instance_valid(boss):
				arena.entrance.end(boss)
			hero.input_enabled = true


func boss_summon(b: SliceDemon) -> void:
	# every camp he broke on the way leaves Vikata one fighter short
	var many: int = maxi(3 - camps_broken.size() - (1 if scouts_freed else 0), 0) if not plan.boss.has("helpers") else int(plan.boss.helpers)
	for i in many:
		var a := TAU * i / many + randf()
		_spawn(SlicePlan.rakshasa(plan.boss.get("helper", "warrior")), plan.boss_at + Vector3(cos(a), 0, sin(a)) * 11.0, "boss")
	hud.toast(plan.boss.calls if many > 0 else plan.boss.calls_none)


func _on_boss_dead() -> void:
	if playground:
		return playground.boss_fell()
	if own_trial and not _main_done(): # the way goes on behind him
		return own_trial.boss_fell()
	if champion or plan.boss.has("when") and not _main_done(): # a boss in the middle of a level: "camp:boss" is true from now on
		if champion == null:
			camps_broken.append("boss")
		stage = "roam"
		arena.drop()
		hud.boss_bar("", -1.0, false)
		slow_motion(1.2, 0.25)
		for d in demons:
			if is_instance_valid(d) and not d.dead and d != boss and d.group == "boss":
				d.die(Vector3.UP)
		if champion:
			champion.beaten()
		progress.want()
		return
	progress.won()
	stage = "won"
	arena.drop()
	hud.objective("")
	hud.boss_bar("", -1.0, false)
	for d in demons:
		if is_instance_valid(d) and not d.dead and d != boss:
			d.die(Vector3.UP)
	slow_motion(1.2, 0.25)
	if plan.d.epilogue.is_empty():
		if is_instance_valid(last_blow):
			last_blow.over.connect(_end_card)
		else:
			_end_card()
	else: # he sees his enemy fall, and then the great moment comes
		if is_instance_valid(last_blow) and not last_blow.is_queued_for_deletion():
			last_blow.over.connect(_epilogue)
		else:
			get_tree().create_timer(float(plan.d.epilogue.get("after", 5.0)), false).timeout.connect(_epilogue)


var last_blow: SliceLastBlow


## What closes the level, played by the people themselves.
func _epilogue() -> void:
	if duel:
		duel.queue_free()
	var s := SliceScene.new()
	add_child(s)
	s.stays_dark = true # it closes the level: the picture closes with it, once, and the last words come out of the dark
	SlicePassage.of(self).dark = true
	s.over.connect(_end_card)
	s.play(self, plan.d.epilogue)


## Is this step the last thing to do here?
func closes_with(m: SliceTask) -> bool:
	return (plan.boss.is_empty() or "boss" in camps_broken) and missions.all(func(q): return q == m or q.done or not q.d.main)


## The last task is done, in a level without a boss.
func _level_done() -> void:
	progress.won()
	stage = "won"
	hud.objective("")
	if plan.d.epilogue.is_empty():
		_end_card()
	else:
		_epilogue()


var own_trial: SliceEditorTrial ## set only while a level of one's own is played
var passage: SlicePassage ## how he comes in and goes out
var treewatch := SliceTreeWatch.new() ## who looks up into the trees
var playground: SlicePlayground ## set only on the powers playground
var duel: SliceDuel


func _end_card() -> void:
	SlicePassage.of(self).depart() # words, Om, he walks on, one fade; then `finished`


func _on_hero_died(_h) -> void:
	if stage == "boss":
		arena.falls += 1
	hud.death()
	audio.play("roar", -10.0, 0.0)
	_respawn_t = 3.5


var falls := 0


## Vikata settles again until Angada comes back for him: after a fall, or when he ran far from a sub boss.
func boss_left() -> void:
	arena.drop()
	stage = "roam"
	boss_started = false
	hud.boss_bar("", -1.0, false)
	for d in demons:
		if is_instance_valid(d) and d.group == "boss":
			if d.telegraph:
				d.telegraph.queue_free()
			d.queue_free()
	demons = demons.filter(func(x): return is_instance_valid(x) and x.group != "boss")
	boss = null
	if champion:
		champion.again()


func _respawn() -> void:
	falls += 1
	hero.revive(checkpoint)
	allies.regroup()
	loose.clear()
	traps.clear()
	devotion.clear()
	styles.clear()
	gifts.clear()
	events.clear()
	trail.clear()
	for d in demons:
		if is_instance_valid(d) and not d.dead and d.group != "boss":
			d.go_home()
	woke_at = hero.position
	for m in missions:
		m.reset()
	for x in extras:
		x.again()
	hud.revive()
	if stage == "boss" and boss and is_instance_valid(boss) and not boss.dead:
		boss_left()
	snap_camera()


# ------------------------------------------------------------------ combat
## A blow of the hero's. c is a line of SliceMoves.M: its shape says whom it reaches.
func hero_strike(h: SliceHero, c: Dictionary) -> void:
	var slam: bool = c.shape == "slam"
	var ahead := h.forward()
	_blow_in_plants(h, c)
	var center := h.global_position + (ahead * 1.3 if slam else Vector3.ZERO)
	var any := false
	var killed := false
	var hard: bool = c.get("effect", "") != "" or c.dmg >= 22.0
	for d in demons.duplicate():
		if not is_instance_valid(d) or d.dead or d.state in ["dormant", "emerge", "blink"]:
			continue
		var body: Vector3 = d.met_at(center)
		var to: Vector3 = body - center
		var rise := absf(to.y)
		to.y = 0
		var dist: float = to.length() - d.radius
		if rise > (2.0 if d.state != "launched" else 3.4) + (1.5 if d.kind == "brute" else 0.6 if d.heavy() else 0.0):
			continue
		match c.shape:
			"line":
				var along := to.dot(ahead)
				if along < -0.2 or along - d.radius > c.range or absf(to.dot(ahead.cross(Vector3.UP))) > c.width * 0.5 + d.radius:
					continue
			"arc":
				if dist > c.range or dist > 0.3 and rad_to_deg(ahead.angle_to(to)) > c.arc * 0.5:
					continue
			_:
				if dist > c.range:
					continue
		# one he aims at takes it full, those beside only half
		d.glanced = hard == false and is_instance_valid(h.target) and h.target != d
		# a dive breaks whoever he lands on and only shakes those further out
		var near: float = lerpf(1.0, 0.45, smoothstep(0.8, c.range, dist)) if c.has("dive") else ((0.55 if d.grave else 0.85) if d.glanced else 1.0)
		var from := h.global_position if not slam else center
		_hurt(d, c, near, from, body + Vector3(0, minf(d.tall() * 0.62, 1.5), 0) - to.normalized() * d.radius * 0.6)
		any = true
		killed = killed or d.dead
	grove.struck(h, c, any)
	loose.hit(h, c)
	if not any:
		_strike_wall(h, c)
	gifts.struck(h, c)
	traps.struck(h, c)
	devotion.struck(h, c)
	if pieces:
		pieces.tide.struck(h, c)
	for m in missions:
		if not m.done and not m.waits():
			m.struck(h, c)
	for x in extras:
		x.struck(h, c)
	if any:
		noise(h.global_position, SliceSenses.FIGHT)
		var big: bool = c.dmg >= 28.0
		hitstop(0.19 if killed and hard else 0.15 if hard else 0.11 if killed else 0.075)
		kick(0.42 if big else 0.32 if hard else 0.14, "finish" if killed and hard else "heavy" if big or hard else "light")
		if hard:
			_shock(h, c, center)
	if slam and h.mover.grounded(): # the ground feels it, whoever is there
		SliceFx.crack(self, center, clampf(float(c.range) * 0.75, 1.6, 3.6))
		if h.weapon in ["gada", "club", "hammer"]:
			SliceBlaze.at(self, Vector3(center.x, h.global_position.y, center.z), clampf(float(c.range) * 0.32, 0.9, 1.6))
		SliceFx.burst(self, center + Vector3(0, 0.1, 0), "dust", Vector3.UP, 1.1)
		if not any:
			kick(0.2)


## A heavy blow goes on through the one it hits: those close behind him stagger too.
func _shock(h: SliceHero, c: Dictionary, center: Vector3) -> void:
	for d in demons.duplicate():
		if not is_instance_valid(d) or d.dead or d is SliceBoss or d.state in ["dormant", "emerge", "blink", "launched"] or d.unaware():
			continue
		var to: Vector3 = (d.global_position - center) * Vector3(1, 0, 1)
		var past := to.length() - float(c.range)
		if past > 0.0 and past < 1.9 and h.forward().dot(to.normalized()) > 0.2:
			d.take_hit(float(c.dmg) * 0.2, h.global_position, 1.3, "" if d.heavy() else "down", 6.0)
			SliceFx.burst(self, d.global_position + Vector3(0, 0.9, 0), "dust", to.normalized(), 0.7)


## One enemy takes one blow or shot.
func _hurt(d: SliceDemon, c: Dictionary, share: float, from: Vector3, at: Vector3) -> void:
	var h := hero
	if d.state == "turn": # a boss between two stages
		return
	var crit: bool = randf() < 0.15 or c.get("sure", false)
	share *= gifts.share(d, c) * styles.share_of(d, c)
	if not c.get("gift", false):
		share *= SliceMoves.suits(h.weapon, d.kind)
	share /= SliceDifficulty.of("endure")
	var raw: float = c.dmg * share * randf_range(0.9, 1.1) * (1.9 if crit else 1.0)
	var before: float = d.hp
	d.take_hit(raw, from, c.power, c.get("effect", ""), c.get("poise", 5.0))
	h.bhakti = minf(h.max_bhakti, h.bhakti + 2.5 + c.get("bhakti", 0.0))
	if c.has("bleed") and not d.dead:
		grove.bleed(d, c.bleed)
	var away := (d.global_position - from) * Vector3(1, 0, 1)
	var heavy: bool = c.dmg >= 22.0
	spark(at, 1.5 if heavy or crit else 0.9)
	var fly: Vector3 = h.arsenal.way() if h.arsenal and not c.get("gift", false) and c.get("shape", "") != "shot" else Vector3.ZERO
	if fly != Vector3.ZERO: # they go on the way the weapon went
		SliceBits.of(self).throw("glow", 16 if heavy else 9, at, {"dir": (fly + away.normalized() * 0.5 + Vector3.UP * 0.15).normalized(), "spread": 24.0, "speed": [7.0, 17.0], "fall": 9.0, "drag": 3.5,
			"life": [0.14, 0.34], "size": [0.03, 0.065], "long": 2.2, "floor": SliceFx.ground_under(self, at), "colours": [Color(3.0, 2.3, 1.1), Color(2.4, 1.2, 0.25)]})
	SliceFx.burst(self, at, SliceOutlaws.struck(d), (away.normalized() + Vector3.UP * 0.5).normalized(), 1.4 if heavy else 1.0)
	damage_number(d.global_position + Vector3(0, d.tall() * 0.86, 0), maxf(before - d.hp, 1.0), crit)
	audio.play_at("hit%d" % (randi() % 3), d.global_position, 1.0 if crit or heavy else -2.0, 0.8 if heavy else 1.0)


## The flash where a blow lands.
func spark(at: Vector3, size := 1.0) -> void:
	SliceBits.of(self).star(at + (cam.global_position - at).normalized() * 0.35, 0.62 * size)
	SliceFx.burst(self, at, "sparks", Vector3.UP, 0.9 * size)


## Nobody attacks while the first word of a level is still to be heard, and a
## friend waits until the bout with him begins.
func hushed(d: SliceDemon) -> bool:
	if d.look.has("friend"):
		return missions.any(func(m): return m.id == d.group and m.waits())
	if missions.is_empty():
		return false
	var t: Dictionary = missions[0].d
	if t.get("type", "") != "talk" or not t.get("main", false) or missions[0].done:
		return false
	return Vector2(hero.position.x - t.area[0], hero.position.z - t.area[1]).length() < float(t.area[2]) + 9.0


## How many rakshasas are striking at him this moment.
func attackers() -> int:
	var n := 0
	for d in demons:
		if is_instance_valid(d) and not d.dead and d.melee() and d.state in ["windup", "strike"]:
			n += 1
	return n


## Whether another one already sways, open to a finisher. One at a time.
func anyone_dazed(but: SliceDemon) -> bool:
	for d in demons:
		if is_instance_valid(d) and d != but and not d.dead and d.state in ["stunned", "held"]:
			return true
	return false


## A step of a finisher. The last one kills.
func finish_blow(h: SliceHero, d: SliceDemon, last: bool) -> void:
	var at := d.global_position + Vector3(0, 1.25, 0)
	var push := (d.global_position - h.global_position) * Vector3(1, 0, 1)
	spark(at, 1.5 if last else 1.0)
	SliceFx.burst(self, at, SliceOutlaws.struck(d), (push.normalized() + Vector3.UP * 0.5).normalized(), 2.0 if last else 1.0)
	audio.play_at("hit%d" % (randi() % 3), d.global_position, 3.0, 0.7)
	hitstop(0.16 if last else 0.09)
	kick(0.35 if last else 0.15)
	if last:
		d.hp = 0.0
		d.die(push, "hurl")
		if d != boss:
			slow_motion(0.55, 0.3)
		if d != boss: # his end needs no number
			damage_number(at + Vector3(0, 0.8, 0), d.max_hp, true)
	else:
		d.facing = atan2(-push.x, -push.z)
		d.play_action("Hit_Chest", 1.0, 0.04)
		d.nudge(push.normalized() * 0.35)


## Killed without a cry: nobody else in the camp hears it.
func silent_kill(h: SliceHero, d: SliceDemon, how := "limp") -> void:
	d.hp = 0.0
	d.die(Vector3.ZERO, how)
	loose.body(d)
	h.bhakti = minf(h.max_bhakti, h.bhakti + 15.0)
	audio.play_at("hit1", d.global_position, -10.0, 1.5)
	kick(0.08)
	slow_motion(0.35, 0.4)
	# but whoever sees it happen comes running
	var saw := witnesses(d)
	for o in saw:
		o.aware = 0.85
		o.suspect(d.position)
	hud.toast("Silent takedown" if saw.is_empty() else "Another guard saw him fall")


## Guards who have noticed nothing yet and are looking at this one just now,
## with the same eyes they look for Angada with (the light fans on the ground).
func witnesses(d: SliceDemon) -> Array[SliceDemon]:
	var out: Array[SliceDemon] = []
	for o in demons:
		if not is_instance_valid(o) or o == d or o.dead or o.seized or not o.unaware():
			continue
		var k: Dictionary = SliceSenses.of(o)
		var to: Vector3 = d.position - o.position
		if to.length() < minf(k.far * weather.seen, 12.0) and absf(angle_difference(o.facing, atan2(to.x, to.z))) < deg_to_rad(k.arc * 0.5) and world.sees(o.eye(), d.position + Vector3(0, 1.0, 0)):
			out.append(o)
	return out


# ------------------------------------------------------------------ what they hear and know
## A sound at this place: [how far it carries, how much it alarms].
func noise(at: Vector3, how: Array) -> void:
	var carries: float = how[0] * weather.now.hear
	for d in demons:
		if is_instance_valid(d) and not d.dead and d.unaware():
			var far: float = d.position.distance_to(at)
			if far < carries:
				d.hear(at, how[1] * (1.0 - 0.6 * far / carries))
	# nothing is drawn round him: whoever hears it turns his head, and the mark over him fills


## The nearest guard who has noticed nothing.
func _callable(p: Vector3) -> SliceDemon:
	var best: SliceDemon = null
	var least: float = SliceSenses.CALL[0]
	for d in demons:
		if is_instance_valid(d) and not d.dead and not d.heavy() and d.state in ["guard", "return"] and d.position.distance_to(p) < least:
			least = d.position.distance_to(p)
			best = d
	return best


func someone_to_call() -> bool:
	return _callable(hero.position) != null


func call_one(at: Vector3) -> void:
	view.noise_ring(at, SliceSenses.CALL[0], SliceSenses.CALL[1])
	var d := _callable(at)
	if d:
		d.called = true
		d.hear(at, SliceSenses.CALL[1])


## Hiding places round the spot, nearest first, shared out among the searchers.
func places_to_search(who: SliceDemon, at: Vector3) -> Array:
	var near: Array = []
	for c in world.covers:
		var far := Vector2(c.x - at.x, c.y - at.z).length()
		if far < 10.0:
			near.append([far - c.z, Vector3(c.x, 0, c.y)])
	near.sort_custom(func(a, b): return a[0] < b[0])
	var others := demons.filter(func(d): return is_instance_valid(d) and d != who and not d.dead and d.state == "search" and d.group == who.group)
	var out: Array = [at] if others.is_empty() else []
	for i in mini(near.size(), 9):
		if i % 3 == others.size() % 3:
			out.append(near[i][1])
	for i in 3:
		var a := randf() * TAU
		out.append(at + Vector3(cos(a), 0, sin(a)) * randf_range(4.0, 8.0))
	return out


func _mission(g: String) -> SliceTask:
	for m in missions:
		if m.id == g:
			return m
	return null


## How many may strike at the same time.
func at_once(g: String) -> int:
	var m := _mission(g)
	return maxi(m.at_once() if m else 0, SliceRanks.at_once(self, g))


## Another one has drawn back only a moment ago: his turn comes after.
func just_began(who: SliceDemon) -> bool:
	return demons.any(func(d): return is_instance_valid(d) and d != who and not d.dead and d.melee() and d.state == "windup" and d.st_t < SliceRanks.apart())


## Where the whole camp is up they brace themselves: light blows do not stop
## a strike that is already on its way. Heavy ones do.
func braced(g: String) -> bool:
	var m := _mission(g)
	return m != null and m.roused()


## How much harder and quicker they strike where the whole camp is up.
func fury_of(g: String) -> float:
	var m := _mission(g)
	return m.fury() if m else 1.0


## How far a shout wakes the others of his camp.
func shout_of(g: String) -> float:
	var m := _mission(g)
	return m.shout() if m else 26.0 # the whole camp hears, wherever each guard has paced to


func drum_of(g: String) -> Vector3:
	return _mission(g).drum_spot()


func drum_whole(g: String) -> bool:
	var m := _mission(g)
	return m != null and m.drum_whole()


func beat_drum(g: String) -> void:
	audio.play_at("wardrum", drum_of(g), 4.0)
	view.noise_ring(drum_of(g), 18.0, 1.0)


func ring_alarm(g: String) -> void:
	_mission(g).ring()


func on_suspects(d: SliceDemon) -> void:
	audio.play_at("notice", d.position + Vector3(0, 1.5, 0), -2.0)


func on_roused(d: SliceDemon, _again: bool) -> void:
	audio.play_at("spotted", d.position + Vector3(0, 1.5, 0), 0.0)
	var m := _mission(d.group)
	if m:
		m.on_roused(d)


var _told := -100.0


func on_search(d: SliceDemon) -> void:
	if d.chased and elapsed - _told > 8.0:
		_told = elapsed
		hud.toast("They have lost sight of you. Keep away from where they saw you last")


func on_gave_up(d: SliceDemon) -> void:
	if not d.chased:
		return
	d.chased = false
	for o in demons:
		if is_instance_valid(o) and not o.dead and o.group == d.group and o.state in ["chase", "search"]:
			return
	_told = elapsed
	hud.toast("They give up the search")


# ------------------------------------------------------------------ what he shoots
var shots: Array = []
var laid: Array = [] ## spears lying about


## Whatever flies is made once and copied from then on: building one anew cost a
## slow picture at every single shot.
static var _flying := {}

static func _flier(what: String, build: Callable) -> Node3D:
	if not _flying.has(what) or not is_instance_valid(_flying[what]):
		_flying[what] = build.call()
	return (_flying[what] as Node3D).duplicate()


## The originals stand in no scene, so nobody else frees them. Left over when the game closed, they broke
## Windows' memory and the program ended with an error (0xc0000374), in every build until 27 December.
static func forget_fliers() -> void:
	for n in _flying.values():
		if is_instance_valid(n):
			n.free()
	_flying.clear()


## What Angada throws or shoots, with its trail.
static func _hero_flier(shot: String) -> Node3D:
	var node := Node3D.new()
	if shot == "spear":
		var s: Node3D = PolyArms.make("spear") if PolyGame.on else SliceArsenal.make_spear()
		s.rotation.x = -PI / 2 # its point looks down the node's -Z
		node.add_child(s)
	elif shot == "arrow":
		var a := SliceGoods.arrow()
		a.rotation.x = -PI / 2
		a.scale = Vector3.ONE * 1.35
		node.add_child(a)
	else:
		var m := MeshInstance3D.new()
		var q := SphereMesh.new()
		q.radius = 0.09 if shot == "stone" else 0.12
		q.height = q.radius * 1.8
		q.radial_segments = 8
		q.rings = 5
		m.mesh = q
		m.material_override = SliceArsenal._mat(Color(0.42, 0.38, 0.33), 0.9)
		node.add_child(m)
	var pm := ParticleProcessMaterial.new()
	pm.gravity = Vector3.ZERO
	pm.initial_velocity_max = 0.2
	pm.color_ramp = SliceFx.ramp([Color(1, 0.9, 0.7, 0.5), Color(1, 0.8, 0.5, 0)], [0, 1])
	var trail := SliceFx.particles(26, 0.22, 0.16, SliceFx.billboard_mat(SliceFx.soft_dot(), true), pm)
	trail.local_coords = false
	node.add_child(trail)
	return node


func hero_shot(from: Vector3, to: Vector3, c: Dictionary) -> void:
	var node := _flier(c.shot, _hero_flier.bind(c.shot))
	var speed: float = 25.0 + 8.0 * c.charge if c.shot == "spear" else 40.0 + 10.0 * c.charge if c.shot == "arrow" else (27.0 + 9.0 * c.charge) * c.get("far", 1.0)
	if c.shot == "arrow": # a streak behind it, or the eye would lose it
		var streak := SliceStreak.tail(1.6 + 1.5 * c.charge, 0.05 + 0.02 * c.charge, Color(1.5, 1.1, 0.5, 0.75))
		node.add_child(streak)
	elif c.shot != "spear" and not node.has_node("Tail"):
		var tail := SliceStreak.tail(1.1, 0.07, Color(1.0, 0.9, 0.7, 0.55))
		tail.name = "Tail"
		node.add_child(tail)
	add_child(node)
	node.global_position = from
	var drop := 9.0 if c.shot != "arrow" else 5.0
	var t := maxf(from.distance_to(to) / speed, 0.02)
	var vel := (to - from) / t + Vector3.UP * drop * t * 0.5
	shots.append({"node": node, "vel": vel, "drop": drop, "c": c, "life": 1.6, "from": from})
	audio.play_at("swing2", from, -4.0, 1.7 if c.shot != "spear" else 1.1)
	c.through = []


func _tick_shots(dt: float) -> void:
	for s in shots.duplicate():
		var n: Node3D = s.node
		var left := dt
		while left > 0.0 and is_instance_valid(n):
			var h := minf(left, 1.0 / 120.0)
			left -= h
			s.life -= h
			s.vel.y -= s.drop * h
			n.global_position += s.vel * h
			var p := n.global_position
			if s.c.shot in ["spear", "arrow"]:
				n.look_at(p + s.vel, Vector3.UP if absf(s.vel.normalized().y) < 0.98 else Vector3.RIGHT)
				p += s.vel.normalized() * 0.8
			var struck: SliceDemon = null
			for d in demons:
				if is_instance_valid(d) and not d.dead and d.visible and not d.state in ["dormant", "emerge", "blink"] and not d in s.c.through:
					var to: Vector3 = p - d.global_position
					if to.y > -0.15 and to.y < d.tall() + 0.1 and Vector2(to.x, to.z).length() < d.radius + 0.12:
						struck = d
						break
			if struck:
				if s.c.get("pierce", false) and s.c.charge > 0.8 and s.c.through.size() < 4:
					s.c.through.append(struck) # a full draw goes on to the next one
					var high: bool = s.c.has("perfect") and p.y > struck.global_position.y + struck.tall() * 0.78
					_hurt(struck, s.c, 1.5 if high else 1.0, p - s.vel * 0.1, p)
					continue
				_shot_lands(s, struck, p)
				break
			grove.shot(p)
			if traps.hit_by(p, 0.12, "sling" if s.c.shot in ["stone", "rock"] else s.c.shot) or s.life <= 0.0 or world.solid(p) or p.y < SliceWorld.WATER:
				SliceFx.burst(self, p, "dust", Vector3.UP, 0.35)
				audio.play_at("step", p, -4.0, 1.6)
				noise(p, SliceSenses.STONE)
				grove.shot_lands(p)
				if s.c.shot == "arrow" and p.y > SliceWorld.WATER:
					n.get_child(1).emitting = false
					n.get_child(2).queue_free()
					n.create_tween().tween_callback(n.queue_free).set_delay(7.0)
				elif s.c.shot == "spear":
					# it stands where it struck, until he fetches it
					n.get_child(1).emitting = false
					laid.append({"node": n, "t": 0.0})
				else:
					n.queue_free()
				shots.erase(s)
				break
	for l in laid.duplicate():
		l.t += dt
		var near: bool = l.node.global_position.distance_to(hero.global_position + Vector3(0, 0.6, 0)) < 1.7
		if near and l.t > 0.3 and hero.spears < bag.spears():
			hero._get_spear()
			audio.play_at("step", hero.global_position, -4.0, 1.8)
			l.t = 99.0
		if l.t > 9.0:
			l.node.queue_free()
			laid.erase(l)


func _shot_lands(s: Dictionary, d: SliceDemon, p: Vector3) -> void:
	shots.erase(s)
	var c: Dictionary = s.c
	var head: bool = p.y > d.global_position.y + d.tall() * 0.78
	if head and c.shot != "spear":
		c.dmg *= 1.5
		c.sure = c.charge > 0.8
	var from: Vector3 = d.global_position - s.vel * 0.1
	_hurt(d, c, 1.0, from, p)
	var small: bool = c.shot == "stone" or c.shot == "arrow" and c.charge < 0.5
	hitstop(0.05 if small else 0.1)
	kick(0.06 if small else 0.2)
	if c.shot == "spear" and not d.dead and d.kind != "brute":
		var n: Node3D = s.node
		n.get_child(1).emitting = false
		n.reparent(d)
		d.spear = n
	else:
		if c.shot == "spear" and not styles.has("d_vine"):
			lay_spear(d.global_position)
		s.node.queue_free()
	if c.shot == "spear":
		styles.dhanvin.speared(d)


## A spear left on the ground for him to pick up.
func lay_spear(at: Vector3) -> void:
	var n := _flier("laid", func() -> Node3D: return PolyArms.make("spear") if PolyGame.on else SliceArsenal.make_spear())
	add_child(n)
	at.y = world.floor_at(at + Vector3(0, 0.5, 0), 0.0, false).y
	n.global_position = at + Vector3(0, 0.06, 0)
	n.rotation = Vector3(PI / 2, randf() * TAU, 0)
	laid.append({"node": n, "t": 0.0})


## One of his people who died here. He lies as he fell, in his own clothes, dark with soot.
func _lay_down(who: String, at: Vector3) -> void:
	var c := PolyAngada.figure(who, "Death01")
	c.position = at
	c.rotation.y = randf() * TAU
	add_child(c)
	var ap := c.get_meta("anim") as AnimationPlayer
	ap.seek(ap.get_animation("Death01").length - 0.01, true)
	ap.pause()
	var soot := StandardMaterial3D.new()
	soot.albedo_color = Color(0.05, 0.04, 0.035, 0.5)
	soot.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	soot.roughness = 1.0
	for m in SliceActor._all(c, "MeshInstance3D"):
		m.material_overlay = soot
		m.layers = 16 # the stain lies on the ground, it does not paint him
	SliceFx.stain(self, at, 2.0)


# ------------------------------------------------------------------ young palms
## Slim young palms he can tear out and swing. They grow back after a while.
var palms: Array = []


func _plant_palms() -> void:
	var all: Array = plan.d.palms + plan.d.great
	for i in all.size():
		var at := ground(all[i])
		if not plan.dry() and at.y < SliceWorld.WATER + 0.4:
			continue
		var great: bool = i >= plan.d.palms.size()
		var n := young_palm(GREAT if great else YOUNG, true)
		add_child(n)
		n.position = at
		n.rotation.y = i * 1.7
		palms.append({"node": n, "at": at, "gone": -1.0, "yaw": n.rotation.y, "great": great})


const YOUNG := 3.5 ## metres
const GREAT := 5.6 ## only the power of the uprooted tree moves one of these


## A palm of his own height and a half, standing with its foot at the origin.
## rooted: its leaves fold aside like those of any tree when they hide a fight; in his arms they never do.
func young_palm(high := YOUNG, rooted := false) -> Node3D:
	const KIND := "k_arecanut1"
	_mm_load(KIND)
	var e: Dictionary = _mm[KIND][0]
	var sc: float = high / e.h
	var wood := _wood(KIND)
	var foot: Vector3 = (e.off as Transform3D) * Vector3(wood[0][0], 0, wood[0][2])
	var root := Node3D.new()
	for part in e.parts:
		var m := MeshInstance3D.new()
		m.mesh = _see_through(part[0], KIND) if rooted else _palm_mesh(part[0], KIND)
		m.transform = Transform3D(Basis().scaled(Vector3.ONE * sc), Vector3(-foot.x, 0, -foot.z) * sc) * (part[1] as Transform3D)
		root.add_child(m)
	return root


var _palm_meshes := {}


## The same leaves as the other trees, but they never fold aside: he holds them.
func _palm_mesh(mesh: Mesh, kind: String) -> Mesh:
	if not _palm_meshes.has(mesh):
		var out := _see_through(mesh, kind).duplicate() as ArrayMesh
		for i in out.get_surface_count():
			var m := out.surface_get_material(i)
			if m is ShaderMaterial:
				m = m.duplicate()
				m.set_shader_parameter("folds", 0.0)
				out.surface_set_material(i, m)
		_palm_meshes[mesh] = out
	return _palm_meshes[mesh]


func palm_near(p: Vector3) -> Dictionary:
	for q in palms:
		if q.gone < 0.0 and (q.at as Vector3).distance_to(p) < (2.0 if q.great else 1.7):
			return q
	return {}


func shake_palm(q: Dictionary, k: float) -> void:
	var n: Node3D = q.node
	n.rotation = Vector3(sin(k * 24.0) * 0.07 * k, q.yaw, cos(k * 19.0) * 0.06 * k)
	n.position = q.at + Vector3(0, 0.35 * k * k, 0)


func pull_palm(q: Dictionary) -> Node3D:
	q.gone = 0.0
	q.node.visible = false
	SliceFx.burst(self, q.at, "dust", Vector3.UP, 2.2 if q.great else 1.2)
	var held := young_palm(GREAT if q.great else YOUNG)
	var clod := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.36 if q.great else 0.2
	s.height = s.radius * 1.7
	s.radial_segments = 9
	s.rings = 5
	clod.mesh = s
	clod.material_override = SliceArsenal._mat(Color(0.13, 0.08, 0.05), 1.0)
	held.add_child(clod)
	return held


func _tick_palms(dt: float) -> void:
	for q in palms:
		if q.gone >= 0.0:
			q.gone += dt
			if q.gone > (90.0 if q.great else 45.0) and hero.position.distance_to(q.at) > 6.0:
				q.gone = -1.0
				q.node.visible = true
				q.node.rotation = Vector3(0, q.yaw, 0)
				q.node.position = q.at


## Leaves shaken loose.
func rustle(at: Vector3, power := 1.0) -> void:
	SliceFx.burst(self, at, "leaves", Vector3.DOWN, power)


# ------------------------------------------------------------------ time and camera
var tip := "" ## what the hero can do here, shown at the foot of the screen
var perch_hints := 8 ## and how he gets about in the trees
var hang_hints := 6 ## how often the tail key is still explained
var _clock := 0.0 ## seconds as the player feels them, slow motion or not
var _slow_until := 0.0
var _slow := 1.0
var _pace_was := 1.0 ## the pace dt was measured at: a blow may change it in the middle of a frame
var _close_until := 0.0


func hitstop(dur: float) -> void:
	_hitstop_until = maxf(_hitstop_until, _clock + dur)
	_set_pace()


func slow_motion(dur: float, scale_v: float) -> void:
	_slow_until = _clock + dur
	_slow = scale_v
	_set_pace()


func close_up(dur: float) -> void:
	_close_until = _clock + dur


func _set_pace() -> void:
	Engine.time_scale = SliceWheel.SLOW if wheel_open else (0.03 if _clock < _hitstop_until else (_slow if _clock < _slow_until else 1.0))


var _num_at := -9.0
var _num := 0


## Blow after blow each number takes its own place, to the left and right by turns:
## one printed over the other nobody can read.
func damage_number(pos: Vector3, amount: float, crit: bool) -> void:
	_num = (_num + 1) % 5 if _clock - _num_at < 0.9 else 0
	_num_at = _clock
	var aside: Vector3 = cam.global_basis.x * [0.0, 0.5, -0.5, 0.9, -0.9][_num]
	var l := Label3D.new()
	l.text = str(int(round(amount)))
	l.font = load("res://slice/assets/fonts/Eczar.ttf")
	l.font_size = 52
	l.outline_size = 12
	l.modulate = Color(1.0, 0.82, 0.3) if crit else Color(0.95, 0.92, 0.88)
	l.outline_modulate = Color(0.08, 0.0, 0.0)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.pixel_size = 0.0052 * clampf(cam.global_position.distance_to(pos) / CAM_DIST, 0.7, 1.5) # as large on the screen near and far
	l.position = pos + aside * 0.6
	add_child(l)
	l.scale = Vector3.ONE * (1.6 if crit else 1.2)
	var tw := create_tween()
	tw.tween_property(l, "position", pos + aside + Vector3(0, 0.45, 0), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(l, "scale", Vector3.ONE, 0.14).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.18).set_delay(0.32)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.18).set_delay(0.32) # or a black shadow of it stays behind
	tw.tween_callback(l.queue_free)


## Somebody is at him: the leaves open wider, so that both are seen.
func _in_a_fight() -> bool:
	for d in demons: # one of them may just have left the world
		if is_instance_valid(d) and not d.dead and not d.state in ["dormant", "guard", "search", "stunned"] and d.position.distance_squared_to(hero.position) < 36.0:
			return true
	return false


## Dust that rolls away over the ground on all sides, with clods hopping ahead of
## it. The plants close by are pressed outward for a moment.
func _dust_skirt(pos: Vector3, power: float) -> void:
	var b := SliceBits.of(self)
	var wide := sqrt(maxf(power, 0.4))
	var earth: Array = SliceFx.earth_at(self, pos)
	b.throw("puff", int(34 + 22 * wide), pos + Vector3(0, 0.1, 0), {"dir": Vector3.UP, "spread": 30.0, "speed": [0.1, 0.6], "ring": 0.35 * wide, "out": [2.2 * wide, 8.2 * wide], "drag": 4.2, "fall": -0.25,
		"life": [0.4, 0.95], "size": [0.22 * wide, 0.48 * wide], "spin": 0.5, "colours": SliceTread.dust(earth)})
	b.throw("shard", int(8 + 5 * wide), pos + Vector3(0, 0.06, 0), {"dir": Vector3.UP, "spread": 35.0, "speed": [1.2, 2.6 * wide], "ring": 0.4 * wide, "out": [2.2 * wide, 4.6 * wide], "drag": 0.6, "fall": 13.0,
		"life": [0.4, 0.8], "size": [0.04, 0.11 * wide], "spin": 2.5, "floor": pos.y + 0.02, "colours": [earth[0].darkened(0.35), earth[1].darkened(0.45)]})


func ground_impact(pos: Vector3, power: float) -> void:
	SliceFx.burst(self, pos + Vector3(0, 0.1, 0), "dust", Vector3.UP, power)
	SliceFx.burst(self, pos + Vector3(0, 0.1, 0), "stones", Vector3.UP, minf(power, 2.0) * 0.8)
	_dust_skirt(pos, power)
	audio.play_at("slam", pos, -2.0 + power * 2.0, 1.0 / sqrt(power))
	loose.blast(pos, 1.2 + 1.3 * power, 14.0 * power)
	kick(0.2 * power)


func wave_out(pos: Vector3) -> void:
	audio.play("conch", -2.0, 0.0)
	SliceFx.burst(self, pos + Vector3(0, 0.6, 0), "gold", Vector3.UP, 1.5)
	SliceGround.spread(self, pos, 7.5, Color(1.5, 1.0, 0.38), 0.5, 0.6, 0.12, true)
	SliceWonder.light(self, pos + Vector3(0, 2, 0), Color(1.0, 0.75, 0.4), 8.0, 14.0, 0.8, 0.04)
	var s := SliceFlow.new()
	for i in 7: # and it rises round him
		s.coil(1.7, 0.1, 0.9, 2.4, 0.7, TAU * i / 7.0, 0.06, 0.04 * i)
	s.lay(self, pos, SliceWonder.SUN, 0.9, {"tail": 0.55, "dark": 0.55})
	if devotion.has("rally"):
		allies.rally()
	var any := false
	for d in demons:
		if not is_instance_valid(d) or d.dead or d.state in ["dormant", "emerge"]:
			continue
		var dist: float = d.global_position.distance_to(pos)
		if dist < 7.5 + d.radius:
			var amount := 45.0 * randf_range(0.9, 1.1)
			d.take_hit(amount, pos, 4.0, "down", 20.0)
			damage_number(d.global_position + Vector3(0, 2.0, 0), amount, true)
			any = true
	if any:
		hitstop(0.09)
	kick(0.3)


func on_demon_died(d: SliceDemon, push: Vector3) -> void:
	hero.kills += 1
	hero.bhakti = minf(hero.max_bhakti, hero.bhakti + 8.0)
	var big := 2.4 if d.kind == "brute" else 1.5 if d.heavy() else 1.0
	brush.press(d.global_position + push.normalized() * Vector3(0.5, 0, 0.5), 0.55 * big, 1.0, 3.0) # where he falls the plants lie flat
	if not d.quiet and d.visible: # one who is spared or slips away does not bleed
		SliceFx.burst(self, d.global_position + Vector3(0, 1.0 * big, 0), SliceOutlaws.struck(d), (push.normalized() + Vector3.UP).normalized(), 1.4 * big)
	if d.visible:
		audio.play_at("death", d.global_position, -14.0 if d.quiet else 0.0, 0.7 if d.kind == "brute" else randf_range(0.9, 1.2))
	grove.spoils(d)
	if d.kind != "brute" and randf() < 0.35:
		_drop_orb(d.global_position)


## The body burns away to ash where it fell.
func turn_to_ash(d: SliceDemon) -> void:
	if not d.visible or d.outlaw:
		return
	var big := 2.2 if d.kind == "brute" else 1.3 if d.heavy() else 0.8
	var at := d.global_position + Vector3(0, 0.3 * big, 0)
	SliceFx.burst(self, at, "ash", Vector3.UP, big)
	SliceFx.burst(self, at, "embers", Vector3.UP, big * 0.6)
	SliceFx.stain(self, d.global_position, 2.4 * big, true)


static var _life_mesh: ArrayMesh


## What gives him strength back is one of the flames that count his life: a cut
## drop of fire, broad below and drawn out to a point.
static func life_flame() -> MeshInstance3D:
	if _life_mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_smooth_group(-1)
		var rows := [[-0.13, 0.0], [-0.09, 0.075], [-0.01, 0.105], [0.09, 0.07], [0.17, 0.03], [0.24, 0.0]]
		for j in rows.size() - 1:
			var up: float = (rows[j][0] + 0.13) / 0.37
			st.set_color(Color(1.0, 0.80, 0.36).lerp(Color(0.95, 0.26, 0.05), up))
			for i in 6:
				var p := func(row: Array, k: int) -> Vector3:
					var a := TAU * k / 6.0 + float(row[0]) * 2.2
					return Vector3(cos(a) * row[1], row[0], sin(a) * row[1])
				var a0: Vector3 = p.call(rows[j], i)
				var a1: Vector3 = p.call(rows[j], i + 1)
				var b0: Vector3 = p.call(rows[j + 1], i)
				var b1: Vector3 = p.call(rows[j + 1], i + 1)
				if rows[j][1] > 0.0:
					for v in [a0, a1, b1]:
						st.add_vertex(v)
				if rows[j + 1][1] > 0.0:
					for v in [a0, b1, b0]:
						st.add_vertex(v)
		st.generate_normals()
		_life_mesh = st.commit()
	var o := MeshInstance3D.new()
	o.mesh = _life_mesh
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.35
	m.emission_enabled = true
	m.emission = Color(1.0, 0.36, 0.08)
	m.emission_energy_multiplier = 0.55
	o.material_override = m
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return o


func _drop_orb(p: Vector3) -> void:
	var o := life_flame()
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.55, 0.22)
	l.light_energy = 0.7
	l.omni_range = 1.8
	o.add_child(l)
	add_child(o)
	o.global_position = p + Vector3(randf_range(-0.6, 0.6), 0.5, randf_range(-0.6, 0.6))
	o.set_meta("y", world.floor_at(o.global_position + Vector3(0, 0.3, 0), 0.3, false).y)
	orbs.append(o)


func _tick_orbs(_dt: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for o in orbs.duplicate():
		if not is_instance_valid(o):
			orbs.erase(o)
			continue
		o.visible = not is_instance_valid(last_blow) and not in_scene() # they wait until the film of the last blow is over, or the scene
		if in_scene():
			continue
		o.rotation.y = t * 1.6 + o.position.x
		var to: Vector3 = hero.global_position + Vector3(0, 0.9, 0) - o.global_position
		if not hero.dead and hero.hp < hero.max_hp and to.length() < 3.4: # it comes to him by itself
			o.global_position += to.normalized() * minf(_dt * lerpf(9.0, 3.0, to.length() / 3.4), to.length())
			o.set_meta("y", o.position.y - 0.5)
		else:
			o.position.y = o.get_meta("y") + 0.5 + sin(t * 3.0 + o.position.x) * 0.1
		if not hero.dead and o.global_position.distance_to(hero.global_position + Vector3(0, 0.5, 0)) < 1.3 and hero.hp < hero.max_hp:
			hero.hp = minf(hero.max_hp, hero.hp + 18.0)
			audio.play("bell", -16.0)
			SliceFx.burst(self, o.global_position, "embers", Vector3.UP, 0.3)
			orbs.erase(o)
			o.queue_free()


func spawn_bolt(from: Vector3, to: Vector3, dmg: float) -> void:
	var b := SliceHexBolt.new()
	b.lv = self
	add_child(b)
	b.global_position = from
	bolts.append({"node": b, "dir": (to - from).normalized(), "life": 3.0, "dmg": dmg, "speed": 9.0, "drop": 0.0, "fx": "violet"})



## A rock hurled in an arc at someone up a tree.
static func _stone_flier() -> Node3D:
	var b := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.17
	s.height = 0.28
	s.radial_segments = 7
	s.rings = 4
	b.mesh = s
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.3, 0.27, 0.24)
	m.roughness = 0.95
	b.material_override = m
	return b


func throw_stone(from: Vector3, to: Vector3, dmg: float) -> void:
	var b := _flier("their_stone", _stone_flier)
	add_child(b)
	b.global_position = from
	const SPEED := 15.0
	const DROP := 0.5
	var t := from.distance_to(to) / SPEED
	var dir := (to - from).normalized()
	dir.y += DROP * t * 0.5
	bolts.append({"node": b, "dir": dir, "life": 3.0, "dmg": dmg, "speed": SPEED, "drop": DROP, "fx": "dust"})


static func _arrow_flier() -> Node3D:
	var b := Node3D.new()
	var m := SliceRakshasa.weapon("arrow")
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.rotation.x = PI / 2 # its point along +Z
	b.add_child(m)
	# a pale streak behind it, so that the eye can follow
	var t := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.022
	c.bottom_radius = 0.0
	c.height = 1.5
	c.radial_segments = 5
	t.mesh = c
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = Color(1.0, 0.7, 0.35, 0.45)
	t.material_override = mat
	t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t.rotation.x = PI / 2
	t.position.z = -0.75
	b.add_child(t)
	return b


## An archer's arrow: fast and nearly straight.
func loose_arrow(from: Vector3, to: Vector3, dmg: float) -> void:
	var b := _flier("their_arrow", _arrow_flier)
	add_child(b)
	b.global_position = from
	const SPEED := 24.0
	const DROP := 0.12
	var dir := (to - from).normalized()
	dir.y += DROP * from.distance_to(to) / SPEED * 0.5
	b.look_at(from + dir, Vector3.UP, true)
	bolts.append({"node": b, "dir": dir, "life": 3.0, "dmg": dmg, "speed": SPEED, "drop": DROP, "fx": "dust", "arrow": true})


func _tick_bolts(dt: float) -> void:
	for bd in bolts.duplicate():
		var b: Node3D = bd.node
		bd.life -= dt
		bd.dir.y -= bd.drop * dt
		b.global_position += bd.dir * bd.speed * dt
		hero.parry.warns(bd)
		if devotion.catches(b.global_position):
			b.queue_free()
			bolts.erase(bd)
			continue
		var hit := false
		if bd.has("back"): # struck back by a parry: it is Angada's now
			for d in demons:
				if is_instance_valid(d) and not d.dead and d.visible and not d.look.has("friend") and b.global_position.distance_to(d.global_position + Vector3(0, d.tall() * 0.55, 0)) < 0.7 + d.radius:
					spark(b.global_position, 1.0)
					d.take_hit(bd.dmg * 3.0 / SliceDifficulty.of("endure"), hero.global_position, 1.6, "down", 8.0)
					hit = true
					break
		elif not hero.dead and b.global_position.distance_to(hero.global_position + Vector3(0, 1.0, 0)) < SliceParry.REACH and hero.parry.returns(bd):
			continue
		elif not hero.dead and b.global_position.distance_to(hero.global_position + Vector3(0, 1.0, 0)) < 0.8:
			var up: bool = hero.in_crown()
			hit = hero.take_hit(bd.dmg, b.global_position, bd.fx == "violet")
			if hit and up and bd.get("arrow", false) and hero.has_method("thrown_off"):
				hero.call("thrown_off", b.global_position)
			if hit or hero.invuln > 0.0:
				hit = true
		var gp := b.global_position
		hit = hit or not bd.has("back") and allies.stops(gp, bd.dmg)
		var stops: bool = bd.life < 2.9 and world.solid(gp)
		if not hit and stops and bd.fx == "dust": # it stays where it went in, and quivers
			_stick(b, bd.dir)
			SliceFx.burst(self, gp, "dust", -bd.dir, 0.35)
			audio.play_at("step", gp, -6.0, 1.8)
			bolts.erase(bd)
			continue
		if hit or bd.life <= 0.0 or stops:
			if b is SliceHexBolt:
				SliceHexBolt.breaks(self, gp, b.tint)
			else:
				SliceFx.burst(self, gp, bd.fx, Vector3.UP, 0.6)
			b.queue_free()
			bolts.erase(bd)


var _stuck: Array = []


func _stick(b: Node3D, dir: Vector3) -> void:
	b.global_position -= dir * 0.12
	var axis := dir.cross(Vector3.UP).normalized() if absf(dir.y) < 0.95 else Vector3.RIGHT
	var was := b.global_basis
	var tw := b.create_tween()
	tw.tween_method(func(k: float) -> void: b.global_basis = Basis(axis, sin(k * 60.0) * 0.09 * (1.0 - k) * (1.0 - k)) * was, 0.0, 1.0, 0.7)
	tw.tween_interval(9.0)
	tw.tween_property(b, "scale", Vector3.ONE * 0.01, 0.5)
	tw.tween_callback(b.queue_free)
	_stuck.append(b)
	if _stuck.size() > 24:
		var old: Variant = _stuck.pop_front()
		if is_instance_valid(old):
			old.queue_free()


## A blow that finds no foe but a wall, a rock or a trunk: sparks or chips, and it is felt.
func _strike_wall(h: SliceHero, c: Dictionary) -> void:
	if not c.shape in ["arc", "line", "slam"] or c.range > 5.0:
		return
	var ahead := h.forward()
	for r in [0.7, 1.1, 1.5, 1.9]:
		if r > c.range:
			break
		var at: Vector3 = h.position + Vector3(0, 1.0, 0) + ahead * r
		if not world.solid(at):
			continue
		var wood: bool = world.collide(at - Vector3(0, 0.6, 0), 0.4).get("limb") != null
		var bits := SliceBits.of(self)
		if wood:
			SliceFx.burst(self, at, "chips", -ahead + Vector3.UP * 0.4, 0.7)
		else:
			bits.throw("glow", 16, at, {"dir": -ahead + Vector3.UP * 0.6, "spread": 50.0, "speed": [2.5, 7.0], "fall": 11.0, "drag": 1.0, "life": [0.2, 0.5], "size": [0.02, 0.045], "long": 1.6, "colours": [Color(3.0, 2.0, 0.8), Color(3.0, 2.8, 2.0)]})
			bits.throw("shard", 7, at, {"dir": -ahead + Vector3.UP * 0.5, "spread": 45.0, "speed": [1.5, 4.0], "fall": 12.0, "life": [0.5, 0.9], "size": [0.03, 0.07], "floor": h.position.y, "colours": [Color(0.55, 0.5, 0.44), Color(0.4, 0.36, 0.32)]})
		audio.play_at("hit%d" % (randi() % 3), at, -5.0, 0.6 if wood else 1.7)
		hitstop(0.04)
		kick(0.1)
		return


## How far somebody gives way when another runs into him: 1 a scout, a third a
## brute, 0 a boss. Nobody pushes a boss over the field by walking.
func _yields(a: SliceActor) -> float:
	if a is SliceDemon and (a as SliceDemon).group == "boss":
		return 0.0
	return clampf(pow(0.5 / maxf(a.radius, 0.1), 2.0), 0.3, 1.0)


## Can he climb the bare rock here? -1: it breaks off in his hand, 1: he can even in a camera area, 0: as always.
func rock_holds(p: Vector3) -> int:
	var best := -1 if SliceMountain.crumbles(self, p) or pieces and pieces.smooth(p) else 0
	for x in extras:
		var says := x.rock_holds(p)
		if says > 0:
			return 1
		best = mini(best, says)
	return best


func _separate() -> void:
	var all: Array = [hero]
	all.append_array(allies.bodies())
	for d in demons:
		if is_instance_valid(d) and not d.dead and d.state != "dormant" and d.visible:
			all.append(d)
	for i in all.size():
		for j in range(i + 1, all.size()):
			var a: SliceActor = all[i]
			var b: SliceActor = all[j]
			var dv := b.position - a.position
			var reach := 1.5
			var above := a == hero and dv.y < -0.6
			if a == hero and hero.mover.state == "air" and b is SliceDemon and dv.y < 0.0 and b.tall() < 4.0:
				reach = b.tall() # nobody is stood upon: he slides off beside him
			if absf(dv.y) > reach:
				continue
			dv.y = 0
			var min_d := a.radius + b.radius
			var dist := dv.length()
			if dist < 0.001: # exactly in one place: any side will do
				dv = hero.forward() * 0.001 if a == hero else Vector3(0.001, 0, 0)
				dist = 0.001
			if dist < min_d and dist > 0.0001:
				var push := dv / dist * (min_d - dist)
				if above: # he slides, he is not thrown
					push = push.limit_length(0.14)
				if a == hero and b is SliceAlly:
					b.nudge(push) # companions make room and never hold him up
				elif a == hero:
					var gives := 0.85 * _yields(b)
					if above:
						hero.mover.slip(-push)
						continue
					hero.mover.shove(push * -(1.0 - gives))
					# with a wall at his back he cannot give way: then the other must
					var left := min_d - Vector2(b.position.x - hero.mover.pos.x, b.position.z - hero.mover.pos.z).length()
					if left > 0.0 and hero.mover.state == "ground":
						b.nudge(push.normalized() * left)
				else:
					var ka := _yields(a)
					var kb := _yields(b)
					var sum := maxf(ka + kb, 0.001)
					a.nudge(push * -ka / sum)
					b.nudge(push * kb / sum)
	for stone in loose.in_the_way(): # nobody stands with his legs in a block
		for a: SliceActor in all:
			var dv: Vector3 = a.position - stone[0]
			if dv.y > stone[2] - 0.25 or dv.y < -1.5:
				continue
			dv.y = 0.0
			var near: float = stone[1] + (0.22 if a == hero else 0.35)
			var dist := dv.length()
			if dist < near and dist > 0.0001:
				var push := (dv / dist * (near - dist)).limit_length(0.12)
				if a != hero:
					a.nudge(push)
				elif hero.mover.state == "ground":
					hero.mover.shove(push)
	var stands := story.standing() + events.standing()
	for x in extras:
		if x.has_method("standing"):
			stands += x.standing()
	for p in stands: # those who stand about keep their place; the others go round them
		for a: SliceActor in all:
			var dv: Vector3 = a.position - p.position
			var near := a.radius + (0.75 if PolyGame.on else 0.32) # broad shoulders and wide skirts
			if absf(dv.y) > 1.5:
				continue
			dv.y = 0.0
			var dist := dv.length()
			if dist < near and dist > 0.0001:
				var push := dv / dist * (near - dist)
				if a == hero:
					hero.mover.shove(push)
				else:
					a.nudge(push)


## A bough torn off by the flood, still in leaf.
func torn_bough() -> Mesh:
	_mm_load("k_ixora")
	return _see_through(_mm["k_ixora"][0].parts[0][0], "k_ixora")
