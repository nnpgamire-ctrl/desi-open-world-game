extends Node

signal dialogue_started(line_data: Dictionary)
signal dialogue_ended(conversation_id: String)
signal lip_sync_updated(speaker_id: String, mouth_open: float)

var dialogues_db: Dictionary = {}
var voice_player: AudioStreamPlayer
var active_conversation_id: String = ""
var active_line: Dictionary = {}
var is_playing: bool = false

var _current_speaker_id: String = ""
var _current_envelope: Array = []
var _envelope_step_sec: float = 0.02
var _fallback_timer: float = 0.0
var _fallback_duration: float = 0.0
var _voice_bus_idx: int = -1
var _conversation_queue: Array[String] = []

const SPEAKER_NAMES := {
	"hero": "Aarav (You)",
	"lucy": "Lucy",
	"phantom": "Phantom",
	"vikram": "Vikram Malik",
	"rdx": "RDX",
	"diya": "Diya",
	"zayn": "Zayn",
	"police": "Inspector Deshmukh",
	"npc": "Horizon City Local"
}

func _ready() -> void:
	voice_player = AudioStreamPlayer.new()
	voice_player.bus = "Voice"
	add_child(voice_player)
	voice_player.finished.connect(_on_voice_finished)
	_voice_bus_idx = AudioServer.get_bus_index("Voice")
	_load_dialogues()

func _load_dialogues() -> void:
	var path := "res://data/dialogues.json"
	if FileAccess.file_exists(path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		if typeof(parsed) == TYPE_DICTIONARY:
			dialogues_db = parsed

func start_sequence(line_ids: Array, conv_id: String = "story") -> void:
	active_conversation_id = conv_id
	_conversation_queue.clear()
	for lid in line_ids:
		_conversation_queue.append(str(lid))
	_play_next_in_queue()

func play_line(line_id: String, conv_id: String = "") -> void:
	if conv_id != "":
		active_conversation_id = conv_id
	if not dialogues_db.has(line_id):
		return
	var line: Dictionary = dialogues_db[line_id]
	active_line = line.duplicate(true)
	active_line["id"] = line_id
	_current_speaker_id = str(line.get("speaker", "npc"))
	is_playing = true

	# Load precomputed 20ms lip-sync envelope for zero-lag synchronization
	_current_envelope.clear()
	var env_path := "res://assets/audio/voices/%s.lipsync.json" % line_id
	if FileAccess.file_exists(env_path):
		var env_data = JSON.parse_string(FileAccess.get_file_as_string(env_path))
		if typeof(env_data) == TYPE_DICTIONARY:
			_envelope_step_sec = float(env_data.get("step_sec", 0.02))
			_current_envelope = env_data.get("frames", [])

	# Load Hindi neural voice audio stream
	var audio_loaded := false
	for ext in ["ogg", "mp3", "wav"]:
		var audio_path := "res://assets/audio/voices/%s.%s" % [line_id, ext]
		if ResourceLoader.exists(audio_path):
			var stream := load(audio_path)
			if stream:
				voice_player.stream = stream
				voice_player.play()
				audio_loaded = true
				break

	if not audio_loaded:
		# Deterministic duration fallback when running headless tests without audio pack
		_fallback_duration = clampf(float(str(line.get("hinglish", "")).length()) * 0.055, 1.8, 5.5)
		_fallback_timer = 0.0

	var ui_payload := active_line.duplicate(true)
	ui_payload["speaker_name"] = SPEAKER_NAMES.get(_current_speaker_id, _current_speaker_id.capitalize())
	dialogue_started.emit(ui_payload)

func _process(delta: float) -> void:
	if not is_playing:
		return

	var mouth_val := 0.0
	if voice_player.playing:
		# Exact sync position compensating audio mix latency
		var exact_pos := maxf(0.0, voice_player.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency())
		if _current_envelope.size() > 0:
			var idx := int(floor(exact_pos / _envelope_step_sec))
			if idx >= 0 and idx < _current_envelope.size():
				mouth_val = float(_current_envelope[idx])
		if mouth_val <= 0.01 and _voice_bus_idx >= 0:
			var peak_db := AudioServer.get_bus_peak_volume_left_db(_voice_bus_idx, 0)
			mouth_val = clampf(db_to_linear(peak_db) * 2.2, 0.0, 1.0)
	else:
		# Text-timed speech rhythm fallback if audio file missing
		_fallback_timer += delta
		var wave := absf(sin(_fallback_timer * 14.0)) * 0.75 + absf(cos(_fallback_timer * 23.0)) * 0.25
		mouth_val = clampf(wave, 0.0, 1.0)
		if _fallback_timer >= _fallback_duration and not active_line.has("choices"):
			_finish_current_line()
			return

	lip_sync_updated.emit(_current_speaker_id, mouth_val)

func select_choice(choice_index: int) -> void:
	var choices: Array = active_line.get("choices", [])
	if choice_index < 0 or choice_index >= choices.size():
		skip_or_advance()
		return
	var chosen: Dictionary = choices[choice_index]
	var next_id := str(chosen.get("next_id", ""))
	if chosen.has("reward_cash") and EconomyManager:
		EconomyManager.add_cash(int(chosen["reward_cash"]), "Dialogue choice")
	if next_id != "":
		play_line(next_id, active_conversation_id)
	else:
		_finish_current_line()

func skip_or_advance() -> void:
	if not is_playing:
		return
	if voice_player.playing:
		voice_player.stop()
	_finish_current_line()

func _on_voice_finished() -> void:
	if is_playing and active_line.get("choices", []).is_empty():
		_finish_current_line()

func _finish_current_line() -> void:
	lip_sync_updated.emit(_current_speaker_id, 0.0)
	var next_id := str(active_line.get("next_id", ""))
	if next_id != "":
		play_line(next_id, active_conversation_id)
		return
	if _conversation_queue.size() > 0:
		_play_next_in_queue()
		return
	is_playing = false
	var ended_conv := active_conversation_id
	active_conversation_id = ""
	active_line = {}
	dialogue_ended.emit(ended_conv)

func _play_next_in_queue() -> void:
	if _conversation_queue.is_empty():
		is_playing = false
		dialogue_ended.emit(active_conversation_id)
		return
	var nxt: String = str(_conversation_queue.pop_front())
	play_line(nxt, active_conversation_id)
