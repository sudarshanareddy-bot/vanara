class_name SliceScene
extends Node3D
## A great moment, played on the spot by the people themselves: the arrow of
## Brahma, the gift of Rama, the lamps on the river. Any key goes to the next
## picture. In a level's file ("epilogue", or a step of type "scene"):
##   at, turn, up the middle [x, z], which way its own +z points (degrees), metres of floor over the ground (a hall)
##   clears       how far from the middle the bears of extras/bears.gd are not seen while it plays (5 m)
##   floor        true: the middle lies on what stands there (a bridge), not on the ground
##   at, turn     the middle [x, z] and which way its own +z points (degrees)
##   cast         id -> {look, at [x, z] or [x, up, z], face [x, z] or an id, tint, clip,
##                 twin: true (Angada's double of gold), rides: id of a chariot, bow: true, size, who: whose body he has, if not that of his own id}
##                looks: those of vanara.gd; "chariot:indra"; "prop:drum"; "thing:garland" (slice/theatre/things.gd); "arrow", "lamp", "armlet"; "mountain" (theatre/herb_mountain.gd: 9 m at size 1, its torn foot 2.3 m under it, that is where a hand holds it); "angada" is he himself
##   shots        one after another: {secs, from, to, at, till, fov, says [who, words], do {id: ...}, fx [...], sky, slow, dark, cut}
##                places: [x, up, z] from the middle, or [id, x, up, z] in somebody's own directions
##                from, to: where the camera stands and moves; at, till: what it looks at
##   do           id -> {kneel (0 or 1), on [id, "L", 0..1] (worn on that arm), clip, rate (how fast it plays), act, pose [clip, from sec, to sec], from, go [x, up, z], over secs, ease, face, eyes, sink, bend, hands {"L": place},
##                 show, draw 0..1 (the arrow on the string), size}
##                 grow (to this size), fallen (1 on his back, 0 he rises; the cast says it first, and with "bed" how high he lies)
##                 steps: he walks there, his feet keep pace with the ground; soft [secs, secs] to gather speed and to stop (0: he comes in walking); then: the clip he stands in afterwards
##                 mood: 0..1, his brows, for a face that can move (slice/anim/face.gd); in the shot, "speaker": whose mouth says it
##                 blend: secs into the clip (a cut: 0)
##   asks         [button, words], in a shot: it waits until he presses that button ("Sit down")
##                [button, words, other button, words]: two to choose from; the first goes on, the second plays the shot's "stays" ({id: as in "do"}) and asks again
##   even         height of one even floor for all (a dam, a bridge), or "land": that of the land in the middle (under a roof); without it everybody stands on the land under him
##   back         [x, z], for the whole scene: where he stands when it is over (it was played somewhere else)
##                 shut: his eyes are closed (until false)      falls: true, thing:empty_armour comes apart      in the cast, gilded: true: all gold, with the tenth face; of_light: true: warm light; mask: 0..9, one of the guard's faces, -1 all ten
##                 lines: 9, every: secs   thing:nine_lines wakes      tip: degrees, how a thing lies that nobody holds
##                 blend: secs into the clip (a cut: 0)      gaze: how fast his look may wander to new "eyes", radians a second (1.5 calm; else at once)
##                 reach: secs his hands take to get to new "hands" places (else at once)      drops: secs, his bow slides out of his hand and falls ("drop": how far, 2 m)
##   cues         [[seconds, id, {as in "do"}], [seconds, "says", who, words], [seconds, "doors", 0..1, secs for the whole way]]: later in the same picture
##   set          a room of its own for the whole scene, not the land: "kings_hall" or "kings_hall:night" (slice/theatre/kings_hall.gd), or "ashoka_grove:<hour>", Sita's garden (slice/theatre/ashoka_grove.gd), or "cellar" (slice/theatre/cellar.gd), or "ravanas_hall:<hour>" (slice/theatre/ravanas_hall.gd), or "open_shore" (slice/theatre/open_shore.gd)
##                a hand's place may also be on somebody's bone: ["vali", "DEF-forearm.L", x, up, z], or {at, skin, along, grab, pole} (limbs.gd), in his own directions
##                hands also by name: "bless:<id>" (his right hand on that one's head), "shoulder:<id>", "hug:<id>" (arms round the shoulders), "hug_low:<id>" (round the waist), "arm:<id>" (a hand on his arm), "shoulders:<id>" (both), "fasten:<id>" and "fasten_r:<id>" (an armlet, on his left or right arm), "neck:<id>" (both, a garland), "hand:<id>" (his right hand takes that one's left)
##                in_hands: [id, "both" | "L" | "R", x, up, z, turn, tip]   a prop is held in his hands and goes where they go; null: he lets go where it is
##                worn: [id, bone, x, up, z, turn, tip]   a thing that sits on somebody (a garland, an arrow); null: no more
##                fist: [id, "R"]   a small thing his fingers are closed round, as round a weapon
##                in the cast, holds: "mace" (any weapon of slice/poly/poly_arms.gd in the right hand; "armed": false puts it away), unarmed: true (his bow is not in his hand yet)
##                in_arms: id    he is carried across that one's two arms (clips Bear, Bear_Walk)      armed: true or false, he has his bow in the hand or puts it away
##                a clip with a way in (slice/anim/shared.gd) goes on by itself: Kneel_Down > Kneel
##   ask          [[words, picture], ...]  the player chooses what Angada says; the film goes on at the picture with that "name". Its last one may say "back": the
##                name of the picture that asks, and he may choose again. A picture with "ends": true is the last that is played.
##   waits        the player's own part; no other key goes on from there:
##                {"hold": words, "breaks": 0..1, "fx": [...], "cues": [[secs after it broke, id, {...}]], "after": secs}  a button to hold that never fills: at `breaks` it is torn away
##                {"walk": id, "way": [[x, z], ...], "pace": m/s, "clip": while he goes, "stands": while he does not, "says": words}  he goes only while the player walks, and there the picture ends
##                double: true   in the cast, for look "hanuman" while he is the player: a figure of its own plays him (all clips of slice/anim/shared.gd)
##   id, then     a picture's name, and the name of the one that follows it instead of the next in the list
##   ask          also as [who, [[words, name of the picture that follows], ...]]: the player chooses; the picture stays until he has. What he has chosen is not offered again;
##                a name that begins with "!" is offered only after at least one of the others
##   heads        [ids] whose heads must be whole in the picture, instead of the one who speaks and the one it looks at
##   fx           [seconds, kind, place, strength]: kinds of fx.gd, and extra:<id>:<word> (an extra of the level does something, its cue()), shaft and lamp (with a colour), hills (fires answer from so many hills, within so many seconds), flash, quake, clash, sound:<name>, petals, lamps, splash, rings (on water)
##   black        true: the whole picture is black, there are only the voices      set (in a shot): from here on it is played in that room; everybody in the picture needs a new "from"
##   ask, least   a picture that asks for one button ("s_attack"): only that one is on the screen, and only that one goes on, not before `least` seconds
##                hurt: true   Laghu limps from now on (SliceManners.hurt)

signal over

var lv: SliceLevel
var d := {}
var on := false
var figs := {}
var _i := -1
var _t := 0.0
var _mid := Vector3.ZERO
var _turn := Basis()
var _now := {} ## id -> what he is about in this shot
var _hidden: Array = []
var _reach := {} ## id + side -> where a hand is on its way ("reach")
var _still: Array = [] ## rakshasas who wait until it is over
var _made: Array[Node] = []
var _veil: ColorRect
var stays_dark := false ## a death closes the level: no way back to the meadow, the last words come out of the dark
var _bars: Array[ColorRect] = []
var _layer: CanvasLayer
var _ending := -1.0
var _spot := Vector3.ZERO
var _petals: CPUParticles3D
var _rain: SliceRainCloud
var _cam: Array = []
var _far := 0.0
var _bolt: SliceWonderStay
var _alone := OS.get_cmdline_user_args().has("watch") ## a test looks on: no one is there to press a button
var _even := false ## "even" was given: heights count from there, not from the land under each foot
var _gone := {} ## what he has chosen already (the form [who, choices])
var room: Node3D ## the set, if it is not played on the land
var heed: SliceHeed ## who looks at whom where the scene does not say it
var _cut := true ## this picture is seen from somewhere else than the one before
var _first := true ## its first moment: after a cut everybody is already at what he does
var _his_eyes: SliceLookMod ## Angada himself, while he plays: he looks at people like everybody else


func play(level: SliceLevel, what: Dictionary) -> void:
	lv = level
	d = what
	on = true
	lv.played = self
	lv.call_off()
	_mid = lv.ground([d.at[0], d.at[1]]) + Vector3(0, d.get("up", 0.0), 0)
	if d.get("even") != null: # one even floor for all, whatever the land does under it
		_mid.y = lv.world.height(_mid.x, _mid.z) if d.even is String else float(d.even) # "land": as high as the land in the middle, under roofs too
		_even = true
	elif d.get("floor", false): # on a bridge, not on the ground under it
		_mid.y = lv.world.floor_at(_mid + Vector3(0, 9, 0), 0.0, false).y
	_turn = Basis(Vector3.UP, deg_to_rad(float(d.get("turn", 0.0))))
	var h := lv.hero
	_spot = h.position
	h.mounted = true
	h.input_enabled = false
	h.crouching = false
	h._end_attack()
	h.stop_action()
	h._hands_free(true)
	for w in h.arsenal.models.values() if h.arsenal else []: # nothing on his back either
		_hide(w)
	if h.shadow:
		h.shadow.visible = false
	if d.cast.has(lv.hero.me.who) and not d.cast[lv.hero.me.who].get("look", lv.hero.me.who) in ["player", lv.hero.me.who]: # his double plays
		_hide(h)
	for n in lv.story._cast.values():
		_hide(n.get("fig"))
	for a in lv.allies.band:
		_hide(a)
	for x in lv.demons:
		_hide(x)
		if is_instance_valid(x) and x.process_mode != Node.PROCESS_MODE_DISABLED: # nobody strikes him while the story speaks
			x.process_mode = Node.PROCESS_MODE_DISABLED
			_still.append(x)
	for n in lv.get_children():
		if n is SliceMark:
			_hide(n)
	for x in lv.extras: # friends who walk with him (extras/bears.gd) stand back where the scene is played
		for w in x.walkers if "walkers" in x else []:
			if w.v.position.distance_to(_mid) < float(d.get("clears", 5.0)):
				_hide(w.v)
	_hide(lv.duel)
	for m in lv.missions: # the host of a line that has just reached the wall is not in this picture
		if m is SliceBattleLine:
			for v in m.get_children():
				if v is SliceVanara:
					_hide(v)
		elif m is SliceEscort: # whom he led here has his own place in the film
			_hide(m.who)
		elif m is SliceMarks and not m.d.until.is_empty():
			for n in m._nodes:
				_hide(n)
	for p in lv.arena.pillars if lv.arena else []:
		_hide(p.node)
	if d.get("set", "") != "":
		_build_room(d.set)
	_curtain()
	if lv.events:
		lv.events.settle()
	if not d.cast.keys().any(func(id): return not d.cast[id].get("double", false) and d.cast[id].get("look", id) in ["player", lv.hero.me.who]): # his double plays him, or he is not there at all
		_hide(lv.hero)
	for x in lv.extras:
		if x.has_method("aside"):
			x.aside(true)
	for id in d.cast:
		_enter(id, d.cast[id])
	lv.hud.scene(true)
	_next()


