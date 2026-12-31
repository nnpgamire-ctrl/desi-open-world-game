extends Node

var sfx_players: Array[AudioStreamPlayer] = []
var music_player: AudioStreamPlayer
var ambience_player: AudioStreamPlayer
var current_radio_station: int = 0
var radio_names: Array[String] = ["Radio Off", "Desi Beats FM", "Naya Nagar Hip-Hop", "Midnight Synth"]
var _sfx_cache: Dictionary = {}

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)

	ambience_player = AudioStreamPlayer.new()
	ambience_player.bus = "Ambience"
	add_child(ambience_player)

	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		sfx_players.append(p)

func play_sfx(sfx_name: String, pitch_scale: float = 1.0, volume_db: float = 0.0) -> void:
	var stream := _get_or_load_sfx(sfx_name)
	if not stream:
		return
	for p in sfx_players:
		if not p.playing:
			p.stream = stream
			p.pitch_scale = pitch_scale
			p.volume_db = volume_db
			p.play()
			return
	# Steal oldest channel if all busy
	sfx_players[0].stream = stream
	sfx_players[0].pitch_scale = pitch_scale
	sfx_players[0].volume_db = volume_db
	sfx_players[0].play()

func _get_or_load_sfx(sfx_name: String) -> AudioStream:
	if _sfx_cache.has(sfx_name):
		return _sfx_cache[sfx_name]
	var paths := [
		"res://assets/audio/sfx/%s.ogg" % sfx_name,
		"res://assets/audio/sfx/%s.wav" % sfx_name
	]
	for path in paths:
		if ResourceLoader.exists(path):
			var res := load(path)
			if res:
				_sfx_cache[sfx_name] = res
				return res
	# Procedural fallback tone so UI/actions always produce responsive crisp audio even headless
	var gen := _generate_procedural_wav(sfx_name)
	_sfx_cache[sfx_name] = gen
	return gen

func _generate_procedural_wav(kind: String) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	var sample_rate := 22050
	var dur := 0.14
	var freq := 520.0
	var slide := -180.0
	match kind:
		"ui_click":
			dur = 0.06; freq = 760.0; slide = 240.0
		"punch_hit":
			dur = 0.14; freq = 140.0; slide = -95.0
		"horn":
			dur = 0.35; freq = 340.0; slide = 0.0
		"cash":
			dur = 0.18; freq = 980.0; slide = 420.0
		"police_siren":
			dur = 0.50; freq = 650.0; slide = 280.0
		"mission_done":
			dur = 0.40; freq = 523.25; slide = 261.6
	var count := int(sample_rate * dur)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		var cur_f := freq + slide * t
		phase += TAU * cur_f / float(sample_rate)
		var env: float = (1.0 - t) * minf(t * 18.0, 1.0)
		var sample_val: float = sin(phase) * 0.45 * env
		if kind == "horn":
			sample_val = (sin(phase) + 0.5 * sin(phase * 1.25)) * 0.35 * env
		var pcm: int = int(clampf(sample_val, -1.0, 1.0) * 32767.0)
		data[i * 2] = pcm & 0xFF
		data[i * 2 + 1] = (pcm >> 8) & 0xFF
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.data = data
	return wav

func cycle_radio() -> String:
	current_radio_station = (current_radio_station + 1) % radio_names.size()
	if current_radio_station == 0:
		music_player.stop()
	else:
		var track := "res://assets/audio/music/radio_%d.ogg" % current_radio_station
		if ResourceLoader.exists(track):
			music_player.stream = load(track)
			music_player.play()
		else:
			music_player.stop()
	return radio_names[current_radio_station]
