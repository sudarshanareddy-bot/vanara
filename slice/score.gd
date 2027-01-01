class_name SliceScore
extends Node
## The music: looks at what happens in the level, chooses a piece from
## slice/music.json and passes softly from one to the next. Calm pieces are
## heard once and then leave room for the land; great moments are silent.
##   om: a lamp is lit, he rests at one, or a level is done: the Om sounds once.

const DIR := "res://slice/assets/music/"
const DRUMS := ["battle", "wild", "war"] ## two layers each: the fight, and what a boss adds
const LOOPS := ["battle", "wild", "war", "near", "wild_near", "foot", "tabla"] ## these go on until something changes; the others end and wait
const ONCE := ["om", "foot_end"]
const NEAR := 32.0 ## metres: guards who have not seen him yet
const LINGERS := 5.0 ## seconds the drums go on after the last foe

static var _book := {}
var lv: SliceLevel
var fighting := false
var piece := "" ## the one that is wanted now
var on: Array[Dictionary] = [] ## {name, player, sync, k, wish, layers}: all that can be heard, the newest last
var _fight_t := 0.0
var _wait := 6.0 ## a calm piece does not begin before this has run out
var _om_t := 0.0
var _lamp := Vector3.INF
var _foot: SliceTask ## the foot is planted
var _foot_end := 0.0
var _duck := 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if _book.is_empty():
		_book = JSON.parse_string(FileAccess.get_file_as_string("res://slice/music.json"))


## All pieces a level may need, before it begins.
func fetch() -> void:
	for n: String in ["om", "rest", _rule("near"), _rule("calm"), _rule("fight"), _rule("boss")].map(_real):
		if n != "":
			_stream(n)


func om(lamp := Vector3.INF) -> void:
	_om_t = 17.5
	_lamp = lamp


## The title covers the land: no drum goes on behind it.
func hush() -> void:
	fighting = false
	_fight_t = 0.0


## The level goes away: what sounds fades out behind the dark screen.
func leave(to: Node) -> void:
	set_process(false)
	for e in on:
		var p: AudioStreamPlayer = e.player
		var at := p.get_playback_position()
		p.reparent(to)
		if not p.playing:
			p.play(at)
		var tw := p.create_tween()
		tw.tween_property(p, "volume_db", -60.0, 1.2)
		tw.tween_callback(p.queue_free)
	on.clear()


func _rule(what: String) -> String:
	var d: Dictionary = lv.plan.d if lv and lv.plan else {}
	var realm = d.get("realm", "")
	if realm is Dictionary:
		realm = realm.get("kind", "")
	for place: Dictionary in [_book.levels.get(d.get("id", ""), {}), _book.realms.get(realm if realm else "", {}), _book.always]:
		if place.has(what):
			return place[what]
	return ""


## A piece that still waits for its real instruments is silence, or another.
func _real(n: String) -> String:
	return _book.instead.get(n, "") if n in _book.off else n


## What should be heard now?
func wish() -> String:
	return _real(_place())


func _place() -> String:
	if lv == null or lv.plan == null:
		return ""
	if lv.mode == "title":
		return _rule("title")
	if lv.mode == "done":
		return "om" if _om_t > 0.0 else "rest"
	if lv.mode != "play":
		return ""
	var foot := _task("SliceFoot")
	if foot:
		_foot = foot
		return "foot"
	if _foot: # the last of them has let go, or he has slid
		_foot_end = 8.5 if _foot.done else 0.0
		_foot = null
	if _foot_end > 0.0:
		return "foot_end"
	if lv.hero.dead or lv.in_scene() or lv.hud._in_scene:
		return ""
	if not lv.story.talk.is_empty():
		return _words()
	if _fight_t > 0.0:
		return _rule("boss") if _boss() else _rule("fight")
	if _om_t > 0.0:
		return "om"
	if _task("SliceChase"):
		return "tabla"
	if _guards_near():
		return _rule("near")
	if _lamp != Vector3.INF:
		if lv.hero.position.distance_to(_lamp) < 9.0:
			return "rest"
		_lamp = Vector3.INF
	return _rule("calm")


func _boss() -> bool:
	return lv.boss_started and is_instance_valid(lv.boss) and not lv.boss.dead


func _task(kind: String) -> SliceTask:
	for m in lv.missions:
		if is_instance_valid(m) and m.get_script().get_global_name() == kind and not m.done and (m.get("_on") if kind == "SliceFoot" else m.entered and not m.waits()):
			return m
	return null


