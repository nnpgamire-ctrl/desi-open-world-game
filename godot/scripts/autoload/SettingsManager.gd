extends Node

signal settings_changed

enum QualityTier { LOW, MEDIUM, HIGH, ULTRA }

var quality_tier: int = QualityTier.HIGH
var fps_cap: int = 60
var resolution_scale: float = 1.0
var master_volume: float = 1.0
var music_volume: float = 0.75
var sfx_volume: float = 0.90
var voice_volume: float = 1.0
var camera_sensitivity: float = 1.0
var left_handed_mode: bool = false
var subtitle_scale: float = 1.0
var high_contrast_ui: bool = false
var reduced_motion: bool = false
var haptics_enabled: bool = true
var profanity_filter: bool = true
var touch_opacity: float = 0.85
var language: String = "hinglish"

const SETTINGS_PATH := "user://settings.json"

func _ready() -> void:
	load_settings()
	apply_settings()

func apply_settings() -> void:
	Engine.max_fps = fps_cap
	var vp := get_viewport()
	if vp:
		vp.scaling_3d_scale = clamp(resolution_scale, 0.5, 1.0)
	_set_bus_vol("Master", master_volume)
	_set_bus_vol("Music", music_volume)
	_set_bus_vol("SFX", sfx_volume)
	_set_bus_vol("Voice", voice_volume)
	settings_changed.emit()

func set_quality_preset(tier: int) -> void:
	quality_tier = clampi(tier, QualityTier.LOW, QualityTier.ULTRA)
	match quality_tier:
		QualityTier.LOW:
			resolution_scale = 0.70
			fps_cap = 30
		QualityTier.MEDIUM:
			resolution_scale = 0.85
			fps_cap = 45
		QualityTier.HIGH:
			resolution_scale = 1.0
			fps_cap = 60
		QualityTier.ULTRA:
			resolution_scale = 1.0
			fps_cap = 60
	apply_settings()
	save_settings()

func _set_bus_vol(bus_name: String, linear_val: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, linear_to_db(max(linear_val, 0.0001)))
		AudioServer.set_bus_mute(idx, linear_val <= 0.001)

func get_draw_distance() -> float:
	match quality_tier:
		QualityTier.LOW: return 140.0
		QualityTier.MEDIUM: return 220.0
		QualityTier.HIGH: return 320.0
		_: return 450.0

func save_settings() -> void:
	var data := {
		"quality_tier": quality_tier,
		"fps_cap": fps_cap,
		"resolution_scale": resolution_scale,
		"master_volume": master_volume,
		"music_volume": music_volume,
		"sfx_volume": sfx_volume,
		"voice_volume": voice_volume,
		"camera_sensitivity": camera_sensitivity,
		"left_handed_mode": left_handed_mode,
		"subtitle_scale": subtitle_scale,
		"high_contrast_ui": high_contrast_ui,
		"reduced_motion": reduced_motion,
		"haptics_enabled": haptics_enabled,
		"profanity_filter": profanity_filter,
		"touch_opacity": touch_opacity,
		"language": language
	}
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "\t"))
		f.close()

func load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if not f:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	quality_tier = int(parsed.get("quality_tier", quality_tier))
	fps_cap = int(parsed.get("fps_cap", fps_cap))
	resolution_scale = float(parsed.get("resolution_scale", resolution_scale))
	master_volume = float(parsed.get("master_volume", master_volume))
	music_volume = float(parsed.get("music_volume", music_volume))
	sfx_volume = float(parsed.get("sfx_volume", sfx_volume))
	voice_volume = float(parsed.get("voice_volume", voice_volume))
	camera_sensitivity = float(parsed.get("camera_sensitivity", camera_sensitivity))
	left_handed_mode = bool(parsed.get("left_handed_mode", left_handed_mode))
	subtitle_scale = float(parsed.get("subtitle_scale", subtitle_scale))
	high_contrast_ui = bool(parsed.get("high_contrast_ui", high_contrast_ui))
	reduced_motion = bool(parsed.get("reduced_motion", reduced_motion))
	haptics_enabled = bool(parsed.get("haptics_enabled", haptics_enabled))
	profanity_filter = bool(parsed.get("profanity_filter", profanity_filter))
	touch_opacity = float(parsed.get("touch_opacity", touch_opacity))
	language = str(parsed.get("language", language))

func trigger_haptic(duration_ms: int = 25) -> void:
	if haptics_enabled and OS.has_feature("mobile"):
		Input.vibrate_handheld(duration_ms)