## High above the land, with its own light: of the level only the people are left.
func _build_room(what: String) -> void:
	set_meta("hangs", true)
	_mid.y += 160.0
	_far = lv.cam.far # before any room returns early: a cellar left it at 0, and nothing of the land was drawn afterwards
	lv.weather._air.shut = true # the land's rain fell through the room as large white dots (Sita's garden, First Feel 5)
	lv.weather._air.show_rain(lv.weather.now)
	room = make_room(self, lv, what)
	_made.append(room)
	if what == "cellar":
		room.global_transform = Transform3D(_turn, _mid)
		lv.cam.environment = room.env
		return
	room.global_transform = Transform3D(_turn, _mid)
	lv.cam.environment = room.env
	lv.cam.far = 150.0 # the land below is not drawn
	_hide(lv.get_node_or_null("Sun"))


## The room itself, under `on`; warm.gd builds each once while the level loads.
static func make_room(on: Node, level: SliceLevel, what: String) -> Node3D:
	if what == "open_shore":
		var shore := SliceOpenShore.new()
		on.add_child(shore)
		shore.build_set(level, "")
		return shore
	var garden := what.begins_with("ashoka_grove")
	var lanka := what.begins_with("ravanas_hall")
	var r: Variant = SliceCellar.new() if what == "cellar" else SliceAshokaGrove.new() if garden else SliceRavanasHall.new() if lanka else SliceKingsHall.new()
	on.add_child(r)
	if garden or lanka:
		r.build_set(level, what.substr(what.find(":") + 1) if lanka else what.get_slice(":", 1))
	else:
		if what != "cellar":
			r.night = what.ends_with(":night")
		r.build()
	return r


func _hide(n: Variant) -> void:
	if n != null and is_instance_valid(n) and n is Node3D and n.visible:
		n.visible = false
		_hidden.append(n)


# ------------------------------------------------------------------ who plays
func _enter(id: String, c: Dictionary) -> void:
	var look: String = c.look if c.has("look") else id
	var fig: Node3D
	if look in ["player", lv.hero.me.who] and not c.get("double", false):
		fig = lv.hero
		SliceManners.lend(lv.hero)
	elif look.begins_with("chariot:"):
		fig = SliceChariot.new(look.get_slice(":", 1))
	elif look.begins_with("prop:"):
		fig = SliceProps.make(look.get_slice(":", 1), c.get("glow", false))
	elif look.begins_with("thing:"):
		fig = SliceStageThings.make(look.get_slice(":", 1), lv)
	elif look == "arrow":
		fig = _arrow()
	elif look == "lamp":
		fig = _lamp()
	elif look == "armlet":
		fig = _armlet()
	elif look == "horse":
		fig = SliceSceneHorse.new()
	elif look == "mountain":
		fig = SliceHerbMountain.new(lv)
		fig.scale = Vector3.ONE * float(c.get("size", 1.0))
	else:
		fig = SliceVanara.new()
	if fig == lv.hero and _his_eyes == null and lv.hero.skel.find_bone("DEF-head") >= 0:
		_his_eyes = SliceLookMod.new()
		lv.hero.skel.add_child(_his_eyes)
		lv.hero.skel.move_child(_his_eyes, lv.hero.mod.get_index() + 1) # before the hands are put in their places
	if fig != lv.hero:
		var on_: Node3D = self
		if c.has("rides"):
			on_ = figs[c.rides].deck
		on_.add_child(fig)
		_made.append(fig)
	if fig is SliceVanara:
		var size := float(c.get("size", 1.0))
		if PolyGame.on: # everyone his own body; the little ones are children, not small men
			var who: String = c.get("who", "rama_king" if id == "rama" and c.get("crown", false) else id)
			if size < 0.75 and look in ["runner", "chapala"]:
				who = "child"
				size /= 0.62
			if SliceCharacters.of(who).is_empty() and PolyGame.of_crowd(look, c.get("tint", ""), figs.size()) != "":
				who = PolyGame.of_crowd(look, c.get("tint", ""), figs.size())
			fig.set_meta("who", who)
		if c.get("twin", false): # the Ashvins, in Angada's own shape
			fig.set_meta("who", "angada")
		fig.setup(look, Color(c.get("tint", "ffffff")))
		fig.near(true)
		if c.get("twin", false):
			for m in fig.meshes:
				(m as MeshInstance3D).material_overlay = lv.gifts._gilt()
		fig.scale = Vector3.ONE * size
		if room: # here everything he does is written down
			fig._now_and_then = INF
		if id in ["chapala", "laghu", "laghu_lame", "nila", "nala"] and lv.hero.skel.has_node("Breath") and fig.skel: # they fought beside him
			SliceBreath.of(fig.skel).spent = SliceBreath.of(lv.hero.skel).spent * 0.75
		if c.get("bow", false):
			if not fig.anim.has_animation("Bow_Draw"):
				SliceRakshasa._bow_clips(fig.anim.get_animation_library(""), fig.skel)
			fig.skel.set_meta("player", fig.anim)
			var bow_ := SliceRakshasa.give(fig.skel, "bow", "L", float(c.get("bow_size", 1.0)))
			fig.set_meta("bow", bow_)
			fig.armed = not c.get("unarmed", false)
			bow_.visible = fig.armed
		if c.get("gilded", false): # the last guard, in Vali's shape
			SliceTen._gild(fig.meshes)
			SliceTen.put_mask(fig.skel)
		if c.get("of_light", false): # Agni
			SliceFieldThings.of_light(fig.meshes)
		if c.has("mask"):
			SliceTen.put_mask(fig.skel, int(c.mask))
		if c.has("holds"):
			var w_ := PolyArms.make(String(c.holds))
			SliceRakshasa.hold(fig.skel, w_, "R", 1.0)
			fig.set_meta("bow", w_)
		if c.get("crown", false) and not fig.has_meta("poly"): # those bodies wear their own
			var att := BoneAttachment3D.new()
			att.bone_name = "DEF-head"
			fig.skel.add_child(att)
			var n := SliceRakshasa.crown()
			n.basis = fig.skel.get_bone_global_rest(fig.skel.find_bone("DEF-head")).basis.orthonormalized().inverse()
			att.add_child(n)
	elif look.begins_with("prop:") or look.begins_with("thing:") or look in ["lamp", "armlet"]:
		fig.scale = Vector3.ONE * float(c.get("size", 1.0))
	figs[id] = fig
	_now[id] = {"clip": c.get("clip", "Idle"), "fallen": float(c.get("fallen", 0.0))}
	if c.get("fallen", 0) > 0 and fig is SliceActor:
		fig.rotation.x = -1.45
	if c.has("rides"):
		var p: Array = c.get("at", [0, 0])
		fig.position = Vector3(p[0], 0, p[1])
	elif c.has("at"):
		var p: Array = c.at
		_place(fig, _where(p if p.size() == 3 else [p[0], 0.0, p[1]]))
	if c.has("face"):
		_look(fig, c.face, 1.0)
	if c.get("hidden", false):
		fig.visible = false


## Brahma's arrow: a shaft of light with the sun in its point. It flies along +z.
func _arrow() -> Node3D:
	var n := Node3D.new()
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(1.0, 0.85, 0.5)
	gold.emission_enabled = true
	gold.emission = Color(1.0, 0.6, 0.2)
	gold.emission_energy_multiplier = 3.0
	SliceTask._rod(Vector3(0, 0, 0), Vector3(0, 0, 1.0), 0.014, gold, n)
	var tip := SliceArsenal._lathe(n, [[0.0, 0.0], [0.035, 0.02], [0.02, 0.1], [0.0, 0.2]], gold, 8, 0.4)
	tip.rotation.x = PI / 2
	tip.position.z = 1.0
	for i in 3:
		var f := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.055, 0.20)
		f.mesh = q
		f.material_override = SliceArsenal._mat(Color(0.95, 0.9, 0.8), 0.8)
		(f.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
		f.basis = Basis(Vector3.BACK, TAU * i / 3) * Basis(Vector3.RIGHT, PI / 2)
		f.position = Basis(Vector3.BACK, TAU * i / 3) * Vector3(0.028, 0, 0.12)
		n.add_child(f)
	var glow := MeshInstance3D.new()
	var g := QuadMesh.new()
	g.size = Vector2.ONE * 1.1
	glow.mesh = g
	var gm := SliceFx.billboard_mat(SliceFx.halo(), true, Color(1.0, 0.72, 0.35, 0.8))
	glow.material_override = gm
	glow.position.z = 1.05
	glow.name = "Glow"
	n.add_child(glow)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.74, 0.4)
	l.light_energy = 3.0
	l.omni_range = 9.0
	l.position.z = 1.0
	l.name = "Light"
	n.add_child(l)
	return n


## A small clay lamp on a leaf, as they are set upon the river.
func _lamp() -> Node3D:
	var n := Node3D.new()
	var clay := SliceArsenal._mat(Color(0.5, 0.2, 0.09), 0.85)
	SliceArsenal._lathe(n, [[0.0, 0.0], [0.045, 0.002], [0.085, 0.03], [0.095, 0.055], [0.086, 0.055], [0.05, 0.022], [0.0, 0.018]], clay, 20)
	SliceArsenal._lathe(n, [[0.0, -0.006], [0.15, 0.002], [0.17, 0.014]], SliceArsenal._mat(Color(0.16, 0.34, 0.08), 0.6), 14)
	var hot := StandardMaterial3D.new()
	hot.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hot.albedo_color = Color(1.0, 0.8, 0.4)
	SliceArsenal._lathe(n, [[0.0, 0.05], [0.013, 0.065], [0.015, 0.08], [0.008, 0.11], [0.0, 0.14]], hot, 10)
	var glow := MeshInstance3D.new()
	var g := QuadMesh.new()
	g.size = Vector2.ONE * 0.75
	glow.mesh = g
	glow.material_override = SliceFx.billboard_mat(SliceFx.halo(), true, Color(1.0, 0.55, 0.2, 0.6))
	glow.position.y = 0.09
	n.add_child(glow)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.62, 0.3)
	l.light_energy = 0.9
	l.omni_range = 3.2
	l.position.y = 0.3
	n.add_child(l)
	return n


## The top of a mountain, with its rock, its trees and a glow of healing herbs.
## An armlet of the kings of Ayodhya: gold, cat's-eyes and moonstones.
func _armlet() -> Node3D:
	var n := Node3D.new()
	var gold := SliceArsenal._mat(Color(1.0, 0.72, 0.26), 0.22, 0.95)
	SliceArsenal._lathe(n, [[0.066, -0.03], [0.074, -0.03], [0.079, -0.018], [0.074, 0.0], [0.079, 0.018], [0.074, 0.03], [0.066, 0.03], [0.066, -0.03]], gold, 28)
	for i in 9:
		var a := TAU * i / 9
		var s := SphereMesh.new()
		s.radius = 0.008 if i > 0 else 0.013
		s.height = s.radius * 2.0
		SliceChariot._put(n, s, Vector3(sin(a), 0, cos(a)) * 0.079, SliceArsenal._mat(Color(0.85, 0.9, 1.0) if i % 2 == 1 else Color(0.75, 0.05, 0.08), 0.08, 0.1))
	var peak := SliceArsenal._lathe(n, [[0.0, 0.0], [0.03, 0.02], [0.03, 0.045], [0.0, 0.1]], gold, 10, 0.3)
	peak.position = Vector3(0, 0.02, 0.074)
	peak.rotation.y = 0.0
	return n


