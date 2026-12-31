class_name SliceAudio
extends Node
## Sound for the dark slice: ambience loops and a pool of one-shot players (2D
## and 3D). The music is chosen by score.gd.

const DIR := "res://slice/assets/audio/"
var _cache := {}
var _takes := {}
static var _fetched: Array[Resource] = []
var _pool: Array[AudioStreamPlayer] = []
var _pool3d: Array[AudioStreamPlayer3D] = []
var wind: AudioStreamPlayer
var score: SliceScore


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 12:
		var p := AudioStreamPlayer.new()
		p.bus = "Effects"
		add_child(p)
		_pool.append(p)
	for i in 16:
		var p := AudioStreamPlayer3D.new()
		p.bus = "Effects"
		p.unit_size = 8.0
		p.max_distance = 45.0
		add_child(p)
		_pool3d.append(p)
	score = SliceScore.new()
	score.lv = get_parent() as SliceLevel
	add_child(score)
	wind = _loop_player("wind", "Effects", -14.0)


## Every sound is fetched before the level begins, not at the first blow.
func fetch() -> void:
	score.fetch()
	if _fetched.is_empty():
		for f in ResourceLoader.list_directory(DIR):
			if f.ends_with(".wav"):
				_fetched.append(load(DIR + f))


## One of the takes of a sound: growl0, growl0_b, growl0_c.
func take(n: String) -> AudioStream:
	if not _takes.has(n):
		_takes[n] = [n]
		for more in ["_b", "_c"]:
			if ResourceLoader.exists(DIR + n + more + ".wav"):
				_takes[n].append(n + more)
	return stream(_takes[n].pick_random())


func stream(n: String, loop := false) -> AudioStream:
	if _cache.has(n):
		return _cache[n]
	if not ResourceLoader.exists(DIR + n + ".wav"): # words for sounds nobody has recorded yet
		n = {"thunder": "bolt", "whoosh": "swing1", "drum": "wardrum", "splash": "step", "drone": "wind"}.get(n, "click")
	var s: AudioStream = load(DIR + n + ".wav")
	if loop and s is AudioStreamWAV:
		s = s.duplicate()
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = int(s.get_length() * s.mix_rate)
	_cache[n] = s
	return s


func _loop_player(n: String, bus: String, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream(n, true)
	p.bus = bus
	p.volume_db = db
	add_child(p)
	p.play()
	return p


## A positional loop (fire crackle) attached to a node.
func attach_loop(parent: Node3D, n: String, db := -6.0) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = stream(n, true)
	p.bus = "Effects"
	p.volume_db = db
	p.unit_size = 4.0
	p.max_distance = 22.0
	parent.add_child(p)
	p.play(randf() * 4.0)
	return p


func play(n: String, db := 0.0, pitch_jitter := 0.08) -> void:
	for p in _pool:
		if not p.playing:
			p.stream = take(n)
			p.volume_db = db
			p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
			p.play()
			return


## At just this pitch: for bells that climb a scale.
func tone(n: String, db: float, pitch: float) -> void:
	for p in _pool:
		if not p.playing:
			p.stream = take(n)
			p.volume_db = db
			p.pitch_scale = pitch
			p.play()
			return


func play_at(n: String, pos: Vector3, db := 0.0, pitch := 1.0) -> void:
	for p in _pool3d:
		if not p.playing:
			p.stream = take(n)
			p.volume_db = db
			p.pitch_scale = pitch * (1.0 + randf_range(-0.08, 0.08))
			p.global_position = pos
			p.play()
			return


func set_combat(on: bool) -> void:
	score.fighting = on
