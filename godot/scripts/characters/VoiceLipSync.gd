extends Node
class_name VoiceLipSync

@export var target_rig: CharacterRig
@export var speaker_id: String = "hero"

func _ready() -> void:
	if not target_rig and get_parent() is CharacterRig:
		target_rig = get_parent() as CharacterRig
	if DialogueManager:
		DialogueManager.lip_sync_updated.connect(_on_lip_sync_updated)

func _on_lip_sync_updated(active_speaker: String, mouth_open: float) -> void:
	if not target_rig:
		return
	if active_speaker == speaker_id:
		target_rig.set_mouth_open(mouth_open)
	else:
		target_rig.set_mouth_open(0.0)