## One who lies there lies on the earth itself: turned to its slope, and let down
## until his back or his head touches it. (His feet do not count: he keeps a stance.)
## bed: how high what he lies on stands above the ground.
static func _rests(f: SliceActor, lv: SliceLevel, bed := 0.0) -> void:
	var seen: int = f.get_meta("laid", 0)
	f.set_meta("laid", seen + 1)
	if seen > 3: # once, while the picture is still dark: his breath must not lift him
		return
	var back := -f.global_basis.y.normalized() # from his head to his feet
	var ends := [f.global_position, f.global_position - back * 1.5 * f.scale.y]
	var slope: float = lv.height_at(ends[1].x, ends[1].z) - lv.height_at(ends[0].x, ends[0].z)
	f.rotation.x = -PI / 2 + atan2(slope, 1.5 * f.scale.y)
	var gap := 9.0
	for b in ["DEF-spine.001", "DEF-spine.003", "DEF-head"]:
		var i := f.skel.find_bone(b)
		if i >= 0:
			var at := f.skel.global_transform * f.skel.get_bone_global_pose(i).origin
			gap = minf(gap, at.y - lv.height_at(at.x, at.z) - bed - 0.13 * f.scale.y)
	if gap < 5.0:
		f.global_position.y -= gap


## One knee on the ground, his back straight, a hand on the other knee.
func _kneels(f: SliceActor, k: float) -> void:
	var sk := f.skel
	var up: float = sk.global_transform.basis.y.length()
	var at := func(b: String) -> Vector3: return sk.get_bone_global_rest(sk.find_bone(b)).origin * up
	var thigh: float = (at.call("DEF-thigh.L") as Vector3).distance_to(at.call("DEF-shin.L"))
	var shin: float = (at.call("DEF-shin.L") as Vector3).distance_to(at.call("DEF-foot.L"))
	var hip: float = at.call("DEF-thigh.L").y
	var ankle: float = at.call("DEF-foot.L").y
	var b := Basis(Vector3.UP, f.global_rotation.y)
	var o := f.global_position
	var l := SliceLimbs.on(sk)
	l.sink = (hip - thigh - 0.09) * k
	if k < 0.5:
		return
	l.aim("foot.L", o + b * Vector3(0.12, ankle, thigh * 0.9), 1.0, b * Vector3(0.1, 0.6, 1.0))
	l.aim("foot.R", o + b * Vector3(-0.12, ankle + 0.02, -shin * 0.93), 1.0, b * Vector3(-0.1, -1.0, 0.6))
	l.aim("hand.L", o + b * Vector3(0.13, thigh + 0.2, thigh * 0.72), 0.9, b * Vector3(1.0, 0.0, -0.3))


## Hands that meet somebody else, by name. In the directions of him who reaches out.
func _grips(kind: String, who: String) -> Dictionary:
	match kind:
		"bless": return {"R": {"at": [who, "DEF-head", 0.0, 0.20, 0.0], "skin": [0, 1, -0.15], "along": [0.1, -0.1, 1], "pole": [-1, -0.2, 0], "grab": 0.25}}
		"shoulder": return {"R": {"at": [who, "DEF-upper_arm.L", 0.0, 0.09, 0.02], "skin": [0, 1, 0], "along": [0.1, 0, 1], "pole": [-0.6, -1, 0], "grab": 0.35}}
		"shoulders": return {"R": {"at": [who, "DEF-upper_arm.L", 0.0, 0.09, 0.02], "skin": [0, 1, 0], "along": [0.1, 0, 1], "pole": [-0.8, -1, 0], "grab": 0.35}, "L": {"at": [who, "DEF-upper_arm.R", 0.0, 0.09, 0.02], "skin": [0, 1, 0], "along": [-0.1, 0, 1], "pole": [0.8, -1, 0], "grab": 0.35}}
		"fasten", "fasten_r": # round his left upper arm, or his right one: one hand on each side of it
			var b := "DEF-upper_arm." + ("L" if kind == "fasten" else "R")
			return {"R": {"at": [who, b, -0.075, -0.13, 0.0], "skin": [-1, 0, 0], "along": [0.1, 0.2, 1], "pole": [-1, -0.7, 0], "grab": 0.5}, "L": {"at": [who, b, 0.075, -0.13, 0.0], "skin": [1, 0, 0], "along": [-0.1, 0.2, 1], "pole": [1, -0.7, 0], "grab": 0.5}}
		"neck": return {"R": {"at": [who, "DEF-spine.003", -0.16, 0.20, -0.02], "skin": [-0.6, 0.8, 0], "along": [0.1, -0.1, 1], "pole": [-1, -0.4, 0], "grab": 0.3}, "L": {"at": [who, "DEF-spine.003", 0.16, 0.20, -0.02], "skin": [0.6, 0.8, 0], "along": [-0.1, -0.1, 1], "pole": [1, -0.4, 0], "grab": 0.3}}
		"hand": return {"R": {"at": [who, "DEF-hand.L", 0.0, -0.05, 0.0], "skin": [0, 0, 1], "along": [0.3, -0.9, 0.3], "pole": [-0.8, -0.2, -0.6], "grab": 0.5}}
		"arm": return {"R": {"at": [who, "DEF-upper_arm.L", 0.06, -0.14, 0.0], "skin": [-0.9, 0.1, -0.3], "along": [0.1, 0.1, 1], "pole": [-0.6, -1, 0], "grab": 0.6}}
		"hug": return {"R": {"at": [who, "DEF-spine.003", -0.07, -0.04, -0.17], "skin": [0, 0.1, 1], "along": [1, 0.35, 0], "pole": [-1, -0.6, 0], "grab": 0.25}, "L": {"at": [who, "DEF-spine.003", 0.05, 0.13, -0.16], "skin": [0, 0.2, 1], "along": [-1, 0.1, 0], "pole": [1, 0.2, 0], "grab": 0.25}}
		"hug_low": return {"R": {"at": [who, "DEF-spine.001", -0.06, 0.02, -0.17], "skin": [0, 0, 1], "along": [1, 0.15, 0], "pole": [-1, -0.3, 0], "grab": 0.25}, "L": {"at": [who, "DEF-spine.001", 0.06, 0.08, -0.17], "skin": [0, 0, 1], "along": [-1, 0.15, 0], "pole": [1, -0.3, 0], "grab": 0.25}}
	return {}


## What lies in somebody's hands. It comes there within a moment, from the ground or from another's hands.
func _carried(f: Node3D, n: Dictionary, dt: float) -> void:
	var h: Array = n.in_hands
	var who: SliceActor = figs[h[0]]
	var up := who.global_basis.y.length()
	var palms := []
	for s in ["L", "R"]:
		if h[1] in [s, "both"]: # from the wrist to the middle of the palm
			var a := _bone(h[0], "DEF-hand." + s)
			var k := _bone(h[0], "DEF-f_middle.01." + s)
			palms.append(a.lerp(k, 0.85))
	var at: Vector3 = palms[0] if palms.size() == 1 else (palms[0] + palms[1]) * 0.5
	var b := Basis(Vector3.UP, who.global_rotation.y)
	if h.size() > 4:
		at += b * Vector3(h[2], h[3], h[4]) * up
	var to := Transform3D((b * Basis(Vector3.UP, deg_to_rad(float(h[5]) if h.size() > 5 else 0.0)) * Basis(Vector3.RIGHT, deg_to_rad(float(h[6]) if h.size() > 6 else 0.0))).scaled(f.scale), at)
	n.came[1] += dt
	var k_ := smoothstep(0.0, float(n.get("within", 0.35)), n.came[1])
	f.global_transform = to if k_ >= 1.0 else Transform3D(to.basis, (n.came[0] as Transform3D).origin.lerp(to.origin, k_))

## Whoever stands, talks or walks with a thing in his hands and has no pose of his own for
## it carries it before himself, the elbows low: a clip with empty hands would let it swing.
func _bears(id: String, f: SliceActor, clip: String, l: SliceLimbs) -> void:
	if not (clip.begins_with("Idle") or clip.begins_with("Walk") or clip.begins_with("Talk") or clip in ["Hear", "Jog", "Hold"]):
		return
	for thing in _now:
		var h: Variant = _now[thing].get("in_hands")
		if h == null or h[0] != id or not figs.get(thing) is Node3D or not figs[thing].visible or (h.size() > 3 and h[3] < -0.1): # that one hangs from his hand
			continue
		var both: bool = h[1] == "both"
		if clip == "Hold" and both:
			return
		var up := f.global_basis.y.length()
		var own := Basis(Vector3.UP, f.global_rotation.y)
		var chest := (_bone(id, "DEF-upper_arm.L") + _bone(id, "DEF-upper_arm.R")) * 0.5
		var wide := clampf(_width(figs[thing]) / up * 0.45, 0.06, 0.2)
		for side in (["L", "R"] if both else [h[1]]):
			var out := Vector3(1.0 if side == "L" else -1.0, 0, 0)
			var to := out * wide + Vector3(0, -0.31, 0.25) if both else out * 0.19 + Vector3(0, -0.31, 0.23)
			l.aim("hand." + side, chest + own * to * up, 1.0, own * (out * 0.45 + Vector3(0, -0.8, -0.5)), own * (out * (0.75 if both else 0.35) + Vector3.DOWN), own * (Vector3(0, 0.12, 1.0) - out * (0.25 if both else 0.0)), 0.35)


## How wide a thing is from his left to his right (metres).
func _width(thing: Node3D) -> float:
	if not thing.has_meta("wide"):
		var w := 0.0
		for m in thing.find_children("*", "MeshInstance3D", true, false):
			w = maxf(w, minf(m.get_aabb().size.x, m.get_aabb().size.z) * m.global_basis.get_scale().x)
		thing.set_meta("wide", w)
	return thing.get_meta("wide")


## Does he kneel with both hands before himself? Then he holds them joined.
func _folds(id: String, n: Dictionary) -> bool:
	if n.get("kneel", 0) <= 0 or n.get("hands", {}).size() < 2:
		return false
	for side in n.hands:
		if not n.hands[side] is Array or n.hands[side][0] is not String or n.hands[side][0] != id:
			return false
	return true


## Where a joint is once every hand and foot has been put in its place.
func _bone(id: String, bone: String) -> Vector3:
	var sk: Skeleton3D = figs[id].skel
	var n := sk.get_node_or_null("At_" + bone.validate_node_name()) as BoneAttachment3D
	if n == null:
		n = BoneAttachment3D.new()
		n.name = "At_" + bone.validate_node_name()
		n.bone_name = bone
		sk.add_child(n)
	return n.global_position


# ------------------------------------------------------------------ places
func _where(p: Array) -> Vector3:
	if p[0] is String and p[1] is String:
		return _bone(p[0], p[1]) + Basis(Vector3.UP, figs[p[0]].global_rotation.y) * Vector3(p[2], p[3], p[4])
	if p[0] is String:
		var f: Node3D = figs[p[0]]
		var up: float = f.global_transform.basis.y.length() * (f.model.scale.y if f is SliceVanara and f.model else 1.0)
		var tall := 1.06 if f.has_meta("poly") and p[2] > 1.2 else 1.0 # these bodies carry their heads a little higher
		return f.global_position + Basis(Vector3.UP, f.global_rotation.y) * (Vector3(p[1], p[2] * tall, p[3]) * up)
	var at := _mid + _turn * Vector3(p[0], 0, p[2])
	at.y = _mid.y + float(p[1])
	return at


