extends Node
class_name CombatSystem

signal health_changed(hp: float, max_hp: float)
signal stamina_changed(stam: float, max_stam: float)
signal player_knocked_out()

var max_health: float = 100.0
var health: float = 100.0
var max_stamina: float = 100.0
var stamina: float = 100.0
var attack_cooldown: float = 0.0

func _process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	stamina = minf(max_stamina, stamina + delta * 12.0)
	stamina_changed.emit(stamina, max_stamina)

func try_attack(rig: CharacterRig, origin: Vector3, forward: Vector3) -> bool:
	if attack_cooldown > 0.0 or stamina < 12.0:
		return false
	attack_cooldown = 0.36
	stamina = maxf(0.0, stamina - 12.0)
	if rig:
		rig.trigger_punch()
	if AudioManager:
		AudioManager.play_sfx("punch_hit", randf_range(0.92, 1.08))
	if SettingsManager:
		SettingsManager.trigger_haptic(30)
	stamina_changed.emit(stamina, max_stamina)
	return true

func apply_damage(amount: float) -> void:
	health = maxf(0.0, health - amount)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		player_knocked_out.emit()

func heal(amount: float) -> void:
	health = minf(max_health, health + amount)
	health_changed.emit(health, max_health)

func restore_full() -> void:
	health = max_health
	stamina = max_stamina
	health_changed.emit(health, max_health)
	stamina_changed.emit(stamina, max_stamina)