func _guards_near() -> bool:
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and d.state in ["guard", "suspect", "return"] and d.position.distance_to(lv.hero.position) < NEAR:
			return true
	return false


## While people speak: Rama has his own quiet, Ravana his own dark; for all
## others the piece of the place goes on, far back, and no drum is heard.
func _words() -> String:
	var who := [lv.story.talk.get("who", "")]
	for l in lv.story.talk.get("lines", []):
		who.append(l[0])
	if "rama" in who:
		return "rama"
	if "ravana" in who:
		return "ravana"
	var calm := _rule("calm")
	return calm if calm != "tabla" else ""


func _stream(n: String) -> AudioStream:
	var s: AudioStream = load(DIR + n + ".ogg") if not _book.layers.has(n) else null
	if s:
		(s as AudioStreamOggVorbis).loop = n in LOOPS
		return s
	var y := AudioStreamSynchronized.new()
	y.stream_count = _book.layers[n].size()
	for i in y.stream_count:
		var part: AudioStreamOggVorbis = load(DIR + _book.layers[n][i] + ".ogg")
		part.loop = true
		y.set_sync_stream(i, part)
		y.set_sync_stream_volume(i, 0.0 if i == 0 else -60.0)
	return y


## How loud each layer of a piece should be, 0 to 1.
func _layers(n: String) -> Array:
	if n in DRUMS:
		return [1.0, 1.0 if _boss() else 0.0]
	if n == "foot":
		var f := _task("SliceFoot")
		var r: float = f._round / maxf(1.0, f.d.rounds.size() - 1.0) * 3.0 if f else 3.0
		return [1.0, clampf(ceilf(r), 0.0, 1.0), clampf(ceilf(r) - 1.0, 0.0, 1.0), clampf(ceilf(r) - 2.0, 0.0, 1.0)]
	return []


func _begin(n: String) -> void:
	for e in on: # it was only just fading: it comes back where it was
		if e.name == n and not n in ONCE:
			on.erase(e)
			on.append(e)
			return
	var p := AudioStreamPlayer.new()
	p.bus = "Music"
	p.stream = _stream(n)
	p.volume_db = -60.0
	add_child(p)
	p.play()
	var l := _layers(n)
	on.append({"name": n, "player": p, "k": 0.0, "layers": l})
	for i in l.size():
		p.stream.set_sync_stream_volume(i, linear_to_db(maxf(l[i], 0.001)))


func _process(dt: float) -> void:
	dt = minf(dt / maxf(Engine.time_scale, 0.01), 0.1) if not get_tree().paused else minf(dt, 0.1)
	var still := get_tree().paused and lv and lv.mode == "play"
	if not still:
		_fight_t = LINGERS if fighting else maxf(0.0, _fight_t - dt)
		_om_t = maxf(0.0, _om_t - dt)
		_foot_end = maxf(0.0, _foot_end - dt)
		var w := wish()
		if w != piece:
			if piece in DRUMS or piece in ["foot_end", "tabla"]:
				_wait = 8.0 # a breath after the drums
			piece = w
			if w in LOOPS or w in ONCE or w in ["rest", "rama", "ravana"] or lv.mode == "title":
				_wait = 0.0
		_wait -= dt
		if piece != "" and _wait <= 0.0 and (on.is_empty() or on[-1].name != piece):
			_begin(piece)
	var quiet := 0.35 if still or (lv and lv.mode == "play" and not lv.story.talk.is_empty() and not piece in ["rama", "ravana"]) else 1.0
	_duck = move_toward(_duck, quiet, dt * 1.5)
	for e in on.duplicate():
		var p: AudioStreamPlayer = e.player
		var wanted: bool = e.name == piece and e == on[-1]
		var quick: bool = e.name in DRUMS or e.name in ["foot", "tabla", "foot_end", "om"]
		e.k = move_toward(e.k, 1.0 if wanted else 0.0, dt * ((4.0 if quick else 0.4) if wanted else (0.8 if piece in LOOPS or piece in ONCE else 0.35)))
		p.volume_db = linear_to_db(maxf(e.k * e.k * _duck, 0.001))
		if wanted:
			var l := _layers(e.name)
			for i in l.size():
				e.layers[i] = move_toward(e.layers[i], l[i], dt * 0.7)
				p.stream.set_sync_stream_volume(i, linear_to_db(maxf(e.layers[i], 0.001)))
		if (e.k <= 0.0 and not wanted) or not p.playing:
			if wanted and not p.playing: # heard to its end
				_wait = _book.again
			on.erase(e)
			p.queue_free()