## On his feet: figures stand on the land, wherever that is.
func _place(f: Node3D, at: Vector3) -> void:
	if room or _even:
		f.global_position = at
		return
	var up := at.y - _mid.y
	if up > 1.5: # in the air or on something high: from the middle, as "go" has it, or those on one deck stand at different heights where the land under it is uneven
		f.global_position = at
		return
	at.y = lv.world.floor_at(Vector3(at.x, _mid.y + 3.0, at.z), 0.0, false).y + up
	f.global_position = at


## A body turns like one that has weight: it gathers way, turns at a steady pace and comes to rest softly.
func _turned(f: Node3D, to: float, turns: float, dt: float) -> float:
	if turns > 30.0: # at once
		return to
	var left := wrapf(to - f.global_rotation.y, -PI, PI)
	var most := minf(absf(left) * turns, turns * 0.85)
	var was: Vector2 = f.get_meta("turning", Vector2(0.0, -9.0)) # how fast, and when
	var fast := minf(most, (was.x if absf(_t - was.y) < dt * 2.5 else 0.0) + turns * 5.0 * dt)
	f.set_meta("turning", Vector2(fast, _t))
	return f.global_rotation.y + signf(left) * minf(absf(left), fast * dt)


func _look(f: Node3D, what: Variant, turns: float, dt := 0.0) -> void:
	var at: Vector3
	if what is String:
		if not figs.has(what):
			return
		at = figs[what].global_position
	else:
		at = _where(what if what.size() > 2 else [what[0], 0.0, what[1]])
	var to := at - f.global_position
	if Vector2(to.x, to.z).length() < 0.05:
		return
	var yaw := _turned(f, atan2(to.x, to.z), turns, dt) if dt > 0.0 else atan2(to.x, to.z)
	if f is SliceHero:
		f.facing = yaw
	f.global_rotation.y = yaw
	if f is SliceVanara:
		f.facing = f.rotation.y


# ------------------------------------------------------------------ the pictures
var _raised := 0.0 ## how far the picture is tipped up for a crown, radians
var _light: SliceFaceLight


## Whom this picture is about: the one it looks at, and the one who speaks.
func _about(s: Dictionary) -> Array:
	var out := []
	for id in s.get("heads", [s.at[0], s.get("till", [0])[0], s.get("speaker", "")]):
		if id is String and figs.has(id) and not id in out and figs[id] is SliceActor and figs[id].visible:
			out.append(id)
	return out


## The top of all he wears on his head.
func _crown(id: String) -> Vector3:
	var f: SliceActor = figs[id]
	var i := f.skel.find_bone("DEF-head")
	if i < 0:
		return f.global_position
	if not f.has_meta("crown"):
		var top := 0.0
		for m in f.skel.get_children():
			if m is MeshInstance3D and m.visible and m.mesh:
				top = maxf(top, m.mesh.get_aabb().end.y)
		f.set_meta("crown", clampf(top - f.skel.get_bone_global_rest(i).origin.y, 0.24, 0.6))
	return _bone(id, "DEF-head") + Vector3.UP * float(f.get_meta("crown")) * f.skel.global_basis.y.length()


## No head is cut off: where a crown would leave the picture, the picture is tipped up a little.
func _whole(s: Dictionary, from: Vector3, at: Vector3, fov: float, cut: bool, dt: float) -> Vector3:
	var view := Transform3D(Basis(), from).looking_at(at)
	var edge := atan(tan(deg_to_rad(fov) * 0.5) * 0.72) # the dark band takes a part
	var over := 0.0
	for id in _about(s):
		var p := view.affine_inverse() * _crown(id)
		if p.z < -0.2:
			var up := atan2(p.y, -p.z) - edge
			over = maxf(over, minf(up, 0.3))
	_raised = over if cut else lerpf(_raised, over, 1.0 - exp(-dt * 4.0))
	return from + (at - from).rotated(view.basis.x, _raised) if _raised > 0.001 else at


## A light for the face the picture is about.
func _face_light(s: Dictionary, from: Vector3, at: Vector3, cut: bool, dt: float) -> void:
	var who := _about(s)
	if who.is_empty() and not s.at[0] is String: # it looks between two: the one nearest its middle whose face is seen
		var best := 0.24
		for id in figs:
			if not (figs[id] is SliceActor and figs[id].visible) or figs[id].skel.find_bone("DEF-head") < 0:
				continue
			var to := _bone(id, "DEF-head") - from
			if to.length() > 7.0 * figs[id].skel.global_basis.y.length():
				continue
			var off := to.angle_to(at - from) + (0.12 if figs[id].global_basis.z.dot(to) > 0.0 else 0.0)
			if off < best:
				best = off
				who = [id]
	if _light == null:
		_light = SliceFaceLight.on(lv, self)
	if who.is_empty() or s.get("dark", false):
		return _light.fade(dt)
	var f: SliceActor = figs[who[0]]
	if f.skel.find_bone("DEF-head") >= 0:
		_light.shine(_bone(who[0], "DEF-head"), f.skel.global_basis.y.length(), from, dt, cut)


func _next() -> void:
	var was_: Dictionary = d.shots[_i] if _i >= 0 else {}
	_i = d.shots.size() if was_.get("ends", false) else _named(_to) if _to != "" else _named(was_.back) if was_.has("back") else _named(was_.then) if was_.get("then") is String and was_.then != "" else _i + 1
	_to = ""
	_t = 0.0
	Engine.time_scale = 1.0
	if _i >= d.shots.size():
		return _close()
	var s: Dictionary = d.shots[_i]
	if heed == null:
		heed = SliceHeed.new(self)
	_first = true
	_cut = s.get("cut", true) and not (was_.get("to", was_.get("from")) == s.from and was_.get("till", was_.get("at")) == s.at)
	if s.has("set") and room == null: # they have come somewhere else
		_build_room(s.set)
	for id in _now: # what was begun in the last picture is finished in this one
		var n: Dictionary = _now[id]
		if n.has("go"):
			_settle(id, n)
			if n.get("steps", false) and n.has("then"): # he has arrived: his feet do not walk on
				n.clip = n.then
		_now[id] = {"clip": n.clip, "sink": n.get("sink", 0.0), "bend": n.get("bend", 0.0), "eyes": n.get("eyes", null), "draw": n.get("draw", -1.0), "hands": n.get("hands", {}), "kneel": n.get("kneel", 0), "mood": n.get("mood", 0.0), "fallen": n.get("fallen", 0.0), "pose": n.get("pose", [])}
		if n.has("on"):
			_now[id].on = n.on
			_now[id].size = n.get("size", 1.0)
		for k_ in ["in_hands", "in_arms", "worn", "fist", "came", "within", "shut", "tip", "gaze", "reach"]:
			if n.has(k_):
				_now[id][k_] = n[k_]
	for id in s.get("do", {}):
		var w: Dictionary = s.do[id]
		var f: Node3D = figs[id]
		_told(id, w)
		if _cut and w.get("in_hands") != null and not w.has("within"): # after a cut it lies in his hands already: nothing flies through the air from one to the other
			_now[id].came[1] = 9.0
		if w.get("hurt", false):
			f.play_clip("Idle", 0.0) # his movements are changed for others: none of the old ones may be running
			SliceManners.hurt(f)
		if w.has("from"): # he has been moved while nobody looked
			_place(f, _where(w.from))
		_now[id].start = f.global_position
		_now[id].since = 0.0
		if w.has("face") and _cut:
			_look(f, w.face, 1.0)
		if w.has("act"):
			f.play_action(w.act, float(w.get("speed", 1.0)), 0.15)
	lv.hud.scene(true, s.has("waits") or s.has("asks")) # "asks": the button must be on the screen
	_cued = 0
	if room and _i == 0:
		room.set_doors(0.0 if room is SliceRavanasHall else 1.0)
	if s.has("says"):
		lv.hud.say(s.says[0], s.says[1], float(s.secs) + 0.2)
		_mouth(heed.voice(s.says[0], s.get("speaker", "")), s.says[1])
	elif _i > 0 and (d.shots[_i - 1].has("says") or d.shots[_i - 1].get("cues", []).any(func(c): return c[1] == "says")):
		lv.hud.say("", "", 0.0)
	if s.has("ask") and s.ask[0] is Array:
		_open_ask(s.ask)
	if s.has("sky"):
		lv.weather.hold = [s.sky[0], s.sky[1], float(s.sky[2]) if s.sky.size() > 2 else 1.0]
		if s.sky.size() < 3:
			lv.weather.show_now(s.sky[0], s.sky[1])
	Engine.time_scale = float(s.get("slow", 1.0))
	lv._eye_turn = INF # each picture is seen from its own place, also when the one before had to step aside
	_cam = [_where(s.from), _where(s.at)]


# ------------------------------------------------------------------ the player chooses what Angada says
var asked: Array = [] ## the pictures he has already been led to by his choice
var _to := "" ## the picture that comes next
var _pick := 0
var _moved := false
var _box: SliceTalkBox


func _named(what: String) -> int:
	for i in d.shots.size():
		if d.shots[i].get("name", d.shots[i].get("id", "")) == what:
			return i
	push_error("no picture is called " + what)
	return d.shots.size()


func _open_ask(all: Array) -> void:
	if _box == null:
		_box = SliceTalkBox.new()
		add_child(_box)
	_pick = 0
	while _pick < all.size() - 1 and all[_pick][1] in asked: # what he has not asked yet lies nearest
		_pick += 1
	_moved = true
	_show_ask(all)


func _show_ask(all: Array) -> void:
	_box.choose(all.map(func(q): return q[0] if not q[1] in asked else q[0] + "  (asked)"), _pick, lv.hero.me.name)


func _asks(all: Array) -> void:
	var y := Input.get_axis("s_up", "s_down")
	if absf(y) > 0.5 and not _moved:
		_pick = posmod(_pick + (1 if y > 0.0 else -1), all.size())
		_show_ask(all)
		lv.audio.play("click", -16.0)
	_moved = absf(y) > 0.5
	if _t > 0.4 and ["s_interact", "s_jump", "ui_accept"].any(func(a): return Input.is_action_just_pressed(a)):
		answer(_pick)


func answer(n: int) -> void:
	var q: Array = d.shots[_i].ask[n]
	asked.append(q[1])
	_to = q[1]
	_box.close()
	lv.audio.play("click", -12.0)
	_next()


