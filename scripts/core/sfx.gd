extends Node
## Tiny built-in sound maker (autoload "Sfx"). Every sound is made from
## simple tones and noise, so there are no audio files yet. To use a real
## recording instead, drop a .wav or .ogg named after the sound (for example
## "hit.ogg") into the sounds/ folder of the project.

const RATE := 22050
var _cache := {}
var _players: Array[AudioStreamPlayer] = []

## name: [frequency, seconds, wave, volume, slide]
const SOUNDS := {
	"step": [180.0, 0.05, "noise", 0.12, 0.0],
	"jump": [320.0, 0.16, "tri", 0.25, 260.0],
	"swing": [500.0, 0.1, "noise", 0.18, -300.0],
	"hit": [140.0, 0.14, "noise", 0.35, -60.0],
	"hurt": [220.0, 0.25, "saw", 0.25, -120.0],
	"pickup": [660.0, 0.18, "tri", 0.25, 330.0],
	"bhakti": [523.0, 0.5, "sine", 0.22, 262.0],
	"talk": [300.0, 0.06, "tri", 0.15, 40.0],
	"thud": [90.0, 0.25, "noise", 0.4, -40.0],
	"splash": [400.0, 0.3, "noise", 0.25, -300.0],
	"boss": [70.0, 0.9, "saw", 0.3, -20.0],
	"win": [392.0, 0.7, "sine", 0.3, 400.0],
	"power": [260.0, 0.45, "sine", 0.3, 520.0],
	"thunder": [60.0, 0.8, "noise", 0.5, -20.0],
	"snare": [700.0, 0.2, "saw", 0.2, -500.0],
	"click": [900.0, 0.04, "tri", 0.15, 0.0],
}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)


func play(sound: String, pitch: float = 1.0) -> void:
	if not Game.progress.get("settings", {}).get("sound", true):
		return
	var s: AudioStream = _sound(sound)
	if s == null:
		return
	for p in _players:
		if not p.playing:
			p.stream = s
			p.pitch_scale = pitch * randf_range(0.94, 1.06)
			p.volume_db = linear_to_db(float(Game.progress.get("settings", {}).get("volume", 0.8)))
			p.play()
			return


func _sound(sound: String) -> AudioStream:
	if _cache.has(sound):
		return _cache[sound]
	var s: AudioStream = null
	for ext in ["ogg", "wav"]:
		var path := "res://sounds/%s.%s" % [sound, ext]
		if ResourceLoader.exists(path):
			s = load(path)
			break
	if s == null and SOUNDS.has(sound):
		s = _synth(SOUNDS[sound])
	_cache[sound] = s
	return s


func _synth(d: Array) -> AudioStreamWAV:
	var f0: float = d[0]
	var dur: float = d[1]
	var wave: String = d[2]
	var vol: float = d[3]
	var slide: float = d[4]
	var n := int(RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var ph := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / n
		var f := maxf(30.0, f0 + slide * t)
		ph += f / RATE
		var v := 0.0
		match wave:
			"sine": v = sin(ph * TAU)
			"tri": v = 1.0 - 4.0 * absf(fposmod(ph, 1.0) - 0.5)
			"saw": v = 2.0 * fposmod(ph, 1.0) - 1.0
			_:
				lp += (randf() * 2.0 - 1.0 - lp) * clampf(f / 2000.0, 0.05, 1.0)
				v = lp * 1.8
		var env := pow(1.0 - t, 2.0) * minf(1.0, t * 60.0)
		var sample := int(clampf(v * env * vol, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	return w
