extends Node

var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _sample_rate: float = 22050.0

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = _sample_rate
	gen.buffer_length = 0.25
	_player.stream = gen
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback()

func play_step() -> void:
	_play_wave(110.0, 0.045, 0.14, true)

func play_blip() -> void:
	_play_wave(520.0, 0.025, 0.08, false)

func play_beep() -> void:
	_play_wave(880.0, 0.06, 0.18, false)

func play_error() -> void:
	_play_wave(140.0, 0.22, 0.25, true)

func play_unlock() -> void:
	_play_wave(660.0, 0.18, 0.22, false)

func play_scare() -> void:
	if _playback == null:
		return
	var frames := int(_sample_rate * 0.45)
	var available := _playback.get_frames_available()
	frames = mini(frames, available)
	for i in range(frames):
		var t := float(i) / _sample_rate
		var env := 1.0 - (float(i) / float(frames))
		var s := (sin(TAU * 92.0 * t) + sin(TAU * 98.0 * t) + sin(TAU * 138.0 * t)) * 0.18 * env
		_playback.push_frame(Vector2(s, s))

func _play_wave(freq: float, duration: float, volume: float, square: bool) -> void:
	if _playback == null:
		return
	var frames := int(_sample_rate * duration)
	var available := _playback.get_frames_available()
	frames = mini(frames, available)
	for i in range(frames):
		var t := float(i) / _sample_rate
		var env := 1.0 - (float(i) / float(frames))
		var raw := sin(TAU * freq * t)
		if square:
			raw = 1.0 if raw >= 0.0 else -1.0
		var s := raw * volume * env
		_playback.push_frame(Vector2(s, s))