func _told(id: String, w: Dictionary) -> void:
	if w.has("show"):
		(figs[id] as Node3D).visible = w.show
	if w.has("drops") and figs[id].has_meta("bow"): # his bow slides out of his hand and falls
		var b: Node3D = figs[id].get_meta("bow")
		var g := b.global_transform
		b.get_parent().remove_child(b)
		add_child(b)
		b.global_transform = g
		_made.append(b)
		figs[id].remove_meta("bow")
		var tw := create_tween().set_parallel(true)
		tw.tween_property(b, "global_position:y", g.origin.y - float(w.get("drop", 2.0)), float(w.drops)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(b, "rotation:z", b.rotation.z + 1.2, float(w.drops)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if w.has("armed"):
		figs[id].armed = w.armed and d.cast[id].get("bow", false)
		if figs[id].has_meta("bow"):
			figs[id].get_meta("bow").visible = w.armed
	if w.has("lines"): # thing:nine_lines wakes
		SliceFieldThings.light(figs[id], int(w.lines), float(w.get("every", 0.6)))
	if w.get("falls", false): # thing:empty_armour comes apart
		SliceFieldThings.fall(figs[id])
	if w.has("in_hands") or w.has("in_arms"):
		_now[id].came = [figs[id].global_transform, 0.0]
	if w.has("clip"):
		_now[id].pose = []
		_now[id].erase("blend")
	_now[id].merge(w, true)
	heed.told(id, w)


## The player's own part of the story. True once it is over.
var _part := {}
var _ask: Control


func _waits(w: Dictionary, dt: float) -> bool:
	if _part.get("shot", -1) != _i:
		_part = {"shot": _i, "k": 0.0, "broke": -1.0, "gone": 0.0, "cued": 0, "a": 0.0}
		if _ask:
			_ask.queue_free()
		_ask = Control.new()
		_ask.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ask.set_anchors_preset(Control.PRESET_FULL_RECT)
		_layer.add_child(_ask)
		_ask.draw.connect(_draw_ask.bind(w))
	_ask.queue_redraw()
	if w.has("hold"):
		if _part.broke < 0.0:
			_part.a = move_toward(_part.a, 1.0 if _t > float(w.get("from", 0.8)) else 0.0, dt * 1.6)
			if _t > float(w.get("from", 0.8)):
				_part.k = clampf(_part.k + dt * (0.36 if Input.is_action_pressed("s_interact") else -0.5), 0.0, 1.0)
			if _part.k >= float(w.breaks):
				_part.broke = 0.0
				for f in w.get("fx", []):
					_effect(f)
			return false
		_part.broke += dt
		_part.a = move_toward(_part.a, 0.0, dt * 0.7)
		var all: Array = w.get("cues", [])
		while _part.cued < all.size() and _part.broke >= float(all[_part.cued][0]):
			var c: Array = all[_part.cued]
			_part.cued += 1
			if c[2].has("go"):
				_now[c[1]].erase("back")
			_told(c[1], c[2])
			_now[c[1]].start = figs[c[1]].global_position
			_now[c[1]].since = _t
		return _part.broke > float(w.get("after", 3.0))
	# he walks as far as the player walks, and stops when the player stops
	var way: Array = w.way
	var long := 0.0
	for i in way.size() - 1:
		long += Vector2(way[i][0], way[i][1]).distance_to(Vector2(way[i + 1][0], way[i + 1][1]))
	var goes := _t > 0.8 and Input.get_vector("s_left", "s_right", "s_up", "s_down").length() > 0.3
	_part.a = move_toward(_part.a, 0.0 if goes or _t < 1.6 else 1.0, dt * 1.5)
	_part.speed = move_toward(_part.get("speed", 0.0), float(w.pace) if goes else 0.0, dt * float(w.pace) * 3.0)
	_part.gone += _part.speed * dt
	var left: float = _part.gone
	var f: SliceActor = figs[w.walk]
	for i in way.size() - 1:
		var a := Vector2(way[i][0], way[i][1])
		var b := Vector2(way[i + 1][0], way[i + 1][1])
		if left <= a.distance_to(b) or i == way.size() - 2:
			var p := a.lerp(b, clampf(left / a.distance_to(b), 0.0, 1.0))
			_place(f, _where([p.x, 0.0, p.y]))
			_look(f, [b.x + (b - a).x, b.y + (b - a).y], clampf(dt * 4.0, 0.0, 1.0))
			break
		left -= a.distance_to(b)
	var n: Dictionary = _now[w.walk]
	n.clip = w.get("clip", "Walk") if _part.speed > 0.08 else w.get("stands", "Idle")
	n.rate = f.stride_rate(n.clip, _part.speed) if _part.speed > 0.08 and f is SliceVanara else 1.0
	n.blend = 0.35
	return _part.gone >= long


func _draw_ask(w: Dictionary) -> void:
	var a: float = _part.get("a", 0.0)
	if a <= 0.0:
		return
	var font: Font = lv.hud.font_body
	var words: String = "[s_interact]  " + w.hold if w.has("hold") else String(w.get("says", ""))
	var s := _ask.size
	var wide := SliceUi.line_width(words, font, 25)
	var y := s.y * 0.79
	_ask.draw_style_box(SliceUi.box(Color(SliceUi.SHADE, 0.8 * a), 25, Color(SliceUi.GOLD, 0.5 * a), 1), Rect2(s.x * 0.5 - wide * 0.5 - 28, y - 25, wide + 56, 50))
	SliceUi.draw_line(_ask, Vector2((s.x - wide) * 0.5, y), words, font, 25, Color(SliceUi.IVORY, a))
	if w.has("hold"):
		var bar := Rect2(s.x * 0.5 - wide * 0.5, y + 32, wide, 4)
		_ask.draw_rect(bar, Color(SliceUi.SHADE, 0.7 * a))
		_ask.draw_rect(Rect2(bar.position, Vector2(wide * _part.k, 4)), Color(SliceUi.GOLD, a))


## Whoever has a face that moves speaks the words himself.
func _mouth(id: String, words: String) -> void:
	heed.says(id, words)
	var f: Variant = figs.get(id)
	if f is SliceActor and SliceFace.of(f.skel):
		SliceFace.of(f.skel).say(words)


var _cued := 0 ## how many cues of this picture are over


func _cues(s: Dictionary) -> void:
	var all: Array = s.get("cues", [])
	while _cued < all.size() and _t >= float(all[_cued][0]):
		var c: Array = all[_cued]
		_cued += 1
		if c[1] == "says":
			lv.hud.say(c[2], c[3], float(s.secs) - _t + 0.2)
			_mouth(heed.voice(c[2]), c[3])
		elif c[1] == "doors":
			room.slow = float(c[3])
			room.doors = float(c[2])
		else:
			if _now[c[1]].has("go") and c[2].has("clip") and not c[2].has("go"): # he stays where he has come to
				for k_ in ["go", "steps", "then"]:
					_now[c[1]].erase(k_)
			_told(c[1], c[2])
			_now[c[1]].start = figs[c[1]].global_position
			_now[c[1]].since = _t


## What somebody goes on with once `clip` has run to its end; "" as long as it has not. However few
## pictures a second there are: the end itself may fall between two of them.
func _follows(f: SliceActor, clip: String, goes: bool) -> String:
	if String(f._clip).trim_prefix("Arms_") != clip or not f.anim.has_animation(f._clip):
		return ""
	var a := f.anim.get_animation(f._clip)
	if a.loop_mode != Animation.LOOP_NONE or (f.anim.is_playing() and f.anim.current_animation_position < a.length - 0.02):
		return ""
	if a.has_meta("then"):
		return String(a.get_meta("then"))
	if goes or clip.contains("Talk") or clip.contains("Hear"): # he may say more in the same way
		return ""
	for way in ["Knees_Sunk", "Knees", "Kneel", "Feet", "Sit", "Bench", "Wounded"]: # a gesture is made once
		if clip.begins_with(way + "_") and f.anim.has_animation(way):
			return way
	return "Idle"


## How far along somebody is who gathers speed, walks and stops again.
static func _strode(t: float, secs: float, soft: Array) -> float:
	var a := maxf(float(soft[0]), 0.001)
	var b := maxf(float(soft[1]), 0.001)
	var top := 1.0 / (secs - (a + b) * 0.5)
	t = clampf(t, 0.0, secs)
	if t < a:
		return top * t * t / (2.0 * a)
	if t < secs - b:
		return top * (t - a * 0.5)
	return 1.0 - top * (secs - t) * (secs - t) / (2.0 * b)


func _settle(id: String, n: Dictionary) -> void:
	if n.go[0] is String:
		figs[id].global_position = _where(n.go)
	elif n.go[1] == 0:
		_place(figs[id], _where(n.go))
	else:
		figs[id].global_position = _where(n.go)


func _process(real: float) -> void:
	if not on or lv == null:
		return
	for n in lv.story._cast.values(): # one who is to stand here afterwards comes when it is over
		_hide(n.get("fig"))
	var dt := real
	if _ending >= 0.0:
		_ending += dt
		var slow := 2.2 if stays_dark else 0.6
		_veil.color = Color(0, 0, 0, 1.0 if stays_dark and _ending > slow else clampf(1.0 - absf(_ending - slow) / slow, 0, 1))
		if _ending >= slow and _ending - dt < slow:
			_clear()
			if stays_dark:
				_only_words(true)
		if _ending > slow + 0.65:
			on = false
			if stays_dark:
				over.emit()
				return
			_layer.queue_free()
			over.emit()
			queue_free()
		return
	var s: Dictionary = d.shots[_i]
	var was := _t
	_t += dt
	var k := clampf(_t / float(s.secs), 0.0, 1.0)
	heed.tick(dt)
	_cues(s)
	for id in figs:
		if is_instance_valid(figs[id]):
			_acts(id, figs[id], _now[id], k, dt)
	_first = false
	for f in s.get("fx", []):
		if was <= f[0] and _t > f[0]:
			_effect(f)
	if _petals:
		_petals.global_position = _mid + Vector3(0, 7.5, 0)
	var e := smoothstep(0.0, 1.0, k) if s.get("ease", true) else k
	var from := _where(s.from).lerp(_where(s.get("to", s.from)), e)
	var at := _where(s.at).lerp(_where(s.get("till", s.at)), e)
	if s.get("on_land", false) and not room: # on a slope: heights are counted from the ground at which the picture looks
		var lies := lv.height_at(at.x, at.z) - _mid.y
		for q in [["from", "to"], ["at", "till"]]:
			if not s.get(q[1], s[q[0]])[0] is String:
				if q[0] == "from":
					from.y += lies
				else:
					at.y += lies
	if not room:
		from.y = maxf(from.y, lv.height_at(from.x, from.z) + 0.25)
	at = _whole(s, from, at, float(s.get("fov", 38.0)), was <= 0.0, dt)
	lv.frame_shot(from, at, float(s.get("fov", 38.0)), 1.0, 99.0)
	RenderingServer.global_shader_parameter_set.call_deferred("hero_chest", from + (at - from).limit_length(3.0)) # whoever stands behind somebody here is simply behind him: no glow through the others
	_face_light(s, from, at, was <= 0.0, dt)
	# darkness at the first picture and wherever it is asked for
	var dark := 0.0
	if _i == 0 or s.get("dark", false):
		dark = 1.0 - clampf(_t / 0.9, 0, 1)
	if s.get("black", false): # nothing to be seen, only heard and read
		dark = 1.0
	var white: float = maxf(0.0, _veil.get_meta("white", 0.0) - dt / maxf(Engine.time_scale, 0.1) * 0.55)
	_veil.set_meta("white", white)
	_veil.color = Color(1.0, 0.96, 0.88, white) if white > 0.0 else Color(0, 0, 0, dark)
	for i in 2:
		_bars[i].modulate.a = move_toward(_bars[i].modulate.a, 1.0, dt * 2.0)
	if s.has("ask") and s.ask is Array:
		if s.ask[0] is String:
			_asks_who(s, dt)
		else:
			_asks(s.ask)
		return
	if s.get("waits") is Dictionary:
		if _waits(s.waits, dt):
			_next()
		return
	var pressed := false
	if s.has("waits"): # the picture stays until he does it himself: "waits": "Take his hand"
		lv.hud.prompt("[s_interact]  " + s.waits)
		if _t > 0.6 and Input.is_action_just_pressed("s_interact"):
			lv.hud.prompt("")
			_next()
		return
	var ask: String = s.get("ask", "") # one button, and no other
	if ask != "" or lv.hud.front.has_meta("asks"):
		lv.hud.front.visible = ask != ""
		lv.hud.prompt("[%s]" % ask if ask != "" else "")
		if ask != "":
			lv.hud.front.set_meta("asks", true)
		else:
			lv.hud.front.remove_meta("asks")
	if _t > float(s.get("least", 0.4)):
		for a in [ask] if ask != "" else ["s_interact", "s_jump", "s_attack", "ui_accept"]:
			pressed = pressed or Input.is_action_just_pressed(a)
	if s.has("asks"): # only he himself can do it: the picture waits for that button
		pressed = _t > 0.8 and (_alone or Input.is_action_just_pressed(s.asks[0]) or Input.is_action_just_pressed("s_interact"))
		var both: bool = s.asks.size() > 2
		lv.hud.prompt(("[%s]  %s" % s.asks if not both else "[%s]  %s          [%s]  %s" % s.asks) if _t > 0.8 and not pressed else "")
		if both and _t > 0.8 and Input.is_action_just_pressed(s.asks[2]): # nothing moves him; then he is asked once more
			_t = 0.0
			for id in s.get("stays", {}):
				_told(id, s.stays[id])
				if s.stays[id].has("act"):
					(figs[id] as SliceActor).play_action(s.stays[id].act, 1.0, 0.15)
		if pressed:
			_next()
	elif pressed or _t >= float(s.secs):
		_next()


## What he could say next, one under the other; the picture stands still in the meantime.
func _asks_who(s: Dictionary, _dt: float) -> void:
	var opts: Array = s.ask[1].filter(func(o): return not _gone.has(o[1]) and (not String(o[1]).begins_with("!") or s.ask[1].any(func(q): return _gone.has(q[1]))))
	if _box == null:
		_box = SliceTalkBox.new()
		add_child(_box)
		_pick = 0
		_box.choose(opts.map(func(o): return o[0]), 0, s.ask[0])
	var y := Input.get_axis("s_up", "s_down")
	if absf(y) > 0.5 and not _moved:
		_pick = posmod(_pick + (1 if y > 0.0 else -1), opts.size())
		_box.choose(opts.map(func(o): return o[0]), _pick, s.ask[0])
		lv.audio.play("click", -16.0)
	_moved = absf(y) > 0.5
	if _t > 0.5 and (Input.is_action_just_pressed("s_interact") or Input.is_action_just_pressed("s_jump") or Input.is_action_just_pressed("ui_accept")):
		var o: Array = opts[_pick]
		_gone[o[1]] = true
		_to = String(o[1]).trim_prefix("!")
		_box.queue_free()
		_box = null
		_next()


func _acts(id: String, f: Node3D, n: Dictionary, k: float, dt: float) -> void:
	if n.has("go"):
		var secs: float = n.get("over", d.shots[_i].secs)
		var gone := _t - float(n.get("wait", 0.0)) - float(n.get("since", 0.0))
		var q := clampf(gone / secs, 0.0, 1.0)
		if n.get("steps", false):
			var soft: Array = n.get("soft", [0.35, 0.45])
			q = _strode(gone, secs, [soft[0], maxf(float(soft[1]), 0.45)] if n.has("then") and secs > 1.2 else soft) # who stops, slows down first
		elif n.get("ease", true):
			q = smoothstep(0.0, 1.0, q)
		var to := _where(n.go)
		var free: bool = n.go[0] is String or n.go[1] != 0
		if not free and not room and not _even:
			to.y = lv.world.floor_at(Vector3(to.x, _mid.y + 3.0, to.z), 0.0, false).y
		var at: Vector3 = (n.start as Vector3).lerp(to, q)
		if n.has("falls"): # it drops like a weight
			at.y = lerpf(n.start.y, to.y, q * q)
		if n.has("arc"): # a leap: so many metres higher in the middle
			at.y += float(n.arc) * 4.0 * q * (1.0 - q)
		if not free and not n.has("falls") and not room and not _even:
			at.y = lv.world.floor_at(Vector3(at.x, _mid.y + 3.0, at.z), 0.0, false).y
		n.speed = Vector2(at.x - f.global_position.x, at.z - f.global_position.z).length() / maxf(dt, 0.001) if gone < secs else 0.0
		if n.get("steps", false):
			n.way = Vector3(to.x - n.start.x, 0, to.z - n.start.z)
		f.global_position = at
	if f is SliceActor and n.get("steps", false) and n.has("go") and not n.has("back"): # only a step or two away from what he faces is gone backwards
		var round_ := absf(wrapf(atan2(n.way.x, n.way.z) - f.global_rotation.y, -PI, PI))
		n.back = String(n.clip).begins_with("Back") or (n.way as Vector3).length() < 0.9 and round_ > 1.75
		if round_ > 1.0 and not n.back and float(n.get("over", 0.0)) > 1.6: # he turns first and gathers way meanwhile
			n.soft = [0.9, float(n.get("soft", [0.35, 0.45])[1])]
	if f is SliceActor and n.get("steps", false) and float(n.get("speed", 0.0)) > 0.12 and (n.way as Vector3).length() > 0.05 and not n.get("back", false): # nobody walks sideways: he turns to the other one when he is there
		f.global_rotation.y = _turned(f, atan2(n.way.x, n.way.z), maxf(5.0, float(n.get("turns", 5.0))), dt)
		if f is SliceVanara:
			f.facing = f.rotation.y
		n.rounds = absf(wrapf(atan2(n.way.x, n.way.z) - f.global_rotation.y, -PI, PI)) > 0.6 and float(n.speed) < 0.9
	elif n.has("face"):
		_look(f, n.face, float(n.get("turns", 5.0)), dt)
	if n.has("grow"): # he takes his true size
		if not n.has("small"):
			n.small = f.scale.x
		f.scale = Vector3.ONE * lerpf(n.small, float(n.grow), smoothstep(0.0, 1.0, k))
	if f is SliceActor and d.cast[id].has("fallen"): # on his back, as one who has fallen; 0: he rises
		var x_ := f.rotation.x
		if float(n.fallen) < 0.5 or x_ > -1.4:
			x_ = move_toward(x_, -1.45 if float(n.fallen) > 0.5 else 0.0, dt * 0.75)
		f.rotation.x = x_
		if x_ < -1.4 and not n.has("go"):
			_rests(f, lv, float(d.cast[id].get("bed", 0.0)))
	if n.has("lies"): # he topples backwards, stiff as a tree
		var t_ := (_t - float(n.get("wait", 0.0))) / float(n.lies)
		var x := pow(clampf(t_, 0.0, 1.0), 3.0) # slowly at first, then with all his weight
		if t_ > 1.0 and t_ < 1.25: # the ground gives him back a little
			x -= sin((t_ - 1.0) / 0.25 * PI) * 0.035
		f.rotation.x = -x * 1.5
		var lift := maxf(x, 0.0) * 0.1 * f.global_basis.y.length() # he lies on the ground, not in it
		f.position.y += lift - (0.0 if n.has("go") else float(f.get_meta("lift", 0.0)))
		f.set_meta("lift", lift)
	if f is SliceActor:
		var gathers: bool = n.has("go") and _t - float(n.get("since", 0.0)) - float(n.get("wait", 0.0)) < float(n.get("over", d.shots[_i].secs)) * 0.5 ## the first half of a way
		var afoot: bool = n.has("go") and not n.go[0] is String and n.go[1] == 0 and not n.has("arc") and not n.has("falls") and not d.cast[id].has("rides") and absf(f.global_position.y - _where(n.go).y) < 0.5 ## he goes over the ground
		var pose: Array = n.get("pose", [])
		if not pose.is_empty():
			var a: SliceActor = f
			a.stop_action()
			if a is SliceVanara: # he does nothing of his own accord meanwhile
				a._now_and_then = 5.0
			if a.anim.current_animation != pose[0]:
				a.anim.play(pose[0], 0.25, 0.0)
				a._clip = pose[0]
			n.blend = maxf(float(n.get("blend", 0.3)), 0.35) # out of the pose he moves, he does not jump
			a.anim.speed_scale = 1.0
			a.anim.seek(lerpf(pose[1], pose[2], k), false)
		else:
			var clip: String = n.clip
			var rate := float(n.get("rate", 1.0))
			if n.get("steps", false):
				if float(n.get("speed", 0.0)) > 0.03 and (clip.begins_with("Idle") or clip.begins_with("Talk") or clip.begins_with("Hear")): # nobody glides along standing
					clip = "Jog_Fwd" if float(n.speed) > 2.3 else "Walk"
				if n.get("rounds", false) and gathers and clip.begins_with("Walk"): # still turning round: small steps on the spot
					clip = "Idle"
				elif float(n.get("speed", 0.0)) > (0.03 if gathers else 0.32): # as fast as the ground goes by under him
					rate = (f.stride_rate(clip, n.speed) if f is SliceVanara else n.speed / 1.4) * (-1.0 if n.get("back", false) and clip.begins_with("Walk") else 1.0)
				elif n.has("then") and _t > float(n.get("since", 0.0)) + 0.3:
					clip = n.then
					rate = 1.0
					if float(n.get("blend", 0.3)) < 0.3: # meant for the cut at the start, not for his coming to a stand
						n.blend = 0.3
			elif afoot and float(n.get("speed", 0.0)) > 0.9 and f is SliceVanara: # written without "steps": his feet keep pace all the same
				if clip.begins_with("Idle") or clip.begins_with("Talk") or clip.begins_with("Hear"):
					clip = "Jog_Fwd" if float(n.speed) > 2.3 else "Walk"
				if clip in ["Walk", "Walk_Formal", "Jog_Fwd"]:
					rate = f.stride_rate(clip, n.speed)
			var after := _follows(f, clip, n.has("go"))
			if after != "": # not once more from the start: he would get up only to kneel down again
				clip = after
				n.clip = after
				n.blend = 0.35
			clip = heed.clip(id, f, n, clip)
			var was_: String = f._clip
			f.play_clip(clip, float(n.get("blend", 0.0 if _first and _cut else 0.3)), rate) # nobody changes his posture right after a cut
			if _first and _cut and f._clip != was_ and f.anim.has_animation(f._clip) and f.anim.get_animation(f._clip).loop_mode != Animation.LOOP_NONE: # a row of guards does not breathe and look round as one man
				f.anim.seek(fposmod(absi(hash(id)) * 0.0137, f.anim.get_animation(f._clip).length), true)
		var feet: SliceSteps = SliceSteps.on_feet(f.skel) if f is SliceVanara or f == lv.hero else null
		if feet: # who stands or kneels lifts his feet to turn
			var c_: String = n.clip
			feet.hold = not (n.get("steps", false) and not (n.get("rounds", false) and gathers) and float(n.get("speed", 0.0)) > (0.32 if n.has("then") and not gathers else 0.1)) and not (n.has("go") and not n.get("steps", false) and not (afoot and float(n.get("speed", 0.0)) < 0.9)) and not n.has("in_arms") and n.get("kneel", 0) == 0 and float(n.get("fallen", 0.0)) < 0.5 and not n.has("lies") and (n.get("pose", []) as Array).is_empty() \
				and not ["Sit", "Bench", "Leap", "Climb", "Carried", "Jog", "Walk", "Charge", "Fall", "Swim", "Wounded", "Dance", "Drum", "Veena"].any(func(w): return c_.begins_with(w) and not (n.get("steps", false) and n.has("then")))
			if _first and _cut:
				feet.forget()
		var l := SliceLimbs.on(f.skel)
		l.calm = true
		if _first and _cut:
			l.at_once = true
		if n.get("kneel", 0) > 0:
			n.down = move_toward(n.get("down", 0.0 if n.has("slowly") else 1.0), 1.0, dt * (1.4 if n.get("slowly") is bool else 1.0 / maxf(0.3, float(n.get("slowly", 0.7))))) # "slowly": true = 0.7 s, or the seconds it takes
			_kneels(f, smoothstep(0.0, 1.0, n.down))
		else:
			l.sink = move_toward(l.sink, float(n.get("sink", 0.0)), 9.0 if _first and _cut and float(n.get("sink", 0.0)) == 0.0 else dt * 0.8) # who knelt before the cut stands after it
		var folded := _folds(id, n)
		l.bend = move_toward(l.bend, minf(float(n.get("bend", 0.0)), 0.2 if folded else 9.0), dt * 0.8)
		l.look_up = move_toward(l.look_up, float(n.get("raise", 0.0)), dt)
		if n.get("hands") is String:
			n.hands = _grips(String(n.hands).get_slice(":", 0), String(n.hands).get_slice(":", 1))
		for side in n.get("hands", {}):
			if n.hands[side] is Dictionary: # he takes hold of something
				var o: Dictionary = n.hands[side]
				var own := Basis(Vector3.UP, f.global_rotation.y)
				var dir := func(what: String) -> Vector3:
					return own * Vector3(o[what][0], o[what][1], o[what][2]) if o.has(what) else Vector3.ZERO
				l.aim("hand." + side, _where(o.at), float(o.get("firm", 1.0)), dir.call("pole"), dir.call("skin"), dir.call("along"), float(o.get("grab", 0.5)))
				continue
			if folded: # palm to palm before his face, the elbows low, so that everybody sees what he means
				var own := Basis(Vector3.UP, f.global_rotation.y)
				var out := Vector3(1.0 if side == "L" else -1.0, 0, 0)
				var palm := _bone(id, "DEF-head") + own * (out * 0.012 + Vector3(0, -0.03, 0.25)) * f.global_basis.y.length()
				l.aim("hand." + side, palm, 1.0, own * (out * 0.8 + Vector3.DOWN), own * out, own * Vector3(0, 1.0, 0.25), 0.05)
				continue
			var to := _where(n.hands[side])
			if n.get("kneel", 0) > 0: # one who kneels folds his hands before his face at most, never over his head
				to.y = minf(to.y, _bone(id, "DEF-head").y + 0.04 * f.global_basis.y.length())
			if float(n.get("reach", 0.0)) > 0.0: # the hand travels there, it is not there at once
				var key: String = id + side
				var was: Vector3 = _reach.get(key, _bone(id, "DEF-hand." + side))
				to = was.lerp(to, 1.0 - exp(-dt * 3.0 / float(n.reach)))
				_reach[key] = to
			l.aim("hand." + side, to, 1.0)
		if n.get("hands", {}).is_empty():
			_bears(id, f, String(n.clip), l)
		if SliceFace.of(f.skel):
			SliceFace.of(f.skel).mood = float(n.get("mood", 0.0))
			SliceFace.of(f.skel).shut = n.get("shut", String(n.clip).ends_with("_Sleep"))
		if f is SliceVanara: # she lies in his arms ("clip" of the one who is carried: Borne)
			f.bears = figs.get(n.get("bears", ""))
		var look: SliceLookMod = f.eyes if f is SliceVanara else _his_eyes if f == lv.hero else null
		if look:
			var e: Variant = n.get("eyes")
			look.at = (_where(e) if e is Array else _bone(e, "DEF-head") + Vector3.UP * 0.02 if figs[e] is SliceActor else (figs[e] as Node3D).global_position) if e != null else heed.eyes(id, n)
			if e != null: # and what he shoots at
				f.skel.set_meta("aim_at", look.at)
			look.pace = float(n.get("gaze", 4.2))
			if _first and _cut:
				look.snap()
			look.speaks = heed.speaks(id)
	elif n.get("draw", -1) is String: # an arrow on somebody's string
		var who: SliceActor = figs[n.draw]
		var sk := who.skel
		var archer := PolyArcher.of(sk)
		if archer and archer.busy > 0.0: # it lies where his own arrow would lie
			archer.other = true
			f.global_transform = Transform3D(Basis.looking_at(-archer.way, Vector3.UP if absf(archer.way.y) < 0.99 else Vector3.RIGHT), archer.from)
			return
		var r := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("DEF-hand.R")).origin
		var b := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("DEF-hand.L")).origin
		if r.distance_to(b) > 0.1:
			f.global_transform = Transform3D(Basis.looking_at(r - b, Vector3.UP), r)
	if n.get("in_hands") != null and n.has("in_hands"):
		_carried(f, n, dt)
	if n.get("in_arms") != null and n.has("in_arms"):
		var c_: Node3D = figs[n.in_arms]
		var up_ := c_.global_basis.y.length()
		var b_ := Basis(Vector3.UP, c_.global_rotation.y)
		var mid_ := (_bone(n.in_arms, "DEF-hand.L") + _bone(n.in_arms, "DEF-hand.R")) * 0.5
		var long: float = f.skel.get_bone_global_rest(f.skel.find_bone("DEF-hips")).origin.y * f.skel.global_basis.y.length()
		# on his back, his head at the bearer's left elbow
		f.global_transform = Transform3D((b_ * Basis(Vector3.UP, -PI / 2) * Basis(Vector3.RIGHT, -PI / 2)).scaled(f.scale), mid_ + b_ * Vector3(-long - 0.12 * up_, 0.10 * up_, -0.04 * up_))
	if n.has("tip") and n.get("in_hands") == null: # a thing that lies there
		f.rotation = Vector3(deg_to_rad(float(n.tip)), f.rotation.y, 0)
	if n.get("worn") != null and n.has("worn"): # it moves with this bone, turned as he is: [id, bone, x, up, z, turn, tip]
		var w_: Array = n.worn
		var sk_: Skeleton3D = figs[w_[0]].skel
		var i_ := sk_.find_bone(w_[1])
		_bone(w_[0], w_[1]) # so that it is there
		var at_ := sk_.get_node("At_" + String(w_[1]).validate_node_name()) as BoneAttachment3D
		var b_ := (at_.global_basis.orthonormalized() * sk_.get_bone_global_rest(i_).basis.orthonormalized().inverse()).orthonormalized()
		var up_ := sk_.global_basis.y.length()
		f.global_transform = Transform3D((b_ * Basis.from_euler(Vector3(deg_to_rad(float(w_[6]) if w_.size() > 6 else 0.0), deg_to_rad(float(w_[5]) if w_.size() > 5 else 0.0), 0))).scaled(Vector3.ONE * float(d.cast[id].get("size", 1.0))), at_.global_position + b_ * Vector3(w_[2], w_[3], w_[4]) * up_)
	if n.get("fist") != null: # his fingers are closed round it, as round a weapon: [id, "R"]
		var fs: Skeleton3D = figs[n.fist[0]].skel
		if not fs.has_meta("fist" + n.fist[1]):
			var mark := Node3D.new()
			SliceRakshasa.hold(fs, mark, n.fist[1], 1.0)
			fs.set_meta("fist" + n.fist[1], mark)
		var g_: Transform3D = (fs.get_meta("fist" + n.fist[1]) as Node3D).global_transform
		f.global_transform = Transform3D(g_.basis.orthonormalized().scaled(Vector3.ONE * float(d.cast[id].get("size", 1.0))), g_.origin)
	if n.has("on"): # worn: so far down the upper arm, 0 the shoulder, 1 the elbow
		var o: Array = n.on
		var top := _bone(o[0], "DEF-upper_arm." + o[1])
		var low := _bone(o[0], "DEF-forearm." + o[1])
		var along := (top - low).normalized()
		var out := (figs[o[0]] as Node3D).global_transform.basis.x * (1.0 if o[1] == "L" else -1.0)
		out = (out - along * out.dot(along)).normalized()
		f.global_transform = Transform3D(Basis(along.cross(out), along, out).scaled(Vector3.ONE * float(n.get("size", 1.0))), top.lerp(low, o[2]))
	if n.has("glow"):
		var g: float = lerpf(n.glow[0], n.glow[1], k)
		var gl := f.get_node_or_null("Glow") as Node3D
		if gl:
			gl.scale = Vector3.ONE * maxf(g, 0.01) * (1.0 + 0.06 * sin(_t * 23.0))
			(f.get_node("Light") as OmniLight3D).light_energy = 1.5 * g


