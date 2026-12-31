extends Node

signal time_changed(hour: float, formatted: String)
signal weather_changed(weather_name: String, wetness: float)
signal district_changed(district_name: String)
signal wanted_changed(stars: int)

enum Weather { CLEAR, OVERCAST, RAIN, STORM, FOG }

var time_of_day: float = 17.25 # Golden sunset start matching poster vibe
var day_count: int = 1
var time_speed: float = 0.08 # ~5 min per full 24h cycle
var current_weather: int = Weather.CLEAR
var target_wetness: float = 0.0
var wetness: float = 0.0
var current_district: String = "Downtown Crown Plaza"
var wanted_stars: int = 0
var wanted_decay_timer: float = 0.0
var _weather_timer: float = 95.0

func _process(delta: float) -> void:
	time_of_day += delta * time_speed
	if time_of_day >= 24.0:
		time_of_day -= 24.0
		day_count += 1
	time_changed.emit(time_of_day, get_formatted_time())

	wetness = move_toward(wetness, target_wetness, delta * 0.25)
	RenderingServer.global_shader_parameter_set("world_wetness", wetness)

	_weather_timer -= delta
	if _weather_timer <= 0.0:
		_weather_timer = randf_range(75.0, 140.0)
		var next_w := randi() % Weather.size()
		set_weather(next_w)

	if wanted_stars > 0:
		wanted_decay_timer -= delta
		if wanted_decay_timer <= 0.0:
			set_wanted_stars(wanted_stars - 1)
			wanted_decay_timer = 18.0

func set_weather(w: int) -> void:
	current_weather = clampi(w, Weather.CLEAR, Weather.FOG)
	match current_weather:
		Weather.CLEAR: target_wetness = 0.0
		Weather.OVERCAST: target_wetness = 0.1
		Weather.RAIN: target_wetness = 0.85
		Weather.STORM: target_wetness = 1.0
		Weather.FOG: target_wetness = 0.3
	weather_changed.emit(get_weather_name(), target_wetness)

func get_weather_name() -> String:
	match current_weather:
		Weather.CLEAR: return "Clear"
		Weather.OVERCAST: return "Overcast"
		Weather.RAIN: return "Rain"
		Weather.STORM: return "Storm"
		Weather.FOG: return "Fog"
	return "Clear"

func get_formatted_time() -> String:
	var h := int(floor(time_of_day)) % 24
	var m := int(floor((time_of_day - floor(time_of_day)) * 60.0))
	return "%02d:%02d" % [h, m]

func set_district(name_str: String) -> void:
	if current_district != name_str:
		current_district = name_str
		district_changed.emit(name_str)

func add_wanted_stars(delta_stars: int) -> void:
	set_wanted_stars(clampi(wanted_stars + delta_stars, 0, 5))
	wanted_decay_timer = 22.0

func set_wanted_stars(stars: int) -> void:
	var clamped := clampi(stars, 0, 5)
	if wanted_stars != clamped:
		wanted_stars = clamped
		wanted_changed.emit(wanted_stars)

func serialize() -> Dictionary:
	return {
		"time_of_day": time_of_day,
		"day_count": day_count,
		"current_weather": current_weather,
		"wanted_stars": wanted_stars
	}

func deserialize(data: Dictionary) -> void:
	time_of_day = float(data.get("time_of_day", 17.25))
	day_count = int(data.get("day_count", 1))
	set_weather(int(data.get("current_weather", Weather.CLEAR)))
	set_wanted_stars(int(data.get("wanted_stars", 0)))
