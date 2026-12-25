class_name SliceAudio
extends Node
## Sound for the dark slice: music bed that swaps to war drums in combat,
## ambience loops and a pool of one-shot players (2D and 3D).

const DIR := "res://slice/assets/audio/"
var _cache := {}
static var _fetched: Array[Resource] = []
var _pool: Array[AudioStreamPlayer] = []
var _pool3d: Array[AudioStreamPlayer3D] = []
var drone: AudioStreamPlayer
var combat: AudioStreamPlayer
var wind: AudioStreamPlayer
var combat_level := 0.0
var _target := 0.0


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
	drone = _loop_player("drone", "Music", -6.0)
	combat = _loop_player("combat", "Music", -60.0)
	wind = _loop_player("wind", "Effects", -14.0)


## Every sound is fetched before the level begins, not at the first blow.
func fetch() -> void:
	if _fetched.is_empty():
		for f in ResourceLoader.list_directory(DIR):
			if f.ends_with(".wav"):
				_fetched.append(load(DIR + f))


func stream(n: String, loop := false) -> AudioStream:
	if _cache.has(n):
		return _cache[n]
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
			p.stream = stream(n)
			p.volume_db = db
			p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
			p.play()
			return


## At just this pitch: for bells that climb a scale.
func tone(n: String, db: float, pitch: float) -> void:
	for p in _pool:
		if not p.playing:
			p.stream = stream(n)
			p.volume_db = db
			p.pitch_scale = pitch
			p.play()
			return


func play_at(n: String, pos: Vector3, db := 0.0, pitch := 1.0) -> void:
	for p in _pool3d:
		if not p.playing:
			p.stream = stream(n)
			p.volume_db = db
			p.pitch_scale = pitch * (1.0 + randf_range(-0.08, 0.08))
			p.global_position = pos
			p.play()
			return


func set_combat(on: bool) -> void:
	_target = 1.0 if on else 0.0


func _process(dt: float) -> void:
	combat_level = move_toward(combat_level, _target, dt * (0.6 if _target > combat_level else 0.25))
	combat.volume_db = linear_to_db(maxf(combat_level, 0.001)) - 4.0
	drone.volume_db = linear_to_db(maxf(1.0 - combat_level * 0.6, 0.001)) - 6.0