# ------------------------------------------------------------------ what is seen and heard besides
func _effect(f: Array) -> void:
	var at := _where(f[2]) if f.size() > 2 and f[2] is Array else _mid
	var much: float = f[3] if f.size() > 3 else 1.0
	match f[1]:
		"flash":
			_veil.set_meta("white", much)
		"quake":
			lv.kick(much)
			lv.ground_impact(at, much * 2.0)
			lv.audio.play("slam", -2.0)
		"clash": # two arrows meet in the air: [secs, "clash", from, strength, to]
			var to := _where(f[4])
			var mid := (at + to) * 0.5 + Vector3(randf_range(-1, 1), randf_range(-0.4, 0.9), randf_range(-1, 1))
			SliceGifts.streak(self, at, mid, 0.07, Color(1.0, 0.85, 0.5, 0.9), 0.35)
			SliceGifts.streak(self, to, mid, 0.07, Color(1.0, 0.25, 0.1, 0.9), 0.35)
			SliceFx.burst(self, mid, "sparks", Vector3.UP, much * 1.6)
			lv.kick(0.12 * much)
			lv.audio.play("hit%d" % randi_range(0, 2), -6.0)
		"shaft": # light out of the sky: [secs, "shaft", place, width, colour]
			var c: Color = f[4] if f.size() > 4 and f[4] != null else Color(1.0, 0.86, 0.55)
			var secs: float = d.shots[_i].secs - f[0]
			SliceGodFx.daylight(self, at, much, c, secs)
			_shine(at + Vector3(0, 3.2, 0), c, 4.0, 8.0, secs)
			for i in int(secs * 5.0): # motes that hang in it
				SliceBits.of(lv).throw("puff", 1, at + Vector3(randf_range(-0.5, 0.5) * much, randf_range(0.3, 4.5), randf_range(-0.5, 0.5) * much), {"dir": Vector3.DOWN, "spread": 60.0, "speed": [0.05, 0.2], "fall": 0.0, "life": [secs * 0.6, secs], "size": [0.02, 0.045], "colours": [c.lightened(0.5)]})
		"lamp": # a light in his hands
			SliceGodFx.glow(self, at, 0.9 * much, f[4], 2.6)
			_shine(at, f[4], 2.2 * much, 3.5, 3.0)
		"hills": # fires answer from hill to hill: [secs, "hills", [0, 0, 0], how many, over how many seconds]
			_answer(int(f[3]), float(f[4]) if f.size() > 4 else 5.0)
		"splash": # water thrown up; on the sea, wherever the place lies
			if lv.height_at(at.x, at.z) < SliceCountry.WATER:
				at.y = SliceCountry.WATER
			SliceFx.splash(lv, at, much)
			lv.audio.play_at("slam", at, -8.0, 1.5)
		"petals":
			_rain_of_flowers()
		"strike": # Indra, without a sound: [secs, "strike", place]
			SliceWonder.bolt(lv, at, much)
		"held_bolt": # lightning stays in what he holds: [secs, "held_bolt", id]
			var w_: Node3D = figs[f[2]].get_meta("bow")
			var box: AABB = (w_ as MeshInstance3D).mesh.get_aabb()
			var long := box.get_longest_axis_index()
			var tip := box.get_center()
			tip[long] = box.position[long] if absf(box.position[long]) > absf(box.end[long]) else box.end[long]
			tip[long] *= 0.86
			_bolt = SliceWonder.held_bolt(lv, w_, tip)
		"bolt_out":
			if is_instance_valid(_bolt):
				_bolt.end()
		"rain": # a cloud over this place, until the scene ends or "dry": [secs, "rain", place, how wide]
			_rain = SliceWonder.cloud(lv, at, much)
			_made.append(_rain)
		"dry":
			if is_instance_valid(_rain):
				_made.erase(_rain)
				_rain.end()
		"green": # the land comes alive again: [secs, "green", place, how wide]
			SliceLife.of(lv).wake(at, much)
		"splash": # somebody falls into water, or beats it: [secs, "splash", place, strength]
			SliceWaterWork.splash(lv, at, much)
		"rings": # rings run out over the water: [secs, "rings", place, how wide]
			SliceWaterWork.ring(self, at, much)
		_:
			if f[1].begins_with("god:"): # a god's gift comes, grows or goes home (gift_light.gd): [secs, "god:come", place, 1, "vayu"]
				_god(f, at)
			elif f[1].begins_with("extra:"):
				for x in lv.extras:
					if x.id == f[1].get_slice(":", 1):
						x.cue(f[1].get_slice(":", 2), at, self)
			elif f[1].begins_with("sound:"):
				lv.audio.tone(f[1].get_slice(":", 1), f[2] if f.size() > 2 and not f[2] is Array else -4.0, f[3] if f.size() > 3 else 1.0)
			else:
				SliceFx.burst(self, at, f[1], Vector3.UP, much)


## place for "god:home" is where the gift goes to; it leaves from his mace.
func _god(f: Array, at: Vector3) -> void:
	var left: float = d.shots[_i].secs - f[0]
	match String(f[1]).get_slice(":", 1):
		"grow":
			SliceGiftLight.grow(lv, f[4])
		"home":
			SliceGiftLight.home(lv, f[4], lv.hero.arsenal.hot_end(), at, minf(left, 4.0))
		_:
			SliceGiftLight.come(lv, f[4], at, maxf(left, 2.5))


## A light that swells and goes.
func _shine(at: Vector3, c: Color, bright: float, far: float, secs: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = 0.0
	l.omni_range = far
	add_child(l)
	l.global_position = at
	var w := l.create_tween()
	w.tween_property(l, "light_energy", bright, secs * 0.25)
	w.tween_property(l, "light_energy", 0.0, secs * 0.75).set_ease(Tween.EASE_IN)
	w.tween_callback(l.queue_free)


## From hill to hill another fire is lit, the near ones first, wherever the camera
## can see the land.
func _answer(many: int, secs: float) -> void:
	var cam := lv.get_viewport().get_camera_3d()
	var eye := cam.global_position
	var ahead := -cam.global_basis.z
	var mid := atan2(ahead.x, ahead.z)
	var wide := deg_to_rad(cam.fov) * 0.85 # the picture is broader than it is high
	var rng := RandomNumberGenerator.new()
	rng.seed = 108
	var spots: Array[Vector3] = []
	for i in many:
		var a := mid + lerpf(-wide, wide, (i + rng.randf_range(0.15, 0.85)) / many)
		var seen: Array[Vector3] = []
		var high := -INF
		for k in 48: # outwards from here: what lies behind a ridge is not seen
			var far := 34.0 + k * 8.0
			var p := eye + Vector3(sin(a), 0, cos(a)) * far
			p.y = lv.height_at(p.x, p.z) if lv.world.x0 < p.x and p.x < lv.world.x0 + lv.world.wide and lv.world.z0 < p.z and p.z < lv.world.z0 + lv.world.deep else lv.world.country.lie(p.x, p.z)
			var up := (p.y + 6.0 - eye.y) / far
			if up > high + 0.004:
				high = up
				if p.y > lv.world.country.WATER + 2.0:
					seen.append(p)
		if not seen.is_empty():
			spots.append(seen[seen.size() - 1 - rng.randi() % mini(3, seen.size())])
	spots.sort_custom(func(a, b): return a.distance_squared_to(eye) < b.distance_squared_to(eye))
	for i in spots.size():
		var far := spots[i].distance_to(eye)
		var w := create_tween()
		w.tween_interval(secs * i / maxf(spots.size(), 1.0))
		w.tween_callback(func() -> void:
			if not on:
				return
			var fire := hill_fire(far)
			add_child(fire)
			fire.global_position = spots[i] + Vector3(0, 4.5, 0) # among the tops of the trees
			lv.audio.tone("ignite", -16.0 - far * 0.03, 0.8))


## A fire on a far hill with its glow (warm.gd shows one while the level loads).
static func hill_fire(far: float) -> Node3D:
	var fire := SliceFx.fire(2.4 + far * 0.018, false)
	var halo := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE * (6.0 + far * 0.085)
	halo.mesh = q
	var gold := SliceFx.billboard_mat(_soft(), true, Color(2.6, 1.35, 0.42, 0.9))
	gold.disable_fog = true # a fire is seen through the haze of a night
	halo.material_override = gold
	for g in fire.get_children():
		if g is GPUParticles3D and g.draw_pass_1.material is BaseMaterial3D:
			g.draw_pass_1.material.disable_fog = true
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fire.add_child(halo)
	return fire


static func _soft() -> GradientTexture2D:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(0.42, 0.42, 0.42, 0.42), Color(0.1, 0.1, 0.1, 0.1), Color(0, 0, 0, 0)])
	g.offsets = PackedFloat32Array([0.0, 0.07, 0.35, 1.0])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t


## The gods rain flowers on those who have done well.
func _rain_of_flowers() -> void:
	if _petals:
		return
	_petals = CPUParticles3D.new()
	_petals.amount = 260
	_petals.lifetime = 6.0
	_petals.preprocess = 3.0
	_petals.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_petals.emission_box_extents = Vector3(12, 1.5, 12)
	_petals.direction = Vector3.DOWN
	_petals.spread = 25.0
	_petals.gravity = Vector3(0.15, -0.35, 0.1)
	_petals.initial_velocity_min = 0.5
	_petals.initial_velocity_max = 1.3
	_petals.angular_velocity_min = -160.0
	_petals.angular_velocity_max = 160.0
	_petals.angle_max = 360.0
	_petals.scale_amount_min = 0.6
	_petals.scale_amount_max = 1.3
	_petals.particle_flag_rotate_y = true
	var q := QuadMesh.new()
	q.size = Vector2(0.075, 0.11)
	var m := SliceFx.billboard_mat(SliceFx.leaf_tex(), false)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	q.material = m
	_petals.mesh = q
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
	g.colors = PackedColorArray([Color(1.0, 0.55, 0.12), Color(1.0, 0.8, 0.25), Color(0.95, 0.35, 0.4), Color(1.0, 0.95, 0.85)])
	_petals.color_initial_ramp = g
	add_child(_petals)
	_made.append(_petals)


func _curtain() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 0
	add_child(_layer)
	for i in 2:
		var b := ColorRect.new()
		b.color = Color.BLACK
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.set_anchors_preset(Control.PRESET_TOP_WIDE if i == 0 else Control.PRESET_BOTTOM_WIDE)
		_layer.add_child(b)
		b.anchor_bottom = 0.09 if i == 0 else 1.0
		b.anchor_top = 0.0 if i == 0 else 0.85 # room for a name and two lines, so that the words stand on black
		b.offset_top = 0
		b.offset_bottom = 0
		b.modulate.a = 0.0
		_bars.append(b)
	_veil = ColorRect.new()
	_veil.color = Color(0, 0, 0, 0)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(_veil)


func _close() -> void:
	_i = d.shots.size() - 1
	if d.get("goes_on", false): # another scene follows at once: no look at the play in between
		on = false
		_clear()
		over.emit()
		queue_free()
		return
	_ending = 0.0


## Everything as it was, and he on his own feet.
func _clear() -> void:
	Engine.time_scale = 1.0
	for x in lv.extras:
		if x.has_method("aside"):
			x.aside(false)
	if room:
		lv.cam.environment = null
		lv.cam.far = _far
		lv.weather._air.shut = false
	for n in _made:
		if is_instance_valid(n):
			n.queue_free()
	_made.clear()
	for n in _hidden:
		if is_instance_valid(n):
			n.visible = true
	_hidden.clear()
	if is_instance_valid(_bolt):
		_bolt.end()
	lv.hud.prompt("")
	if lv.events:
		lv.events.hush(false)
	for x in _still:
		if is_instance_valid(x):
			x.process_mode = Node.PROCESS_MODE_INHERIT
	_still.clear()
	var h := lv.hero
	SliceLimbs.on(h.skel).rest()
	SliceLimbs.on(h.skel).calm = false
	if h.skel.has_node("Steps"): # on his own feet again
		h.skel.get_node("Steps").free()
	if is_instance_valid(_his_eyes):
		_his_eyes.free()
	h.rotation.x = 0.0
	h.mounted = false
	h.input_enabled = true
	h.invuln = maxf(h.invuln, 1.5) # whoever stood by gives him time to look round
	h._hands_free(false)
	if h.shadow:
		h.shadow.visible = true
	h.position = lv.world.collide(h.position if d.cast.has(lv.hero.me.who) else _spot, 0.5).p
	h.mover.place(h.position)
	lv.hud.scene(false)
	lv.hud.say("", "", 0.0)
	if not lv.weather.hold.is_empty(): # the sky it ended with stays, if the level has nothing against it
		lv.weather.hold = []
	lv.snap_camera()
	figs.clear()
	for b in _bars:
		b.visible = false


## In the dark there is nothing to steer and no sign to read.
func _only_words(yes: bool) -> void:
	for n in [lv.hud.board, lv.hud.front, lv.hud.coach]:
		n.visible = not yes
	lv.hero.input_enabled = not yes


func _exit_tree() -> void:
	if stays_dark and _ending > 0.0 and is_instance_valid(lv) and is_instance_valid(lv.hud):
		_only_words(false)


## Cut short: the level is left, or he begins again.
func stop() -> void:
	if on and _ending < (2.2 if stays_dark else 0.6):
		_clear()
	on = false
	queue_free()
